unit model.creator;

interface

{$I mormot.defines.inc}
uses
  mormot.core.base,
  mormot.orm.base,
  mormot.orm.core,
  mormot.rest.core,
  mormot.orm.storage,

  Passak.Consts,
  Model.AuthUser,
  Model.Information_Schema;

  function CreatePassakModel: TOrmModel;

implementation

uses
  Model.Customer;

function CreatePassakModel: TOrmModel;
begin
  //Result := TOrmModel.Create([TJwtAuthUser,TAuthGroup], HttpRoot);
  Result := TOrmModel.Create([], HttpRoot);

  Result.AddTable(TjwtAuthUser);
  Result.AddTable(TAuthGroup);
  Result.AddTable(TKEY_COLUMN_USAGE);
  Result.AddTable(TREFERENTIAL_CONSTRAINTS);
  Result.AddTable(TTABLES);
  Result.AddTable(TCOLUMNS);
  Result.AddTable(Tdata_dic);

  //Result := TOrmModel.Create([], HttpRoot);
  //Result := TOrmModel.Create([TInvoice], HttpRoot);
end;

end.
