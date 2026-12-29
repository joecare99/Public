object TextFrame: TTextFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 500
  TabOrder = 0
  object dscKommentar: TDataSource
  end
  object dbmKommentar: TPersonenKommentarMemo
    Left = 48
    Top = 40
    Width = 617
    Height = 433
    Hint = 'Zeilenumbruch mit [Strg][Eingabetaste]'
    DataField = 'Kommentar'
    DataSource = dscKommentar
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ScrollBars = ssVertical
    ShowHint = True
    TabOrder = 0
    WantTabs = True
    OnExit = dbmKommentarExit
  end
  object lblTextTitel: TLabel
    Left = 48
    Top = 11
    Width = 3
    Height = 15
    Color = clSilver
    ParentColor = False
  end
end
