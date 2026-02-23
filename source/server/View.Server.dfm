object frmMain: TfrmMain
  Left = 0
  Top = 0
  BiDiMode = bdRightToLeft
  Caption = #1587#1585#1608#1740#1587' '#1662#1575#1587#1575#1705
  ClientHeight = 519
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  ParentBiDiMode = False
  Position = poScreenCenter
  OnDestroy = FormDestroy
  TextHeight = 15
  object Label1: TLabel
    Left = 16
    Top = 471
    Width = 369
    Height = 15
    AutoSize = False
    Caption = 'Label1'
  end
  object btnStart: TButton
    Left = 224
    Top = 384
    Width = 177
    Height = 49
    Caption = 'Start Service'
    TabOrder = 0
    OnClick = btnStartClick
  end
  object memLog: TMemo
    Left = 0
    Top = 0
    Width = 624
    Height = 369
    Align = alTop
    BiDiMode = bdLeftToRight
    ParentBiDiMode = False
    TabOrder = 1
  end
  object Button1: TButton
    Left = 496
    Top = 416
    Width = 75
    Height = 25
    Caption = 'Button1'
    TabOrder = 2
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 120
    Top = 408
    Width = 75
    Height = 25
    Caption = 'Button2'
    TabOrder = 3
    OnClick = Button2Click
  end
  object Button3: TButton
    Left = 456
    Top = 384
    Width = 75
    Height = 25
    Caption = 'Button3'
    TabOrder = 4
    OnClick = Button3Click
  end
  object Button4: TButton
    Left = 16
    Top = 400
    Width = 75
    Height = 25
    Caption = 'Button4'
    TabOrder = 5
    OnClick = Button4Click
  end
  object CheckBox1: TCheckBox
    Left = 121
    Top = 375
    Width = 97
    Height = 17
    Caption = 'HTTPS'
    TabOrder = 6
  end
  object Button5: TButton
    Left = 528
    Top = 371
    Width = 75
    Height = 25
    Caption = 'Button5'
    TabOrder = 7
  end
  object Timer1: TTimer
    OnTimer = Timer1Timer
    Left = 184
    Top = 328
  end
end
