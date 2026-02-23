unit uWindowsService;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.SvcMgr,
  Vcl.Dialogs,
  //mormot.core.os,
  MainServer;

type
  TPassakRestService = class(TService)
    procedure ServiceStart(Sender: TService; var Started: Boolean);
  private
    fMainServer: TMainServer;
  public
    function GetServiceController: TServiceController; override;
  end;

var
  PassakRestService: TPassakRestService;

implementation

{$R *.dfm}

procedure ServiceController(CtrlCode: DWord); stdcall;
begin
  PassakRestService.Controller(CtrlCode);
end;

function TPassakRestService.GetServiceController: TServiceController;
begin
  Result := ServiceController;
end;

procedure TPassakRestService.ServiceStart(Sender: TService; var Started: Boolean);
begin
  fMainServer := TMainServer.Create;
  fMainServer.StartServer(True);
end;

end.
