unit Service.Inventory;

interface

uses
  System.SysUtils,

  Intf.Inventory,
  Model.Inventory,

  mormot.soa.server,
  mormot.orm.core,
  mormot.core.base,
  mormot.rest.sqlite3,
  mormot.db.sql,
  mormot.orm.base,
  mormot.rest.server,
  mormot.rest.core,
  mormot.core.os,
  mormot.core.variants;

type
  TInventoryService = class(TInjectableObjectRest, IInventoryService)
  private
    fDbConnection : TSQLDBConnectionProperties;
  public
    constructor Create(const aProps: TSQLDBConnectionProperties); overload;

    function GetInvReceiptList(const DateFr, DateTo: string): RawJson;
    function GetInvIssueList(const InvReceiptOpenParams: TInvReceiptOpenParams): RawJson;

    procedure Insert(const AInvtrace: TInvtrace; out ARes: RawUtf8);
    procedure Update(const AInvtrace: TInvtrace; out ARes: RawUtf8);
    procedure Delete(const ATranId: RawUtf8; out ARes: RawUtf8);

    procedure InsertDet(const AInvtraceDet: TInvtraceDet; out ARes: RawUtf8);
    procedure UpdateDet(const AInvtraceDet: TInvtraceDet; out ARes: RawUtf8);
    procedure DeleteDet(const ATranId: RawUtf8; ALineNo: Integer; out ARes: RawUtf8);

    //procedure DefaultValues();

    function Update_Invtrace_Det(const invtrace_in_param: TUpdate_invtrace_in_param): TUpdate_invtrace_out_param;
  published
  end;

implementation

uses utils.common.functions;

constructor TInventoryService.Create(const aProps: TSQLDBConnectionProperties);
begin
  fDbConnection := aProps;
  inherited Create;
end;

procedure TInventoryService.Delete(const ATranId: RawUtf8; out ARes: RawUtf8);
begin

end;

procedure TInventoryService.DeleteDet(const ATranId: RawUtf8; ALineNo: Integer; out ARes: RawUtf8);
begin

end;

function TInventoryService.GetInvIssueList(const InvReceiptOpenParams: TInvReceiptOpenParams): RawJson;
begin

end;

function TInventoryService.GetInvReceiptList(const DateFr, DateTo: string): RawJson;
begin

end;

procedure TInventoryService.Insert(const AInvtrace: TInvtrace; out ARes: RawUtf8);
begin

end;

procedure TInventoryService.InsertDet(const AInvtraceDet: TInvtraceDet; out ARes: RawUtf8);
var
  sql: RawUtf8;
begin
  sql := sql + 'insert into scm_invtrace_det(`tran_id`,' +
               '`line_no`,' +
               '`item_code`,' +
               '`qty`,' +
               '`rate`,' +
               '`weight`,' +
               '`qty_before`,' +
               '`qty_after`,' +
               '`fifo_rate`,' +
               '`cctr_code_dr`,' +
               '`gross_rate`,' +
               '`rate_estimate`,' +
               '`qty_remained`,' +
               '`estimate_type`,' +
               '`price`,' +
               '`other_cost`,' +
               '`sum_price`,' +
               '`sundry_type`,' +
               '`sundry_code`,' +
               '`descr`,' +
               '`cost_code`,' +
               '`dimension`,' +
               '`ba_farsode`,' +
               '`qty_dlv`,' +
               '`qty_after_dlv`,' +
               '`qty_before_dlv`,' +
               '`fifo_price`,' +
               '`fifo_sum_price`,' +
               '`unit_code`,' +
               '`manufact_code`,' +
               '`qty_source`,' +
               '`product_date`,' +
               '`expire_date`,' +
               '`tmprcp_line`,' +
               '`tax1`,' +
               '`tax2`,' +
               '`opening_last_pur_rate`,' +
               '`convert_factor`,' +
               '`qty2`,' +
               '`porder`,' +
               '`track_no`,' +
               '`track_serial`,' +
               '`asset_no`,' +
               '`request_no`,' +
               '`rock_sale`,' +
               '`rock_cnt`,' +
               '`width`,' +
               '`length`,' +
               '`price_sell`,' +
               '`trust_due_date`,' +
               '`disp_no`,' +
               '`curr_code`,' +
               '`cnt`,' +
               '`cnt_new`,' +
               '`cnt_old`,' +
               '`sale_order`,' +
               '`rate_wage`,' +
               '`rate_ovhd`,' +
               '`gross_rate_wage`,' +
               '`gross_rate_ovhd`,' +
               '`sum_price_wage`,' +
               '`sum_price_ovhd`,' +
               '`price_wage`,' +
               '`price_ovhd`,' +
               '`discount_manual`,' +
               '`discount`,' +
               '`price_consumer`,' +
               '`pay_weighted_avg`,' +
               '`freight`,' +
               '`anal_code`,' +
               '`id`,' +
               '`has_tax`,' +
               '`item_type`,' +
               '`fee`,' +
               '`disp_line_no`,' +
               '`consumption_place`,' +
               '`costs_code`)' +
               'VALUES(' +
               '?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?' +
               ',?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,' +
               '?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)';
  fDbConnection.ExecuteNoResult(sql, [
    AInvtraceDet.tran_id,
    AInvtraceDet.line_no,
    AInvtraceDet.item_code,
    AInvtraceDet.qty,
    AInvtraceDet.rate,
    AInvtraceDet.weight,
    AInvtraceDet.qty_before,
    AInvtraceDet.qty_after,
    AInvtraceDet.fifo_rate,
    AInvtraceDet.cctr_code_dr,
    AInvtraceDet.gross_rate,
    AInvtraceDet.rate_estimate,
    AInvtraceDet.qty_remained,
    AInvtraceDet.estimate_type,
    AInvtraceDet.price,
    AInvtraceDet.other_cost,
    AInvtraceDet.sum_price,
    AInvtraceDet.sundry_type,
    AInvtraceDet.sundry_code,
    AInvtraceDet.descr,
    AInvtraceDet.cost_code,
    AInvtraceDet.dimension,
    AInvtraceDet.ba_farsode,
    AInvtraceDet.qty_dlv,
    AInvtraceDet.qty_after_dlv,
    AInvtraceDet.qty_before_dlv,
    AInvtraceDet.fifo_price,
    AInvtraceDet.fifo_sum_price,
    AInvtraceDet.unit_code,
    AInvtraceDet.manufact_code,
    AInvtraceDet.qty_source,
    AInvtraceDet.product_date,
    AInvtraceDet.expire_date,
    AInvtraceDet.tmprcp_line,
    AInvtraceDet.tax1,
    AInvtraceDet.tax2,
    AInvtraceDet.opening_last_pur_rate,
    AInvtraceDet.convert_factor,
    AInvtraceDet.qty2,
    AInvtraceDet.porder,
    AInvtraceDet.track_no,
    AInvtraceDet.track_serial,
    AInvtraceDet.asset_no,
    AInvtraceDet.request_no,
    AInvtraceDet.rock_sale,
    AInvtraceDet.rock_cnt,
    AInvtraceDet.width,
    AInvtraceDet.length,
    AInvtraceDet.price_sell,
    AInvtraceDet.trust_due_date,
    AInvtraceDet.disp_no,
    AInvtraceDet.curr_code,
    AInvtraceDet.cnt,
    AInvtraceDet.cnt_new,
    AInvtraceDet.cnt_old,
    AInvtraceDet.sale_order,
    AInvtraceDet.rate_wage,
    AInvtraceDet.rate_ovhd,
    AInvtraceDet.gross_rate_wage,
    AInvtraceDet.gross_rate_ovhd,
    AInvtraceDet.sum_price_wage,
    AInvtraceDet.sum_price_ovhd,
    AInvtraceDet.price_wage,
    AInvtraceDet.price_ovhd,
    AInvtraceDet.discount_manual,
    AInvtraceDet.discount,
    AInvtraceDet.price_consumer,
    AInvtraceDet.pay_weighted_avg,
    AInvtraceDet.freight,
    AInvtraceDet.anal_code,
    AInvtraceDet.id,
    AInvtraceDet.has_tax,
    AInvtraceDet.item_type,
    AInvtraceDet.fee,
    AInvtraceDet.disp_line_no,
    AInvtraceDet.consumption_place,
    AInvtraceDet.costs_code
  ]);
  ARes := 'اضافه شد';
end;

procedure TInventoryService.Update(const AInvtrace: TInvtrace; out ARes: RawUtf8);
begin

end;

procedure TInventoryService.UpdateDet(const AInvtraceDet: TInvtraceDet; out ARes: RawUtf8);
var
  LSql: string;
begin
  LSql := LSql + 'update scm_invtrace_det set `tran_id`=?,';
  LSql := LSql + '`line_no`=?,';
  LSql := LSql + '`item_code`=?,';
  LSql := LSql + '`qty`=?,';
  LSql := LSql + '`rate`=?,';
  LSql := LSql + '`weight`=?,';
  LSql := LSql + '`qty_before`=?,';
  LSql := LSql + '`qty_after`=?,';
  LSql := LSql + '`fifo_rate`=?,';
  LSql := LSql + '`cctr_code_dr`=?,';
  LSql := LSql + '`gross_rate`=?,';
  LSql := LSql + '`rate_estimate`=?,';
  LSql := LSql + '`qty_remained`=?,';
  LSql := LSql + '`estimate_type`=?,';
  LSql := LSql + '`price`=?,';
  LSql := LSql + '`other_cost`=?,';
  LSql := LSql + '`sum_price`=?,';
  LSql := LSql + '`sundry_type`=?,';
  LSql := LSql + '`sundry_code`=?,';
  LSql := LSql + '`descr`=?,';
  LSql := LSql + '`cost_code`=?,';
  LSql := LSql + '`dimension`=?,';
  LSql := LSql + '`ba_farsode`=?,';
  LSql := LSql + '`qty_dlv`=?,';
  LSql := LSql + '`qty_after_dlv`=?,';
  LSql := LSql + '`qty_before_dlv`=?,';
  LSql := LSql + '`fifo_price`=?,';
  LSql := LSql + '`fifo_sum_price`=?,';
  LSql := LSql + '`unit_code`=?,';
  LSql := LSql + '`manufact_code`=?,';
  LSql := LSql + '`qty_source`=?,';
  LSql := LSql + '`product_date`=?,';
  LSql := LSql + '`expire_date`=?,';
  LSql := LSql + '`tmprcp_line`=?,';
  LSql := LSql + '`tax1`=?,';
  LSql := LSql + '`tax2`=?,';
  LSql := LSql + '`opening_last_pur_rate`=?,';
  LSql := LSql + '`convert_factor`=?,';
  LSql := LSql + '`qty2`=?,';
  LSql := LSql + '`porder`=?,';
  LSql := LSql + '`track_no`=?,';
  LSql := LSql + '`track_serial`=?,';
  LSql := LSql + '`asset_no`=?,';
  LSql := LSql + '`request_no`=?,';
  LSql := LSql + '`rock_sale`=?,';
  LSql := LSql + '`rock_cnt`=?,';
  LSql := LSql + '`width`=?,';
  LSql := LSql + '`length`=?,';
  LSql := LSql + '`price_sell`=?,';
  LSql := LSql + '`trust_due_date`=?,';
  LSql := LSql + '`disp_no`=?,';
  LSql := LSql + '`curr_code`=?,';
  LSql := LSql + '`cnt`=?,';
  LSql := LSql + '`cnt_new`=?,';
  LSql := LSql + '`cnt_old`=?,';
  LSql := LSql + '`sale_order`=?,';
  LSql := LSql + '`rate_wage`=?,';
  LSql := LSql + '`rate_ovhd`=?,';
  LSql := LSql + '`gross_rate_wage`=?,';
  LSql := LSql + '`gross_rate_ovhd`=?,';
  LSql := LSql + '`sum_price_wage`=?,';
  LSql := LSql + '`sum_price_ovhd`=?,';
  LSql := LSql + '`price_wage`=?,';
  LSql := LSql + '`price_ovhd`=?,';
  LSql := LSql + '`discount_manual`=?,';
  LSql := LSql + '`discount`=?,';
  LSql := LSql + '`price_consumer`=?,';
  LSql := LSql + '`pay_weighted_avg`=?,';
  LSql := LSql + '`freight`=?,';
  LSql := LSql + '`anal_code`=?,';
  LSql := LSql + '`id`=?,';
  LSql := LSql + '`has_tax`=?,';
  LSql := LSql + '`item_type`=?,';
  LSql := LSql + '`fee`=?,';
  LSql := LSql + '`disp_line_no`=?,';
  LSql := LSql + '`consumption_place`=?,';
  LSql := LSql + '`costs_code`=?';
  LSql := lSql + 'where `tran_id`=''' + AInvtraceDet.tran_id + '''';
  LSql := lSql + 'and `line_no`=' + AInvtraceDet.line_no.ToString;

  fDbConnection.ExecuteNoResult(LSql, [
    AInvtraceDet.tran_id,
    AInvtraceDet.line_no,
    AInvtraceDet.item_code,
    AInvtraceDet.qty,
    AInvtraceDet.rate,
    AInvtraceDet.weight,
    AInvtraceDet.qty_before,
    AInvtraceDet.qty_after,
    AInvtraceDet.fifo_rate,
    AInvtraceDet.cctr_code_dr,
    AInvtraceDet.gross_rate,
    AInvtraceDet.rate_estimate,
    AInvtraceDet.qty_remained,
    AInvtraceDet.estimate_type,
    AInvtraceDet.price,
    AInvtraceDet.other_cost,
    AInvtraceDet.sum_price,
    AInvtraceDet.sundry_type,
    AInvtraceDet.sundry_code,
    AInvtraceDet.descr,
    AInvtraceDet.cost_code,
    AInvtraceDet.dimension,
    AInvtraceDet.ba_farsode,
    AInvtraceDet.qty_dlv,
    AInvtraceDet.qty_after_dlv,
    AInvtraceDet.qty_before_dlv,
    AInvtraceDet.fifo_price,
    AInvtraceDet.fifo_sum_price,
    AInvtraceDet.unit_code,
    AInvtraceDet.manufact_code,
    AInvtraceDet.qty_source,
    AInvtraceDet.product_date,
    AInvtraceDet.expire_date,
    AInvtraceDet.tmprcp_line,
    AInvtraceDet.tax1,
    AInvtraceDet.tax2,
    AInvtraceDet.opening_last_pur_rate,
    AInvtraceDet.convert_factor,
    AInvtraceDet.qty2,
    AInvtraceDet.porder,
    AInvtraceDet.track_no,
    AInvtraceDet.track_serial,
    AInvtraceDet.asset_no,
    AInvtraceDet.request_no,
    AInvtraceDet.rock_sale,
    AInvtraceDet.rock_cnt,
    AInvtraceDet.width,
    AInvtraceDet.length,
    AInvtraceDet.price_sell,
    AInvtraceDet.trust_due_date,
    AInvtraceDet.disp_no,
    AInvtraceDet.curr_code,
    AInvtraceDet.cnt,
    AInvtraceDet.cnt_new,
    AInvtraceDet.cnt_old,
    AInvtraceDet.sale_order,
    AInvtraceDet.rate_wage,
    AInvtraceDet.rate_ovhd,
    AInvtraceDet.gross_rate_wage,
    AInvtraceDet.gross_rate_ovhd,
    AInvtraceDet.sum_price_wage,
    AInvtraceDet.sum_price_ovhd,
    AInvtraceDet.price_wage,
    AInvtraceDet.price_ovhd,
    AInvtraceDet.discount_manual,
    AInvtraceDet.discount,
    AInvtraceDet.price_consumer,
    AInvtraceDet.pay_weighted_avg,
    AInvtraceDet.freight,
    AInvtraceDet.anal_code,
    AInvtraceDet.id,
    AInvtraceDet.has_tax,
    AInvtraceDet.item_type,
    AInvtraceDet.fee,
    AInvtraceDet.disp_line_no,
    AInvtraceDet.consumption_place,
    AInvtraceDet.costs_code
  ]);

end;

function TInventoryService.Update_Invtrace_Det(
  const invtrace_in_param: TUpdate_invtrace_in_param): TUpdate_invtrace_out_param;
var
  after, after_dlv, gross, gross_wage, gross_ovhd: Extended;
  after_cnt, a_cnt: integer;
  a, a_dlv, g, p, p_wage, p_ovhd, g_wage, g_ovhd: Extended;
  r, r_wage, r_ovhd: Extended;
  sumprice, sumprice_wage, sumprice_ovhd: Extended;
  rcp_exist_without_price: Boolean;
  qry1, qry2: ISQLDBRows;
  fid: string;
  sql: RawUtf8;
  LInvraceDet: TInvtraceDet;
begin

  try
    fid := invtrace_in_param.id;
    if fid = '-1' then
      fid := '0';

    sql := 'select h.ref_id,d.tran_id,d.item_code,h.ref_ser,d.rate,d.rate_wage,' + #13#10 +
           'd.rate_ovhd,d.rate_estimate,d.price,d.price_wage,d.price_ovhd,d.other_cost,' + #13#10 +
           'd.cnt,d.cnt_new,d.cnt_old,h.loc_code,d.sum_price,d.sum_price_wage,d.sum_price_ovhd,' + #13#10 +
           'd.gross_rate_wage,d.gross_rate_ovhd,d.qty,d.qty_dlv,d.qty_before,d.gross_rate,' + #13#10 +
           'd.qty_after,d.qty_after_dlv,d.line_no,d.cctr_code_dr,h.sundry_code,h.sundry_type,' + #13#10 +
           'd.track_no,d.track_serial,d.discount,d.qty_before_dlv,d.freight,d.item_type' + #13#10 +
           'from scm_invtrace h' + #13#10 +
           'inner join scm_invtrace_det d on (d.tran_id=h.tran_id)' + #13#10 +
           'where concat(tran_date,lpad(h.id,10,''0''),lpad(line_no,5,''0'')) >''' +
              invtrace_in_param.tran_date + TUtils.add_zero(fid, 10, '0', 'b') +
              TUtils.add_zero(IntToStr(invtrace_in_param.line_no), 5, '0', 'b') + '''' + #13#10 +
           'and d.item_code=''' + invtrace_in_param.item_code + '''' + #13#10 +
           'and (h.loc_code=''' + invtrace_in_param.loc_code + ''' or h.loc_code=''TM'')' + #13#10 +
           'and h.tran_date>=''' + invtrace_in_param.date_fr + '''' + #13#10 +
           'and h.tran_date<=''' + invtrace_in_param.date_to + '''' + #13#10 +
           'and h.status<>''cancel''';

      if invtrace_in_param.gl_kind <> 'NA' then
        sql := sql + 'and h.gl_kind=''' + invtrace_in_param.gl_kind + '''' + #13#10;
      sql := sql + 'order by h.tran_date,h.id,d.line_no' + #13#10;

    qry1 := fDbConnection.Execute(sql, []);
    qry1.Step(True);

    if (invtrace_in_param.tran_date = '00000000') or (invtrace_in_param.id = '-1') then
    begin
      after := 0;
      after_dlv := 0;
      after_cnt := 0;
      gross := 0;
      gross_wage := 0;
      gross_ovhd := 0;
      sumprice := 0;
      sumprice_wage := 0;
      sumprice_ovhd := 0;
    end
    else
    begin

      after := qry1['qty_after'];
      after_dlv := qry1['qty_after_dlv'];
      after_cnt := qry1['cnt_new'];
      gross := qry1['gross_rate'];
      gross_wage := qry1['gross_rate_wage'];
      gross_ovhd := qry1['gross_rate_ovhd'];
      sumprice := qry1['sum_price'];
      sumprice_wage := qry1['sum_price_wage'];
      sumprice_ovhd := qry1['sum_price_ovhd'];
      //qry1.Step;
    end;

    rcp_exist_without_price := False;
    a := 0;
    a_dlv := 0;
    a_cnt := 0;
    p := 0;
    p_wage := 0;
    p_ovhd := 0;
    g := 0;
    g_wage := 0;
    g_ovhd := 0;
    r := 0;
    r_wage := 0;
    r_ovhd := 0;
    while qry1.Step do
    begin
      // 88/03/31 if inv_pricing_method = first_zero then stop pricing
      if (invtrace_in_param.inv_pricing_method = 'first_zero') and (not rcp_exist_without_price) then
      begin
        if ((qry1['ref_ser'] = 'opnst') or
            (qry1['ref_ser'] = 'rcp') or
            (qry1['ref_ser'] = 'synrec') or
            (qry1['ref_ser'] = 'adjrcp') or
            (qry1['ref_ser'] = 'adjprd')) and
            (qry1['price'] = 0) and
            (qry1['qty'] <> 0)  and
            (qry1['item_type'] <> 'gift') and // 1399/10/30 اشانتیون
            (qry1['rate_estimate'] = 0) then
          rcp_exist_without_price := True;
      end;
      // end 88/03/31

      if (qry1['ref_ser'] = 'opnst') or
         (qry1['ref_ser'] = 'rcp') or
         (qry1['ref_ser'] = 'synrec') or
         (qry1['ref_ser'] = 'adjrcp') or
         (qry1['ref_ser'] = 'w-rcp') or
         (qry1['ref_ser'] = 's-ret') or
         (qry1['ref_ser'] = 'w-ret') or
         (qry1['ref_ser'] = 'w-wst') or
         (qry1['ref_ser'] = 'sc-rcp') or
         (qry1['ref_ser'] = 'ovrcp') or
         (qry1['ref_ser'] = 'adjprc') or
         (qry1['ref_ser'] = 'trarcp') or
         (qry1['ref_ser'] = 'issret') or
         (qry1['ref_ser'] = 'tmprcp') or
         (qry1['ref_ser'] = 'truret') or
         (qry1['ref_ser'] = 'trurcp') or
         (qry1['ref_ser'] = 'agrcp') or
         (qry1['ref_ser'] = 'adjprd') or
         (qry1['ref_ser'] = 'sv-ret') then
      begin
        if (qry1['loc_code'] <> 'TM') or
           (invtrace_in_param.loc_code = 'TM') then
          a := after + qry1['qty']
        else
          a := after;
        a_dlv := after_dlv + qry1['qty_dlv'];
        a_cnt := after_cnt + qry1['cnt'];
      end
      else if (qry1['ref_ser'] = 'iss') or
              (qry1['ref_ser'] = 'syniss') or
              (qry1['ref_ser'] = 'adjiss') or
              (qry1['ref_ser'] = 'adjfir') or
              (qry1['ref_ser'] = 'w-iss') or
              (qry1['ref_ser'] = 'p-ret') or
              (qry1['ref_ser'] = 'sc-iss') or
              (qry1['ref_ser'] = 'truiss') or
              (qry1['ref_ser'] = 'trubac') or
              (qry1['ref_ser'] = 'laciss') or
              (qry1['ref_ser'] = 'sv-iss') or
              (qry1['ref_ser'] = 'traiss') or
              (qry1['ref_ser'] = 'tmpiss') or //
              (qry1['ref_ser'] = 'agiss') or
              (qry1['ref_ser'] = 'reaiss') then
      begin
        if (qry1['loc_code'] <> 'TM') or (invtrace_in_param.loc_code = 'TM') then
          a := after - qry1['qty']
        else
          a := after;
        { if (qry1['ref_ser'] = 'reaiss') then
          a_dlv := after_dlv - qry1['qty_dlv']
          else if (qry1['ref_ser'] = 'w-iss') then
          a_dlv := after_dlv
          else }
        if qry1['ref_ser'] <> 'iss' then
          a_dlv := after_dlv - qry1['qty_dlv']
        else
          a_dlv := after_dlv;
        a_cnt := after_cnt - qry1['cnt'];
      end; // converted
      if (qry1['ref_ser'] = 'opnst') or
         (qry1['ref_ser'] = 'rcp') or
         (qry1['ref_ser'] = 'synrec') or
         (qry1['ref_ser'] = 'adjrcp') or
         (qry1['ref_ser'] = 'adjprd') or
         (qry1['ref_ser'] = 'ovrcp') or
         (qry1['ref_ser'] = 'w-rcp') or
         (qry1['ref_ser'] = 'sc-rcp') or
         (qry1['ref_ser'] = 'agrcp') or
      // (qry1['ref_ser'] = 'issret') or //13950314
      // (qry1['ref_ser'] = 'truret') or//13950314
      // (qry1['ref_ser'] = 's-ret') or//13950314
      // (qry1['ref_ser'] = 'trurcp') or //13940821 by nouri
        (qry1['ref_ser'] = 'adjprc') then
      begin
        if qry1['price'] = 0 then
        // calc using rate estimate
        begin
          sumprice := sumprice + qry1['rate_estimate'] *
            qry1['qty'] +
            qry1['other_cost'] +
            qry1['freight'] -
            qry1['discount'];
          sumprice_wage := sumprice_wage + qry1['price_wage'];
          sumprice_ovhd := sumprice_ovhd + qry1['price_ovhd'];
        end
        else
        begin
          sumprice := sumprice + qry1['price'] +
            qry1['other_cost'] +
            qry1['freight'] -
            qry1['discount'];
          sumprice_wage := sumprice_wage + qry1['price_wage'];
          sumprice_ovhd := sumprice_ovhd + qry1['price_ovhd'];
        end;
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
        r := qry1['rate'];
        r_wage := qry1['rate_wage'];
        r_ovhd := qry1['rate_ovhd'];
        if qry1['ref_ser'] = 'adjprc' then
        begin
          r := 0;
          r_wage := 0;
          r_ovhd := 0;
        end;
        p := qry1['price'];
        p_wage := qry1['price_wage'];
        p_ovhd := qry1['price_ovhd'];
      end
      else if (qry1['ref_ser'] = 'truret') then // 13960227
      begin
        if invtrace_in_param.inv_truret_price_method = 'by_truiss_price' then
        // by_stock_price,by_truiss_price
        begin
          if qry1['ref_id'] <> '' then
          begin
            sql := 'select rate,rate_wage,rate_ovhd from scm_invtrace_det' + #13#10 +
                   'where tran_id=''' + qry1['ref_id'] + '''' + #13#10 +
                   'and item_code=''' + invtrace_in_param.item_code + '''';
            qry2 := fDbConnection.Execute(sql, []);
            qry2.Step(True);

            r := qry2['rate'];
            r_wage := qry2['rate_wage'];
            r_ovhd := qry2['rate_ovhd'];
          end
          else
          begin
            sql := 'select rate,0 rate_wage,0 rate_ovhd,price from scm_trust_opening' + #13#10 +
                   'where sundry_code=''' + qry1['sundry_code'] + '''' + #13#10 +
                   'and sundry_type=''' + qry1['sundry_type'] + '''' + #13#10 +
                   'and ref_ser=''' + 'truiss' + '''' + #13#10 +
                   'and item_code=''' + invtrace_in_param.item_code + '''';
            qry2 := fDbConnection.Execute(sql, []);
            qry2.Step(True);

            if qry2.Instance.TotalRowsRetrieved = 0 then
            begin
              //DM1.showmymessage('کالای ' + invtrace_in_param.item_code + ' در برگشت امانی ما نزد دیگران دارای مرجع نمی باشد ، و افتتاحیه نیز وجود ندارد ، قیمت اشتباه خواهد بود', 4000);
            end;
            r := qry2['rate'];
            r_wage := qry2['rate_wage'];
            r_ovhd := qry2['rate_ovhd'];
          end;
        end
        else if invtrace_in_param.inv_truret_price_method = 'by_stock_price' then
        begin
          r := gross;
          r_wage := gross_wage;
          r_ovhd := gross_ovhd;
        end;
        p := r * qry1['qty'];
        p_wage := r_wage * qry1['qty'];
        p_ovhd := r_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        if ABS(a) > 0.0000001 then // a<>0
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
      end
      else if (qry1['ref_ser'] = 'iss') or
              (qry1['ref_ser'] = 'adjiss') or
              (qry1['ref_ser'] = 'syniss') or
              (qry1['ref_ser'] = 'adjfir') or
              (qry1['ref_ser'] = 'w-iss') or
              (qry1['ref_ser'] = 'sc-iss') or
              (qry1['ref_ser'] = 'traiss') or
              (qry1['ref_ser'] = 'agiss') or
              (qry1['ref_ser'] = 'truiss') or // 13940821 by nouri
      // (qry1['ref_ser'] = 'p-ret') or //13950314
              (qry1['ref_ser'] = 'syniss') or // 13950314
      // (qry1['ref_ser'] = 'trubac') or //13950314
              (qry1['ref_ser'] = 'laciss') then
      begin
        if ABS(a) < 0.0000001 then
        begin
          p := sumprice;
          p_wage := sumprice_wage;
          p_ovhd := sumprice_ovhd;
        end
        else
        begin
          p := gross * qry1['qty'];
          p_wage := gross_wage * qry1['qty'];
          p_ovhd := gross_ovhd * qry1['qty'];
        end;
        sumprice := sumprice - p;
        sumprice_wage := sumprice_wage - p_wage;
        sumprice_ovhd := sumprice_ovhd - p_ovhd;
        g := gross;
        g_wage := gross_wage;
        g_ovhd := gross_ovhd;
        r := gross;
        r_wage := gross_wage;
        r_ovhd := gross_ovhd;
      end { else if (qry1['ref_ser'] = 'ovrcp') then
        begin
        p := gross * qry1['qty'];
        p_wage := gross_wage * qry1['qty'];
        p_ovhd := gross_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        g := gross;
        g_wage := gross_wage;
        g_ovhd := gross_ovhd;
        r := gross;
        r_wage := gross_wage;
        r_ovhd := gross_ovhd;
        end }
      else if (qry1['ref_ser'] = 'trurcp') then
      begin
        p := gross * qry1['qty'];
        p_wage := gross_wage * qry1['qty'];
        p_ovhd := gross_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        g := gross;
        g_wage := gross_wage;
        g_ovhd := gross_ovhd;
        r := gross;
        r_wage := gross_wage;
        r_ovhd := gross_ovhd;
      end
      else if qry1['ref_ser'] = 'p-ret' then
      begin

        sql := 'select by_ref from scm_invreceipt_ret' + #13#10 +
               'where tran_id=''' + qry1['ref_id'] + '''';

        qry2 := fDbConnection.Execute(sql, []);
        qry2.Step(True);

        if qry2['by_ref'] = 'y' then
        begin
          if invtrace_in_param.inv_pret_price_method = 'by_stock_price' then
          begin
            if ABS(a) < 0.0000001 then
            begin
              p := sumprice;
              p_wage := sumprice_wage;
              p_ovhd := sumprice_ovhd;
            end
            else
            begin
              p := gross * qry1['qty'];
              p_wage := gross_wage * qry1['qty'];
              p_ovhd := gross_ovhd * qry1['qty'];
            end;
            sumprice := sumprice - p;
            sumprice_wage := sumprice_wage - p_wage;
            sumprice_ovhd := sumprice_ovhd - p_ovhd;
            g := gross;
            g_wage := gross_wage;
            g_ovhd := gross_ovhd;
            r := gross;
            r_wage := gross_wage;
            r_ovhd := gross_ovhd;
          end
          else // if invtrace_in_param.inv_pret_price_method = 'by_purchase_price' then
          begin
            sql := 'select d.gross_rate,d.gross_rate_wage,d.gross_rate_ovhd from scm_invreceipt_ret_det rd' + #13#10 +
                   'inner join scm_invtrace_det d on (d.tran_id=rd.invrcp_no and d.line_no=rd.invrcp_line)' + #13#10 +
                   'where rd.tran_id=''' + qry1['ref_id'] + '''' + #13#10 +
                   'and rd.line_no=' + qry1['line_no'];

            qry2 := fDbConnection.Execute(sql, []);
            qry2.Step(True);

            p := qry2['gross_rate'] * qry1['qty'];
            p_wage := qry2['gross_rate_wage'] * qry1['qty'];
            p_ovhd := qry2['gross_rate_ovhd'] * qry1['qty'];
            sumprice := sumprice - p;
            sumprice_wage := sumprice_wage - p_wage;
            sumprice_ovhd := sumprice_ovhd - p_ovhd;
            r := qry2['gross_rate'];
            r_wage := qry2['gross_rate_wage'];
            r_ovhd := qry2['gross_rate_ovhd'];
            if ABS(a) > 0.0000001 then // a<>0
            begin
              g := sumprice / a;
              g_wage := sumprice_wage / a;
              g_ovhd := sumprice_ovhd / a;
            end
            else
            begin
              g := 0;
              g_wage := 0;
              g_ovhd := 0;
            end;
          end;
        end
        else // if qry2['by_ref').AsSingle = 'n' then
        begin
          if ABS(a) < 0.0000001 then
          begin
            p := sumprice;
            p_wage := sumprice_wage;
            p_ovhd := sumprice_ovhd;
          end
          else
          begin
            p := gross * qry1['qty'];
            p_wage := gross_wage * qry1['qty'];
            p_ovhd := gross_ovhd * qry1['qty'];
          end;
          sumprice := sumprice - p;
          sumprice_wage := sumprice_wage - p_wage;
          sumprice_ovhd := sumprice_ovhd - p_ovhd;
          g := gross;
          g_wage := gross_wage;
          g_ovhd := gross_ovhd;
          r := gross;
          r_wage := gross_wage;
          r_ovhd := gross_ovhd;
        end;
      end
      else if qry1['ref_ser'] = 'issret' then
      begin
        if qry1['ref_id'] <> '' then
        begin

          sql := 'select rate,rate_wage,rate_ovhd from scm_invtrace_det' + #13#10 +
                 'where tran_id=''' + qry1['ref_id'] + '''' + #13#10 +
                 'and item_code=''' + invtrace_in_param.item_code + '''';

          qry2 := fDbConnection.Execute(sql, []);
          qry2.Step(True);

          r := qry2['rate'];
          r_wage := qry2['rate_wage'];
          r_ovhd := qry2['rate_ovhd'];
        end
        else
        begin
          if gross <> 0 then
          begin
            r := gross;
            r_wage := gross_wage;
            r_ovhd := gross_ovhd;
          end
          else
          begin
            r := qry1['rate'];
            r_wage := qry1['rate_wage'];
            r_ovhd := qry1['rate_ovhd'];
          end;
        end;
        p := r * qry1['qty'];
        p_wage := r_wage * qry1['qty'];
        p_ovhd := r_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
      end { else if qry1['ref_ser'] = 'truret' then
        begin
        if qry1['ref_id'] <> '' then
        begin
        with qry2 do
        begin
        close;
        SQL.Clear;
        SQL.Add('select rate from scm_invtrace_det');
        SQL.Add('where tran_id=''' + qry1['ref_id'] + '''');
        SQL.Add('and item_code=''' + item_code + '''');
        Open;
        r := FieldByName('rate'];
        close;
        end;
        end
        else
        r := gross;
        p := r * qry1['qty'];
        sumprice := sumprice + p;
        if a <> 0 then
        g := sumprice / a
        else
        g := 0;
        end }
      { else if qry1['ref_ser'] = 'syniss' then
        begin
        if qry1['ref_id'] <> '' then
        begin
        with qry2 do
        begin
        close;
        SQL.Clear;
        SQL.Add('select rate,price,qty from scm_invtrace_det');
        SQL.Add('where ref_id=''' + qry1['ref_id'] + '''');
        SQL.Add('and ref_ser=''synrec''');
        SQL.Add('and item_code=''' + item_code + '''');
        Open;
        if FieldByName('qty'] <> 0 then
        r := FieldByName('price'] / FieldByName('qty']
        else
        r := 0;
        close;
        end;
        end
        else
        r := gross;
        p := r * qry1['qty'];
        sumprice := sumprice - p;
        if a <> 0 then
        g := sumprice / a
        else
        g := 0;
        end }
      else if qry1['ref_ser'] = 'trubac' then
      begin
        if invtrace_in_param.inv_trubac_price_method = 'by_trurcp_price' then
        // by_stock_price,by_trurcp_price
        begin
          if qry1['ref_id'] <> '' then
          begin

            sql := 'select rate,rate_wage,rate_ovhd from scm_invtrace_det' + #13#10 +
                   'where tran_id=''' + qry1['ref_id'] + '''' + #13#10 +
                   'and item_code=''' + invtrace_in_param.item_code + '''';

            qry2 := fDbConnection.Execute(sql, []);
            qry2.Step(True);

            r := qry2['rate'];
            r_wage := qry2['rate_wage'];
            r_ovhd := qry2['rate_ovhd'];

          end
          else
          begin
            sql := 'select rate,0 rate_wage,0 rate_ovhd,price from scm_trust_opening' + #13#10 +
                   'where sundry_code=''' + qry1['sundry_code'] + '''' + #13#10 +
                   'and sundry_type=''' + qry1['sundry_type'] + '''' + #13#10 +
                   'and ref_ser=''' + 'trurcp' + '''' + #13#10 +
                   'and item_code=''' + invtrace_in_param.item_code + '''';

            qry2 := fDbConnection.Execute(sql, []);
            qry2.Step(True);

            if qry2.Instance.TotalRowsRetrieved = 0 then
            begin
              //DM1.showmymessage('کالای ' + invtrace_in_param.item_code + ' در برگشت کالای امانی دیگران نزد ما دارای مرجع نمی باشد ،و افتتاحیه نیز وجود ندارد ، قیمت اشتباه خواهد بود', 4000);
            end;
            r := qry2['rate'];
            r_wage := qry2['rate_wage'];
            r_ovhd := qry2['rate_ovhd'];
          end;
        end
        else if invtrace_in_param.inv_trubac_price_method = 'by_stock_price' then
        begin
          r := gross;
          r_wage := gross_wage;
          r_ovhd := gross_ovhd;
        end;
        p := r * qry1['qty'];
        p_wage := r_wage * qry1['qty'];
        p_ovhd := r_ovhd * qry1['qty'];
        sumprice := sumprice - p;
        sumprice_wage := sumprice_wage - p_wage;
        sumprice_ovhd := sumprice_ovhd - p_ovhd;
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_wage / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
      end
      else if qry1['ref_ser'] = 's-ret' then
      begin
        if invtrace_in_param.inv_sret_price_method = 'by_sale_price' then
        // by_stock_price,by_sale_price
        begin
          if qry1['ref_id'] <> '' then
          begin
            sql := 'select rate,rate_wage,rate_ovhd from scm_invtrace_det' + #13#10 +
                   'where tran_id=''' + qry1['ref_id'] + '''' + #13#10 +
                   'and item_code=''' + invtrace_in_param.item_code + '''';

            qry2 := fDbConnection.Execute(sql, []);
            qry2.Step(True);

            r := qry2['rate'];
            r_wage := qry2['rate_wage'];
            r_ovhd := qry2['rate_ovhd'];
          end
          else
          begin
            r := gross;
            r_wage := gross_wage;
            r_ovhd := gross_ovhd;
          end;
        end
        else if invtrace_in_param.inv_sret_price_method = 'by_stock_price' then
        begin
          r := gross;
          r_wage := gross_wage;
          r_ovhd := gross_ovhd;
        end;
        p := r * qry1['qty'];
        p_wage := r_wage * qry1['qty'];
        p_ovhd := r_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
      end
      else if qry1['ref_ser'] = 'trarcp' then
      begin
        sql := 'select d.rate,d.rate_wage,d.rate_ovhd from scm_invtrace_det d' + #13#10 +
               'inner join scm_invtrace h on(h.tran_id=d.tran_id)' + #13#10 +
               'where h.ref_id=''' + qry1['ref_id'] + '''' + #13#10 +
               'and h.ref_ser=''traiss''' + #13#10 +
               'and d.item_code=''' + invtrace_in_param.item_code + '''';

        qry2 := fDbConnection.Execute(sql, []);
        qry2.Step(True);

        r := qry2['rate'];
        r_wage := qry2['rate_wage'];
        r_ovhd := qry2['rate_ovhd'];

        sql := 'select d.rate_transfer from scm_stock_transfer_det d' + #13#10 +
               'inner join scm_stock_transfer h on(h.tran_id=d.tran_id)' + #13#10 +
               'where h.tran_id=''' + qry1['ref_id'] + '''' + #13#10 +
               'and d.item_code=''' + invtrace_in_param.item_code + '''';

        qry2 := fDbConnection.Execute(sql, []);
        qry2.Step(True);

        r := r + qry2['rate_transfer'];

        p := r * qry1['qty'];
        p_wage := r_wage * qry1['qty'];
        p_ovhd := r_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
      end { else if qry1['ref_ser'] = 'syniss' then
        begin
        with qry2 do
        begin
        close;
        SQL.Clear;
        SQL.Add('select d.rate,d.rate_wage,d.rate_ovhd from scm_invtrace_det d');
        SQL.Add('inner join scm_invtrace h on(h.tran_id=d.tran_id)');
        SQL.Add('where h.ref_id=''' + qry1['ref_id'] +
        '''');
        SQL.Add('and h.ref_ser=''synrec''');
        SQL.Add('and d.item_code=''' + invtrace_in_param.item_code + '''');
        DM1.trace_sql(FinalSQL);
        Open;
        r := FieldByName('rate'];
        r_wage := FieldByName('rate_wage'];
        r_ovhd := FieldByName('rate_ovhd'];
        close;
        SQL.Clear;
        SQL.Add('select d.rate_transfer from scm_stock_transfer_det d');
        SQL.Add('inner join scm_stock_transfer h on(h.tran_id=d.tran_id)');
        SQL.Add('where h.tran_id=''' + qry1['ref_id'] +
        '''');
        SQL.Add('and d.item_code=''' + invtrace_in_param.item_code + '''');
        DM1.trace_sql(FinalSQL);
        Open;
        r := r + FieldByName('rate_transfer'];
        close;
        end;
        p := r * qry1['qty'];
        p_wage := r_wage * qry1['qty'];
        p_ovhd := r_ovhd * qry1['qty'];
        sumprice := sumprice + p;
        sumprice_wage := sumprice_wage + p_wage;
        sumprice_ovhd := sumprice_ovhd + p_ovhd;
        if a <> 0 then
        begin
        g := sumprice / a;
        g_wage := sumprice_wage / a;
        g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
        g := 0;
        g_wage := 0;
        g_ovhd := 0;
        end;
        end }
      { else if qry1['ref_ser'] = 'sv-ret' then
        begin
        if qry1['ref_id'] <> '' then
        begin
        with qry2 do
        begin
        close;
        SQL.Clear;
        SQL.Add('select gross_rate from scm_invtrace_det');
        SQL.Add('where tran_id=''' + qry1['ref_id'] + '''');
        SQL.Add('and item_code=''' + item_code + '''');
        Open;
        r := FieldByName('gross_rate'];
        close;
        end;
        end
        else
        r := gross;
        p := r * qry1['qty'];
        sumprice := sumprice + p;
        if a <> 0 then
        g := sumprice / a
        else
        g := 0;
        end }
      else if qry1['ref_ser'] = 'w-ret' then
      begin
        sumprice := sumprice + qry1['price'];
        sumprice_wage := sumprice_wage + qry1['price_wage'];
        sumprice_ovhd := sumprice_ovhd + qry1['price_ovhd'];
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
        r := qry1['rate'];
        r_wage := qry1['rate_wage'];
        r_ovhd := qry1['rate_ovhd'];
        p := qry1['rate'] * qry1['qty'];
        p_wage := qry1['rate_wage'] * qry1['qty'];
        p_ovhd := qry1['rate_ovhd'] * qry1['qty'];
      end
      else if qry1['ref_ser'] = 'w-wst' then
      begin
        sumprice := sumprice + qry1['price'];
        sumprice_wage := sumprice_wage + qry1['price_wage'];
        sumprice_ovhd := sumprice_ovhd + qry1['price_ovhd'];
        if ABS(a) > 0.0000001 then
        begin
          g := sumprice / a;
          g_wage := sumprice_wage / a;
          g_ovhd := sumprice_ovhd / a;
        end
        else
        begin
          g := 0;
          g_wage := 0;
          g_ovhd := 0;
        end;
        r := qry1['rate'];
        r_wage := qry1['rate_wage'];
        r_ovhd := qry1['rate_ovhd'];
        p := qry1['rate'] * qry1['qty'];
        p_wage := qry1['rate_wage'] * qry1['qty'];
        p_ovhd := qry1['rate_ovhd'] * qry1['qty'];
      end;
      // 88/03/31
      if rcp_exist_without_price then
      begin
        g := 0;
        g_wage := 0;
        g_ovhd := 0;
        sumprice := 0;
        sumprice_wage := 0;
        sumprice_ovhd := 0;
        if ((qry1['ref_ser'] <> 'opnst') and
            (qry1['ref_ser'] <> 'rcp') and
            (qry1['ref_ser'] <> 'synrec') and
            (qry1['ref_ser'] <> 'adjrcp') and
            (qry1['ref_ser'] <> 'adjprd') and
            (qry1['ref_ser'] <> 'adjprc')) then
        begin
          p := 0;
          p_wage := 0;
          p_ovhd := 0;
          r := 0;
          r_wage := 0;
          r_ovhd := 0;
        end;
      end;
      // end 88/03/31

      LInvraceDet.tran_id := qry1['tran_id'];
      LInvraceDet.line_no := qry1['cnt_new'];
      LInvraceDet.cnt_new := qry1['cnt_new'];
      LInvraceDet.cnt_old := qry1['cnt_old'];
      LInvraceDet.qty_before := qry1['qty_before'];
      LInvraceDet.qty_after := qry1['qty_after'];

      //UpdateDet();

      (*with qry2 do
      begin
        close;
        SQL.Clear;
        SQL.Add('update scm_invtrace_det set');
        SQL.Add('cnt_new=' + IntToStr(a_cnt));
        SQL.Add(',cnt_old=' + IntToStr(after_cnt));
        if (qry1['loc_code'] <> 'TM') or (invtrace_in_param.loc_code = 'TM') then
        begin
          SQL.Add(',qty_before=' + FloatToStr(after));
          SQL.Add(',qty_after=' + FloatToStr(a));
        end;
        if invtrace_in_param.loc_code <> 'TM' then
        begin
          SQL.Add(',qty_before_dlv=' + FloatToStr(after_dlv));
          SQL.Add(',qty_after_dlv=' + FloatToStr(a_dlv));
        end;
        // if g > 1000000000 then
        // ShowMessage(qry1['tran_id'] +  ' : ' +
        // qry1['line_no']);
        if qry1['loc_code'] = 'TM' then
        begin
          SQL.Add(',price=' + FloatToStr(0));
          SQL.Add(',price_wage=' + FloatToStr(0));
          SQL.Add(',price_ovhd=' + FloatToStr(0));
          SQL.Add(',sum_price=' + FloatToStr(0));
          SQL.Add(',sum_price_wage=' + FloatToStr(0));
          SQL.Add(',sum_price_ovhd=' + FloatToStr(0));
          SQL.Add(',rate=' + FloatToStr(0));
          SQL.Add(',rate_wage=' + FloatToStr(0));
          SQL.Add(',rate_ovhd=' + FloatToStr(0));
          SQL.Add(',gross_rate=' + FloatToStr(0));
          SQL.Add(',gross_rate_wage=' + FloatToStr(0));
          SQL.Add(',gross_rate_ovhd=' + FloatToStr(0));
        end
        else // if qry1['loc_code'] <> 'TM' then
        begin
          SQL.Add(',price=' + FloatToStr(p));
          SQL.Add(',price_wage=' + FloatToStr(p_wage));
          SQL.Add(',price_ovhd=' + FloatToStr(p_ovhd));
          SQL.Add(',sum_price=' + FloatToStr(sumprice));
          SQL.Add(',sum_price_wage=' + FloatToStr(sumprice_wage));
          SQL.Add(',sum_price_ovhd=' + FloatToStr(sumprice_ovhd));
          SQL.Add(',rate=' + FloatToStr(r));
          SQL.Add(',rate_wage=' + FloatToStr(r_wage));
          SQL.Add(',rate_ovhd=' + FloatToStr(r_ovhd));
          SQL.Add(',gross_rate=' + FloatToStr(g));
          SQL.Add(',gross_rate_wage=' + FloatToStr(g_wage));
          SQL.Add(',gross_rate_ovhd=' + FloatToStr(g_ovhd));
        end;
        SQL.Add('where tran_id=''' + qry1['tran_id'] + '''');
        SQL.Add('and line_no=' + qry1['line_no']);
        DM1.trace_sql(FinalSQL);
        Execute;
      end;*)

      if (a < 0) and (result.negative_tran <> '') then
      begin
        result.negative_tran := qry1['tran_id'];
      end;
      gross := g;
      gross_wage := g_wage;
      gross_ovhd := g_ovhd;
      after := a;
      after_dlv := a_dlv;
      after_cnt := a_cnt;
      //qry1.Next;
    end;
    result.ret_price := sumprice + sumprice_wage + sumprice_ovhd;
    result.inv := after;
    result.inv_dlv := after_dlv;
    result.inv_cnt := after_cnt;
    result.gross := gross + gross_wage + gross_ovhd;
  finally
    //FreeAndNil(qry1);
    //FreeAndNil(qry2);
  end;
end;

end.
