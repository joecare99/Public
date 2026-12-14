object GeschwisterFrame: TGeschwisterFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 500
  TabOrder = 0
  object lblWert26: TLabel
    Left = 200
    Top = 27
    Width = 3
    Height = 15
    Color = clSilver
    ParentColor = False
  end
  object grdGeschwister: TStringGrid
    Left = 195
    Top = 79
    Width = 398
    Height = 306
    Hint = 
      'Doppelclick auf Name (oder Eingabetaste) wechselt zur ausgew'#228'hlt' +
      'en Person'
    HelpContext = 33
    TabStop = False
    DefaultRowHeight = 18
    FixedCols = 0
    RowCount = 1
    FixedRows = 0
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goColSizing, goRowSelect]
    ParentFont = False
    ParentShowHint = False
    ScrollBars = ssVertical
    ShowHint = True
    TabOrder = 0
    PopupMenu = pmnGeschwister
    OnDblClick = GeschwisterDoppelklick
    ColWidths = (
      54
      245
      64
      64
      33)
  end
  object pmnGeschwister: TPopupMenu
    OnPopup = pmnGeschwisterPopup
    Left = 616
    Top = 79
    object mniBruderHinzufuegen: TMenuItem
      Caption = 'Bruder hinzuf'#252'gen'
      OnClick = BruderHinzufuegenClick
    end
    object mniSchwesterHinzufuegen: TMenuItem
      Caption = 'Schwester hinzuf'#252'gen'
      OnClick = SchwesterHinzufuegenClick
    end
  end
end
