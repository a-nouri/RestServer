unit intf.SaleOrder;

interface

uses
  Model.SaleOrder,
  intf.info,

  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.sql,
  mormot.core.interfaces;

type
  /// Line 1 <br>
  /// Line 2
  ISaleOrderService = interface(IInvokable)
    ['{FF620B3E-A62B-4FEA-B2F3-FABC98785EF7}']

    /// Orders <br> line 2
    function GetSaleOrderInfo(): TServiceCustomAnswer;
    function GetSaleOrderDetInfo(): TServiceCustomAnswer;

    function GetSaleOrderList(): TServiceCustomAnswer;
    function GetSaleOrderByCode(const code: RawUtf8): TServiceCustomAnswer;

    function GetSaleOrderDetListByCode(const sale_order: string): TServiceCustomAnswer;

    function InsertSaleOrder(const sale_order: TSaleOrder; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleteSaleOrder(const code: RawUtf8; const return_deleted_record: Boolean): TServiceCustomAnswer;
    function UpdateSaleOrder(const old_code: RawUtf8; const sale_order: TSaleOrder): TServiceCustomAnswer;

    function InsertSaleOrderDet(const sale_order_det: TSaleOrderDet; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleterSaleOrderDet(const code: RawUtf8; line_no: Integer; const return_deleted_record: Boolean): TServiceCustomAnswer;
    function UpdateSaleOrderDet(const old_code: RawUtf8; const sale_order_det: TSaleOrderDet): TServiceCustomAnswer;

    function InsertDocument(const sale_order_document: TSaleOrderDocument; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function UpdateDocument(const old_code: RawUtf8; const sale_order_document: TSaleOrderDocument): TServiceCustomAnswer;


    function InsertDocuments(const sale_order_documents: TSaleOrderDocumentArray; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function DeleterDocuments(const code: RawUtf8): TServiceCustomAnswer;
    function UpdateDocuments(const old_code: RawUtf8; const sale_order_documents: TSaleOrderDocumentArray): TServiceCustomAnswer;

    function GetNewCode(): TServiceCustomAnswer;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(ISaleOrderService)]);

end.
