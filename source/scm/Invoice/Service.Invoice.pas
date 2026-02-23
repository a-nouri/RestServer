unit Service.Invoice;

interface

uses
  System.SysUtils,
  Dialogs,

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
  mormot.net.http,
  mormot.core.text,
  mormot.core.interfaces,

  Intf.Invoice,
  Model.Invoice,
  RestServer,
  utils.common.functions,
  Passak.Exceptions,
  Info;

type
  TInvoiceService = class(TInfo, IInvoiceService)
  private
    //fDbConnection : TSQLDBConnectionProperties;
  public
    //constructor Create(const aProps: TSQLDBConnectionProperties); overload;
    constructor Create; overload;

    function GetInvoiceInfo(): TServiceCustomAnswer;
    function GetInvoiceDetInfo(): TServiceCustomAnswer;

    function GetConnection(out pmoConnection: TSqlDBConnection): Boolean;

    //optResultAsJsonObjectWithoutResult
    procedure GetListJson1(var Json: RawJson);
    function  GetListJson2: RawJson;
    //function GetInvoiceList(const InvoiceOpenParams: TInvoiceOpenParams): RawJson;
    function GetInvoiceList(const DateFr,DateTo: string): RawJson;

    procedure Insert(const AInvoice: TInvoice; out ARes: RawUtf8);
    procedure Delete(const AInvoice_no: RawUtf8; out ARes: RawUtf8);
    procedure Update(const AInvoice: TInvoice; out ARes: RawUtf8);

    procedure GetLastInvoiceNo(out ARes: RawUtf8);

    //property DbConnection : TSQLDBConnectionProperties read fDbConnection write fDbConnection;
  published
    procedure testCallBack(Ctxt: TRestServerUriContext);
  end;


implementation

constructor TInvoiceService.Create;
begin
  //fDbConnection := aProps;
  inherited Create;
end;

procedure TInvoiceService.GetLastInvoiceNo(out ARes: RawUtf8);
var
  Res : ISQLDBRows;
  dbConn: TSQLDBConnection;
begin
  if GetConnection(dbConn) then
  begin
    Res := dbConn.Properties.Execute('select max(invoice_no) max_invocie_no from fin_invoice', []);
    Res.Step(True);
    ARes := Res['max_invocie_no'];
  end;
end;

procedure TInvoiceService.GetListJson1(var Json: RawJson);
var
  Res : ISQLDBRows;
  dbConn: TSQLDBConnection;
begin
  if GetConnection(dbConn) then
  begin
    Res := dbConn.Properties.Execute('select * from fin_invoice limit 1000', []);
    Json := Res.FetchAllAsJson(True);
  end;
end;

function TInvoiceService.GetListJson2: RawJson;
var
  Res : ISQLDBRows;
  dbConn: TSQLDBConnection;
begin
  if GetConnection(dbConn) then
  begin
    Res := dbConn.Properties.Execute('select * from fin_invoice limit 100', []);
    Result := Res.FetchAllAsJson(True);
    {dbStmt := dbConn.NewStatementPrepared('select * from fin_invoice limit 1000', True);
    dbStmt.ExecutePrepared;
    LJson := dbStmt.FetchAllAsJson(True);
     //ExecutePreparedAndFetchAllAsJson(True, LJson);
    Result := LJson;}
  end;
end;

procedure TInvoiceService.Insert(const AInvoice: TInvoice; out ARes: RawUtf8);
var
  sql: RawUtf8;
  dbConn: TSQLDBConnection;
begin
  sql := TUtils.GenerateInsertSQL<TInvoice>(AInvoice);
  {sql := sql + 'insert into fin_invoice(`invoice_no`,';
  sql := sql + '`tran_date`,';
  sql := sql + '`cust_code`,';
  sql := sql + '`discount_percent`,';
  sql := sql + '`discount`,';
  sql := sql + '`tax1`,';
  sql := sql + '`tax2`,';
  sql := sql + '`advance`,';
  sql := sql + '`remarks`,';
  sql := sql + '`payment_term`,';
  sql := sql + '`site_code`,';
  sql := sql + '`bank_code`,';
  sql := sql + '`confirmed`,';
  sql := sql + '`confirmed2`,';
  sql := sql + '`conf_date`,';
  sql := sql + '`conf_date2`,';
  sql := sql + '`add_user`,';
  sql := sql + '`add_date`,';
  sql := sql + '`chg_user`,';
  sql := sql + '`chg_date`,';
  sql := sql + '`net_amt`,';
  sql := sql + '`ref_name`,';
  sql := sql + '`contract_no`,';
  sql := sql + '`invoice_type`,';
  sql := sql + '`price_list`,';
  sql := sql + '`tran_no`,';
  sql := sql + '`grp_code`,';
  sql := sql + '`price`,';
  sql := sql + '`pay_round`,';
  sql := sql + '`rounded`,';
  sql := sql + '`round_num`,';
  sql := sql + '`gl_tran_id`,';
  sql := sql + '`invoice_kind`,';
  sql := sql + '`due_date`,';
  sql := sql + '`remarks2`,';
  sql := sql + '`comments`,';
  sql := sql + '`udf_color`,';
  sql := sql + '`proforma`,';
  sql := sql + '`supply_type`,';
  sql := sql + '`sale_person`,';
  sql := sql + '`commision`,';
  sql := sql + '`commision_rate`,';
  sql := sql + '`commision_fix`,';
  sql := sql + '`after_discount`,';
  sql := sql + '`after_tax`,';
  sql := sql + '`subject`,';
  sql := sql + '`address`,';
  sql := sql + '`phone`,';
  sql := sql + '`fax`,';
  sql := sql + '`pin`,';
  sql := sql + '`status`,';
  sql := sql + '`performance_bond`,';
  sql := sql + '`performance_bond_percent`,';
  sql := sql + '`pos_tblno`,';
  sql := sql + '`qty_out`,';
  sql := sql + '`add_time`,';
  sql := sql + '`confirmed3`,';
  sql := sql + '`conf_date3`,';
  sql := sql + '`conf_user3`,';
  sql := sql + '`time_to`,';
  sql := sql + '`discount_system`,';
  sql := sql + '`discount_system_percent`,';
  sql := sql + '`discount_manual`,';
  sql := sql + '`freight`,';
  sql := sql + '`discount_policy`,';
  sql := sql + '`convert_cost`,';
  sql := sql + '`gl_tran_id_convert`,';
  sql := sql + '`costs`,';
  sql := sql + '`tax_taklifi`,';
  sql := sql + '`invoice_no_old`,';
  sql := sql + '`created_by`,';
  sql := sql + '`pay_weighted_avg`,';
  sql := sql + '`discount_method`,';
  sql := sql + '`cash_code`,';
  sql := sql + '`serial_no`,';
  sql := sql + '`freight_type`,';
  sql := sql + '`transporter_code`,';
  sql := sql + '`freight_tax1`,';
  sql := sql + '`freight_tax2`,';
  sql := sql + '`cottage_no`,';
  sql := sql + '`cottage_date`,';
  sql := sql + '`lc_no`,';
  sql := sql + '`lc_date`,';
  sql := sql + '`customs_output_code`,';
  sql := sql + '`customs_assessment_code`,';
  sql := sql + '`interest_rate`,';
  sql := sql + '`interest_n`,';
  sql := sql + '`disparity`,';
  sql := sql + '`term_id`,';
  sql := sql + '`tax_invoice_inty`,';
  sql := sql + '`tax_invoice_inp`,';
  sql := sql + '`tax_invoice_ins`,';
  sql := sql + '`tax_invoice_ref_no`,';
  sql := sql + '`buyer_reaction`,';
  sql := sql + '`first_installment`,';
  sql := sql + '`other_installment`,';
  sql := sql + '`first_installment_date`,';
  sql := sql + '`last_installment_date`,';
  sql := sql + '`interest`,';
  sql := sql + '`tax_contract_id`,';
  sql := sql + '`less_5`,';
  sql := sql + '`buyer_type`,';
  sql := sql + '`export_type`,';
  sql := sql + '`tp_status`,';
  sql := sql + '`tp_status_sandbox`,';
  sql := sql + '`customer_branch`,';
  sql := sql + '`branch`)';
  sql := sql + 'VALUES(';
  sql := sql + '?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,';
  sql := sql + '?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,';
  sql := sql + '?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,';
  sql := sql + '?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)';}

  if GetConnection(dbConn) then
  begin
    //fDbConnection.MainConnection.StartTransaction;
    dbConn.Properties.ExecuteNoResult(sql, [
      AInvoice.invoice_no,
      AInvoice.tran_date,
      AInvoice.cust_code,
      AInvoice.discount_percent,
      AInvoice.discount,
      AInvoice.tax1,
      AInvoice.tax2,
      AInvoice.advance,
      AInvoice.remarks,
      AInvoice.payment_term,
      AInvoice.site_code,
      AInvoice.bank_code,
      AInvoice.confirmed,
      AInvoice.confirmed2,
      AInvoice.conf_date,
      AInvoice.conf_date2,
      AInvoice.add_user,
      AInvoice.add_date,
      AInvoice.chg_user,
      AInvoice.chg_date,
      AInvoice.net_amt,
      AInvoice.ref_name,
      AInvoice.contract_no,
      AInvoice.invoice_type,
      AInvoice.price_list,
      AInvoice.tran_no,
      AInvoice.grp_code,
      AInvoice.price,
      AInvoice.pay_round,
      AInvoice.rounded,
      AInvoice.round_num,
      AInvoice.gl_tran_id,
      AInvoice.invoice_kind,
      AInvoice.due_date,
      AInvoice.remarks2,
      AInvoice.comments,
      AInvoice.udf_color,
      AInvoice.proforma,
      AInvoice.supply_type,
      AInvoice.sale_person,
      AInvoice.commision,
      AInvoice.commision_rate,
      AInvoice.commision_fix,
      AInvoice.after_discount,
      AInvoice.after_tax,
      AInvoice.subject,
      AInvoice.address,
      AInvoice.phone,
      AInvoice.fax,
      AInvoice.pin,
      AInvoice.status,
      AInvoice.performance_bond,
      AInvoice.performance_bond_percent,
      AInvoice.pos_tblno,
      AInvoice.qty_out,
      AInvoice.add_time,
      AInvoice.confirmed3,
      AInvoice.conf_date3,
      AInvoice.conf_user3,
      AInvoice.time_to,
      AInvoice.discount_system,
      AInvoice.discount_system_percent,
      AInvoice.discount_manual,
      AInvoice.freight,
      AInvoice.discount_policy,
      AInvoice.convert_cost,
      AInvoice.gl_tran_id_convert,
      AInvoice.costs,
      AInvoice.tax_taklifi,
      AInvoice.invoice_no_old,
      AInvoice.created_by,
      AInvoice.pay_weighted_avg,
      AInvoice.discount_method,
      AInvoice.cash_code,
      AInvoice.serial_no,
      AInvoice.freight_type,
      AInvoice.transporter_code,
      AInvoice.freight_tax1,
      AInvoice.freight_tax2,
      AInvoice.cottage_no,
      AInvoice.cottage_date,
      AInvoice.lc_no,
      AInvoice.lc_date,
      AInvoice.customs_output_code,
      AInvoice.customs_assessment_code,
      AInvoice.interest_rate,
      AInvoice.interest_n,
      AInvoice.disparity,
      AInvoice.term_id,
      AInvoice.tax_invoice_inty,
      AInvoice.tax_invoice_inp,
      AInvoice.tax_invoice_ins,
      AInvoice.tax_invoice_ref_no,
      AInvoice.buyer_reaction,
      AInvoice.first_installment,
      AInvoice.other_installment,
      AInvoice.first_installment_date,
      AInvoice.last_installment_date,
      AInvoice.interest,
      AInvoice.tax_contract_id,
      AInvoice.less_5,
      AInvoice.buyer_type,
      AInvoice.export_type,
      AInvoice.tp_status,
      AInvoice.tp_status_sandbox,
      AInvoice.customer_branch,
      AInvoice.branch
    ]);

    ARes := '{"a":1,"b":2}';
  end;
end;

procedure TInvoiceService.Delete(const AInvoice_no: RawUtf8; out ARes: RawUtf8);
var
  sql: string;
  dbConn: TSQLDBConnection;
begin
  sql := 'delete from fin_invoice' + #13#10 +
          'where invoice_no=' + QuotedStr(AInvoice_no);

  if GetConnection(dbConn) then
  begin
    dbConn.Properties.ExecuteNoResult(sql, []);
    ARes := 'حذف شد';
  end;
end;

function TInvoiceService.GetConnection(out pmoConnection: TSqlDBConnection): Boolean;
begin
  Result := False;

  if TPassakRest(Server).ConnectionPool <> Nil then
  begin
    pmoConnection := TPassakRest(Server).ConnectionPool.ThreadSafeConnection;
    Result := (pmoConnection <> Nil);
  end;
end;

function TInvoiceService.GetInvoiceInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('fin_invoice');
end;

function TInvoiceService.GetInvoiceDetInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('fin_invoice_det');
end;

function TInvoiceService.GetInvoiceList(const DateFr,DateTo: string): RawJson;
var
  Res : ISQLDBRows;
  sql: string;
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  sql := '''
    select fin_invoice.*,(fin_invoice.price-fin_invoice.discount) price_after_discount,scm_customer.descr cust_name,
    @sum_receipt := ifnull((select sum(amt) from fin_payrec_det
    where ref_ser in ('invoice1','invoice2') and ref_id=fin_invoice.invoice_no),0) sum_receipt,
    (select sum(amt) from fin_payrec_amt
    where tran_id=(select group_concat(tran_id) from fin_payrec_det
    where ref_id=fin_invoice.invoice_no and ref_ser in ('invoice1','invoice2') limit 1) and ref_ser='card') receipt_card,
    (select sum(amt) from fin_payrec_amt
    where tran_id=(select group_concat(tran_id) from fin_payrec_det
    where ref_id=fin_invoice.invoice_no and ref_ser in ('invoice1','invoice2') limit 1) and ref_ser='cash') receipt_cash,
    (select sum(amt) from fin_payrec_amt
    where tran_id=(select group_concat(tran_id) from fin_payrec_det
    where ref_id=fin_invoice.invoice_no and ref_ser in ('invoice1','invoice2') limit 1) and ref_ser='chq') receipt_chq,
    (net_amt - @sum_receipt - convert_cost-(fin_invoice.first_installment + (fin_invoice.interest_n-1)*fin_invoice.other_installment)) remained,
    (select group_concat(distinct inv_issue) from fin_invoice_det
    where invoice_no=fin_invoice.invoice_no) inv_issue,
    (select group_concat(distinct loc_code) from fin_invoice_det
    where invoice_no=fin_invoice.invoice_no) loc_code,
    (select inquiry from fin_proforma
    where tran_id=fin_invoice.proforma) inquiry,
    if(fin_invoice.pay_weighted_avg<>0,date_dif(fin_invoice.tran_date,fin_invoice.pay_weighted_avg),'') pwa_date,
    sundry_type.descr sp_sundry_type,scm_sale_person.sundry_code sp_sundry_code,
    get_sundry_name(scm_sale_person.sundry_type,scm_sale_person.sundry_code) sp_name,
    (select sum(price_curr) from fin_invoice_det
    where fin_invoice_det.invoice_no=fin_invoice.invoice_no and fin_invoice_det.curr_code<>'IRR') price_curr,
    (select group_concat(tran_id) from fin_payrec_det
    where ref_id=fin_invoice.invoice_no and ref_ser in ('invoice1','invoice2')) receipt_noes,
    tax1+tax2 tax,
    (select concat(sandbox_or_real,':',success) from fin_invoice_sended
    where invoice_no=fin_invoice.invoice_no
    and sandbox_or_real = sites.sandbox_or_real
    order by id desc
    limit 1) tax_success,
    (select tax_id from fin_invoice_sended
    where invoice_no=fin_invoice.invoice_no
    and sandbox_or_real = sites.sandbox_or_real
    order by id desc
    limit 1) tax_id,
    if(sites.sandbox_or_real='real',tp_status,tp_status_sandbox) tp_status2
    from fin_invoice
    inner join scm_customer on (fin_invoice.cust_code=scm_customer.cust_code)
    inner join sites on (sites.site_code=fin_invoice.site_code)
    left join scm_sale_person on (scm_sale_person.tran_id=fin_invoice.sale_person)
    left join sundry_type on (sundry_type.code=scm_sale_person.sundry_type)
    where fin_invoice.tran_date>=? and fin_invoice.tran_date<=?
    -- order by fin_invoice.invoice_no
    limit 100000
    ''';

  LJson := '';

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(sql, True);
  dbStmt.BindTextU(1, DateFr);
  dbStmt.BindTextU(2, DateTo);

  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result := LJson;
  //Res := fDbConnection.Execute(sql, [DateFr, DateTo]);
  //Result := Res.FetchAllAsJson(True);

  {
  if Res.Step then
  begin
    Supplier.ID := Res['SUPPLIER_ID'];
    Supplier.Name := Res['SUPPLIER_NAME'];
    Supplier.isActive := Res['ACTIVE_FLAG'] = 'Y';

    Supplier.DateCreated := Res['DATE_CREATED'];
    Supplier.DateModified := Res['DATE_MODIFIED'];
    Supplier.UserCreated := Res['USER_CREATED'];
  end;}
end;

{procedure TUserService.Report1(var ASample: TOrmUserList);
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


procedure TInvoiceService.testCallBack(Ctxt: TRestServerUriContext);
var
  InBody: RawUTF8;

  doc: Variant;
  cnt: Integer;
  html: string;
begin
  html := '''
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <meta name="description" content="SwaggerUI" />
      <title>SwaggerUI</title>
      <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5.11.0/swagger-ui.css" />
    </head>
    <body>
    <div id="swagger-ui"></div>
    <script src="https://unpkg.com/swagger-ui-dist@5.11.0/swagger-ui-bundle.js" crossorigin></script>
    <script>
      window.onload = () => {
        window.ui = SwaggerUIBundle({
          url: 'http://localhost:8282/root/wrapper/Swagger/mORMotClient.json',
          dom_id: '#swagger-ui',
        });
      };
    </script>
    </body>
    </html>
  ''';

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
      //Ctxt.ReturnsJson(_ObjFast(['ver', '1']));
      //Ctxt.Returns('ok');

      //Ctxt.Results([UTF8ToString('{"a":1,"b":"2"}')]);
      //Ctxt.ReturnsJson('{"a":1,"b":"2"}');
      Ctxt.Returns(html, 200, HTML_CONTENT_TYPE_HEADER);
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

procedure TInvoiceService.Update(const AInvoice: TInvoice; out ARes: RawUtf8);
var
  sql: RawUtf8;
  dbConn: TSqlDBConnection;
begin
  sql := sql + 'update fin_invoice set `invoice_no`=?,';
  sql := sql + '`tran_date`=?,';
  sql := sql + '`cust_code`=?,';
  sql := sql + '`discount_percent`=?,';
  sql := sql + '`discount`=?,';
  sql := sql + '`tax1`=?,';
  sql := sql + '`tax2`=?,';
  sql := sql + '`advance`=?,';
  sql := sql + '`remarks`=?,';
  sql := sql + '`payment_term`=?,';
  sql := sql + '`site_code`=?,';
  sql := sql + '`bank_code`=?,';
  sql := sql + '`confirmed`=?,';
  sql := sql + '`confirmed2`=?,';
  sql := sql + '`conf_date`=?,';
  sql := sql + '`conf_date2`=?,';
  sql := sql + '`add_user`=?,';
  sql := sql + '`add_date`=?,';
  sql := sql + '`chg_user`=?,';
  sql := sql + '`chg_date`=?,';
  sql := sql + '`net_amt`=?,';
  sql := sql + '`ref_name`=?,';
  sql := sql + '`contract_no`=?,';
  sql := sql + '`invoice_type`=?,';
  sql := sql + '`price_list`=?,';
  sql := sql + '`tran_no`=?,';
  sql := sql + '`grp_code`=?,';
  sql := sql + '`price`=?,';
  sql := sql + '`pay_round`=?,';
  sql := sql + '`rounded`=?,';
  sql := sql + '`round_num`=?,';
  sql := sql + '`gl_tran_id`=?,';
  sql := sql + '`invoice_kind`=?,';
  sql := sql + '`due_date`=?,';
  sql := sql + '`remarks2`=?,';
  sql := sql + '`comments`=?,';
  sql := sql + '`udf_color`=?,';
  sql := sql + '`proforma`=?,';
  sql := sql + '`supply_type`=?,';
  sql := sql + '`sale_person`=?,';
  sql := sql + '`commision`=?,';
  sql := sql + '`commision_rate`=?,';
  sql := sql + '`commision_fix`=?,';
  sql := sql + '`after_discount`=?,';
  sql := sql + '`after_tax`=?,';
  sql := sql + '`subject`=?,';
  sql := sql + '`address`=?,';
  sql := sql + '`phone`=?,';
  sql := sql + '`fax`=?,';
  sql := sql + '`pin`=?,';
  sql := sql + '`status`=?,';
  sql := sql + '`performance_bond`=?,';
  sql := sql + '`performance_bond_percent`=?,';
  sql := sql + '`pos_tblno`=?,';
  sql := sql + '`qty_out`=?,';
  sql := sql + '`add_time`=?,';
  sql := sql + '`confirmed3`=?,';
  sql := sql + '`conf_date3`=?,';
  sql := sql + '`conf_user3`=?,';
  sql := sql + '`time_to`=?,';
  sql := sql + '`discount_system`=?,';
  sql := sql + '`discount_system_percent`=?,';
  sql := sql + '`discount_manual`=?,';
  sql := sql + '`freight`=?,';
  sql := sql + '`discount_policy`=?,';
  sql := sql + '`convert_cost`=?,';
  sql := sql + '`gl_tran_id_convert`=?,';
  sql := sql + '`costs`=?,';
  sql := sql + '`tax_taklifi`=?,';
  sql := sql + '`invoice_no_old`=?,';
  sql := sql + '`created_by`=?,';
  sql := sql + '`pay_weighted_avg`=?,';
  sql := sql + '`discount_method`=?,';
  sql := sql + '`cash_code`=?,';
  sql := sql + '`serial_no`=?,';
  sql := sql + '`freight_type`=?,';
  sql := sql + '`transporter_code`=?,';
  sql := sql + '`freight_tax1`=?,';
  sql := sql + '`freight_tax2`=?,';
  sql := sql + '`cottage_no`=?,';
  sql := sql + '`cottage_date`=?,';
  sql := sql + '`lc_no`=?,';
  sql := sql + '`lc_date`=?,';
  sql := sql + '`customs_output_code`=?,';
  sql := sql + '`customs_assessment_code`=?,';
  sql := sql + '`interest_rate`=?,';
  sql := sql + '`interest_n`=?,';
  sql := sql + '`disparity`=?,';
  sql := sql + '`term_id`=?,';
  sql := sql + '`tax_invoice_inty`=?,';
  sql := sql + '`tax_invoice_inp`=?,';
  sql := sql + '`tax_invoice_ins`=?,';
  sql := sql + '`tax_invoice_ref_no`=?,';
  sql := sql + '`buyer_reaction`=?,';
  sql := sql + '`first_installment`=?,';
  sql := sql + '`other_installment`=?,';
  sql := sql + '`first_installment_date`=?,';
  sql := sql + '`last_installment_date`=?,';
  sql := sql + '`interest`=?,';
  sql := sql + '`tax_contract_id`=?,';
  sql := sql + '`less_5`=?,';
  sql := sql + '`buyer_type`=?,';
  sql := sql + '`export_type`=?,';
  sql := sql + '`tp_status`=?,';
  sql := sql + '`tp_status_sandbox`=?,';
  sql := sql + '`customer_branch`=?,';
  sql := sql + '`branch`=? ';
  sql := sql + 'where `invoice_no`=''' + AInvoice.invoice_no + '''';

  //fDbConnection.MainConnection.StartTransaction;
  if GetConnection(dbConn) then
  begin
    dbConn.Properties.ExecuteNoResult(sql, [
      AInvoice.invoice_no,
      AInvoice.tran_date,
      AInvoice.cust_code,
      AInvoice.discount_percent,
      AInvoice.discount,
      AInvoice.tax1,
      AInvoice.tax2,
      AInvoice.advance,
      AInvoice.remarks,
      AInvoice.payment_term,
      AInvoice.site_code,
      AInvoice.bank_code,
      AInvoice.confirmed,
      AInvoice.confirmed2,
      AInvoice.conf_date,
      AInvoice.conf_date2,
      AInvoice.add_user,
      AInvoice.add_date,
      AInvoice.chg_user,
      AInvoice.chg_date,
      AInvoice.net_amt,
      AInvoice.ref_name,
      AInvoice.contract_no,
      AInvoice.invoice_type,
      AInvoice.price_list,
      AInvoice.tran_no,
      AInvoice.grp_code,
      AInvoice.price,
      AInvoice.pay_round,
      AInvoice.rounded,
      AInvoice.round_num,
      AInvoice.gl_tran_id,
      AInvoice.invoice_kind,
      AInvoice.due_date,
      AInvoice.remarks2,
      AInvoice.comments,
      AInvoice.udf_color,
      AInvoice.proforma,
      AInvoice.supply_type,
      AInvoice.sale_person,
      AInvoice.commision,
      AInvoice.commision_rate,
      AInvoice.commision_fix,
      AInvoice.after_discount,
      AInvoice.after_tax,
      AInvoice.subject,
      AInvoice.address,
      AInvoice.phone,
      AInvoice.fax,
      AInvoice.pin,
      AInvoice.status,
      AInvoice.performance_bond,
      AInvoice.performance_bond_percent,
      AInvoice.pos_tblno,
      AInvoice.qty_out,
      AInvoice.add_time,
      AInvoice.confirmed3,
      AInvoice.conf_date3,
      AInvoice.conf_user3,
      AInvoice.time_to,
      AInvoice.discount_system,
      AInvoice.discount_system_percent,
      AInvoice.discount_manual,
      AInvoice.freight,
      AInvoice.discount_policy,
      AInvoice.convert_cost,
      AInvoice.gl_tran_id_convert,
      AInvoice.costs,
      AInvoice.tax_taklifi,
      AInvoice.invoice_no_old,
      AInvoice.created_by,
      AInvoice.pay_weighted_avg,
      AInvoice.discount_method,
      AInvoice.cash_code,
      AInvoice.serial_no,
      AInvoice.freight_type,
      AInvoice.transporter_code,
      AInvoice.freight_tax1,
      AInvoice.freight_tax2,
      AInvoice.cottage_no,
      AInvoice.cottage_date,
      AInvoice.lc_no,
      AInvoice.lc_date,
      AInvoice.customs_output_code,
      AInvoice.customs_assessment_code,
      AInvoice.interest_rate,
      AInvoice.interest_n,
      AInvoice.disparity,
      AInvoice.term_id,
      AInvoice.tax_invoice_inty,
      AInvoice.tax_invoice_inp,
      AInvoice.tax_invoice_ins,
      AInvoice.tax_invoice_ref_no,
      AInvoice.buyer_reaction,
      AInvoice.first_installment,
      AInvoice.other_installment,
      AInvoice.first_installment_date,
      AInvoice.last_installment_date,
      AInvoice.interest,
      AInvoice.tax_contract_id,
      AInvoice.less_5,
      AInvoice.buyer_type,
      AInvoice.export_type,
      AInvoice.tp_status,
      AInvoice.tp_status_sandbox,
      AInvoice.customer_branch,
      AInvoice.branch
    ]);
  end;
end;

//initialization
//  TJSONSerializer.RegisterObjArrayForJSON(TypeInfo(TInvoice),TInvoice);


end.
