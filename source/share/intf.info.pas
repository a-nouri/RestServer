unit intf.info;

interface

uses
  mormot.core.interfaces,
  mormot.core.base;

type
  IInfo = interface(IInvokable)
    ['{196D469B-69FA-4479-BD20-ED01D174FC5C}']

    function GetInfo(ATableName: string): TServiceCustomAnswer;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IInfo)]);

end.
