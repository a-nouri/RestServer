unit PingService;

interface

uses
  Winapi.Windows,
  System.DateUtils,
  System.TimeSpan,

  mormot.core.base,
  mormot.core.interfaces,
  mormot.rest.server,
  mormot.core.os,
  mormot.soa.core,
  mormot.core.text,
  mormot.core.datetime;

type
  IPingService = interface(IInvokable)
    ['{C1D77F9E-ABCD-4E9B-9001-123456789ABC}']

    function Ping: TServiceCustomAnswer;
  end;

  TPingService = class(TInterfacedObject, IPingService)
  public
    function Ping: TServiceCustomAnswer;
  end;

type
  TPingSlot = record
    LastSec: Int64;
    Count: Integer;
    BlockedUntil: Int64;
    StrikeCount: Integer;
  end;

const
  PING_TABLE_SIZE     = 65536;
  MAX_PINGS_PER_SEC  = 2;
  BASE_BLOCK_SECONDS = 10;
  MAX_BLOCK_SECONDS  = 300; // 5 minutes cap

var
  PingTable: array[0..PING_TABLE_SIZE - 1] of TPingSlot;

implementation

function AllowPing(const IP: RawUtf8; out BlockedUntil: Int64): Boolean;
var
  idx: Integer;
  NowSec: Int64;
  Slot: ^TPingSlot;
  BlockSec: Int64;
begin
  NowSec := UnixTimeUTC;
  idx := Hash32(IP) and (PING_TABLE_SIZE - 1);
  Slot := @PingTable[idx];

  if Slot^.BlockedUntil > NowSec then
  begin
    BlockedUntil := Slot^.BlockedUntil;
    Exit(False);
  end;

  if Slot^.LastSec <> NowSec then
  begin
    Slot^.LastSec := NowSec;
    Slot^.Count := 1;
    BlockedUntil := Slot^.BlockedUntil;
    Exit(True);
  end;

  Inc(Slot^.Count);

  if Slot^.Count > MAX_PINGS_PER_SEC then
  begin
    Inc(Slot^.StrikeCount);

    BlockSec := BASE_BLOCK_SECONDS shl (Slot^.StrikeCount - 1);
    if BlockSec > MAX_BLOCK_SECONDS then
      BlockSec := MAX_BLOCK_SECONDS;

    Slot^.BlockedUntil := NowSec + BlockSec;
    BlockedUntil := Slot^.BlockedUntil;
    Exit(False);
  end;

  Result := True;
end;

function GetTimeMicroseconds: Int64;
var
  Counter, Freq: Int64;
begin
  QueryPerformanceCounter(Counter);
  QueryPerformanceFrequency(Freq);
  Result := (Counter * 1000000) div Freq;
end;

function TPingService.Ping: TServiceCustomAnswer;
var
  IP: RawUtf8;
  BlockedUntil: Int64;
 { BlockedDT: TDateTime;
  BlockedIso: RawUtf8;}
  //StartUs, ElapsedUs: Int64;
begin
//  StartUs := GetTimeMicroseconds;
  //for var I := 1 to 100000000 do
  //begin
    ServiceRunningContext.Request.Call^.GetRemoteIP(IP);
    (*if not AllowPing(IP, BlockedUntil) then
    begin
      Result.Status := HTTP_TOO_MANY_REQUESTS;

      {BlockedDT := UnixTimeToDateTime(BlockedUntil);
      BlockedDT := TTimeZone.Local.ToLocalTime(BlockedDT);
      BlockedIso := DateTimeToIso8601Text(BlockedDT);}

      //Result.Content := '{"errorCode": 429,"errorText": "Too Many Requests","blocedUntil": ' + BlockedIso + '}';
      Result.Content := '{"errorCode": 429,"errorText": "Too Many Requests"}';
      Exit;
    end;*)

    Result.Status := HTTP_SUCCESS;
  //end;
  //ElapsedUs := GetTimeMicroseconds - StartUs;

  Result.Content := '{"status":"ok"}';
  //Result.Content := '{"status":"ok","time:":' + Int64ToUtf8(ElapsedUs) + '}';

end;

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IPingService)]);

end.
