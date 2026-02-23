unit Passak.Exceptions;

interface

uses
  System.SysUtils,

  mormot.core.variants,
  mormot.core.base,
  mormot.core.json,
  mormot.core.os,
  mormot.core.text;

type
  TError = record
  private
    error_code: RawUtf8;
    error_message: RawUtf8;
  public
    function ToJson: RawJson;
  end;

  TErrors = array of TError;

type
  TErrorDTo = record
  private
  public
    success: Boolean;
    errors: TErrors;
    warnings: TErrors;

    function AddNewError(const ACode, AMessage: string): TErrorDTo;
    function AddNewWarning(const ACode, AMessage: string): TErrorDTo;
    function ToJson: RawJson;

    class function CreateErrorJson(const ACode, AMessage: string): RawJson; static;
    class function CreateErrorJsonData(const ACode, AMessage: string): RawJson; static;
  end;

type
  EMyError = class(Exception)
  public
    ErrorCode: Integer;
    StatusCode: Integer;
    constructor Create(AMsg: string);
  end;

  EDateError = class(EMyError);
  EDatabaseConnection = class(EMyError);
  EForeignKeyError = class(EMyError);

  ENoRecord = class(EMyError);

implementation

function TErrorDTo.AddNewError(const ACode, AMessage: string): TErrorDTo;
var
  LIndex: integer;
begin
  self.success := False;
  LIndex := Length(self.errors);
  SetLength(self.errors, LIndex + 1);
  self.errors[LIndex].error_code := ACode;
  self.errors[LIndex].error_message := AMessage;

  Result := self;
end;

function TErrorDTo.AddNewWarning(const ACode, AMessage: string): TErrorDTo;
var
  LIndex: integer;
begin
  self.success := False;
  LIndex := Length(self.warnings);
  SetLength(self.warnings, LIndex + 1);
  self.warnings[LIndex].error_code := ACode;
  self.warnings[LIndex].error_message := AMessage;

  Result := self;
end;

class function TErrorDTo.CreateErrorJson(const ACode, AMessage: string): RawJson;
var
  LErrorDTo: TErrorDTo;
begin
  LErrorDTo.success := False;

  SetLength(LErrorDTo.errors, 1);
  LErrorDTo.errors[0].error_code := ACode;
  LErrorDTo.errors[0].error_message := AMessage;

  Result := LErrorDTo.ToJson;
end;

class function TErrorDTo.CreateErrorJsonData(const ACode, AMessage: string): RawJson;
var
  LErrors: TErrors;
  LDocList: IDocList;
  LDocDict: IDocDict;
begin
  SetLength(LErrors, 1);
  LErrors[0].error_code := ACode;
  LErrors[0].error_message := AMessage;

  LDocDict := DocDict();
  LDocList := DocList();
  for var Elem in LErrors do
  begin
    LDocDict.S['error_code'] := Elem.error_code;
    LDocDict.S['error_message'] := Elem.error_message;

    LDocList.AppendDoc(LDocDict);
  end;
  Result := LDocList.Json;
end;

function TErrorDTo.ToJson: RawJson;
begin
  Result := RecordSaveJson(self, TypeInfo(TErrorDTO));
end;

function TError.ToJson: RawJson;
begin
  Result := RecordSaveJson(self, TypeInfo(TError));
end;

constructor EMyError.Create(AMsg: string);
begin
  inherited Create(AMsg);

  if self is EDateError then
  begin
    ErrorCode := 1;
    StatusCode := HTTP_BADREQUEST;
  end
  else if self is EDatabaseConnection then
  begin
    ErrorCode := 2;
    StatusCode := HTTP_SERVERERROR;
  end
  else if self is ENoRecord then
  begin
    ErrorCode := 3;
    StatusCode := HTTP_NOTFOUND;
  end
  else if self is EForeignKeyError then
  begin
    ErrorCode := 4;
    StatusCode := HTTP_BADREQUEST;
  end
  else if self is EMyError then
  begin
    ErrorCode := 10000; // خطاهای عمومی
    StatusCode := HTTP_NOTACCEPTABLE; //نمیدانم
  end;
end;

end.
