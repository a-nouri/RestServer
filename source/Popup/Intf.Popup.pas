unit Intf.Popup;

interface

uses
  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.core,
  mormot.db.sql,
  mormot.core.interfaces;

type
  TParameter = record
    Name: TNullableUtf8Text;
    Value: TNullableUtf8Text;
  end;

  TParameterList = array of TParameter;

type
  TInfo = record
    default_column: TNullableUtf8Text;
    form_caption: TNullableUtf8Text;
    remarks: TNullableUtf8Text;
  end;

type
  IPopupService = interface(IInvokable)
    ['{D026359D-90DD-4CD0-8E41-DA0E6DE60705}']

    function GetPopup(const form_name, field_name: RawUtf8; const parameters: TParameterList): TServiceCustomAnswer;
    function GetPopupInfo(const form_name, field_name: string): TServiceCustomAnswer;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IPopupService)]);

end.
