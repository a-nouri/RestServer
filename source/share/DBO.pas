unit DBO;

interface

uses
  System.SysUtils,
  winapi.Windows,
  ZClasses,
  Dialogs,
  Clipbrd,
  Variants,
  TypInfo,
  System.Classes,
  System.Generics.Collections,

  mormot.db.sql,
  mormot.core.base,
  mormot.core.interfaces,
  mormot.core.os,
  mormot.core.json,
  mormot.core.variants,
  System.Rtti,

  attributes,
  Passak.Exceptions,
  utils.common.functions,
  ErrorHandling,
  Model.AuthUser;

type
  TExecuteResult = record
    CustomAnswer: TServiceCustomAnswer;
    UpdateCount: integer;
  end;

  TDBFunctions = class
  private
    class function GetTick: Int64; static;
    class function ParamsToCSV(const Params: array of const): string; static;
    class function VarRecToString(const V: TVarRec): string; static;
    class function HasAttribute<T: TCustomAttribute>(Field: TRttiField): Boolean; static;
  public
    class function FillRecordFromDb<T>(var ARecordObj: T; const Params: array of const;
      AConnection: TSqlDBConnection): RawJson; static;

    class procedure FillRecordFromStmt<T>(const Stmt: ISqlDBRows; out Rec: T); static;

    class function GetTableFieldValue(AConnection : TSqlDBConnection; ATableName, AWhere: string;
      AParams: array of const; AAggregateFunc, AReturnExpr: string): Variant;
    class function GetSQLDBStatementCount(AStmt: ISQLDBStatement): Int64; static;
    class function GetRecordCount(AConnection: TSqlDBConnection; ATableName, AWhere: string;
      AParams: array of const): Int64; static;
    class function GetTableInfoFromDb(AConnection: TSqlDBConnection; ATableName: string): RawJson; static;

    class function PasswordIsCorrect(const AConnection: TSqlDBConnection; username, password: string): Boolean; static;
    class function GetMysqlHashedPass(const AConnection: TSqlDBConnection; pass: string): string; static;
    class function GetPrimaryAsParams<T>(const aRecord: T): TTVarRecDynArray; static;
  end;

implementation

class function TDBFunctions.GetSQLDBStatementCount(AStmt: ISQLDBStatement): Int64;
begin
  Result := 0;
  AStmt.Step(True);
  while AStmt.Step() do
    Inc(Result);
  AStmt.Step(True);
end;

class function TDBFunctions.GetTableFieldValue(AConnection : TSqlDBConnection; ATableName, AWhere: string;
  AParams: array of const; AAggregateFunc, AReturnExpr: string): Variant;
var
  LStmt: ISQLDBStatement;
  LSql: string;
begin
  LSql := '''
    select %s as ret from %s
    where %s
  ''';
  if AAggregateFunc <> '' then
    LSql := Format(LSql, [AAggregateFunc + '(' + AReturnExpr + ')', ATableName, AWhere])
  else
  begin
    var LCount := GetRecordCount(AConnection, ATableName, AWhere, AParams);
    if LCount > 1 then
      raise EMyError.Create('تابع بیش از یک رکورد بر می گرداند');

    LSql := Format(LSql, [AReturnExpr, ATableName, AWhere]);
  end;

  LStmt := AConnection.NewStatementPrepared(LSql, True);
  LStmt.Bind(AParams);
  LStmt.ExecutePrepared;

  if LStmt.Step() then
  begin
    Result := LStmt.ColumnUtf8('ret');

    LStmt.ReleaseRows;
  end;
end;

class function TDBFunctions.GetTableInfoFromDb(AConnection: TSqlDBConnection; ATableName: string): RawJson;
var
  LStmt: ISQLDBStatement;
  LSql: RawUtf8;
  LJson: RawUtf8;
  LDocDict: IDocDict;
  LDocList: IDocList;
begin
  Result := '';

  LSql := '''
    select a.column_name,a.column_default,a.is_nullable,a.column_type,a.column_key,b.caption
    from information_schema.columns a
    left join data_dic b on (b.table_name=a.table_name collate utf8_persian_ci
      and b.field_name=a.column_name collate utf8_persian_ci)
    where a.table_schema=?
    and a.table_name=?
  ''';

  LStmt := AConnection.NewStatementPrepared(LSql, True);
  LStmt.Bind([AConnection.Properties.DatabaseName, ATableName]);
  LStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result := '{"success": true,"columns":' + LJson;

  LSql := '''
    SELECT group_concat(kcu.COLUMN_NAME) COLUMN_NAME, kcu.REFERENCED_TABLE_NAME,
    group_concat(kcu.REFERENCED_COLUMN_NAME) REFERENCED_COLUMN_NAME
    FROM information_schema.KEY_COLUMN_USAGE kcu
    WHERE kcu.TABLE_SCHEMA = ?
      AND kcu.TABLE_NAME = ?
      AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
    GROUP BY kcu.CONSTRAINT_NAME
  ''';

  LStmt := AConnection.NewStatementPrepared(LSql, True);
  LStmt.Bind([AConnection.Properties.DatabaseName, ATableName]);
  LStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result := Result + ',"foreign_keys":' + LJson + '}';

  LStmt.ReleaseRows;
end;

class function TDBFunctions.GetRecordCount(AConnection: TSqlDBConnection; ATableName, AWhere: string;
  AParams: array of const): Int64;
var
  LStmt: ISQLDBStatement;
  LSql: string;
begin
  LSql := 'SELECT COUNT(*) as record_count FROM ' + ATableName;

  if AWhere <> '' then
    LSql := LSql + ' WHERE ' + AWhere;

  LStmt := AConnection.NewStatementPrepared(LSql, True);
  LStmt.Bind(AParams);
  LStmt.ExecutePrepared;

  if LStmt.Step() then
    Result := LStmt.ColumnInt('record_count')
  else
    Result := 0;

  LStmt.ReleaseRows;
end;

class function TDBFunctions.PasswordIsCorrect(const AConnection: TSqlDBConnection; username, password: string): Boolean;
var
  LStmt: ISqlDBStatement;
  LSql: RawUtf8;
begin
  LSql := '''
    select pass from users
    where userid=?
  ''';

  LStmt := AConnection.NewStatementPrepared(LSql, True);

  LStmt.BindTextU(1, username);
  LStmt.ExecutePrepared;
  LStmt.Step();

  Result := LStmt['pass'] = GetMysqlHashedPass(AConnection, password);

  LStmt.ReleaseRows;
end;

class function TDBFunctions.GetMysqlHashedPass(const AConnection: TSqlDBConnection; pass: string): string;
var
  Exist: Boolean;
  LStmt: ISqlDBStatement;
  LSql: RawUtf8;
  //LdbConn: TSqlDBConnection;
begin
  LSql := '''
    SELECT count(1) c FROM information_schema.ROUTINES r
    WHERE r.ROUTINE_SCHEMA=?
    AND r.ROUTINE_NAME='password'
  ''';

  LStmt := AConnection.NewStatementPrepared(LSql, True);
  LStmt.BindTextU(1, AConnection.Properties.DatabaseName);
  LStmt.ExecutePrepared;
  LStmt.Step();
  Exist := LStmt['c'] > 0;

  LStmt.ReleaseRows;

  if Exist then
    LSql := 'select `password`(:pass) as pass_encode'
  else
    LSql := 'select password(?) as pass_encode';

  LStmt := AConnection.NewStatementPrepared(LSql, True);
  LStmt.BindTextU(1, pass);
  LStmt.ExecutePrepared;
  LStmt.Step();

  result := UpperCase(LStmt['pass_encode']);
  LStmt.ReleaseRows;
end;

class function TDBFunctions.GetTick: Int64;
var
  Freq, Count: Int64;
begin
  QueryPerformanceFrequency(Freq);
  QueryPerformanceCounter(Count);
  Result := (Count * 1000000 div Freq); // microseconds
end;

class function TDBFunctions.HasAttribute<T>(Field: TRttiField): Boolean;
var
  Attr: TCustomAttribute;
begin
  Result := False;
  for Attr in Field.GetAttributes do
  begin
    if Attr is T then
      Exit(True);
  end;
end;

class function TDBFunctions.VarRecToString(const V: TVarRec): string;
begin
  case V.VType of
    vtInteger:   Result := IntToStr(V.VInteger);
    vtBoolean:   Result := BoolToStr(V.VBoolean, True);
    vtChar:      Result := V.VChar;
    vtExtended:  Result := FloatToStr(V.VExtended^);
    vtString:    Result := V.VString^;
    vtPChar:     Result := V.VPChar;
    vtAnsiString:Result := string(AnsiString(V.VAnsiString));
    vtWideString:Result := WideString(V.VWideString);
    vtUnicodeString: Result := string(V.VUnicodeString);
    vtInt64:     Result := IntToStr(V.VInt64^);
    vtVariant:   Result := VarToStr(V.VVariant^);
    vtPointer:   Result := Format('$%p', [V.VPointer]);
    vtObject:    Result := Format('Object(%s)', [V.VObject.ClassName]);
  else
    Result := '<unsupported>';
  end;
end;

class function TDBFunctions.ParamsToCSV(const Params: array of const): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(Params) do
  begin
    if I > 0 then
      Result := Result + ',';

    Result := Result + VarRecToString(Params[I]);
  end;
end;

class function TDBFunctions.FillRecordFromDb<T>(var ARecordObj: T; const Params: array of const;
  AConnection: TSqlDBConnection): RawJson;
var
  LTableName, LSql: RawUtf8;
  LDbStmt: ISqlDBRows;
  LJson: RawUtf8;
  w: TJsonWriter;
  //T1, T2: Int64;
begin
  LTableName := TUtils.GetTableName<T>(ARecordObj);
  LSql := TUtils.GenerateSelectSQL<T>(ARecordObj);

  LDbStmt := AConnection.Properties.Execute(LSql, Params);
  //var ParamsCsv := ParamsToCSV(Params);
  //var ParamsCsv := _ArrFast(Params); // array of const to json by mormot function
  //ShowMessage(ParamsCsv);

  //w := TJsonWriter.CreateOwnedStream();
  //LDbStmt.StepToJson(w, True); //fetchallasjson is array so this get first record not in array
  LJson := LDbStmt.StepAsJson(True); //fetchallasjson is array so this get first record not in array
  //Clipboard.AsText := w.Text;

  {T1 := GetTick;
  for var I := 1 to 10000 do}

  //LDbStmt.Step(True);
    //FillRecordFromStmt<T>(LDbStmt, ARecordObj);
  {T1 := GetTick - T1;

  ShowMessage(T1.ToString);}

  Result := LJson;

  {T2 := GetTick;
  for var I := 1 to 10000 do}
  if LJson <> '' then
  begin
    if not RecordLoadJson(ARecordObj, LJson, TypeInfo(T), nil, False) then // this is much faster than rtti
    begin
      var LErrorCode := GetLastError;
      var LErrorMessage := GetErrorText(LErrorCode);
      raise Exception.Create('ErrorCode: ' + LErrorCode.ToString + ' ErrorMessage: ' + LErrorMessage);
    end;
  end;

  {T2 := GetTick - T2;

  ShowMessage(T1.ToString + ' , ' + T2.ToString);}

  //Clipboard.AsText := LJson;
  //RecordLoadJson(ARecordObj, LJson, TypeInfo(T));

  //UpdateCount := AConnection.Properties.ExecuteNoResult(ASql, Params);

  //if UpdateCount = 0 then
  //  raise ENoRecord.Create('رکوردی برای حذف یافت نشد');
end;

class procedure TDBFunctions.FillRecordFromStmt<T>(const Stmt: ISqlDBRows;
  out Rec: T);
var
  ctx: TRttiContext;
  rttiRec: TRttiRecordType;
  field: TRttiField;
  fieldName: string;
  sqlValue: Variant;
begin
  ctx := TRttiContext.Create;
  try
    rttiRec := ctx.GetType(TypeInfo(T)).AsRecord;

    // iterate over all record fields
    for field in rttiRec.GetFields do
    begin
      fieldName := field.Name;

      if Stmt.ColumnIndex(fieldName) >= 0 then   // field exists in SQL result
      begin
        sqlValue := Stmt[fieldName];           // read Variant from ISqlStatement

        case field.FieldType.TypeKind of
          tkInteger, tkInt64:
            field.SetValue(@Rec, TValue.From<Int64>(sqlValue));

          tkFloat:
          begin
            if field.FieldType.Handle = TypeInfo(TDateTime) then
              field.SetValue(@Rec, TValue.From<TDateTime>(sqlValue))
            else
              field.SetValue(@Rec, TValue.From<Double>(sqlValue));
          end;

          tkUString, tkWString, tkLString, tkString:
            field.SetValue(@Rec, TValue.From<string>(sqlValue));

          tkEnumeration:
            field.SetValue(@Rec, TValue.FromOrdinal(field.FieldType.Handle, sqlValue));

          tkVariant:
            field.SetValue(@Rec, TValue.FromVariant(sqlValue));

          tkRecord:
             ;
           // TODO: nested records if needed
          else
            ShowMessage('داستان ' + fieldName);

        end;
      end;
    end;
  finally
    ctx.Free;
  end;
end;

class function TDBFunctions.GetPrimaryAsParams<T>(const aRecord: T): TTVarRecDynArray;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Field: TRttiField;
  I: Integer;
  Value: TValue;
  FieldList: TList<TValue>;
  IsPrimaryKey: Boolean;
  Attr: TCustomAttribute;
begin
  Context := TRttiContext.Create;
  FieldList := TList<TValue>.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));

    for Field in RttiType.GetFields do
    begin
      if TDBFunctions.HasAttribute<PrimaryKeyAttribute>(Field) then
      begin
        Value := Field.GetValue(@aRecord);
        FieldList.Add(Value);
      end;
    end;

    SetLength(Result, FieldList.Count);
    for I := 0 to FieldList.Count - 1 do
    begin
      Result[I].VType := vtVariant;
      New(Result[I].VVariant);
      Result[I].VVariant^ := FieldList[I].AsVariant;
    end;

  finally
    FieldList.Free;
  end;
end;

end.
