object DetailsFrame: TDetailsFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 500
  TabOrder = 0
  object dscDetailsPerson: TDataSource
  end
  object dscPersonenEntwurf: TDataSource
  end
  object btnPersonBestaetigen: TButton
    Left = 660
    Top = 460
    Width = 100
    Height = 25
    Caption = 'Uebernehmen'
    TabOrder = 48
    Visible = False
    OnClick = btnPersonBestaetigenClick
  end
  object btnPersonAbbrechen: TButton
    Left = 552
    Top = 460
    Width = 96
    Height = 25
    Caption = 'Abbrechen'
    TabOrder = 49
    Visible = False
    OnClick = btnPersonAbbrechenClick
  end
  object Label35: TLabel
    Left = 6
    Top = 12
    Width = 48
    Height = 15
    Caption = 'Kind von'
    Color = clSilver
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    Visible = False
  end
  object Label41: TLabel
    Left = 687
    Top = 2
    Width = 15
    Height = 15
    Caption = 'Nr.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label63: TLabel
    Left = 688
    Top = 22
    Width = 12
    Height = 15
    Caption = 'ID'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label29: TLabel
    Left = 6
    Top = 65
    Width = 34
    Height = 15
    Caption = 'Name'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label30: TLabel
    Left = 4
    Top = 92
    Width = 56
    Height = 15
    Caption = 'Vornamen'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label31: TLabel
    Left = 6
    Top = 120
    Width = 29
    Height = 15
    Caption = 'Beruf'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label32: TLabel
    Left = 5
    Top = 174
    Width = 62
    Height = 15
    Caption = 'Geschlecht'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label52: TLabel
    Left = 5
    Top = 146
    Width = 48
    Height = 15
    Caption = 'lebt(e) in'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label33: TLabel
    Left = 6
    Top = 204
    Width = 24
    Height = 15
    Caption = 'geb.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label34: TLabel
    Left = 6
    Top = 232
    Width = 20
    Height = 15
    Caption = 'get.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label39: TLabel
    Left = 6
    Top = 259
    Width = 33
    Height = 15
    Caption = 'Taufp.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label40: TLabel
    Left = 6
    Top = 289
    Width = 27
    Height = 15
    Caption = 'gest.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label42: TLabel
    Left = 6
    Top = 316
    Width = 16
    Height = 15
    Caption = 'TU'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label43: TLabel
    Left = 6
    Top = 344
    Width = 27
    Height = 15
    Caption = 'best.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label60: TLabel
    Left = 390
    Top = 344
    Width = 12
    Height = 16
    Caption = '---'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label59: TLabel
    Left = 390
    Top = 289
    Width = 12
    Height = 16
    Caption = '---'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label58: TLabel
    Left = 390
    Top = 231
    Width = 12
    Height = 16
    Caption = '---'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label57: TLabel
    Left = 390
    Top = 202
    Width = 12
    Height = 16
    Caption = '---'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label50: TLabel
    Left = 414
    Top = 45
    Width = 177
    Height = 15
    Caption = 'Andere Namensschreibweisen :'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label44: TLabel
    Left = 6
    Top = 383
    Width = 33
    Height = 15
    Caption = 'Heirat'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object Label45: TLabel
    Left = 46
    Top = 383
    Width = 45
    Height = 15
    Caption = 'kirchlich'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object Label46: TLabel
    Left = 27
    Top = 408
    Width = 65
    Height = 15
    Caption = 'Trauzeugen'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object Label47: TLabel
    Left = 6
    Top = 438
    Width = 67
    Height = 15
    Caption = 'Standesamt'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object Label49: TLabel
    Left = 27
    Top = 464
    Width = 65
    Height = 15
    Caption = 'Trauzeugen'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object Label48: TLabel
    Left = 6
    Top = 489
    Width = 79
    Height = 15
    Caption = 'Scheid./Trenn.'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Visible = False
  end
  object Shape4: TShape
    Left = 0
    Top = 373
    Width = 783
    Height = -1
  end
  object Shape5: TShape
    Left = 0
    Top = 45
    Width = 783
    Height = 1
  end
  object DBText2: TDBText
    Left = 715
    Top = 0
    Width = 68
    Height = 17
    Alignment = taCenter
    Color = clSilver
    DataField = 'Nummer'
    ParentColor = False
  end
  object Label68: TLabel
    Left = 117
    Top = 174
    Width = 62
    Height = 15
    Caption = 'Bekenntnis'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label53: TLabel
    Left = 352
    Top = 176
    Width = 46
    Height = 15
    Caption = 'Quellen:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Label99: TLabel
    Left = 414
    Top = 92
    Width = 51
    Height = 15
    Caption = 'Rufname'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object Edit32: TEdit
    Left = 587
    Top = 461
    Width = 20
    Height = 24
    TabStop = False
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 47
    Visible = False
  end
  object DBEdit25: TDBEdit
    Left = 715
    Top = 20
    Width = 68
    Height = 23
    HelpContext = 43
    TabStop = False
    AutoSize = False
    DataField = 'IDNR'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 46
  end
  object DBEdit57: TDBEdit
    Left = 45
    Top = 341
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Begtag'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 27
  end
  object DBEdit56: TDBEdit
    Left = 69
    Top = 341
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Begmonat'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 28
  end
  object DBEdit55: TDBEdit
    Left = 93
    Top = 341
    Width = 39
    Height = 24
    AutoSize = False
    DataField = 'Begjahr'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 29
  end
  object DBEdit60: TDBEdit
    Left = 45
    Top = 314
    Width = 344
    Height = 24
    AutoSize = False
    DataField = 'Todesurs'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 26
  end
  object DBEdit52: TDBEdit
    Left = 93
    Top = 286
    Width = 39
    Height = 24
    AutoSize = False
    DataField = 'Stjahr'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 23
  end
  object DBEdit51: TDBEdit
    Left = 69
    Top = 286
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Stmonat'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 22
  end
  object DBEdit50: TDBEdit
    Left = 45
    Top = 286
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Sttag'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 21
  end
  object DBEdit59: TDBEdit
    Left = 45
    Top = 258
    Width = 532
    Height = 24
    AutoSize = False
    DataField = 'Taufpat'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 20
  end
  object DBEdit49: TDBEdit
    Left = 45
    Top = 230
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Tauftag'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 15
  end
  object DBEdit48: TDBEdit
    Left = 69
    Top = 230
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Taufmonat'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 16
  end
  object DBEdit47: TDBEdit
    Left = 93
    Top = 230
    Width = 39
    Height = 24
    AutoSize = False
    DataField = 'Taufjahr'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 17
  end
  object DBEdit44: TDBEdit
    Left = 93
    Top = 201
    Width = 39
    Height = 24
    AutoSize = False
    DataField = 'Gebjahr'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 12
  end
  object DBEdit43: TDBEdit
    Left = 69
    Top = 201
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Gebmonat'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 11
  end
  object DBEdit42: TDBEdit
    Left = 45
    Top = 201
    Width = 23
    Height = 24
    AutoSize = False
    DataField = 'Gebtag'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 10
  end
  object DBEdit26: TDBEdit
    Left = 70
    Top = 145
    Width = 505
    Height = 24
    AutoSize = False
    DataField = 'Lebensort'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 5
  end
  object DBEdit40: TDBEdit
    Left = 86
    Top = 173
    Width = 21
    Height = 21
    AutoSize = False
    DataField = 'Geschlecht'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 6
  end
  object DBComboBox7: TDBComboBox
    Left = 196
    Top = 172
    Width = 45
    Height = 23
    DataField = 'Religion'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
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
    Sorted = True
    TabOrder = 7
  end
  object DBCheckBox2: TDBCheckBox
    Left = 280
    Top = 172
    Width = 47
    Height = 24
    TabStop = False
    Caption = ' lebt'
    DataField = 'Lebt'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 9
    ValueChecked = 'j'
    ValueUnchecked = 'n'
  end
  object DBEdit31: TDBEdit
    Left = 414
    Top = 60
    Width = 366
    Height = 24
    TabStop = False
    AutoSize = False
    DataField = 'Namex'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 1
  end
  object Edit4: TEdit
    Left = 115
    Top = 379
    Width = 25
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 2
    ParentFont = False
    TabOrder = 32
    Visible = False
  end
  object Edit5: TEdit
    Left = 141
    Top = 379
    Width = 25
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 2
    ParentFont = False
    TabOrder = 33
    Visible = False
  end
  object Edit6: TEdit
    Left = 167
    Top = 379
    Width = 47
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 4
    ParentFont = False
    TabOrder = 34
    Visible = False
  end
  object Edit30: TEdit
    Left = 115
    Top = 407
    Width = 446
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 120
    ParentFont = False
    TabOrder = 36
    Visible = False
  end
  object Edit10: TEdit
    Left = 167
    Top = 435
    Width = 47
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 4
    ParentFont = False
    TabOrder = 39
    Visible = False
  end
  object Edit9: TEdit
    Left = 141
    Top = 435
    Width = 25
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 2
    ParentFont = False
    TabOrder = 38
    Visible = False
  end
  object Edit8: TEdit
    Left = 115
    Top = 435
    Width = 25
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 2
    ParentFont = False
    TabOrder = 37
    Visible = False
  end
  object Edit31: TEdit
    Left = 115
    Top = 462
    Width = 446
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 120
    ParentFont = False
    TabOrder = 41
    Visible = False
  end
  object Edit13: TEdit
    Left = 167
    Top = 488
    Width = 47
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 4
    ParentFont = False
    TabOrder = 44
    Visible = False
  end
  object Edit14: TEdit
    Left = 141
    Top = 488
    Width = 25
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 2
    ParentFont = False
    TabOrder = 43
    Visible = False
  end
  object Edit15: TEdit
    Left = 115
    Top = 488
    Width = 25
    Height = 24
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 2
    ParentFont = False
    TabOrder = 42
    Visible = False
  end
  object Panel1: TPanel
    Left = 576
    Top = 378
    Width = 205
    Height = 68
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    TabOrder = 48
    object Label64: TLabel
      Left = 15
      Top = 9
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
    object ComboBox5: TComboBox
      Left = 19
      Top = 30
      Width = 166
      Height = 23
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ItemHeight = 15
      ParentFont = False
      TabOrder = 0
      Items.Strings = (
        'Eheschliessung'
        'Verlobung'
        'Lebensgemeinschaft'
        'andere Beziehung')
    end
  end
  object DBEdit32: TDBEdit
    Left = 70
    Top = 117
    Width = 346
    Height = 24
    AutoSize = False
    DataField = 'Beruf'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 80
    ParentFont = False
    TabOrder = 4
  end
  object DBEdit33: TDBEdit
    Left = 70
    Top = 88
    Width = 316
    Height = 24
    AutoSize = False
    DataField = 'Vornamen'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    MaxLength = 80
    ParentFont = False
    TabOrder = 2
  end
  object ComboBox1: TComboBox
    Left = 224
    Top = 379
    Width = 338
    Height = 23
    Hint = 'neuer Ort: re.Maustaste; l'#246'schen: ESC'
    Style = csSimple
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    Sorted = True
    TabOrder = 35
  end
  object ComboBox2: TComboBox
    Left = 224
    Top = 435
    Width = 338
    Height = 23
    Hint = 'neuer Ort: re.Maustaste; l'#246'schen: ESC'
    Style = csSimple
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    Sorted = True
    TabOrder = 40
  end
  object ComboBox3: TComboBox
    Left = 224
    Top = 488
    Width = 338
    Height = 23
    Hint = 'neuer Ort: re.Maustaste; l'#246'schen: ESC'
    Style = csSimple
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    Sorted = True
    TabOrder = 45
  end
  object ComboBox10: TComboBox
    Left = 70
    Top = 60
    Width = 316
    Height = 23
    Style = csSimple
    ItemHeight = 0
    Sorted = True
    TabOrder = 0
  end
  object ComboBox11: TComboBox
    Left = 404
    Top = 174
    Width = 381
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
    TabOrder = 8
  end
  object ComboBox12: TComboBox
    Left = 404
    Top = 201
    Width = 381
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
    TabOrder = 14
  end
  object ComboBox13: TComboBox
    Left = 403
    Top = 230
    Width = 381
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
    TabOrder = 19
  end
  object ComboBox14: TComboBox
    Left = 403
    Top = 286
    Width = 381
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
    TabOrder = 25
  end
  object ComboBox15: TComboBox
    Left = 403
    Top = 342
    Width = 381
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
    TabOrder = 31
  end
  object ComboBox16: TComboBox
    Left = 144
    Top = 201
    Width = 245
    Height = 23
    Style = csSimple
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    Sorted = True
    TabOrder = 13
  end
  object ComboBox17: TComboBox
    Left = 144
    Top = 230
    Width = 245
    Height = 23
    Style = csSimple
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    Sorted = True
    TabOrder = 18
  end
  object ComboBox18: TComboBox
    Left = 144
    Top = 286
    Width = 245
    Height = 23
    Style = csSimple
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    Sorted = True
    TabOrder = 24
  end
  object ComboBox19: TComboBox
    Left = 144
    Top = 342
    Width = 245
    Height = 23
    Style = csSimple
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    ItemHeight = 0
    ParentFont = False
    Sorted = True
    TabOrder = 30
  end
  object DBEdit19: TDBEdit
    Left = 480
    Top = 88
    Width = 300
    Height = 24
    TabStop = False
    AutoSize = False
    DataField = 'Rufname'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    MaxLength = 40
    ParentFont = False
    TabOrder = 3
  end
end
