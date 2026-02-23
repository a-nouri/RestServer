unit Service.SaleOrder;

interface

uses
  System.SysUtils,
  Dialogs,
  Clipbrd,

  mormot.soa.server,
  mormot.orm.core,
  mormot.core.base,
  mormot.rest.sqlite3,
  mormot.db.sql,
  mormot.orm.base,
  mormot.rest.server,
  mormot.rest.core,
  mormot.core.os,
  mormot.core.variants,
  mormot.core.text,
  mormot.soa.core,
  mormot.crypt.jwt,
  mormot.db.core,
  mormot.core.interfaces,

  Intf.SaleOrder,
  Model.SaleOrder,
  utils.common.functions,
  utils.TranId,
  Passak.Exceptions,
  CRUD,
  Validation,
  info;

type
  TSaleOrderService = class(TInfo, ISaleOrderService)
  private
  public
    constructor Create; overload;

    function GetSaleOrderInfo(): TServiceCustomAnswer;
    function GetSaleOrderDetInfo(): TServiceCustomAnswer;

    function GetSaleOrderList(): TServiceCustomAnswer;
    function GetSaleOrderByCode(const cust_code: RawUtf8): TServiceCustomAnswer;

    function GetSaleOrderDetListByCode(const sale_order: string): TServiceCustomAnswer;

    function GetSaleOrderDocumentList: TServiceCustomAnswer;

    function InsertSaleOrder(const sale_order: TSaleOrder; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleteSaleOrder(const code: RawUtf8; const return_deleted_record: Boolean): TServiceCustomAnswer;
    function UpdateSaleOrder(const old_code: RawUtf8; const sale_order: TSaleOrder): TServiceCustomAnswer;

    function InsertSaleOrderDet(const sale_order_det: TSaleOrderDet; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleterSaleOrderDet(const code: RawUtf8; line_no: Integer; const return_deleted_record: Boolean): TServiceCustomAnswer;
    function UpdateSaleOrderDet(const old_code: RawUtf8; const sale_order_det: TSaleOrderDet): TServiceCustomAnswer;

    function InsertDocument(const sale_order_document: TSaleOrderDocument; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function UpdateDocument(const old_code: RawUtf8; const sale_order_document: TSaleOrderDocument): TServiceCustomAnswer;

    function InsertDocuments(const sale_order_documents: TSaleOrderDocumentArray; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleterDocuments(const code: RawUtf8): TServiceCustomAnswer;
    function UpdateDocuments(const old_code: RawUtf8; const sale_order_documents: TSaleOrderDocumentArray): TServiceCustomAnswer;

    function GetNewCode(): TServiceCustomAnswer;
  published
    procedure testCallBack(Ctxt: TRestServerUriContext);
  end;

implementation

constructor TSaleOrderService.Create;
begin
  //fDbConnection := aProps;
  inherited Create;
end;

function TSaleOrderService.GetNewCode(): TServiceCustomAnswer;
var
  LDocDict: IDocDict;
  LSaleOrder: TSaleOrder;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  var Code := TTranId.GetTranId(LDBConn,'','scm_customer','S01','tran_id',nil, '');
  LDocDict := DocDict();
  LDocDict.S['Code'] := Code;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LDocDict.Json, Result.Status);
end;

function TSaleOrderService.GetSaleOrderInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('scm_sorder');
end;

function TSaleOrderService.GetSaleOrderDetInfo: TServiceCustomAnswer;
begin
   Result := GetInfo('scm_sorder_det');
end;

function TSaleOrderService.GetSaleOrderList(): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  if not GetConnection(LDBConn) then
  begin
    Result.Status := 200;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
    Exit;
  end;

  LJson := '';

  dbStmt := LDBConn.NewStatementPrepared('select * from scm_sorder', True);
  if {compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);

  if LRowCount > 0 then
  begin
    Result.Status := HTTP_SUCCESS;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
  end
  else
    raise ENoRecord.Create('رکوردی وجود ندارد');
end;

function TSaleOrderService.GetSaleOrderByCode(const cust_code: RawUtf8): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LJson := '';

  dbStmt := LDBConn.NewStatementPrepared('select * from scm_sorder where sale_order=?', True);
  dbStmt.BindTextU(1, cust_code);
  LRowCount := 0;
  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);

  dbStmt.ReleaseRows;

  if LRowCount > 0 then
  begin
    Result.Status := HTTP_SUCCESS;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
  end
  else
    raise ENoRecord.Create('رکوردی وجود ندارد');
end;

function TSaleOrderService.GetSaleOrderDetListByCode(const sale_order: string): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LJson := '';

  dbStmt := LDBConn.NewStatementPrepared('select * from scm_sorder_det where sale_order=?', True);
  dbStmt.BindTextU(1, sale_order);
  if {compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);
  dbStmt.ReleaseRows;

  if LRowCount > 0 then
  begin
    Result.Status := HTTP_SUCCESS;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
  end
  else
    raise ENoRecord.Create('رکوردی وجود ندارد');
end;

function TSaleOrderService.GetSaleOrderDocumentList: TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LJson := '';

  dbStmt := LDBConn.NewStatementPrepared('select * from scm_sorder', True);
  if {compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);
  dbStmt.ReleaseRows;

  if LRowCount > 0 then
  begin
    Result.Status := HTTP_SUCCESS;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
  end
  else
    raise ENoRecord.Create('رکوردی وجود ندارد');
end;

function TSaleOrderService.InsertSaleOrder(const sale_order: TSaleOrder; const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LUpdateCount: Integer;
  LSaleOrder: TSaleOrder;
  LDBConn: TSqlDBConnection;
begin
  LSaleOrder := sale_order;

  GetConnection(LDBConn);

  if TTranId.IsTranIdAuto(LDBConn, 'scm_sorder') then
  begin
    if LSaleOrder.sale_order <> Null then
    begin
      Result.Status := HTTP_BADREQUEST;
      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'شماره سفارش بصورت اتوماتیک تولید می شود، شماره سفارش باید خالی باشد');
      Result.Content := ErrorJson;

      Exit;
    end;
    LSaleOrder.sale_order := TTranId.GetTranId<TSaleOrder>(LSaleOrder ,LDBConn, '', 'scm_sorder', LSaleOrder.site_code, 'tran_id');
  end;

  Result := TCRUD.InsertRecord<TSaleOrder>(LSaleOrder, LDBConn, LUpdateCount, return_inserted_record);
  Result.Content := TUtils.AddCommonHeaderToJSon(Result.Content, Result.Status);
end;

function TSaleOrderService.InsertSaleOrderDet(const sale_order_det: TSaleOrderDet; const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LUpdateCount: Integer;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  Result := TCRUD.InsertRecord<TSaleOrderDet>(sale_order_det, LDBConn, LUpdateCount, return_inserted_record);
  Result.Content := TUtils.AddCommonHeaderToJSon(Result.Content, Result.Status);
end;

function TSaleOrderService.InsertDocument(const sale_order_document: TSaleOrderDocument; const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LUpdateCount: Integer;
  LSaleOrder: TSaleOrder;
  LDetJson: RawUtf8;
  LHeaderJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LDBConn.StartTransaction;
  try
    LSaleOrder := sale_order_document.SaleOrder;

    if TTranId.IsTranIdAuto(LDBConn, 'scm_sorder') then
    begin
      if LSaleOrder.sale_order <> null then
      begin
        Result.Status := HTTP_BADREQUEST;
        var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'شماره سفارش بصورت اتوماتیک تولید می شود، شماره سفارش باید خالی باشد');
        Result.Content := ErrorJson;
        Exit;
      end;
      LSaleOrder.sale_order := TTranId.GetTranId<TSaleOrder>(LSaleOrder, LDBConn, '1404','scm_sorder', LSaleOrder.site_code, 'tran_id');
    end;

    if not TValidation.ValidateModel<TSaleOrder>(LSaleOrder, LDBConn) then
      Exit;

    Result := TCRUD.InsertRecord<TSaleOrder>(LSaleOrder, LDBConn, LUpdateCount, return_inserted_record);
    if Result.Status <> HTTP_SUCCESS then
    begin
      LDBConn.Rollback;
      Exit;
    end;
    LHeaderJson := Result.Content;

    //for LItem in sale_order_document.SaleOrderDet do
    LDetJson := '';
    for Var I := 0 to High(sale_order_document.SaleOrderDet) do
    begin
      sale_order_document.SaleOrderDet[I].sale_order := LSaleOrder.sale_order;

      if not TValidation.ValidateModel<TSaleOrderDet>(sale_order_document.SaleOrderDet[I], LDBConn) then
        Exit;

      Result := TCRUD.InsertRecord<TSaleOrderDet>(sale_order_document.SaleOrderDet[I], LDBConn, LUpdateCount, return_inserted_record);
      if LDetJson <> '' then
        LDetJson := LDetJson + ',';
      LDetJson := LDetJson + Result.Content;
      if Result.Status <> HTTP_SUCCESS then
      begin
        LDBConn.Rollback;
        Exit;
      end;
    end;
    if LDetJson <> '' then
      LDetJson := '"scm_sorder_det": [' + LDetJson + ']';

    if return_inserted_record then
      Result.Content := '{"scm_sorder": ' + LHeaderJson + ',' + LDetJson + '}';

    Result.Content := TUtils.AddCommonHeaderToJSon(Result.Content, Result.Status);

    LDBConn.Commit;
  except
    on E: Exception do
    begin
      LDBConn.Rollback;
      raise;
    end;
  end;
end;

function TSaleOrderService.InsertDocuments(const sale_order_documents: TSaleOrderDocumentArray;
  const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LSaleOrderDocument: TSaleOrderDocument;
  LHeader: TSaleOrder;
  LItem: TSaleOrderDet;
  LUpdateCount: Integer;
  LDetJson: RawUtf8;
  LHeaderJson: RawUtf8;
  LJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LDBConn.StartTransaction;
  try
    LJson := '';
    for var I := 0 to High(sale_order_documents) do
    begin
      LHeaderJson := '';
      LSaleOrderDocument := sale_order_documents[I];
      Result := TCRUD.InsertRecord<TSaleOrder>(LSaleOrderDocument.SaleOrder, LDBConn, LUpdateCount, return_inserted_record);
      if Result.Status <> HTTP_SUCCESS then
      begin
        LDBConn.Rollback;
        Exit;
      end;
      LHeaderJson := Result.Content;

      LDetJson := '';
      for Var J := 0 to High(LSaleOrderDocument.SaleOrderDet) do
      //for LItem in LSaleOrderDocument.SaleOrderDet do
      begin
        Result := TCRUD.InsertRecord<TSaleOrderDet>(LSaleOrderDocument.SaleOrderDet[J], LDBConn, LUpdateCount, return_inserted_record);
        if Result.Status <> HTTP_SUCCESS then
        begin
          LDBConn.Rollback;
          Exit;
        end;
        if LDetJson <> '' then
          LDetJson := LDetJson + ',';
        LDetJson :=  LDetJson + Result.Content;
      end;
      if LDetJson <> '' then
        LDetJson := '"scm_sorder_det" :[' + LDetJson + ']';
      LHeaderJson := '"scm_sorder": ' + LHeaderJson + ',' + LDetJson;

      if LJson <> '' then
        LJson := LJson + ',';
      LJson := LJson + LHeaderJson + LDetJson;
    end;
    if LJson <> '' then
      LJson := '{"docs": [' + LJson + ']}';
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
  except
    on E: Exception do
    begin
      LDBConn.Rollback;
      raise;
    end;
  end;
end;

function TSaleOrderService.DeleteSaleOrder(const code: RawUtf8; const return_deleted_record: Boolean): TServiceCustomAnswer;
var
  LUpdateCount: Integer;
  LSaleOrder: TSaleOrder;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  Result := TCRUD.DeleteRecord<TSaleOrder>(LSaleOrder ,'delete from scm_sorder where sale_order=?', [code], LDBConn,
    return_deleted_record, LUpdateCount);
end;

function TSaleOrderService.DeleterSaleOrderDet(const code: RawUtf8; line_no: Integer; const return_deleted_record: Boolean): TServiceCustomAnswer;
var
  LUpdateCount: Integer;
  LSaleOrderDet: TSaleOrderDet;
  LSql: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LSql := 'delete from scm_sorder_det where sale_order=? and line_no=?';

  Result := TCRUD.DeleteRecord<TSaleOrderDet>(LSaleOrderDet, LSql,
    [code, line_no], LDBConn, return_deleted_record, LUpdateCount);
end;

function TSaleOrderService.DeleterDocuments(const code: RawUtf8): TServiceCustomAnswer;
begin

end;

{procedure TSaleOrderService.Report1(var ASample: TOrmUserList);
var
  doc: Variant;
  User : TOrmUser;
  cnt: Integer;
begin
  doc := TRestServerDB(Self.Server).DB.ExecuteDocVariant('select * from user');
  cnt := doc._count;

  for var I := 0 to cnt - 1 do
  begin
    User := TOrmUser.Create;

    User.UserId := TDocVariantData(doc).Value[I].UserId;
    User.FName := TDocVariantData(doc).Value[I].FName;
    User.LName := TDocVariantData(doc).Value[I].LName;
    User.Password := TDocVariantData(doc).Value[I].Password;

    ObjArrayAdd(ASample, User);
  end;
end;}


procedure TSaleOrderService.testCallBack(Ctxt: TRestServerUriContext);
var
  InBody: RawUTF8;

  doc: Variant;
  cnt: Integer;
begin
  case Ctxt.Method of
   mGET:
    begin
        //Writeln('Error reading Record');
        //Ctxt.Error('Not found', HTTP_NOTFOUND);
        //Writeln('Record read OK');
      //Ctxt.Results([Ctxt['a']+Ctxt['b']]);
      //Ctxt.Results([Ctxt.InputDouble['a']+Ctxt.InputDouble['b']]);

      //doc := Self.DB.ExecuteDocVariant('select * from user limit 10');
      //Ctxt.ReturnsJson(doc);
      Ctxt.ReturnsJson(_ObjFast(['ver', '1']));
      //Ctxt.Returns('ok');

      //Ctxt.Results([UTF8ToString('{"a":1,"b":"2"}')]);
      //Ctxt.ReturnsJson('{"a":1,"b":"2"}');

    end;
  mPOST,
  mPUT:
    begin
      InBody := Ctxt.Call.InBody;
      //Writeln('Record created OK');
      Ctxt.Success(HTTP_CREATED);
      Ctxt.Returns('yes');

      //Writeln('Error creating Record');
      //Ctxt.Error('Bad Request', HTTP_BADREQUEST);
    end;
  mDELETE:
    Ctxt.Error('Forbidden', HTTP_FORBIDDEN);
  end;
end;

function TSaleOrderService.UpdateSaleOrder(const old_code: RawUtf8; const sale_order: TSaleOrder): TServiceCustomAnswer;
var
  sql: RawUtf8;
  Params: TTVarRecDynArray;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  sql := TUtils.GenerateUpdateSQL<TSaleOrder>(sale_order);
  Params := TUtils.GenerateParameter<TSaleOrder>(sale_order, True, old_code);

  try
    var dbStmt := LDBConn.Properties.ExecuteNoResult(sql, Params);
  finally
    TUtils.CleanupVarRecArray(Params);
  end;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon('[]', Result.Status);
end;

function TSaleOrderService.UpdateSaleOrderDet(const old_code: RawUtf8; const sale_order_det: TSaleOrderDet): TServiceCustomAnswer;
var
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

end;

function TSaleOrderService.UpdateDocument(const old_code: RawUtf8; const sale_order_document: TSaleOrderDocument): TServiceCustomAnswer;
var
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

end;

function TSaleOrderService.UpdateDocuments(const old_code: RawUtf8; const sale_order_documents: TSaleOrderDocumentArray): TServiceCustomAnswer;
var
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

end;

//initialization
//  TJSONSerializer.RegisterObjArrayForJSON(TypeInfo(TInvoice),TInvoice);

end.
