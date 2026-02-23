unit Model.Invoice;

interface

{$I mormot.defines.inc}
uses
  mormot.orm.core,
  mormot.core.base,
  mormot.orm.base,
  mormot.db.core,
  mormot.core.data;


type
  TInvoiceOpenParams = record
    DateFr: string;
    DateTo: string;
  end;


type
  //TInvoice = class(TSynPersistent)
  //TInvoice = class(TOrm)
  [TableName('fin_invoice')]
  TInvoice = record
  //private
    //[ExcludeFromSQL]
    //id: Int64;
    [PrimaryKey]
    invoice_no: RawUtf8;
    tran_date: RawUtf8;
    cust_code: RawUtf8;
    discount_percent: Double;
    discount: Double;
    tax1: Double;
    tax2: Double;
    advance: Double;
    remarks: TNullableUtf8Text;
    payment_term: RawUtf8;
    site_code: RawUtf8;
    bank_code: TNullableUtf8Text;
    confirmed: RawUtf8;
    confirmed2: RawUtf8;
    conf_date: TNullableUtf8Text;
    conf_date2: TNullableUtf8Text;
    add_user: RawUtf8;
    add_date: RawUtf8;
    chg_user: TNullableUtf8Text;
    chg_date: TNullableUtf8Text;
    net_amt: Double;
    ref_name: TNullableUtf8Text;
    contract_no: TNullableUtf8Text;
    invoice_type: RawUtf8;
    price_list: TNullableUtf8Text;
    tran_no: TNullableUtf8Text;
    grp_code: TNullableUtf8Text;
    price: Double;
    pay_round: Double;
    rounded: RawUtf8;
    round_num: integer;
    gl_tran_id: TNullableUtf8Text;
    invoice_kind: RawUtf8;
    due_date: TNullableUtf8Text;
    remarks2: TNullableUtf8Text;
    comments: TNullableUtf8Text;
    udf_color: integer;
    proforma: TNullableUtf8Text;
    supply_type: RawUtf8;
    sale_person: TNullableUtf8Text;
    commision: Double;
    commision_rate: Double;
    commision_fix: Double;
    after_discount: RawUtf8;
    after_tax: RawUtf8;
    subject: TNullableUtf8Text;
    address: TNullableUtf8Text;
    phone: TNullableUtf8Text;
    fax: TNullableUtf8Text;
    pin: TNullableUtf8Text;
    status: RawUtf8;
    performance_bond: Double;
    performance_bond_percent: Double;
    pos_tblno: TNullableInteger;
    qty_out: Double;
    add_time: TNullableUtf8Text;
    confirmed3: RawUtf8;
    conf_date3: TNullableUtf8Text;
    conf_user3: TNullableUtf8Text;
    time_to: TNullableUtf8Text;
    discount_system: Double;
    discount_system_percent: Double;
    discount_manual: Double;
    freight: Double;
    discount_policy: TNullableUtf8Text;
    convert_cost: Double;
    gl_tran_id_convert: TNullableUtf8Text;
    costs: Double;
    tax_taklifi: Double;
    invoice_no_old: TNullableUtf8Text;
    created_by: RawUtf8;
    pay_weighted_avg: integer;
    discount_method: RawUtf8;
    cash_code: TNullableUtf8Text;
    serial_no: TNullableUtf8Text;
    freight_type: RawUtf8;
    transporter_code: TNullableUtf8Text;
    freight_tax1: Double;
    freight_tax2: Double;
    cottage_no: TNullableUtf8Text;
    cottage_date: TNullableUtf8Text;
    lc_no: TNullableUtf8Text;
    lc_date: TNullableUtf8Text;
    customs_output_code: TNullableUtf8Text;
    customs_assessment_code: TNullableUtf8Text;
    interest_rate: Double;
    interest_n: integer;
    disparity: RawUtf8;
    term_id: TNullableUtf8Text;
    tax_invoice_inty: integer;
    tax_invoice_inp: integer;
    tax_invoice_ins: integer;
    tax_invoice_ref_no: TNullableUtf8Text;
    buyer_reaction: RawUtf8;
    first_installment: Double;
    other_installment: Double;
    first_installment_date: TNullableUtf8Text;
    last_installment_date: TNullableUtf8Text;
    interest: Double;
    tax_contract_id: TNullableUtf8Text;
    less_5: RawUtf8;
    buyer_type: RawUtf8;
    export_type: RawUtf8;
    tp_status: RawUtf8;
    tp_status_sandbox: RawUtf8;
    customer_branch: TNullableUtf8Text;
    branch: TNullableUtf8Text;

    class operator Initialize (out Dest: TInvoice);

    {procedure setafter_discount(const Value: RawUtf8);
    procedure setafter_tax(const Value: RawUtf8);
    procedure setbuyer_reaction(const Value: RawUtf8);
    procedure setbuyer_type(const Value: RawUtf8);
    procedure setconfirmed(const Value: RawUtf8);
    procedure setconfirmed2(const Value: RawUtf8);
    procedure setconfirmed3(const Value: RawUtf8);
    procedure setcreated_by(const Value: RawUtf8);
    procedure setdiscount_method(const Value: RawUtf8);
    procedure setdisparity(const Value: RawUtf8);
    procedure setexport_type(const Value: RawUtf8);
    procedure setfreight_type(const Value: RawUtf8);
    procedure setinvoice_type(const Value: RawUtf8);
    procedure setless_5(const Value: RawUtf8);
    procedure Setpayment_term(const Value: RawUtf8);
    procedure setrounded(const Value: RawUtf8);
    procedure setstatus(const Value: RawUtf8);
    procedure setsupply_type(const Value: RawUtf8);
    procedure settp_status(const Value: RawUtf8);
    procedure settp_status_sandbox(const Value: RawUtf8);
  published
    property invoice_no: RawUtf8 index 10 read Finvoice_no write Finvoice_no;
    property tran_date: RawUtf8 index 8 read Ftran_date write Ftran_date;
    property cust_code: RawUtf8 index 10 read Fcust_code write Fcust_code;
    property discount_percent: Double read Fdiscount_percent write Fdiscount_percent;
    property discount: Double read Fdiscount write Fdiscount;
    property tax1: Double read Ftax1 write Ftax1;
    property tax2: Double read Ftax2 write Ftax2;
    property advance: Double read Fadvance write Fadvance;
    property remarks: TNullableUtf8Text read Fremarks write Fremarks;
    property payment_term: RawUtf8 read Fpayment_term write setpayment_term;
    property site_code: RawUtf8 index 5 read Fsite_code write Fsite_code;
    property bank_code: TNullableUtf8Text index 10 read Fbank_code write Fbank_code;
    property confirmed: RawUtf8 read Fconfirmed write setconfirmed;
    property confirmed2: RawUtf8 read Fconfirmed2 write setconfirmed2;
    property conf_date: TNullableUtf8Text index 8 read Fconf_date write Fconf_date;
    property conf_date2: TNullableUtf8Text index 8 read Fconf_date2 write Fconf_date2;
    property add_user: RawUtf8 index 15 read Fadd_user write Fadd_user;
    property add_date: RawUtf8 index 8 read Fadd_date write Fadd_date;
    property chg_user: TNullableUtf8Text index 15 read Fchg_user write Fchg_user;
    property chg_date: TNullableUtf8Text index 8 read Fchg_date write Fchg_date;
    property net_amt: Double read Fnet_amt write Fnet_amt;
    property ref_name: TNullableUtf8Text index 60 read Fref_name write Fref_name;
    property contract_no: TNullableUtf8Text index 15 read Fcontract_no write Fcontract_no;
    property invoice_type: RawUtf8 read Finvoice_type write setinvoice_type;
    property price_list: TNullableUtf8Text index 10 read Fprice_list write Fprice_list;
    property tran_no: TNullableUtf8Text index 10 read Ftran_no write Ftran_no;
    property grp_code: TNullableUtf8Text index 3 read Fgrp_code write Fgrp_code;
    property price: Double read Fprice write Fprice;
    property pay_round: Double read Fpay_round write Fpay_round;
    property rounded: RawUtf8 read Frounded write setrounded;
    property round_num: integer read Fround_num write Fround_num;
    property gl_tran_id: TNullableUtf8Text index 10 read Fgl_tran_id write Fgl_tran_id;
    property invoice_kind: RawUtf8 read Finvoice_kind write Finvoice_kind;
    property due_date: TNullableUtf8Text index 8 read Fdue_date write Fdue_date;
    property remarks2: TNullableUtf8Text read Fremarks2 write Fremarks2;
    property comments: TNullableUtf8Text read Fcomments write Fcomments;
    property udf_color: integer read Fudf_color write Fudf_color;
    property proforma: TNullableUtf8Text index 10 read Fproforma write Fproforma;
    property supply_type: RawUtf8 read Fsupply_type write setsupply_type;
    property sale_person: TNullableUtf8Text index 10 read Fsale_person write Fsale_person;
    property commision: Double read Fcommision write Fcommision;
    property commision_rate: Double read Fcommision_rate write Fcommision_rate;
    property commision_fix: Double read Fcommision_fix write Fcommision_fix;
    property after_discount: RawUtf8 read Fafter_discount write setafter_discount;
    property after_tax: RawUtf8 read Fafter_tax write setafter_tax;
    property subject: TNullableUtf8Text index 50 read Fsubject write Fsubject;
    property address: TNullableUtf8Text index 150 read Faddress write Faddress;
    property phone: TNullableUtf8Text index 15 read Fphone write Fphone;
    property fax: TNullableUtf8Text index 15 read Ffax write Ffax;
    property pin: TNullableUtf8Text index 10 read Fpin write Fpin;
    property status: RawUtf8 read Fstatus write setstatus;
    property performance_bond: Double read Fperformance_bond write Fperformance_bond;
    property performance_bond_percent: Double read Fperformance_bond_percent write Fperformance_bond_percent;
    property pos_tblno: TNullableInteger read Fpos_tblno write Fpos_tblno;
    property qty_out: Double read Fqty_out write Fqty_out;
    property add_time: TNullableUtf8Text read Fadd_time write Fadd_time;
    property confirmed3: RawUtf8 read Fconfirmed3 write setconfirmed3;
    property conf_date3: TNullableUtf8Text read Fconf_date3 write Fconf_date3;
    property conf_user3: TNullableUtf8Text index 15 read Fconf_user3 write Fconf_user3;
    property time_to: TNullableUtf8Text read Ftime_to write Ftime_to;
    property discount_system: Double read Fdiscount_system write Fdiscount_system;
    property discount_system_percent: Double read Fdiscount_system_percent write Fdiscount_system_percent;
    property discount_manual: Double read Fdiscount_manual write Fdiscount_manual;
    property freight: Double read Ffreight write Ffreight;
    property discount_policy: TNullableUtf8Text index 10 read Fdiscount_policy write Fdiscount_policy;
    property convert_cost: Double read Fconvert_cost write Fconvert_cost;
    property gl_tran_id_convert: TNullableUtf8Text index 10 read Fgl_tran_id_convert write Fgl_tran_id_convert;
    property costs: Double read Fcosts write Fcosts;
    property tax_taklifi: Double read Ftax_taklifi write Ftax_taklifi;
    property invoice_no_old: TNullableUtf8Text index 10 read Finvoice_no_old write Finvoice_no_old;
    property created_by: RawUtf8 read Fcreated_by write setcreated_by;
    property pay_weighted_avg: integer read Fpay_weighted_avg write Fpay_weighted_avg;
    property discount_method: RawUtf8 read Fdiscount_method write setdiscount_method;
    property cash_code: TNullableUtf8Text index 10 read Fcash_code write Fcash_code;
    property serial_no: TNullableUtf8Text index 15 read Fserial_no write Fserial_no;
    property freight_type: RawUtf8 read Ffreight_type write setfreight_type;
    property transporter_code: TNullableUtf8Text index 10 read Ftransporter_code write Ftransporter_code;
    property freight_tax1: Double read Ffreight_tax1 write Ffreight_tax1;
    property freight_tax2: Double read Ffreight_tax2 write Ffreight_tax2;
    property cottage_no: TNullableUtf8Text index 20 read Fcottage_no write Fcottage_no;
    property cottage_date: TNullableUtf8Text read Fcottage_date write Fcottage_date;
    property lc_no: TNullableUtf8Text index 20 read Flc_no write Flc_no;
    property lc_date: TNullableUtf8Text read Flc_date write Flc_date;
    property customs_output_code: TNullableUtf8Text index 20 read Fcustoms_output_code write Fcustoms_output_code;
    property customs_assessment_code: TNullableUtf8Text index 20 read Fcustoms_assessment_code write Fcustoms_assessment_code;
    property interest_rate: Double read Finterest_rate write Finterest_rate;
    property interest_n: integer read Finterest_n write Finterest_n;
    property disparity: RawUtf8 read Fdisparity write setdisparity;
    property term_id: TNullableUtf8Text index 10 read Fterm_id write Fterm_id;
    property tax_invoice_inty: integer read Ftax_invoice_inty write Ftax_invoice_inty;
    property tax_invoice_inp: integer read Ftax_invoice_inp write Ftax_invoice_inp;
    property tax_invoice_ins: integer read Ftax_invoice_ins write Ftax_invoice_ins;
    property tax_invoice_ref_no: TNullableUtf8Text index 10 read Ftax_invoice_ref_no write Ftax_invoice_ref_no;
    property buyer_reaction: RawUtf8 read Fbuyer_reaction write setbuyer_reaction;
    property first_installment: Double read Ffirst_installment write Ffirst_installment;
    property other_installment: Double read Fother_installment write Fother_installment;
    property first_installment_date: TNullableUtf8Text read Ffirst_installment_date write Ffirst_installment_date;
    property last_installment_date: TNullableUtf8Text read Flast_installment_date write Flast_installment_date;
    property interest: Double read Finterest write Finterest;
    property tax_contract_id: TNullableUtf8Text index 15 read Ftax_contract_id write Ftax_contract_id;
    property less_5: RawUtf8 read Fless_5 write setless_5;
    property buyer_type: RawUtf8 read Fbuyer_type write setbuyer_type;
    property export_type: RawUtf8 read Fexport_type write setexport_type;
    property tp_status: RawUtf8 read Ftp_status write settp_status;
    property tp_status_sandbox: RawUtf8 read Ftp_status_sandbox write settp_status_sandbox;}
  end;

  TInvoiceList = array of TInvoice;

implementation

{ TOrmInvoice }

{procedure TInvoice.setafter_discount(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fafter_discount := '1'
  else if Value = 'n' then
    Fafter_discount := '2';
end;

procedure TInvoice.setafter_tax(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fafter_tax := '1'
  else if Value = 'n' then
    Fafter_tax := '2';
end;

procedure TInvoice.setbuyer_reaction(const Value: RawUtf8);
begin
  //pending,accepted,rejected
  if Value = 'pending' then
    Fbuyer_reaction := '1'
  else if Value = 'accepted' then
    Fbuyer_reaction := '2'
  else if Value = 'rejected' then
    Fbuyer_reaction := '3'
end;

procedure TInvoice.setbuyer_type(const Value: RawUtf8);
begin
  //NA,5,6,7,8
  Fbuyer_type := Value;
end;

procedure TInvoice.setconfirmed(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fconfirmed := '1'
  else if Value = 'n' then
    Fconfirmed := '2';
end;

procedure TInvoice.setconfirmed2(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fconfirmed2 := '1'
  else if Value = 'n' then
    Fconfirmed2 := '2';
end;

procedure TInvoice.setconfirmed3(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fconfirmed3 := '1'
  else if Value = 'n' then
    Fconfirmed3 := '2';
end;

procedure TInvoice.setcreated_by(const Value: RawUtf8);
begin
  //manual,inv_issue,proforma,shipment,reserve_for_return
  if Value = 'manual' then
    Fcreated_by := '1'
  else if Value = 'inv_issue' then
    Fcreated_by := '2'
  else if Value = 'proforma' then
    Fcreated_by := '3'
  else if Value = 'shipment' then
    Fcreated_by := '4'
  else if Value = 'reserve_for_return' then
    Fcreated_by := '5';
end;

procedure TInvoice.setdiscount_method(const Value: RawUtf8);
begin
  //r,100_div_100_plus_r
  if Value = 'r' then
    Fdiscount_method := '1'
  else if Value = '100_div_100_plus_r' then
    Fdiscount_method := '2';
end;

procedure TInvoice.setdisparity(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fdisparity := '1'
  else if Value = 'n' then
    Fdisparity := '2';
end;

procedure TInvoice.setexport_type(const Value: RawUtf8);
begin
  //1,2,NA
  if Value = '1' then
    Fexport_type := '1'
  else if Value = '2' then
    Fexport_type := '2'
  else if Value = 'NA' then
    Fexport_type := '3';
end;

procedure TInvoice.setfreight_type(const Value: RawUtf8);
begin
  //na,by_cust_pay_to_transporter,by_cust_pay_to_me,by_me_pay_to_customer,by_me_pay_to_transporter
  if Value = 'na' then
    Ffreight_type := '1'
  else if Value = 'by_cust_pay_to_transporter' then
    Ffreight_type := '2'
  else if Value = 'by_cust_pay_to_me' then
    Ffreight_type := '3'
  else if Value = 'by_me_pay_to_customer' then
    Ffreight_type := '4'
  else if Value = 'by_me_pay_to_transporter' then
    Ffreight_type := '5';
end;

procedure TInvoice.setinvoice_type(const Value: RawUtf8);
begin
  //sale,service,defect
  if Value = 'sale' then
    Finvoice_type := '1'
  else if Value = 'service' then
    Finvoice_type := '2'
  else if Value = 'defect' then
    Finvoice_type := '3';
end;

procedure TInvoice.setless_5(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Fless_5 := '1'
  else if Value = 'n' then
    Fless_5 := '2';
end;

procedure TInvoice.Setpayment_term(const Value: RawUtf8);
begin
  //cash,credit,chq,card,fish,chq_other
  if Value = 'cash' then
    Fpayment_term := '1'
  else if Value = 'credit' then
    Fpayment_term := '2'
  else if Value = 'chq' then
    Fpayment_term := '3'
  else if Value = 'card' then
    Fpayment_term := '4'
  else if Value = 'fish' then
    Fpayment_term := '5'
  else if Value = 'chq_other' then
    Fpayment_term := '6';
end;

procedure TInvoice.setrounded(const Value: RawUtf8);
begin
  //y,n
  if Value = 'y' then
    Frounded := '1'
  else if Value = 'n' then
    Frounded := '2';
end;

procedure TInvoice.setstatus(const Value: RawUtf8);
begin
  //open,close,cancel
  if Value = 'open' then
    Fstatus := '1'
  else if Value = 'close' then
    Fstatus := '2'
  else if Value = 'cancel' then
    Fstatus := '3';
end;

procedure TInvoice.setsupply_type(const Value: RawUtf8);
begin
  //foreign,inner
  if Value = 'foreign' then
    Fsupply_type := '1'
  else if Value = 'inner' then
    Fsupply_type := '2';
end;

procedure TInvoice.settp_status(const Value: RawUtf8);
begin
  //normal,canceled,edited
  if Value = 'normal' then
    Ftp_status := '1'
  else if Value = 'canceled' then
    Ftp_status := '2'
  else if Value = 'edited' then
    Ftp_status := '3';
end;

procedure TInvoice.settp_status_sandbox(const Value: RawUtf8);
begin
  //normal,canceled,edited
  if Value = 'normal' then
    Ftp_status_sandbox := '1'
  else if Value = 'canceled' then
    Ftp_status_sandbox := '2'
  else if Value = 'edited' then
    Ftp_status_sandbox := '3';
end;}

class operator TInvoice.Initialize(out Dest: TInvoice);
begin
  Dest.invoice_no := '';
  Dest.tran_date := '';
  Dest.cust_code := '';
  Dest.discount_percent := 0.000;
  Dest.discount := 0;
  Dest.tax1 := 0;
  Dest.tax2 := 0;
  Dest.advance := 0;
  Dest.payment_term := 'cash';
  Dest.site_code := '';
  Dest.confirmed := 'n';
  Dest.confirmed2 := 'n';
  Dest.add_user := '';
  Dest.add_date := '';
  Dest.net_amt := 0;
  Dest.invoice_type := 'sale';
  Dest.price := 0;
  Dest.pay_round := 0;
  Dest.rounded := 'n';
  Dest.round_num := 0;
  Dest.invoice_kind := 'y';
  Dest.udf_color := 0;
  Dest.supply_type := 'inner';
  Dest.commision := 0;
  Dest.commision_rate := 0;
  Dest.commision_fix := 0;
  Dest.after_discount := 'y';
  Dest.after_tax := 'n';
  Dest.status := 'open';
  Dest.performance_bond := 0;
  Dest.performance_bond_percent := 0;
  Dest.qty_out := 0;
  Dest.confirmed3 := 'n';
  Dest.discount_system := 0;
  Dest.discount_system_percent := 0;
  Dest.discount_manual := 0;
  Dest.freight := 0;
  Dest.convert_cost := 0;
  Dest.costs := 0;
  Dest.tax_taklifi := 0;
  Dest.created_by := 'manual';
  Dest.pay_weighted_avg := 0;
  Dest.discount_method := 'r';
  Dest.freight_type := 'na';
  Dest.freight_tax1 := 0;
  Dest.freight_tax2 := 0;
  Dest.interest_rate := 0;
  Dest.interest_n := 0;
  Dest.disparity := 'n';
  Dest.tax_invoice_inty := 1;
  Dest.tax_invoice_inp := 1;
  Dest.tax_invoice_ins := 1;
  Dest.buyer_reaction := 'pending';
  Dest.first_installment := 0.000;
  Dest.other_installment := 0.000;
  Dest.interest := 0.00;
  Dest.less_5 := 'n';
  Dest.buyer_type := 'NA';
  Dest.export_type := 'NA';
  Dest.tp_status := 'normal';
  Dest.tp_status_sandbox := 'normal';
end;

end.
