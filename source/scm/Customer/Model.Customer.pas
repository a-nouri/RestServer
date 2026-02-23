unit Model.Customer;

interface

{$I mormot.defines.inc}
uses
  attributes,
  Data.FMTBcd,

  mormot.orm.core,
  mormot.core.base,
  mormot.orm.base,
  mormot.db.core,
  mormot.core.data,
  mormot.core.rtti;

type
  [TableName('scm_customer')]
  [ForeignKey('cust_group','scm_customer_group','code','CASCADE','RESTRICT')]
  [ForeignKey('acc_code_ar','fin_accounts','acc_code','CASCADE','RESTRICT')]
  [ForeignKey('zone','city_zone','code','CASCADE','RESTRICT')]
  [ForeignKey('area','zone_area','code','CASCADE','RESTRICT')]
  [ForeignKey('contact_code','fin_contacts','tran_id','CASCADE','RESTRICT')]
  [ForeignKey('price_list_type','scm_price_list_type','code','CASCADE','RESTRICT')]
  [ForeignKey('acc_code_adv','fin_accounts','acc_code','CASCADE','RESTRICT')]
  [ForeignKey('add_user','users','userid','CASCADE','RESTRICT')]
  [ForeignKey('chg_user','users','userid','CASCADE','RESTRICT')]
  [ForeignKey('site_code','sites','site_code','CASCADE','RESTRICT')]
  [ForeignKey('count_code','country','count_code','CASCADE','RESTRICT')]
  [ForeignKey('state_code','state','state_code','CASCADE','RESTRICT')]
  [ForeignKey('city_code','cities','city_code','CASCADE','RESTRICT')]
  [ForeignKey('acc_code_rchq','fin_accounts','acc_code','CASCADE','RESTRICT')]
  TCustomer = record
  public
    [PrimaryKey]
    [Length(10)]
    cust_code: TNullableUtf8Text;
    [Default('domestic')]
    [EnumField('domestic,foreign')]
    &type: TNullableUtf8Text;
    [Length(100)]
    descr: TNullableUtf8Text;
    [Nullable]
    [Length(7)]
    city_code: TNullableUtf8Text;
    [Nullable]
    [Length(3)]
    site_code: TNullableUtf8Text;
    [Nullable]
    [Length(5)]
    state_code: TNullableUtf8Text;
    [Nullable]
    [Length(5)]
    count_code: TNullableUtf8Text;
    [Nullable]
    [Length(200)]
    address: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    tel: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    email: TNullableUtf8Text;
    [Nullable]
    [Length(100)]
    manager_name: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    acc_code_ar: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    acc_code_adv: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    acc_code_rchq: TNullableUtf8Text;
    [Nullable]
    [Default('n')]
    [EnumField('y,n')]
    black_list: TNullableUtf8Text;
    [Length(15)]
    add_user: TNullableUtf8Text;
    [Length(8)]
    [IsJalaliDate]
    add_date: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    chg_user: TNullableUtf8Text;
    [Nullable]
    [Length(8)]
    [IsJalaliDate]
    chg_date: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    tin: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    sabt: TNullableUtf8Text;
    [Nullable]
    [Length(20)]
    pin: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    contract_no: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    fax: TNullableUtf8Text;
    [Nullable]
    [Length(14)]
    national_code: TNullableUtf8Text;
    [Length(3)]
    cust_group: TNullableUtf8Text;
    [Nullable]
    [Length(30)]
    contract_sign: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    shenase_melli: TNullableUtf8Text;
    [Default('company')]
    [EnumField('company,person,dolati,mosharekat,atbageirirani')]
    c_type: TNullableUtf8Text;
    [Nullable]
    [Length(30)]
    acc_no: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    tel2: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    mobile: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    tel3: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    fax2: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    mobile2: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    mobile3: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    email2: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    email3: TNullableUtf8Text;
    [Nullable]
    [Length(120)]
    website: TNullableUtf8Text;
    [Nullable]
    [Length(8)]
    [IsJalaliDate]
    birth_date: TNullableUtf8Text;
    [EnumField('m,f,na')]
    sex: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    tel_inner: TNullableUtf8Text;
    [Nullable]
    [Length(10)]
    area_code: TNullableUtf8Text;
    [EnumField('enduser,general,export,foreign_no_office,5,6,7,8')]
    buyer_type: TNullableUtf8Text;
    [Default(0)]
    [Min(0)]
    credit: TNullableFloat;
    [Nullable]
    [Length(30)]
    contact_person: TNullableUtf8Text;
    [Default('n')]
    [EnumField('y,n')]
    agent: TNullableUtf8Text;
    [Default(0)]
    [Min(0)]
    discount_rate: TNullableFloat;
    [Default('y')]
    [EnumField('y,n')]
    active: TNullableUtf8Text;
    [Nullable]
    [Length(10)]
    zone: TNullableUtf8Text;
    [Nullable]
    [Length(12)]
    area: TNullableUtf8Text;
    [Default(0)]
    visit_tour: TNullableInteger;
    [Nullable]
    [Length(10)]
    contact_code: TNullableUtf8Text;
    [Nullable]
    [Length(10)]
    price_list_type: TNullableUtf8Text;
    [Nullable]
    [Length(15)]
    idno: TNullableUtf8Text;
    [Nullable]
    [Length(10)]
    empno: TNullableUtf8Text;
    [Nullable]
    [Length(200)]
    address2: TNullableUtf8Text;
    [Nullable]
    [Length(200)]
    address3: TNullableUtf8Text;

    class operator Initialize (out Dest: TCustomer);
  end;

  TCustomerArray = TArray<TCustomer>;

  TMyBCd = type TBcd;

implementation

class operator TCustomer.Initialize(out Dest: TCustomer);
begin
  Dest.cust_code := '';
  Dest.&type := 'domestic';
  Dest.descr := '';
  Dest.add_user := '';
  Dest.add_date := '';
  Dest.cust_group := '';
  Dest.c_type := 'company';
  Dest.sex := '';
  Dest.buyer_type := '';
  Dest.credit := 0;
  Dest.agent := 'n';
  Dest.discount_rate := 0;
  Dest.active := 'y';
  Dest.visit_tour := 0;
end;

{procedure TCustomer.SetDefaults;
begin

end;}

end.
