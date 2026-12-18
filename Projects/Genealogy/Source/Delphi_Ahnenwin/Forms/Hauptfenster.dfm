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
  Menu = mnuDatei
  OldCreateOrder = False
  Position = poScreenCenter
  OnActivate = FormActivate
  OnClose = FormClose
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  OnKeyPress = FormKeyPress
  OnResize = FormResize
  OnShortCut = FormShortCut
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object pagWert1: TPageControl
    Left = 0
    Top = 0
    Width = 792
    Height = 546
    ActivePage = tabBearbeiten
    Align = alClient
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    TabIndex = 1
    TabOrder = 0
    TabStop = False
    OnExit = pagWert1Exit
    OnMouseMove = pagWert1MouseMove
    object tabAuswahl: TTabSheet
      Caption = 'Auswahl'
      ParentShowHint = False
      ShowHint = False
      OnExit = tabAuswahlExit
      OnMouseDown = tabAuswahlMouseDown
      OnShow = tabAuswahlShow
      object AuswahlFrame: TAuswahlFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
    object tabBearbeiten: TTabSheet
      Caption = 'Bearbeiten'
      ImageIndex = 1
      ParentShowHint = False
      ShowHint = False
      OnEnter = tabBearbeitenEnter
      OnExit = tabBearbeitenExit
      OnShow = tabBearbeitenShow
      object BearbeitenFrame: TBearbeitenFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 520
        TabOrder = 0
      end
    end
    object tabDetails: TTabSheet
      Caption = 'Details'
      ImageIndex = 2
      ParentShowHint = False
      ShowHint = False
      OnEnter = tabDetailsEnter
      OnExit = tabDetailsExit
      object DetailsFrame: TDetailsFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
    object tabEhenua: TTabSheet
      Caption = 'Ehen u.a.'
      ImageIndex = 3
      ParentShowHint = False
      ShowHint = False
      OnEnter = tabEhenuaEnter
      OnExit = tabEhenuaExit
      OnShow = tabEhenuaShow
      object EheFrame: TEheFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 520
        TabOrder = 0
      end
    end
    object tabGeschwister: TTabSheet
      Caption = 'Geschwister'
      ImageIndex = 4
      ParentShowHint = False
      ShowHint = False
      OnEnter = tabGeschwisterEnter
      object GeschwisterFrame: TGeschwisterFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
    object tabText: TTabSheet
      Caption = 'Text'
      ImageIndex = 5
      ParentShowHint = False
      ShowHint = False
      OnEnter = tabTextEnter
      object TextFrame: TTextFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
    object tabWert7: TTabSheet
      ImageIndex = 6
      ParentShowHint = False
      ShowHint = True
      TabVisible = False
      OnEnter = tabWert7Enter
      OnExit = tabWert7Exit
      OnMouseDown = tabWert7MouseDown
      object SucheFrame: TSucheFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
    object tabAdresse: TTabSheet
      Caption = 'Adresse'
      ImageIndex = 7
      ParentShowHint = False
      ShowHint = False
      OnEnter = tabAdresseEnter
      object AdresseFrame: TAdresseFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
    object tabBilder: TTabSheet
      Caption = 'Bilder'
      ImageIndex = 8
      ParentShowHint = False
      ShowHint = False
      OnExit = tabBilderExit
      OnShow = tabBilderShow
      object BilderGalerie: TBilderGalerieFrame
        Left = 0
        Top = 0
        Width = 792
        Height = 510
        TabOrder = 0
      end
    end
  end
  object mnuDatei: TMainMenu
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
        Caption = 'alle Daten l'#246'schen'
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
        Caption = 'IDs l'#246'schen'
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
      Caption = '&Datensatz'
      OnClick = Datensatz1Click
      object neu1: TMenuItem
        Caption = '&Neu'
        HelpContext = 402
        object mniNeuAllgemein: TMenuItem
          Caption = '&Allgemein'
          OnClick = neu1Click
        end
        object mniNeuVater: TMenuItem
          Caption = '&Vater'
          OnClick = NeueFamilienpersonClick
        end
        object mniNeuMutter: TMenuItem
          Caption = '&Mutter'
          OnClick = NeueFamilienpersonClick
        end
        object mniNeuKind: TMenuItem
          Caption = '&Kind'
          OnClick = NeueFamilienpersonClick
        end
        object mniNeuPartner: TMenuItem
          Caption = '&Partner'
          OnClick = NeueFamilienpersonClick
        end
        object mniNeuGeschwister: TMenuItem
          Caption = '&Geschwisterteil'
          OnClick = NeueFamilienpersonClick
        end
      end
      object mniVerbinden: TMenuItem
        Caption = '&Verbinden'
        object mniVerbindenVater: TMenuItem
          Caption = '&Vater'
          OnClick = FamilienpersonWaehlenClick
        end
        object mniVerbindenMutter: TMenuItem
          Caption = '&Mutter'
          OnClick = FamilienpersonWaehlenClick
        end
        object mniVerbindenKind: TMenuItem
          Caption = '&Kind'
          OnClick = FamilienpersonWaehlenClick
        end
        object mniVerbindenPartner: TMenuItem
          Caption = '&Partner'
          OnClick = FamilienpersonWaehlenClick
        end
      end
      object mniTrennen: TMenuItem
        Caption = '&Trennen'
        object mniTrennenVater: TMenuItem
          Caption = '&Vater'
        end
        object mniTrennenMutter: TMenuItem
          Caption = '&Mutter'
        end
        object mniTrennenPartner: TMenuItem
          Caption = '&Partner'
        end
        object mniTrennenKinder: TMenuItem
          Caption = '&Kinder'
        end
      end
      object mniGeheZu: TMenuItem
        Caption = '&Gehe zu'
        object mniGeheVater: TMenuItem
          Caption = '&Vater'
        end
        object mniGeheMutter: TMenuItem
          Caption = '&Mutter'
        end
        object mniGehePartner: TMenuItem
          Caption = '&Partner'
        end
        object mniGeheKinder: TMenuItem
          Caption = '&Kinder'
        end
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object schen1: TMenuItem
        Caption = 'l'#246'schen'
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
          Caption = 'f'#252'r bestimmten Ort'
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
        Caption = 'Grafik horiz.'
        HelpContext = 54
        OnClick = Grafikalt1Click
      end
      object Grafik1: TMenuItem
        Caption = 'Grafik vert.'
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
        Caption = 'Grafik horiz.'
        HelpContext = 55
        OnClick = GrafikI1Click
      end
      object Grafikneu1: TMenuItem
        Caption = 'Grafik vert.'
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
        Caption = 'einf'#252'gen'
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
        Caption = #252'bernehmen'
        HelpContext = 31
        OnClick = bernehmen1Click
      end
    end
    object Datenprfung1: TMenuItem
      Caption = 'Datenpr'#252'fung'
      object Prfen1: TMenuItem
        Caption = 'Plausibilit'#228'ts-Pr'#252'fung'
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
        Caption = 'Mehrfach-Eintr'#228'ge'
        HelpContext = 64
        OnClick = DoppelteEintrge1Click
      end
      object N30: TMenuItem
        Caption = '-'
      end
      object nichtverknpfteBeziehungen1: TMenuItem
        Caption = 'nicht verkn'#252'pfte Beziehungen'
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
        Caption = 'Fenstertitel '#228'ndern'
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
  object dlgWert1: TSaveDialog
    Filter = 
      'Gedcom-Dateien (*.ged)|*.ged|Textdateien (*.txt)|*.txt|Sicherung' +
      's-Dateien (*.hej)|*.hej'
    Left = 560
    Top = 221
  end
  object dlgWert12: TOpenDialog
    Filter = 
      'AHNEN-Dateien|ahnen.dbf|OSB-Dateien|kibu.dbf|Gedcom-Dateien|*.ge' +
      'd|Text-Dateien|*.txt|Sicherungs-Datei|*.hej|Bilder '#252'bernehmen|*.' +
      'bmp; *.jpg'
    Left = 592
    Top = 221
  end
  object mnuVerbindungeinf252gen: TPopupMenu
    OnPopup = mnuVerbindungeinf252genPopup
    Left = 672
    Top = 187
    object Verbindungeinfgen1: TMenuItem
      Caption = 'Neuer Partner'
      OnClick = NeueFamilienpersonClick
    end
    object mniPartnerWaehlen: TMenuItem
      Caption = 'Partner w'#228'hlen'
      OnClick = FamilienpersonWaehlenClick
    end
    object Verbindunglschen1: TMenuItem
      Caption = 'Verbindung entfernen'
      OnClick = Verbindunglschen1Click
    end
  end
  object mnuKindeinf252gen: TPopupMenu
    OnPopup = mnuKindeinf252genPopup
    Left = 704
    Top = 187
    object Kindereinfgen1: TMenuItem
      Caption = 'Neues Kind'
      HelpContext = 23
      OnClick = NeueFamilienpersonClick
    end
    object mniKindWaehlen: TMenuItem
      Caption = 'Kind w'#228'hlen'
      OnClick = FamilienpersonWaehlenClick
    end
    object Kinderentfernen1: TMenuItem
      Caption = 'Kind entfernen'
      HelpContext = 37
      OnClick = Kinderentfernen1Click
    end
  end
  object mnuVatereinf252gen: TPopupMenu
    OnPopup = mnuVatereinf252genPopup
    Left = 640
    Top = 220
    object Vatereinfgen1: TMenuItem
      Caption = 'Neuer Vater'
      OnClick = NeueFamilienpersonClick
    end
    object mniVaterWaehlen: TMenuItem
      Caption = 'Vater w'#228'hlen'
      OnClick = FamilienpersonWaehlenClick
    end
    object Vaterentfernen1: TMenuItem
      Caption = 'Vater entfernen'
      OnClick = Vaterentfernen1Click
    end
  end
  object mnuMuttereinf252gen: TPopupMenu
    OnPopup = mnuMuttereinf252genPopup
    Left = 672
    Top = 220
    object Muttereinfgen1: TMenuItem
      Caption = 'Neue Mutter'
      OnClick = NeueFamilienpersonClick
    end
    object mniMutterWaehlen: TMenuItem
      Caption = 'Mutter w'#228'hlen'
      OnClick = FamilienpersonWaehlenClick
    end
    object Mutterentfernen1: TMenuItem
      Caption = 'Mutter entfernen'
      OnClick = Mutterentfernen1Click
    end
  end
  object dlgWert13: TPrintDialog
    Left = 608
    Top = 184
  end
  object OpenPictureDialog1: TOpenPictureDialog
    Left = 520
    Top = 216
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
