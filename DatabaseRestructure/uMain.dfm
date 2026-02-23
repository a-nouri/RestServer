object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'frmMain'
  ClientHeight = 651
  ClientWidth = 1121
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  WindowState = wsMaximized
  OnCreate = FormCreate
  TextHeight = 15
  object PageControl1: TcxPageControl
    Left = 0
    Top = 81
    Width = 1121
    Height = 570
    Align = alClient
    BiDiMode = bdRightToLeft
    ParentBiDiMode = False
    TabOrder = 0
    Properties.ActivePage = cxTabSheet4
    Properties.CustomButtons.Buttons = <>
    ClientRectBottom = 566
    ClientRectLeft = 4
    ClientRectRight = 1117
    ClientRectTop = 26
    object cxTabSheet1: TcxTabSheet
      Caption = #1607#1605#1607' '#1601#1740#1604#1583#1607#1575
      ImageIndex = 0
      object cxGrid2: TcxGrid
        Left = 0
        Top = 0
        Width = 1113
        Height = 540
        Align = alClient
        TabOrder = 0
        object cxGridDBTableView1: TcxGridDBTableView
          Navigator.Buttons.CustomButtons = <>
          FindPanel.DisplayMode = fpdmAlways
          FindPanel.Location = fplGroupByBox
          ScrollbarAnnotations.CustomAnnotations = <>
          DataController.DataSource = DataSource1
          DataController.Summary.DefaultGroupSummaryItems = <>
          DataController.Summary.FooterSummaryItems = <
            item
              Kind = skCount
              Column = cxGridDBColumn3
            end>
          DataController.Summary.SummaryGroups = <>
          OptionsCustomize.ColumnsQuickCustomization = True
          OptionsView.Footer = True
          object cxGridDBColumn1: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_CATALOG'
            DataBinding.IsNullValueType = True
            Width = 97
          end
          object cxGridDBColumn2: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_SCHEMA'
            DataBinding.IsNullValueType = True
            Width = 104
          end
          object cxGridDBColumn3: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_NAME'
            DataBinding.IsNullValueType = True
            Width = 161
          end
          object cxGridDBColumn4: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_NAME'
            DataBinding.IsNullValueType = True
            Width = 108
          end
          object cxGridDBColumn5: TcxGridDBColumn
            DataBinding.FieldName = 'ORDINAL_POSITION'
            DataBinding.IsNullValueType = True
            Width = 113
          end
          object cxGridDBColumn6: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_DEFAULT'
            DataBinding.IsNullValueType = True
            Width = 110
          end
          object cxGridDBColumn7: TcxGridDBColumn
            DataBinding.FieldName = 'IS_NULLABLE'
            DataBinding.IsNullValueType = True
            Width = 76
          end
          object cxGridDBColumn8: TcxGridDBColumn
            DataBinding.FieldName = 'DATA_TYPE'
            DataBinding.IsNullValueType = True
            Width = 79
          end
          object cxGridDBColumn9: TcxGridDBColumn
            DataBinding.FieldName = 'CHARACTER_MAXIMUM_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 186
          end
          object cxGridDBColumn10: TcxGridDBColumn
            DataBinding.FieldName = 'CHARACTER_OCTET_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 162
          end
          object cxGridDBColumn11: TcxGridDBColumn
            DataBinding.FieldName = 'NUMERIC_PRECISION'
            DataBinding.IsNullValueType = True
            Width = 133
          end
          object cxGridDBColumn12: TcxGridDBColumn
            DataBinding.FieldName = 'NUMERIC_SCALE'
            DataBinding.IsNullValueType = True
            Width = 97
          end
          object cxGridDBColumn13: TcxGridDBColumn
            DataBinding.FieldName = 'DATETIME_PRECISION'
            DataBinding.IsNullValueType = True
            Width = 123
          end
          object cxGridDBColumn14: TcxGridDBColumn
            DataBinding.FieldName = 'CHARACTER_SET_NAME'
            DataBinding.IsNullValueType = True
            Width = 135
          end
          object cxGridDBColumn15: TcxGridDBColumn
            DataBinding.FieldName = 'COLLATION_NAME'
            DataBinding.IsNullValueType = True
            Width = 109
          end
          object cxGridDBColumn16: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_TYPE'
            DataBinding.IsNullValueType = True
            Width = 108
          end
          object cxGridDBColumn17: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_KEY'
            DataBinding.IsNullValueType = True
            Width = 82
          end
          object cxGridDBColumn18: TcxGridDBColumn
            DataBinding.FieldName = 'EXTRA'
            DataBinding.IsNullValueType = True
            Width = 89
          end
          object cxGridDBColumn19: TcxGridDBColumn
            DataBinding.FieldName = 'PRIVILEGES'
            DataBinding.IsNullValueType = True
            Width = 165
          end
          object cxGridDBColumn20: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_COMMENT'
            DataBinding.IsNullValueType = True
            Width = 122
          end
        end
        object cxGridLevel1: TcxGridLevel
          GridView = cxGridDBTableView1
        end
      end
    end
    object cxTabSheet2: TcxTabSheet
      Caption = #1580#1583#1575#1608#1604' '#1576#1575' autoinc'
      object cxGrid1: TcxGrid
        Left = 0
        Top = 0
        Width = 1113
        Height = 540
        Align = alClient
        TabOrder = 0
        object cxGrid1DBTableView1: TcxGridDBTableView
          Navigator.Buttons.CustomButtons = <>
          FindPanel.DisplayMode = fpdmAlways
          FindPanel.Location = fplGroupByBox
          ScrollbarAnnotations.CustomAnnotations = <>
          DataController.DataSource = DataSource1
          DataController.Summary.DefaultGroupSummaryItems = <>
          DataController.Summary.FooterSummaryItems = <
            item
              Kind = skCount
              Column = cxGrid1DBTableView1TABLE_NAME
            end>
          DataController.Summary.SummaryGroups = <>
          OptionsCustomize.ColumnsQuickCustomization = True
          OptionsView.Footer = True
          object cxGrid1DBTableView1TABLE_CATALOG: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_CATALOG'
            DataBinding.IsNullValueType = True
            Width = 97
          end
          object cxGrid1DBTableView1TABLE_SCHEMA: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_SCHEMA'
            DataBinding.IsNullValueType = True
            Width = 104
          end
          object cxGrid1DBTableView1TABLE_NAME: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_NAME'
            DataBinding.IsNullValueType = True
            Width = 161
          end
          object cxGrid1DBTableView1COLUMN_NAME: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_NAME'
            DataBinding.IsNullValueType = True
            Width = 108
          end
          object cxGrid1DBTableView1ORDINAL_POSITION: TcxGridDBColumn
            DataBinding.FieldName = 'ORDINAL_POSITION'
            DataBinding.IsNullValueType = True
            Width = 113
          end
          object cxGrid1DBTableView1COLUMN_DEFAULT: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_DEFAULT'
            DataBinding.IsNullValueType = True
            Width = 110
          end
          object cxGrid1DBTableView1IS_NULLABLE: TcxGridDBColumn
            DataBinding.FieldName = 'IS_NULLABLE'
            DataBinding.IsNullValueType = True
            Width = 76
          end
          object cxGrid1DBTableView1DATA_TYPE: TcxGridDBColumn
            DataBinding.FieldName = 'DATA_TYPE'
            DataBinding.IsNullValueType = True
            Width = 79
          end
          object cxGrid1DBTableView1CHARACTER_MAXIMUM_LENGTH: TcxGridDBColumn
            DataBinding.FieldName = 'CHARACTER_MAXIMUM_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 186
          end
          object cxGrid1DBTableView1CHARACTER_OCTET_LENGTH: TcxGridDBColumn
            DataBinding.FieldName = 'CHARACTER_OCTET_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 162
          end
          object cxGrid1DBTableView1NUMERIC_PRECISION: TcxGridDBColumn
            DataBinding.FieldName = 'NUMERIC_PRECISION'
            DataBinding.IsNullValueType = True
            Width = 133
          end
          object cxGrid1DBTableView1NUMERIC_SCALE: TcxGridDBColumn
            DataBinding.FieldName = 'NUMERIC_SCALE'
            DataBinding.IsNullValueType = True
            Width = 97
          end
          object cxGrid1DBTableView1DATETIME_PRECISION: TcxGridDBColumn
            DataBinding.FieldName = 'DATETIME_PRECISION'
            DataBinding.IsNullValueType = True
            Width = 123
          end
          object cxGrid1DBTableView1CHARACTER_SET_NAME: TcxGridDBColumn
            DataBinding.FieldName = 'CHARACTER_SET_NAME'
            DataBinding.IsNullValueType = True
            Width = 135
          end
          object cxGrid1DBTableView1COLLATION_NAME: TcxGridDBColumn
            DataBinding.FieldName = 'COLLATION_NAME'
            DataBinding.IsNullValueType = True
            Width = 109
          end
          object cxGrid1DBTableView1COLUMN_TYPE: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_TYPE'
            DataBinding.IsNullValueType = True
            Width = 108
          end
          object cxGrid1DBTableView1COLUMN_KEY: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_KEY'
            DataBinding.IsNullValueType = True
            Width = 82
          end
          object cxGrid1DBTableView1EXTRA: TcxGridDBColumn
            DataBinding.FieldName = 'EXTRA'
            DataBinding.IsNullValueType = True
            Width = 89
          end
          object cxGrid1DBTableView1PRIVILEGES: TcxGridDBColumn
            DataBinding.FieldName = 'PRIVILEGES'
            DataBinding.IsNullValueType = True
            Width = 165
          end
          object cxGrid1DBTableView1COLUMN_COMMENT: TcxGridDBColumn
            DataBinding.FieldName = 'COLUMN_COMMENT'
            DataBinding.IsNullValueType = True
            Width = 122
          end
        end
        object cxGrid1Level1: TcxGridLevel
          GridView = cxGrid1DBTableView1
        end
      end
    end
    object cxTabSheet3: TcxTabSheet
      Caption = #1607#1605#1607' '#1580#1583#1575#1608#1604
      ImageIndex = 2
      object cxGrid3: TcxGrid
        Left = 0
        Top = 0
        Width = 1113
        Height = 540
        Align = alClient
        TabOrder = 0
        object cxGridDBTableView2: TcxGridDBTableView
          Navigator.Buttons.CustomButtons = <>
          FindPanel.DisplayMode = fpdmAlways
          FindPanel.Location = fplGroupByBox
          ScrollbarAnnotations.CustomAnnotations = <>
          DataController.DataSource = DataSource1
          DataController.Summary.DefaultGroupSummaryItems = <>
          DataController.Summary.FooterSummaryItems = <
            item
              Kind = skCount
            end
            item
              Kind = skCount
              Column = cxGridDBTableView2TABLE_NAME
            end>
          DataController.Summary.SummaryGroups = <>
          OptionsCustomize.ColumnsQuickCustomization = True
          OptionsView.Footer = True
          object cxGridDBTableView2TABLE_CATALOG: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_CATALOG'
            DataBinding.IsNullValueType = True
            Width = 97
          end
          object cxGridDBTableView2TABLE_SCHEMA: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_SCHEMA'
            DataBinding.IsNullValueType = True
            Width = 104
          end
          object cxGridDBTableView2TABLE_NAME: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_NAME'
            DataBinding.IsNullValueType = True
            Width = 195
          end
          object cxGridDBTableView2TABLE_TYPE: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_TYPE'
            DataBinding.IsNullValueType = True
            Width = 82
          end
          object cxGridDBTableView2ENGINE: TcxGridDBColumn
            DataBinding.FieldName = 'ENGINE'
            DataBinding.IsNullValueType = True
            Width = 47
          end
          object cxGridDBTableView2VERSION: TcxGridDBColumn
            DataBinding.FieldName = 'VERSION'
            DataBinding.IsNullValueType = True
          end
          object cxGridDBTableView2ROW_FORMAT: TcxGridDBColumn
            DataBinding.FieldName = 'ROW_FORMAT'
            DataBinding.IsNullValueType = True
            Width = 85
          end
          object cxGridDBTableView2TABLE_ROWS: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_ROWS'
            DataBinding.IsNullValueType = True
            Width = 77
          end
          object cxGridDBTableView2AVG_ROW_LENGTH: TcxGridDBColumn
            DataBinding.FieldName = 'AVG_ROW_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 110
          end
          object cxGridDBTableView2DATA_LENGTH: TcxGridDBColumn
            DataBinding.FieldName = 'DATA_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 97
          end
          object cxGridDBTableView2MAX_DATA_LENGTH: TcxGridDBColumn
            DataBinding.FieldName = 'MAX_DATA_LENGTH'
            DataBinding.IsNullValueType = True
            Width = 116
          end
          object cxGridDBTableView2INDEX_LENGTH: TcxGridDBColumn
            DataBinding.FieldName = 'INDEX_LENGTH'
            DataBinding.IsNullValueType = True
          end
          object cxGridDBTableView2DATA_FREE: TcxGridDBColumn
            DataBinding.FieldName = 'DATA_FREE'
            DataBinding.IsNullValueType = True
          end
          object cxGridDBTableView2AUTO_INCREMENT: TcxGridDBColumn
            DataBinding.FieldName = 'AUTO_INCREMENT'
            DataBinding.IsNullValueType = True
            Width = 119
          end
          object cxGridDBTableView2CREATE_TIME: TcxGridDBColumn
            DataBinding.FieldName = 'CREATE_TIME'
            DataBinding.IsNullValueType = True
            Width = 136
          end
          object cxGridDBTableView2UPDATE_TIME: TcxGridDBColumn
            DataBinding.FieldName = 'UPDATE_TIME'
            DataBinding.IsNullValueType = True
            Width = 80
          end
          object cxGridDBTableView2CHECK_TIME: TcxGridDBColumn
            DataBinding.FieldName = 'CHECK_TIME'
            DataBinding.IsNullValueType = True
            Width = 75
          end
          object cxGridDBTableView2TABLE_COLLATION: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_COLLATION'
            DataBinding.IsNullValueType = True
            Width = 108
          end
          object cxGridDBTableView2CHECKSUM: TcxGridDBColumn
            DataBinding.FieldName = 'CHECKSUM'
            DataBinding.IsNullValueType = True
            Width = 81
          end
          object cxGridDBTableView2CREATE_OPTIONS: TcxGridDBColumn
            DataBinding.FieldName = 'CREATE_OPTIONS'
            DataBinding.IsNullValueType = True
            Width = 201
          end
          object cxGridDBTableView2TABLE_COMMENT: TcxGridDBColumn
            DataBinding.FieldName = 'TABLE_COMMENT'
            DataBinding.IsNullValueType = True
            Width = 332
          end
        end
        object cxGridLevel2: TcxGridLevel
          GridView = cxGridDBTableView2
        end
      end
    end
    object cxTabSheet4: TcxTabSheet
      Caption = #1575#1740#1580#1575#1583' ID '#1576#1585#1575#1740' '#1607#1605#1607' '#1580#1583#1575#1608#1604
      ImageIndex = 3
      object cxMemo1: TcxMemo
        Left = 0
        Top = 0
        Align = alClient
        BiDiMode = bdLeftToRight
        ParentBiDiMode = False
        ParentFont = False
        Properties.ScrollBars = ssVertical
        Style.Font.Charset = DEFAULT_CHARSET
        Style.Font.Color = clWindowText
        Style.Font.Height = -12
        Style.Font.Name = 'Segoe UI'
        Style.Font.Style = [fsBold]
        Style.IsFontAssigned = True
        TabOrder = 0
        Height = 540
        Width = 1113
      end
    end
  end
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1121
    Height = 81
    Align = alTop
    TabOrder = 1
    DesignSize = (
      1121
      81)
    object Button1: TButton
      Left = 760
      Top = 21
      Width = 169
      Height = 41
      Anchors = [akTop, akRight]
      BiDiMode = bdRightToLeft
      Caption = #1578#1605#1575#1605' '#1601#1740#1604#1583#1607#1575#1740' autoinc'
      ParentBiDiMode = False
      TabOrder = 0
      OnClick = Button1Click
    end
    object Button2: TButton
      Left = 935
      Top = 21
      Width = 169
      Height = 41
      Anchors = [akTop, akRight]
      BiDiMode = bdRightToLeft
      Caption = #1607#1605#1607' '#1601#1740#1604#1583#1607#1575
      ParentBiDiMode = False
      TabOrder = 1
      OnClick = Button2Click
    end
    object Button3: TButton
      Left = 576
      Top = 21
      Width = 169
      Height = 41
      Anchors = [akTop, akRight]
      BiDiMode = bdRightToLeft
      Caption = #1578#1605#1575#1605' '#1580#1583#1575#1608#1604
      ParentBiDiMode = False
      TabOrder = 2
      OnClick = Button3Click
    end
    object Button4: TButton
      Left = 401
      Top = 21
      Width = 169
      Height = 41
      Anchors = [akTop, akRight]
      BiDiMode = bdRightToLeft
      Caption = #1578#1608#1604#1740#1583' sql '#1576#1585#1575#1740' id'
      ParentBiDiMode = False
      TabOrder = 3
      OnClick = Button4Click
    end
    object Button5: TButton
      Left = 217
      Top = 21
      Width = 169
      Height = 41
      Anchors = [akTop, akRight]
      BiDiMode = bdRightToLeft
      Caption = #1578#1608#1604#1740#1583' sql '#1576#1585#1575#1740' FK'
      ParentBiDiMode = False
      TabOrder = 4
    end
  end
  object UniQuery1: TUniQuery
    Connection = UniConnection1
    SQL.Strings = (
      'select * from information_schema.tables a'
      'where table_schema='#39'passak_utf'#39)
    Left = 68
    Top = 195
  end
  object UniConnection1: TUniConnection
    ProviderName = 'mySQL'
    Port = 3306
    Database = 'passak_utf'
    Username = 'admin'
    Server = 'localhost'
    Connected = True
    LoginPrompt = False
    Left = 68
    Top = 267
    EncryptedPassword = 'CEFFCEFFCAFFCAFFC6FFC6FF'
  end
  object DataSource1: TDataSource
    DataSet = UniQuery1
    Left = 172
    Top = 195
  end
  object MySQLUniProvider1: TMySQLUniProvider
    Left = 64
    Top = 352
  end
end
