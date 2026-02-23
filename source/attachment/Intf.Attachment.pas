unit Intf.Attachment;

interface
uses
  Model.AttachType,

  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.sql,
  mormot.core.interfaces;

type
  IAttachmentService = interface(IInvokable)
    ['{171DE84D-5F95-42FB-8DC7-7829E3BE93C1}']

    function GetAttachTypeList: RawJson;

    function Insert(const AAttachType: TAttachType{; out ARes: RawUtf8}): TServiceCustomAnswer ;
    function Delete(const ACode: RawUtf8{; out ARes: RawUtf8}): TServiceCustomAnswer ;
    function Update(const AAttachType: TAttachType; OldCode: RawUtf8{; out ARes: RawUtf8}): TServiceCustomAnswer ;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IAttachmentService)]);

end.
