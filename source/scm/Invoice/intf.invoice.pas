unit intf.invoice;

interface

uses
  Model.Invoice,

  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.sql,
  mormot.core.interfaces,
  mormot.rest.server;

type
  IInvoiceService = interface(IInvokable)
    ['{C734BFE3-4668-4945-AA1E-627232EC3151}']

    function GetInvoiceInfo(): TServiceCustomAnswer;
    function GetInvoiceDetInfo(): TServiceCustomAnswer;

    procedure GetListJson1(var Json: RawJson);
    function  GetListJson2: RawJson;

    //function GetInvoiceList(const InvoiceOpenParams: TInvoiceOpenParams): RawJson;
    function GetInvoiceList(const DateFr, DateTo: string): RawJson;

    procedure Insert(const AInvoice: TInvoice; out ARes: RawUtf8);
    procedure Delete(const AInvoice_no: RawUtf8; out ARes: RawUtf8);
    procedure Update(const AInvoice: TInvoice; out ARes: RawUtf8);

    procedure GetLastInvoiceNo(out ARes: RawUtf8);

    procedure testCallBack(Ctxt: TRestServerUriContext);
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IInvoiceService)]);

end.
