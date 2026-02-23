unit CRUD;

interface

uses
  System.SysUtils,
  ZClasses,

  mormot.core.base,
  mormot.db.sql,
  mormot.core.interfaces,
  mormot.core.os,
  mormot.soa.server,
  mormot.rest.server,
  mormot.crypt.jwt,
  mormot.core.json,

  Passak.Exceptions,
  utils.common.functions,
  ErrorHandling,
  DBO;

type
  TCRUD = class
  private
    class function HandleException<T>(ARecordObj: T; E: Exception; AConnection: TSqlDBConnection): TServiceCustomAnswer; static;
  public
    class function InsertRecord<T>(ARecordObj: T; AConnection: TSqlDBConnection;
      out UpdateCount: Integer; const return_inserted_record: Boolean): TServiceCustomAnswer;
    class function UpdateRecord<T>(AOldCode: RawUtf8; ARecordObj: T; AConnection: TSqlDBConnection; out UpdateCount: Integer): TServiceCustomAnswer;
    class function DeleteRecord<T>(var ARecordObj: T; const ASql: RawUtf8; const params: array of const; AConnection: TSqlDBConnection;
      return_deleted_record: Boolean; out UpdateCount: Integer): TServiceCustomAnswer;
  end;

implementation

class function TCRUD.InsertRecord<T>(ARecordObj: T; AConnection: TSqlDBConnection;
  out UpdateCount: Integer; const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LSql: RawUtf8;
  LParams: TTVarRecDynArray;
  LPrimaryKeys: TTVarRecDynArray;
  LogonName: RawUtf8;
  LJson: RawUtf8;
begin
  try
    if Assigned(ServiceRunningContext.Request.JwtContent) then
      LogonName := ServiceRunningContext.Request.JwtContent.reg[jrcIssuer]
    else
      LogonName := 'admin'; // for testing only if ByPassAutuentication is True

    LSql := TUtils.GenerateInsertSQL<T>(ARecordObj);

    TUtils.FillAddUserAndDate(ARecordObj, LogonName);

    LParams := TUtils.GenerateParameter<T>(ARecordObj, False, null);
    try
      UpdateCount := AConnection.Properties.ExecuteNoResult(LSql, LParams);

      if return_inserted_record then
      begin
        LPrimaryKeys := TDBFunctions.GetPrimaryAsParams<T>(ARecordObj);
        LJson := TDBFunctions.FillRecordFromDb<T>(ARecordObj, LPrimaryKeys, AConnection); //we get record value after insert
      end
      else
      begin
        LJson := TErrorDTo.CreateErrorJsonData('1','اضافه شد');
      end;

      Result.Status := HTTP_SUCCESS;
      Result.Content := LJson;
    finally
      TUtils.CleanupVarRecArray(LParams);
    end;
  except
    on E: EZSQLException do
    begin
      Result := HandleException<T>(ARecordObj, E, AConnection);
    end
    else
      raise;
  end;
end;

class function TCRUD.UpdateRecord<T>(AOldCode: RawUtf8; ARecordObj: T; AConnection: TSqlDBConnection;
  out UpdateCount: Integer): TServiceCustomAnswer;
var
  LSql: RawUtf8;
  LParams: TTVarRecDynArray;
  LogonName: RawUtf8;
begin
  try
    if Assigned(ServiceRunningContext.Request.JwtContent) then
      LogonName := ServiceRunningContext.Request.JwtContent.reg[jrcIssuer]
    else
      LogonName := 'admin'; // for testing only

    LSql := TUtils.GenerateUpdateSQL<T>(ARecordObj);

    TUtils.FillChgUserAndDate(ARecordObj, LogonName);

    LParams := TUtils.GenerateParameter<T>(ARecordObj, True, AOldCode);
    try
      UpdateCount := AConnection.Properties.ExecuteNoResult(LSql, LParams);

      Result.Status := HTTP_SUCCESS;
      Result.Content := TUtils.AddCommonHeaderToJSon('[]', Result.Status);
    finally
      TUtils.CleanupVarRecArray(LParams);
    end;
  except
    on E: EZSQLException do
    begin
      Result := HandleException<T>(ARecordObj, E, AConnection);
    end
    else
      raise;
  end;
end;

class function TCRUD.DeleteRecord<T>(var ARecordObj: T; const ASql: RawUtf8; const Params: array of const; AConnection: TSqlDBConnection;
  return_deleted_record: Boolean; out UpdateCount: Integer): TServiceCustomAnswer;
var
  LJson: RawUtf8;
begin
  try
    if return_deleted_record then
      LJson := TDBFunctions.FillRecordFromDb<T>(ARecordObj, Params, AConnection) //first I got record then delete it
    else
      LJson := TErrorDTo.CreateErrorJsonData('1','رکورد مورد نظر حذف شد');

    UpdateCount := AConnection.Properties.ExecuteNoResult(ASql, Params);

    if UpdateCount = 0 then
    begin
      raise ENoRecord.Create('رکوردی برای حذف یافت نشد');
    end;

    Result.Status := HTTP_SUCCESS;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
  except
    on E: EZSQLException do
    begin
      Result := HandleException<T>(ARecordObj, E, AConnection);
    end
    else
      raise;
  end;
end;

class function TCRUD.HandleException<T>(ARecordObj: T; E: Exception; AConnection: TSqlDBConnection): TServiceCustomAnswer;
begin
  // Cannot delete or update a parent row: a foreign key constraint fails
  //(`passak_utf`.`scm_sorder_cust_item`, CONSTRAINT `scm_sorder_cust_item_fk1`
  //FOREIGN KEY (`sale_order`, `sorder_line_no`) REFERENCES `scm_sorder_det` (`sale_order`, `line_no`) ON UPDATE CASCADE)
  if E is EZSQLException then
  begin
    if EZSQLException(E).ErrorCode = 1451 then
    begin
      var LForeignKeyInfo := TErrorHandling.ParseMySQLForeignKeyError(E.Message);
      var LTableDescr := TDBFunctions.GetTableFieldValue(AConnection, 'db_tables', 'table_name=?', [LForeignKeyInfo.ChildTable], '', 'descr');
      //LForeignKeyInfo.ParentFields[0]
      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'در جدول ' + LTableDescr + ' استفاده شده و قابل حذف نمی باشد ' + #13#10 +
        'ClassName : ' + E.ClassName);
      Result.Status := HTTP_BADREQUEST;
      Result.Content := ErrorJson;
    end
    //Cannot add or update a child row: a foreign key constraint fails
    //(`passak_utf`.`scm_customer`, CONSTRAINT `scm_customer_fk1`
    //FOREIGN KEY (`acc_code_ar`) REFERENCES `fin_accounts` (`acc_code`) ON UPDATE CASCADE)
    else if EZSQLException(E).ErrorCode = 1452 then
    begin
      var LForeignKeyInfo := TErrorHandling.ParseMySQLForeignKeyError(E.Message);
      var LTableDescr := TDBFunctions.GetTableFieldValue(AConnection, 'db_tables', 'table_name=?', [LForeignKeyInfo.ParentTable], '', 'descr');
      var LRefFieldsDescr := '';
      var L := Length(LForeignKeyInfo.ChildFields);
      for var I := 0 to L - 1 do
      begin
        if LRefFieldsDescr <> '' then
          LRefFieldsDescr := LRefFieldsDescr + '،';

        LRefFieldsDescr := LRefFieldsDescr + TDBFunctions.GetTableFieldValue(AConnection, 'data_dic', 'table_name=? and field_name=?',
          [LForeignKeyInfo.ChildTable, LForeignKeyInfo.ChildFields[I]], '', 'caption') + ' (' + LForeignKeyInfo.ChildFields[I] + ')';
      end;
      if L > 1 then
        LRefFieldsDescr := 'فیلد های "' + LRefFieldsDescr + '"'
      else
        LRefFieldsDescr := 'فیلد ' + LRefFieldsDescr;

      var ErrorJson := TErrorDTO.CreateErrorJson('1' , LRefFieldsDescr + ' در جدول ' + LTableDescr + ' وجود ندارد ' + #13#10 +
        'ClassName : ' + E.ClassName);
      Result.Status := HTTP_BADREQUEST;
      Result.Content := ErrorJson;
    end
    else if EZSQLException(E).ErrorCode = 1265 then // data truncated for column
    begin
      var LDataTruncatedInfo := TErrorHandling.ParseMySQLDataTruncatedError(E.Message);
      var LTableName := TUtils.GetTableName<T>(ARecordObj);
      var LFieldCaption := TDBFunctions.GetTableFieldValue(AConnection, 'data_dic', 'table_name=? and field_name=?',
        [LTableName, LDataTruncatedInfo.Field], '', 'caption');

      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'مقدار فیلد  ' + LFieldCaption + ' (' +
        LDataTruncatedInfo.Field + ')' + ' صحیح نمی باشد ' + #13#10 + 'ClassName : ' + E.ClassName);
      Result.Status := HTTP_BADREQUEST;
      Result.Content := ErrorJson;
    end
    else if EZSQLException(E).ErrorCode = 1406 then // data too long for column
    begin
      var LDataTruncatedInfo := TErrorHandling.ParseMySQLDataTooLongError(E.Message);
      var LTableName := TUtils.GetTableName<T>(ARecordObj);
      var LFieldCaption := TDBFunctions.GetTableFieldValue(AConnection, 'data_dic', 'table_name=? and field_name=?',
        [LTableName, LDataTruncatedInfo.Field], '', 'caption');

      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'تعداد کاراکتر فیلد ' + LFieldCaption + ' (' +
        LDataTruncatedInfo.Field + ')' + ' بیشتر از فضای در نظر گرفته شده می باشد ' + #13#10 +  'ClassName : ' + E.ClassName);
      Result.Status := HTTP_BADREQUEST;
      Result.Content := ErrorJson;
    end
    else if EZSQLException(E).ErrorCode = 1048 then // Column 'add_date' cannot be null Error_Code: 1048
    begin
      var LFieldCannotBeNullColumn := TErrorHandling.ParseMySQLDataCanNotBeNullError(E.Message);
      var LTableName := TUtils.GetTableName<T>(ARecordObj);
      var LFieldCaption := TDBFunctions.GetTableFieldValue(AConnection, 'data_dic', 'table_name=? and field_name=?',
        [LTableName, LFieldCannotBeNullColumn], '', 'caption');

      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'فیلد ' + LFieldCaption + ' (' +
        LFieldCannotBeNullColumn + ')' + ' باید وارد شود ' + #13#10 +  'ClassName : ' + E.ClassName);
      Result.Status := HTTP_BADREQUEST;
      Result.Content := ErrorJson;
    end;
  end;
end;

end.
