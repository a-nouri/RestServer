unit Model.Items;

interface

{$I mormot.defines.inc}
uses
  attributes,

  mormot.orm.core,
  mormot.core.base,
  mormot.orm.base,
  mormot.db.core,
  mormot.core.data;

type
  [TableName('scm_item')]
  TItem = record
    [PrimaryKey]
    item_code: RawUtf8;
    descr: RawUtf8;
    descr_latin: TNullableUtf8Text;
    &unit: RawUtf8;
    min_level: Double;
    max_level: Double;
    reorder_level: Double;
    grp_code: TNullableUtf8Text;
    active: RawUtf8;
    qc_reqd: RawUtf8;
    supply_source: RawUtf8;
    item_ser: RawUtf8;
    purr_lead_time: Double;
    man_lead_time: Double;
    qc_lead_time: Double;
    rate_item: Double;
    spec: TNullableUtf8Text;
    attrib1: TNullableUtf8Text;
    attrib2: TNullableUtf8Text;
    attrib3: TNullableUtf8Text;
    attrib4: TNullableUtf8Text;
    attrib5: TNullableUtf8Text;
    bom_code_item: TNullableUtf8Text;
    add_user: RawUtf8;
    add_date: RawUtf8;
    chg_user: TNullableUtf8Text;
    chg_date: TNullableUtf8Text;
    weight: Double;
    order_point: Double;
    consumption: RawUtf8;
    has_roll: RawUtf8;
    precision: integer;
    item_code_par: TNullableUtf8Text;
    shelf_code: TNullableUtf8Text;
    iran_code: TNullableUtf8Text;
    expiry: RawUtf8;
    expiry_duration: integer;
    qty_source_control: RawUtf8;
    has_tax: RawUtf8;
    discountable: RawUtf8;
    discount_rate: Double;
    box_qty: integer;
    pack_qty: integer;
    brand: TNullableUtf8Text;
    item_type: RawUtf8;
    width_length: RawUtf8;
    commosionable: RawUtf8;
    has_qty: RawUtf8;
    has_weight: RawUtf8;
    has_length: RawUtf8;
    has_width: RawUtf8;
    has_tracking: RawUtf8;
    production_auto_receipt: RawUtf8;
    net_weight: Double;
    min_rate: Double;
    max_rate: Double;
    rate_transfer: Double;
    manufact_code: TNullableUtf8Text;
    supp_code: TNullableUtf8Text;
    rate_weight: Double;
    hs_code: TNullableUtf8Text;
    gtin: TNullableUtf8Text;
    item_kind: RawUtf8;
    price_list_conf: RawUtf8;
    tax_rate1: Double;
    tax_rate2: Double;
    itemIdTax: TNullableUtf8Text;
    tax_item_type: TNullableUtf8Text;

    class operator Initialize (out Dest: TItem);
  end;

  TItemList = array of TItem;

type
  [TableName('scm_item_group')]
  TItemGroup = record
    item_ser: RawUtf8;
    [PrimaryKey]
    grp_code: RawUtf8;
    descr: RawUtf8;
    old_code: TNullableUtf8Text;
    active: RawUtf8;
    next_level_exist: RawUtf8;
    group_level: integer;
    discount: Double;
    grp_code_par: TNullableUtf8Text;
    add_user: RawUtf8;
    add_date: RawUtf8;
    chg_user: TNullableUtf8Text;
    chg_date: TNullableUtf8Text;
  end;

  TItemGroupList = array of TItemGroup;

implementation

class operator TItem.Initialize(out Dest: TItem);
begin
  Dest.item_code := '';
  Dest.descr := '';
  Dest.&unit := '';
  Dest.min_level := 0;
  Dest.max_level := 0;
  Dest.reorder_level := 0;
  Dest.active := 'y';
  Dest.qc_reqd := 'n';
  Dest.supply_source := 'P';
  Dest.item_ser := '';
  Dest.purr_lead_time := 0;
  Dest.man_lead_time := 0;
  Dest.qc_lead_time := 0;
  Dest.rate_item := 0;
  Dest.add_user := '';
  Dest.add_date := '';
  Dest.weight := 0;
  Dest.order_point := 0;
  Dest.consumption := 'n';
  Dest.has_roll := 'n';
  Dest.precision := 0;
  Dest.expiry := 'n';
  Dest.expiry_duration := 0;
  Dest.qty_source_control := 'n';
  Dest.has_tax := 'y';
  Dest.discountable := 'y';
  Dest.discount_rate := 0;
  Dest.box_qty := 1;
  Dest.pack_qty := 1;
  Dest.item_type := 'good';
  Dest.width_length := 'n';
  Dest.commosionable := 'y';
  Dest.has_qty := 'n';
  Dest.has_weight := 'n';
  Dest.has_length := 'n';
  Dest.has_width := 'n';
  Dest.has_tracking := 'n';
  Dest.production_auto_receipt := 'n';
  Dest.net_weight := 0;
  Dest.min_rate := 0;
  Dest.max_rate := 0;
  Dest.rate_transfer := 0;
  Dest.rate_weight := 0;
  Dest.item_kind := 'gheir_sherkati';
  Dest.price_list_conf := 'n';
  Dest.tax_rate1 := 9;
  Dest.tax_rate2 := 0;
end;

end.
