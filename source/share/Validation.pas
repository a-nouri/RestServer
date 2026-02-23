unit Validation;

interface

uses
  System.SysUtils,
  System.Rtti,
  System.Variants,
  System.StrUtils,
  Vcl.Clipbrd,

  mormot.db.sql,
  mormot.db.core,

  StoM,
  attributes,
  Passak.Exceptions,
  DBO,
  Passak.Consts;

type
  TValidation = class
  private
    class function FormatValueForSQL(const AValue: TValue; AFieldType: TRttiType): string; static;
    class function IsMormotNullableType(AType: TRttiType): Boolean; static;
  public
    class function ValidateModel<T>(const ARecord: T; ADbConn: TSqlDBConnection): Boolean;
    //class function ValidateRecord<T>(const ARecord: T; ADbConn: TSqlDBConnection): Boolean;
  end;

implementation

class function TValidation.ValidateModel<T>(const ARecord: T; ADbConn: TSqlDBConnection): Boolean;
var
  Context: TRttiContext;
  RttiType: TRttiType;
  Field: TRttiField;
  Attr: TCustomAttribute;
  TableName: string;
  Value: TValue;
  ValueString: string;
  LFormattedValue: string;
  LWhere: string;
  LSql: string;
  LParentTable: string;
  LFieldNames: TArray<string>;
  LFieldNamesParent: TArray<string>;
  LCaptions: string;
  LTableDescr: string;
  dbStmt: ISqlDBStatement;
begin
  Result := False;
  Context := TRttiContext.Create;
  try
    RttiType := Context.GetType(TypeInfo(T));

    TableName := '';
    for Attr in RttiType.GetAttributes do
    begin
      if Attr is TableNameAttribute then
      begin
        TableName := TableNameAttribute(Attr).TableName;
        Break;
      end;
    end;
    if TableName = '' then
      raise Exception.Create('نام جدول در تعریف entity مربوط به جدول فراموش شده است');

    for Attr in RttiType.GetAttributes do
    begin
      if ForeignKeyUse = fkUseModel then
      begin
        if Attr is ForeignKeyAttribute then
        begin
          LParentTable := ForeignKeyAttribute(Attr).ParentTable;
          LFieldNames := ForeignKeyAttribute(Attr).FieldNames;
          LFieldNamesParent := ForeignKeyAttribute(Attr).FieldNamesParent;
          LWhere := '';
          LCaptions := '';
          LTableDescr := TDBFunctions.GetTableFieldValue(ADbConn, 'db_tables', 'table_name=?',
                [LParentTable], '', 'descr');

          for var I := 0 to High(LFieldNames) do
          begin
            Field := RttiType.GetField(LFieldNames[I]);
            if Field <> nil then
            begin
              Value := Field.GetValue(@ARecord);
              if (Value.AsVariant = null) or
                 (Value.AsVariant = Unassigned) then
              begin
                Break; //?????
              end;

              LFormattedValue := FormatValueForSQL(Value, Field.FieldType);
              if LWhere <> '' then
                LWhere := LWhere + ' and ';
              LWhere := LWhere + LFieldNamesParent[I] + '=' + LFormattedValue;
              if LCaptions <> '' then
                LCaptions := LCaptions + '،';
              LCaptions := LCaptions + TDBFunctions.GetTableFieldValue(ADbConn, 'data_dic', 'table_name=? and field_name=?',
                [TableName,LFieldNames[I]], '', 'caption');
            end;
          end;
          LSql := '';
          if LWhere <> '' then
            LSql := 'select count(*) c from ' + LParentTable + ' where ' + LWhere
          else
            Continue;

          dbStmt := ADbConn.NewStatementPrepared(LSql, True);
          dbStmt.ExecutePrepared;
          if dbStmt.Step() then
          begin
            if dbStmt['c'] = 0 then
            begin
              raise EForeignKeyError.Create('"' + LCaptions + '" در جدول "' + LTableDescr + '" وجود ندارد');
            end;
          end;
        end;
      end;
    end;

    for Field in RttiType.GetFields do
    begin
      Value := Field.GetValue(@ARecord);
      if (Value.AsVariant = Unassigned) or
         (Value.AsVariant = Null) then
        ValueString := ''
      else
        ValueString := VarToStr(Value.AsVariant);
      
      for Attr in Field.GetAttributes do
      begin
        if Attr is IsJalaliDateAttribute then
        begin
          if Value.IsType<Variant> then
          begin
            if Value.AsVariant = null then
            begin
              if not IsMormotNullableType(Field.FieldType) then
              begin
                var LCaption := TDBFunctions.GetTableFieldValue(ADbConn, 'data_dic', 'table_name=? and field_name=?',
                  [TableName,Field.Name], '', 'caption');
                if not TStoM.DateCheck(ValueString, nil, False) then
                  raise EDateError.Create('فیلد ' + LCaption + ' باید وارد شود');
              end
              else
                Continue;
            end;
          end;

          if ValueString <> '' then
          begin
            var LCaption := TDBFunctions.GetTableFieldValue(ADbConn, 'data_dic', 'table_name=? and field_name=?',
              [TableName,Field.Name], '', 'caption');
            if not TStoM.DateCheck(ValueString, nil, False) then
              raise EDateError.Create('تاریخ صحیح نمی باشد' + sLineBreak + ' فیلد : ' + LCaption);
          end;
        end
        else if Attr is MaxAttribute then
        begin
          if Value.AsVariant = null then
            Continue;
          var LMax := MaxAttribute(Attr).Max;
          if Value.AsVariant > LMax then
          begin
            var LCaption := TDBFunctions.GetTableFieldValue(ADbConn, 'data_dic', 'table_name=? and field_name=?',
              [TableName,Field.Name], '', 'caption');
            raise EDateError.Create('مقدار فیلد ' + LCaption + ' نباید از ' + LMax.ToString + ' بیشتر باشد');
          end;
        end
        else if Attr is MinAttribute then
        begin
          if Value.AsVariant = null then
            Continue;
          var LMin := MinAttribute(Attr).Min;
          if Value.AsVariant < LMin then
          begin
            var LCaption := TDBFunctions.GetTableFieldValue(ADbConn, 'data_dic', 'table_name=? and field_name=?',
              [TableName,Field.Name], '', 'caption');
            raise EDateError.Create('مقدار فیلد ' + LCaption + ' نباید از ' + LMin.ToString + ' کمتر باشد');
          end;
        end
        else if Attr is LengthAttribute then
        begin
          var LLength := LengthAttribute(Attr).Length;
          if Length(ValueString) > LLength then
          begin
            var LCaption := TDBFunctions.GetTableFieldValue(ADbConn, 'data_dic', 'table_name=? and field_name=?',
              [TableName,Field.Name], '', 'caption');
            raise EDateError.Create('تعداد کاراکترهای ' + LCaption + ' نباید از ' + LLength.ToString + ' بیشتر باشد');
          end;
        end
        else if Attr is CodeGenAttribute then
        begin
          var RefName := CodeGenAttribute(Attr).RefName;
          var LAuto := TDBFunctions.GetTableFieldValue(ADbConn, 'tran_setup', 'ref_name=?',
            [RefName], '', 'auto');// داستان دارد باید بر اساس refvalue خوب نوشته شود
        end;
      end;
    end;
    Result := True;
  finally
    Context.Free;
  end;
end;

class function TValidation.FormatValueForSQL(const AValue: TValue; AFieldType: TRttiType): string;
begin
  case AFieldType.TypeKind of
    tkInteger, tkInt64:
      Result := AValue.AsString;
    tkFloat:
      begin
        if AFieldType.Handle = TypeInfo(TDateTime) then
          Result := '''' + FormatDateTime('yyyy-mm-dd hh:nn:ss', AValue.AsExtended) + ''''
        else
          Result := StringReplace(AValue.AsString, ',', '.', [rfReplaceAll]); // Ensure decimal point
      end;
    tkEnumeration:
      begin
        if AFieldType.Handle = TypeInfo(Boolean) then
          Result := IfThen(AValue.AsBoolean, '1', '0')
        else
          Result := AValue.AsString;
      end;
    tkString, tkLString, tkWString, tkUString:
      begin
        var LStringValue := AValue.AsString;
        Result := '''' + StringReplace(LStringValue, '''', '''''', [rfReplaceAll]) + '''';
      end;
    else
      var LStringValue := AValue.AsString;

    Result := '''' + StringReplace(LStringValue, '''', '''''', [rfReplaceAll]) + '''';
  end;
end;

class function TValidation.IsMormotNullableType(AType: TRttiType): Boolean;
begin
  if AType.TypeKind <> tkVariant then
    Exit(False);

  if (AType.Handle = TypeInfo(TNullableUtf8Text)) or
     (AType.Handle = TypeInfo(TNullableInteger)) or
     (AType.Handle = TypeInfo(TNullableBoolean)) or
     (AType.Handle = TypeInfo(TNullableDateTime)) or
     (AType.Handle = TypeInfo(TNullableCurrency)) or
     (AType.Handle = TypeInfo(TNullableTimeLog)) or
     (AType.Handle = TypeInfo(TNullableFloat)) then
    Exit(True)
  else
    Exit(False);
end;

end.
