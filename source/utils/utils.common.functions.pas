unit utils.common.functions;

interface

uses
  System.Rtti,
  System.TypInfo,
  System.Variants,
  System.SysUtils,
  System.Generics.Collections,


  mormot.core.base,
  mormot.db.core,
  mormot.crypt.secure,
  mormot.crypt.jwt,
  mormot.core.unicode,
  mormot.db.sql,

  StoM,
  attributes;

type
  TUtils = class
  private
  public
    class function add_zero(const in_str: string; const len: Integer; const ch: char; const end_or_begin: char): string;
    class function GenerateInsertSQL<T>(const ARecord: T): string; static;
    class function GenerateUpdateSQL<T>(const ARecord: T): string; static;
    class function GenerateSelectSQL<T>(const ARecord: T): string; static;
    class function number_validate(const num: string; AHasDecimal: Boolean): Boolean; static;
    class function GenerateParameter<T>(const aRecord: T; aIsUpdate: Boolean; aOldCode: Variant): TTVarRecDynArray; static;
    class procedure CleanupVarRecArray(var Arr: TTVarRecDynArray); static;

    class function GetTableName<T>(const ARecord: T): string; static;

    class function HasAttribute<T: TCustomAttribute>(Field: TRttiField): Boolean; static;
    class function AddCommonHeaderToJSon(AJson: RawUtf8; AStatus: Cardinal): RawUtf8; static;
    class function ExtractParamNamesFromSql(const ASql: RawUtf8; IgnoreDuplicate: Boolean = True): TRawUtf8DynArray; static;
    class function ExtractMacroNamesFromSql(const ASql: RawUtf8; IgnoreDuplicate: Boolean = True): TRawUtf8DynArray; static;
    class function FillAddUserAndDate<T>(var ARecord: T; AddUser: string): string; static;
    class function FillChgUserAndDate<T>(var ARecord: T; ChgUser: string): string; static;
  end;

  function getAlgo(const Value: RawUTF8): TSignAlgo;

implementation

class function TUtils.AddCommonHeaderToJSon(AJson: RawUtf8; AStatus: Cardinal): RawUtf8;
var
  LSuccessDescr: string;
begin
  if AJson = '' then
    raise ESynDBException.Create('پارامتر ورودی AddCommonHeaderToJSon با نام AJson نباید خالی باشد');
  
  if (AStatus >= 200) and (AStatus < 299) then
    LSuccessDescr := 'true'
  else
    LSuccessDescr := 'false';
  Result := '{"success": ' + LSuccessDescr + ',"data":' + AJson + '}';
end;

class function TUtils.add_zero(const in_str: string; const len: Integer; const ch: char; const end_or_begin: char): string;
begin
  if end_or_begin = 'b' then
    Result := StringOfChar(ch, len - length(in_str)) + in_str
  else
    Result := in_str + StringOfChar(ch, len - length(in_str));
end;

class function TUtils.GenerateInsertSQL<T>(const ARecord: T): string;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Field: TRttiField;
  Attr: TCustomAttribute;
  TableName: string;
  SQL, Fields, Values: string;
  Excluded: Boolean;
begin
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));
    TableName := RttiType.Name;

    for Attr in RttiType.GetAttributes do
    begin
      if Attr is TableNameAttribute then
      begin
        TableName := TableNameAttribute(Attr).TableName;
        Break;
      end;
    end;

    SQL := 'INSERT INTO ' + TableName + ' (';
    Fields := '';
    Values := 'VALUES (';

    for Field in RttiType.GetFields do
    begin
      Excluded := False;
      for Attr in Field.GetAttributes do
      begin
        if Attr is ExcludeFromSQLAttribute then
        begin
          Excluded := True;
          Break;
        end;
      end;
      if not Excluded then
      begin
        Fields := Fields + '`' + Field.Name + '`, ';
        Values := Values + '?, ';
      end;
    end;

    SetLength(Fields, Length(Fields) - 2);
    SetLength(Values, Length(Values) - 2);

    SQL := SQL + Fields + ') ' + Values + ')';
    Result := SQL;
  finally
    Context.Free;
  end;
end;

class function TUtils.GetTableName<T>(const ARecord: T): string;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Attr: TCustomAttribute;
begin
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));
    Result := RttiType.Name;

    for Attr in RttiType.GetAttributes do
    begin
      if Attr is TableNameAttribute then
      begin
        Result := TableNameAttribute(Attr).TableName;
        Break;
      end;
    end;
  finally
    Context.Free;
  end;
end;

class function TUtils.GenerateUpdateSQL<T>(const ARecord: T): string;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Field: TRttiField;
  Attr: TCustomAttribute;
  TableName: string;
  SQL, Fields: string;
  WhereClause: string;
  IsPrimaryKey: Boolean;
  Excluded: Boolean;
begin
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));
    TableName := RttiType.Name;

    for Attr in RttiType.GetAttributes do
    begin
      if Attr is TableNameAttribute then
      begin
        TableName := TableNameAttribute(Attr).TableName;
        Break;
      end;
    end;

    SQL := 'update ' + TableName + ' set ';
    Fields := '';
    WhereClause := ' where ';

    for Field in RttiType.GetFields do
    begin
      Excluded := HasAttribute<ExcludeFromSQLAttribute>(Field);

      if not Excluded then
        Fields := Fields + '`' + Field.Name + '`=?, ';

      IsPrimaryKey := HasAttribute<PrimaryKeyAttribute>(Field);

      if IsPrimaryKey then
        WhereClause := WhereClause + '`' + Field.Name + '` = ? AND ';
    end;

    SetLength(Fields, Length(Fields) - 2);
    SetLength(WhereClause, Length(WhereClause) - 5);

    SQL := SQL + Fields + WhereClause;
    Result := SQL;
  finally
    Context.Free;
  end;
end;

class function TUtils.number_validate(const num: string; AHasDecimal: Boolean): Boolean;
var
  I, DotCount: Integer;
  C: Char;
begin
  Result := False;
  if Num = '' then Exit;

  DotCount := 0;
  for I := 1 to Length(Num) do
  begin
    C := Num[I];
    if not (C in ['0'..'9']) then
    begin
      if AHasDecimal and (C = '.') then
        Inc(DotCount)
      else
        Exit(False);
    end;
  end;

  if AHasDecimal and (DotCount > 1) then
    Exit(False);

  Result := True;
end;

class function TUtils.HasAttribute<T>(Field: TRttiField): Boolean;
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

class function TUtils.GenerateParameter<T>(const aRecord: T; aIsUpdate: Boolean; aOldCode: Variant): TTVarRecDynArray;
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
      if HasAttribute<ExcludeFromSQLAttribute>(Field) then
        Continue;

      Value := Field.GetValue(@aRecord);

      if not Value.IsEmpty then
        FieldList.Add(Value);
    end;

    if aIsUpdate then
    begin
      for Field in RttiType.GetFields do
      begin
        if HasAttribute<PrimaryKeyAttribute>(Field) then
        begin
          FieldList.Add(TValue.FromVariant(aOldCode));
          Break;
        end;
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

class function TUtils.GenerateSelectSQL<T>(const ARecord: T): string;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Field: TRttiField;
  Attr: TCustomAttribute;
  TableName: string;
  SQL, Fields: string;
  WhereClause: string;
  IsPrimaryKey: Boolean;
  Excluded: Boolean;
begin
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));
    TableName := RttiType.Name;

    for Attr in RttiType.GetAttributes do
    begin
      if Attr is TableNameAttribute then
      begin
        TableName := TableNameAttribute(Attr).TableName;
        Break;
      end;
    end;

    SQL := '';
    Fields := '';
    WhereClause := 'where ';

    for Field in RttiType.GetFields do
    begin
      Excluded := HasAttribute<ExcludeFromSQLAttribute>(Field);

      if not Excluded then
        Fields := Fields + '`' + Field.Name + '`, ';

      IsPrimaryKey := HasAttribute<PrimaryKeyAttribute>(Field);

      if IsPrimaryKey then
        WhereClause := WhereClause + '`' + Field.Name + '` = ? AND ';
    end;

    SetLength(Fields, Length(Fields) - 2);
    SetLength(WhereClause, Length(WhereClause) - 5);

    SQL := 'select ' + Fields + ' from ' + TableName + #13#10 + WhereClause;
    Result := SQL;
  finally
    Context.Free;
  end;
end;

class procedure TUtils.CleanupVarRecArray(var Arr: TTVarRecDynArray);
var
  I: Integer;
  Item: TVarRec;
begin
  for I := Low(Arr) to High(Arr) do
  begin
    Item := Arr[I];
    case Item.VType of
      vtExtended:
        Dispose(Item.VExtended);
      vtString:
        Dispose(Item.VString);
      vtPChar:
        StrDispose(Item.VPChar);
      vtPWideChar:
        FreeMem(Item.VPWideChar);
      vtAnsiString:
        AnsiString(Item.VAnsiString) := '';
      vtCurrency:
        Dispose(Item.VCurrency);
      vtVariant:
        Dispose(Item.VVariant);
      vtInterface:
        IInterface(Item.VInterface) := nil;
      vtWideString:
        WideString(Item.VWideString) := '';
      vtInt64:
        Dispose(Item.VInt64);
      vtUnicodeString:
        UnicodeString(Item.VUnicodeString) := '';
    end;
    Item.VInteger := 0;
  end;
  SetLength(Arr, 0);
  Arr := nil;
end;

function getAlgo(const Value: RawUTF8): TSignAlgo;
var
  i: TSignAlgo;
begin
  Result := saSha256;
  for i := low(JWT_TEXT) to High(JWT_TEXT) do
    if SameTextU(Value, JWT_TEXT[i]) then
    begin
      result := i;
      break;
    end;
end;

class function TUtils.ExtractParamNamesFromSql(const ASql: RawUtf8; IgnoreDuplicate: Boolean = True): TRawUtf8DynArray;
var
  P, PStart: PUtf8Char;
  ParamName: RawUtf8;
  Count: Integer;
  I, J: Integer;
  Found: Boolean;
begin
  SetLength(Result, 0);
  Count := 0;
  P := Pointer(ASql);

  if P = nil then
    Exit;

  while P^ <> #0 do
  begin
    if P^ = ':' then
    begin
      Inc(P);
      PStart := P;

      while P^ in ['a'..'z', 'A'..'Z', '0'..'9', '_'] do
        Inc(P);

      if P > PStart then
      begin
        FastSetString(ParamName, PStart, P - PStart);

        Found := False;
        if IgnoreDuplicate then
        begin
          for I := 0 to Count - 1 do
          begin
            if Result[I] = ParamName then
            begin
              Found := True;
              Break;
            end;
          end;
        end;

        if not Found then
        begin
          Inc(Count);
          SetLength(Result, Count);
          Result[Count - 1] := ParamName;
        end;
      end;
    end
    else
      Inc(P);
  end;
end;

class function TUtils.FillAddUserAndDate<T>(var ARecord: T; AddUser: string): string;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Attr: TCustomAttribute;
  Field: TRttiField;
  Value: TValue;
begin
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));
    Result := RttiType.Name;

    for Field in RttiType.GetFields do
    begin
      if Field.Name = 'add_date' then
      begin
        Value := TStoM.curdate;
        Field.SetValue(@ARecord, Value);
      end
      else if Field.Name = 'add_user' then
      begin
        Value := AddUser;
        Field.SetValue(@ARecord, Value);
      end;
    end;
  finally
    Context.Free;
  end;
end;

class function TUtils.FillChgUserAndDate<T>(var ARecord: T; ChgUser: string): string;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Attr: TCustomAttribute;
  Field: TRttiField;
  Value: TValue;
begin
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));
    Result := RttiType.Name;

    for Field in RttiType.GetFields do
    begin
      if Field.Name = 'chg_date' then
      begin
        Value := TStoM.curdate;
        Field.SetValue(@ARecord, Value);
      end
      else if Field.Name = 'chg_user' then
      begin
        Value := ChgUser;
        Field.SetValue(@ARecord, Value);
      end;
    end;
  finally
    Context.Free;
  end;
end;

class function TUtils.ExtractMacroNamesFromSql(const ASql: RawUtf8; IgnoreDuplicate: Boolean = True): TRawUtf8DynArray;
var
  P, PStart: PUtf8Char;
  ParamName: RawUtf8;
  Count: Integer;
  I, J: Integer;
  Found: Boolean;
begin
  SetLength(Result, 0);
  Count := 0;
  P := Pointer(ASql);

  if P = nil then
    Exit;

  while P^ <> #0 do
  begin
    if P^ = '&' then
    begin
      Inc(P);
      PStart := P;

      while P^ in ['a'..'z', 'A'..'Z', '0'..'9', '_'] do
        Inc(P);

      if P > PStart then
      begin
        FastSetString(ParamName, PStart, P - PStart);

        Found := False;
        if IgnoreDuplicate then
        begin
          for I := 0 to Count - 1 do
          begin
            if Result[I] = ParamName then
            begin
              Found := True;
              Break;
            end;
          end;
        end;

        if not Found then
        begin
          Inc(Count);
          SetLength(Result, Count);
          Result[Count - 1] := ParamName;
        end;
      end;
    end
    else
      Inc(P);
  end;
end;

end.
