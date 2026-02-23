unit intf.Customer;

interface

uses
  Data.FMTBcd,

  Model.Customer,
  intf.info,

  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.sql,
  mormot.db.rad,
  mormot.db.core,
  mormot.core.interfaces;

type
  /// Customer Service <br>
  /// تست فارسی
  ICustomerService = interface(IInvokable)
    ['{5630F878-FFF3-4BDC-BC13-EED638AB4F19}']

    /// Line 1 <br> Line 2
    function  GetCustomerInfo(): TServiceCustomAnswer;
    function  GetCustomerGroupInfo(): TServiceCustomAnswer;

    function GetCustomerList: TServiceCustomAnswer;
    function GetCustomerGroupList(): TServiceCustomAnswer;
    function GetCustomerByCode(const cust_code: RawUtf8): TServiceCustomAnswer;

    function TestBcd(const cust_code: TBCd): TServiceCustomAnswer;

    function InsertCustomer(const customer: TCustomer; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleteCustomer(const cust_code: RawUtf8; const return_deleted_record: Boolean): TServiceCustomAnswer;
    function UpdateCustomer(const old_cust_code: RawUtf8; const customer: TCustomer): TServiceCustomAnswer;

    //function GetInfo(): TServiceCustomAnswer;

    function GetNewCustCode(): TServiceCustomAnswer;
    function TestCurrentUser(): TServiceCustomAnswer;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(ICustomerService)]);

end.
