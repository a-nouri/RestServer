unit RestServer;

interface

{$I mormot.defines.inc}
uses
  System.SysUtils,
  Vcl.Dialogs,

  mormot.core.base,
  mormot.orm.core,
  mormot.rest.sqlite3,
  mormot.db.raw.sqlite3.static,
  mormot.rest.server,
  mormot.rest.core,
  mormot.rest.http.server,
  mormot.core.os,
  mormot.db.raw.sqlite3,
  mormot.core.variants,
  mormot.rest.memserver,
  mormot.db.sql,
  mormot.db.sql.zeos,
  mormot.db.rad.unidac,
  mormot.crypt.jwt,
  mormot.crypt.core,
  mormot.net.openapi,
  mormot.core.datetime,
  mormot.core.buffers,
  mormot.core.unicode,
  mormot.core.text,
  mormot.crypt.secure,
  mormot.orm.base,

  model.creator,
  utils.common.functions,
  Passak.Consts,
  Passak.Exceptions,
  Model.AuthUser,
  db.information_schema;

type
  //TConnectionProc = reference to procedure(const Conn: TSqlDBConnection);
  //TPassakRest = class(TRestServerFullMemory)
  TPassakRest = class(TRestServerDB)
  strict private
    //FConnectionPool: TSqlDBUniDACConnectionProperties;
    FConnectionPool: TSQLDBZEOSConnectionProperties;
  private
    function ServerOnBeforeUri(Ctxt: TRestServerUriContext): Boolean;
    procedure LoadUsers(ADBConn: TSqlDBConnection);
    //function AuthenticationUserRetrieve(Sender: TRestServerAuthentication;
    //   Ctxt: TRestServerUriContext; aUserID: TID;
    //   const aUserName: RawUtf8): TAuthUser;
  public
    UseHttps: Boolean;
    fRestServerAuthentication: TRestServerAuthentication;

    constructor Create(aModel: TOrmModel; aDBConn: {TSqlDBUniDACConnectionProperties}TSQLDBZEOSConnectionProperties;
      aHandleUserAuthentication: boolean = false); overload;

    destructor Destroy; override;

    //procedure GetConnection(Proc: TConnectionProc); overload;
    function GetConnection(out pmoConnection: TSqlDBConnection): Boolean; {overload;}

    function onSessionCreate1(Sender: TRestServer; Session: TAuthSession;
      Ctxt: TRestServerUriContext): boolean;

  published
    //procedure testCallBack(Ctxt: TRestServerUriContext);
    property ConnectionPool: {TSqlDBUniDACConnectionProperties}TSQLDBZEOSConnectionProperties
      read FConnectionPool;

    function AuthTest(Ctxt: TRestServerURIContext): boolean;
    procedure GetSesssions(Ctxt: TRestServerURIContext);
    function IsValidToken(aParams: TRestServerURIContext): Integer;
    function IsValidToken2(aParams: TRestServerURIContext; out data: RawJson): Boolean;
    function RefreshToken(aParams: TRestServerURIContext): Integer;
    procedure Swagger(Ctxt: TRestServerUriContext);

    procedure TestGetKeyColumnUsage(aParams: TRestServerURIContext);
  end;

implementation

{function TPassakRest.AuthenticationUserRetrieve(Sender: TRestServerAuthentication; Ctxt: TRestServerUriContext; aUserID: TID;
  const aUserName: RawUtf8): TAuthUser;
var
  LRows: ISqlDBRows;
begin
  LRows := Self.ConnectionPool.Execute('select * from users where userid=?', [aUserName]);

  if LRows.Step() then
  begin
    Result := TAuthUser.Create;
    Result.LogonName := aUserName;
    Result.PasswordPlain := 'synopse';
    //Result.GroupRights := ;
    Result.IDValue := LRows['id'];
    Result.DisplayName := aUserName;
  end;

end;}

constructor TPassakRest.Create(aModel: TOrmModel; aDBConn: {TSqlDBUniDACConnectionProperties}TSQLDBZEOSConnectionProperties;
  aHandleUserAuthentication: boolean = false);
var
  LFileName: TFileName;
  LDBConn: TSqlDBConnection;
begin
  LFileName := MakePath([Executable.ProgramFilePath, Executable.ProgramName + '.db']);
  if FileExists(LFileName) then
  begin
    if not DeleteFile(LFileName) then
    begin
      raise Exception.Create('can not delete file' + #13#10 + LFileName);
    end;
  end;

  inherited Create(aModel, LFileName, aHandleUserAuthentication);
//  inherited Create(aModel, aHandleUserAuthentication);
  //LFileName := MakePath([Executable.ProgramFilePath, Executable.ProgramName + '.aaa']);
  //////////inherited Create(aModel, aHandleUserAuthentication);
  //inherited CreateWithOwnModel([], aHandleUserAuthentication);
  //aDBConn.DefinitionTo()
  {var LConnectionDefinition: TSynConnectionDefinition;
  LConnectionDefinition := TSynConnectionDefinition.Create;
  aDBConn.DefinitionTo(LConnectionDefinition);
  inherited CreateFrom(aModel, LConnectionDefinition, aHandleUserAuthentication);}

  //Self.OnAuthenticationUserRetrieve := AuthenticationUserRetrieve;

  Self.OnBeforeUri := ServerOnBeforeUri;
  //self.ServiceMethodRegister('reports', testCallBack);
  FConnectionPool := aDBConn;

  Self.OnSessionCreate := onSessionCreate1;

  self.CreateMissingTables(0, [itoNoAutoCreateUsers,itoNoAutoCreateGroups{,itoNoAutoCreateGroups}]);

  Self.DB.Synchronous := smOff;
  //Self.DB.LockingMode := lmExclusive;

  GetConnection(LDBConn);
  LoadUsers(LDBConn);
  TInformationSchema.LoadData(LDBConn, Self);

  //GGetConnection := GetConnection;
end;

(*procedure TPassakRest.testCallBack(Ctxt: TRestServerUriContext);
var
  InBody: RawUTF8;

  doc: Variant;
  cnt: Integer;
begin
  case Ctxt.Method of
  mGET:
    begin
        //Writeln('Error reading Record');
        //Ctxt.Error('Not found', HTTP_NOTFOUND);
        //Writeln('Record read OK');
      //Ctxt.Results([Ctxt['a']+Ctxt['b']]);
      //Ctxt.Results([Ctxt.InputDouble['a']+Ctxt.InputDouble['b']]);

      //doc := Self.DB.ExecuteDocVariant('select * from user limit 10');
      Ctxt.ReturnsJson(doc);
      //Ctxt.ReturnsJson(_ObjFast(['ver', '1']));

      //Ctxt.Results([UTF8ToString('{"a":1,"b":"2"}')]);
      //Ctxt.ReturnsJson('{"a":1,"b":"2"}');

    end;
  mPOST,
  mPUT:
    begin
      InBody := Ctxt.Call.InBody;
      //Writeln('Record created OK');
      Ctxt.Success(HTTP_CREATED);
      Ctxt.Returns('yes');

      //Writeln('Error creating Record');
      //Ctxt.Error('Bad Request', HTTP_BADREQUEST);
    end;
  mDELETE:
    Ctxt.Error('Forbidden', HTTP_FORBIDDEN);
  end;
end; *)

destructor TPassakRest.Destroy;
begin
  inherited Destroy;
  //inherited;
end;

function TPassakRest.IsValidToken(aParams: TRestServerURIContext): Integer;
var
  JWTContent : TJWTContent;
  vResult : TDocVariantData;
  nowunix : TUnixTime;
  unix : Cardinal;
  _result : Boolean;
  vExpired : TDateTime;
  jWtClass : TJWTSynSignerAbstractClass;
  TokenSesID : Cardinal;
  SessionExist : Boolean;
  i : Integer;
begin
  result := HTTP_UNAVAILABLE;
  try
    //if not Assigned(Self) then
    if not Assigned(aParams.Server) then
    begin
      aParams.Returns('Server not initialized', HTTP_NOTFOUND);
      Exit;
    end;

    //if not Assigned(Self.JWTForUnauthenticatedRequest) then
    if not Assigned(aParams.Server.JWTForUnauthenticatedRequest) then
    begin
      aParams.Returns('TRestServerAuthenticationJWT not initialized', HTTP_NOTFOUND);
      Exit;
    end;

    //jwtClass := JWT_CLASS[getAlgo(Self.JWTForUnauthenticatedRequest.Algorithm)];
    jwtClass := JWT_CLASS[getAlgo(aParams.Server.JWTForUnauthenticatedRequest.Algorithm)];
    //_Result := ServiceRunningContext.Request.AuthenticationCheck((self.JWTForUnauthenticatedRequest as jwtClass));
    _Result := ServiceRunningContext.Request.AuthenticationCheck((aParams.Server.JWTForUnauthenticatedRequest as jwtClass));
    if not _result then
      aParams.Returns(ToText(ServiceRunningContext.Request.JWTContent.Result)^, HTTP_FORBIDDEN)
    else
    begin
      SessionExist := False;
      //if self.Sessions <> nil then
      if aParams.Server.Sessions <> nil then
      begin
        TokenSesID := GetCardinal(
          Pointer(ServiceRunningContext.Request.JWTContent.data.U['sessionkey']));
        if TokenSesID > 0 then
          //for i := 0 to pred(self.Sessions.Count) do
          for i := 0 to pred(aParams.Server.Sessions.Count) do
          begin
            //if (TAuthSession(self.Sessions[i]).ID = TokenSesID) then
            if (TAuthSession(aParams.Server.Sessions[i]).ID = TokenSesID) then
            begin
              SessionExist := True;
              Break;
            end;
          end;
      end;

      if SessionExist then
      begin
        vResult.InitFast;
        if jrcExpirationTime in ServiceRunningContext.Request.JWTContent.claims then
           if ToCardinal(ServiceRunningContext.Request.
             JWTContent.reg[jrcExpirationTime], unix) then
           begin
             nowunix := UnixTimeUTC;
             vExpired := UnixTimeToDateTime(unix - nowunix);
             vResult.AddValue('ExpiredIn', FormatDateTime('hh:nn:ss', vExpired));
           end
           else
             vResult.AddValue('ExpiredIn','');
        aParams.Returns(Variant(vResult), HTTP_SUCCESS);
      end
      else
        aParams.Returns('Session unknown', HTTP_FORBIDDEN);
    end;
  Except
    on e : exception do
      raise;
  end;
end;

function TPassakRest.IsValidToken2(aParams: TRestServerURIContext; out data: RawJson): Boolean;
var
  JWTContent : TJWTContent;
  //vResult : TDocVariantData;
  nowunix : TUnixTime;
  unix : Cardinal;
  _result : Boolean;
  vExpired : TDateTime;
  jWtClass : TJWTSynSignerAbstractClass;
  TokenSesID : Cardinal;
  SessionExist : Boolean;
  i : Integer;
  LResult: IDocDict;
begin
  //result := HTTP_UNAVAILABLE;
  Result := False;
  try
    //if not Assigned(Self) then
    if not Assigned(aParams.Server) then
    begin
      data := TErrorDTo.CreateErrorJson('1','Server not initialized');
      //aParams.Returns('Server not initialized', HTTP_NOTFOUND);
      Exit;
    end;

    //if not Assigned(Self.JWTForUnauthenticatedRequest) then
    if not Assigned(aParams.Server.JWTForUnauthenticatedRequest) then
    begin
      data := TErrorDTo.CreateErrorJson('1','TRestServerAuthenticationJWT not initialized');
      //aParams.Returns('TRestServerAuthenticationJWT not initialized', HTTP_NOTFOUND);
      Exit;
    end;

    //jwtClass := JWT_CLASS[getAlgo(Self.JWTForUnauthenticatedRequest.Algorithm)];
    jwtClass := JWT_CLASS[getAlgo(aParams.Server.JWTForUnauthenticatedRequest.Algorithm)];
    //_Result := ServiceRunningContext.Request.AuthenticationCheck((self.JWTForUnauthenticatedRequest as jwtClass));
    _Result := ServiceRunningContext.Request.AuthenticationCheck((aParams.Server.JWTForUnauthenticatedRequest as jwtClass));
    if not _result then
    begin
      data := TErrorDTo.CreateErrorJson('1',ToText(ServiceRunningContext.Request.JWTContent.Result)^);
      Exit;
      //aParams.Returns(ToText(ServiceRunningContext.Request.JWTContent.Result)^, HTTP_FORBIDDEN)
    end
    else
    begin
      SessionExist := False;
      //if self.Sessions <> nil then
      if aParams.Server.Sessions <> nil then
      begin
        TokenSesID := GetCardinal(
          Pointer(ServiceRunningContext.Request.JWTContent.data.U['sessionkey']));
        if TokenSesID > 0 then
          //for i := 0 to pred(self.Sessions.Count) do
          for i := 0 to pred(aParams.Server.Sessions.Count) do
          begin
            //if (TAuthSession(self.Sessions[i]).ID = TokenSesID) then
            if (TAuthSession(aParams.Server.Sessions[i]).ID = TokenSesID) then
            begin
              SessionExist := True;
              Break;
            end;
          end;
      end;

      if SessionExist then
      begin
        LResult := DocDict();

    //Result := LDocDict.Json;

        //vResult.InitFast;
        if jrcExpirationTime in ServiceRunningContext.Request.JWTContent.claims then
           if ToCardinal(ServiceRunningContext.Request.
             JWTContent.reg[jrcExpirationTime], unix) then
           begin
             nowunix := UnixTimeUTC;
             vExpired := UnixTimeToDateTime(unix - nowunix);
             LResult.U['ExpiredIn'] := FormatDateTime('hh:nn:ss', vExpired);
             //vResult.AddValue('ExpiredIn', FormatDateTime('hh:nn:ss', vExpired));
           end
           else
             LResult.U['ExpiredIn'] := '';
             //vResult.AddValue('ExpiredIn','');
        //aParams.ReturnsJson(LResult.Json, HTTP_SUCCESS);
        //aParams.Returns(Variant(vResult), HTTP_SUCCESS);
      end
      else
      begin
        data := TErrorDTo.CreateErrorJsonData('1','Session unknown');
        Exit;
      end;
        //aParams.Returns('Session unknown', HTTP_FORBIDDEN);
    end;
    Result := True;
    data := TUtils.AddCommonHeaderToJSon(LResult.Json, 200);
  Except
    on e : exception do
      raise;
  end;
end;

function TPassakRest.onSessionCreate1(Sender: TRestServer; Session: TAuthSession; Ctxt: TRestServerUriContext): boolean;
begin
  Result := False;
end;

function TPassakRest.RefreshToken(aParams: TRestServerURIContext): Integer;
var
  Token, vUserName, vPassword, signat: RawUTF8;
  vResult: TDocVariantData;
  jWtClass: TJWTSynSignerAbstractClass;
  User: TAuthUser;
  i: Integer;
  TokenSesID: Cardinal;
  SessionExist: Boolean;
  NewSession: TAuthSession;
  nowunix: TUnixTime;
  unix: Cardinal;
begin
  result := HTTP_UNAVAILABLE;
  try
    //if not Assigned(self) then
    if not Assigned(aParams.Server) then
    begin
      aParams.Returns('Server not initialized', HTTP_NOTFOUND);
      Exit;
    end;

    //if not Assigned(self.JWTForUnauthenticatedRequest) then
    if not Assigned(aParams.Server.JWTForUnauthenticatedRequest) then
    begin
      aParams.Returns('TRestServerAuthenticationJWT not initialized', HTTP_NOTFOUND);
      Exit;
    end;
    if UrlDecodeNeedParameters(aParams.Parameters,'USERNAME,PASSWORD') then
    begin
      while aParams.Parameters<>nil do
      begin
        UrlDecodeValue(aParams.Parameters,'USERNAME=',    vUserName,   @aParams.Parameters);
        UrlDecodeValue(aParams.Parameters,'PASSWORD=',    vPassword,   @aParams.Parameters);
      end;

      vResult.InitFast;

      //jwtClass := JWT_CLASS[getAlgo(self.JWTForUnauthenticatedRequest.Algorithm)];
      jwtClass := JWT_CLASS[getAlgo(aParams.Server.JWTForUnauthenticatedRequest.Algorithm)];
      Token := ServiceRunningContext.Request.AuthenticationBearerToken;
      ServiceRunningContext.Request.AuthenticationCheck((self.JWTForUnauthenticatedRequest as jwtClass));

      if ServiceRunningContext.Request.JWTContent.result in [jwtValid, jwtExpired] then
      begin
        //User := self.fAuthUserClass.Create(self.Orm,'LogonName=?',[vUserName]);
        User := aParams.Server.AuthUserClass.Create(aParams.Server.Orm,'LogonName=?',[vUserName]);
        if Assigned(User) then
        try
          if User.ID <= 0 then
            aParams.Returns('Unknown user', HTTP_FORBIDDEN)
          else
          if SameTextU(User.PasswordHashHexa, SHA256('salt' + vPassword)) or
                  SameTextU(User.PasswordHashHexa, vPassword) then
          begin
            SessionExist := False;
            //if self.Sessions <> nil then
            if aParams.Server.Sessions <> nil then
            begin
              TokenSesID := GetCardinal(Pointer(ServiceRunningContext.Request.JWTContent.data.U['sessionkey']));
              if TokenSesID > 0 then
                //for i := 0 to pred(self.Sessions.Count) do
                for i := 0 to pred(aParams.Server.Sessions.Count) do
                begin
                  //if (TAuthSession(self.Sessions[i]).UserID = User.ID) and
                  //   (TAuthSession(self.Sessions[i]).ID = TokenSesID) then
                  if (TAuthSession(aParams.Server.Sessions[i]).UserID = User.ID) and
                     (TAuthSession(aParams.Server.Sessions[i]).ID = TokenSesID) then
                  begin
                    SessionExist := True;
                    Break;
                  end;
                end;
            end;

            if SessionExist and (ServiceRunningContext.Request.JWTContent.result = jwtValid) then
            begin
              // Nothing to do ! just return current Token
              vResult.AddValue('jwt', Token);
              aParams.Returns(Variant(vResult), HTTP_SUCCESS);
            end
            else
            begin
              if (ServiceRunningContext.Request.JWTContent.result = jwtExpired) then
                if jrcExpirationTime in ServiceRunningContext.Request.JWTContent.claims then
                  if ToCardinal(ServiceRunningContext.Request.JWTContent.reg[jrcExpirationTime],unix) then
                  begin
                    nowunix := UnixTimeUTC;
                    if UnixTimeToDateTime(nowunix - unix) > JWTDefaultRefreshTimeOut then
                    begin
                      aParams.Returns('jwt : expiration time to long', HTTP_FORBIDDEN);
                      Exit;
                    end;
                  end;

              //jwtClass := JWT_CLASS[getAlgo(self.JWTForUnauthenticatedRequest.Algorithm)];
              jwtClass := JWT_CLASS[getAlgo(aParams.Server.JWTForUnauthenticatedRequest.Algorithm)];
              if SessionExist then
                //Token := (self.JWTForUnauthenticatedRequest as jwtClass)
                Token := (aParams.Server.JWTForUnauthenticatedRequest as jwtClass)
                             .Compute(['sessionkey', Variant(ServiceRunningContext.Request.JWTContent.data.U['sessionkey'])],
                                       vUserName,
                                       'jwt.access',
                                       '',
                                       0, JWTDefaultTimeout, @Signat)
              else
              begin
                //self.SessionCreate(User, ServiceRunningContext.Request, NewSession);
                self.SessionCreate(User, ServiceRunningContext.Request, NewSession);
                if NewSession <> nil then
                  //Token := (self.JWTForUnauthenticatedRequest as jwtClass)
                  Token := (aParams.Server.JWTForUnauthenticatedRequest as jwtClass)
                             .Compute(['sessionkey', ToUtf8(NewSession.ID) +
                                       '+' + NewSession.PrivateKey],
                                       vUserName,
                                       'jwt.access',
                                       '',
                                       0, JWTDefaultTimeout, @Signat)
                else
                begin
                  aParams.Returns('Invalid sessionCreate result', HTTP_FORBIDDEN);
                  Exit;
                end;
              end;
              vResult.AddValue('jwt', Token);
              aParams.Returns(Variant(vResult), HTTP_SUCCESS);
            end;
          end
          else
            aParams.Returns('Invalid password', HTTP_FORBIDDEN);
        finally
          User.Free;
        end
        else
          aParams.Returns('Unknown user', HTTP_FORBIDDEN);
      end
      else aParams.Returns(ToText(ServiceRunningContext.Request.JWTContent.result)^, HTTP_FORBIDDEN)
    end
    else
    begin
      aParams.Returns('Invalid parameters', HTTP_NOTFOUND);
      Exit;
    end;
  except
    raise;
  end;
end;

function TPassakRest.ServerOnBeforeUri(Ctxt: TRestServerUriContext): Boolean;
begin
  //Ctxt.JwtContent.result
//  if Assigned(Ctxt.JwtContent) then
//    ShowMessage(Ctxt.JwtContent.reg[jrcIssuer]);

  Result := True;
end;

procedure TPassakRest.Swagger(Ctxt: TRestServerUriContext);
var
  InBody: RawUTF8;

  doc: Variant;
  cnt: Integer;
  HHtml: string;
  LHtmlPath: RawUtf8;
  LHtmlRaw: RawByteString;
begin
  LHtmlPath := Executable.ProgramFilePath;
  LHtmlPath := IncludeTrailingPathDelimiter(LHtmlPath);
  LHtmlPath := LHtmlPath + 'SwaggerFiles\';

  if UseHttps then
    LHtmlRaw := StringFromFile(LHtmlPath + 'swagger_https.html')
  else
    LHtmlRaw := StringFromFile(LHtmlPath + 'swagger_http.html');

  HHtml := UTF8ToString(LHtmlRaw);

  (*html := '''
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <meta name="description" content="SwaggerUI" />
      <title>SwaggerUI</title>
      <link rel="stylesheet" href="http://unpkg.com/swagger-ui-dist@5.11.0/swagger-ui.css" />
    </head>
    <body>
    <div id="swagger-ui"></div>
    <script src="http://unpkg.com/swagger-ui-dist@5.11.0/swagger-ui-bundle.js" crossorigin></script>
    <script>
      window.onload = () => {
        window.ui = SwaggerUIBundle({
          url: '../wrapper/swagger/mORMotClient.json',
          //url: 'http://192.168.1.14:8282/root/wrapper/swagger/mORMotClient.json',
          dom_id: '#swagger-ui'
        });
      };
    </script>
    </body>
    </html>
  ''';*)
  //url: 'http://192.168.1.12:8282/root/wrapper/Swagger/mORMotClient.json',

  case Ctxt.Method of
   mGET:
    begin
        //Writeln('Error reading Record');
        //Ctxt.Error('Not found', HTTP_NOTFOUND);
        //Writeln('Record read OK');
      //Ctxt.Results([Ctxt['a']+Ctxt['b']]);
      //Ctxt.Results([Ctxt.InputDouble['a']+Ctxt.InputDouble['b']]);

      //doc := Self.DB.ExecuteDocVariant('select * from user limit 10');
      //Ctxt.ReturnsJson(doc);
      //Ctxt.ReturnsJson(_ObjFast(['ver', '1']));
      //Ctxt.Returns('ok');

      //Ctxt.Results([UTF8ToString('{"a":1,"b":"2"}')]);
      //Ctxt.ReturnsJson('{"a":1,"b":"2"}');
      Ctxt.Returns(HHtml, 200, HTML_CONTENT_TYPE_HEADER);
    end;
  mPOST,
  mPUT:
    begin
      InBody := Ctxt.Call.InBody;
      //Writeln('Record created OK');
      Ctxt.Success(HTTP_CREATED);
      Ctxt.Returns('yes');

      //Writeln('Error creating Record');
      //Ctxt.Error('Bad Request', HTTP_BADREQUEST);
    end;
  mDELETE:
    Ctxt.Error('Forbidden', HTTP_FORBIDDEN);
  end;
end;

procedure TPassakRest.TestGetKeyColumnUsage(aParams: TRestServerURIContext);
begin
  var Ares := TInformationSchema.TestGetList(Self);
  aParams.Returns(Ares);
end;

function TPassakRest.GetConnection(out pmoConnection: TSqlDBConnection): Boolean;
begin
  if ConnectionPool = nil then
    raise Exception.Create('ConnectionPool is not assigned');

  pmoConnection := ConnectionPool.ThreadSafeConnection;
  Result := pmoConnection <> nil;
  if not Result  then
    raise Exception.Create('Database connection failed');

  if not pmoConnection.IsConnected then
  begin
    try
      pmoConnection.Connect;
    except
      on E: Exception do
      begin
        Result := False;
        // Log the error
        raise Exception.CreateFmt('Failed to connect: %s', [E.Message]);
      end;
    end;
  end;
end;

(*procedure TPassakRest.GetConnection(Proc: TConnectionProc);
var
  Conn: TSqlDBConnection;
begin
  if ConnectionPool = nil then
    raise Exception.Create('Connection pool not initialized');

  Conn := ConnectionPool.ThreadSafeConnection;
  try
    if not Conn.IsConnected then
    begin
      try
        Conn.Connect;
      except
        on E: Exception do
        begin
          // Log the error
          raise Exception.CreateFmt('Failed to connect: %s', [E.Message]);
        end;
      end;
    end;
    Proc(Conn);
  finally
    //Conn.Free;
  end;
end;*)

procedure TPassakRest.GetSesssions(Ctxt: TRestServerURIContext);
begin
  if Assigned(self) then
    Ctxt.Call^.OutBody := self.SessionsAsJson;
end;

function TPassakRest.AuthTest(Ctxt: TRestServerURIContext): boolean;
var
  aPassWord: RawUTF8;
  User: TAuthUser;

  aUserName: RawUTF8;
begin
  result := False;

  if (Ctxt.Call.Method = 'GET') then
  begin
    aPassWord := Ctxt.InputUTF8OrVoid['Password'];

    //aUserName := Ctxt.InputUtf8OrVoid['UserName'];

    //Ctxt.AuthSession.User.LogonName := aUserName;
    //Ctxt.AuthSession.User.PasswordPlain := aPassWord;
  end
  else if (Ctxt.Call.Method = 'POST') then
  begin
    var Json := _JsonFast(Ctxt.Call^.InBody);

    //Ctxt.AuthSession.User.
    //Ctxt.InputUTF8OrVoid['Password'] := Json.UserName;
    //Ctxt.AuthenticationPassword := Json.Password;}
    //Ctxt.AuthSession.User.LogonName := Json.aUserName;
    //Ctxt.AuthSession.User.PasswordPlain := Json.aPassword;
  end;

  Ctxt.Call^.OutBody := '';
end;

procedure TPassakRest.LoadUsers(ADBConn: TSqlDBConnection);
var
  LStmt: ISQLDBStatement;
  LSql: string;
  LUSer: TJwtAuthUser;
  LGroup: TAuthGroup;
  Lid: TID;
  //LUserNameCsv: string;
begin
  LGroup := TAuthGroup.Create;
  LGroup.IDValue := 1;
  LGroup.Ident := 'Admin';
  LGroup.SessionTimeout := SESSION_TIMEOUT_DEFAULT ;
  LGroup.AccessRights := ACCESS_RIGHTS_ADMIN;

  if not self.MemberExists(TAuthGroup, 1) then
    self.Add(LGroup, True)
  else
    self.Update(LGroup);

  LSql := 'select * from users';

  LStmt := ADBConn.NewStatementPrepared(LSql, True);
  LStmt.ExecutePrepared;

  LUSer := TJwtAuthUser.Create;
  Lid := 0;
  //LUserNameCsv := '';
  while LStmt.Step() do
  begin
    Lid := Lid + 1;

    {if LUserNameCsv <> '' then
      LUserNameCsv := LUserNameCsv + ',';
    LUserNameCsv := LUserNameCsv + '''' + LStmt['userid'] + '''';}

    LUSer.IDValue := Lid;
    LUSer.LogonName := LStmt['userid'];
    LUSer.Pass := LStmt['pass'];
    LUSer.GroupRights := TAuthGroup(1);

    if not self.MemberExists(TJwtAuthUser, Lid) then
      self.Add(LUSer, True)
    else
      self.Update(LUSer);
  end;

  //LSql := 'delete from JwtAuthUser where "LogonName" NOT IN (' + LUserNameCsv + ')';
  //self.Execute(LSql);

  LUSer.Free;
  LGroup.Free;

  LStmt.ReleaseRows;
end;

end.
