object AdresseFrame: TAdresseFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 500
  TabOrder = 0
  object dscAdresse: TDataSource
  end
  object lblAdresseTitel: TLabel
    Left = 77
    Top = 39
    Width = 3
    Height = 15
    Color = clSilver
    ParentColor = False
  end
  object panAdresse: TPanel
    Left = 76
    Top = 72
    Width = 629
    Height = 369
    HelpContext = 103
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -13
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    object lblAnschrift1: TLabel
      Left = 16
      Top = 41
      Width = 62
      Height = 15
      Caption = 'Anschrift 1'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblAnschrift2: TLabel
      Left = 16
      Top = 82
      Width = 62
      Height = 15
      Caption = 'Anschrift 2'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblPostleitzahl: TLabel
      Left = 16
      Top = 123
      Width = 22
      Height = 15
      Caption = 'PLZ'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblOrt: TLabel
      Left = 16
      Top = 164
      Width = 18
      Height = 15
      Caption = 'Ort'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblAdresszusatz: TLabel
      Left = 16
      Top = 202
      Width = 38
      Height = 15
      Caption = 'Zusatz'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object shpAdressrahmen: TShape
      Left = 8
      Top = 240
      Width = 399
      Height = 1
    end
    object lblTelefon: TLabel
      Left = 16
      Top = 258
      Width = 41
      Height = 15
      Caption = 'Telefon'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblEmail: TLabel
      Left = 16
      Top = 290
      Width = 31
      Height = 15
      Caption = 'Email'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblWebAdresse: TLabel
      Left = 16
      Top = 322
      Width = 78
      Height = 15
      Caption = 'Web-Adresse'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object shpKontaktTrennlinie: TShape
      Left = 416
      Top = 23
      Width = 201
      Height = 327
      Brush.Color = clBtnFace
    end
    object shpKontaktRahmen: TShape
      Left = 416
      Top = 240
      Width = 201
      Height = 1
    end
    object lblBeispielEmail: TLabel
      Left = 432
      Top = 288
      Width = 155
      Height = 15
      Caption = 'vorname.name@provider.de'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielWebAdresse: TLabel
      Left = 432
      Top = 320
      Width = 148
      Height = 15
      Caption = 'www.meine_homepage.de'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielTelefon: TLabel
      Left = 432
      Top = 256
      Width = 81
      Height = 15
      Caption = '08190-123456'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielAnschrift1: TLabel
      Left = 432
      Top = 40
      Width = 66
      Height = 15
      Caption = 'Baumstr. 42'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielAnschrift2: TLabel
      Left = 432
      Top = 80
      Width = 119
      Height = 15
      Caption = 'Himmelhof [= Ortsteil]'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielPostleitzahl: TLabel
      Left = 432
      Top = 120
      Width = 48
      Height = 15
      Caption = 'D-12345'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielOrt: TLabel
      Left = 432
      Top = 160
      Width = 59
      Height = 15
      Caption = 'Engelbach'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispielAdresszusatz: TLabel
      Left = 432
      Top = 200
      Width = 74
      Height = 15
      Caption = 'Niederbayern'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
    end
    object lblBeispiele: TLabel
      Left = 415
      Top = 5
      Width = 55
      Height = 15
      Caption = 'Beispiele:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object dbeAnschrift1: TTextHintDBEdit
      DataField = 'Adr1'
      TextHint = 'Stra'#223'e und Hausnummer'
      DataSource = dscAdresse
      Left = 104
      Top = 40
      Width = 297
      Height = 19
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
    end
    object dbeAnschrift2: TTextHintDBEdit
      DataField = 'Adr2'
      TextHint = 'Weitere Anschrift'
      DataSource = dscAdresse
      Left = 104
      Top = 80
      Width = 297
      Height = 20
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
    end
    object dbePostleitzahl: TTextHintDBEdit
      DataField = 'PLZ'
      TextHint = 'Postleitzahl eingeben'
      DataSource = dscAdresse
      Left = 104
      Top = 120
      Width = 297
      Height = 19
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
    end
    object dbeAdresszusatz: TTextHintDBEdit
      DataField = 'Adrzus'
      TextHint = 'Adresszusatz eingeben'
      DataSource = dscAdresse
      Left = 104
      Top = 200
      Width = 297
      Height = 19
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
    end
    object dbeTelefon: TTextHintDBEdit
      DataField = 'Tel'
      TextHint = 'Telefonnummer eingeben'
      DataSource = dscAdresse
      Left = 104
      Top = 256
      Width = 297
      Height = 19
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
    end
    object dbeEmail: TTextHintDBEdit
      DataField = 'Ema'
      TextHint = 'name@beispiel.de'
      DataSource = dscAdresse
      Left = 104
      Top = 288
      Width = 297
      Height = 19
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 6
    end
    object dbeWebAdresse: TTextHintDBEdit
      DataField = 'Ur'
      TextHint = 'https://beispiel.de'
      DataSource = dscAdresse
      Left = 104
      Top = 320
      Width = 297
      Height = 19
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlack
      Font.Height = -12
      Font.Name = 'Arial'
      Font.Style = []
      ParentFont = False
      TabOrder = 7
    end
    object cmbAdressort: TTextHintDBComboBox
      Left = 104
      Top = 157
      Width = 298
      Height = 24
      DataField = 'Ort'
      TextHint = 'Ort eingeben'
      ItemHeight = 0
      TabOrder = 3
      OnEnter = OrtsfeldBetreten
      OnExit = cmbAdressortExit
    end
  end
end
