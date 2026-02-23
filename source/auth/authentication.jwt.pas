unit authentication.jwt;

interface
uses
  SysUtils,
  mormot.core.base,
  mormot.core.os,
  mormot.core.text,
  mormot.core.unicode,
  mormot.core.zip,
  mormot.core.json,
  mormot.core.rtti,
  mormot.core.variants,
  mormot.rest.core,
  mormot.rest.client,
  mormot.rest.server,
  mormot.orm.rest,
  mormot.orm.core,
  mormot.net.sock,
  mormot.net.http,
  mormot.net.client,
  {$ifndef NOHTTPCLIENTWEBSOCKETS}
  mormot.net.ws.core, // for WebSockets
  {$endif}
  mormot.crypt.core,    // for hcSynShaAes
  mormot.crypt.jwt,
  mormot.crypt.secure,
  mormot.core.log,
  mormot.rest.http.client,
  mormot.core.datetime,
  mormot.db.sql,
  mormot.core.interfaces,

  utils.common.functions,
  Passak.Consts,
  DBO,
  RestServer,
  Model.AuthUser;

  //intf.authentication.jwt;

type
  TRestRoutingREST_JWT = class(TRestServerRoutingRest)
  protected
    //procedure AuthenticationFailed(Reason: TOnAuthenticationFailedReason; const aUserName: RawUtf8); override;
    procedure AuthenticationFailed(Reason: TOnAuthenticationFailedReason); override;

  end;

  TRestServerAuthenticationJWT = class(TRestServerAuthenticationHttpBasic)
  private
  protected
    procedure SessionCreate(Ctxt: TRestServerUriContext; var User: TAuthUser); override;
    procedure AuthenticationFailed(Ctxt: TRestServerURIContext; Reason: TOnAuthenticationFailedReason; const aUserName: RawUtf8);
    //function GetUser(Ctxt: TRestServerUriContext; const aUserName: RawUtf8): TAuthUser; override;
  public
    function RetrieveSession(Ctxt: TRestServerUriContext): TAuthSession; override;

    //function Auth(Ctxt: TRestServerUriContext; const aUserName: RawUtf8): boolean; override;
    function Auth(Ctxt: TRestServerUriContext): boolean; override;

    function Auth2(Ctxt: TRestServerURIContext; aUserName, aPassword: string): TServiceCustomAnswer;

    function CheckPassword(Ctxt: TRestServerUriContext;
      User: TAuthUser; const aPassWord: RawUtf8): boolean; override;
  end;

  TRestServerAuthenticationJWTClass = class of TRestServerAuthenticationJWT;

  TRestClientAuthenticationJWT = class(TRestClientAuthenticationHttpBasic)
  protected
    class function ClientGetSessionKey(Sender: TRestClientUri; User: TAuthUser; const aNameValueParameters: array of const): RawUtf8; override;
  public
    class function ClientSetUser(Sender: TRestClientUri; const aUserName, aPassword: RawUTF8): Boolean; reintroduce;
  end;

  //TRestHttpClientJWT = class(TRestHttpClientRequest)
  TRestHttpClientJWT = class(TRestHttpClientWinHttp)
  private
    fJWT: RawUTF8;
  protected
    procedure InternalSetClass; override;
    function InternalRequest(const url, method: RawUTF8; var Header, Data, DataType: RawUTF8): Int64Rec; override;
  public
    function IsTokenValid: RawUTF8;
    function RefreshToken(const aUsername, aPassword: RawUTF8): RawUTF8;

    function SetUser(const aUserName, aPassword: RawUTF8; aHashedPassword: Boolean=false): boolean; reintroduce;

    property jwt : RawUTF8 read fJWT write fJWT;
  end;

implementation

function HeaderOnce(const Head : RawUTF8; upper: PAnsiChar): RawUTF8;
  {$ifdef HASINLINE}inline;{$endif}
begin
  if (Head <> '') then
    result := FindNameValue(pointer(Head), upper)
  else
    result := '';
end;

{ TRestRoutingREST_JWT }

procedure TRestRoutingREST_JWT.AuthenticationFailed(Reason: TOnAuthenticationFailedReason);
begin
  inherited AuthenticationFailed(Reason);
end;

{ TSQLRestServerAuthenticationJWT }

//function TRestServerAuthenticationJWT.Auth(Ctxt: TRestServerURIContext; const aUserName: RawUTF8): boolean;
function TRestServerAuthenticationJWT.Auth(Ctxt: TRestServerURIContext): boolean;
var
  aPassWord: RawUTF8;
  User: TAuthUser;

  aUserName: RawUTF8;
begin
  result := False;

  //if AuthSessionRelease(Ctxt, aUserName) then
  if AuthSessionRelease(Ctxt) then
    Exit;

  if not Assigned(fServer.JWTForUnauthenticatedRequest) then
  begin
    AuthenticationFailed(Ctxt, afJWTRequired, aUserName);
    Exit;
  end;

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

  if (aUserName <> '') and (length(aPassWord) > 0) then
  begin
    User := GetUser(Ctxt,aUserName);
    try
      result := User<>nil;
      if result then
      begin
        if CheckPassword(Ctxt, User, aPassWord) then
          SessionCreate(Ctxt, User)
        else AuthenticationFailed(Ctxt, afInvalidPassword, aUserName);
      end
      else AuthenticationFailed(Ctxt, afUnknownUser, aUserName);
    finally
      User.Free;
    end;
  end
  else AuthenticationFailed(Ctxt, afUnknownUser, aUserName);
end;

function TRestServerAuthenticationJWT.Auth2(Ctxt: TRestServerURIContext; aUserName, aPassword: string): TServiceCustomAnswer;
var
  User: TAuthUser;
  LRes: Boolean;
begin
  LRes := False;

  //if AuthSessionRelease(Ctxt, aUserName) then
  if AuthSessionRelease(Ctxt) then
  begin
    Exit;
  end;

  if not Assigned(fServer.JWTForUnauthenticatedRequest) then
  begin
    Result.Status := HTTP_FORBIDDEN;
    Result.Content := Ctxt.Call^.OutBody;
    AuthenticationFailed(Ctxt, afJWTRequired, aUserName);
    Exit;
  end;

  Result.Status := HTTP_SUCCESS;
  if (aUserName <> '') and (length(aPassWord) > 0) then
  begin
    User := GetUser(Ctxt,aUserName);
    try
      LRes := User <> nil;
      if LRes then
      begin
        if CheckPassword(Ctxt, User, aPassWord) then
          SessionCreate(Ctxt, User)
        else
        begin
          AuthenticationFailed(Ctxt, afInvalidPassword, aUserName);
          Result.Status := HTTP_FORBIDDEN;
        end;
      end
      else
      begin
        AuthenticationFailed(Ctxt, afUnknownUser, aUserName);
        Result.Status := HTTP_FORBIDDEN;
      end;
    finally
      if LRes then
        User.Free;
    end;
  end
  else
  begin
    Result.Status := HTTP_FORBIDDEN;
    AuthenticationFailed(Ctxt, afUnknownUser, aUserName);
  end;

  Result.Content := Ctxt.Call^.OutBody;
end;

procedure TRestServerAuthenticationJWT.AuthenticationFailed(Ctxt: TRestServerURIContext; Reason: TOnAuthenticationFailedReason; const aUserName: RawUtf8);
begin
  if Ctxt is TRestRoutingREST_JWT then
    TRestRoutingREST_JWT(Ctxt).AuthenticationFailed(Reason);
end;

function TRestServerAuthenticationJWT.CheckPassword(Ctxt: TRestServerUriContext; User: TAuthUser;
  const aPassWord: RawUtf8): boolean;
var
  expected: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  //Result := True;
  //Exit;
  result := false;
  if (self = nil) or
     (User = nil) then
    exit;

  TPassakRest(fServer).GetConnection(LDBConn);
  expected := TDBFunctions.GetMysqlHashedPass(LDBConn, aPassWord);

  if expected <> '' then
  begin
    result := TJwtAuthUser(User).Pass = expected;
  end;
end;

{function TRestServerAuthenticationJWT.GetUser(Ctxt: TRestServerUriContext; const aUserName: RawUtf8): TAuthUser;
begin
  Result := TAuthUser.Create;
  Result.LogonName := aUserName;
  Result.IDValue := 1;
  Result.GroupRights := TAuthGroup(1);
  Result.PasswordPlain := '1';

  //Result.GroupRights.IDValue := 1;
  //Result.GroupRights.AccessRights := '47,1-256,0,1-256,0,1-256,0,1-256,0';
  //Result.GroupRights.SessionTimeout := 100;
end;}

function TRestServerAuthenticationJWT.RetrieveSession(Ctxt: TRestServerURIContext): TAuthSession;
var
  aUserName : RawUTF8;
  User: TAuthUser;
  i : Integer;
  tmpIdsession : Cardinal;
  //pSession : PDocVariantData;
  vSessionPrivateSalt : RawUTF8;
begin
  result := inherited RetrieveSession(Ctxt);

  if result <> nil then
    Exit;

  if not Assigned(fServer.JWTForUnauthenticatedRequest) then
    Exit;

  vSessionPrivateSalt := '';

  if Ctxt.AuthenticationBearerToken <> '' then
  begin
    if Ctxt.AuthenticationCheck(fServer.JWTForUnauthenticatedRequest) then
    begin
      aUserName := Ctxt.JWTContent.reg[jrcIssuer];

      User := GetUser(Ctxt, aUserName);
      try
        if User <> nil then begin
          if Ctxt.Server.Sessions <> nil then
          begin
            if Ctxt.JWTContent.data.GetValueIndex('sessionkey') >= 0 then
              vSessionPrivateSalt := Ctxt.JWTContent.data.U['sessionkey'];

            Ctxt.Server.Sessions.Safe.ReadWriteLock;
            try
              // Search session for User
              if (reOneSessionPerUser in Ctxt.Call^.RestAccessRights^.AllowRemoteExecute) and (Ctxt.Server.Sessions<>nil) then
              begin
                for i := 0 to Pred(Ctxt.Server.Sessions.Count) do
                begin
                  if TAuthSession(Ctxt.Server.Sessions[i]).User.ID = User.ID then
                  begin
                    Result := TAuthSession(Ctxt.Server.Sessions[i]);
                    Ctxt.Session := Result.ID;

                    Break;
                  end;
                end;
              end;

              // Search session by privatesalt
              if result = nil then
              begin
                for i := 0 to Pred(Ctxt.Server.Sessions.Count) do
                begin
                  if SameTextU(vSessionPrivateSalt,
                    ToUtf8(TAuthSession(Ctxt.Server.Sessions[i]).ID) + '+' +
                      TAuthSession(Ctxt.Server.Sessions[i]).PrivateKey) then
                  begin
                    Result := TAuthSession(Ctxt.Server.Sessions[i]);

                    Ctxt.Session := Result.ID;
                    break;
                  end;
                end;
              end;
            finally
              Ctxt.Server.Sessions.Safe.ReadWriteUnLock;
            end;
          end;
        end;
      finally
        User.free;
      end;
    end;
  end;
end;

procedure TRestServerAuthenticationJWT.SessionCreate(Ctxt: TRestServerUriContext; var User: TAuthUser);
var
  i : Integer;
  Token : RawUTF8;
  jWtClass : TJWTSynSignerAbstractClass;
  vPass, vUser, Signat, vSessionKey : RawUTF8;
  vTmp : TDocVariantData;
begin
  vUser := User.LogonName;
  vPass := User.PasswordHashHexa;
//  var xxx := User.GroupRights.SessionTimeout;

// raise Exception.Create(xxx.ToString);

  inherited SessionCreate(Ctxt, User);

  //User.GroupRights.SessionTimeout := 100;

  if Ctxt.Call^.OutStatus = HTTP_SUCCESS then
  begin
    vTmp.InitJSON(Ctxt.Call^.OutBody);
    if vTmp.Kind <> dvUndefined then
    begin
      if fServer.JWTForUnauthenticatedRequest <> nil then
      begin
        jwtClass := JWT_CLASS[getAlgo(fServer.JWTForUnauthenticatedRequest.Algorithm)];
        vSessionKey := vTmp.U['result'];
        Token := (fServer.JWTForUnauthenticatedRequest as jwtClass).
          Compute([ 'sessionkey', vSessionKey], vUser,
          'jwt.access', '', 0, JWTDefaultTimeout, @Signat);
        Ctxt.Call^.OutBody := _Obj(['id', vTmp.U['result'], 'jwt', Token]);
        //Ctxt.OutCookie['JWT'] := Token;
        {var ExpireStr: RawUtf8;
        var ExpireTime := Now + 1;
        ExpireStr := DateTimeToHttpDate(ExpireTime);

        Ctxt.OutSetCookie := 'JWT=' + Token + '; Expires=' + ExpireStr;}
      end;
    end;
  end;
end;

class function TRestClientAuthenticationJWT.ClientGetSessionKey(Sender: TRestClientUri; User: TAuthUser; const aNameValueParameters: array of const): RawUtf8;
var resp: RawUTF8;
begin
  Result := '';
  if (Sender.CallBackGet('Auth',aNameValueParameters,resp) = HTTP_SUCCESS) then
    result := resp;
end;

class function TRestClientAuthenticationJWT.ClientSetUser(Sender: TRestClientUri; const aUserName, aPassword: RawUTF8): Boolean;
var res: RawUTF8;
  U: TAuthUser;
  vTmp : Variant;
begin
  Result := False;

  if (aUserName = '') or (Sender = nil) then
    Exit;

  if not Sender.InheritsFrom(TRestHttpClientJWT) then
    Exit;

  Sender.SessionClose; // to make Sender.SessionUser = nil

  try
    ClientSetUserHttpOnly(Sender, aUserName, aPassword, '', 20000, daUndefined);

    //TRestHttpClientJWT(Sender).jwt := '';

    U := TAuthUser(Sender.Model.GetTableInherited(TAuthUser).Create);
    try
      U.LogonName := trim(aUserName);

      res := ClientGetSessionKey(Sender, U, ['Username', aUserName, 'password', aPassword]);

      if res<>'' then begin
        vTmp := _JsonFast(res);
        if DocVariantType.IsOfType(vTmp) then begin
          U.IDValue := UTF8ToInt64(TDocvariantData(vTmp).U['userid']);
          Result := TRestHttpClientJWT(Sender).SessionCreate(TRestClientAuthenticationClass(self), mormot.rest.core.TAuthUser(U), TDocvariantData(vTmp).U['result']);
          if Result then TRestHttpClientJWT(Sender).jwt := TDocvariantData(vTmp).U['jwt'];
        end;
      end;
    finally
      U.Free;
    end;
  finally
    if not Result then begin
      TRestHttpClientJWT(Sender).jwt := '';
    end;

    if Assigned(Sender.OnSetUser) then
      Sender.OnSetUser(Sender); // always notify of user change, even if failed
  end;
end;

function TRestHttpClientJWT.InternalRequest(const url, method: RawUTF8;
  var Header, Data, DataType: RawUTF8): Int64Rec;
var
  vBasic : RawUTF8;
  h : Integer;
begin
  if fjwt <> '' then
  begin
    // Change Header if jwt exist
    vBasic := HeaderOnce(Header, 'AUTHORIZATION: BASIC ');
    if vBasic <> '' then
    begin
      h := PosEx(vBasic, Header);
      if h = 22 then
        header := copy(Header, h + Length(vBasic), Length(header))
      else
        header := copy(Header, 1, h - 22) +
          copy(Header, h + Length(vBasic), Length(header));
      header := Trim(header);
    end;
    Header := trim(HEADER_BEARER_UPPER + fJWT + #13#10 + Header);
  end;

  result := inherited InternalRequest(url, method, Header, Data, DataType);
end;

procedure TRestHttpClientJWT.InternalSetClass;
begin
  fRequestClass := TWinHTTP;
end;

function TRestHttpClientJWT.IsTokenValid: RawUTF8;
begin
  CallBackGet('IsValidToken', [], Result);
end;

function TRestHttpClientJWT.RefreshToken(const aUsername, aPassword: RawUTF8): RawUTF8;
begin
  CallBackGet('RefreshToken', ['username', aUsername, 'password', aPassword], Result);
end;

function TRestHttpClientJWT.SetUser(const aUserName, aPassword: RawUTF8;
  aHashedPassword: Boolean): boolean;
//const
  //HASH: array[boolean] of TRestClientSetUserPassword = (passClear, passHashed);
begin
  if self=nil then
  begin
    result := false;
    exit;
  end;

  result := TRestClientAuthenticationJWT.ClientSetUser(self,aUserName,aPassword);
end;

end.
