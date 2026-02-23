unit intf.Items;

interface

uses
  Model.Items,
  intf.info,

  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.db.sql,
  mormot.core.interfaces;

type
  IItemService = interface(IInvokable)
    ['{399A04E9-32B8-4951-AB3A-EA09F718BF51}']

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
  end;

implementation

initialization
  TInterfaceFactory.RegisterInterfaces([TypeInfo(IItemService)]);

end.
