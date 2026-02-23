unit intf.authentication.jwt;

interface

uses
  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.sql,
  mormot.core.interfaces;
type
  IAuthentication = interface(IInvokable)
    ['{6D774E3B-0922-49A8-B5DC-3312A3E9B2CF}']

    function Login(username, password: RawUTF8): TServiceCustomAnswer;
    function RefreshToken(const username, password: RawUTF8): TServiceCustomAnswer;
    function IsTokenValid(): TServiceCustomAnswer;
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IAuthentication)]);

end.
