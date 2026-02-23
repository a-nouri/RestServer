unit Service.Customer;

interface

uses
  System.SysUtils,
  Dialogs,
  Clipbrd,
  ZClasses,
  Variants,
  Data.FMTBcd,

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
  mormot.db.rad,

  StoM,
  Intf.Customer,
  Model.Customer,
  utils.common.functions,
  utils.TranId,
  Passak.Exceptions,
  Validation,
  ErrorHandling,
  DBO,
  CRUD,
  db.information_schema,
  info;

type
  TCustomerService = class(TInfo, ICustomerService)
  private
    function ValidateCustomer(const ACustomer: TCustomer): TServiceCustomAnswer;
  public

    /// Returns user full name by ID
    function  GetCustomerInfo(): TServiceCustomAnswer;
    function  GetCustomerGroupInfo(): TServiceCustomAnswer;

    function GetCustomerList: TServiceCustomAnswer;
    function GetCustomerByCode(const cust_code: RawUtf8): TServiceCustomAnswer;
    function GetCustomerGroupList(): TServiceCustomAnswer;

    function TestBcd(const cust_code: TBCd): TServiceCustomAnswer;

    //function GetInfo(): TServiceCustomAnswer;

    function InsertCustomer(const customer: TCustomer; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleteCustomer(const cust_code: RawUtf8; const return_deleted_record: Boolean): TServiceCustomAnswer;
    function UpdateCustomer(const old_cust_code: RawUtf8; const customer: TCustomer): TServiceCustomAnswer;

    function GetNewCustCode(): TServiceCustomAnswer;
    function TestCurrentUser(): TServiceCustomAnswer;
  published
    procedure testCallBack(Ctxt: TRestServerUriContext);
  end;

implementation

function TCustomerService.GetNewCustCode(): TServiceCustomAnswer;
var
  LDocDict: IDocDict;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  var Code := TTranId.GetTranId(LDBConn,'','scm_customer','S01','tran_id',nil,'');
  LDocDict := DocDict();
  LDocDict.S['Code'] := Code;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LDocDict.Json, Result.Status);
end;

function TCustomerService.GetCustomerList: TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  //dbStmt := dbConn.NewStatementPrepared('select CAST(code AS CHAR(10)) code,descr,active,date_fr,upd_cnt from py_bime_codes', True);
  dbStmt := LDBConn.NewStatementPrepared('select * from scm_customer', True);
  dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

{function TCustomerService.GetInfo: TServiceCustomAnswer;
var
  dbConn: TSQLDBConnection;
  LJson: RawUtf8;
  aa: RawByteString;
begin
  if not TPassakRest(Server).GetConnection(dbConn) then
    raise EDatabaseConnection.Create('خطا در ارتباط با بانک اطلاعاتی');

  LJson := TInformationSchema.GetInfo(Server, dbConn.Properties.DatabaseName, 'scm_customer');

  Result.Status := HTTP_SUCCESS;
  Result.Content := LJson;

  //Result.Status := HTTP_SUCCESS;
  //Result.Content := TDBFunctions.GetTableInfoFromDb(dbConn, 'scm_customer');
end;}

function TCustomerService.GetCustomerByCode(const cust_code: RawUtf8) : TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LJson := '';

  dbStmt := LDBConn.NewStatementPrepared('select * from scm_customer where cust_code=?', True);
  dbStmt.BindTextU(1, cust_code);

  dbStmt.ExecutePrepared;
  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  dbStmt.ReleaseRows;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TCustomerService.GetCustomerInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('scm_customer');
end;

function TCustomerService.GetCustomerGroupInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('scm_customer_group');
end;

function TCustomerService.GetCustomerGroupList(): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LJson := '';

  dbStmt := LDBConn.NewStatementPrepared('select * from scm_customer_group', True);

  if not dbStmt.Step(True) then
    raise ENoRecord.Create( 'رکوردی وجود ندارد بله');

  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  dbStmt.ReleaseRows;

  Result.Status := HTTP_SUCCESS;
  Result.Content :=  TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TCustomerService.InsertCustomer(const customer: TCustomer; const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LCustomer: TCustomer;
  LUpdateCount: Integer;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LCustomer := customer;

  if TTranId.IsTranIdAuto(LDBConn, 'scm_customer') then
  begin
    if LCustomer.cust_code <> null then
    begin
      Result.Status := HTTP_BADREQUEST;
      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'کد مشتری بصورت اتوماتیک تولید می شود، کد مشتری باید خالی باشد');
      Result.Content := ErrorJson;
      Exit;
    end;
    LCustomer.cust_code := TTranId.GetTranId<TCustomer>(LCustomer, LDBConn, '', 'scm_customer', VarToStr(LCustomer.site_code), 'tran_id');
  end;

  if not TValidation.ValidateModel<TCustomer>(LCustomer, LDBConn) then
    Exit;

  Result := TCRUD.InsertRecord<TCustomer>(LCustomer, LDBConn, LUpdateCount, return_inserted_record);
  Result.Content := TUtils.AddCommonHeaderToJSon(Result.Content, Result.Status);
end;

function TCustomerService.TestBcd(const cust_code: TBCd): TServiceCustomAnswer;
begin
  ShowMessage(BcdToUtf8(cust_code));
  Result.Status := HTTP_SUCCESS;
  Result.Content := '{"test": "ok"}';
end;

function TCustomerService.DeleteCustomer(const cust_code: RawUtf8; const return_deleted_record: Boolean): TServiceCustomAnswer;
var
  LSql: string;
  LUpdateCount: Integer;
  LCustomer: TCustomer;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LSql := '''
    delete from scm_customer
    where cust_code=?
  ''';

  Result := TCRUD.DeleteRecord<TCustomer>(LCustomer, LSql, [cust_code], LDBConn, return_deleted_record , LUpdateCount);
end;

{procedure TCustomerService.Report1(var ASample: TOrmUserList);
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


procedure TCustomerService.testCallBack(Ctxt: TRestServerUriContext);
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

function TCustomerService.TestCurrentUser(): TServiceCustomAnswer;
var
  LDocList: IDocList;
  LDocDict: IDocDict;
begin
  var LserviceRunningContext := serviceRunningContext;

  if Assigned(LserviceRunningContext) then
  begin
    var LRequest := LserviceRunningContext^.Request;

    if Assigned(LRequest) then
    begin
      LDocDict := DocDict();
      LDocList := DocList();

      LDocDict.S['jrcIssuer'] := LRequest.JWTContent.reg[jrcIssuer];
      LDocDict.S['jrcSubject'] := LRequest.JWTContent.reg[jrcSubject];
      LDocDict.S['jrcAudience'] := LRequest.JWTContent.reg[jrcAudience];
      LDocDict.S['jrcExpirationTime'] := LRequest.JWTContent.reg[jrcExpirationTime];
      LDocDict.S['jrcNotBefore'] := LRequest.JWTContent.reg[jrcNotBefore];
      LDocDict.S['jrcIssuedAt'] := LRequest.JWTContent.reg[jrcIssuedAt];
      LDocDict.S['jrcJwtID'] := LRequest.JWTContent.reg[jrcJwtID];
      LDocList.AppendDoc(LDocDict);

      Result.Status := HTTP_SUCCESS;
      Result.Content := TUtils.AddCommonHeaderToJSon(LDocList.Json, Result.Status);
    end;
  end;
end;

function TCustomerService.UpdateCustomer(const old_cust_code: RawUtf8; const customer: TCustomer): TServiceCustomAnswer;
var
  LCustomer: TCustomer;
  LUpdateCount: Integer;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  LCustomer := customer;

  if not TValidation.ValidateModel<TCustomer>(LCustomer, LDBConn) then
    Exit;

  Result := TCRUD.UpdateRecord<TCustomer>(old_cust_code, LCustomer, LDBConn, LUpdateCount);
end;

function TCustomerService.ValidateCustomer(const ACustomer: TCustomer): TServiceCustomAnswer;
var
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  if TDBFunctions.GetTableFieldValue(LDBConn, 'state', 'count_code=? and state_code=?',
    [ACustomer.count_code, ACustomer.state_code],'count','*') = 0 then
  begin
    Result.Status := HTTP_NOTFOUND;
    Result.Content := TErrorDTo.CreateErrorJson('1', 'کد استان مربوط به کشور انتخاب شده نمی باشد');
    Exit;
  end;

  if TDBFunctions.GetTableFieldValue(LDBConn, 'state', 'state_code=? and city_code=?',
    [ACustomer.count_code, ACustomer.state_code],'count','*') = 0 then
  begin
    Result.Status := HTTP_NOTFOUND;
    Result.Content := TErrorDTo.CreateErrorJson('1', 'کد شهر مربوط به استان انتخاب شده نمی باشد');
    Exit;
  end;
end;

//initialization
//  TJSONSerializer.RegisterObjArrayForJSON(TypeInfo(TInvoice),TInvoice);

end.
