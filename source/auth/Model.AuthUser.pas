unit Model.AuthUser;

interface

uses
  System.SysUtils,

  mormot.rest.core,
  mormot.core.base,
  mormot.core.os;

type
  TJwtAuthUser = class(TAuthUser)
  private
    FPass: RawUtf8;
    FExternalID2: integer;
    FExternalID1: integer;
    FComplement: RawByteString;
  public
    //constructor Create; overload; override;
    //destructor Destroy; override;
  published
    property ExternalID1  : integer read FExternalID1  write FExternalID1;
    property ExternalID2  : integer read FExternalID2  write FExternalID2;
    property Complement   : RawByteString read FComplement write FComplement;
    property Pass         : RawUtf8 read FPass write FPass;
  end;

  TAuthUserClass = class of TJwtAuthUser;

  {TUser = class
  public
    IDValue: Integer;
    LogonName: RawUtf8;
    PasswordPlain: RawUtf8;
    GroupRights: TAuthGroup;
  end;

  TThreadSafeUsers = class
  private
    FUsers: array of TUser;
    FLock: TOSLock;
    function GetCount: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const User: TUser);
    function Get(Index: Integer): TUser;
    function FindByLogonName(const LogonName: string): TUser;
    function Exist(const LogonName: string): Boolean;
    function GetAll: TArray<TUser>;

    property Count: Integer read GetCount;
  end;}

  //var
    //ThreadSafeUsers: TThreadSafeUsers;
    //AuthGroup: TAuthGroup;
    //UsersLock: TOSLock;

implementation

{constructor TJwtAuthUser.Create;
begin
  inherited;
end;}

{destructor TJwtAuthUser.Destroy;
//var
//  LElem: TUser;
begin
//  for LElem in ThreadSafeUsers.FUsers do
//  begin
//    if LElem.LogonName = self.LogonName then
//      LElem.Free;
//  end;

  inherited;
end;}

{constructor TThreadSafeUsers.Create;
begin
  inherited;
  FLock.Init;
end;

destructor TThreadSafeUsers.Destroy;
var
  LElem: TUser;
begin
  for LElem in ThreadSafeUsers.FUsers do
  begin
    LElem.Free;
  end;
  SetLength(ThreadSafeUsers.FUsers, 0);
  FLock.Done;
  inherited;
end;

function TThreadSafeUsers.Exist(const LogonName: string): Boolean;
begin
  Result := False;

  FLock.Lock;
  try
    for var Elem in ThreadSafeUsers.FUsers do
    begin
      if SameText(Elem.LogonName, LogonName) then
      begin
        Exit(True);
      end;
    end;
  finally
    FLock.UnLock;
  end;
end;

function TThreadSafeUsers.FindByLogonName(const LogonName: string): TUser;
begin
  Result := nil;

  FLock.Lock;
  try
    for var Elem in ThreadSafeUsers.FUsers do
    begin
      if SameText(Elem.LogonName, LogonName) then
      begin
        Exit(Elem);
      end;
    end;
  finally
    FLock.UnLock;
  end;
end;

procedure TThreadSafeUsers.Add(const User: TUser);
var
  LIndex: Integer;
begin
  FLock.Lock;
  try
    LIndex := Length(FUsers);
    SetLength(FUsers, LIndex + 1);
    User.IDValue := LIndex + 1;
    FUsers[High(FUsers)] := User;
  finally
    FLock.UnLock;
  end;
end;

function TThreadSafeUsers.Get(Index: Integer): TUser;
begin
  FLock.Lock;
  try
    if (Index >= 0) and (Index < Length(FUsers)) then
      Result := FUsers[Index]
    else
      raise Exception.Create('Index out of bounds');
  finally
    FLock.UnLock;
  end;
end;

function TThreadSafeUsers.GetAll: TArray<TUser>;
begin

end;

function TThreadSafeUsers.GetCount: Integer;
begin
  FLock.Lock;
  try
    Result := Length(FUsers);
  finally
    FLock.UnLock;
  end;
end; }

end.
