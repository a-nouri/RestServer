unit utils.TranId;

interface

uses
  System.SysUtils,
  System.StrUtils,
  System.Rtti,

  mormot.core.text,
  mormot.db.sql.zeos,
  mormot.core.base,
  mormot.db.core,
  mormot.db.sql,

  StoM,
  utils.common.functions,
  DataSetRecord;

type
  TTranId = class
  private
    class function GetNewTranId(Connection: TSqlDBConnection; const ATable, ATranField, APrefix, ASeqFr, ARefField,
      ARefValue: string; const ALen: Integer; const ACheckSeqLen, ANoPrefix: Boolean; ADB: string = ''): string; static;
    class function GetFieldValue(const Fields: TFieldValues; const FieldName: string): string; static;
    class function GetWordData(AWord, ARefName, AYear, ASiteCode, db_prefix, field: string; AFields: TFieldValues): string;
    class function DataSetHasField(const Fields: TFieldValues; const FieldName: string): Boolean;
  public
    class function RecordToFieldValues<T>(const ARecord: T): TFieldValues; static;

    class function GetTranId(Connection: TSqlDBConnection; AYear, ARefName, ASiteCode, AResultType: string;
      AFields: TFieldValues; ADB: string = ''): string; overload;

    class function GetTranId<T>(const ARecord: T; Connection: TSqlDBConnection; AYear, ARefName, ASiteCode, AResultType: string;
      ADB: string = ''): string; overload;

    class function IsTranIdAuto(Connection: TSqlDBConnection; ARefName: string): Boolean; static;

    //class function GetPrefixLen(Year, ref_name, site_code: string; dataset: TDataSet; DB: string = ''): Integer;
    //class function GetSequenceLen(ref_name: string; dataset: TDataSet): Integer;
  end;

implementation

class function TTranId.GetFieldValue(const Fields: TFieldValues; const FieldName: string): string;
var
  F: TFieldValue;
begin
  for F in Fields do
    if SameText(F.Name, FieldName) then
      Exit(F.Value);
  raise ESynException.CreateFmt('Field "%s" not found in provided data', [FieldName]);
end;

class function TTranId.DataSetHasField(const Fields: TFieldValues; const FieldName: string): Boolean;
var
  F: TFieldValue;
begin
  for F in Fields do
    if SameText(F.Name, FieldName) then
      Exit(True);
  Result := False;
end;

class function TTranId.GetWordData(AWord, ARefName, AYear, ASiteCode, db_prefix, field: string; AFields: TFieldValues): string;
begin
  result := '';
  if copy(LowerCase(AWord), 1, 3) = 'seq' then
  begin
    if length(AWord) > 5 then
      raise ESynException.Create('در بخش تنظیم عملیات برای ' + ARefName + ' طول بخش شمارنده نباید از 2 رقم بیشر باشد ');
    result := trim(copy(AWord, 4, 2));
    if result = '' then
      raise ESynException.Create('در بخش تنظیم عملیات برای ' + ARefName + ' شمارنده خالی می باشد ');
    if not TUtils.number_validate(result,False) then
      raise ESynException.Create('در بخش تنظیم عملیات برای ' + ARefName + ' شمارنده عدد نمی باشد ');
    if StrToInt(result) > 10 then
      raise ESynException.Create('در بخش تنظیم عملیات برای ' + ARefName +  ' شمارنده عدد خیلی بزرگی می باشد ، نباید از 10 بزرگتر باشد ');
  end
  else if copy(AWord, 1, 1) = '''' then
    result := copy(AWord, 2, length(AWord) - 2)
  else if LowerCase(AWord) = 'acc_period' then
    result := AYear
  else if LowerCase(AWord) = 'year' then
    result := copy(TStoM.curdate, 1, 4)
  else if LowerCase(AWord) = 'site_code' then
    result := ASiteCode
  else if LowerCase(AWord) = 'db_prefix' then
  begin
    if db_prefix = '' then
      raise ESynException.Create
        ('پیش کد برای سازمان ایجاد نشده است ، برای معرفی از بخش مدیریت سیستم مشخصات سازمان را کلیک کرده و پیش کد را وارد کتید');
    result := db_prefix;
  end
  else if (copy(LowerCase(AWord), 1, 3) <> 'seq') and
    (copy(LowerCase(AWord), 1, 6) <> 'substr') and
    (copy(LowerCase(AWord), 1, 5) <> 'right') and
    (copy(LowerCase(AWord), 1, 4) <> 'left') and
    (copy(LowerCase(AWord), 1, 3) <> 'if(') and
    (copy(LowerCase(AWord), 1, 11) <> 'empty_order') and
    (copy(LowerCase(AWord), 1, 9) <> 'no_prefix') then
  begin
    if AFields = nil then
    begin
      raise ESynException.Create('در نظیم عملیات فیلدی با نام ' + field +
        '  استفاده شده است ولی dataset برابر nil می باشد' + #13#10 +
        'راه حل :' +
        'احتمالا در تنظیم عملیات اشتباه تایپی وجود دارد و یا نرم افزار اشکال دارد');
    end;
    if not DataSetHasField(AFields, AWord) then
    begin
      raise ESynException.Create('فیلد ' + AWord +
        ' که در "تنظیم عملیات" استفاده شده ، در جدول مورد نظر وجود ندارد ' +
        #13#10 + 'مرجع : ' + ARefName);
    end;
    result := GetFieldValue(AFields ,AWord);
  end;
end;

class function TTranId.GetTranId(Connection: TSqlDBConnection; AYear, ARefName, ASiteCode,
  AResultType: string; AFields: TFieldValues; ADB: string = ''): string;
var
  seprator: string;
  db_prefix: string;

  key_str, tran_field, Word, s1, s2: string;
  p1, p2, p3, p4: Integer;
  prefix, field, seq_fr: string;
  no_prefix: Boolean;
  seq: Integer;
  Lf, Lt: Integer;
  x: Integer;
  tran_table, ref_field, ref_value: string;
  if_condition, true_str, false_str: string;
  LStmt: ISQLDBStatement;
  check_seq_len: Boolean;
  LUserRef: Boolean;
begin
  seprator := ';';
  db_prefix := '';

  if (AResultType <> 'tran_id') and (AResultType <> 'prefix') then
    raise EMyError.Create('ورودی این فانکش باید یا tran_id یا prefix باشد');
  ref_field := '';

  try
    LUserRef := False;

    var LSql := '''
      select ref_field from tran_setup
      where ref_name=?
      and ifnull(ref_field,'')<>''
    ''';
    LStmt := Connection.NewStatementPrepared(LSql, True);
    LStmt.BindTextU(1, ARefName);
    LStmt.ExecutePrepared;

    if LStmt.Step() then
    begin
      ref_field := LStmt.ColumnUtf8('ref_field');
      ref_value := GetFieldValue(AFields, ref_field);

      LStmt.ReleaseRows;

      LSql := '''
        select * from tran_setup
        where ref_name=?
        and ref_value=?
      ''';
      LStmt := Connection.NewStatementPrepared(LSql, True);
      LStmt.BindTextU(1, ARefName);
      LStmt.BindTextU(2, ref_value);
      LStmt.ExecutePrepared;

      LUserRef := True;
      if not LStmt.Step() then
      begin
        LStmt.ReleaseRows;

        LSql := '''
          select * from tran_setup
          where ref_name=?
          and ifnull(ref_value,'')=''
        ''';
        LStmt := Connection.NewStatementPrepared(LSql, True);
        LStmt.BindTextU(1, ARefName);
        LStmt.ExecutePrepared;

        LUserRef := False;
      end;
    end
    else
    begin
      LSql := '''
        select * from tran_setup
        where ref_name=?
      ''';
      LStmt := Connection.NewStatementPrepared(LSql, True);
      LStmt.BindTextU(1, ARefName);
      LStmt.ExecutePrepared;

      LUserRef := False;
    end;
    if not LStmt.Step(True) then
      raise ESynException.Create('برای ' + ARefName +
        ' در جدول tran_setup رکوردی وجود ندارد');
    key_str := LStmt.ColumnUtf8('key_str');
    tran_field := LStmt.ColumnUtf8('tran_field');
    tran_table := LStmt.ColumnUtf8('tran_table');
    check_seq_len := LStmt.ColumnUtf8('check_seq_len') = 'y';

    if key_str = '' then
      raise ESynException.Create('برای ' + ARefName +
        ' در جدول tran_setup فیلد key_str پر نشده است');
    if tran_field = '' then
      raise ESynException.Create('برای ' + ARefName +
        ' در جدول tran_setup فیلد tran_field پر نشده است');
    if tran_table = '' then
      raise ESynException.Create('برای ' + ARefName +
        ' در جدول tran_setup فیلد tran_table پر نشده است');


    LSql := '''
      select count(*) c from information_schema.columns a
      where a.table_schema=?
      and a.table_name=?
      and a.column_name=?
    ''';
    LStmt := Connection.NewStatementPrepared(LSql, True);
    LStmt.BindTextU(1, Connection.Properties.DatabaseName);
    LStmt.BindTextU(2, tran_table);
    LStmt.BindTextU(3, tran_field);
    LStmt.ExecutePrepared;

    LStmt.Step();
    if not LStmt['c'] = 0 then
    begin
      raise ESynException.Create('برای ' + ARefName +
        ' در جدول تنظیم عملیات "فیلد کدی" اشتباه می باشد، چنین فیلدی در جدول ' + tran_table + ' وجود ندارد ');
    end;

    p1 := 0;
    prefix := '';
    no_prefix := False;
    x := 1;
    seq := 0;
    repeat
      p2 := PosEx(seprator, key_str, p1 + 1);
      if p2 = 0 then
      begin
        p2 := length(key_str) + 1;
        x := 0;
      end;
      Word := copy(key_str, p1 + 1, p2 - p1 - 1);
      if copy(LowerCase(Word), 1, 3) <> 'seq' then
        prefix := prefix + GetWordData(LowerCase(Word), ARefName, AYear, ASiteCode, db_prefix, field, AFields);

      if copy(LowerCase(Word), 1, 3) = 'seq' then
      begin
        seq := StrToInt(GetWordData(LowerCase(Word), ARefName, AYear, ASiteCode, db_prefix, field, AFields));
      end
      else if copy(LowerCase(Word), 1, 6) = 'substr' then
      begin
        p3 := pos(',', Word);
        field := copy(Word, 8, p3 - 7 - 1);
        p4 := PosEx(',', Word, p3 + 1);
        Lf := StrToInt(copy(Word, p3 + 1, p4 - p3 - 1));
        p3 := p4;
        p4 := length(Word);
        Lt := StrToInt(copy(Word, p3 + 1, p4 - p3 - 1));

        s1 := GetWordData(LowerCase(field), ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        prefix := prefix + copy(s1, Lf, Lt);
      end
      else if copy(LowerCase(Word), 1, 5) = 'right' then
      begin
        p3 := pos(',', Word);
        field := copy(Word, 7, p3 - 6 - 1);
        p4 := length(Word);
        Lf := StrToInt(copy(Word, p3 + 1, p4 - p3 - 1));

        s1 := GetWordData(LowerCase(field), ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        prefix := prefix + RightStr(s1, Lf);
      end
      else if copy(LowerCase(Word), 1, 4) = 'left' then
      begin
        p3 := pos(',', Word);
        field := copy(Word, 6, p3 - 5 - 1);
        p4 := length(Word);
        Lf := StrToInt(copy(Word, p3 + 1, p4 - p3 - 1));

        s1 := GetWordData(LowerCase(field), ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        prefix := prefix + LeftStr(s1, Lf);
      end
      else if copy(LowerCase(Word), 1, 3) = 'if(' then
      begin
        // if condition must be simple (single check)
        p3 := pos(',', Word);
        if_condition := copy(Word, 4, p3 - 4); // group_level='1'
        p4 := PosEx(',', Word, p3 + 1);
        true_str := copy(Word, p3 + 1, p4 - p3 - 1); // item_ser ,'1'
        p3 := length(Word);
        false_str := copy(Word, p4 + 1, p3 - p4 - 1); // grp_code_par
        p3 := pos('=', if_condition);
        field := trim(copy(if_condition, 1, p3 - 1)); // group_level
        p4 := length(if_condition);
        if_condition := copy(if_condition, p3 + 1, p4 - p3);
        // 1,is_active,site_code

        field := GetWordData(field, ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        if_condition := GetWordData(if_condition, ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        s1 := true_str;
        s2 := false_str;
        true_str := GetWordData(true_str, ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        false_str := GetWordData(false_str, ARefName, AYear, ASiteCode, db_prefix, field, AFields);
        if copy(LowerCase(s1), 1, 3) = 'seq' then
        begin
          if field = if_condition then
            seq := StrToInt(true_str)
          else
          begin
            if copy(LowerCase(s2), 1, 3) = 'seq' then
              seq := StrToInt(false_str)
            else
              prefix := prefix + false_str;
          end;
        end
        else // if copy(LowerCase(s1),1,3) <> 'seq' then
        begin
          if field = if_condition then
            prefix := prefix + true_str
          else
          begin
            if copy(LowerCase(s2), 1, 3) = 'seq' then
              seq := StrToInt(false_str)
            else
              prefix := prefix + false_str;
          end;
        end;
      end
      else if copy(LowerCase(Word), 1, 11) = 'empty_order' then
      begin
        p3 := 12;
        p4 := pos(',', Word);
        if p4 = 0 then
        begin
          raise ESynException.Create('برای ' + ARefName +
            ' عبارت کلید درست تعریف نشده است');
        end;
        while p4 > 0 do
        begin
          field := copy(Word, p3 + 1, p4 - p3 - 1);
          if field = '' then
            break;
          if AFields = nil then
          begin
            raise ESynException.Create('در نظیم عملیات فیلدی با نام ' + field +
              '  استفاده شده است ولی dataset برابر nil می باشد' + #13#10 +
              'راه حل :' +
              'احتمالا در تنظیم عملیات اشتباه تایپی وجود دارد و یا نرم افزار اشکال دارد');
          end;
          if not DataSetHasField(AFields, field) then
          begin
            raise ESynException.Create('فیلد ' + field +
              ' که در "تنظیم عملیات" استفاده شده ، در جدول مورد نظر وجود ندارد '
              + #13#10 + 'مرجع : ' + ARefName);
          end;
          if GetFieldValue(AFields ,field) <> '' then
          begin
            prefix := prefix + GetFieldValue(AFields ,field);
            break;
          end;
          p3 := p4;
          p4 := PosEx(',', Word, p3 + 1);
          if p4 = 0 then
            p4 := length(Word);
        end;
      end
      else if copy(LowerCase(Word), 1, 9) = 'no_prefix' then
      begin
        // skip no_prefix
        no_prefix := True;
      end;
      p1 := p2;
    until x = 0;
    p1 := length(prefix);
    if AResultType = 'tran_id' then
    begin
      LSql := 'select seq_fr from tran_setup_begin ' +
        'where ref_name=''' + ARefName + '''';
      if ref_field <> '' then
      begin
        LSql := LSql + ' and ref_field=''' + ref_field + '''';
        LSql := LSql + ' and ref_value=''' + ref_value + '''';
      end;
      LSql := LSql + ' and prefix=''' + prefix + '''';

      LStmt := Connection.NewStatementPrepared(LSql, True);
      LStmt.ExecutePrepared;

      seq_fr := '';
      if LStmt.Step() then
        seq_fr := LStmt.ColumnUtf8('seq_fr');

      result := GetNewTranId(Connection, tran_table, tran_field, prefix, seq_fr, ref_field, ref_value,
        p1 + seq, check_seq_len, no_prefix, ADB);
    end
    else if AResultType = 'prefix' then
      result := prefix;
    result := UpperCase(result);
  finally
  end;
end;

class function TTranId.GetTranId<T>(const ARecord: T; Connection: TSqlDBConnection; AYear, ARefName, ASiteCode,
  AResultType: string; ADB: string): string;
var
  LFields: TFieldValues;
begin
  LFields := TTranId.RecordToFieldValues<T>(ARecord);
  Result := TTranId.GetTranId(Connection, AYear, ARefName, ASiteCode,
    AResultType, LFields, ADB);
end;

class function TTranId.IsTranIdAuto(Connection: TSqlDBConnection; ARefName: string): Boolean;
var
  LStmt: ISQLDBStatement;
  LSql: RawUtf8;
begin
  LSql := '''
    select sum(if(auto='system',1,0)) c from tran_setup
    where ref_name=?
  ''';
  LStmt := Connection.NewStatementPrepared(LSql, True);
  LStmt.BindTextU(1, ARefName);
  LStmt.ExecutePrepared;

  if not LStmt.Step() then
  begin
    raise EMyError.Create(ARefName + ' در جدول trab_setup وجود ندارد');
  end
  else
  begin
    Result := LStmt['c'] > 0;
  end;
end;

class function TTranId.GetNewTranId(Connection: TSqlDBConnection; const ATable, ATranField, APrefix, ASeqFr, ARefField, ARefValue: string;
  const ALen: Integer; const ACheckSeqLen, ANoPrefix: Boolean;
  ADB: string = ''): string;
var
  len_prefix, len_seq: Integer;
  LLenField: Integer;
  LStmt: ISQLDBStatement;
begin
  if ADB = '' then
    ADB := Connection.Properties.DatabaseNameSafe;
  len_prefix := length(APrefix);
  len_seq := ALen - len_prefix;
  try
    var LSql := '''
      select CHARACTER_MAXIMUM_LENGTH,a.DATA_TYPE from information_schema.columns a
      where a.table_schema=?
      and a.table_name=?
      and a.column_name=?
    ''';

    LStmt := Connection.NewStatementPrepared(LSql, True);
    var LDatabsase := Connection.Properties.DatabaseNameSafe;
    LStmt.BindTextU(1, LDatabsase);
    LStmt.BindTextU(2, ATable);
    LStmt.BindTextU(3, ATranField);
    LStmt.ExecutePrepared;

    LStmt.Step();

    if SameText(LStmt.ColumnUtf8('DATA_TYPE'),'int') or
       SameText(LStmt.ColumnUtf8('DATA_TYPE'),'bigint') or
       SameText(LStmt.ColumnUtf8('DATA_TYPE'),'tinyint') or
       SameText(LStmt.ColumnUtf8('DATA_TYPE'),'smallint') then
      LLenField := 10
    else
      LLenField := LStmt.ColumnInt('CHARACTER_MAXIMUM_LENGTH');

    LSql := 'select max(concat(substr(' + ATranField + ',1,' + inttostr(len_prefix) + '),';
    LSql := LSql + #13#10 + 'lpad(substr( ' + ATranField + ',' + inttostr(len_prefix + 1) + ',';
    LSql := LSql + #13#10 + 'length(' + ATranField + ') - ' + inttostr(len_prefix) + '),12,''0''))) max_id from ' + ADB + '.' + ATable;
    LSql := LSql + #13#10 + 'where ' + ATranField + ' <> ''NA''';

    if ACheckSeqLen then //14000131 moved from below if to here
      LSql := LSql + #13#10 + 'and length(' + ATranField + ')=' + ALen.ToString;

    if trim(APrefix) <> '' then
    begin
      LSql := LSql + #13#10 + 'and substr(' + ATranField + ',1,' + len_prefix.ToString + ')=''' + APrefix + '''';
      LSql := LSql + #13#10 + 'and locate(substr(' + ATranField + ',' + IntToStr(len_prefix + 1) + ',1),''0123456789'')>0';
    end;
    if (ARefField <> '') and (ATable = 'fin_invoice') then
    begin
      LSql := LSql + #13#10 + 'and ' + ARefField + '=''' + ARefValue + '''';
    end;

    LStmt := Connection.NewStatementPrepared(LSql, True);
    LStmt.ExecutePrepared;
    LStmt.Step();

    if LStmt.ColumnNull('max_id') then
    begin
      result := APrefix;
      if len_seq > 0 then
      begin
        if ASeqFr <> '' then
          result := result + TUtils.add_zero(ASeqFr, len_seq, '0', 'b')
        else
          result := result + TUtils.add_zero('1', len_seq, '0', 'b');
      end;
    end
    else
    begin
      result := copy(LStmt.ColumnUtf8('max_id'), len_prefix + 1,
        length(LStmt.ColumnUtf8('max_id')) - len_prefix);
      result := inttostr(StrToInt(result) + 1);
      if ACheckSeqLen then
      begin
        if length(TUtils.add_zero(result, len_seq, '0', 'b')) <> len_seq then
          raise ESynException.Create
            ('برای این کد شمارنده پر شده است ، امکان ایجاد کد جدید وجود ندارد ، برای رفع مشکل با پشتیبانی شرکت آریا خبره شریف تماس بگیرید'
            + #13#10 + 'table:' + ATable + #13#10 + 'tran_field:' + ATranField
            + #13#10 + 'prefix:' + APrefix);
      end;
      if ANoPrefix then
        result := TUtils.add_zero(result, len_seq, '0', 'b')
      else
      begin
        if len_seq > 0 then
          result := APrefix + TUtils.add_zero(result, len_seq, '0', 'b')
        else
          result := APrefix;
      end;
    end;

    if result.Length > LLenField then
    begin
      raise ESynException.Create('طول کد تولید شده از طول فیلد بیشتر می باشد' + #13#10#13#10 +
        'طول فیلد : ' + LLenField.ToString + #13#10 +
        'طول کد تولید شده : ' + result.Length.ToString + #13#10 +
        'کد تولید شده : '  + result);
    end;

  finally
  end;
end;

class function TTranId.RecordToFieldValues<T>(const ARecord: T): TFieldValues;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Field: TRttiField;
  Value: TValue;
  FieldValue: TFieldValue;
begin
  Result := nil;

  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));

    for Field in RttiType.GetFields do
    begin
      Value := Field.GetValue(@ARecord);

      FieldValue.Name := Field.Name;
      FieldValue.Value := Value.AsVariant;

      Result := Result + [FieldValue];
    end;

  finally
    Context.Free;
  end;
end;

end.
