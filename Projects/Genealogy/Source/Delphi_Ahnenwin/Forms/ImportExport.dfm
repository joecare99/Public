object Form3: TForm3
  Left = 241
  Top = 153
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = 'Auswahl'
  ClientHeight = 147
  ClientWidth = 386
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnActivate = FormActivate
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 13
  object lblNameOder: TLabel
    Left = 24
    Top = 25
    Width = 55
    Height = 13
    Caption = 'Name  oder'
  end
  object lblDatensatzNr: TLabel
    Left = 24
    Top = 39
    Width = 65
    Height = 13
    Caption = 'Datensatz-Nr.'
  end
  object lblVornamen: TLabel
    Left = 24
    Top = 64
    Width = 48
    Height = 13
    Caption = 'Vornamen'
  end
  object edtNameOderNummer: TTextHintEdit
    Left = 112
    Top = 29
    Width = 241
    Height = 21
    TextHint = 'Name oder Nummer eingeben'
    TabOrder = 0
    OnExit = edtNameOderNummerExit
    OnKeyDown = edtNameOderNummerKeyDown
    OnKeyPress = edtNameOderNummerKeyPress
  end
  object bbtSchonGefunden: TBitBtn
    Left = 219
    Top = 96
    Width = 135
    Height = 25
    Caption = 'schon gefunden'
    TabOrder = 3
    OnClick = bbtSchonGefundenClick
    Kind = bkAbort
  end
  object edtVornamen: TTextHintEdit
    Left = 112
    Top = 60
    Width = 241
    Height = 21
    TextHint = 'Vorname (optional)'
    TabOrder = 1
    OnExit = edtVornamenExit
    OnKeyDown = edtVornamenKeyDown
    OnKeyPress = edtVornamenKeyPress
  end
  object btnSuchen: TButton
    Left = 112
    Top = 96
    Width = 75
    Height = 25
    Caption = 'suchen'
    TabOrder = 2
    OnClick = btnSuchenClick
  end
  object qryAuswahl: TQuery
    Left = 8
    Top = 104
  end
  object dlgOeffnen: TOpenDialog
    Left = 40
    Top = 103
  end
  object dlgSpeichern: TSaveDialog
    Left = 72
    Top = 104
  end
end
