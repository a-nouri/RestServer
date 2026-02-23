program PassakRestServer;

{$I FastMM4Options.inc}

{$I RestServer.inc}

uses
  FastMM4,
  {$ifdef SERVICE}
  Vcl.SvcMgr,
  {$else}
  Vcl.Forms,
  {$endif }

  {$ifdef SERVICE}
  uWindowsService in '..\source\windows_service\uWindowsService.pas' {PassakRestService: TService},
  {$else}
  View.Server in '..\source\server\View.Server.pas' {frmMain},
  {$endif }
  RestServer in '..\source\server\RestServer.pas',
  model.creator in '..\source\server\model.creator.pas',
  Intf.Invoice in '..\source\scm\Invoice\Intf.Invoice.pas',
  Model.Invoice in '..\source\scm\Invoice\Model.Invoice.pas',
  Service.Invoice in '..\source\scm\Invoice\Service.Invoice.pas',
  Method.Invoice in '..\source\scm\Invoice\Method.Invoice.pas',
  Service.Inventory in '..\source\scm\Inventory\Service.Inventory.pas',
  Intf.Inventory in '..\source\scm\Inventory\Intf.Inventory.pas',
  Model.Inventory in '..\source\scm\Inventory\Model.Inventory.pas',
  utils.common.functions in '..\source\utils\utils.common.functions.pas',
  attributes in '..\source\attribute\attributes.pas',
  Model.AttachType in '..\source\attachment\Model.AttachType.pas',
  Service.Attachment in '..\source\attachment\Service.Attachment.pas',
  Intf.Attachment in '..\source\attachment\Intf.Attachment.pas',
  Intf.Chat in '..\source\chat\Intf.Chat.pas',
  Service.Chat in '..\source\chat\Service.Chat.pas',
  authentication.jwt in '..\source\auth\authentication.jwt.pas',
  intf.authentication.jwt in '..\source\auth\intf.authentication.jwt.pas',
  intf.Customer in '..\source\scm\Customer\intf.Customer.pas',
  Model.Customer in '..\source\scm\Customer\Model.Customer.pas',
  Service.Customer in '..\source\scm\Customer\Service.Customer.pas',
  intf.Items in '..\source\scm\Item\intf.Items.pas',
  Model.Items in '..\source\scm\Item\Model.Items.pas',
  Service.Items in '..\source\scm\Item\Service.Items.pas',
  utils.TranId in '..\source\utils\utils.TranId.pas',
  Passak.Exceptions in '..\source\utils\Passak.Exceptions.pas',
  Service.Authentication.Jwt in '..\source\auth\Service.Authentication.Jwt.pas',
  Intf.Popup in '..\Source\Popup\Intf.Popup.pas',
  Service.Popup in '..\source\Popup\Service.Popup.pas',
  Passak.HashAndEncrypt in '..\source\utils\Passak.HashAndEncrypt.pas',
  Passak.Consts in '..\source\utils\Passak.Consts.pas',
  Model.AuthUser in '..\source\auth\Model.AuthUser.pas',
  Intf.SaleOrder in '..\source\scm\SaleOrder\Intf.SaleOrder.pas',
  Model.SaleOrder in '..\source\scm\SaleOrder\Model.SaleOrder.pas',
  Service.SaleOrder in '..\source\scm\SaleOrder\Service.SaleOrder.pas',
  CRUD in '..\source\share\CRUD.pas',
  Validation in '..\source\share\Validation.pas',
  DBO in '..\source\share\DBO.pas',
  ErrorHandling in '..\source\share\ErrorHandling.pas',
  Model.Information_Schema in '..\source\Information_schema\Model.Information_Schema.pas',
  db.information_schema in '..\source\Information_schema\db.information_schema.pas',
  DataSetRecord in '..\source\share\DataSetRecord.pas',
  Info in '..\source\share\Info.pas',
  intf.info in '..\source\share\intf.info.pas',
  PingService in '..\source\ping\PingService.pas',
  MainServer in '..\source\server\MainServer.pas';

{$R *.res}

begin
  {$WARN SYMBOL_PLATFORM OFF}
   //ReportMemoryLeaksOnShutdown := DebugHook <> 0;
     ReportMemoryLeaksOnShutdown := True;
  {$WARN SYMBOL_PLATFORM ON}

  {$ifdef SERVICE}
  if not Application.DelayInitialize or Application.Installing then
    Application.Initialize;
  Application.CreateForm(TPassakRestService, PassakRestService);
  Application.Run;
  {$else}
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
  {$endif}
end.
