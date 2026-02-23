unit MainServer;

interface

uses
  System.SysUtils,
  System.IniFiles,
  Winapi.Windows,
  System.Classes,

  mormot.orm.core,
  mormot.core.base,
  mormot.db.sql.zeos,
  mormot.net.sock,
  mormot.rest.http.server,
  mormot.db.raw.sqlite3,
  mormot.core.log,
  mormot.crypt.core,
  mormot.core.text,
  mormot.crypt.jwt,
  mormot.crypt.secure,
  mormot.rest.server,
  mormot.soa.core,
  mormot.core.os,
  mormot.soa.codegen,
  mormot.rest.core,
  mormot.core.zip,
  mormot.net.async,
  mormot.net.http,

  model.creator,
  RestServer,
  Passak.Consts,
  Service.Invoice,
  authentication.jwt,
  Service.Authentication.Jwt,
  intf.authentication.jwt,
  intf.invoice,
  Service.Customer,
  intf.Customer,
  Service.Items,
  intf.Items,
  Service.Popup,
  Intf.Popup,
  Service.Inventory,
  Intf.Inventory,
  Service.SaleOrder,
  intf.SaleOrder,
  Passak.Exceptions,
  ErrorHandling,
  PingService,
  Passak.HashAndEncrypt,
  Dialogs;

type
  TConnectionParameter = record
    Database: string;
    Server: string;
    UserName: string;
    Password: string;
    Port: integer;
    Compress: string;
    Charset: string;
  end;

type
  TMainServer = class
  private
    LogFamily: TSynLogFamily;
    MyModel: TOrmModel;

    fDbConnection: TSQLDBZEOSConnectionProperties;
    fPassakServer: TPassakRest;

    fFileServer: THttpProxyServer;
    fFileServerSettings: THttpProxyServerSettings;

    fHTTPServer: TRestHttpServer;//TSQLHttpServer;
    fWebSocketServer: TRestHttpServer;//TSQLHttpServer;

    InvoiceService: TInvoiceService;
    FmemLog: TStrings;

    function OnError(Ctxt: TRestServerUriContext; E: Exception): boolean;
    function OnStartUri(var Call: TRestUriParams): integer;
    procedure OnRequest(var Call: TRestUriParams);
    function onStart(var Call: TRestUriParams): integer;
    function GetConnectionParameter: TConnectionParameter;

    function FileServerOnBeforeRequest(Ctxt: THttpServerRequestAbstract): cardinal;
    procedure SetmemLog(const Value: TStrings);
  public
    constructor Create;
    destructor Destroy; override;

    procedure StopServer;
    procedure StartServer(aUseHttps: Boolean);

    procedure ChangeDatabase(ANewDbName: string);

    property PassakServer: TPassakRest read fPassakServer;
    property memLog: TStrings read FmemLog write SetmemLog;
  end;

implementation

procedure TMainServer.ChangeDatabase(ANewDbName: string);
begin
  fDbConnection.ZeosURL.Database := ANewDbName;
end;

constructor TMainServer.Create;
var
  LConnectionParameter: TConnectionParameter;
  LDbUri: RawUtf8;
begin
  LConnectionParameter := GetConnectionParameter;

  LDbUri := 'zdbc:mysql://' + LConnectionParameter.Server + ':' +
    LConnectionParameter.Port.ToString + '/' + LConnectionParameter.Database + '?'+
    'username=' + LConnectionParameter.UserName + ';password=' + LConnectionParameter.Password;

  fDbConnection := TSQLDBZEOSConnectionProperties.Create(LDbUri, '', '', '');
  fDbConnection.ZeosURL.Properties.Values['Compress'] := LConnectionParameter.Compress;
  fDbConnection.ZeosURL.Properties.Values['codepage'] := LConnectionParameter.Charset;
  fDbConnection.ConnectionTimeOutMinutes := 1;

  LogFamily := SQLite3Log.Family;
  LogFamily.Level := LOG_VERBOSE;
  LogFamily.PerThreadLog := ptIdentifiedInOnFile;
  LogFamily.AutoFlushTimeOut := 5;

  memLog := nil;
end;

destructor TMainServer.destroy;
begin

  inherited;
end;

function TMainServer.FileServerOnBeforeRequest(Ctxt: THttpServerRequestAbstract): cardinal;
begin
  Ctxt.OutCustomHeaders := Ctxt.OutCustomHeaders + #13#10 +
      'Access-Control-Allow-Origin: http://localhost:8282' + #13#10 +
      'Access-Control-Allow-Methods: GET, OPTIONS';
end;

procedure TMainServer.SetmemLog(const Value: TStrings);
begin
  FmemLog := Value;
end;

procedure TMainServer.StartServer(aUseHttps: Boolean);
var
  vGuid : TGUID;
  //vPath: TFileName;
  tls: TNetTlsContext;
begin

  //LogFamily.EchoToConsole := LOG_VERBOSE;

  {$ifdef MAX_SQLFIELDS_192}
   ShowMessage(MAX_SQLFIELDS.ToString);
  {$endif MAX_SQLFIELDS_192}

  //aPassakServer.AuthenticationRegister();
  //aPassakServer.ServicesRouting := TSQLRestRoutingREST_JWT;

  //fDbConnection.ZeosURL.Properties.Values['ConnectionTimeout'] := '30';

  //aDbConnection := TSqlDBUniDACConnectionProperties.Create( 'MySQL?Server=localhost;Port=3306', 'passak_utf', 'admin', '115599' );

  LogFamily.Add.Log(sllInfo, 'myCheck 1');

  MyModel := CreatePassakModel;
  //vPath := MakePath([Executable.ProgramFilePath, Executable.ProgramName+'.edb']);

  //OrmMapExternalAll(MyModel, fDbConnection, []);

  //var LMapping := OrmMapExternal(MyModel, TJwtAuthUser ,fDbConnection, 'users');

  //MyModel.Props[TJwtAuthUser].ExternalDB.MapField();

  //VirtualTableExternalMap

  //var LMapping := MyModel.VirtualTableRegister(TJwtAuthUser, TormVirtualTableUsers, 'users', fDbConnection);

  //LMapping.MapField('Id', 'Id');
  //LMapping.MapField('LogonName', 'userid');
  //LMapping.MapField('DisplayName', 'f_name');

  //LMapping := OrmMapExternal(MyModel, TAuthGroup ,fDbConnection, 'authgroup');

  var LCertificateFile := MakePath([Executable.ProgramFilePath, 'keys', 'server.pfx']);

  var PrivateKeyFile := MakePath([Executable.ProgramFilePath, 'keys', 'server.key']);
  //var PrivateKeyFile := '';

  if aUseHttps then
    InitNetTlsContext(tls, {server=}true, LCertificateFile, PrivateKeyFile, '', '');

  fFileServerSettings := THttpProxyServerSettings.Create;
  var LFileServerPath: TFileName := Executable.ProgramFilePath;
  LFileServerPath := IncludeTrailingPathDelimiter(LFileServerPath);
  fFileServerSettings.AddFolder(LFileServerPath + 'SwaggerFiles','');

  fFileServerSettings.Server.Port := '8281';

  if aUseHttps then
  begin
    fFileServerSettings.Server.CertificateFile := LCertificateFile;
    fFileServerSettings.Server.SetupTls(tls);
  end;

  fFileServer := THttpProxyServer.Create(fFileServerSettings);
  fFileServer.Start();

  LogFamily.Add.Log(sllInfo, 'myCheck 2');
  //fFileServer.Server.OnBeforeRequest := FileServerOnBeforeRequest;

  //fFileServer.Server.OnBeforeRequest

  //ShowMessage(fFileServerSettings.Server.Port);

  //aPassakServer  := TRestServerFullMemory.Create(MyModel);
  fPassakServer := TPassakRest.Create(MyModel, fDbConnection, False);

  LogFamily.Add.Log(sllInfo, 'myCheck 3');

  fPassakServer.UseHttps := aUseHttps;

  //fPassakServer.CreateMissingTables(0, [itoNoAutoCreateUsers,itoNoAutoCreateGroups{,itoNoAutoCreateGroups}]);
  //fPassakServer.Options := fPassakServer.Options + [rsoCookieSecure, rsoNoTableURI];

  fPassakServer.AuthenticationUnregisterAll;

  fPassakServer.fRestServerAuthentication := fPassakServer.AuthenticationRegister(TRestServerAuthenticationJWT);
  fPassakServer.ServicesRouting := TRestRoutingREST_JWT;

  LogFamily.Add.Log(sllInfo, 'myCheck 4');

  //fPassakServer.OnAuthenticationUserRetrieve := AuthenticationUserRetrieve;

  CreateGUID(vGUID);
  var secret := Sha256(GUIDToRawUTF8(vGUID));
  fPassakServer.JWTForUnauthenticatedRequest := JWT_CLASS[saSha256].Create(secret, 0, [jrcIssuer, jrcSubject], [], JWTDefaultTimeout);

  fPassakServer.ServiceMethodByPassAuthentication('AuthTest');
  fPassakServer.ServiceMethodByPassAuthentication('IsValidToken');
  fPassakServer.ServiceMethodByPassAuthentication('RefreshToken');
  fPassakServer.ServiceMethodByPassAuthentication('Swagger');
  fPassakServer.ServiceMethodByPassAuthentication('GetSesssions');
  fPassakServer.ServiceMethodByPassAuthentication('TestGetKeyColumnUsage');

  LogFamily.Add.Log(sllInfo, 'myCheck 5');

  //fPassakServer.Router
  {fPassakServer.BypassOrmAuthentication := [mNone, mGET, mPOST, mPUT, mDELETE, mHEAD, mBEGIN, mEND,
    mABORT, mLOCK, mUNLOCK, mSTATE, mPATCH, mOPTIONS];}

  fPassakServer.SessionClass := TAuthSession; // Inject Custom TAuthSession

  //Auth := TJWTAuthentication.Create(aPassakServer ,'your-strong-secret-key', 60);
  //aJWTEngine := TJWTHS256.Create('test', 60000, [jrcIssuer, jrcExpirationTime], [], 60);
  //aPassakServer.JwtForUnauthenticatedRequest := aJWTEngine;

  //aPassakServer.AuthenticationRegister(TJWTAuthentication);

  //aPassakServer.ServiceDefine( TInvoiceService.Create( aDbConnection ), [IInvoiceService]);
  //InvoiceService := TInvoiceService.Create(aDbConnection);

  var LPingServiceFactory := fPassakServer.ServiceRegister(TPingService, [TypeInfo(IPingService)], sicShared, '8');
  //var LCustomerService := aPassakServer.ServiceDefine(TCustomerService, [ICustomerService], sicShared, '3');
  LPingServiceFactory.ResultAsJsonObjectWithoutResult := True;
  LPingServiceFactory.ByPassAuthentication := True; //We can bypass authentication

  LogFamily.Add.Log(sllInfo, 'myCheck 6');

  var LAuthService := fPassakServer.ServiceRegister(TAuthenticationService, [TypeInfo(IAuthentication)], sicShared, '5');
  //var LInvoiceService := aPassakServer.ServiceDefine(TInvoiceService, [IInvoiceService], sicShared, '5');
  LAuthService.ResultAsJsonObjectWithoutResult := False;
  LAuthService.ByPassAuthentication := True; //We can bypass authentication

  var LInvoiceService := fPassakServer.ServiceRegister(TInvoiceService, [TypeInfo(IInvoiceService)], sicShared, '1');
  //var LInvoiceService := aPassakServer.ServiceDefine(TInvoiceService, [IInvoiceService], sicShared, '1');
  LInvoiceService.ResultAsJsonObjectWithoutResult := False;
  LInvoiceService.ByPassAuthentication := False; //We can bypass authentication

  LogFamily.Add.Log(sllInfo, 'myCheck 7');

  //var LCustomerServiceFactory := fPassakServer.ServiceRegister(LCustomerService, [TypeInfo(ICustomerService)], '3');
  var LCustomerServiceFactory := fPassakServer.ServiceRegister(TCustomerService, [TypeInfo(ICustomerService)], sicShared, '3');
  //var LCustomerService := aPassakServer.ServiceDefine(TCustomerService, [ICustomerService], sicShared, '3');
  LCustomerServiceFactory.ResultAsJsonObjectWithoutResult := True;
  LCustomerServiceFactory.ByPassAuthentication := False; //We can bypass authentication
  //LCustomerService.SetTimeoutSec(100000);

  //var ItemService := TItemService.Create(fPassakServer, ['scm_item']);
  //var ItemService := TItemService.CreateWithResolverAndRest(fPassakServer.ServiceContainer, fPassakServer.ServiceContainer, fPassakServer);
  //var LItemServiceFactory := fPassakServer.ServiceRegister(ItemService, [TypeInfo(IItemService)], '4');
  var LItemServiceFactory := fPassakServer.ServiceRegister(TItemService, [TypeInfo(IItemService)], sicShared, '4');
  //var LItemService := aPassakServer.ServiceDefine(TItemService, [IItemService], sicShared, '4');
  LItemServiceFactory.ResultAsJsonObjectWithoutResult := False;
  LItemServiceFactory.ByPassAuthentication := False; //We can bypass authentication

  LogFamily.Add.Log(sllInfo, 'myCheck 8');

  var LPopupService := fPassakServer.ServiceRegister(TPopupService, [TypeInfo(IPopupService)], sicShared, '6');
  //var LPopupService := aPassakServer.ServiceDefine(TCustomerService, [ICustomerService], sicShared, '6');
  LPopupService.ResultAsJsonObjectWithoutResult := False;
  LPopupService.ByPassAuthentication := False; //We can bypass authentication

  //InventoryService := TInventoryService.Create(aDbConnection);
  //aPassakServer.ServiceDefine(TInventoryService, [IInventoryService], sicShared,'2')
  //  .ResultAsJsonObjectWithoutResult := True;
  fPassakServer.ServiceRegister(TInventoryService, [TypeInfo(IInventoryService)], sicShared,'2')
    .ResultAsJsonObjectWithoutResult := False;

  //var SaleOrderService := TSaleOrderService.Create(fPassakServer, ['scm_sorder','scm_sorder_det']);
  //var LSaleOrderServiceFactory := fPassakServer.ServiceRegister(SaleOrderService, [TypeInfo(ISaleOrderService)], '7');
  var LSaleOrderServiceFactory := fPassakServer.ServiceRegister(TSaleOrderService, [TypeInfo(ISaleOrderService)], sicShared, '7');
  //var LSaleOrderServiceFactory := aPassakServer.ServiceDefine(TCustomerService, [ICustomerService], sicShared, '7');
  LSaleOrderServiceFactory.ResultAsJsonObjectWithoutResult := True;
  LSaleOrderServiceFactory.ByPassAuthentication := False; //We can bypass authentication
  //LSaleOrderServiceFactory.SetTimeoutSec(100000);}

  LogFamily.Add.Log(sllInfo, 'myCheck 9');

  //aPassakServer.ServiceRegister(TAttachmentService, [TypeInfo(IAttachmentService)], sicShared, '3')
  //  .ResultAsJsonObjectWithoutResult := True;

  //var jwt := TJwtHS512.Create('Abdollah Nouri 123', 60000, [jrcIssuer, jrcSubject, jrcExpirationTime], [], 50);
  //aPassakServer.JwtForUnauthenticatedRequest := jwt;
  //var aaaa := TRestServerAuthentication.Create(aPassakServer);

  //var aaa := aPassakServer.AuthenticationRegister(TRestServerAuthentication);

  fPassakServer.ServiceMethodRegister('reports', InvoiceService.testCallBack, True); //thired param is ByPassAuthentication

  LogFamily.Add.Log(sllInfo, 'myCheck 10');

  //aPassakServer.JwtForUnauthenticatedRequest := ;

  //aPassakServer.ServiceRegister(TChatService,[TypeInfo(IChatService)],sicShared);

  var LTemplates := MakePath([Executable.ProgramFilePath, 'templates'], True);
  var LSourcePath := 'D:\My Systems\Mysql\passak\RestServer\source\scm\Customer';
  LSourcePath := LSourcePath + ';' + 'D:\My Systems\Mysql\passak\RestServer\source\scm\SaleOrder';

  AddToServerWrapperMethod(fPassakServer,[LTemplates], LSourcePath);

  LogFamily.Add.Log(sllInfo, 'myCheck 11');

  //fHTTPServer := TRestHttpServer.Create(HttpPort, [fPassakServer], '+', useHttpApiRegisteringURI, 32, secTLSSelfSigned);
  //var CertificateFile := 'D:\My Systems\Mysql\passak\RestServer\bin\keys\server.crt';

  if aUseHttps then
    fHTTPServer := TRestHttpServer.Create(HttpPort, [fPassakServer], '+', useHttpAsync ,32,
      secTLS,'','',[rsoCompressSynLZ,rsoCompressGZip],@tls)
  else
    fHTTPServer := TRestHttpServer.Create(HttpPort, [fPassakServer], '+', useHttpAsync);

  fHttpServer.Route.Get('/root/Customer/<id>', '/root/CustomerService/GetCustomerByCode?cust_code=<id>');
  fHttpServer.Route.Post('/root/Customer/Insert', '/root/CustomerService/InsertCustomer');
  //fHttpServer.RootRedirectToUri()

  LogFamily.Add.Log(sllInfo, 'myCheck 12');

  fPassakServer.OnErrorUri := OnError;
  //fPassakServer.OnStartUri := onStart;
  (*aWebSocketServer := TRestHttpServer.Create( HttpPortWebSocket, [aPassakServer], '+', WEBSOCKETS_DEFAULT_MODE);

  //aPassakServer.OnStartUri := OnStartUri;

  var aaa := aPassakServer.ServiceDefine(TChatService, [IChatService], sicShared).
      SetOptions([], [optExecLockedPerInterface]); // thread-safe fConnected[]
  aaa.ByPassAuthentication := true;

  aWebSocketServer.WebSocketsEnable(aPassakServer,PROJECT31_TRANSMISSION_KEY{, False,[]})^.SetFullLog; // full verbose logs for this demo);*)

  //aHTTPServer.Route.Get('/Invoice/GetInvoiceList','root/InvoiceService/GetInvoiceList');

  //fHttpServer.Route.Post('/CustomerService/Insert/Customer','root/CustomerService/InsertCustomer');

  fHttpServer.AccessControlAllowOrigin := '*'; // allow cross-site AJAX queries

  //ThreadSafeUsers := TThreadSafeUsers.Create;

  LogFamily.Add.Log(sllInfo, 'myCheck 13');

  //aHTTPServer.OnCustomRequest := OnRequest;

  if Assigned(memLog) then
  begin
    memLog.Add('Background server is running.'#10);
    memLog.Add('Cross-Platform wrappers are available at ' + HttpPort + '/' + HttpRoot);

    memLog.Add('InvoiceService: http://localhost:' + HttpPort + '/' + HttpRoot +
      '/InvoiceService/GetInvoiceList');
    memLog.Add('AttachmentService: http://localhost:' + HttpPort + '/' + HttpRoot +
      '/AttachmentService/GetAttachTypeList');

  //  http://localhost:8282/root/InvoiceService/GetInvoiceList?DateFr=14020101&DateTo=14020120

    memLog.Add('Authentication: http://localhost:' + HttpPort + '/root/Auth?UserName=User&Password=synopse');
    memLog.Add('Secret is: ' + secret);

    memLog.Add('Swagger: ' + 'https://petstore.swagger.io/?url=http://localhost:' + HttpPort + '/' +
      HttpRoot + '/wrapper/Swagger/mORMotClient.json.txt#/');
  end;
end;

function TMainServer.OnError(Ctxt: TRestServerUriContext; E: Exception): boolean;
var
  LErrorJson: Variant;
begin
  //ShowMessage(Ctxt.Call^.Url);
  if E is EMyError then
  begin
    LErrorJson := TErrorHandling.HandleError(E);
    Ctxt.ReturnsJson(LErrorJson, EMyError(E).StatusCode, False, twJsonEscape, False, '', True);
  end
  else
  begin
    LErrorJson := TErrorHandling.HandleError(E);
    Ctxt.ReturnsJson(LErrorJson, 500, False, twJsonEscape, False, '', True);
  end;
  Result := False;
end;

procedure TMainServer.StopServer;
begin
  if Assigned(fPassakServer) then
    fPassakServer.Shutdown();

  if Assigned(fDbConnection) then
    FreeAndNil(fDbConnection);

  FreeAndNil(fHTTPServer);

  FreeAndNil(fWebSocketServer);
  if Assigned(fPassakServer) then
    FreeAndNil(fPassakServer);

  if Assigned(MyModel) then
    FreeAndNil(MyModel);

  if Assigned(fFileServer) then
    fFileServer.Free;

  if Assigned(fFileServerSettings) then
    fFileServerSettings.Free;
end;

function TMainServer.GetConnectionParameter: TConnectionParameter;
var
  LIni: TIniFile;
begin
  LIni := TIniFile.Create(ChangeFileExt(Executable.ProgramFileName,'.ini'));
  try
    if LowerCase(LIni.ReadString('Data','terminate_all_clients','false')) = 'true' then
    begin
      TerminateProcess(GetCurrentProcess,0);
    end;

    Result.Server := LIni.ReadString('Data','Server','');
    Result.Database := LIni.ReadString('Data','Database','');
    Result.Port := LIni.ReadInteger('Data','Port',3306);
    Result.UserName := LIni.ReadString('Data','database_user',THashAndCrypt.HexToString({'YWRtaW4='} '61646D696E'));
    Result.UserName := THashAndCrypt.Rc6Decrypt(Result.UserName,THashAndCrypt.HexToString({'YWxpYWJkb2xsYWhzYWxlaA=='} '616C696162646F6C6C616873616C6568'));//aliabdollahsaleh
    Result.Password := LIni.ReadString('Data','database_password',THashAndCrypt.HexToString({'MTE1NTk5'} '313135353939'));//115599
    Result.Password := THashAndCrypt.Rc6Decrypt(Result.Password,THashAndCrypt.HexToString({'YWxpYWJkb2xsYWhzYWxlaA'} '616C696162646F6C6C616873616C6568'));//aliabdollahsaleh
    Result.Compress := LIni.ReadString('Data','Compress','True');
    Result.Charset := 'utf8';

  finally
    FreeAndNil(LIni);
  end;
end;

function TMainServer.OnStartUri(var Call: TRestUriParams): integer;
begin
  //memLog.Lines.Add(call.Url);
end;

procedure TMainServer.OnRequest(var Call: TRestUriParams);
var
  LOut: RawByteString;
begin
// Compress the response using gzip
  LOut := Call.OutBody;
  Call.OutHead := Call.OutHead + 'Content-Encoding: gzip'#13#10;
  Call.OutBody := CompressGZip(LOut, True);
  Call.OutBody := LOut;
end;

function TMainServer.onStart(var Call: TRestUriParams): integer;
begin
   //ShowMessage(Call.InBody);
end;

end.
