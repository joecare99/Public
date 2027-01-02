object BearbeitenFrame: TBearbeitenFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 520
  TabOrder = 0
  object dscBearbeitenPerson: TDataSource
  end
  object lblName: TLabel
    Left = 8
    Top = 75
    Width = 54
    Height = 15
    Caption = 'Name G:'
    Font.Height = -12
    Font.Name = 'Arial'
	Visible = true
  end
  object lblFamilienname: TLabel
    Left = 334
    Top = 75
    Width = 14
    Height = 15
    Anchors = [akTop, akRight]
    Caption = 'F:'
    Font.Charset = ANSI_CHARSET
    Font.Height = -12
    Font.Name = 'Arial'
  end
  object lblVornamen: TLabel
    Left = 8
    Top = 101
    Width = 56
    Height = 15
    Caption = 'Vornamen'
    Color = clWindowText
    ParentColor = False	
  end
  object lblNr: TLabel
    Left = 687
    Top = 2
    Width = 15
    Height = 15
    Anchors = [akTop, akRight]
    Caption = 'Nr.'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblWert6: TLabel
    Left = 3
    Top = 327
    Width = 38
    Height = 15
    Caption = 'Label6'
     Color = clSilver
    ParentColor = False
 end
  object lblWert7: TLabel
    Left = 402
    Top = 327
    Width = 38
    Height = 15
    Caption = 'Label7'
    Color = clSilver
    ParentColor = False

  end
  object shpWert2: TShape
    Left = 1
    Top = 63
    Width = 783
    Height = 1
    Anchors = [akLeft, akTop, akRight]
  end
  object lblID: TLabel
    Left = 688
    Top = 27
    Width = 12
    Height = 15
    Anchors = [akTop, akRight]
    Caption = 'ID'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblUID: TPersonenUIDLabel
    Left = 520
    Top = 49
    Width = 260
    Height = 12
    Anchors = [akTop, akRight]
    Alignment = taRightJustify
    AutoSize = False
    Font.Color = clGrayText
    Font.Height = -9
    Font.Name = 'Arial'
    ParentFont = False
    ShowHint = True
  end
  object shpWert3: TShape
    Left = 149
    Top = 1
    Width = 451
    Height = 62
    Anchors = [akLeft, akTop, akRight]
    Brush.Color = clBtnFace
  end
  object lblVater: TLabel
    Left = 156
    Top = 7
    Width = 27
    Height = 15
    Caption = 'Vater'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblMutter: TLabel
    Left = 155
    Top = 30
    Width = 33
    Height = 15
    Caption = 'Mutter'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblGeb: TLabel
    Left = 8
    Top = 217
    Width = 24
    Height = 15
    Caption = 'geb.'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblGet: TLabel
    Left = 8
    Top = 245
    Width = 20
    Height = 15
    Caption = 'get.'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblGest: TLabel
    Left = 8
    Top = 271
    Width = 27
    Height = 15
    Caption = 'gest.'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblBest: TLabel
    Left = 8
    Top = 298
    Width = 27
    Height = 15
    Caption = 'best.'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblWert18: TLabel
    Left = 597
    Top = 0
    Width = 3
    Height = 15
    Color = clWhite
    Font.Charset = ANSI_CHARSET
    Font.Color = clRed
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    Visible = False
  end
  object lblWert19: TLabel
    Left = 559
    Top = 20
    Width = 3
    Height = 15
    Color = clBtnFace
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    Transparent = True
    Visible = False
  end
  object lblWert20: TLabel
    Left = 775
    Top = 62
    Width = 3
    Height = 15
  end
  object lblWochentagGeburt: TLabel
    Left = 55
    Top = 217
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object lblWochentagTaufe: TLabel
    Left = 55
    Top = 245
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object lblWochentagTod: TLabel
    Left = 55
    Top = 272
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object lblWochentagBeerdigung: TLabel
    Left = 55
    Top = 298
    Width = 45
    Height = 15
    Caption = 'Label22'
    Color = clSilver
    ParentColor = False
    Transparent = True
    Visible = False
  end
  object lblBekenntnis: TLabel
    Left = 128
    Top = 185
    Width = 62
    Height = 15
    Caption = 'Bekenntnis'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object imgPersonenbild: TImage
    Left = 608
    Top = 73
    Width = 145
    Height = 176
    Anchors = [akTop, akRight]
    Stretch = True
  end
  object lblBeruf: TLabel
    Left = 8
    Top = 129
    Width = 29
    Height = 15
    Caption = 'Beruf'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblProperty: TLabel
    Left = 8
    Top = 150
    Width = 55
    Height = 30
    Caption = 'Besitz /'#13#10'Hofname:'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblGeschlecht: TLabel
    Left = 8
    Top = 185
    Width = 62
    Height = 15
    Caption = 'Geschlecht'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblWert79: TLabel
    Left = 128
    Top = 323
    Width = 45
    Height = 15
    Caption = 'Label79'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object dbtNummer: TDBText
    Left = 706
    Top = 2
    Width = 74
    Height = 19
    Anchors = [akTop, akRight]
    Hint = 'gelb: Datenschutz ein'
    Alignment = taCenter
    Color = clSilver
    DataField = 'Nummer'
    ParentColor = False
    ParentShowHint = False
    ShowHint = True
  end
  object lblAdoptv: TLabel
    Left = 348
    Top = 180
    Width = 41
    Height = 15
    Caption = 'adopt.v.'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object memKommentar: TMemo
    Left = 56
    Top = 280
    Width = 617
    Height = 41
    TabStop = False
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    TabOrder = 29
    Visible = False
    WantTabs = True
  end
  object dbnPersonen: TDBNavigator
    Left = 12
    Top = 14
    Width = 120
    Height = 25
    VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
    TabOrder = 1
  end
  object dbeVornamen: TTextHintDBEdit
    Left = 80
    Top = 96
    Width = 370
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Vornamen'
    TextHint = 'Vornamen eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
  end
  object dbeFamilienname: TPersonenFamiliennameEdit
    Left = 352
    Top = 68
    Width = 168
    Height = 23
    Anchors = [akTop, akRight]
    DataField = 'Namex'
    DataSource = dscBearbeitenPerson
    TextHint = ''
    Warnungsrahmen = shpFamiliennameWarnung
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    ParentFont = False
    TabOrder = 3
  end
  object shpFamiliennameWarnung: TShape
    Left = 350
    Top = 66
    Width = 172
    Height = 27
    Anchors = [akTop, akRight]
    Brush.Style = bsClear
    Pen.Color = clRed
    Visible = False
  end
  object dbeBeruf: TTextHintDBEdit
    Left = 80
    Top = 124
    Width = 370
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Beruf'
    TextHint = 'Beruf eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 3
  end
  object grdVerbindungen: TStringGrid
    Left = -1
    Top = 346
    Width = 398
    Height = 173
    Hint = 'Einf'#252'gen/entfernen mit rechter Maustaste'
    HelpContext = 34
    TabStop = False
    ColCount = 6
    DefaultRowHeight = 20
    RowCount = 8
    FixedRows = 0
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowMoving, goRowSelect]
    ParentFont = False
    ParentShowHint = False
    ScrollBars = ssVertical
    ShowHint = True
    TabOrder = 24
    ColWidths = (
      9
      43
      183
      47
      49
      60)
  end
  object grdKinder: TStringGrid
    Left = 400
    Top = 346
    Width = 384
    Height = 173
    Hint = 'A = adoptiert; Entfernen von A und Umsortieren erg'#228'nzter Zeilen gesperrt'
    TabStop = False
    ColCount = 6
    DefaultRowHeight = 20
    RowCount = 8
    FixedRows = 0
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowMoving, goRowSelect]
    ParentFont = False
    ParentShowHint = False
    ScrollBars = ssVertical
    ShowHint = True
    TabOrder = 25
    ColWidths = (
      9
      45
      183
      47
      46
      64)
  end
  object dbeIDNR: TTextHintDBEdit
    Left = 706
    Top = 24
    Width = 74
    Height = 23
    Anchors = [akTop, akRight]
    HelpKeyword = ' '
    HelpContext = 4
    TabStop = False
    DataField = 'IDNR'
    TextHint = 'ID eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 26
  end
  object dbeHausname: TTextHintDBEdit
    Left = 80
    Top = 153
    Width = 370
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Hausname'
    TextHint = 'Besitz / Hofname eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 4
  end
  object edtName: TEdit
    Left = 200
    Top = 4
    Width = 393
    Height = 20
    Anchors = [akLeft, akTop, akRight]
    Hint = 'Einf'#252'gen/entfernen mit rechter Maustaste'
    HelpContext = 28
    TabStop = False
    AutoSize = False
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ReadOnly = True
    ShowHint = True
    TabOrder = 27
    Text = 'Edit1'
  end
  object edtVorname: TEdit
    Left = 200
    Top = 28
    Width = 393
    Height = 20
    Anchors = [akLeft, akTop, akRight]
    Hint = 'Einf'#252'gen/entfernen mit rechter Maustaste'
    HelpContext = 29
    TabStop = False
    AutoSize = False
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ReadOnly = True
    ShowHint = True
    TabOrder = 28
    Text = 'Edit2'
  end
  object edtAdoptivVater: TEdit
    Left = 360
    Top = 4
    Width = 158
    Height = 20
    Hint = 'Adoptivvater - Doppelklick zur Person'
    AutoSize = False
    ReadOnly = True
    ParentShowHint = False
    ShowHint = True
    TabStop = False
    Visible = False
    TabOrder = 40
  end
  object edtAdoptivMutter: TEdit
    Left = 360
    Top = 28
    Width = 157
    Height = 20
    Hint = 'Adoptivmutter - Doppelklick zur Person'
    AutoSize = False
    ReadOnly = True
    ParentShowHint = False
    ShowHint = True
    TabStop = False
    Visible = False
    TabOrder = 41
  end
  object dbeGeschlecht: TGeschlechtComboBox
    Left = 80
    Top = 183
    Width = 45
    Height = 23
    DataField = 'Geschlecht'
    Items.Strings = (
      ''
      'm'
      'w'
      'd')
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 5
  end
  object dbeGebtag: TDatumTagComboBox
    Left = 80
    Top = 214
    Width = 45
    Height = 23
    DataField = 'Gebtag'
    TextHint = 'TT'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 7
  end
  object dbeGebmonat: TTextHintDBEdit
    Left = 134
    Top = 214
    Width = 25
    Height = 23
    DataField = 'Gebmonat'
    TextHint = 'MM'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 8
  end
  object dbeGebjahr: TTextHintDBEdit
    Left = 166
    Top = 214
    Width = 45
    Height = 23
    DataField = 'Gebjahr'
    TextHint = 'JJJJ'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 9
  end
  object dbeTauftag: TDatumTagComboBox
    Left = 80
    Top = 241
    Width = 45
    Height = 23
    DataField = 'Tauftag'
    TextHint = 'TT'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 11
  end
  object dbeTaufmonat: TTextHintDBEdit
    Left = 134
    Top = 241
    Width = 25
    Height = 23
    DataField = 'Taufmonat'
    TextHint = 'MM'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 12
  end
  object dbeTaufjahr: TTextHintDBEdit
    Left = 166
    Top = 241
    Width = 45
    Height = 23
    DataField = 'Taufjahr'
    TextHint = 'JJJJ'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 13
  end
  object dbeSttag: TDatumTagComboBox
    Left = 80
    Top = 268
    Width = 45
    Height = 23
    DataField = 'Sttag'
    TextHint = 'TT'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 15
  end
  object dbeStmonat: TTextHintDBEdit
    Left = 134
    Top = 268
    Width = 25
    Height = 23
    DataField = 'Stmonat'
    TextHint = 'MM'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 16
  end
  object dbeStjahr: TTextHintDBEdit
    Left = 166
    Top = 268
    Width = 45
    Height = 23
    DataField = 'Stjahr'
    TextHint = 'JJJJ'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 17
  end
  object dbeBegtag: TDatumTagComboBox
    Left = 80
    Top = 295
    Width = 45
    Height = 23
    DataField = 'Begtag'
    TextHint = 'TT'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 20
  end
  object dbeBegmonat: TTextHintDBEdit
    Left = 134
    Top = 295
    Width = 25
    Height = 23
    DataField = 'Begmonat'
    TextHint = 'MM'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 21
  end
  object dbeBegjahr: TTextHintDBEdit
    Left = 166
    Top = 295
    Width = 45
    Height = 23
    DataField = 'Begjahr'
    TextHint = 'JJJJ'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 22
  end
  object dbeAlter: TTextHintDBEdit
    Left = 534
    Top = 268
    Width = 107
    Height = 23
    Anchors = [akTop, akRight]
    DataField = 'Alter'
    TextHint = 'Alter eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 19
  end
  object dbcLebt: TDBCheckBox
    Left = 279
    Top = 181
    Width = 47
    Height = 25
    TabStop = False
    Caption = ' lebt'
    DataField = 'Lebt'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 30
    ValueChecked = 'j'
    ValueUnchecked = 'n'
  end
  object updWert1: TUpDown
    Left = 760
    Top = 223
    Width = 17
    Height = 30
    Anchors = [akTop, akRight]
    Min = 0
    Position = 0
    TabOrder = 32
    Wrap = False
  end
  object dbeNummer: TDBEdit
    Left = 552
    Top = 32
    Width = 121
    Height = 23
    DataField = 'Nummer'
    TabOrder = 34
    Visible = False
  end
  object dbcReligion: TReligionComboBox
    Left = 201
    Top = 183
    Width = 46
    Height = 23
    DataField = 'Religion'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 15
    Items.Strings = (
      'ak'
      'ap'
      'ba'
      'bd'
      'ca'
      'ev'
      'fr'
      'go'
      'ht'
      'is'
      'jd'
      'ka'
      'lt'
      'lu'
      'me'
      'ml'
      'mt'
      'na'
      'ob'
      'ox'
      'pr'
      'rf'
      'rk'
      'ro'
      'so'
      'un'
      'wr'
      'zj')
    ParentFont = False
    TabOrder = 6
  end
  object pnlAdoptiveltern: TPanel
    Left = 462
    Top = 66
    Width = 320
    Height = 227
    Anchors = [akTop, akRight]
    BevelOuter = bvNone
    TabOrder = 36
    Visible = False
    object lblWert81: TLabel
      Left = 2
      Top = 2
      Width = 45
      Height = 15
      Caption = 'Label81'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object chkAdoptionZeitfilter: TCheckBox
      Left = 112
      Top = 0
      Width = 205
      Height = 19
      Hint = 'Kandidaten lebten zwischen Geburt und 30. Geburtstag der Person; unklare Daten bleiben sichtbar'
      Caption = 'Zeitfilter: Person 0-30 Jahre'
      Checked = True
      ParentShowHint = False
      ShowHint = True
      State = cbChecked
      TabOrder = 0
    end
    object dbgPersonen: TDBGrid
      Left = 0
      Top = 19
      Width = 320
      Height = 208
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Arial'
      Font.Style = []
      Options = [dgColumnResize, dgColLines, dgRowLines, dgTabs, dgConfirmDelete, dgCancelOnExit]
      ParentFont = False
      TabOrder = 1
      TitleFont.Charset = ANSI_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -13
      TitleFont.Name = 'Arial'
      TitleFont.Style = [fsBold]
    end
  end
  object dbcKistat: TAdoptionComboBox
    Left = 394
    Top = 183
    Width = 57
    Height = 24
    DataField = 'Kistat'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 16
    Items.Strings = (
      ''
      'V'
      'M'
      'VM')
    ParentFont = False
    TabOrder = 35
    TabStop = False
  end
  object cmbWert4: TComboBox
    Left = 80
    Top = 68
    Width = 250
    Height = 21
    Anchors = [akLeft, akTop, akRight]
    Style = csSimple
    ItemHeight = 15
    Sorted = True
    TabOrder = 0
  end
  object cmbWert6: TTextHintDBComboBox
    Left = 222
    Top = 214
    Width = 308
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Gebort'
    TextHint = 'Geburtsort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 15
    ParentFont = False
    TabOrder = 10
  end
  object cmbWert7: TTextHintDBComboBox
    Left = 222
    Top = 241
    Width = 308
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Taufort'
    TextHint = 'Taufort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 15
    ParentFont = False
    TabOrder = 14
  end
  object cmbWert8: TTextHintDBComboBox
    Left = 222
    Top = 268
    Width = 308
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Stort'
    TextHint = 'Sterbeort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 15
    ParentFont = False
    TabOrder = 18
  end
  object cmbWert9: TTextHintDBComboBox
    Left = 222
    Top = 295
    Width = 308
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    DataField = 'Begort'
    TextHint = 'Bestattungsort eingeben'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 15
    ParentFont = False
    TabOrder = 23
  end
  object grdListe: TStringGrid
    Left = 439
    Top = 74
    Width = 345
    Height = 248
    Anchors = [akTop, akRight]
    Hint = 'Schlie'#223'en: Click und ESC-Taste; Speichern: re.Maustaste'
    TabStop = False
    Color = clSilver
    ColCount = 4
    DefaultRowHeight = 20
    FixedCols = 0
    FixedRows = 0
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ScrollBars = ssVertical
    ShowHint = True
    TabOrder = 31
    ColWidths = (
      51
      161
      55
      55)
  end
  object edtWert3: TEdit
    Left = 80
    Top = 63
    Width = 367
    Height = 23
    TabOrder = 38
    Visible = False
  end
  object btnWert1: TButton
    Left = 592
    Top = 320
    Width = 75
    Height = 25
    Caption = 'Button1'
    TabOrder = 43
    Visible = False
  end
end
