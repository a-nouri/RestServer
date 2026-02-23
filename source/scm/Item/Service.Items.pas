unit Service.Items;

interface

uses
  System.SysUtils,
  Dialogs,
  System.DateUtils,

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
  mormot.db.core,
  mormot.core.interfaces,

  Intf.Items,
  Model.Items,
  utils.common.functions,
  Passak.Exceptions,
  utils.TranId,
  Validation,
  CRUD,
  Info;

type
  TItemService = class(TInfo, IItemService)
  //TItemService = class(TInjectableObjectRest, IItemService)
  private
    function GetItemInfo(): TServiceCustomAnswer;
    function GetItemSerInfo(): TServiceCustomAnswer;
    function GetItemUnitInfo(): TServiceCustomAnswer;
    function GetItemGroupInfo(): TServiceCustomAnswer;

    function GetItemList(): TServiceCustomAnswer;
    function GetItemUnitList(): TServiceCustomAnswer;
    function GetItemUnitsByCode(item_code: RawUtf8): TServiceCustomAnswer;

    function GetItemSerList(): TServiceCustomAnswer;
    function GetItemGroupList(const item_ser: RawUtf8; const exclude_empty_group: Boolean): TServiceCustomAnswer;
    function GetItemGroupListWithItemSer(const exclude_empty_group: Boolean): TServiceCustomAnswer;

    function GetImageList(LastReadTime: RawUtf8): TServiceCustomAnswer;

    function Insert(const item: TItem; const return_inserted_record: Boolean): TServiceCustomAnswer;
    function Delete(const item_code: RawUtf8): TServiceCustomAnswer;
    function Update(const old_item_code: RawUtf8; const item: TItem): TServiceCustomAnswer;

    function GetNewItemCode(): TServiceCustomAnswer;
  public
  published
    procedure testCallBack(Ctxt: TRestServerUriContext);
  end;

implementation

function TItemService.GetNewItemCode(): TServiceCustomAnswer;
var
  LDocDict: IDocDict;
  LDBConn: TSqlDBConnection;
begin
  GetConnection(LDBConn);

  var Code := TTranId.GetTranId(LDBConn,'','scm_item','S01','tran_id',nil,'');
  LDocDict := DocDict();
  LDocDict.S['Code'] := Code;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LDocDict.Json, Result.Status);
end;

function TItemService.GetImageList(LastReadTime: RawUtf8): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  LJson := '';
  var LNow := Now;

  if LastReadTime = '' then
    LastReadTime := '0000-00-00 00:00:00';

  LSql := '''
    select a.tran_id,c.item_code,a.file_data,a.file_type,a.date_time,? `now`
    from attachment a
    inner join `attach_refser` b on (b.`tran_id`=a.`tran_id`)
    inner join scm_item c on (c.`item_code`=b.`ref_id`)
    where b.`ref_ser`='scm_item'
    and a.date_time>?
  ''';
  //LSql := Format(LSql, [FormatDateTime('yyyy-mm-dd hh:nn:ss', LNow), LastReadTime]);

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);
  dbStmt.BindTextU(1, FormatDateTime('yyyy-mm-dd hh:nn:ss', LNow));
  dbStmt.BindTextU(2, LastReadTime);

  LRowCount := 0;
  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);

  Result.Status := HTTP_SUCCESS;
  if LRowCount = 0 then
  begin
    LJson := '[]';
    Result.Status := HTTP_NOTFOUND;
  end;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.GetItemInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('scm_item');
end;

function TItemService.GetItemSerInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('scm_item_ser');
end;

function TItemService.GetItemGroupInfo: TServiceCustomAnswer;
begin
   Result := GetInfo('scm_item_group');
end;

function TItemService.GetItemUnitInfo: TServiceCustomAnswer;
begin
  Result := GetInfo('scm_unit');
end;

function TItemService.GetItemGroupList(const item_ser: RawUtf8; const exclude_empty_group: Boolean): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  LJson := '';

  if exclude_empty_group then
  begin
    LSql := '''
      SELECT sig.item_ser,sig.grp_code,sig.descr,sig.old_code,sig.active,sig.next_level_exist,sig.discount,
      ifnull(sig.grp_code_par,sig.item_ser) grp_code_par,sig.add_user,sig.add_date,sig.chg_user,sig.chg_date
      FROM scm_item_group sig
      WHERE EXISTS (
          SELECT 1 FROM scm_item si WHERE si.grp_code = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item si ON si.grp_code = sig1.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig2.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item_group sig3 ON sig2.grp_code = sig3.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig3.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item_group sig3 ON sig2.grp_code = sig3.grp_code_par
          INNER JOIN scm_item_group sig4 ON sig3.grp_code = sig4.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig4.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item_group sig3 ON sig2.grp_code = sig3.grp_code_par
          INNER JOIN scm_item_group sig4 ON sig3.grp_code = sig4.grp_code_par
          INNER JOIN scm_item_group sig5 ON sig4.grp_code = sig5.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig5.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      ORDER BY grp_code
    ''';
  end
  else
  begin
    LSql := '''
      SELECT * from scm_item_group
      where item_ser=?
    '''
  end;

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);

  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.GetItemGroupListWithItemSer(const exclude_empty_group: Boolean): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  LJson := '';
  if exclude_empty_group then
  begin
    LSql := '''
      SELECT null item_ser,a.item_ser grp_code,a.descr,null old_code,a.is_active active,'y' next_level_exist,
        0 discount,null grp_code_par,a.add_user,a.add_date,a.chg_user,a.chg_date from scm_item_ser a
      WHERE EXISTS (
          SELECT 1 FROM scm_item g WHERE g.item_ser = a.item_ser
      )
      UNION
      SELECT sig.item_ser,sig.grp_code,sig.descr,sig.old_code,sig.active,sig.next_level_exist,sig.discount,
      ifnull(sig.grp_code_par,sig.item_ser) grp_code_par,sig.add_user,sig.add_date,sig.chg_user,sig.chg_date
      FROM scm_item_group sig
      WHERE EXISTS (
          SELECT 1 FROM scm_item si WHERE si.grp_code = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item si ON si.grp_code = sig1.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig2.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item_group sig3 ON sig2.grp_code = sig3.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig3.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item_group sig3 ON sig2.grp_code = sig3.grp_code_par
          INNER JOIN scm_item_group sig4 ON sig3.grp_code = sig4.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig4.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      OR EXISTS (
          SELECT 1 FROM scm_item_group sig1
          INNER JOIN scm_item_group sig2 ON sig1.grp_code = sig2.grp_code_par
          INNER JOIN scm_item_group sig3 ON sig2.grp_code = sig3.grp_code_par
          INNER JOIN scm_item_group sig4 ON sig3.grp_code = sig4.grp_code_par
          INNER JOIN scm_item_group sig5 ON sig4.grp_code = sig5.grp_code_par
          INNER JOIN scm_item si ON si.grp_code = sig5.grp_code
          WHERE sig1.grp_code_par = sig.grp_code
      )
      ORDER BY grp_code
    ''';
  end
  else
  begin
    LSql := '''
      SELECT * from scm_item_group
    '''
  end;

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);

  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.GetItemList(): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LDBConn: TSqlDBConnection;
begin
  LJson := '';

  LSql := '''
    select scm_item.*,scm_unit.descr unit_descr from scm_item
    inner join scm_unit on (scm_unit.unit_code=scm_item.unit)
    where scm_item.`active`='y'
  ''';

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);
  if {Compact=true}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson);

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.GetItemSerList(): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  LSql := '''
    select * from scm_item_ser
  ''';

  LRowCount := 0;
  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);
  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);

  Result.Status := HTTP_SUCCESS;
  if LRowCount = 0 then
  begin
    LJson := '[]';
    Result.Status := HTTP_NOTFOUND;
  end;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.GetItemUnitList(): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  LSql := '''
    select a.*,b.descr unit_descr from scm_item_units a
    inner join scm_unit b on (b.unit_code=a.unit_code)
  ''';

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);
  LRowCount := 0;
  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);

  Result.Status := HTTP_SUCCESS;
  if LRowCount = 0 then
  begin
    LJson := '[]';
    Result.Status := HTTP_NOTFOUND;
  end;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.GetItemUnitsByCode(item_code: RawUtf8): TServiceCustomAnswer;
var
  dbStmt: ISqlDBStatement;
  LJson: RawUtf8;
  LSql: RawUtf8;
  LRowCount: Int64;
  LDBConn: TSqlDBConnection;
begin
  LSql := '''
    select * from scm_item_units
    where item_code=?
  ''';

  GetConnection(LDBConn);

  dbStmt := LDBConn.NewStatementPrepared(LSql, True);
  dbStmt.Bind([item_code]);

  LRowCount := 0;
  if {Compact=True}False then
    dbStmt.ExecutePreparedAndFetchAllAsJson(False, LJson, @LRowCount)
  else  //False compact json, True standard json
    dbStmt.ExecutePreparedAndFetchAllAsJson(True, LJson, @LRowCount);

  Result.Status := HTTP_SUCCESS;
  if LRowCount = 0 then
  begin
    LJson := '[]';
    Result.Status := HTTP_NOTFOUND;
  end;
  Result.Content := TUtils.AddCommonHeaderToJSon(LJson, Result.Status);
end;

function TItemService.Insert(const item: TItem; const return_inserted_record: Boolean): TServiceCustomAnswer;
var
  LItem: TItem;
  LUpdateCount: Integer;
  LDBConn: TSqlDBConnection;
begin
  LItem := item;

  GetConnection(LDBConn);

  if TTranId.IsTranIdAuto(LDBConn, 'scm_item') then
  begin
    if LItem.item_code <> null then
    begin
      Result.Status := HTTP_BADREQUEST;
      var ErrorJson := TErrorDTO.CreateErrorJson('1' , 'کد کالا بصورت اتوماتیک تولید می شود، کد مشتری باید خالی باشد');
      Result.Content := ErrorJson;
      Exit;
    end;
    LItem.item_code := TTranId.GetTranId<TItem>(LItem, LDBConn, '', 'scm_item', '', 'tran_id');
  end;

  if not TValidation.ValidateModel<TItem>(LItem, LDBConn) then
    Exit;

  Result := TCRUD.InsertRecord<TItem>(LItem, LDBConn, LUpdateCount, return_inserted_record);
  //Result.Content := TUtils.AddCommonHeaderToJSon(Result.Content, True);

{var
  sql: RawUtf8;
  dbConn: TSQLDBConnection;
  Params: TTVarRecDynArray;
begin
  if not TPassakRest(Server).GetConnection(dbConn) then
    raise EDatabaseConnection.Create('خطا در ارتباط با بانک اطلاعاتی');

  sql := TUtils.GenerateInsertSQL<TItem>(item);

  Params := TUtils.GenerateParameter<TItem>(item, False, null);
  try
    var dbStmt := dbConn.Properties.ExecuteNoResult(sql,Params);
  finally
    TUtils.CleanupVarRecArray(Params);
  end;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon('[]', True);}
end;

function TItemService.Delete(const item_code: RawUtf8): TServiceCustomAnswer;
var
  sql: string;
  LDBConn: TSqlDBConnection;
begin
  sql := '''
    delete from scm_item
    where item_code=?
  ''';

  GetConnection(LDBConn);

  var c := LDBConn.Properties.ExecuteNoResult(sql, [item_code]);

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon('[]', Result.Status);
end;

{procedure TItemService.Report1(var ASample: TOrmUserList);
var
  doc: Variant;
  User : TOrmUser;
  cnt: Integer;
begin
  doc := TRestServerDB(Self.Server).DB.ExecuteDocVariant('select * from user');
  cnt := doc._count;

  for var I := 0 to cnt - 1 do
  begin
    User := TOrmUser.Create;

    User.UserId := TDocVariantData(doc).Value[I].UserId;
    User.FName := TDocVariantData(doc).Value[I].FName;
    User.LName := TDocVariantData(doc).Value[I].LName;
    User.Password := TDocVariantData(doc).Value[I].Password;

    ObjArrayAdd(ASample, User);
  end;
end;}


procedure TItemService.testCallBack(Ctxt: TRestServerUriContext);
var
  InBody: RawUTF8;

  doc: Variant;
  cnt: Integer;
begin
  case Ctxt.Method of
   mGET:
    begin
        //Writeln('Error reading Record');
        //Ctxt.Error('Not found', HTTP_NOTFOUND);
        //Writeln('Record read OK');
      //Ctxt.Results([Ctxt['a']+Ctxt['b']]);
      //Ctxt.Results([Ctxt.InputDouble['a']+Ctxt.InputDouble['b']]);

      //doc := Self.DB.ExecuteDocVariant('select * from user limit 10');
      //Ctxt.ReturnsJson(doc);
      Ctxt.ReturnsJson(_ObjFast(['ver', '1']));
      //Ctxt.Returns('ok');

      //Ctxt.Results([UTF8ToString('{"a":1,"b":"2"}')]);
      //Ctxt.ReturnsJson('{"a":1,"b":"2"}');

    end;
  mPOST,
  mPUT:
    begin
      InBody := Ctxt.Call.InBody;
      //Writeln('Record created OK');
      Ctxt.Success(HTTP_CREATED);
      Ctxt.Returns('yes');

      //Writeln('Error creating Record');
      //Ctxt.Error('Bad Request', HTTP_BADREQUEST);
    end;
  mDELETE:
    Ctxt.Error('Forbidden', HTTP_FORBIDDEN);
  end;
end;

function TItemService.Update(const old_item_code: RawUtf8; const item: TItem): TServiceCustomAnswer;
var
  sql: RawUtf8;
  Params: TTVarRecDynArray;
  LDBConn: TSqlDBConnection;
begin
  sql := TUtils.GenerateUpdateSQL<TItem>(item);

  GetConnection(LDBConn);

  Params := TUtils.GenerateParameter<TItem>(item, True, old_item_code);
  try
    var dbStmt := LDBConn.Properties.ExecuteNoResult(sql, Params);
  finally
    TUtils.CleanupVarRecArray(Params);
  end;

  Result.Status := HTTP_SUCCESS;
  Result.Content := TUtils.AddCommonHeaderToJSon('[]', Result.Status);
end;

//initialization
//  TJSONSerializer.RegisterObjArrayForJSON(TypeInfo(TInvoice),TInvoice);

end.
