unit Model.Information_Schema;

interface

uses
  System.SysUtils,

  mormot.rest.core,
  mormot.core.base,
  mormot.core.os,
  mormot.db.core,
  mormot.orm.core;

type
  TKEY_COLUMN_USAGE = class(TOrm) //information_schema.KEY_COLUMN_USAGE
  private
    FCONSTRAINT_SCHEMA: RawUtf8;
    FCONSTRAINT_NAME: TNullableUtf8Text;
    FTABLE_SCHEMA: TNullableUtf8Text;
    FTABLE_NAME: TNullableUtf8Text;
    FCOLUMN_NAME: TNullableUtf8Text;
    FORDINAL_POSITION: TNullableInteger;
    FPOSITION_IN_UNIQUE_CONSTRAINT: TNullableInteger;
    FREFERENCED_TABLE_SCHEMA: TNullableUtf8Text;
    FREFERENCED_TABLE_NAME: TNullableUtf8Text;
    FREFERENCED_COLUMN_NAME: TNullableUtf8Text;
  public
  published
    property CONSTRAINT_SCHEMA: RawUtf8 index 10 read FCONSTRAINT_SCHEMA write FCONSTRAINT_SCHEMA;
    property CONSTRAINT_NAME: TNullableUtf8Text read FCONSTRAINT_NAME write FCONSTRAINT_NAME;
    property TABLE_SCHEMA: TNullableUtf8Text read FTABLE_SCHEMA write FTABLE_SCHEMA;
    property TABLE_NAME: TNullableUtf8Text read FTABLE_NAME write FTABLE_NAME;
    property COLUMN_NAME: TNullableUtf8Text read FCOLUMN_NAME write FCOLUMN_NAME;
    property ORDINAL_POSITION: TNullableInteger read FORDINAL_POSITION write FORDINAL_POSITION;
    property POSITION_IN_UNIQUE_CONSTRAINT: TNullableInteger read FPOSITION_IN_UNIQUE_CONSTRAINT write FPOSITION_IN_UNIQUE_CONSTRAINT;
    property REFERENCED_TABLE_SCHEMA: TNullableUtf8Text read FREFERENCED_TABLE_SCHEMA write FREFERENCED_TABLE_SCHEMA;
    property REFERENCED_TABLE_NAME: TNullableUtf8Text read FREFERENCED_TABLE_NAME write FREFERENCED_TABLE_NAME;
    property REFERENCED_COLUMN_NAME: TNullableUtf8Text read FREFERENCED_COLUMN_NAME write FREFERENCED_COLUMN_NAME;
  end;

  TKEY_COLUMN_USAGEClass = class of TKEY_COLUMN_USAGE;

type
  TREFERENTIAL_CONSTRAINTS = class(TOrm) //information_schema.REFERENTIAL_CONSTRAINTS
  private
    FCONSTRAINT_SCHEMA: TNullableUtf8Text;
    FCONSTRAINT_NAME: TNullableUtf8Text;
    FUNIQUE_CONSTRAINT_SCHEMA: TNullableUtf8Text;
    FUNIQUE_CONSTRAINT_NAME: TNullableUtf8Text;
    FUPDATE_RULE: TNullableUtf8Text;
    FDELETE_RULE: TNullableUtf8Text;
    FTABLE_NAME: TNullableUtf8Text;
    FREFERENCED_TABLE_NAME: TNullableUtf8Text;
  public
  published
    property CONSTRAINT_SCHEMA: TNullableUtf8Text read FCONSTRAINT_SCHEMA write FCONSTRAINT_SCHEMA;
    property CONSTRAINT_NAME: TNullableUtf8Text read FCONSTRAINT_NAME write FCONSTRAINT_NAME;
    property UNIQUE_CONSTRAINT_SCHEMA: TNullableUtf8Text read FUNIQUE_CONSTRAINT_SCHEMA write FUNIQUE_CONSTRAINT_SCHEMA;
    property UNIQUE_CONSTRAINT_NAME: TNullableUtf8Text read FUNIQUE_CONSTRAINT_NAME write FUNIQUE_CONSTRAINT_NAME;
    property UPDATE_RULE: TNullableUtf8Text read FUPDATE_RULE write FUPDATE_RULE;
    property DELETE_RULE: TNullableUtf8Text read FDELETE_RULE write FDELETE_RULE;
    property TABLE_NAME: TNullableUtf8Text read FTABLE_NAME write FTABLE_NAME;
    property REFERENCED_TABLE_NAME: TNullableUtf8Text read FREFERENCED_TABLE_NAME write FREFERENCED_TABLE_NAME;
  end;

  TREFERENTIAL_CONSTRAINTSClass = class of TREFERENTIAL_CONSTRAINTS;

type
  TTABLES = class(TOrm) //information_schema.tables
  private
    FTABLE_SCHEMA: TNullableUtf8Text;
    FTABLE_NAME: TNullableUtf8Text;
    FTABLE_TYPE: TNullableUtf8Text;
    FENGINE: TNullableUtf8Text;
    FROW_FORMAT: TNullableUtf8Text;
    FTABLE_ROWS: TNullableInteger;
    FAVG_ROW_LENGTH: TNullableInteger;
    FDATA_LENGTH: TNullableInteger;
    FMAX_DATA_LENGTH: TNullableInteger;
    FINDEX_LENGTH: TNullableInteger;
    FDATA_FREE: TNullableInteger;
    FAUTO_INCREMENT: TNullableInteger;
    FCREATE_TIME: TNullableUtf8Text;
    FUPDATE_TIME: TNullableUtf8Text;
    FCHECK_TIME: TNullableUtf8Text;
    FTABLE_COLLATION: TNullableUtf8Text;
    FCHECKSUM: TNullableUtf8Text;
    FCREATE_OPTIONS: TNullableUtf8Text;
    FTABLE_COMMENT: TNullableUtf8Text;
  public
  published
    property TABLE_SCHEMA: TNullableUtf8Text read FTABLE_SCHEMA write FTABLE_SCHEMA;
    property TABLE_NAME: TNullableUtf8Text read FTABLE_NAME write FTABLE_NAME;
    property TABLE_TYPE: TNullableUtf8Text read FTABLE_TYPE write FTABLE_TYPE;
    property ENGINE: TNullableUtf8Text read FENGINE write FENGINE;
    property ROW_FORMAT: TNullableUtf8Text read FROW_FORMAT write FROW_FORMAT;
    property TABLE_ROWS: TNullableInteger read FTABLE_ROWS write FTABLE_ROWS;
    property AVG_ROW_LENGTH: TNullableInteger read FAVG_ROW_LENGTH write FAVG_ROW_LENGTH;
    property DATA_LENGTH: TNullableInteger read FDATA_LENGTH write FDATA_LENGTH;
    property MAX_DATA_LENGTH: TNullableInteger read FMAX_DATA_LENGTH write FMAX_DATA_LENGTH;
    property INDEX_LENGTH: TNullableInteger read FINDEX_LENGTH write FINDEX_LENGTH;
    property DATA_FREE: TNullableInteger read FDATA_FREE write FDATA_FREE;
    property AUTO_INCREMENT: TNullableInteger read FAUTO_INCREMENT write FAUTO_INCREMENT;
    property CREATE_TIME: TNullableUtf8Text read FCREATE_TIME write FCREATE_TIME;
    property UPDATE_TIME: TNullableUtf8Text read FUPDATE_TIME write FUPDATE_TIME;
    property CHECK_TIME: TNullableUtf8Text read FCHECK_TIME write FCHECK_TIME;
    property TABLE_COLLATION: TNullableUtf8Text read FTABLE_COLLATION write FTABLE_COLLATION;
    property CHECKSUM: TNullableUtf8Text read FCHECKSUM write FCHECKSUM;
    property CREATE_OPTIONS: TNullableUtf8Text read FCREATE_OPTIONS write FCREATE_OPTIONS;
    property TABLE_COMMENT: TNullableUtf8Text read FTABLE_COMMENT write FTABLE_COMMENT;
  end;

  TTABLESClass = class of TTABLES;

type
  TCOLUMNS = class(TOrm) //information_schema.columns
  private
    FTABLE_SCHEMA: TNullableUtf8Text;
    FTABLE_NAME: TNullableUtf8Text;
    FCOLUMN_NAME: TNullableUtf8Text;
    FORDINAL_POSITION: TNullableInteger;
    FCOLUMN_DEFAULT: TNullableUtf8Text;
    FIS_NULLABLE: TNullableUtf8Text;
    FDATA_TYPE: TNullableUtf8Text;
    FCHARACTER_MAXIMUM_LENGTH: TNullableInteger;
    FCHARACTER_OCTET_LENGTH: TNullableInteger;
    FNUMERIC_PRECISION: TNullableInteger;
    FNUMERIC_SCALE: TNullableInteger;
    FDATETIME_PRECISION: TNullableInteger;
    FCHARACTER_SET_NAME: TNullableUtf8Text;
    FCOLLATION_NAME: TNullableUtf8Text;
    FCOLUMN_TYPE: TNullableUtf8Text;
    FCOLUMN_KEY: TNullableUtf8Text;
    FEXTRA: TNullableUtf8Text;
    FPRIVILEGES: TNullableUtf8Text;
    FCOLUMN_COMMENT: TNullableUtf8Text;
    FGENERATION_EXPRESSION: TNullableUtf8Text;
    FSRS_ID: TNullableInteger;
  public
  published
    property TABLE_SCHEMA: TNullableUtf8Text read FTABLE_SCHEMA write FTABLE_SCHEMA;
    property TABLE_NAME: TNullableUtf8Text read FTABLE_NAME write FTABLE_NAME;
    property COLUMN_NAME: TNullableUtf8Text read FCOLUMN_NAME write FCOLUMN_NAME;
    property ORDINAL_POSITION: TNullableInteger read FORDINAL_POSITION write FORDINAL_POSITION;
    property COLUMN_DEFAULT: TNullableUtf8Text read FCOLUMN_DEFAULT write FCOLUMN_DEFAULT;
    property IS_NULLABLE: TNullableUtf8Text read FIS_NULLABLE write FIS_NULLABLE;
    property DATA_TYPE: TNullableUtf8Text read FDATA_TYPE write FDATA_TYPE;
    property CHARACTER_MAXIMUM_LENGTH: TNullableInteger read FCHARACTER_MAXIMUM_LENGTH write FCHARACTER_MAXIMUM_LENGTH;
    property CHARACTER_OCTET_LENGTH: TNullableInteger read FCHARACTER_OCTET_LENGTH write FCHARACTER_OCTET_LENGTH;
    property NUMERIC_PRECISION: TNullableInteger read FNUMERIC_PRECISION write FNUMERIC_PRECISION;
    property NUMERIC_SCALE: TNullableInteger read FNUMERIC_SCALE write FNUMERIC_SCALE;
    property DATETIME_PRECISION: TNullableInteger read FDATETIME_PRECISION write FDATETIME_PRECISION;
    property CHARACTER_SET_NAME: TNullableUtf8Text read FCHARACTER_SET_NAME write FCHARACTER_SET_NAME;
    property COLLATION_NAME: TNullableUtf8Text read FCOLLATION_NAME write FCOLLATION_NAME;
    property COLUMN_TYPE: TNullableUtf8Text read FCOLUMN_TYPE write FCOLUMN_TYPE;
    property COLUMN_KEY: TNullableUtf8Text read FCOLUMN_KEY write FCOLUMN_KEY;
    property EXTRA: TNullableUtf8Text read FEXTRA write FEXTRA;
    property PRIVILEGES: TNullableUtf8Text read FPRIVILEGES write FPRIVILEGES;
    property COLUMN_COMMENT: TNullableUtf8Text read FCOLUMN_COMMENT write FCOLUMN_COMMENT;
    property GENERATION_EXPRESSION: TNullableUtf8Text read FGENERATION_EXPRESSION write FGENERATION_EXPRESSION;
    property SRS_ID: TNullableInteger read FSRS_ID write FSRS_ID;
  end;

  TCOLUMNSClass = class of TCOLUMNS;

  Tdata_dic = class(TOrm)
  private
    ftable_name: TNullableUtf8Text;
    ffield_name: TNullableUtf8Text;
    fcaption: TNullableUtf8Text;
    fmin_size: TNullableInteger;
    ffield_order: TNullableInteger;
    ffield_type: TNullableUtf8Text;
    fpopup_form: TNullableUtf8Text;
    fpopup_field: TNullableUtf8Text;
    fcheck_values: TNullableUtf8Text;
    fcombo_values: TNullableUtf8Text;
    fauto_inc: TNullableUtf8Text;
    fenabled: TNullableUtf8Text;
    fonly_select: TNullableUtf8Text;
    fbest_fit: TNullableUtf8Text;
    fgrid_sum: TNullableUtf8Text;
    frequired: TNullableUtf8Text;
    fwidth: TNullableInteger;
    fadd_date: TNullableUtf8Text;
    fvisible: TNullableUtf8Text;
    fin_table: TNullableUtf8Text;
    fvisible_pos: TNullableUtf8Text;
    funique1: TNullableUtf8Text;
    fpage_number: TNullableInteger;
    fdefault_value: TNullableUtf8Text;
  public
    procedure test1();
  published
    procedure test();

    property table_name: TNullableUtf8Text read ftable_name write ftable_name;
    property field_name: TNullableUtf8Text read ffield_name write ffield_name;
    property caption: TNullableUtf8Text read fcaption write fcaption;
    property min_size: TNullableInteger read fmin_size write fmin_size;
    property field_order: TNullableInteger read ffield_order write ffield_order;
    property field_type: TNullableUtf8Text read ffield_type write ffield_type;
    property popup_form: TNullableUtf8Text read fpopup_form write fpopup_form;
    property popup_field: TNullableUtf8Text read fpopup_field write fpopup_field;
    property check_values: TNullableUtf8Text read fcheck_values write fcheck_values;
    property combo_values: TNullableUtf8Text read fcombo_values write fcombo_values;
    property auto_inc: TNullableUtf8Text read fauto_inc write fauto_inc;
    property enabled: TNullableUtf8Text read fenabled write fenabled;
    property only_select: TNullableUtf8Text read fonly_select write fonly_select;
    property best_fit: TNullableUtf8Text read fbest_fit write fbest_fit;
    property grid_sum: TNullableUtf8Text read fgrid_sum write fgrid_sum;
    property required: TNullableUtf8Text read frequired write frequired;
    property width: TNullableInteger read fwidth write fwidth;
    property add_date: TNullableUtf8Text read fadd_date write fadd_date;
    property visible: TNullableUtf8Text read fvisible write fvisible;
    property in_table: TNullableUtf8Text read fin_table write fin_table;
    property visible_pos: TNullableUtf8Text read fvisible_pos write fvisible_pos;
    property unique1: TNullableUtf8Text read funique1 write funique1;
    property page_number: TNullableInteger read fpage_number write fpage_number;
    property default_value: TNullableUtf8Text read fdefault_value write fdefault_value;
  end;

  Tdata_dicClass = class of Tdata_dic;

implementation

{ Tdata_dic }

procedure Tdata_dic.test;
begin

end;

procedure Tdata_dic.test1;
begin

end;

end.
