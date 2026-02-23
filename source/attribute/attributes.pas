unit attributes;

interface

uses
  System.SysUtils,
  System.Rtti;

type
  TableNameAttribute = class(TCustomAttribute)
  private
    FTableName: string;
  public
    constructor Create(const ATableName: string);
    property TableName: string read FTableName;
  end;

  PrimaryKeyAttribute = class(TCustomAttribute)
  private
  public
  end;

  ExcludeFromSQLAttribute = class(TCustomAttribute)
  private
  public
  end;

  IsJalaliDateAttribute = class(TCustomAttribute)
  private
  public
  end;

  AutoFillDateJalaliAttribute = class(TCustomAttribute)
  private
  public
  end;

  MaxAttribute = class(TCustomAttribute)
  private
    FMax: Integer;
  public
    constructor Create(const AMax: Integer);
    property Max: Integer read FMax;
  end;

  MinAttribute = class(TCustomAttribute)
  private
    FMin: Integer;
  public
    constructor Create(const AMin: Integer);
    property Min: Integer read FMin;
  end;

  LengthAttribute = class(TCustomAttribute)
  private
    FLen: Integer;
  public
    constructor Create(const ALength: Integer);
    property Length: Integer read FLen;
  end;

  CodeGenAttribute = class(TCustomAttribute)
  private
    FRefName: string;
  public
    constructor Create(const ARefName: string);
    property RefName: string read FRefName;
  end;

  DefaultAttribute = class(TCustomAttribute)
  private
    FValue: TValue;
  public
    constructor Create(const AValue: Integer); overload;
    constructor Create(const AValue: string); overload;
    property Value: TValue read FValue;
  end;

  ForeignKeyAttribute = class(TCustomAttribute)
  private
    FParentTable: string;
    FFieldNames: TArray<string>;
    FFieldNamesParent: TArray<string>;
    FFieldNamesCsv: string; //comma delimited field names
    FFieldNamesParentCsv: string;//comma delimited parent field names
    FUpdateRule: string; //cascade-restrict,...
    FDeleteRule: string;
  public
    constructor Create(const AFieldNames, AParentTable, AFieldNamesParent, AUpdateRule, ADeleteRule: string);

    property FieldNames: TArray<string> read FFieldNames;
    property FieldNamesParent: TArray<string> read FFieldNamesParent;
    property ParentTable: string read FParentTable;
    property FieldNamesCsv: string read FFieldNamesCsv;
    property FieldNamesParentCsv: string read FFieldNamesParentCsv;
    property UpdateRule: string read FUpdateRule;
    property DeleteRule: string read FDeleteRule;
  end;

  EnumFieldAttribute = class(TCustomAttribute)
  private
    FEnumValues: TArray<string>;
  public
    constructor Create(const AEnumValues: string);
    property EnumValues: TArray<string> read FEnumValues;
  end;

implementation

constructor TableNameAttribute.Create(const ATableName: string);
begin
  FTableName := ATableName;
end;

constructor MaxAttribute.Create(const AMax: Integer);
begin
  FMax := AMax;
end;

constructor MinAttribute.Create(const AMin: Integer);
begin
  FMin := AMin;
end;

constructor CodeGenAttribute.Create(const ARefName: string);
begin
  FRefName := ARefName;
end;

constructor DefaultAttribute.Create(const AValue: Integer);
begin
  FValue := AValue;
end;

constructor DefaultAttribute.Create(const AValue: string);
begin
  FValue := AValue;
end;

constructor LengthAttribute.Create(const ALength: Integer);
begin
  FLen := ALength;
end;

constructor ForeignKeyAttribute.Create(const AFieldNames, AParentTable, AFieldNamesParent, AUpdateRule, ADeleteRule: string);
begin
  inherited Create;
  FFieldNames := AFieldNames.Split([',']);
  FParentTable := AParentTable;
  FFieldNamesParent := AFieldNamesParent.Split([',']);
  FFieldNamesCsv := AFieldNamesParent;
  FFieldNamesParentCsv := AFieldNamesParent;
  FUpdateRule := AUpdateRule;
  FDeleteRule := ADeleteRule;
end;

constructor EnumFieldAttribute.Create(const AEnumValues: string);
begin
  inherited Create;
  FEnumValues := AEnumValues.Split([',']);
end;

end.
