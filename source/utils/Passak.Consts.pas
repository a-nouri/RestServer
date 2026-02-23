unit Passak.Consts;

interface

uses
  System.SysUtils,

  mormot.core.os;

type
  TForeignKeyUse = (fkUseSchemaCache, fkUseSchemaDb, fkUseModel, fkUseDBError);

const
  AuthGroupSessionTimeOut = 1440;
  SESSION_TIMEOUT_DEFAULT  = 1440;//one day
  JWTDefaultTimeout: integer = 1440;//one day
  JWTDefaultRefreshTimeOut : Cardinal = (SecsPerDay div 3 + UnixDateDelta);
  ACCESS_RIGHTS_ADMIN = '47,1-256,0,1-256,0,1-256,0,1-256,0';

  HttpPort = '8282';
  HttpPortWebSocket = '8383';
  HttpRoot = 'root';
  ForeignKeyUse = fkUseSchemaCache;

implementation

end.
