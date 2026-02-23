unit DataSetRecord;

interface

uses
  mormot.core.base;

type
  TFieldValue = record
    Name: RawUtf8;
    Value: Variant;
  end;

  TFieldValues = TArray<TFieldValue>;

implementation

end.
