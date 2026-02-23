unit Info;

interface

uses
  mormot.soa.server,
  mormot.core.interfaces,
  mormot.core.os,
  mormot.db.sql,
  mormot.core.base,
  mormot.rest.server,

  Passak.Exceptions,
  db.information_schema,
  intf.info,
  RestServer;

type
  TInfo = class(TInjectableObjectRest, IInfo)
  private
  public
    constructor Create(aServer: TRestServer); overload;

    function GetConnection(out pmoConnection: TSqlDBConnection): Boolean;
    function GetInfo(ATableName: string): TServiceCustomAnswer;
  published
  end;

implementation

function TInfo.GetConnection(out pmoConnection: TSqlDBConnection): Boolean;
begin
  Result := TPassakRest(Server).GetConnection(pmoConnection);
end;

function TInfo.GetInfo(ATableName: string): TServiceCustomAnswer;
var
  LJson: RawUtf8;
  LDbconn: TSqlDBConnection;
begin
  GetConnection(LDbconn);

  LJson := TInformationSchema.GetInfo(Server, LDbconn.Properties.DatabaseName, ATableName);

  Result.Status := HTTP_SUCCESS;
  Result.Content := LJson;
end;

constructor TInfo.Create(aServer: TRestServer);
begin
  fServer := aServer;
  inherited Create;
end;

end.
