unit Service.Attachment;

interface

uses
  System.SysUtils,

  Intf.Attachment,
  Model.AttachType,
  RestServer,
  Dialogs,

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
  mormot.core.interfaces,
  utils.common.functions, Passak.Exceptions;

type
  TAttachmentService = class(TInjectableObjectRest, IAttachmentService)
  private
  public
    constructor Create; overload;

    function GetConnection(out pmoConnection: TSqlDBConnection): Boolean;

    function  GetAttachTypeList: RawJson;

    function Insert(const AAttachType: TAttachType{; out ARes: RawUtf8}): TServiceCustomAnswer;
    function Delete(const ACode: RawUtf8{; ; out ARes: RawUtf8}): TServiceCustomAnswer;
    function Update(const AAttachType: TAttachType; OldCode: RawUtf8{; ; out ARes: RawUtf8}): TServiceCustomAnswer;
  end;

implementation

constructor TAttachmentService.Create;
begin

end;

function TAttachmentService.Delete(const ACode: RawUtf8{; out ARes: RawUtf8}): TServiceCustomAnswer ;
begin

end;

function TAttachmentService.GetAttachTypeList: RawJson;
var
  //Res : ISQLDBRows;
  sql: string;
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  sql := 'select * from attach_type';

  LJson := '';

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(sql, True);
  dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson);
  //dbStmt.ExecutePrepared;
  //LJson := dbStmt.FetchAllAsJson(True);

  //LJson := dbConn.Properties.Execute(sql,[]).FetchAllAsJson(True);

  Result := LJson;
end;

function TAttachmentService.GetConnection(out pmoConnection: TSqlDBConnection): Boolean;
begin
  Result := False;

  if TPassakRest(Server).ConnectionPool <> Nil then
  begin
    pmoConnection := TPassakRest(Server).ConnectionPool.ThreadSafeConnection;
    Result := (pmoConnection <> Nil);
  end;
end;

function TAttachmentService.Insert(const AAttachType: TAttachType{; out ARes: RawUtf8}): TServiceCustomAnswer;
var
  sql: RawUtf8;
  dbConn: TSQLDBConnection;
begin
  sql := TUtils.GenerateInsertSQL<TAttachType>(AAttachType);

  if GetConnection(dbConn) then
  begin
    //fDbConnection.MainConnection.StartTransaction;
    //dbConn.StartTransaction
    dbConn.Properties.ExecuteNoResult(sql, [
      AAttachType.code,
      AAttachType.descr
    ]);

    Result.Status := HTTP_SUCCESS;
    //ARes := '{"a":1,"b":2}';
  end;
end;

function TAttachmentService.Update(const AAttachType: TAttachType; OldCode: RawUtf8{; out ARes: RawUtf8}): TServiceCustomAnswer;
var
  sql: RawUtf8;
  dbConn: TSQLDBConnection;
begin
  sql := TUtils.GenerateUpdateSQL<TAttachType>(AAttachType);

  if GetConnection(dbConn) then
  begin
    //fDbConnection.MainConnection.StartTransaction;
    //dbConn.StartTransaction
    dbConn.Properties.ExecuteNoResult(sql, [
      AAttachType.code,
      AAttachType.descr,
      OldCode
    ]);

    Result.Status := HTTP_SUCCESS;
    //ARes := '{"a":1,"b":2}';
  end;
end;

end.
