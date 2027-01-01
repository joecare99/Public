object AuswahlFrame: TAuswahlFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 500
  TabOrder = 0
  object dscAuswahl: TDataSource
    Left = 744
    Top = 8
  end
  object panFilter: TPanel
    Left = 0
    Top = 0
    Width = 792
    Height = 68
    Align = alTop
    BevelOuter = bvNone
    Caption = ''
    Color = clBtnFace
    ParentColor = False
    TabOrder = 0
    object lblNameOder: TLabel
      Left = 8
      Top = 14
      Width = 75
      Height = 13
      Caption = 'Name / Nr.'
    end
    object lblDatensatzNr: TLabel
      Left = 65
      Top = 14
      Width = 65
      Height = 13
      Caption = 'Datensatz-Nr.'
      Visible = False
    end
    object edtNameOderNummer: TTextHintEdit
      Left = 136
      Top = 9
      Width = 200
      Height = 21
      TextHint = 'Name oder Nummer eingeben'
      TabOrder = 0
      OnExit = edtNameOderNummerExit
      OnKeyDown = edtNameOderNummerKeyDown
      OnKeyPress = edtNameOderNummerKeyPress
    end
    object lblVornamen: TLabel
      Left = 344
      Top = 14
      Width = 48
      Height = 13
      Caption = 'Vornamen'
    end
    object edtVornamen: TTextHintEdit
      Left = 396
      Top = 9
      Width = 190
      Height = 21
      TextHint = 'Vorname (optional)'
      TabOrder = 1
      OnExit = edtVornamenExit
      OnKeyDown = edtVornamenKeyDown
      OnKeyPress = edtVornamenKeyPress
    end
    object lblSchnellfilter: TLabel
      Left = 8
      Top = 47
      Width = 34
      Height = 13
      Caption = 'Filter'
    end
    object edtSchnellfilter: TTextHintEdit
      Left = 136
      Top = 43
      Width = 520
      Height = 21
      Anchors = [akLeft, akTop, akRight]
      TextHint = 'Name, Vorname oder AKA filtern'
      TabOrder = 3
      OnChange = edtSchnellfilterChange
    end
    object chkTop500: TCheckBox
      Left = 664
      Top = 43
      Width = 120
      Height = 21
      Anchors = [akTop, akRight]
      Caption = 'Top 500'
      Checked = True
      State = cbChecked
      TabOrder = 4
      OnClick = chkTop500Click
    end
    object btnSuchen: TButton
      Left = 594
      Top = 7
      Width = 80
      Height = 25
      Caption = 'suchen'
      TabOrder = 2
      OnClick = btnSuchenClick
    end
  end
  object dbgPersonen: TDBGrid
    Left = 28
    Top = 72
    Width = 740
    Height = 418
    Anchors = [akLeft, akTop, akRight, akBottom]
    Hint = 'Auswahl durch Doppelclick auf Name oder <ENTER>;  Schlie'#223'en auch' +
      ' mit <ESC>'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit]
    ParentFont = False
    ParentShowHint = False
    ShowHint = False
    TabOrder = 1
    DataSource = dscAuswahl
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clBlack
    TitleFont.Height = -12
    TitleFont.Name = 'Arial'
    TitleFont.Style = []
    OnDblClick = GridDblClick
    OnKeyDown = GridKeyDown
    OnTitleClick = GridTitleClick
    Columns = <
      item
        Expanded = False
        FieldName = 'Nummer'
        Width = 54
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Name'
        Width = 218
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Vornamen'
        Width = 220
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Namex'
        Title.Caption = 'AKA / Name F'
        Width = 150
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Gebjahr'
        ImeName = '*'
        Title.Alignment = taCenter
        Title.Caption = '*'
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Gebort'
        Title.Caption = 'Geb.-Ort'
        Width = 250
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Taufjahr'
        Title.Alignment = taCenter
        Title.Caption = '~'
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Taufort'
        Title.Caption = 'Tauf-Ort'
        Width = 250
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Stjahr'
        Title.Alignment = taCenter
        Title.Caption = '+'
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'IDNR'
        Width = 64
        Visible = True
      end>
  end
end
