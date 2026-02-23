unit Intf.Inventory;

interface

uses
  Model.Inventory,

  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.core.interfaces;

type
  IInventoryService = interface(IInvokable)
    ['{42BDBA9A-28D0-484F-8E48-72B23CF72CD4}']

    function GetInvReceiptList(const DateFr, DateTo: string): RawJson;
    function GetInvIssueList(const InvReceiptOpenParams: TInvReceiptOpenParams): RawJson;

    procedure Insert(const AInvoice: TInvtrace; out ARes: RawUtf8);
    procedure Delete(const AInvoice_no: RawUtf8; out ARes: RawUtf8);
    procedure Update(const AInvoice: TInvtrace; out ARes: RawUtf8);

    function Update_Invtrace_Det(const invtrace_in_param: TUpdate_invtrace_in_param): TUpdate_invtrace_out_param;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IInventoryService)]);

end.
