unit ErrorHandling;

interface

uses
  System.SysUtils,
  System.StrUtils,
  ZClasses,
  Dialogs,

  mormot.core.variants,
  mormot.core.text,
  mormot.core.os,
  mormot.db.sql,

  Passak.Exceptions;

type
  TForeignKeyInfo = record
    SchemaName: string;
    ChildTable: string;
    ChildFields: TArray<string>;
    ParentTable: string;
    ParentFields: TArray<string>;
    ConstraintName: string;

    function ChildFieldsAsString: string;
    function ParentFieldsAsString: string;
    function ToString: string;
  end;

  TFieldAndRowInfo = record
    Field: string;
    Row: Integer;
  end;



  TErrorHandling = class
  private
    class function ExtractBetween(const S, A, B: string): string; static;
    class function SplitFields(const S: string): TArray<string>; static;
  public
    //return error json as variant
    class function ParseMySQLForeignKeyError(const Msg: string): TForeignKeyInfo; static;//1485
    class function ParseMySQLDataTruncatedError(const Msg: string): TFieldAndRowInfo; static;//1265

    //Data too long for column 'state_code' at row 1 Error_Code: 1406
    class function ParseMySQLDataTooLongError(const Msg: string): TFieldAndRowInfo; static;//1406
    class function ParseMySQLDataCanNotBeNullError(const Msg: string): string; static;
    class function HandleError(E: Exception): Variant; static;
  end;

implementation

class function TErrorHandling.ExtractBetween(const S, A, B: string): string;
var
  p1, p2: Integer;
begin
  if A <> '' then
  begin
    p1 := Pos(A, S);
    if p1 = 0 then Exit('');
  end
  else
    p1 := 0;
  p1 := p1 + Length(A);
  if B <> '' then
    p2 := PosEx(B, S, p1)
  else
    p2 := Length(S) + 1;
  if p2 = 0 then Exit('');
  Result := Copy(S, p1, p2 - p1);
end;

class function TErrorHandling.SplitFields(const S: string): TArray<string>;
var
  s2: string;
begin
  s2 := S.Replace('`', '').Trim;
  Result := s2.Split([',']);
  for var i := 0 to High(Result) do
    Result[i] := Trim(Result[i]);
end;

class function TErrorHandling.HandleError(E: Exception): Variant;
begin
  if E is EMyError then
  begin
    var ErrorJson := TErrorDTO.CreateErrorJson(EDateError(E).ErrorCode.ToString , E.Message);
    Result := _JsonFast(ErrorJson);
  end
  else if E is EZSQLException then
  begin
    var ErrorJson := TErrorDTO.CreateErrorJson(E.ClassName , E.Message + ' Error_Code: ' +  EZSQLException(E).ErrorCode.ToString);
    Result := _JsonFast(ErrorJson);
  end
  else //Unhandeled Exception
  begin
    var ErrorJson := TErrorDTO.CreateErrorJson(E.ClassName , E.Message);
    Result := _JsonFast(ErrorJson);
  end;
end;

class function TErrorHandling.ParseMySQLForeignKeyError(const Msg: string): TForeignKeyInfo;
var
  tmp: string;
begin
  tmp := ExtractBetween(Msg, 'foreign key constraint fails (', '`,');
  Result.SchemaName := ExtractBetween(tmp, '`', '`.`');
  Result.ChildTable := Copy(tmp, Pos('`.`', tmp) + 3, MaxInt);

  Result.ConstraintName := ExtractBetween(Msg, 'CONSTRAINT `', '`');

  tmp := ExtractBetween(Msg, 'FOREIGN KEY (', ')');
  Result.ChildFields := SplitFields(tmp);

  Result.ParentTable := ExtractBetween(Msg, 'REFERENCES `', '`');

  tmp := ExtractBetween(Msg, 'REFERENCES `' + Result.ParentTable + '` (', ')');
  Result.ParentFields := SplitFields(tmp);
end;

class function TErrorHandling.ParseMySQLDataTooLongError(const Msg: string): TFieldAndRowInfo;
var
  tmp: string;
begin
  tmp := ExtractBetween(Msg, 'long for column ''', ''' at row');
  Result.Field := tmp;
  tmp := ExtractBetween(Msg, 'at row', '');
  Result.Row := tmp.ToInteger;
end;

class function TErrorHandling.ParseMySQLDataCanNotBeNullError(const Msg: string): string;
var
  tmp: string;
begin
  tmp := ExtractBetween(Msg, 'Column ''', ''' cannot be null');
  Result := tmp;
end;

class function TErrorHandling.ParseMySQLDataTruncatedError(const Msg: string): TFieldAndRowInfo;
var
  tmp: string;
begin
  tmp := ExtractBetween(Msg, 'truncated for column ''', ''' at row');
  Result.Field := tmp;
  tmp := ExtractBetween(Msg, 'at row', '');
  Result.Row := tmp.ToInteger;
end;

function TForeignKeyInfo.ChildFieldsAsString: string;
begin
  Result := string.Join(', ', ChildFields);
end;

function TForeignKeyInfo.ParentFieldsAsString: string;
begin
  Result := string.Join(', ', ParentFields);
end;

function TForeignKeyInfo.ToString: string;
begin
  Result :=
    'Schema=' + SchemaName + sLineBreak +
    'ChildTable=' + ChildTable + sLineBreak +
    'Constraint=' + ConstraintName + sLineBreak +
    'ChildFields=' + ChildFieldsAsString + sLineBreak +
    'ParentTable=' + ParentTable + sLineBreak +
    'ParentFields=' + ParentFieldsAsString;
end;

end.
