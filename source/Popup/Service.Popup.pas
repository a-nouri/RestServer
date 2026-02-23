unit Service.Popup;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  System.Classes,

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
  mormot.core.text,
  mormot.soa.core,
  mormot.core.interfaces,
  mormot.db.sql.zeos,

  RestServer,
  Intf.Popup,
  Passak.Exceptions,
  utils.common.functions,
  Info;

type
  TPopupService = class(TInfo, IPopupService)
  private
  public
    constructor Create; overload;

    function GetPopup(const form_name, field_name: RawUtf8; const parameters: TParameterList): TServiceCustomAnswer;
    function GetPopupInfo(const form_name, field_name: string): TServiceCustomAnswer;
  published

  end;

implementation

function FastReplaceSqlParams(const SQL: string; const Params: TParameterList): string;
var
  i: Integer;
  InsideString: Boolean;
  C: Char;
  Name: string;
  PNames: TStringList;
  ResultSQL: string;

  function FindParam(const AName: string): string;
  begin
    for var p in Params do
      if SameText(p.Name, AName) then
        Exit(p.Value);

    raise Exception.CreateFmt('Parameter "%s" is not provided', [AName]);
  end;

begin
  ResultSQL := '';
  InsideString := False;
  i := 1;

  PNames := TStringList.Create;
  try
    while i <= Length(SQL) do
    begin
      C := SQL[i];

      if C = '''' then
      begin
        if InsideString and (i < Length(SQL)) and (SQL[i+1] = '''') then
        begin
          ResultSQL := ResultSQL + ''''''; // append both quotes
          Inc(i, 2);
          Continue;
        end;

        InsideString := not InsideString;
        ResultSQL := ResultSQL + C;
        Inc(i);
        Continue;
      end;

      if (not InsideString) and (C = ':') then
      begin
        Name := '';
        Inc(i);
        while (i <= Length(SQL)) and (SQL[i] in ['A'..'Z','a'..'z','0'..'9','_']) do
        begin
          Name := Name + SQL[i];
          Inc(i);
        end;

        if Name = '' then
          raise Exception.Create('Invalid parameter: missing name after ":"');

        PNames.Add(Name);

        ResultSQL := ResultSQL + QuotedStr(FindParam(Name));
        Continue;
      end;

      ResultSQL := ResultSQL + C;
      Inc(i);
    end;

    for var p in Params do
      if PNames.IndexOf(p.Name) < 0 then
        raise Exception.CreateFmt('Parameter "%s" supplied but not used in SQL', [p.Name]);

  finally
    PNames.Free;
  end;

  Result := ResultSQL;
end;

constructor TPopupService.Create;
begin
  //fDbConnection := aProps;
  inherited Create;
end;

function TPopupService.GetPopup(const form_name, field_name: RawUtf8; const parameters: TParameterList): TServiceCustomAnswer;
var
  dbConn: TSQLDBConnection;
  dbStmt: ISqlDBStatement;
  LJson, LInfo: RawUtf8;
  LSql: string;
begin
  try
    LSql := '''
      select popup_sql from popup
      where form_name=?
      and field_name=?
    ''';

    GetConnection(dbConn);

    dbStmt := dbConn.NewStatementPrepared(LSql, True);
    dbStmt.Bind([form_name, field_name]);

    dbStmt.ExecutePrepared;

    if not dbStmt.Step() then
    begin
      LJson := TErrorDTO.CreateErrorJson('1', 'لیست انتخابی وجود ندارد');
      Result.Status := HTTP_NOTFOUND;
      Result.Content := LJson;
      Exit;
    end;
    var PopupSql := dbStmt['popup_sql'];

    PopupSql := FastReplaceSqlParams(PopupSql, Parameters);

    dbStmt := dbConn.NewStatementPrepared(PopupSql, True);


    if {Compact=True}False then
      dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
    else  //False compact json, True standard json
      dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

    (*LSql := '''
      select default_column,form_caption,remarks from popup
      where form_name=?
      and field_name=?
    ''';
    dbStmt := dbConn.NewStatementPrepared(LSql, True);
    dbStmt.BindTextU(1, form_name);
    dbStmt.BindTextU(2, field_name);

    if {Compact=True} False then
      dbStmt.ExecutePreparedAndFetchAllAsJson(False, LInfo)
    else  //False compact json, True standard json
      dbStmt.ExecutePreparedAndFetchAllAsJson(True, LInfo);

    LJson := LJson + ',"info":' + LInfo;*)
    Result.Status := HTTP_SUCCESS;
    Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);

    {dbStmt.Step;
    Info.default_column := dbStmt['default_column'];
    Info.form_caption := dbStmt['form_caption'];
    Info.remarks := dbStmt['remarks'];}

  except
    on E: Exception do
    begin
      Result.Status := HTTP_SERVERERROR;
      Result.Content := TErrorDTO.CreateErrorJson('1', E.Message);
    end;
  end;
end;

function TPopupService.GetPopupInfo(const form_name, field_name: string): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: string;
  LParams: TRawUtf8DynArray;
  LMacros: TRawUtf8DynArray;
  LDocDict: IDocDict;
  LVariantParams: Variant;
  LVariantMacros: Variant;
  LRes: TServiceCustomAnswer;
  LDBConn: TSqlDBConnection;
begin

  try
    LSql := '''
      select default_column,form_caption,remarks,popup_sql from popup
      where form_name=?
      and field_name=?
    ''';

    GetConnection(LDBConn);

    dbStmt := LDBConn.NewStatementPrepared(LSql, True);
    dbStmt.Bind([form_name,field_name]);
    dbStmt.ExecutePrepared;

    if dbStmt.Step() then
    begin
      LParams := TUtils.ExtractParamNamesFromSql(dbStmt['popup_sql']);
      LMacros := TUtils.ExtractMacroNamesFromSql(dbStmt['popup_sql']);
      LDocDict := DocDict();

      LVariantParams := _Arr([]);

      for var i := 0 to High(LParams) do
      begin
        LVariantParams.Add(LParams[I]);
      end;

      LVariantMacros := _Arr([]);
      for var i := 0 to High(LMacros) do
      begin
        LVariantMacros.Add(LMacros[I]);
      end;

      LDocDict['default_column'] := dbStmt['default_column'];
      LDocDict['form_caption'] := dbStmt['form_caption'];
      LDocDict['remarks'] := dbStmt['remarks'];
      LDocDict['params'] := LVariantParams;
      LDocDict['macros'] := LVariantMacros;

      LJson := LDocDict.Json;

      LRes.Status := HTTP_SUCCESS;
      LRes.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
    end
    else
    begin
      LRes.Status := HTTP_NOTFOUND;
      LRes.Content := TErrorDTO.CreateErrorJson('1', 'رکوردی وجود ندارد');
    end;

    Result := LRes;
  except
    on E: Exception do
    begin
      LRes.Status := HTTP_SUCCESS;
      LRes.Content := TErrorDTO.CreateErrorJson('1', E.Message);
    end;
  end;
end;

end.
