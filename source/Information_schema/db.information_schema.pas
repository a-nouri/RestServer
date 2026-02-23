unit db.information_schema;

interface

uses
  System.SysUtils,

  mormot.db.sql,
  mormot.core.base,
  mormot.rest.server,
  mormot.orm.core,
  mormot.core.text,

  Model.Information_Schema;

type
  TInformationSchema = class
  private
    class procedure LoadKeyColumnUsage(AConnection: TSqlDBConnection; ARestServer: TRestServer); static;
    class procedure LoadReferentialConstraints(AConnection: TSqlDBConnection; ARestServer: TRestServer); static;
    class procedure LoadTables(AConnection: TSqlDBConnection; ARestServer: TRestServer); static;
    class procedure LoadColumns(AConnection: TSqlDBConnection; ARestServer: TRestServer); static;
    class procedure LoadDataDic(AConnection: TSqlDBConnection; ARestServer: TRestServer); static;
    class procedure Load(AConnection: TSqlDBConnection; ARestServer: TRestServer; ASql: RawUtf8; AClass: TOrmClass); static;
  public
    class procedure LoadData(AConnection: TSqlDBConnection; ARestServer: TRestServer); static;
    class function TestGetList(ARestServer: TRestServer): RawJson; static;

    class function GetInfo(ARestServer: TRestServer; ADatabaseName: string; ATableNames: TArray<string>): RawJson; overload; static;
    class function GetInfo(ARestServer: TRestServer; ADatabaseName: string; ATableName: string): RawJson; overload; static;
  end;

implementation

class procedure TInformationSchema.LoadColumns(AConnection: TSqlDBConnection; ARestServer: TRestServer);
var
  LSql: string;
begin
  LSql := '''
    select * from information_schema.COLUMNS
    where table_schema=?
  ''';
  TInformationSchema.Load(AConnection, ARestServer, LSql, TCOLUMNS);
end;

class procedure TInformationSchema.LoadData(AConnection: TSqlDBConnection; ARestServer: TRestServer);
begin
  LoadKeyColumnUsage(AConnection, ARestServer);
  LoadReferentialConstraints(AConnection, ARestServer);
  LoadTables(AConnection, ARestServer);
  LoadColumns(AConnection, ARestServer);
  LoadDataDic(AConnection, ARestServer);
end;

class procedure TInformationSchema.LoadDataDic(AConnection: TSqlDBConnection; ARestServer: TRestServer);
var
  LSql: string;
begin
  LSql := '''
    select a.*,a.unique unique1 from data_dic a
  ''';
  TInformationSchema.Load(AConnection, ARestServer, LSql, Tdata_dic);
end;

class procedure TInformationSchema.LoadKeyColumnUsage(AConnection: TSqlDBConnection; ARestServer: TRestServer);
var
  LSql: string;
begin
  LSql := '''
    select * from information_schema.KEY_COLUMN_USAGE
    where table_schema=?
  ''';
  TInformationSchema.Load(AConnection, ARestServer, LSql, TKEY_COLUMN_USAGE);
end;

class procedure TInformationSchema.LoadReferentialConstraints(AConnection: TSqlDBConnection; ARestServer: TRestServer);
var
  LSql: string;
begin
  LSql := '''
    select * from information_schema.REFERENTIAL_CONSTRAINTS
    where constraint_schema=?
  ''';
  TInformationSchema.Load(AConnection, ARestServer, LSql, TREFERENTIAL_CONSTRAINTS);
end;

class procedure TInformationSchema.LoadTables(AConnection: TSqlDBConnection; ARestServer: TRestServer);
var
  LSql: string;
begin
  LSql := '''
    select * from information_schema.tables
    where table_schema=?
  ''';
  TInformationSchema.Load(AConnection, ARestServer, LSql, TTABLES);
end;

class procedure TInformationSchema.Load(AConnection: TSqlDBConnection; ARestServer: TRestServer; ASql: RawUtf8; AClass: TOrmClass);
var
  LStmt: ISQLDBStatement;
  LRestBatch: TRestBatch;
  LOrmModel: TOrmModel;
  LRow: Variant;
  LInstanse: TOrm;
begin
  LOrmModel := nil;
  LRestBatch := nil;
  LInstanse := nil;
  try
    LOrmModel := TOrmModel.Create([AClass]);
    LRestBatch := TRestBatch.CreateNoRest(LOrmModel, AClass);

    LStmt := AConnection.NewStatementPrepared(ASql, True);
    LStmt.BindTextU(1, AConnection.Properties.DatabaseName);
    LStmt.ExecutePrepared;

    while LStmt.Step do
    begin
      LStmt.RowDocVariant(LRow);

      LInstanse := AClass.Create;
      try
        LInstanse.FillFrom(LRow);
        LRestBatch.Add(LInstanse, True);
      finally
        LInstanse.Free;
      end;
    end;

    ARestServer.BatchSend(LRestBatch);
    LStmt.ReleaseRows;
  finally
    LRestBatch.Free;
    LOrmModel.Free;
  end;
end;

class function TInformationSchema.TestGetList(ARestServer: TRestServer): RawJson;
begin
  var LSql := 'SELECT t.TABLE_NAME,GROUP_CONCAT(fk, char(10)) fk FROM (' +
    ' SELECT kcu.CONSTRAINT_NAME,kcu.TABLE_NAME,' +
    ' concat(''[ForeignKey('''''',group_concat(kcu.column_name),'''''','''''',kcu.REFERENCED_TABLE_NAME,'''''','''''',' +
    ' group_concat(kcu.REFERENCED_COLUMN_NAME),'''''','''''',rc.UPDATE_RULE,'''''','''''',rc.DELETE_RULE,'''''')]'') fk' +
    ' FROM KEY_COLUMN_USAGE as kcu' +
    ' inner JOIN REFERENTIAL_CONSTRAINTS as rc' +
    ' ON cast(kcu.CONSTRAINT_NAME AS VARCHAR) = cast(rc.CONSTRAINT_NAME AS VARCHAR)' +
    ' and cast(kcu.TABLE_SCHEMA AS VARCHAR) = cast(rc.CONSTRAINT_SCHEMA AS VARCHAR)' +
    ' AND cast(kcu.TABLE_NAME AS VARCHAR) = cast(rc.TABLE_NAME AS VARCHAR)' +
    ' WHERE cast(kcu.TABLE_SCHEMA AS VARCHAR) = ''passak_utf''' +
    ' AND kcu.REFERENCED_TABLE_NAME IS NOT NULL' +
    ' GROUP BY kcu.CONSTRAINT_NAME) t' +
    //' WHERE t.TABLE_NAME=''scm_sorder_cust_item''' +
    ' GROUP BY TABLE_NAME';
  //var LSql := 'select * from tables';
  {for var I := 0 to 5_000_000_000 do
  begin

  end;}
  Result := ARestServer.ExecuteJson([],LSql);
end;

class function TInformationSchema.GetInfo(ARestServer: TRestServer; ADatabaseName: string; ATableNames: TArray<string>): RawJson;
var
  Lsql: RawUtf8;
  LJsonColumns: RawUtf8;
  LJsonFKs: RawUtf8;
  LJson: RawUtf8;
  I: Integer;
  LTables: RawUtf8;
begin
  LJson := '';
  LTables := '';
  for I := 0 to High(ATableNames) do
  begin
    if LJson <> '' then
      LJson := LJson + ',';
    if LTables <> '' then
      LTables := LTables + ',';

    LTables := LTables + '"' + ATableNames[I] + '"';

    LSql := '''
      select a.column_name,a.column_default,a.is_nullable,a.column_type,a.column_key,b.caption,
      b.default_value data_dic_default_value,b.unique1 data_dic_unique,b.combo_values data_dic_combo_values,
      b.field_type data_dic_field_type,b.popup_form data_dic_popup_form,b.popup_field data_dic_popup_field
      from columns a
      left join data_dic b on (b.table_name=a.table_name and b.field_name=a.column_name)
      where a.table_schema='%'
      and a.table_name='%'
    ''';

    LSql := FormatUtf8(LSql, [ADatabaseName, ATableNames[I]]);
    LJsonColumns := ARestServer.ExecuteJson([],LSql);

    LSql := '''
      SELECT group_concat(kcu.COLUMN_NAME) COLUMN_NAME, kcu.REFERENCED_TABLE_NAME,
      group_concat(kcu.REFERENCED_COLUMN_NAME) REFERENCED_COLUMN_NAME,
      rc.UPDATE_RULE,rc.DELETE_RULE,rc.TABLE_NAME
      FROM KEY_COLUMN_USAGE kcu
      left join REFERENTIAL_CONSTRAINTS rc on (cast(rc.CONSTRAINT_SCHEMA AS VARCHAR)=cast(kcu.TABLE_SCHEMA AS VARCHAR)
        and cast(rc.TABLE_NAME AS VARCHAR)=cast(kcu.TABLE_NAME AS VARCHAR) and cast(rc.CONSTRAINT_NAME AS VARCHAR)=cast(kcu.CONSTRAINT_NAME AS VARCHAR))
      WHERE kcu.TABLE_SCHEMA = '%'
        AND kcu.TABLE_NAME = '%'
        AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
      GROUP BY kcu.CONSTRAINT_NAME
    ''';
    LSql := FormatUtf8(LSql, [ADatabaseName, ATableNames[I]]);
    LJsonFKs := ARestServer.ExecuteJson([],LSql);

    LJson := LJson + '"' + ATableNames[I] + '":{"columns":' + LJsonColumns + ',"foreign_keys":' + LJsonFKs + '}';
  end;

  Result := '{"success": true,"tables":[' + LTables + '],' + LJson + '}';
end;

class function TInformationSchema.GetInfo(ARestServer: TRestServer; ADatabaseName: string; ATableName: string): RawJson;
var
  Lsql: RawUtf8;
  LJsonColumns: RawUtf8;
  LJsonFKs: RawUtf8;
  I: Integer;
begin
  LSql := '''
    SELECT a.TABLE_NAME,a.column_name,a.column_type,a.column_key,b.caption,
      CASE
        WHEN IFNULL(b.default_value, '') <> ''
          THEN b.default_value
        ELSE a.column_default
      END AS column_default,
      CASE
        WHEN IFNULL(b.required, '') = 'y'
          THEN 'NO'
        ELSE a.is_nullable
      END AS is_nullable,
      b.unique1 AS data_dic_unique,
      b.combo_values AS data_dic_combo_values,
      b.field_type AS data_dic_field_type,
      b.popup_form AS data_dic_popup_form,
      b.popup_field AS data_dic_popup_field
    FROM columns a
    LEFT JOIN data_dic b ON (b.table_name=a.table_name AND b.field_name=a.column_name)
    where a.table_schema='%' and a.table_name='%'
  ''';

  //left join data_dic b on (cast(b.table_name AS varchar)=cast(a.table_name AS varchar) and cast(b.field_name AS varchar)=cast(a.column_name AS varchar))

  LSql := FormatUtf8(LSql, [ADatabaseName, ATableName]);
  LJsonColumns := ARestServer.ExecuteJson([],LSql);

  LSql := '''
    SELECT group_concat(kcu.COLUMN_NAME) COLUMN_NAME, kcu.REFERENCED_TABLE_NAME,
    group_concat(kcu.REFERENCED_COLUMN_NAME) REFERENCED_COLUMN_NAME,
    rc.UPDATE_RULE,rc.DELETE_RULE,rc.TABLE_NAME
    FROM KEY_COLUMN_USAGE kcu
    left join REFERENTIAL_CONSTRAINTS rc on (cast(rc.CONSTRAINT_SCHEMA AS VARCHAR)=cast(kcu.TABLE_SCHEMA AS VARCHAR)
      and cast(rc.TABLE_NAME AS VARCHAR)=cast(kcu.TABLE_NAME AS VARCHAR) and
      cast(rc.CONSTRAINT_NAME AS VARCHAR)=cast(kcu.CONSTRAINT_NAME AS VARCHAR))
    WHERE kcu.TABLE_SCHEMA = '%'
      AND kcu.TABLE_NAME = '%'
      AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
    GROUP BY kcu.CONSTRAINT_NAME
  ''';
  LSql := FormatUtf8(LSql, [ADatabaseName, ATableName]);
  LJsonFKs := ARestServer.ExecuteJson([],LSql);

  Result := Result + '{"success": true,"columns":' + LJsonColumns + ',"foreign_keys":' + LJsonFKs + '}';
end;

end.
