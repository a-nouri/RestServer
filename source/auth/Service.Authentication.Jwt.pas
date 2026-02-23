unit Service.Authentication.Jwt;

interface

uses
  System.SysUtils,

  intf.authentication.jwt,
  authentication.jwt,
  RestServer,

  mormot.soa.server,
  mormot.orm.core,
  mormot.core.base,
  mormot.rest.sqlite3,
  mormot.db.sql,
  mormot.orm.base,
  mormot.rest.server,
  mormot.rest.core,
  mormot.core.os,
  mormot.core.variants,
  mormot.net.http,
  mormot.core.text,
  mormot.crypt.jwt,
  mormot.crypt.secure,
  mormot.rest.client,
  mormot.core.interfaces,

  model.creator,
  Model.AuthUser,
  utils.common.functions,
  Passak.Exceptions,
  Passak.HashAndEncrypt,
  Passak.Consts,
  DBO;

type
  TAuthenticationService = class(TInjectableObjectRest, IAuthentication)
  private
    //function GetMysqlHashedPass(const pass: string): string;
  public
    constructor Create(); overload;

    function Login(username, password: RawUTF8): TServiceCustomAnswer;
    function RefreshToken(const username, password: RawUTF8): TServiceCustomAnswer;
    function IsTokenValid(): TServiceCustomAnswer;

    function UserExistInDb(aUserName: string): Boolean;
    //function PasswordIsCorrect(username, password: string): Boolean;
  published
  end;

implementation

constructor TAuthenticationService.Create();
begin
  inherited Create;
end;

function TAuthenticationService.IsTokenValid(): TServiceCustomAnswer;
begin
  try
    var LserviceRunningContext := serviceRunningContext;
    if Assigned(LserviceRunningContext) then
    begin
      var LRequest := LserviceRunningContext^.Request;
      if Assigned(LRequest) then
      begin
        Result.Status := HTTP_SUCCESS;
        var data: RawJson;
        if not TPassakRest(Server).IsValidToken2(LRequest, data) then
          Result.Content := data;
      end;
    end;
  except
    on E: Exception do
    begin
      Result.Status := HTTP_SERVERERROR;
      Result.Content := TErrorDTO.CreateErrorJson('1', E.Message);
    end;
  end;
end;

function TAuthenticationService.Login(username, password: RawUTF8): TServiceCustomAnswer;
var
  LIndex: Integer;
  LExist: Boolean;
  //LUser: TUser;
  LJwtUser: TJwtAuthUser;
  LRes: TServiceCustomAnswer;
  LDBConn: TSqlDBConnection;
begin
  var LserviceRunningContext := serviceRunningContext;
  var IP: RawUtf8;
  LserviceRunningContext.Request.Call^.GetRemoteIP(IP);

  if not UserExistInDb(username) then
  begin
    Result.Status := HTTP_UNAUTHORIZED;
    //Data := TErrorDTo.CreateErrorJson('0001', 'نام کاربری یا گذرواژه اشتباه است');
    Result.Content := TErrorDTo.CreateErrorJson('0001', 'نام کاربری یا گذرواژه اشتباه است');
    Exit;
  end;

  TPassakRest(fServer).GetConnection(LDBConn);

  if not TDBFunctions.PasswordIsCorrect(LDBConn, username, password) then
  begin
    LRes.Status := HTTP_UNAUTHORIZED;
    LRes.Content := TErrorDTo.CreateErrorJson('0001', 'نام کاربری یا گذرواژه اشتباه است');
    {Status := 'error';
    Data := TErrorDTo.CreateErrorJsonData('0001', 'نام کاربری یا گذرواژه اشتباه است');}
    Exit;
  end;
  //Status := 'success';

  //update in memory user (maybe pass was changed in database)
  var vId := TPassakRest(Server).RetrieveDocVariant(TJwtAuthUser,'LogonName=?',[username],'ID');
  LJwtUser := TJwtAuthUser.Create;
  LJwtUser.IDValue := vId.ID;
  LJwtUser.LogonName := username;
  LJwtUser.Pass := TDBFunctions.GetMysqlHashedPass(LDBConn, password);
  LJwtUser.GroupRights := TAuthGroup(1);
  TPassakRest(Server).AddOrUpdate(LJwtUser, False);
  LJwtUser.Free;

  Result := LRes;

  if Assigned(LserviceRunningContext) then
  begin
    var LRequest := LserviceRunningContext^.Request;

    if Assigned(LRequest) then
    begin
      var LRestServerAuthentication := TPassakRest(Server).fRestServerAuthentication;
      //Result.Status := HTTP_SUCCESS;
      //Data := TRestServerAuthenticationJWT(LRestServerAuthentication).Auth2(LRequest, username, password);
      Result := TRestServerAuthenticationJWT(LRestServerAuthentication).Auth2(LRequest, username, password);
      if Result.Content = '' then
        Result.Content := TErrorDTo.CreateErrorJsonData('0001', 'خطای سرور');

      Result.Content := TUtils.AddCommonHeaderToJSon(Result.Content, Result.Status);
    end;
  end
  else
  begin
    Result.Status := HTTP_SERVERERROR;
    Result.Content := TErrorDTo.CreateErrorJson('0001', 'خطای سرور');
  end;
end;

(*function TAuthenticationService.PasswordIsCorrect(username, password: string): Boolean;
var
  LdbConn: TSqlDBConnection;
  LStmt: ISqlDBStatement;
  LSql: RawUtf8;
begin
  LdbConn := nil;
  try
    if not TPassakRest(Server).GetConnection(LdbConn) then
      raise EDatabaseConnection.Create('خطا در ارتباط با بانک اطلاعاتی');

    LSql := '''
      select pass from users
      where userid=?
    ''';

    LStmt := LdbConn.NewStatementPrepared(LSql, True);

    LStmt.BindTextU(1, username);
    LStmt.ExecutePrepared;
    LStmt.Step();

    Result := LStmt['pass'] = GetMysqlHashedPass(password);

    LStmt.ReleaseRows;
  finally
  end;
end;*)

function TAuthenticationService.RefreshToken(const username, password: RawUTF8): TServiceCustomAnswer;
begin
  var LserviceRunningContext := serviceRunningContext;
  if Assigned(LserviceRunningContext) then
  begin
    var LRequest := LserviceRunningContext^.Request;
    if Assigned(LRequest) then
    begin
      //data := TPassakRest(Server).RefreshToken(LRequest);
    end;
  end;
end;

function TAuthenticationService.UserExistInDb(aUserName: string): Boolean;
var
  LStmt: ISqlDBStatement;
  LSql: RawUtf8;
  LRes: Boolean;
  LDBConn: TSqlDBConnection;
begin
  LSql := '''
    select count(*) c from users
    where userid=?
  ''';

  TPassakRest(Server).GetConnection(LDBConn);

  LStmt := LDBConn.NewStatementPrepared(LSql, True);
  LStmt.BindTextU(1, aUserName);
  LStmt.ExecutePrepared;
  LStmt.Step();

  LRes := LStmt['c'] <> 0;

  LStmt.ReleaseRows;

  Result := LRes;
end;

end.
