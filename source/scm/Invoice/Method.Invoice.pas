unit Method.Invoice;

interface

uses
  attributes,

  mormot.rest.server,
  mormot.core.base,
  mormot.rest.core,
  mormot.core.os,
  mormot.core.text;

  procedure testCallBack(Ctxt: TRestServerUriContext);

implementation


procedure testCallBack(Ctxt: TRestServerUriContext);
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
      //Ctxt.ReturnsJson(_ObjFast(['ver', '1']));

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

end.
