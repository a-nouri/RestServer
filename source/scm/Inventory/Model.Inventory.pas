unit Model.Inventory;

interface

{$I mormot.defines.inc}
uses
  mormot.orm.core,
  mormot.core.base,
  mormot.orm.base,
  mormot.db.core,
  mormot.core.data;

type
  TInvReceiptOpenParams = record
    DateFr: string;
    DateTo: string;
  end;

type
  TUpdate_invtrace_in_param = record
    item_code: string;
    loc_code: string;
    tran_date: string;
    date_fr, date_to: string;
    id: string;
    inv_pricing_method: string; // parameter
    inv_pret_price_method: string; // parameter
    inv_sret_price_method: string; // parameter
    inv_trubac_price_method: string; // parameter
    inv_truret_price_method: string; // parameter
    line_no: integer;
    gl_kind: string;
  end;

type
  TUpdate_invtrace_out_param = record
    gross: Extended;
    inv: Extended;
    inv_dlv: Extended;
    ret_price: Extended;
    negative_tran: string;
    inv_cnt: integer;
  end;

type
  TInvtrace = record
    [PrimaryKey]
    tran_id: RawUtf8;
    tran_date: TNullableUtf8Text;
    loc_code: TNullableUtf8Text;
    ref_ser: TNullableUtf8Text;
    ref_id: TNullableUtf8Text;
    ref_id2: TNullableUtf8Text;
    remarks: TNullableUtf8Text;
    add_user: TNullableUtf8Text;
    add_date: TNullableUtf8Text;
    chg_user: TNullableUtf8Text;
    chg_date: TNullableUtf8Text;
    sundry_type: TNullableUtf8Text;
    sundry_code: TNullableUtf8Text;
    id: int64;
    dept_code: TNullableUtf8Text;
    confirmed: RawUtf8;
    conf_date: TNullableUtf8Text;
    confirmed2: RawUtf8;
    conf_date2: TNullableUtf8Text;
    tran_no: TNullableUtf8Text;
    porder: TNullableUtf8Text;
    freight_cost: Double;
    other_cost: Double;
    discount: Double;
    gl_tran_id: TNullableUtf8Text;
    lc_code: TNullableUtf8Text;
    tmprcp_tran_id: TNullableUtf8Text;
    tax1: Double;
    tax2: Double;
    advance: Double;
    price: Double;
    supp_invoice_no: TNullableUtf8Text;
    net_amt: Double;
    supply_type: RawUtf8;
    address: TNullableUtf8Text;
    tmpprd_tran_id: TNullableUtf8Text;
    vehicle_id: TNullableUtf8Text;
    driver_name: TNullableUtf8Text;
    driver_phone: TNullableUtf8Text;
    transporter: TNullableUtf8Text;
    pack_kind: TNullableUtf8Text;
    freight_by: RawUtf8;
    site_code: RawUtf8;
    gl_kind: RawUtf8;
    status: RawUtf8;
    ap_type: RawUtf8;
    invoice_no: TNullableUtf8Text;
    slaughtery_id: TNullableUtf8Text;
    anal_code: RawUtf8;
    buyer_type: RawUtf8;
    less_5: RawUtf8;

    class operator Initialize (out Dest: TInvtrace);
  end;

  TInvtraceDet = record
    tran_id: RawUtf8;
    line_no: integer;
    item_code: RawUtf8;
    qty: Double;
    rate: Double;
    weight: Double;
    qty_before: Double;
    qty_after: Double;
    fifo_rate: Double;
    cctr_code_dr: RawUtf8;
    gross_rate: Double;
    rate_estimate: Double;
    qty_remained: Double;
    estimate_type: RawUtf8;
    price: Double;
    other_cost: Double;
    sum_price: Double;
    sundry_type: RawUtf8;
    sundry_code: TNullableUtf8Text;
    descr: TNullableUtf8Text;
    cost_code: TNullableUtf8Text;
    dimension: TNullableUtf8Text;
    ba_farsode: RawUtf8;
    qty_dlv: Double;
    qty_after_dlv: Double;
    qty_before_dlv: Double;
    fifo_price: Double;
    fifo_sum_price: Double;
    unit_code: RawUtf8;
    manufact_code: TNullableUtf8Text;
    qty_source: Double;
    product_date: TNullableUtf8Text;
    expire_date: TNullableUtf8Text;
    tmprcp_line: TNullableInteger;
    tax1: Double;
    tax2: Double;
    opening_last_pur_rate: Double;
    convert_factor: Double;
    qty2: Double;
    porder: TNullableUtf8Text;
    track_no: TNullableUtf8Text;
    track_serial: TNullableUtf8Text;
    asset_no: TNullableUtf8Text;
    request_no: TNullableUtf8Text;
    rock_sale: RawUtf8;
    rock_cnt: integer;
    width: Double;
    length: Double;
    price_sell: Double;
    trust_due_date: TNullableUtf8Text;
    disp_no: TNullableUtf8Text;
    curr_code: RawUtf8;
    cnt: integer;
    cnt_new: integer;
    cnt_old: integer;
    sale_order: TNullableUtf8Text;
    rate_wage: Double;
    rate_ovhd: Double;
    gross_rate_wage: Double;
    gross_rate_ovhd: Double;
    sum_price_wage: Double;
    sum_price_ovhd: Double;
    price_wage: Double;
    price_ovhd: Double;
    discount_manual: Double;
    discount: Double;
    price_consumer: Double;
    pay_weighted_avg: integer;
    freight: Double;
    anal_code: RawUtf8;
    id: int64;
    has_tax: RawUtf8;
    item_type: RawUtf8;
    fee: Double;
    disp_line_no: TNullableInteger;
    consumption_place: RawUtf8;
    costs_code: RawUtf8;

    class operator Initialize(out Dest: TInvtraceDet);
  end;

  Tscm_reserve_inventory = record
    [Primary]
    [Length(12)]
    tran_id: TNullableUtf8Text;
    [Length(20)]
    item_code: TNullableUtf8Text;
    [Length(3)]
    unit_code: TNullableUtf8Text;
    [Length(10)]
    site_code: TNullableUtf8Text;
    [Length(8)]
    tran_date: TNullableUtf8Text;
    tran_time: TNullableUtf8Text;
    [EnumField('s-ord,manual')]
    ref_ser: TNullableUtf8Text;
    [Nullable]
    [Length(12)]
    ref_id: TNullableUtf8Text;
    [Nullable]
    ref_line: TNullableInteger;
    [Nullable]
    [EnumField('planned,active,consumed,cancelled')]
    status: TNullableUtf8Text;
    [Default(0.00000)]
    qty_reserved: TNullableUtf8Text;
    [Default(0.00000)]
    convert_factor: TNullableUtf8Text;
    [Default(0.00000)]
    qty_uom: TNullableUtf8Text;
    [Default('n')]
    [EnumField('y,n')]
    confirmed: TNullableUtf8Text;
    [Nullable]
    [Length(8)]
    conf_date: TNullableUtf8Text;
    [Nullable]
    remarks: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    add_user: TNullableUtf8Text;
    [Nullable]
    [Length(8)]
    add_date: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    chg_user: TNullableUtf8Text;
    [Nullable]
    [Length(8)]
    chg_date: TNullableUtf8Text;
  end;

implementation

class operator TInvtrace.Initialize(out Dest: TInvtrace);
begin
  Dest.tran_id := '';
  Dest.id := 0;
  Dest.confirmed := 'n';
  Dest.confirmed2 := 'n';
  Dest.freight_cost := 0;
  Dest.other_cost := 0;
  Dest.discount := 0;
  Dest.tax1 := 0;
  Dest.tax2 := 0;
  Dest.advance := 0;
  Dest.price := 0;
  Dest.net_amt := 0;
  Dest.supply_type := 'inner';
  Dest.freight_by := 'me';
  Dest.site_code := '';
  Dest.gl_kind := 'y';
  Dest.status := 'open';
  Dest.ap_type := 'tejari';
  Dest.anal_code := 'NA';
  Dest.buyer_type := 'NA';
  Dest.less_5 := 'n';
end;

class operator TInvtraceDet.Initialize(out Dest: TInvtraceDet);
begin
  Dest.tran_id := '';
  Dest.line_no := 0;
  Dest.item_code := '';
  Dest.qty := 0;
  Dest.rate := 0;
  Dest.weight := 0;
  Dest.qty_before := 0;
  Dest.qty_after := 0;
  Dest.fifo_rate := 0;
  Dest.cctr_code_dr := '';
  Dest.gross_rate := 0;
  Dest.rate_estimate := 0;
  Dest.qty_remained := 0;
  Dest.estimate_type := 'weighted_average';
  Dest.price := 0;
  Dest.other_cost := 0;
  Dest.sum_price := 0;
  Dest.sundry_type := 'P';
  Dest.ba_farsode := 'n';
  Dest.qty_dlv := 0;
  Dest.qty_after_dlv := 0;
  Dest.qty_before_dlv := 0;
  Dest.fifo_price := 0;
  Dest.fifo_sum_price := 0;
  Dest.unit_code := '';
  Dest.qty_source := 0;
  Dest.tax1 := 0;
  Dest.tax2 := 0;
  Dest.opening_last_pur_rate := 0;
  Dest.convert_factor := 0;
  Dest.qty2 := 0;
  Dest.rock_sale := 'na';
  Dest.rock_cnt := 0;
  Dest.width := 0;
  Dest.length := 0;
  Dest.price_sell := 0;
  Dest.curr_code := '';
  Dest.cnt := 0;
  Dest.cnt_new := 0;
  Dest.cnt_old := 0;
  Dest.rate_wage := 0;
  Dest.rate_ovhd := 0;
  Dest.gross_rate_wage := 0;
  Dest.gross_rate_ovhd := 0;
  Dest.sum_price_wage := 0;
  Dest.sum_price_ovhd := 0;
  Dest.price_wage := 0;
  Dest.price_ovhd := 0;
  Dest.discount_manual := 0;
  Dest.discount := 0;
  Dest.price_consumer := 0;
  Dest.pay_weighted_avg := 0;
  Dest.freight := 0;
  Dest.anal_code := 'NA';
  Dest.id := 0;
  Dest.has_tax := 'y';
  Dest.item_type := 'buy';
  Dest.fee := 0.000;
  Dest.consumption_place := '';
  Dest.costs_code := 'NA';
end;

end.
