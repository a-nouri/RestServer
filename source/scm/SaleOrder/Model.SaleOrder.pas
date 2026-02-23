unit Model.SaleOrder;

interface

uses
  attributes,

  mormot.orm.core,
  mormot.core.base,
  mormot.orm.base,
  mormot.db.core,
  mormot.core.data,
  mormot.core.rtti;

type
  [TableName('scm_sorder')]
  [ForeignKey('site_code','sites','site_code','CASCADE','RESTRICT')]
  [ForeignKey('add_user','users','userid','CASCADE','RESTRICT')]
  [ForeignKey('chg_user','users','userid','CASCADE','RESTRICT')]
  [ForeignKey('contract','scm_scontract','tran_id','CASCADE','RESTRICT')]
  [ForeignKey('kind','scm_sorder_group','grp_code','CASCADE','RESTRICT')]
  [ForeignKey('proforma','fin_proforma','tran_id','CASCADE','RESTRICT')]
  [ForeignKey('cust_code','scm_customer','cust_code','CASCADE','RESTRICT')]
  [ForeignKey('invoice_kind','fin_invoice_kind','code','CASCADE','RESTRICT')]
  TSaleOrder = record
    [PrimaryKey]
    [CodeGen('scm_sorder')]
    sale_order: TNullableUtf8Text;
    cust_code: TNullableUtf8Text;
    site_code: TNullableUtf8Text;
    ref_no: TNullableUtf8Text;
    ref_name: TNullableUtf8Text;
    remarks: TNullableUtf8Text;
    power: TNullableUtf8Text;
    [EnumField('KVA,MVA')]
    power_unit: TNullableUtf8Text;
    voltage: TNullableUtf8Text;
    qty: TNullableFloat;
    rate: TNullableFloat;
    [IsJalaliDate]
    due_date: TNullableUtf8Text;
    [EnumField('local,export')]
    &type: TNullableUtf8Text;
    [IsJalaliDate]
    tran_date: TNullableUtf8Text;
    worder_cust: TNullableUtf8Text;
    [EnumField('y,n')]
    sold: TNullableUtf8Text;
    [EnumField('open,cancel,sold')]
    status: TNullableUtf8Text;
    [EnumField('y,n')]
    wip: TNullableUtf8Text;
    [EnumField('y,n')]
    confirmed: TNullableUtf8Text;
    [IsJalaliDate]
    conf_date: TNullableUtf8Text;
    add_user: TNullableUtf8Text;
    [IsJalaliDate]
    add_date: TNullableUtf8Text;
    chg_user: TNullableUtf8Text;
    [IsJalaliDate]
    chg_date: TNullableUtf8Text;
    contract: TNullableUtf8Text;
    kind: TNullableUtf8Text;
    a_qty: TNullableInteger;
    b_qty: TNullableInteger;
    a_invoice: TNullableInteger;
    b_invoice: TNullableInteger;
    [EnumField('fg,fg_a,fg_b,ab_not_complete,raw_material,wip')]
    for_rep: TNullableUtf8Text;
    [EnumField('sale,service')]
    so_type: TNullableUtf8Text;
    advance: TNullableFloat;
    [EnumField('customer,me')]
    freight_by: TNullableUtf8Text;
    [EnumField('cash,credit,chq,card,fish,chq_other')]
    payment_term: TNullableUtf8Text;
    invoice_kind: TNullableUtf8Text;
    proforma: TNullableUtf8Text;
    [EnumField('y,n')]
    shiped: TNullableUtf8Text;

    class operator Initialize (out Dest: TSaleOrder);
  end;

  TSaleOrderArray = TArray<TSaleOrder>;

  [TableName('scm_sorder_det')]
  [ForeignKey('sale_order','scm_sorder','sale_order','CASCADE','RESTRICT')]
  [ForeignKey('item_code','scm_item','item_code','CASCADE','RESTRICT')]
  [ForeignKey('unit_code','scm_unit','unit_code','CASCADE','RESTRICT')]
  TSaleOrderDet = record
    [PrimaryKey]
    sale_order: TNullableUtf8Text;
    [PrimaryKey]
    line_no: TNullableInteger;
    item_code: TNullableUtf8Text;
    qty: TNullableFloat;
    cust_item_code: TNullableUtf8Text;
    [EnumField('raw_material,fg_a,fg_b,wip,fg')]
    item_type: TNullableUtf8Text;
    worder_cust: TNullableUtf8Text;
    qty_delivered: TNullableFloat;
    rate: TNullableFloat;
    width: TNullableFloat;
    length: TNullableFloat;
    [EnumField('qty,mt,na')]
    rock_sale: TNullableUtf8Text;
    rock_cnt: TNullableInteger;
    unit_code: TNullableUtf8Text;
    [EnumField('y,n')]
    reserve_inventory: TNullableUtf8Text;
    [EnumField('y,n')]
    reserve_inventory_material: TNullableUtf8Text;

    class operator Initialize (out Dest: TSaleOrderDet);
  end;

  TSaleOrderDetArray = TArray<TSaleOrderDet>;

  TSaleOrderDocument = record
    SaleOrder: TSaleOrder;
    SaleOrderDet: TSaleOrderDetArray;
  end;

  TSaleOrderDocumentArray = TArray<TSaleOrderDocument>;

implementation

class operator TSaleOrder.Initialize(out Dest: TSaleOrder);
begin
  Dest.rate := 0;
  Dest.&type := 'local';
  Dest.sold := 'n';
  Dest.wip := 'n';
  Dest.confirmed := 'n';
  Dest.a_qty := 0;
  Dest.b_qty := 0;
  Dest.a_invoice := 0;
  Dest.b_invoice := 0;
  Dest.advance := 0;
  Dest.freight_by := 'me';
  Dest.invoice_kind := 'y';
  Dest.shiped := 'n';
end;

class operator TSaleOrderDet.Initialize(out Dest: TSaleOrderDet);
begin
  Dest.line_no := 0;
  Dest.qty := 0;
  Dest.item_type := 'fg_a';
  Dest.qty_delivered := 0;
  Dest.rate := 0;
  Dest.width := 0;
  Dest.length := 0;
  Dest.rock_sale := 'na';
  Dest.rock_cnt := 0;
end;

end.
