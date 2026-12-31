object Form12: TForm12
  Left = 256
  Top = 114
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  ClientHeight = 451
  ClientWidth = 279
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object lblAnzahlGenerationen: TLabel
    Left = 16
    Top = 28
    Width = 105
    Height = 13
    Caption = 'Anzahl Generationen: '
  end
  object lblBeginnmitKekNr: TLabel
    Left = 16
    Top = 60
    Width = 91
    Height = 13
    Caption = 'Beginn mit Kek.Nr.:'
  end
  object sbtFertig: TSpeedButton
    Left = 40
    Top = 415
    Width = 75
    Height = 27
    Caption = 'Fertig'
    Glyph.Data = {
      DE010000424DDE01000000000000760000002800000024000000120000000100
      0400000000006801000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00333333333333
      3333333333333333333333330000333333333333333333333333F33333333333
      00003333344333333333333333388F3333333333000033334224333333333333
      338338F3333333330000333422224333333333333833338F3333333300003342
      222224333333333383333338F3333333000034222A22224333333338F338F333
      8F33333300003222A3A2224333333338F3838F338F33333300003A2A333A2224
      33333338F83338F338F33333000033A33333A222433333338333338F338F3333
      0000333333333A222433333333333338F338F33300003333333333A222433333
      333333338F338F33000033333333333A222433333333333338F338F300003333
      33333333A222433333333333338F338F00003333333333333A22433333333333
      3338F38F000033333333333333A223333333333333338F830000333333333333
      333A333333333333333338330000333333333333333333333333333333333333
      0000}
    NumGlyphs = 2
    OnClick = sbtFertigClick
  end
  object sbtAbbruch: TSpeedButton
    Left = 163
    Top = 415
    Width = 77
    Height = 27
    Caption = 'Abbruch'
    Glyph.Data = {
      DE010000424DDE01000000000000760000002800000024000000120000000100
      0400000000006801000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00333333333333
      333333333333333333333333000033338833333333333333333F333333333333
      0000333911833333983333333388F333333F3333000033391118333911833333
      38F38F333F88F33300003339111183911118333338F338F3F8338F3300003333
      911118111118333338F3338F833338F3000033333911111111833333338F3338
      3333F8330000333333911111183333333338F333333F83330000333333311111
      8333333333338F3333383333000033333339111183333333333338F333833333
      00003333339111118333333333333833338F3333000033333911181118333333
      33338333338F333300003333911183911183333333383338F338F33300003333
      9118333911183333338F33838F338F33000033333913333391113333338FF833
      38F338F300003333333333333919333333388333338FFF830000333333333333
      3333333333333333333888330000333333333333333333333333333333333333
      0000}
    NumGlyphs = 2
    OnClick = sbtAbbruchClick
  end
  object chkBilder: TCheckBox
    Left = 96
    Top = 100
    Width = 97
    Height = 17
    Caption = 'Bilder'
    TabOrder = 0
  end
  object chkKekul233Nr: TCheckBox
    Left = 96
    Top = 132
    Width = 97
    Height = 17
    Caption = 'Kekul'#233'-Nr.'
    TabOrder = 1
  end
  object chkDatensatzNr: TCheckBox
    Left = 96
    Top = 164
    Width = 97
    Height = 17
    Caption = 'Datensatz-Nr.'
    TabOrder = 2
  end
  object chkID: TCheckBox
    Left = 96
    Top = 196
    Width = 97
    Height = 17
    Caption = 'ID'
    TabOrder = 3
  end
  object chkBeruf: TCheckBox
    Left = 96
    Top = 228
    Width = 97
    Height = 17
    Caption = 'Beruf'
    TabOrder = 4
  end
  object chkHofname: TCheckBox
    Left = 96
    Top = 260
    Width = 97
    Height = 17
    Caption = 'Hofname'
    TabOrder = 5
  end
  object chkBekenntnis: TCheckBox
    Left = 96
    Top = 292
    Width = 97
    Height = 17
    Caption = 'Bekenntnis'
    TabOrder = 6
  end
  object panAllemarkieren: TPanel
    Left = 0
    Top = 360
    Width = 278
    Height = 41
    BorderStyle = bsSingle
    TabOrder = 7
    object radAllemarkieren: TRadioButton
      Left = 21
      Top = 11
      Width = 89
      Height = 17
      Caption = 'alle markieren'
      TabOrder = 0
      OnClick = radAllemarkierenClick
    end
    object radMarkierungenl246schen: TRadioButton
      Left = 125
      Top = 11
      Width = 129
      Height = 17
      Caption = 'Markierungen l'#246'schen'
      TabOrder = 1
      OnClick = radMarkierungenl246schenClick
    end
  end
  object SpinEdit1: TSpinEdit
    Left = 128
    Top = 21
    Width = 41
    Height = 22
    MaxValue = 100
    MinValue = 1
    TabOrder = 8
    Value = 1
  end
  object SpinEdit2: TSpinEdit
    Left = 128
    Top = 56
    Width = 113
    Height = 22
    MaxValue = 1000000000
    MinValue = 1
    TabOrder = 9
    Value = 1
  end
  object chkLeereBoxenzeichnen: TCheckBox
    Left = 96
    Top = 324
    Width = 137
    Height = 17
    Caption = 'leere Boxen zeichnen'
    TabOrder = 10
    Visible = False
  end
  object chkZentriert: TCheckBox
    Left = 8
    Top = 100
    Width = 78
    Height = 17
    Caption = 'zentriert'
    TabOrder = 11
    OnClick = chkZentriertClick
  end
  object lblHalbspalten: TLabel
    Left = 8
    Top = 132
    Width = 76
    Height = 13
    Caption = 'Halbspalten:'
  end
  object cmbHalbspalten: TComboBox
    Left = 8
    Top = 148
    Width = 50
    Height = 21
    Style = csDropDownList
    ItemHeight = 13
    ItemIndex = 0
    TabOrder = 12
    Items.Strings = (
      '0'
      '1'
      '2')
    Text = '0'
  end
end
