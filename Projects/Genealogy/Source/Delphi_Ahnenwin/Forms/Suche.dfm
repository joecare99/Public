object SucheFrame: TSucheFrame
  Left = 0
  Top = 0
  Width = 792
  Height = 500
  TabOrder = 0
  object dscSuche: TDataSource
  end
  object lblSuchTitel: TLabel
    Left = 34
    Top = 15
    Width = 3
    Height = 15
    Color = clSilver
    ParentColor = False
  end
  object grdSuchtreffer: TDBGrid
    DataSource = dscSuche
    Left = 31
    Top = 48
    Width = 716
    Height = 433
    Hint = 
      'Auswahl durch Doppelclick auf Name oder <ENTER>; Suche mit <F3>;' +
      ' Schlie'#223'en mit <ESC>'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = []
    Options = [dgTitles, dgColLines, dgRowLines, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
    ParentFont = False
    TabOrder = 0
    TitleFont.Charset = ANSI_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -13
    TitleFont.Name = 'Arial'
    TitleFont.Style = []
    OnDblClick = grdSuchtrefferDblClick
    OnKeyDown = grdSuchtrefferKeyDown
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
        Width = 250
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Vornamen'
        Width = 250
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Gebjahr'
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
        Width = 64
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
        Width = 64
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
