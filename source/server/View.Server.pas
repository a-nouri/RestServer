unit View.Server;

interface

{$I FastMM4Options.inc}

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  System.IniFiles,
  Vcl.Clipbrd,

  Passak.HashAndEncrypt,
  RestServer,
  Intf.Invoice,
  Service.Invoice,
  Intf.Inventory,
  Service.Inventory,
  Intf.Attachment,
  Service.Attachment,
  Intf.Customer,
  Service.Customer,
  Intf.Items,
  Service.Items,
  model.creator,
  Service.Chat,
  Intf.Chat,
  authentication.jwt,
  intf.authentication.jwt,
  Service.Authentication.Jwt,
  Intf.Popup,
  Service.Popup,
  intf.SaleOrder,
  Service.SaleOrder,

  mormot.core.log,
  mormot.db.raw.sqlite3,
  mormot.db.sql,
  mormot.db.core,
  mormot.db.sql.zeos,
  mormot.db.rad.unidac,
  mormot.orm.core,
  mormot.orm.sql,
  mormot.soa.codegen,
  mormot.rest.http.Server,
  mormot.orm.base,
  mormot.core.base,
  mormot.rest.memserver,
  mormot.core.rtti,
  mormot.core.json,
  mormot.soa.core,
  mormot.core.zip,
  mormot.crypt.jwt,
  mormot.rest.core,
  mormot.rest.server,
  mormot.crypt.secure,
  mormot.crypt.core,
  mormot.core.text,
  mormot.core.os,
  mormot.core.interfaces,
  mormot.orm.storage,
  //mormot.rest.openapi,
  mormot.net.http,
  mormot.core.unicode,
  mormot.core.variants,
  mormot.net.openapi,
  mormot.net.sock,
  mormot.net.server,
  mormot.net.async,

  ZClasses,

  UniProvider,
  MySQLUniProvider,

  Passak.Consts,
  Model.AuthUser,
  ErrorHandling,
  Passak.Exceptions,
  DBO,
  Model.Customer,
  PingService,
  MainServer;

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
  TfrmMain = class(TForm)
    btnStart: TButton;
    memLog: TMemo;
    Button1: TButton;
    Timer1: TTimer;
    Label1: TLabel;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    CheckBox1: TCheckBox;
    Button5: TButton;
    procedure FormDestroy(Sender: TObject);
    procedure btnStartClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    fMainServer: TMainServer;
  public
  end;

var
  frmMain: TfrmMain;

const
  HandelAuthentication: Boolean = False;

implementation

{$R *.dfm}

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  if Assigned(fMainServer) then
  begin
    fMainServer.StopServer();
    fMainServer.Free;
  end;
end;

procedure TfrmMain.btnStartClick(Sender: TObject);
begin
  memLog.Lines.Clear;

  fMainServer := TMainServer.Create;
  fMainServer.memLog := memLog.Lines;
  fMainServer.StartServer(CheckBox1.Checked);
  btnStart.Enabled := False;
end;

procedure TfrmMain.Button1Click(Sender: TObject);
var
  aa: TAuthUser;
begin
  var bb := TAuthUser.ComputeHashedPassword('test','synopse');
  ShowMessage(bb);

  aa := TAuthUser.Create;
  aa.PasswordPlain := 'synopse';
  ShowMessage(aa.PasswordHashHexa);
  aa.Free;
end;

procedure TfrmMain.Button2Click(Sender: TObject);
begin
  fMainServer.ChangeDatabase('passak_utf');
end;

procedure TfrmMain.Button3Click(Sender: TObject);
var
  P: PByte;
  st: TStringList;
begin

  {$ifdef FullDebugMode}
    ShowMessage('FullDebugMode');
  {$endif}

  {$ifdef LogMemoryLeakDetailToFile}
    ShowMessage('LogMemoryLeakDetailToFile');
  {$endif}

  GetMem(P, 10);

  st := TStringList.Create;

end;

procedure TfrmMain.Button4Click(Sender: TObject);
var
  LCustomer: TCustomer;
  LDBConn: TSqlDBConnection;
begin
  fMainServer.PassakServer.GetConnection(LDBConn);

  TDBFunctions.FillRecordFromDb<TCustomer>(LCustomer, ['0002'], LDBConn);

  var JSon := RecordSaveJson(LCustomer, TypeInfo(TCustomer));
  ShowMessage(JSon);
end;

procedure TfrmMain.Timer1Timer(Sender: TObject);
var
  dbrows: ISqlDBRows;
  LDBConn: TSqlDBConnection;
begin
  if Assigned(fMainServer) and Assigned(fMainServer.PassakServer) and Assigned(fMainServer.PassakServer.Sessions) then
  begin
    LDBConn := fMainServer.PassakServer.ConnectionPool.MainConnection;
    if not LDBConn.IsConnected then
      Exit;

    label1.Caption := 'Sessions Count: ' + fMainServer.PassakServer.Sessions.Count.ToString;

    label1.Caption := label1.Caption + ' TotalConnectionCount: ' + LDBConn.TotalConnectionCount.ToString;

    dbrows := LDBConn.Properties.Execute('SHOW STATUS WHERE `variable_name` = ''Threads_connected''',[]);
    dbrows.Step(True);
    label1.Caption := label1.Caption + ' , ' + dbrows['Value'];
  end;
end;

end.
