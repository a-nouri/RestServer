unit Model.AttachType;

interface

uses
  mormot.orm.core,
  mormot.core.base,
  mormot.orm.base,
  mormot.db.core,
  mormot.core.data,
  attributes;

type
  [TableName('attach_type')]
  TAttachType = record
    [PrimaryKey]
    code: RawUtf8;
    descr: RawUtf8;
  end;

implementation

end.
