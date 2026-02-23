unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Data.DB, MemDS, DBAccess, Uni,
  cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters, cxStyles, cxCustomData, cxFilter, cxData,
  cxDataStorage, cxEdit, cxNavigator, dxDateRanges, dxScrollbarAnnotations, cxDBData, cxGridLevel, cxClasses,
  cxGridCustomView, cxGridCustomTableView, cxGridTableView, cxGridDBTableView, cxGrid, UniProvider,
  MySQLUniProvider, dxBarBuiltInMenu, cxPC, cxContainer, cxTextEdit, cxMemo;

type
  TfrmMain = class(TForm)
    PageControl1: TcxPageControl;
    cxTabSheet2: TcxTabSheet;
    Panel1: TPanel;
    Button1: TButton;
    UniQuery1: TUniQuery;
    UniConnection1: TUniConnection;
    DataSource1: TDataSource;
    cxGrid1DBTableView1: TcxGridDBTableView;
    cxGrid1Level1: TcxGridLevel;
    cxGrid1: TcxGrid;
    cxGrid1DBTableView1TABLE_CATALOG: TcxGridDBColumn;
    cxGrid1DBTableView1TABLE_SCHEMA: TcxGridDBColumn;
    cxGrid1DBTableView1TABLE_NAME: TcxGridDBColumn;
    cxGrid1DBTableView1COLUMN_NAME: TcxGridDBColumn;
    cxGrid1DBTableView1ORDINAL_POSITION: TcxGridDBColumn;
    cxGrid1DBTableView1COLUMN_DEFAULT: TcxGridDBColumn;
    cxGrid1DBTableView1IS_NULLABLE: TcxGridDBColumn;
    cxGrid1DBTableView1DATA_TYPE: TcxGridDBColumn;
    cxGrid1DBTableView1CHARACTER_MAXIMUM_LENGTH: TcxGridDBColumn;
    cxGrid1DBTableView1CHARACTER_OCTET_LENGTH: TcxGridDBColumn;
    cxGrid1DBTableView1NUMERIC_PRECISION: TcxGridDBColumn;
    cxGrid1DBTableView1NUMERIC_SCALE: TcxGridDBColumn;
    cxGrid1DBTableView1DATETIME_PRECISION: TcxGridDBColumn;
    cxGrid1DBTableView1CHARACTER_SET_NAME: TcxGridDBColumn;
    cxGrid1DBTableView1COLLATION_NAME: TcxGridDBColumn;
    cxGrid1DBTableView1COLUMN_TYPE: TcxGridDBColumn;
    cxGrid1DBTableView1COLUMN_KEY: TcxGridDBColumn;
    cxGrid1DBTableView1EXTRA: TcxGridDBColumn;
    cxGrid1DBTableView1PRIVILEGES: TcxGridDBColumn;
    cxGrid1DBTableView1COLUMN_COMMENT: TcxGridDBColumn;
    MySQLUniProvider1: TMySQLUniProvider;
    cxTabSheet1: TcxTabSheet;
    cxGrid2: TcxGrid;
    cxGridDBTableView1: TcxGridDBTableView;
    cxGridDBColumn1: TcxGridDBColumn;
    cxGridDBColumn2: TcxGridDBColumn;
    cxGridDBColumn3: TcxGridDBColumn;
    cxGridDBColumn4: TcxGridDBColumn;
    cxGridDBColumn5: TcxGridDBColumn;
    cxGridDBColumn6: TcxGridDBColumn;
    cxGridDBColumn7: TcxGridDBColumn;
    cxGridDBColumn8: TcxGridDBColumn;
    cxGridDBColumn9: TcxGridDBColumn;
    cxGridDBColumn10: TcxGridDBColumn;
    cxGridDBColumn11: TcxGridDBColumn;
    cxGridDBColumn12: TcxGridDBColumn;
    cxGridDBColumn13: TcxGridDBColumn;
    cxGridDBColumn14: TcxGridDBColumn;
    cxGridDBColumn15: TcxGridDBColumn;
    cxGridDBColumn16: TcxGridDBColumn;
    cxGridDBColumn17: TcxGridDBColumn;
    cxGridDBColumn18: TcxGridDBColumn;
    cxGridDBColumn19: TcxGridDBColumn;
    cxGridDBColumn20: TcxGridDBColumn;
    cxGridLevel1: TcxGridLevel;
    Button2: TButton;
    cxTabSheet3: TcxTabSheet;
    cxGrid3: TcxGrid;
    cxGridDBTableView2: TcxGridDBTableView;
    cxGridLevel2: TcxGridLevel;
    Button3: TButton;
    cxGridDBTableView2TABLE_CATALOG: TcxGridDBColumn;
    cxGridDBTableView2TABLE_SCHEMA: TcxGridDBColumn;
    cxGridDBTableView2TABLE_NAME: TcxGridDBColumn;
    cxGridDBTableView2TABLE_TYPE: TcxGridDBColumn;
    cxGridDBTableView2ENGINE: TcxGridDBColumn;
    cxGridDBTableView2VERSION: TcxGridDBColumn;
    cxGridDBTableView2ROW_FORMAT: TcxGridDBColumn;
    cxGridDBTableView2TABLE_ROWS: TcxGridDBColumn;
    cxGridDBTableView2AVG_ROW_LENGTH: TcxGridDBColumn;
    cxGridDBTableView2DATA_LENGTH: TcxGridDBColumn;
    cxGridDBTableView2MAX_DATA_LENGTH: TcxGridDBColumn;
    cxGridDBTableView2INDEX_LENGTH: TcxGridDBColumn;
    cxGridDBTableView2DATA_FREE: TcxGridDBColumn;
    cxGridDBTableView2AUTO_INCREMENT: TcxGridDBColumn;
    cxGridDBTableView2CREATE_TIME: TcxGridDBColumn;
    cxGridDBTableView2UPDATE_TIME: TcxGridDBColumn;
    cxGridDBTableView2CHECK_TIME: TcxGridDBColumn;
    cxGridDBTableView2TABLE_COLLATION: TcxGridDBColumn;
    cxGridDBTableView2CHECKSUM: TcxGridDBColumn;
    cxGridDBTableView2CREATE_OPTIONS: TcxGridDBColumn;
    cxGridDBTableView2TABLE_COMMENT: TcxGridDBColumn;
    cxTabSheet4: TcxTabSheet;
    Button4: TButton;
    cxMemo1: TcxMemo;
    Button5: TButton;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
  private
    function GenerateIdSql: string;
  public
  end;

var
  frmMain: TfrmMain;

const
  ExcludedTables = '''sql_log'',''log'',''menu'',''fin_nesbat'',''udf_data'',''user_request'',''zzz_tarkib'','+
    '''toolbar_image'',''passak_accounts'',''user_report'',''phone_book'',''tax_invoice_errors'',' +
    '''tax_key_history'',''mymfavorites'',''organization'',''pos_invoice_shortcut'',''fin_payrec_amt'',' +
    '''fin_payrec_det'',''mfg_item_process'',''fin_sundry_account'',''py_leave'',''scm_sub_contractor_det'',' +
    '''fin_invoice_sended'',''fin_item_account'',''fin_item_accounts'',''pos_transaction'',''fin_currency_iso'',' +
    '''fin_gl_descr'',''py_karkard_file_cols'',''py_karkard_read_det'',''scm_item_tax'',''sms_messages'',' +
    '''user_report_det'',''wsattachment'',''wsconfig'',''wstaskinstance'',''wsworkflowdefinition'',' +
    '''wsworkflowinstance'',''shr_transactions'',''user_item_right'',''fin_asset_total_price'',''py_guarantor'',' +
    '''scm_service_attrib_defination'',''fin_asset_depr_adj'',''fin_asset_transfer'',''py_karkard_read_hdr'','+
    '''py_vam_cashpay'',''py_seporde_cashpay'',''py_house_tax'',''base64_data'',''data_dic'',''popup'',' +
    '''db_tables'',''db_sync'',''fin_asset_law_grp'',''fin_asset_law_grp_det'',''forms'',''zzz_tmp_1'',' +
    '''zzz_tmp_2'',''zzz_tmp_3'',''zzz_tmp_4'',''wstasklog'',''view02'',''vw_item_sizez'',''user_request_det'',' +
    '''tax_invoice_fields'',''sundry_all_bs'',''sundry_all'',''tax_invoice_fields_setting'',' +
    '''shr_tarkib_headings'',''shr_tarkib_headings_agent'',''shr_tarkib_headings_percent'',' +
    '''shr_tarkib_headings_qty'',''settings'',''scripts'',''poem'',''new_view1'',''modules'',''parameter'',' +
    '''invalid_foreign_keys'',''ini_files'',''grid_customization_web'',''grid_customization'',' +
    '''grid_cell_hyperlink'',''get_inventory'',''udf_master'',''tran_setup'',''tran_setup_begin'',' +
    '''cost_center'',''fin_accounts'',''fin_asset_cost'',''fin_bank_cheque'',''fin_bank_cheque_det'',' +
    '''fin_invoice_det'',''scm_invtrace'',''scm_invtrace_det'',''scm_prange'',''scm_pshipment''';

implementation

{$R *.dfm}


procedure TfrmMain.FormCreate(Sender: TObject);
begin
  PageControl1.HideTabs := True;
end;

procedure TfrmMain.Button1Click(Sender: TObject);
begin
  cxGridDBTableView1.DataController.DataSource := nil;
  cxGrid1DBTableView1.DataController.DataSource := nil;
  cxGridDBTableView2.DataController.DataSource := nil;
  with UniQuery1 do
  begin
    Close;
    SQL.Clear;
    SQL.Add('select * from information_schema.columns a');
    SQL.Add('where table_schema=''passak_utf''');
    SQL.Add('and a.extra=''auto_increment''');
    Open;
  end;
  cxGrid1DBTableView1.DataController.DataSource := DataSource1;
  PageControl1.ActivePageIndex := 1;
end;

procedure TfrmMain.Button2Click(Sender: TObject);
begin
  cxGridDBTableView1.DataController.DataSource := nil;
  cxGrid1DBTableView1.DataController.DataSource := nil;
  cxGridDBTableView2.DataController.DataSource := nil;
  with UniQuery1 do
  begin
    Close;
    SQL.Clear;
    SQL.Add('select * from information_schema.columns a');
    SQL.Add('where table_schema=''passak_utf''');
    Open;
  end;
  cxGridDBTableView1.DataController.DataSource := DataSource1;
  PageControl1.ActivePageIndex := 0;
end;

procedure TfrmMain.Button3Click(Sender: TObject);
begin
  cxGridDBTableView1.DataController.DataSource := nil;
  cxGrid1DBTableView1.DataController.DataSource := nil;
  cxGridDBTableView2.DataController.DataSource := nil;
  with UniQuery1 do
  begin
    Close;
    SQL.Clear;
    SQL.Add('select * from information_schema.tables a');
    SQL.Add('where table_schema=''passak_utf''');
    SQL.Add('and TABLE_TYPE=''BASE TABLE''');
    Open;
  end;
  cxGridDBTableView2.DataController.DataSource := DataSource1;
  PageControl1.ActivePageIndex := 2;
end;

procedure TfrmMain.Button4Click(Sender: TObject);
begin
  cxMemo1.Lines.Text := GenerateIdSql;
  PageControl1.ActivePageIndex := 3;
end;

function TfrmMain.GenerateIdSql: string;
var
  LSql: string;
const
  LineEnd = #13#10;
begin
  LSql := 'select group_concat(concat(''ALTER TABLE `'',a.table_name,''` ADD COLUMN `id` BIGINT(20) DEFAULT NULL';
  LSql := LSql + ' AUTO_INCREMENT UNIQUE FIRST'') separator '';\r\n'') idsql';
  LSql := LSql + LineEnd + 'from information_schema.tables a';
  LSql := LSql + LineEnd + 'where table_schema=''passak_utf''';
  LSql := LSql + LineEnd + 'and a.table_name not in (' + ExcludedTables + ')';
  LSql := LSql + LineEnd + 'and a.table_name not in (';
  LSql := LSql + LineEnd + 'select a.table_name from information_schema.columns a';
  LSql := LSql + LineEnd + 'where table_schema=''passak_utf''';
  LSql := LSql + LineEnd + 'and a.extra=''auto_increment'')';

  with UniQuery1 do
  begin
    Close;
    SQL.Clear;
    SQL.Add(LSql);
    Open;
    Result := FieldByName('idsql').AsString;
    Close;
  end;
end;

end.
