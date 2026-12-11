object Form1: TForm1
  Left = 192
  Top = 92
  BorderStyle = bsSingle
  Caption = 'AHNENWIN 5.1'
  ClientHeight = 546
  ClientWidth = 792
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  KeyPreview = True
  Menu = MainMenu1
  OldCreateOrder = False
  Position = poScreenCenter
  OnActivate = FormActivate
  OnClose = FormClose
  OnCreate = FormCreate
  OnKeyPress = FormKeyPress
  OnResize = FormResize
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Shape1: TShape
    Left = 0
    Top = 3
    Width = 791
    Height = 1
  end
  object Label9: TLabel
    Left = 11
    Top = 184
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
  object Label14: TLabel
    Left = 12
    Top = 275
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
  object SpeedButton1: TSpeedButton
    Left = 648
    Top = 2
    Width = 23
    Height = 20
    Glyph.Data = {
      76010000424D7601000000000000760000002800000020000000100000000100
      04000000000000010000130B0000130B00001000000000000000000000000000
      800000800000008080008000000080008000808000007F7F7F00BFBFBF000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00333333330070
      7700333333337777777733333333008088003333333377F73377333333330088
      88003333333377FFFF7733333333000000003FFFFFFF77777777000000000000
      000077777777777777770FFFFFFF0FFFFFF07F3333337F3333370FFFFFFF0FFF
      FFF07F3FF3FF7FFFFFF70F00F0080CCC9CC07F773773777777770FFFFFFFF039
      99337F3FFFF3F7F777F30F0000F0F09999937F7777373777777F0FFFFFFFF999
      99997F3FF3FFF77777770F00F000003999337F773777773777F30FFFF0FF0339
      99337F3FF7F3733777F30F08F0F0337999337F7737F73F7777330FFFF0039999
      93337FFFF7737777733300000033333333337777773333333333
    }
    NumGlyphs = 2
  end
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 792
    Height = 546
    ActivePage = TabSheet2
    Align = alClient
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
    TabIndex = 1
    TabOrder = 0
    TabStop = False
    OnExit = PageControl1Exit
    object TabSheet1: TTabSheet
      Caption = 'Auswahl'
      OnExit = TabSheet1Exit
      OnMouseDown = TabSheet1MouseDown
      OnShow = TabSheet1Show
      object DBGrid1: TDBGrid
        Left = 28
        Top = 10
        Width = 740
        Height = 480
        Hint = 'Auswahl durch Doppelclick auf Name oder <ENTER>;  Schließen auch mit <ESC>'
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit]
        ParentFont = False
        ParentShowHint = False
        ShowHint = False
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clBlack
        TitleFont.Height = -12
        TitleFont.Name = 'Arial'
        TitleFont.Style = []
        OnDblClick = DBGrid1DblClick
        OnKeyDown = DBGrid1KeyDown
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
    object TabSheet2: TTabSheet
      Caption = 'Bearbeiten'
      ImageIndex = 1
      OnEnter = TabSheet2Enter
      OnExit = TabSheet2Exit
      OnShow = TabSheet2Show
      object Label1: TLabel
        Left = 8
        Top = 70
        Width = 34
        Height = 15
        Caption = 'Name'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
      end
      object Label2: TLabel
        Left = 8
        Top = 96
        Width = 56
        Height = 15
        Caption = 'Vornamen'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
      end
      object Label5: TLabel
        Left = 687
        Top = 2
        Width = 15
        Height = 15
        Caption = 'Nr.'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
      end
      object Label6: TLabel
        Left = 3
        Top = 322
        Width = 38
        Height = 15
        Caption = 'Label6'
      end
      object Label7: TLabel
        Left = 402
        Top = 322
        Width = 38
        Height = 15
        Caption = 'Label7'
      end
      object Shape2: TShape
        Left = 1
        Top = 56
        Width = 783
        Height = 1
      end
      object Label8: TLabel
        Left = 688
        Top = 27
        Width = 12
        Height = 15
        Caption = 'ID'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
      end
      object Shape3: TShape
        Left = 149
        Top = 1
        Width = 372
        Height = 52
        Brush.Color = clBtnFace
      end
      object Label11: TLabel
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
      object Label12: TLabel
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
      object Label13: TLabel
        Left = 8
        Top = 212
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
      object Label15: TLabel
        Left = 8
        Top = 240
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
      object Label16: TLabel
        Left = 8
        Top = 266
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
      object Label17: TLabel
        Left = 8
        Top = 293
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
      object Label18: TLabel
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
      object Label19: TLabel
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
      object Label20: TLabel
        Left = 775
        Top = 62
        Width = 3
        Height = 15
      end
      object Label22: TLabel
        Left = 55
        Top = 212
        Width = 45
        Height = 15
        Caption = 'Label22'
        Color = clSilver
        ParentColor = False
        Transparent = True
        Visible = False
      end
      object Label23: TLabel
        Left = 55
        Top = 240
        Width = 45
        Height = 15
        Caption = 'Label22'
        Color = clSilver
        ParentColor = False
        Transparent = True
        Visible = False
      end
      object Label24: TLabel
        Left = 55
        Top = 267
        Width = 45
        Height = 15
        Caption = 'Label22'
        Color = clSilver
        ParentColor = False
        Transparent = True
        Visible = False
      end
      object Label25: TLabel
        Left = 55
        Top = 293
        Width = 45
        Height = 15
        Caption = 'Label22'
        Color = clSilver
        ParentColor = False
        Transparent = True
        Visible = False
      end
      object Label28: TLabel
        Left = 128
        Top = 180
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
      object Image1: TImage
        Left = 608
        Top = 73
        Width = 145
        Height = 176
        Stretch = True
      end
      object Label3: TLabel
        Left = 8
        Top = 124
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
      object Label10: TLabel
        Left = 8
        Top = 151
        Width = 51
        Height = 15
        Caption = 'Hofname'
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
      end
      object Label4: TLabel
        Left = 8
        Top = 180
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
      object Label79: TLabel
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
      object DBText1: TDBText
        Left = 706
        Top = 2
        Width = 74
        Height = 19
        Hint = 'gelb: Datenschutz ein'
        Alignment = taCenter
        Color = clSilver
        DataField = 'Nummer'
        DataSource = DataModule2.DataSource1
        ParentColor = False
        ParentShowHint = False
        ShowHint = True
      end
      object Label80: TLabel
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
      object Label81: TLabel
        Left = 464
        Top = 58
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
      object Edit7: TEdit
        Left = 200
        Top = 210
        Width = 329
        Height = 23
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 39
      end
      object FileListBox2: TFileListBox
        Left = 536
        Top = 8
        Width = 145
        Height = 97
        ItemHeight = 15
        Mask = '_q*.*'
        TabOrder = 37
        Visible = False
      end
      object FileListBox1: TFileListBox
        Left = 424
        Top = 176
        Width = 145
        Height = 17
        ItemHeight = 15
        TabOrder = 33
        Visible = False
      end
      object Memo1: TMemo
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
      object DBNavigator1: TDBNavigator
        Left = 12
        Top = 14
        Width = 120
        Height = 25
        DataSource = DataModule2.DataSource1
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        TabOrder = 1
        BeforeAction = DBNavigator1BeforeAction
        OnClick = DBNavigator1Click
      end
      object DBEdit2: TDBEdit
        Left = 80
        Top = 91
        Width = 370
        Height = 23
        DataField = 'Vornamen'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 2
        OnExit = DBEdit2Exit
      end
      object DBEdit3: TDBEdit
        Left = 80
        Top = 119
        Width = 370
        Height = 23
        DataField = 'Beruf'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 3
        OnExit = DBEdit3Exit
      end
      object StringGrid1: TStringGrid
        Left = -1
        Top = 341
        Width = 398
        Height = 173
        Hint = 'Einfügen/entfernen mit rechter Maustaste'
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
        PopupMenu = PopupMenu1
        ScrollBars = ssVertical
        ShowHint = True
        TabOrder = 24
        OnDblClick = StringGrid1DblClick
        OnRowMoved = StringGrid1RowMoved
        ColWidths = (
          9
          43
          183
          47
          49
          60
        )
      end
      object StringGrid2: TStringGrid
        Left = 400
        Top = 341
        Width = 384
        Height = 173
        Hint = 'Einfügen/entfernen mit rechter Maustaste'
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
        PopupMenu = PopupMenu2
        ScrollBars = ssVertical
        ShowHint = True
        TabOrder = 25
        OnDblClick = StringGrid2DblClick
        OnRowMoved = StringGrid2RowMoved
        ColWidths = (
          9
          45
          183
          47
          46
          64
        )
      end
      object DBEdit5: TDBEdit
        Left = 706
        Top = 24
        Width = 74
        Height = 23
        HelpKeyword = ' '
        HelpContext = 4
        TabStop = False
        DataField = 'IDNR'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 26
        OnMouseDown = DBEdit5MouseDown
      end
      object DBEdit6: TDBEdit
        Left = 80
        Top = 148
        Width = 370
        Height = 23
        DataField = 'Hausname'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 4
        OnExit = DBEdit6Exit
      end
      object Edit1: TEdit
        Left = 200
        Top = 4
        Width = 318
        Height = 20
        Hint = 'Einfügen/entfernen mit rechter Maustaste'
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
        PopupMenu = PopupMenu3
        ReadOnly = True
        ShowHint = True
        TabOrder = 27
        Text = 'Edit1'
        OnDblClick = Edit1DblClick
      end
      object Edit2: TEdit
        Left = 200
        Top = 28
        Width = 317
        Height = 20
        Hint = 'Einfügen/entfernen mit rechter Maustaste'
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
        PopupMenu = PopupMenu4
        ReadOnly = True
        ShowHint = True
        TabOrder = 28
        Text = 'Edit2'
        OnDblClick = Edit2DblClick
      end
      object DBEdit7: TDBEdit
        Left = 80
        Top = 178
        Width = 25
        Height = 23
        DataField = 'Geschlecht'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 5
        OnExit = DBEdit7Exit
      end
      object DBEdit8: TDBEdit
        Left = 80
        Top = 209
        Width = 25
        Height = 23
        DataField = 'Gebtag'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 7
        OnChange = DBEdit8Change
        OnExit = DBEdit8Exit
      end
      object DBEdit9: TDBEdit
        Left = 112
        Top = 209
        Width = 25
        Height = 23
        DataField = 'Gebmonat'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 8
        OnChange = DBEdit9Change
        OnExit = DBEdit9Exit
      end
      object DBEdit10: TDBEdit
        Left = 144
        Top = 209
        Width = 45
        Height = 23
        DataField = 'Gebjahr'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 9
        OnChange = DBEdit10Change
        OnExit = DBEdit10Exit
      end
      object DBEdit12: TDBEdit
        Left = 80
        Top = 236
        Width = 25
        Height = 23
        DataField = 'Tauftag'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 11
        OnExit = DBEdit12Exit
      end
      object DBEdit13: TDBEdit
        Left = 112
        Top = 236
        Width = 25
        Height = 23
        DataField = 'Taufmonat'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 12
        OnExit = DBEdit13Exit
      end
      object DBEdit14: TDBEdit
        Left = 144
        Top = 236
        Width = 45
        Height = 23
        DataField = 'Taufjahr'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 13
        OnExit = DBEdit14Exit
      end
      object DBEdit16: TDBEdit
        Left = 80
        Top = 263
        Width = 25
        Height = 23
        DataField = 'Sttag'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 15
        OnExit = DBEdit16Exit
      end
      object DBEdit17: TDBEdit
        Left = 112
        Top = 263
        Width = 25
        Height = 23
        DataField = 'Stmonat'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 16
        OnExit = DBEdit17Exit
      end
      object DBEdit18: TDBEdit
        Left = 144
        Top = 263
        Width = 45
        Height = 23
        DataField = 'Stjahr'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 17
        OnExit = DBEdit18Exit
      end
      object DBEdit20: TDBEdit
        Left = 80
        Top = 290
        Width = 25
        Height = 23
        DataField = 'Begtag'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 20
        OnExit = DBEdit20Exit
      end
      object DBEdit21: TDBEdit
        Left = 112
        Top = 290
        Width = 25
        Height = 23
        DataField = 'Begmonat'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 21
        OnExit = DBEdit21Exit
      end
      object DBEdit22: TDBEdit
        Left = 144
        Top = 290
        Width = 45
        Height = 23
        DataField = 'Begjahr'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 22
        OnExit = DBEdit22Exit
      end
      object DBEdit4: TDBEdit
        Left = 534
        Top = 263
        Width = 107
        Height = 23
        DataField = 'Alter'
        DataSource = DataModule2.DataSource1
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 19
      end
      object DBCheckBox1: TDBCheckBox
        Left = 279
        Top = 176
        Width = 47
        Height = 25
        TabStop = False
        Caption = ' lebt'
        DataField = 'Lebt'
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 30
        ValueChecked = 'j'
        ValueUnchecked = 'n'
        OnExit = DBCheckBox1Exit
      end
      object UpDown1: TUpDown
        Left = 760
        Top = 223
        Width = 17
        Height = 30
        Min = 0
        Position = 0
        TabOrder = 32
        Wrap = False
        OnClick = UpDown1Click
      end
      object DBEdit69: TDBEdit
        Left = 552
        Top = 32
        Width = 121
        Height = 23
        DataField = 'Nummer'
        DataSource = DataModule2.DataSource1
        TabOrder = 34
        Visible = False
        OnChange = DBEdit69Change
      end
      object DBComboBox2: TDBComboBox
        Left = 201
        Top = 178
        Width = 46
        Height = 23
        DataField = 'Religion'
        DataSource = DataModule2.DataSource1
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
          'zj'
        )
        ParentFont = False
        TabOrder = 6
      end
      object DBGrid3: TDBGrid
        Left = 462
        Top = 75
        Width = 320
        Height = 208
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Arial'
        Font.Style = []
        Options = [dgEditing, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgConfirmDelete, dgCancelOnExit]
        ParentFont = False
        TabOrder = 36
        TitleFont.Charset = ANSI_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -13
        TitleFont.Name = 'Arial'
        TitleFont.Style = [fsBold]
        OnDblClick = DBGrid3DblClick
        OnExit = DBGrid3Exit
        OnKeyDown = DBGrid3KeyDown
      end
      object DBComboBox3: TDBComboBox
        Left = 394
        Top = 178
        Width = 57
        Height = 24
        DataField = 'Kistat'
        DataSource = DataModule2.DataSource1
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
        )
        ParentFont = False
        TabOrder = 35
        TabStop = False
        OnChange = DBComboBox3Change
        OnExit = DBComboBox3Exit
      end
      object ComboBox4: TComboBox
        Left = 80
        Top = 63
        Width = 370
        Height = 21
        Style = csSimple
        ItemHeight = 15
        Sorted = True
        TabOrder = 0
        OnDblClick = ComboBox4DblClick
        OnExit = ComboBox4Exit
      end
      object ComboBox6: TComboBox
        Left = 200
        Top = 209
        Width = 330
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 15
        ParentFont = False
        Sorted = True
        TabOrder = 10
        OnExit = ComboBox4Exit
      end
      object ComboBox7: TComboBox
        Left = 200
        Top = 236
        Width = 330
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 15
        ParentFont = False
        Sorted = True
        TabOrder = 14
        OnExit = ComboBox4Exit
      end
      object ComboBox8: TComboBox
        Left = 200
        Top = 263
        Width = 330
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 15
        ParentFont = False
        Sorted = True
        TabOrder = 18
        OnExit = ComboBox4Exit
      end
      object ComboBox9: TComboBox
        Left = 200
        Top = 289
        Width = 330
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 15
        ParentFont = False
        Sorted = True
        TabOrder = 23
        OnExit = ComboBox4Exit
      end
      object StringGrid5: TStringGrid
        Left = 439
        Top = 74
        Width = 345
        Height = 248
        Hint = 'Schließen: Click und ESC-Taste; Speichern: re.Maustaste'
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
        OnDblClick = StringGrid5DblClick
        OnKeyDown = StringGrid5KeyDown
        OnMouseDown = StringGrid5MouseDown
        ColWidths = (
          51
          161
          55
          55
        )
      end
      object Edit3: TEdit
        Left = 80
        Top = 63
        Width = 367
        Height = 23
        TabOrder = 38
      end
      object Edit11: TEdit
        Left = 200
        Top = 236
        Width = 329
        Height = 23
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 40
      end
      object Edit12: TEdit
        Left = 200
        Top = 263
        Width = 329
        Height = 23
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 41
      end
      object Edit16: TEdit
        Left = 200
        Top = 289
        Width = 329
        Height = 23
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 42
      end
      object Button1: TButton
        Left = 592
        Top = 320
        Width = 75
        Height = 25
        Caption = 'Button1'
        TabOrder = 43
        Visible = False
        OnClick = Button1Click
      end
    end
    object TabSheet3: TTabSheet
      Caption = 'Details'
      ImageIndex = 2
      OnEnter = TabSheet3Enter
      OnExit = TabSheet3Exit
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 29
        OnExit = DBEdit55Exit
      end
      object DBEdit60: TDBEdit
        Left = 45
        Top = 314
        Width = 344
        Height = 24
        AutoSize = False
        DataField = 'Todesurs'
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 23
        OnExit = DBEdit52Exit
      end
      object DBEdit51: TDBEdit
        Left = 69
        Top = 286
        Width = 23
        Height = 24
        AutoSize = False
        DataField = 'Stmonat'
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 17
        OnExit = DBEdit47Exit
      end
      object DBEdit44: TDBEdit
        Left = 93
        Top = 201
        Width = 39
        Height = 24
        AutoSize = False
        DataField = 'Gebjahr'
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 12
        OnExit = DBEdit44Exit
      end
      object DBEdit43: TDBEdit
        Left = 69
        Top = 201
        Width = 23
        Height = 24
        AutoSize = False
        DataField = 'Gebmonat'
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 6
        OnExit = DBEdit40Exit
      end
      object DBComboBox7: TDBComboBox
        Left = 196
        Top = 172
        Width = 45
        Height = 23
        DataField = 'Religion'
        DataSource = DataModule2.DataSource1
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
          'zj'
        )
        ParentFont = False
        Sorted = True
        TabOrder = 7
        OnExit = DBComboBox7Exit
      end
      object DBCheckBox2: TDBCheckBox
        Left = 280
        Top = 172
        Width = 47
        Height = 24
        TabStop = False
        Caption = ' lebt'
        DataField = 'Lebt'
        DataSource = DataModule2.DataSource1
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
        DataSource = DataModule2.DataSource1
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
        OnExit = Edit6Exit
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
        OnExit = Edit10Exit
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
        OnExit = Edit13Exit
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
          OnChange = ComboBox5Change
          OnExit = ComboBox5Exit
          Items.Strings = (
            'Eheschliessung'
            'Verlobung'
            'Lebensgemeinschaft'
            'andere Beziehung'
          )
        end
      end
      object DBEdit32: TDBEdit
        Left = 70
        Top = 117
        Width = 346
        Height = 24
        AutoSize = False
        DataField = 'Beruf'
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        MaxLength = 80
        ParentFont = False
        TabOrder = 4
        OnExit = DBEdit32Exit
      end
      object DBEdit33: TDBEdit
        Left = 70
        Top = 88
        Width = 316
        Height = 24
        AutoSize = False
        DataField = 'Vornamen'
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        MaxLength = 80
        ParentFont = False
        TabOrder = 2
        OnExit = DBEdit33Exit
      end
      object ComboBox1: TComboBox
        Left = 224
        Top = 379
        Width = 338
        Height = 23
        Hint = 'neuer Ort: re.Maustaste; löschen: ESC'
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
        OnExit = ComboBox20Exit
        OnKeyPress = ComboBox1KeyPress
      end
      object ComboBox2: TComboBox
        Left = 224
        Top = 435
        Width = 338
        Height = 23
        Hint = 'neuer Ort: re.Maustaste; löschen: ESC'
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
        OnExit = ComboBox20Exit
        OnKeyPress = ComboBox2KeyPress
      end
      object ComboBox3: TComboBox
        Left = 224
        Top = 488
        Width = 338
        Height = 23
        Hint = 'neuer Ort: re.Maustaste; löschen: ESC'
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
        OnExit = ComboBox20Exit
        OnKeyPress = ComboBox3KeyPress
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
        OnExit = ComboBox4Exit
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
        OnExit = ComboBox11Exit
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
        OnExit = ComboBox11Exit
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
        OnExit = ComboBox11Exit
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
        OnExit = ComboBox11Exit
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
        OnExit = ComboBox11Exit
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
        OnExit = ComboBox4Exit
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
        OnExit = ComboBox4Exit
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
        OnExit = ComboBox4Exit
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
        OnExit = ComboBox4Exit
      end
      object DBEdit19: TDBEdit
        Left = 480
        Top = 88
        Width = 300
        Height = 24
        TabStop = False
        AutoSize = False
        DataField = 'Rufname'
        DataSource = DataModule2.DataSource1
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBlack
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        MaxLength = 40
        ParentFont = False
        TabOrder = 3
        OnExit = DBEdit32Exit
      end
    end
    object TabSheet4: TTabSheet
      Caption = 'Ehen u.a.'
      ImageIndex = 3
      OnEnter = TabSheet4Enter
      OnExit = TabSheet4Exit
      OnShow = TabSheet4Show
      object Shape8: TShape
        Left = 41
        Top = 237
        Width = 712
        Height = 268
        Brush.Style = bsClear
      end
      object Shape6: TShape
        Left = 53
        Top = 336
        Width = 685
        Height = 1
      end
      object Shape7: TShape
        Left = 53
        Top = 436
        Width = 686
        Height = 1
      end
      object Label62: TLabel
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
      object Label36: TLabel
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
      object Label37: TLabel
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
      object Label38: TLabel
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
      object Label54: TLabel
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
      object Label51: TLabel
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
      object Label55: TLabel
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
      object Label56: TLabel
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
      object Label61: TLabel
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
      object Label65: TLabel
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
      object Label66: TLabel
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
      object Label67: TLabel
        Left = 44
        Top = 13
        Width = 3
        Height = 15
        Color = clSilver
        ParentColor = False
      end
      object Label69: TLabel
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
      object Label71: TLabel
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
      object Label70: TLabel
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
      object StringGrid3: TStringGrid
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
        OnClick = StringGrid3Click
        ColWidths = (
          59
          224
          61
          60
          63
        )
      end
      object DBEdit35: TDBEdit
        Left = 226
        Top = 247
        Width = 24
        Height = 23
        DataField = 'Htag'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 0
      end
      object DBEdit36: TDBEdit
        Left = 254
        Top = 247
        Width = 24
        Height = 23
        DataField = 'Hmonat'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 1
      end
      object DBEdit37: TDBEdit
        Left = 282
        Top = 247
        Width = 46
        Height = 23
        DataField = 'Hjahr'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 2
        OnExit = DBEdit37Exit
      end
      object DBEdit38: TDBEdit
        Left = 226
        Top = 277
        Width = 509
        Height = 23
        DataField = 'Trauz'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 4
      end
      object DBEdit39: TDBEdit
        Left = 226
        Top = 348
        Width = 24
        Height = 23
        DataField = 'Satag'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 6
      end
      object DBEdit41: TDBEdit
        Left = 254
        Top = 348
        Width = 24
        Height = 23
        DataField = 'Samonat'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 7
      end
      object DBEdit45: TDBEdit
        Left = 282
        Top = 348
        Width = 46
        Height = 23
        DataField = 'Sajahr'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 8
        OnExit = DBEdit45Exit
      end
      object DBEdit46: TDBEdit
        Left = 226
        Top = 378
        Width = 509
        Height = 23
        DataField = 'Satrauz'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 10
      end
      object DBComboBox1: TDBComboBox
        Left = 533
        Top = 43
        Width = 181
        Height = 23
        DataField = 'Verbind'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 15
        Items.Strings = (
          'Eheschliessung'
          'Verlobung'
          'Lebensgemeinschaft'
          'andere Beziehung'
        )
        ParentFont = False
        TabOrder = 18
        TabStop = False
        OnExit = DBComboBox1Exit
      end
      object DBEdit61: TDBEdit
        Left = 226
        Top = 447
        Width = 24
        Height = 23
        DataField = 'Schtag'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 12
      end
      object DBEdit62: TDBEdit
        Left = 254
        Top = 447
        Width = 24
        Height = 23
        DataField = 'Schmonat'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 13
      end
      object DBEdit63: TDBEdit
        Left = 282
        Top = 447
        Width = 46
        Height = 23
        DataField = 'Schjahr'
        DataSource = DataModule2.DataSource5
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
        TabOrder = 14
        OnExit = DBEdit63Exit
      end
      object ComboBox20: TComboBox
        Left = 336
        Top = 247
        Width = 260
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 0
        ParentFont = False
        TabOrder = 3
        OnExit = ComboBox20Exit
      end
      object ComboBox21: TComboBox
        Left = 336
        Top = 348
        Width = 260
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 0
        ParentFont = False
        TabOrder = 9
        OnExit = ComboBox20Exit
      end
      object ComboBox22: TComboBox
        Left = 336
        Top = 447
        Width = 260
        Height = 23
        Style = csSimple
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ItemHeight = 0
        ParentFont = False
        TabOrder = 15
        OnExit = ComboBox20Exit
      end
      object ComboBox23: TComboBox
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
        OnExit = ComboBox11Exit
      end
      object ComboBox24: TComboBox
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
        OnExit = ComboBox11Exit
      end
      object ComboBox25: TComboBox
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
        OnExit = ComboBox11Exit
      end
    end
    object TabSheet5: TTabSheet
      Caption = 'Geschwister'
      ImageIndex = 4
      OnEnter = TabSheet5Enter
      object Label26: TLabel
        Left = 200
        Top = 27
        Width = 3
        Height = 15
        Color = clSilver
        ParentColor = False
      end
      object StringGrid4: TStringGrid
        Left = 195
        Top = 79
        Width = 398
        Height = 306
        Hint = 'Doppelclick auf Name (oder Eingabetaste) wechselt zur ausgewählten Person'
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
        OnDblClick = StringGrid4DblClick
        ColWidths = (
          54
          245
          64
          64
          33
        )
      end
    end
    object TabSheet6: TTabSheet
      Caption = 'Text'
      ImageIndex = 5
      OnEnter = TabSheet6Enter
      object Label21: TLabel
        Left = 48
        Top = 11
        Width = 3
        Height = 15
        Color = clSilver
        ParentColor = False
      end
      object DBMemo1: TDBMemo
        Left = 48
        Top = 40
        Width = 617
        Height = 433
        Hint = 'Zeilenumbruch mit [Strg][Eingabetaste]'
        DataField = 'Kommentar'
        DataSource = DataModule2.DataSource1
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
        OnExit = DBMemo1Exit
      end
    end
    object TabSheet7: TTabSheet
      ImageIndex = 6
      ParentShowHint = False
      ShowHint = True
      TabVisible = False
      OnEnter = TabSheet7Enter
      OnMouseDown = TabSheet7MouseDown
      object Label27: TLabel
        Left = 34
        Top = 15
        Width = 3
        Height = 15
        Color = clSilver
        ParentColor = False
      end
      object DBGrid2: TDBGrid
        Left = 31
        Top = 48
        Width = 716
        Height = 433
        Hint = 'Auswahl durch Doppelclick auf Name oder <ENTER>;  Schließen auch mit <ESC>'
        DataSource = DataModule2.DataSource9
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
        OnDblClick = DBGrid2DblClick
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
    object TabSheet8: TTabSheet
      Caption = 'Adresse'
      ImageIndex = 7
      OnEnter = TabSheet8Enter
      object Label78: TLabel
        Left = 77
        Top = 39
        Width = 3
        Height = 15
        Color = clSilver
        ParentColor = False
      end
      object Panel2: TPanel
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
        object Label73: TLabel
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
        object Label74: TLabel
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
        object Label75: TLabel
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
        object Label76: TLabel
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
        object Label77: TLabel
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
        object Shape9: TShape
          Left = 8
          Top = 240
          Width = 399
          Height = 1
        end
        object Label82: TLabel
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
        object Label83: TLabel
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
        object Label84: TLabel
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
        object Shape10: TShape
          Left = 416
          Top = 23
          Width = 201
          Height = 327
          Brush.Color = clBtnFace
        end
        object Shape11: TShape
          Left = 416
          Top = 240
          Width = 201
          Height = 1
        end
        object Label86: TLabel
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
        object Label87: TLabel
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
        object Label85: TLabel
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
        object Label88: TLabel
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
        object Label89: TLabel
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
        object Label90: TLabel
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
        object Label91: TLabel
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
        object Label92: TLabel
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
        object Label93: TLabel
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
        object DBEdit64: TDBEdit
          Left = 104
          Top = 40
          Width = 297
          Height = 19
          AutoSize = False
          DataField = 'Adr1'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 0
        end
        object DBEdit65: TDBEdit
          Left = 104
          Top = 80
          Width = 297
          Height = 20
          AutoSize = False
          DataField = 'Adr2'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 1
        end
        object DBEdit66: TDBEdit
          Left = 104
          Top = 120
          Width = 297
          Height = 19
          AutoSize = False
          DataField = 'PLZ'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 2
        end
        object DBEdit68: TDBEdit
          Left = 104
          Top = 200
          Width = 297
          Height = 19
          AutoSize = False
          DataField = 'Adrzus'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 4
        end
        object DBEdit1: TDBEdit
          Left = 104
          Top = 256
          Width = 297
          Height = 19
          AutoSize = False
          DataField = 'Tel'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 5
        end
        object DBEdit11: TDBEdit
          Left = 104
          Top = 288
          Width = 297
          Height = 19
          AutoSize = False
          DataField = 'Ema'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 6
        end
        object DBEdit15: TDBEdit
          Left = 104
          Top = 320
          Width = 297
          Height = 19
          AutoSize = False
          DataField = 'Ur'
          DataSource = DataModule2.DataSource1
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clBlack
          Font.Height = -12
          Font.Name = 'Arial'
          Font.Style = []
          ParentFont = False
          TabOrder = 7
        end
        object ComboBox26: TComboBox
          Left = 104
          Top = 157
          Width = 298
          Height = 24
          Style = csSimple
          ItemHeight = 0
          TabOrder = 3
          OnExit = ComboBox4Exit
        end
      end
    end
    object TabSheet9: TTabSheet
      Caption = 'Bilder'
      ImageIndex = 8
      OnExit = TabSheet9Exit
      OnShow = TabSheet9Show
      object Image2: TImage
        Left = 10
        Top = 22
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image3: TImage
        Left = 122
        Top = 22
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image4: TImage
        Left = 234
        Top = 22
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image5: TImage
        Left = 346
        Top = 22
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image6: TImage
        Left = 458
        Top = 22
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image7: TImage
        Left = 570
        Top = 22
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image13: TImage
        Left = 570
        Top = 147
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image12: TImage
        Left = 458
        Top = 147
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image11: TImage
        Left = 346
        Top = 147
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image10: TImage
        Left = 234
        Top = 147
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image9: TImage
        Left = 122
        Top = 147
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image8: TImage
        Left = 10
        Top = 147
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image14: TImage
        Left = 10
        Top = 274
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image15: TImage
        Left = 122
        Top = 274
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image16: TImage
        Left = 234
        Top = 274
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image17: TImage
        Left = 346
        Top = 274
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image18: TImage
        Left = 458
        Top = 274
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image19: TImage
        Left = 570
        Top = 274
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image26: TImage
        Left = 682
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image25: TImage
        Left = 570
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image24: TImage
        Left = 458
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image23: TImage
        Left = 346
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image22: TImage
        Left = 234
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image21: TImage
        Left = 122
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Image20: TImage
        Left = 10
        Top = 400
        Width = 89
        Height = 97
        Proportional = True
        Stretch = True
        OnClick = Image2Click
      end
      object Label94: TLabel
        Left = 688
        Top = 80
        Width = 3
        Height = 15
        Visible = False
      end
      object Label95: TLabel
        Left = 688
        Top = 16
        Width = 3
        Height = 15
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Arial'
        Font.Style = []
        ParentFont = False
      end
      object Label96: TLabel
        Left = 688
        Top = 112
        Width = 3
        Height = 15
        Visible = False
      end
      object Label97: TLabel
        Left = 688
        Top = 144
        Width = 3
        Height = 15
        Visible = False
      end
      object Label98: TLabel
        Left = 688
        Top = 48
        Width = 3
        Height = 15
      end
      object Label72: TLabel
        Left = 8
        Top = 0
        Width = 3
        Height = 14
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Arial'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
  end
  object MainMenu1: TMainMenu
    Left = 712
    Top = 220
    object Datei1: TMenuItem
      Caption = 'Datei'
      object GebDatumTaufdatum1: TMenuItem
        Caption = 'Geb.-Datum -> Taufdatum'
        Enabled = False
        Visible = False
        OnClick = GebDatumTaufdatum1Click
      end
      object N32: TMenuItem
        Caption = '-'
        Enabled = False
        Visible = False
      end
      object Datenlschen1: TMenuItem
        Caption = 'alle Daten löschen'
        HelpContext = 1
        OnClick = Datenlschen1Click
      end
      object N3: TMenuItem
        Caption = '-'
      end
      object IDSatznr1: TMenuItem
        Caption = 'ID = Satznr.'
        HelpContext = 2
        OnClick = IDSatznr1Click
      end
      object IDslschen1: TMenuItem
        Caption = 'IDs löschen'
        HelpContext = 3
        OnClick = IDslschen1Click
      end
      object N4: TMenuItem
        Caption = '-'
      end
      object Datenschutzein1: TMenuItem
        Caption = 'Datenschutz ein'
        HelpContext = 56
        OnClick = Datenschutzein1Click
      end
      object Datenschutzaus1: TMenuItem
        Caption = 'Datenschutz aus'
        HelpContext = 56
        OnClick = Datenschutzaus1Click
      end
      object N5: TMenuItem
        Caption = '-'
      end
      object Druckereinstellung1: TMenuItem
        Caption = 'Druckereinstellung'
        HelpContext = 19
        OnClick = Druckereinstellung1Click
      end
      object Bildschirmdrucken1: TMenuItem
        Caption = 'Bildschirm drucken'
        HelpContext = 40
        ShortCut = 32848
        OnClick = Bildschirmdrucken1Click
      end
      object N7: TMenuItem
        Caption = '-'
      end
      object ExcelExport1: TMenuItem
        Caption = 'Excel-Export'
        HelpContext = 401
        OnClick = ExcelExport1Click
      end
      object N6: TMenuItem
        Caption = '-'
      end
      object EhenKiordnen1: TMenuItem
        Caption = 'Ehen/Kinder ordnen'
        HelpContext = 111
        OnClick = EhenKiordnen1Click
      end
      object N28: TMenuItem
        Caption = '-'
      end
      object beenden1: TMenuItem
        Caption = 'beenden'
        ShortCut = 32856
        OnClick = beenden1Click
      end
    end
    object Datenaustausch1: TMenuItem
      Caption = 'Datenaustausch'
      object AHNENDOSeinlesen1: TMenuItem
        Caption = 'AHNEN DOS einlesen'
        Enabled = False
        HelpContext = 2
        Visible = False
        OnClick = AHNENDOSeinlesen1Click
      end
      object OSBeinlesen1: TMenuItem
        Caption = 'OSB einlesen'
        Enabled = False
        HelpContext = 3
        Visible = False
        OnClick = OSBeinlesen1Click
      end
      object N22: TMenuItem
        Caption = '-'
        Visible = False
      end
      object GedcomDateischreiben1: TMenuItem
        Caption = 'Gedcom-Datei schreiben'
        HelpContext = 5
        OnClick = GedcomDateischreiben1Click
      end
      object GedcomDateieinlesen1: TMenuItem
        Caption = 'Gedcom-Datei einlesen'
        HelpContext = 400
        OnClick = GedcomDateieinlesen1Click
      end
      object N18: TMenuItem
        Caption = '-'
      end
      object GedcomXMLschreiben1: TMenuItem
        Caption = 'Gedcom-XML schreiben'
        Enabled = False
        Visible = False
      end
      object GedcomXMLeinlesen1: TMenuItem
        Caption = 'Gedcom-XML einlesen'
        Enabled = False
        Visible = False
      end
      object N19: TMenuItem
        Caption = '-'
        Visible = False
      end
      object FOKODateierstellen1: TMenuItem
        Caption = 'FOKO-Datei erstellen'
        HelpContext = 7
        OnClick = FOKODateierstellen1Click
      end
      object FOKODateieditieren1: TMenuItem
        Caption = 'FOKO-Datei editieren'
        HelpContext = 16
        OnClick = FOKODateieditieren1Click
      end
      object N14: TMenuItem
        Caption = '-'
      end
      object inyTafelerstellen1: TMenuItem
        Caption = 'Tiny-Tafel erstellen'
        HelpContext = 6
        OnClick = inyTafelerstellen1Click
      end
      object N13: TMenuItem
        Caption = '-'
      end
      object Adressendateischreiben1: TMenuItem
        Caption = 'Adressendatei schreiben'
        HelpContext = 38
        OnClick = Adressendateischreiben1Click
      end
    end
    object Datensatz1: TMenuItem
      Caption = 'Datensatz'
      object neu1: TMenuItem
        Caption = 'neu'
        HelpContext = 402
        OnClick = neu1Click
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object schen1: TMenuItem
        Caption = 'löschen'
        HelpContext = 403
        OnClick = schen1Click
      end
    end
    object Suchen1: TMenuItem
      Caption = 'Suchen'
      object DatensatzNr1: TMenuItem
        Caption = 'Datensatz-Nr.'
        HelpContext = 9
        OnClick = DatensatzNr1Click
      end
      object N8: TMenuItem
        Caption = '-'
      end
      object GlobaleSuche1: TMenuItem
        Caption = 'Globale Suche'
        HelpContext = 22
        OnClick = GlobaleSuche1Click
      end
      object N27: TMenuItem
        Caption = '-'
      end
      object Partnersuche1: TMenuItem
        Caption = 'Partnersuche'
        HelpContext = 57
        OnClick = Partnersuche1Click
      end
      object LetzteSuche1: TMenuItem
        Caption = 'Letzte Suche'
        object anzeigen1: TMenuItem
          Caption = 'anzeigen'
          HelpContext = 58
          OnClick = anzeigen1Click
        end
        object drucken1: TMenuItem
          Caption = 'drucken'
          HelpContext = 58
          OnClick = drucken1Click
        end
      end
      object N20: TMenuItem
        Caption = '-'
      end
      object Verwandtschaft1: TMenuItem
        Caption = 'Verwandtschaft'
        OnClick = Verwandtschaft1Click
      end
      object Vettern1: TMenuItem
        Caption = 'Vettern'
        OnClick = Vettern1Click
      end
      object Basen1: TMenuItem
        Caption = 'Basen'
        OnClick = Basen1Click
      end
    end
    object Listen1: TMenuItem
      Caption = 'Listen'
      object Familienblatt2: TMenuItem
        Caption = 'Familienblatt'
        HelpContext = 12
        OnClick = Familienblatt2Click
      end
      object FamilienblattHTML1: TMenuItem
        Caption = 'Familienblatt HTML'
        HelpContext = 404
        OnClick = FamilienblattHTML1Click
      end
      object FamGrafik1: TMenuItem
        Caption = 'Familien-Grafik'
        HelpContext = 405
        OnClick = FamGrafik1Click
      end
      object N15: TMenuItem
        Caption = '-'
      end
      object OFBDruck1: TMenuItem
        Caption = 'OFB-Druck'
        HelpContext = 20
        OnClick = OFBDruck1Click
      end
      object N11: TMenuItem
        Caption = '-'
      end
      object Namensliste1: TMenuItem
        Caption = 'Namensliste'
        object allePersonen1: TMenuItem
          Caption = 'alle Personen'
          HelpContext = 60
          OnClick = allePersonen1Click
        end
        object frbestimmtenOrt1: TMenuItem
          Caption = 'für bestimmten Ort'
          HelpContext = 58
          OnClick = frbestimmtenOrt1Click
        end
      end
      object Ortsliste1: TMenuItem
        Caption = 'Ortsliste'
        object allePersonen2: TMenuItem
          Caption = 'alle Personen'
          HelpContext = 61
          OnClick = allePersonen2Click
        end
        object Probandenname1: TMenuItem
          Caption = 'Probandenname'
          HelpContext = 28
          OnClick = Probandenname1Click
        end
      end
      object Quellenliste1: TMenuItem
        Caption = 'Quellenliste'
        Visible = False
        OnClick = Quellenliste1Click
      end
      object N12: TMenuItem
        Caption = '-'
      end
      object NamensListeeditieren1: TMenuItem
        Caption = 'Namens-Verwaltung'
        HelpContext = 69
        OnClick = NamensListeeditieren1Click
      end
      object OrtsDatei1: TMenuItem
        Caption = 'Orts-Verwaltung'
        HelpContext = 70
        OnClick = OrtsDatei1Click
      end
      object BerufeVerwaltung1: TMenuItem
        Caption = 'Berufe-Verwaltung'
        HelpContext = 32
        OnClick = BerufeVerwaltung1Click
      end
      object QuellenListeeditieren1: TMenuItem
        Caption = 'Quellen-Verwaltung'
        HelpContext = 71
        OnClick = QuellenListeeditieren1Click
      end
      object HofnamenVerwaltung1: TMenuItem
        Caption = 'Hofnamen-Verwaltung'
        OnClick = HofnamenVerwaltung1Click
      end
      object N26: TMenuItem
        Caption = '-'
      end
      object Listenaktualisieren1: TMenuItem
        Caption = 'Listen aktualisieren'
        HelpContext = 14
        OnClick = Listenaktualisieren1Click
      end
    end
    object Vorfahren1: TMenuItem
      Caption = 'Vorfahren'
      object Listen2: TMenuItem
        Caption = 'Listen'
        HelpContext = 49
        OnClick = Listen2Click
      end
      object N21: TMenuItem
        Caption = '-'
      end
      object Spitzenahnen1: TMenuItem
        Caption = 'Spitzenahnen'
        object Proband1: TMenuItem
          Caption = 'Proband'
          HelpContext = 407
          OnClick = Proband1Click
        end
        object allePersonen3: TMenuItem
          Caption = 'alle Personen'
          HelpContext = 406
          OnClick = allePersonen3Click
        end
      end
      object Basisahnen1: TMenuItem
        Caption = 'Basisahnen'
        HelpContext = 408
        OnClick = Basisahnen1Click
      end
      object N25: TMenuItem
        Caption = '-'
      end
      object Grafikalt1: TMenuItem
        Caption = 'Grafik I'
        HelpContext = 54
        OnClick = Grafikalt1Click
      end
      object Grafik1: TMenuItem
        Caption = 'Grafik II'
        HelpContext = 72
        OnClick = Grafik1Click
      end
      object Neu2: TMenuItem
        Caption = '-'
      end
    end
    object Nachfahren1: TMenuItem
      Caption = 'Nachfahren'
      object Liste1: TMenuItem
        Caption = 'Listen'
        HelpContext = 15
        OnClick = Liste1Click
      end
      object geschachtelt1: TMenuItem
        Caption = 'geschachtelt'
        HelpContext = 15
        OnClick = geschachtelt1Click
      end
      object N24: TMenuItem
        Caption = '-'
      end
      object GrafikI1: TMenuItem
        Caption = 'Grafik I'
        HelpContext = 55
        OnClick = GrafikI1Click
      end
      object Grafikneu1: TMenuItem
        Caption = 'Grafik II'
        HelpContext = 73
        OnClick = Grafikneu1Click
      end
    end
    object Kalender1: TMenuItem
      Caption = 'Kalender'
      object GregorianischerKalender1: TMenuItem
        Caption = 'Gregorianischer Kalender'
        HelpContext = 8
        OnClick = GregorianischerKalender1Click
      end
      object FrzRevolutionskalender1: TMenuItem
        Caption = 'Frz.Revolutionskalender'
        HelpContext = 29
        OnClick = FrzRevolutionskalender1Click
      end
      object Osterberechnung1: TMenuItem
        Caption = 'Osterberechnung'
        HelpContext = 10
        OnClick = Osterberechnung1Click
      end
      object ChristlicheNamenstage1: TMenuItem
        Caption = 'Christliche Namenstage'
        HelpContext = 11
        OnClick = ChristlicheNamenstage1Click
      end
    end
    object Bilder1: TMenuItem
      Caption = 'Bilder'
      object einfgen1: TMenuItem
        Caption = 'einfügen'
        HelpContext = 52
        OnClick = einfgen1Click
      end
      object entfernen1: TMenuItem
        Caption = 'entfernen'
        HelpContext = 23
        OnClick = entfernen1Click
      end
      object N17: TMenuItem
        Caption = '-'
      end
      object bmpjpg1: TMenuItem
        Caption = 'bmp -> jpg'
        HelpContext = 24
        OnClick = bmpjpg1Click
      end
      object N16: TMenuItem
        Caption = '-'
      end
      object alleBilderentfernen1: TMenuItem
        Caption = 'alle Bilder entfernen'
        HelpContext = 25
        OnClick = alleBilderentfernen1Click
      end
      object bernehmen1: TMenuItem
        Caption = 'übernehmen'
        HelpContext = 31
        OnClick = bernehmen1Click
      end
    end
    object Datenprfung1: TMenuItem
      Caption = 'Datenprüfung'
      object Prfen1: TMenuItem
        Caption = 'Plausibilitäts-Prüfung'
        HelpContext = 42
        OnClick = Prfen1Click
      end
      object N29: TMenuItem
        Caption = '-'
      end
      object Einzelpersonen1: TMenuItem
        Caption = 'Einzelpersonen '
        HelpContext = 63
        OnClick = Einzelpersonen1Click
      end
      object DoppelteEintrge1: TMenuItem
        Caption = 'Mehrfach-Einträge'
        HelpContext = 64
        OnClick = DoppelteEintrge1Click
      end
      object N30: TMenuItem
        Caption = '-'
      end
      object nichtverknpfteBeziehungen1: TMenuItem
        Caption = 'nicht verknüpfte Beziehungen'
        HelpContext = 65
        OnClick = NichtverknpfteBeziehungen1Click
      end
    end
    object Filter1: TMenuItem
      Caption = 'Filter'
      object ID1: TMenuItem
        Caption = 'ID'
        HelpContext = 66
        OnClick = ID1Click
      end
      object Name1: TMenuItem
        Caption = 'Name'
        HelpContext = 66
        OnClick = Name1Click
      end
      object Hausname1: TMenuItem
        Caption = 'Hofname'
        HelpContext = 66
        OnClick = Hausname1Click
      end
      object N2: TMenuItem
        Caption = '-'
      end
      object aus1: TMenuItem
        Caption = 'aus'
        OnClick = aus1Click
      end
    end
    object Info1: TMenuItem
      Caption = 'Info'
      object Hilfe1: TMenuItem
        Caption = 'Hilfe'
        ShortCut = 112
        OnClick = Hilfe1Click
      end
      object N10: TMenuItem
        Caption = '-'
      end
      object zuAHNENWIN1: TMenuItem
        Caption = 'zu AHNENWIN'
        OnClick = zuAHNENWIN1Click
      end
      object N31: TMenuItem
        Caption = '-'
      end
      object Fenstertitelndern1: TMenuItem
        Caption = 'Fenstertitel ändern'
        OnClick = Fenstertitelndern1Click
      end
    end
    object Datensicherung1: TMenuItem
      Caption = 'Sicherung'
      object Datensichern1: TMenuItem
        Caption = 'Daten sichern'
        HelpContext = 108
        OnClick = Datensichern1Click
      end
      object SicherungsDateieinlesen2: TMenuItem
        Caption = 'Sicherungs-Datei einlesen'
        OnClick = SicherungsDateieinlesen1Click
      end
    end
  end
  object SaveDialog1: TSaveDialog
    Filter = 'Gedcom-Dateien (*.ged)|*.ged|Textdateien (*.txt)|*.txt|Sicherungs-Dateien (*.hej)|*.hej'
    Left = 560
    Top = 221
  end
  object OpenDialog1: TOpenDialog
    Filter = 'AHNEN-Dateien|ahnen.dbf|OSB-Dateien|kibu.dbf|Gedcom-Dateien|*.ged|Text-Dateien|*.txt|Sicherungs-Datei|*.hej|Bilder übernehmen|*.bmp; *.jpg'
    Left = 592
    Top = 221
  end
  object PopupMenu1: TPopupMenu
    OnPopup = PopupMenu1Popup
    Left = 672
    Top = 187
    object Verbindungeinfgen1: TMenuItem
      Caption = 'Verbindung einfügen'
      OnClick = Verbindungeinfgen1Click
    end
    object Verbindunglschen1: TMenuItem
      Caption = 'Verbindung entfernen'
      OnClick = Verbindunglschen1Click
    end
  end
  object PopupMenu2: TPopupMenu
    OnPopup = PopupMenu2Popup
    Left = 704
    Top = 187
    object Kindereinfgen1: TMenuItem
      Caption = 'Kind einfügen'
      HelpContext = 23
      OnClick = Kindereinfgen1Click
    end
    object Kinderentfernen1: TMenuItem
      Caption = 'Kind entfernen'
      HelpContext = 37
      OnClick = Kinderentfernen1Click
    end
  end
  object PopupMenu3: TPopupMenu
    OnPopup = PopupMenu3Popup
    Left = 640
    Top = 220
    object Vatereinfgen1: TMenuItem
      Caption = 'Vater einfügen'
      OnClick = Vatereinfgen1Click
    end
    object Vaterentfernen1: TMenuItem
      Caption = 'Vater entfernen'
      OnClick = Vaterentfernen1Click
    end
  end
  object PopupMenu4: TPopupMenu
    OnPopup = PopupMenu4Popup
    Left = 672
    Top = 220
    object Muttereinfgen1: TMenuItem
      Caption = 'Mutter einfügen'
      OnClick = Muttereinfgen1Click
    end
    object Mutterentfernen1: TMenuItem
      Caption = 'Mutter entfernen'
      OnClick = Mutterentfernen1Click
    end
  end
  object PrintDialog1: TPrintDialog
    Left = 608
    Top = 184
  end
  object OpenPictureDialog1: TOpenPictureDialog
    Left = 520
    Top = 216
  end
  object Query1: TQuery
    DataSource = DataModule2.DataSource1
    Left = 544
    Top = 184
  end
  object DataSource1: TDataSource
    Left = 512
    Top = 184
  end
  object DataSource2: TDataSource
    DataSet = lfbh2
    Left = 673
    Top = 156
  end
  object lfbh2: TClientDataSet
    Active = True
    Aggregates = <>
    FileName = 'lfbh2.xml'
    FieldDefs = <    
      item
        Name = 'Nr'
        Attributes = [faReadonly, faUnNamed]
        DataType = ftAutoInc
      end    
      item
        Name = 'Nm'
        Attributes = [faUnNamed]
        DataType = ftInteger
      end    
      item
        Name = 'Prob'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 6
      end    
      item
        Name = 'Eh'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 70
      end    
      item
        Name = 'Ix'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 50
      end    
      item
        Name = 'Nam'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 50
      end    
      item
        Name = 'Aus'
        Attributes = [faUnNamed]
        DataType = ftInteger
      end    
      item
        Name = 'Hei'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 4
      end>
    IndexDefs = <    
      item
        Name = 'na'
        Fields = 'Nam; Ix'
      end    
      item
        Name = 'num'
        Fields = 'Nm'
      end    
      item
        Name = 'Pro'
        Fields = 'Prob'
      end    
      item
        Name = 'heir'
        Fields = 'hei'
      end>
    IndexName = 'heir'
    Params = <>
    StoreDefs = True
    Left = 705
    Top = 156
    Data = {
      DE0000009619E0BD010000001800000008000000000003000000DE00024E7204
      0001001200010007535542545950450200490008004175746F696E6300024E6D
      04000100100000000450726F6201004900100001000557494454480200020006
      0002456801004900100001000557494454480200020046000249780100490010
      000100055749445448020002003200034E616D01004900100001000557494454
      4802000200320003417573040001001000000003486569010049001000010005
      574944544802000200040001000C4155544F494E4356414C5545040001003CA9
      0000
    }
    object lfbh2Nr: TAutoIncField
      FieldName = 'Nr'
      ReadOnly = True
    end
    object lfbh2Nm: TIntegerField
      FieldName = 'Nm'
    end
    object lfbh2Prob: TStringField
      FieldName = 'Prob'
      Size = 6
    end
    object lfbh2Eh: TStringField
      FieldName = 'Eh'
      Size = 70
    end
    object lfbh2Ix: TStringField
      FieldName = 'Ix'
      Size = 50
    end
    object lfbh2Nam: TStringField
      FieldName = 'Nam'
      Size = 50
    end
    object lfbh2Aus: TIntegerField
      FieldName = 'Aus'
    end
    object lfbh2Hei: TStringField
      FieldName = 'Hei'
      Size = 4
    end
  end
  object DataSource4: TDataSource
    DataSet = Repso2
    Left = 593
    Top = 156
  end
  object Repso2: TClientDataSet
    Active = True
    Aggregates = <>
    FileName = 'repso2.xml'
    FieldDefs = <    
      item
        Name = 'z'
        Attributes = [faReadonly, faUnNamed]
        DataType = ftAutoInc
      end    
      item
        Name = 'nr'
        Attributes = [faUnNamed]
        DataType = ftInteger
      end    
      item
        Name = 'inh'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 255
      end    
      item
        Name = 'inh2'
        Attributes = [faUnNamed]
        DataType = ftMemo
        Size = 10
      end    
      item
        Name = 'alt'
        Attributes = [faUnNamed]
        DataType = ftString
        Size = 30
      end>
    IndexDefs = <    
      item
        Name = 'alt_'
        Fields = 'alt'
      end    
      item
        Name = 'ih'
        Fields = 'inh'
      end    
      item
        Name = 'nro'
        Fields = 'nr'
      end>
    Params = <>
    StoreDefs = True
    Left = 625
    Top = 156
    Data = {
      3E0300009619E0BD0100000018000000050010000000030000008901017A0400
      01001200010007535542545950450200490008004175746F696E6300026E7204
      0001001000000003696E68020049001000010005574944544802000200FF0004
      696E683204004B00100002000753554254595045020049000500546578740005
      5749445448020002000A0003616C740100490010000100055749445448020002
      001E0002000A4348414E47455F4C4F4704008200300000000100000000000000
      0400000002000000000000000400000003000000000000000400000004000000
      0000000004000000050000000000000004000000060000000000000004000000
      0700000000000000040000000800000000000000040000000900000000000000
      040000000A00000000000000040000000B00000002000000080000000C000000
      05000000080000000D00000007000000080000000E0000000900000008000000
      0F0000000A000000080000001000000003000000080000000C4155544F494E43
      56414C554504000100E51D1E00045000DB1D1E0001000000024931050000DC1D
      1E00010000000400405034400900000054656765726E736565024931054000DD
      1D1E0001000000040040533140024931045000DE1D1E00020000000249320500
      00DF1D1E00020000000400405035400B000000576569C39F656E627572670249
      32045000E01D1E0003000000024933050000E11D1E0003000000040040503340
      080000004DC3BC6E6368656E024933045000E21D1E0004000000024934050000
      E31D1E00040000000400405032400A000000486161672F416D70657202493405
      0000E41D1E0004000000040040503140080000004672656973696E670249340C
      0000DC1D1E00010000000400405034400900000054656765726E736565024931
      0C0000DF1D1E00020000000400405035400A000000576569DF656E6275726702
      49320C0000E11D1E0003000000040040503340070000004DFC6E6368656E0249
      330C0000E31D1E00040000000400405032400A000000486161672F416D706572
      0249340C0000E41D1E0004000000040040503140080000004672656973696E67
      0249340C0000DD1D1E0001000000040040533140070000005175656C6C656702
      4931
    }
    object Repso2z: TAutoIncField
      FieldName = 'z'
    end
    object Repso2nr: TIntegerField
      FieldName = 'nr'
    end
    object Repso2inh: TStringField
      FieldName = 'inh'
      Size = 255
    end
    object Repso2inh2: TMemoField
      FieldName = 'inh2'
      BlobType = ftMemo
      Size = 10
    end
    object Repso2alt: TStringField
      FieldName = 'alt'
      Size = 30
    end
  end
  object PrinterSetupDialog1: TPrinterSetupDialog
    Left = 480
    Top = 216
  end
  object ColorDialog1: TColorDialog
    Ctl3D = True
    Left = 560
    Top = 264
  end
end
