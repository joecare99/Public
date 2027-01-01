object EheFrame: TEheFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 520
  TabOrder = 0
  object dscEhe: TDataSource
  end
  object dscFamilienname: TDataSource
  end
  object shpWert8: TShape
    Left = 41
    Top = 237
    Width = 712
    Height = 268
    Brush.Style = bsClear
  end
  object shpWert6: TShape
    Left = 53
    Top = 336
    Width = 685
    Height = 1
  end
  object shpWert7: TShape
    Left = 53
    Top = 436
    Width = 686
    Height = 1
  end
  object lblArtderVerbindung: TLabel
    Left = 532
    Top = 20
    Width = 106
    Height = 15
    Caption = 'Art der Verbindung'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblKirche: TLabel
    Left = 52
    Top = 250
    Width = 40
    Height = 15
    Caption = 'Kirche:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblHeirat: TLabel
    Left = 144
    Top = 250
    Width = 36
    Height = 15
    Caption = 'Heirat '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblTrauzeugen: TLabel
    Left = 144
    Top = 282
    Width = 65
    Height = 15
    Caption = 'Trauzeugen'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblQuelle: TLabel
    Left = 144
    Top = 308
    Width = 36
    Height = 15
    Caption = 'Quelle'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblStandesamt: TLabel
    Left = 52
    Top = 351
    Width = 72
    Height = 15
    Caption = 'Standesamt:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblHeirat2: TLabel
    Left = 144
    Top = 351
    Width = 36
    Height = 15
    Caption = 'Heirat '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblTrauzeugen2: TLabel
    Left = 144
    Top = 381
    Width = 65
    Height = 15
    Caption = 'Trauzeugen'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblQuelle2: TLabel
    Left = 144
    Top = 407
    Width = 36
    Height = 15
    Caption = 'Quelle'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblScheidungTrennung: TLabel
    Left = 52
    Top = 450
    Width = 124
    Height = 15
    Caption = 'Scheidung (Trennung)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblQuelle3: TLabel
    Left = 148
    Top = 476
    Width = 36
    Height = 15
    Caption = 'Quelle'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblWert67: TLabel
    Left = 44
    Top = 13
    Width = 3
    Height = 15
    Color = clSilver
    ParentColor = False
  end
  object lblFamilienname: TLabel
    Left = 450
    Top = 45
    Width = 80
    Height = 15
    Caption = 'Familienname'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object dbeFamilienname: TPersonenFamiliennameEdit
    Left = 450
    Top = 65
    Width = 329
    Height = 23
    DataField = 'Namex'
    DataSource = dscFamilienname
    Warnungsrahmen = shpFamiliennameWarnung
    TextHint = 'Familienname eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    ParentFont = False
    TabOrder = 50
  end
  object shpFamiliennameWarnung: TShape
    Left = 448
    Top = 63
    Width = 333
    Height = 27
    Brush.Style = bsClear
    Pen.Color = clRed
    Visible = False
  end
  object lblWochentagKirchlich: TLabel
    Left = 201
    Top = 250
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object lblWochentagTrennung: TLabel
    Left = 202
    Top = 450
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object lblWochentagStandesamt: TLabel
    Left = 201
    Top = 351
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object grdPartner: TStringGrid
    Left = 41
    Top = 45
    Width = 398
    Height = 176
    Hint = 'Datenanzeige durch Click auf Name'
    TabStop = False
    DefaultRowHeight = 20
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
    ScrollBars = ssVertical
    TabOrder = 17
    OnClick = grdPartnerClick
    ColWidths = (
      59
      224
      61
      60
      63)
  end
  object dbeHtag: TDatumTagComboBox
    Left = 226
    Top = 247
    Width = 45
    Height = 23
    DataField = 'Htag'
    TextHint = 'TT'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 0
  end
  object dbeHmonat: TTextHintDBEdit
    Left = 276
    Top = 247
    Width = 24
    Height = 23
    DataField = 'Hmonat'
    TextHint = 'MM'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 1
  end
  object dbeHjahr: TTextHintDBEdit
    Left = 304
    Top = 247
    Width = 46
    Height = 23
    DataField = 'Hjahr'
    TextHint = 'JJJJ'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 2
    OnExit = HjahrExit
  end
  object dbeTrauz: TPersonenReferenzEdit
    Left = 226
    Top = 277
    Width = 509
    Height = 23
    DataField = 'Trauz'
    TextHint = 'Trauzeugen eingeben'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 4
  end
  object dbeSatag: TDatumTagComboBox
    Left = 226
    Top = 348
    Width = 45
    Height = 23
    DataField = 'Satag'
    TextHint = 'TT'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 6
  end
  object dbeSamonat: TTextHintDBEdit
    Left = 276
    Top = 348
    Width = 24
    Height = 23
    DataField = 'Samonat'
    TextHint = 'MM'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 7
  end
  object dbeSajahr: TTextHintDBEdit
    Left = 304
    Top = 348
    Width = 46
    Height = 23
    DataField = 'Sajahr'
    TextHint = 'JJJJ'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 8
    OnExit = SajahrExit
  end
  object dbeSatrauz: TPersonenReferenzEdit
    Left = 226
    Top = 378
    Width = 509
    Height = 23
    DataField = 'Satrauz'
    TextHint = 'Trauzeugen eingeben'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 10
  end
  object dbcVerbind: TTextHintDBComboBox
    Left = 533
    Top = 43
    Width = 181
    Height = 23
    DataField = 'Verbind'
    TextHint = 'Verbindung eingeben oder ausw'#228'hlen'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 15
    ParentFont = False
    TabOrder = 18
    TabStop = False
    OnExit = VerbindExit
  end
  object dbeSchtag: TDatumTagComboBox
    Left = 226
    Top = 447
    Width = 45
    Height = 23
    DataField = 'Schtag'
    TextHint = 'TT'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 12
  end
  object dbeSchmonat: TTextHintDBEdit
    Left = 276
    Top = 447
    Width = 24
    Height = 23
    DataField = 'Schmonat'
    TextHint = 'MM'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 13
  end
  object dbeSchjahr: TTextHintDBEdit
    Left = 304
    Top = 447
    Width = 46
    Height = 23
    DataField = 'Schjahr'
    TextHint = 'JJJJ'
    DataSource = dscEhe
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 14
    OnExit = SchjahrExit
  end
  object cmbWert20: TTextHintDBComboBox
    Left = 358
    Top = 247
    Width = 238
    Height = 23
    DataField = 'Hort'
    TextHint = 'Kirchlichen Heiratsort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    TabOrder = 3
    OnEnter = OrtsfeldBetreten
    OnExit = HeiratsortExit
  end
  object cmbWert21: TTextHintDBComboBox
    Left = 358
    Top = 348
    Width = 238
    Height = 23
    DataField = 'Saort'
    TextHint = 'Standesamtort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    TabOrder = 9
    OnEnter = OrtsfeldBetreten
    OnExit = StandesamtortExit
  end
  object cmbWert22: TTextHintDBComboBox
    Left = 358
    Top = 447
    Width = 238
    Height = 23
    DataField = 'Schort'
    TextHint = 'Scheidungsort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    TabOrder = 15
    OnEnter = OrtsfeldBetreten
    OnExit = ScheidungsortExit
  end
  object cmbWert23: TComboBox
    Left = 226
    Top = 306
    Width = 509
    Height = 23
    Style = csSimple
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    MaxLength = 150
    ParentFont = False
    Sorted = True
    TabOrder = 5
    OnExit = HeiratsquelleExit
  end
  object cmbWert24: TComboBox
    Left = 226
    Top = 407
    Width = 509
    Height = 23
    Style = csSimple
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    MaxLength = 150
    ParentFont = False
    Sorted = True
    TabOrder = 11
    OnExit = StandesamtsquelleExit
  end
  object cmbWert25: TComboBox
    Left = 226
    Top = 475
    Width = 509
    Height = 23
    Style = csSimple
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    MaxLength = 150
    ParentFont = False
    Sorted = True
    TabOrder = 16
    OnExit = ScheidungsquelleExit
  end
end
