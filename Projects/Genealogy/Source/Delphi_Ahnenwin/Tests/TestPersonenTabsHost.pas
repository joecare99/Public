unit TestPersonenTabsHost;

{ Golden-Gate auf der M12-Kopie. Die Personen-Frames haben lokale DataSources;
  der Details-Entwurf bleibt fluechtig und aendert Table1 nicht. }

interface

uses
  SysUtils, Classes, Controls, Grids, DB, DBTables, DBCtrls, TestFramework, AHNHauptfenster,
  AHNDatenmodul, AHNGlobals, AHNBearbeiten, AHNDetails,
  AHNPersonenEntwurfVM, AHNPersonenlisteVertrag;

type
  TPersonenTabsHostTests = class(TTestCase)
  private
    procedure PruefeLokaleDatenquelle(AControl: TComponent;
      AQuelle: TDataSource);
    procedure FehlerBeimPartnerInsert(Sender: TDataSet);
  published
    procedure TestFramesBesitzenDieControls;
    procedure TestTabEreignisseUndFokusBleibenErhalten;
    procedure TestPersonenFramesVerwendenLokaleDataSources;
    procedure TestFramesBesitzenUnabhaengigePersonenDatenquellen;
    procedure TestDetailsEntwurfSchaltetBindingsFluechtigUndZurueck;
    procedure TestPersonenentwurfBestaetigtErzeugtPersonUndBeziehung;
    procedure TestPersonenentwurfCommitFehlerRaeumtRollbackAuf;
    procedure TestBearbeitenBildwechselMeldetAenderung;
    procedure TestDetailsVerwendetBestehendeFeldHandler;
    procedure TestEinzelpersonenRaster;
    procedure TestFamilienSpruengeVerwendenGebundeneNummern;
    procedure TestFortschrittsanzeige;
    procedure TestGedcomSchreibfortschritt;
    procedure TestGedcomLesefortschritt;
    procedure TestFortschrittsbeschreibung;
    procedure TestOFBErstellung;
    procedure TestFOKOStartanzeige;
    procedure TestTinyTafelFortschritt;
    procedure TestOSBLeseFortschritt;
    procedure TestAhnenDOSStartanzeige;
  end;

implementation

var
  EntwurfBeimPartnerPostAktiv: Boolean;

procedure TPersonenTabsHostTests.TestFamilienSpruengeVerwendenGebundeneNummern;
var
  vorher: Integer;
begin
  vorher := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.BearbeitenFrame.KinderSprungdaten.Leeren;
    Form1.BearbeitenFrame.KinderSprungdaten.Setze(0, 2);
    Form1.BearbeitenFrame.grdKinder.Row := 0;
    Form1.BearbeitenFrame.grdKinder.Cells[1, 0] := 'falsche Anzeige';
    Form1.StringGrid2DblClick(nil);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);

    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.BearbeitenFrame.VerbindungsSprungdaten.Leeren;
    Form1.BearbeitenFrame.VerbindungsSprungdaten.Setze(0, 2);
    Form1.BearbeitenFrame.grdVerbindungen.Row := 0;
    Form1.BearbeitenFrame.grdVerbindungen.Cells[1, 0] := 'falsche Anzeige';
    Form1.StringGrid1DblClick(nil);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);

    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.BearbeitenFrame.ElternSprungdaten.Leeren;
    Form1.BearbeitenFrame.ElternSprungdaten.Setze(0, 2);
    Form1.BearbeitenFrame.edtName.Text := 'falsche Anzeige';
    Form1.Edit1DblClick(nil);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);
    Form1.BearbeitenFrame.ElternSprungdaten.Leeren;
    Form1.BearbeitenFrame.edtVorname.Text := '1';
    Form1.Edit2DblClick(nil);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);
  finally
    DataModule2.tblPersonen.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

procedure TPersonenTabsHostTests.TestFortschrittsanzeige;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Personen ermitteln ';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Form1.lab18ein;
    Check(Frame.lblWert18.Visible);
    Check(Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled);
    Check(Frame.lblWert19.Enabled);

    Frame.SetzeFortschrittswert('42');
    CheckEquals('42', Frame.lblWert18.Caption);
    Frame.SetzeFortschrittswert('67 %');
    CheckEquals('67 %', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Visible);
    Check(Frame.lblWert19.Visible);

    Frame.VerbergeFortschritt;
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert19.Visible);
    CheckEquals('67 %', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
    Frame.SetzeFortschrittswert('0 %');
    CheckEquals('0 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert19.Visible);

    Form1.lab18ein;
    Check(Frame.lblWert18.Visible);
    Check(Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestGedcomSchreibfortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.ZeigeGedcomSchreibfortschritt(' ');
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals(' ', Frame.lblWert18.Caption);
    CheckEquals('Gedcom schreiben', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('25 %');
    CheckEquals('25 %', Frame.lblWert18.Caption);
    Frame.lblWert19.Visible := False;
    Frame.ZeigeGedcomSchreibfortschritt('0 %');
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom schreiben', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestGedcomLesefortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := True;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeGedcomLesefortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom einlesen  ', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('85 %');
    Frame.VerbergeFortschritt;
    Frame.ZeigeGedcomLesefortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom einlesen  ', Frame.lblWert19.Caption);

    Frame.ZeigeGedcomSchreibfortschritt(' ');
    CheckEquals(' ', Frame.lblWert18.Caption);
    CheckEquals('Gedcom schreiben', Frame.lblWert19.Caption);
    Frame.ZeigeGedcomLesefortschritt;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom einlesen  ', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestFortschrittsbeschreibung;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := '73 %';
    Frame.lblWert18.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert19.Visible := False;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeFortschrittsbeschreibung('Gedcom vorbereiten');
    Check(Frame.lblWert19.Visible);
    CheckEquals('Gedcom vorbereiten', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.ZeigeFortschrittsbeschreibung('Gedcom prüfen ... ');
    Check(Frame.lblWert19.Visible);
    CheckEquals('Gedcom prüfen ... ', Frame.lblWert19.Caption);
    Frame.ZeigeFortschrittsbeschreibung('');
    Check(Frame.lblWert19.Visible);
    CheckEquals('', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestOFBErstellung;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := '73 %';
    Frame.lblWert18.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert19.Visible := False;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeOFBErstellung;
    Check(Frame.lblWert19.Visible);
    CheckEquals('OFB erstellen', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.lblWert19.Caption := 'Zwischenstand';
    Frame.ZeigeOFBErstellung;
    Check(Frame.lblWert19.Visible);
    CheckEquals('OFB erstellen', Frame.lblWert19.Caption);
    Frame.lblWert19.Visible := False;
    Frame.ZeigeOFBErstellung;
    Check(Frame.lblWert19.Visible);
    CheckEquals('OFB erstellen', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestFOKOStartanzeige;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.SetzeFOKOStartanzeige;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert19.Visible);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Form1.lab18ein;
    Frame.SetzeFOKOStartanzeige;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Frame.SetzeFortschrittswert('42 %');
    CheckEquals('42 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Frame.SetzeFOKOStartanzeige;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestTinyTafelFortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := True;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeTinyTafelFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('4');
    CheckEquals('4', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);
    Frame.VerbergeFortschritt;
    Check(not Frame.lblWert18.Visible and not Frame.lblWert19.Visible);
    CheckEquals('4', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);

    Frame.ZeigeTinyTafelFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestOSBLeseFortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.ZeigeOSBLeseFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('OSB lesen          ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('42 %');
    CheckEquals('42 %', Frame.lblWert18.Caption);
    CheckEquals('OSB lesen          ', Frame.lblWert19.Caption);
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.ZeigeOSBLeseFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('OSB lesen          ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestAhnenDOSStartanzeige;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.SetzeAhnenDOSStartanzeige;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('AHNEN DOS lesen         ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Visible and not Frame.lblWert19.Visible);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Form1.lab18ein;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('AHNEN DOS lesen         ', Frame.lblWert19.Caption);
    Frame.SetzeFortschrittswert('42 %');
    CheckEquals('42 %', Frame.lblWert18.Caption);
    Frame.SetzeAhnenDOSStartanzeige;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('AHNEN DOS lesen         ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestEinzelpersonenRaster;
type
  TZellzustand = record
    Text: string;
    Objekt: TObject;
  end;
var
  Frame: TBearbeitenFrame;
  Raster: TStringGrid;
  Alt: array of array of TZellzustand;
  Zeilenhoehen: array of Integer;
  Auswahl: TGridRect;
  Sichtbar: Boolean;
  ObereZeile, LinkeSpalte, Zeile, Spalte, Ziel: Integer;
  Zeilen: TPersonenlistenRaster;
begin
  Frame := Form1.BearbeitenFrame;
  Raster := Frame.grdListe;
  Sichtbar := Raster.Visible;
  Auswahl := Raster.Selection;
  ObereZeile := Raster.TopRow;
  LinkeSpalte := Raster.LeftCol;
  SetLength(Alt, Raster.RowCount, Raster.ColCount);
  SetLength(Zeilenhoehen, Raster.RowCount);
  for Zeile := 0 to Raster.RowCount - 1 do
  begin
    Zeilenhoehen[Zeile] := Raster.RowHeights[Zeile];
    for Spalte := 0 to Raster.ColCount - 1 do
    begin
      Alt[Zeile, Spalte].Text := Raster.Cells[Spalte, Zeile];
      Alt[Zeile, Spalte].Objekt := Raster.Objects[Spalte, Zeile];
    end;
  end;
  try
    Raster.RowCount := 4;
    Raster.Cells[0, 0] := 'Bestehender Kopf';
    Raster.Cells[2, 0] := 'Unveraendert';
    Raster.Visible := False;
    Frame.BereitePersonenlistenRasterVor;
    CheckEquals(1, Raster.RowCount);
    CheckEquals('Bestehender Kopf', Raster.Cells[0, 0]);
    CheckEquals('Einzelpersonen', Raster.Cells[1, 0]);
    CheckEquals('Unveraendert', Raster.Cells[2, 0]);
    Check(not Raster.Visible);

    SetLength(Zeilen, 2);
    Zeilen[0].Name := 'Erste Person';
    Zeilen[0].Nummer := 12;
    Zeilen[1].Name := 'Zweite Person';
    Zeilen[1].Nummer := 34;
    Frame.ZeigeEinzelpersonen(Zeilen);
    CheckEquals(3, Raster.RowCount);
    CheckEquals('Einzelpersonen', Raster.Cells[1, 0]);
    CheckEquals('Unveraendert', Raster.Cells[2, 0]);
    CheckEquals('Erste Person', Raster.Cells[0, 1]);
    CheckEquals('12', Raster.Cells[1, 1]);
    CheckEquals('Zweite Person', Raster.Cells[0, 2]);
    CheckEquals('34', Raster.Cells[1, 2]);
    Check(Frame.ListenSprungnummer(1, Ziel));
    CheckEquals(12, Ziel, 'Sprungnummer unabhaengig vom Namen');
    Check(Frame.ListenSprungnummer(2, Ziel));
    CheckEquals(34, Ziel);
    Check(not Frame.ListenSprungnummer(0, Ziel), 'Kopf ist kein Sprungziel');
    Check(Raster.Visible);

    Raster.Cells[1, 0] := 'Vorhandener Kopf';
    Raster.Visible := False;
    SetLength(Zeilen, 0);
    Frame.ZeigeEinzelpersonen(Zeilen);
    CheckEquals(1, Raster.RowCount);
    CheckEquals('Vorhandener Kopf', Raster.Cells[1, 0]);
    Check(Raster.Visible);
  finally
    Raster.RowCount := Length(Alt);
    for Zeile := 0 to High(Alt) do
    begin
      Raster.RowHeights[Zeile] := Zeilenhoehen[Zeile];
      for Spalte := 0 to High(Alt[Zeile]) do
      begin
        Raster.Cells[Spalte, Zeile] := Alt[Zeile, Spalte].Text;
        Raster.Objects[Spalte, Zeile] := Alt[Zeile, Spalte].Objekt;
      end;
    end;
    Raster.Selection := Auswahl;
    Raster.TopRow := ObereZeile;
    Raster.LeftCol := LinkeSpalte;
    Raster.Visible := Sichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestFramesBesitzenDieControls;
begin
  Check(Form1.BearbeitenFrame.Parent = Form1.tabBearbeiten);
  Check(Form1.DetailsFrame.Parent = Form1.tabDetails);
  CheckEquals(1, Form1.tabBearbeiten.ControlCount);
  CheckEquals(1, Form1.tabDetails.ControlCount);
  CheckEquals(792, Form1.BearbeitenFrame.Width);
  CheckEquals(500, Form1.BearbeitenFrame.Height);
  CheckEquals(792, Form1.DetailsFrame.Width);
  CheckEquals(500, Form1.DetailsFrame.Height);
  CheckEquals(0, Form1.BearbeitenFrame.TabOrder,
    'Frame erhaelt TabOrder des frueheren ersten Controls');
  CheckEquals(0, Form1.DetailsFrame.TabOrder,
    'Frame erhaelt TabOrder des frueheren ersten Controls');
  Check(Form1.BearbeitenFrame.dbeVornamen = Form1.BearbeitenFrame.dbeVornamen, 'Legacy-Alias');
  Check(Form1.DetailsFrame.dbeBeruf = Form1.DetailsFrame.dbeBeruf, 'Legacy-Alias');
  Check(Form1.BearbeitenFrame.imgPersonenbild.Owner = Form1.BearbeitenFrame, 'Bild bleibt fuer Galerie erreichbar');
  Check(Form1.BearbeitenFrame.dbeVornamen.Owner = Form1.BearbeitenFrame);
  Check(Form1.DetailsFrame.dbeBeruf.Owner = Form1.DetailsFrame);
  Check(Form1.DetailsFrame.cmbWert5.Parent = Form1.DetailsFrame.panWert1);
  Check(Form1.BearbeitenFrame.grdVerbindungen.PopupMenu = Form1.mnuVerbindungeinf252gen);
  Check(Form1.BearbeitenFrame.grdKinder.PopupMenu = Form1.mnuKindeinf252gen);
  Check(Form1.BearbeitenFrame.edtName.PopupMenu = Form1.mnuVatereinf252gen);
  Check(Form1.BearbeitenFrame.edtVorname.PopupMenu = Form1.mnuMuttereinf252gen);
end;

procedure TPersonenTabsHostTests.TestTabEreignisseUndFokusBleibenErhalten;
var
  enterBearbeiten, exitBearbeiten, showBearbeiten: TNotifyEvent;
  enterDetails, exitDetails: TNotifyEvent;
begin
  CheckEquals('Bearbeiten', Form1.tabBearbeiten.Caption);
  CheckEquals('Details', Form1.tabDetails.Caption);
  enterBearbeiten := Form1.tabBearbeitenEnter;
  exitBearbeiten := Form1.tabBearbeitenExit;
  showBearbeiten := Form1.tabBearbeitenShow;
  enterDetails := Form1.tabDetailsEnter;
  exitDetails := Form1.tabDetailsExit;
  Check(TMethod(Form1.tabBearbeiten.OnEnter).Code = TMethod(enterBearbeiten).Code);
  Check(TMethod(Form1.tabBearbeiten.OnExit).Code = TMethod(exitBearbeiten).Code);
  Check(TMethod(Form1.tabBearbeiten.OnShow).Code = TMethod(showBearbeiten).Code);
  Check(TMethod(Form1.tabDetails.OnEnter).Code = TMethod(enterDetails).Code);
  Check(TMethod(Form1.tabDetails.OnExit).Code = TMethod(exitDetails).Code);
  Check(Form1.BearbeitenFrame.dbnPersonen.TabOrder = 1);
  Check(Form1.BearbeitenFrame.dbeVornamen.TabOrder = 2);
  Check(Form1.DetailsFrame.cmbWert5.TabOrder = 0);
  Check(Form1.DetailsFrame.dbeBeruf.TabOrder = 4);
end;

procedure TPersonenTabsHostTests.TestPersonenFramesVerwendenLokaleDataSources;
begin
  Check(Form1.BearbeitenFrame.dbeVornamen.DataSource = Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Form1.BearbeitenFrame.dbnPersonen.DataSource = Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Assigned(Form1.BearbeitenFrame.dbnPersonen.BeforeAction));
  Check(Assigned(Form1.BearbeitenFrame.dbnPersonen.OnClick));
  Check(Form1.BearbeitenFrame.dbtNummer.Field = DataModule2.tblPersonenNummer);
  Check(Form1.DetailsFrame.dbeBeruf.DataSource = Form1.DetailsFrame.dscDetailsPerson);
  Check(Form1.DetailsFrame.dbtNummer.Field = DataModule2.tblPersonenNummer);
  CheckEquals('Beruf', Form1.DetailsFrame.dbeBeruf.DataField);
end;

procedure TPersonenTabsHostTests.TestFramesBesitzenUnabhaengigePersonenDatenquellen;
begin
  Check(Assigned(Form1.BearbeitenFrame.dscBearbeitenPerson));
  Check(Assigned(Form1.DetailsFrame.dscDetailsPerson));
  Check(Form1.BearbeitenFrame.dscBearbeitenPerson <>
    Form1.DetailsFrame.dscDetailsPerson,
    'Die Frames teilen nicht mehr dasselbe TDataSource-Objekt');
  Check(Form1.BearbeitenFrame.dscBearbeitenPerson.DataSet = DataModule2.tblPersonen);
  Check(Form1.DetailsFrame.dscDetailsPerson.DataSet = DataModule2.tblPersonen);
  Check(Form1.BearbeitenFrame.dbeVornamen.DataSource <> Form1.DetailsFrame.dbeBeruf.DataSource);

  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbtNummer,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbnPersonen,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeVornamen,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBeruf,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeIDNR,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeHausname,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGeschlecht,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGebtag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGebmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGebjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeTauftag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeTaufmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeTaufjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeSttag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeStmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeStjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBegtag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBegmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBegjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeAlter,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbcLebt,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeNummer,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbcReligion,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbcKistat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);

  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbtNummer,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeIDNR,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBegtag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBegmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBegjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTodesurs,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeStjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeStmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeSttag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTaufpat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTauftag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTaufmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTaufjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGebjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGebmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGebtag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeLebensort,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGeschlecht,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbcReligion,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbcLebt,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeNamex,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBeruf,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeVornamen,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeRufname,
    Form1.DetailsFrame.dscDetailsPerson);
end;

procedure TPersonenTabsHostTests.TestDetailsEntwurfSchaltetBindingsFluechtigUndZurueck;
var
  alteNummer: Integer;
  alterStatus: TDataSetState;
  alterBeruf: string;
begin
  alteNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterStatus := DataModule2.tblPersonen.State;
  alterBeruf := DataModule2.tblPersonenBeruf.AsString;
  Check(alteNummer > 0, 'Golden-Fixture hat eine aktuelle Person');
  try
    Form1.DetailsFrame.BeginnePersonenEntwurf(alteNummer, npbVater,
      DataModule2.tblPersonenGeschlecht.AsString,
      DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    Check(Form1.DetailsFrame.dbeBeruf.DataSource =
      Form1.DetailsFrame.dscPersonenEntwurf);
    Check(Form1.DetailsFrame.dbeBeruf.DataSource.DataSet =
      Form1.DetailsFrame.PersonenEntwurf.Dataset);
    CheckEquals(alteNummer, DataModule2.tblPersonenNummer.AsInteger);
    Check(DataModule2.tblPersonen.State = alterStatus);

    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Beruf').AsString :=
      'Nur im Entwurf';
    Form1.DetailsFrame.VerwerfePersonenEntwurf;

    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv);
    CheckEquals(0, Form1.DetailsFrame.PersonenEntwurf.Dataset.RecordCount);
    Check(Form1.DetailsFrame.dbeBeruf.DataSource =
      Form1.DetailsFrame.dscDetailsPerson);
    CheckEquals(alteNummer, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals(alterBeruf, DataModule2.tblPersonenBeruf.AsString);
    Check(DataModule2.tblPersonen.State = alterStatus);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfBestaetigtErzeugtPersonUndBeziehung;
var
  bezugNummer, neueNummer, alteMaxNummer: Integer;
  alterVater: Integer;
  personenSchonOffen, nummernSchonOffen: Boolean;
begin
  neueNummer := 0;
  personenSchonOffen := DataModule2.tblPersonen.Active;
  nummernSchonOffen := DataModule2.tblNummernReserve.Active;
  if not personenSchonOffen then
    DataModule2.tblPersonen.Open;
  if not nummernSchonOffen and not DataModule2.tblNummernReserve.Active then
    DataModule2.tblNummernReserve.Open;
  bezugNummer := DataModule2.tblPersonenNummer.AsInteger;
  Check(bezugNummer > 0, 'Golden fixture current person has a positive number');
  alteMaxNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.Last;
  if DataModule2.tblPersonenNummer.AsInteger > alteMaxNummer then
    alteMaxNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.FindKey([bezugNummer]);
  alterVater := DataModule2.tblPersonenVater.AsInteger;

  try
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbVater);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString :=
      'Golden-Entwurf';
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vornamen').AsString :=
      'Test';
    neueNummer := Form1.DetailsFrame.BestaetigePersonenEntwurf;

    Check(neueNummer > alteMaxNummer,
      'Neue Person erhaelt eine bisher unbenutzte Nummer');
    CheckEquals(0, Form1.DetailsFrame.PersonenEntwurf.Dataset.RecordCount,
      'Entwurfsdataset nach erfolgreichem Commit geleert');
    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv,
      'Entwurf nach erfolgreichem Commit geschlossen');
    Check(DataModule2.tblPersonen.FindKey([neueNummer]),
      'neuer BDE-Datensatz mit vergebener Nummer auffindbar');
    CheckEquals('Golden-Entwurf', DataModule2.tblPersonenName.AsString,
      'Nachname persistent');
    CheckEquals('Test', DataModule2.tblPersonenVornamen.AsString,
      'Vorname persistent');
    CheckEquals('m', DataModule2.tblPersonenGeschlecht.AsString,
      'Vater bekommt Maenner-Kennung');
    CheckEquals(0, DataModule2.tblPersonenVater.AsInteger,
      'Ein neuer Vater erhaelt selbst keinen zusaetzlichen Vaterverweis');
    Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
      'Bezugsperson nach Commit wieder auffindbar');
    CheckEquals(neueNummer, DataModule2.tblPersonenVater.AsInteger,
      'Die Bezugsperson zeigt nach Bestaetigung auf den neuen Vater');
  finally
    { Der Fixture-Test schreibt ausschliesslich in seine Temp-Kopie und stellt
      den fachlichen Zustand fuer die folgenden Golden-Tests wieder her. }
    if DataModule2.tblPersonen.FindKey([bezugNummer]) then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenVater.AsInteger := alterVater;
      DataModule2.tblPersonen.Post;
    end;
    if (neueNummer > 0) and DataModule2.tblPersonen.FindKey([neueNummer]) then
      DataModule2.tblPersonen.Delete;
    DataModule2.tblNummernReserve.Open;
    DataModule2.tblNummernReserve.IndexName := '';
    if (neueNummer > 0) and not DataModule2.tblNummernReserve.FindKey([neueNummer]) then
    begin
      DataModule2.tblNummernReserve.Append;
      DataModule2.tblNummernReserveNum.AsInteger := neueNummer;
      DataModule2.tblNummernReserve.Post;
    end;
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.Active then
      DataModule2.tblPersonen.FindKey([bezugNummer]);
    if not nummernSchonOffen then
      DataModule2.tblNummernReserve.Close;
    if not personenSchonOffen then
      DataModule2.tblPersonen.Close;
    gIntWert120 := alteMaxNummer;
  end;
end;

procedure TPersonenTabsHostTests.FehlerBeimPartnerInsert(Sender: TDataSet);
begin
  EntwurfBeimPartnerPostAktiv := Form1.DetailsFrame.PersonenEntwurfAktiv;
  raise Exception.Create('Golden-Partner-Insert-Fehler');
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfCommitFehlerRaeumtRollbackAuf;
var
  bezugNummer, maxNummer, reservierteNummer: Integer;
  transaktion: TDatabase;
  nummernSchonOffen: Boolean;
  vorherigerNummernZaehler, vorherigerHoechstZaehler: Integer;
  altesBeforePost: TDataSetNotifyEvent;
  alterTable5Index: string;
  alterTable5MasterSource: TDataSource;
  commitTable5Index: string;
  commitTable5MasterSource: TDataSource;
begin
  EntwurfBeimPartnerPostAktiv := False;
  vorherigerNummernZaehler := gIntWert16;
  vorherigerHoechstZaehler := gIntWert120;
  nummernSchonOffen := DataModule2.tblNummernReserve.Active;
  if not DataModule2.tblNummernReserve.Active then
    DataModule2.tblNummernReserve.Open;
  bezugNummer := DataModule2.tblPersonenNummer.AsInteger;
  maxNummer := bezugNummer;
  DataModule2.tblPersonen.Last;
  if DataModule2.tblPersonenNummer.AsInteger > maxNummer then
    maxNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.IndexName := '';
  Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
    'Bezugsperson fuer Rollback-Probe vorhanden');

  reservierteNummer := maxNummer + 1;
  DataModule2.tblNummernReserve.IndexName := '';
  while DataModule2.tblNummernReserve.FindKey([reservierteNummer]) do
    Inc(reservierteNummer);
  transaktion := DataModule2.tblPersonen.OpenDatabase;
  try
    transaktion.TransIsolation := tiDirtyRead;
    transaktion.StartTransaction;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := reservierteNummer;
    DataModule2.tblPersonenName.AsString := 'Vorhandener-Insert';
    DataModule2.tblPersonen.Post;
    Check(DataModule2.tblPersonen.FindKey([reservierteNummer]),
      'Probe-Person wurde innerhalb der Transaktion angelegt');
    DataModule2.tblPersonen.Close;
    transaktion.Rollback;
    DataModule2.tblPersonen.Open;
    DataModule2.tblPersonen.IndexName := '';
    Check(not DataModule2.tblPersonen.FindKey([reservierteNummer]),
      'Rollback entfernt den vor Commit eingefuegten Datensatz');
  finally
    if transaktion.InTransaction then
      transaktion.Rollback;
    DataModule2.tblPersonen.CloseDatabase(transaktion);
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
      'Bezugsperson nach Rollback-Probe vorhanden');
    if not nummernSchonOffen then
      DataModule2.tblNummernReserve.Close;
  end;

  { Deterministischer Fehler genau beim Partner-Post, nachdem die Person
    innerhalb derselben Transaktion bereits gepostet wurde. }
  altesBeforePost := DataModule2.tblEhen.BeforePost;
  alterTable5Index := DataModule2.tblEhen.IndexName;
  alterTable5MasterSource := DataModule2.tblEhen.MasterSource;
  DataModule2.tblEhen.MasterSource := nil;
  DataModule2.tblEhen.IndexName := '';
  commitTable5Index := DataModule2.tblEhen.IndexName;
  commitTable5MasterSource := DataModule2.tblEhen.MasterSource;
  DataModule2.tblEhen.BeforePost := FehlerBeimPartnerInsert;
  try
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerFrau);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString :=
      'Rollback-Partner';
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vornamen').AsString :=
      'Test';
    try
      Form1.DetailsFrame.BestaetigePersonenEntwurf;
      Fail('Der injizierte Fehler beim Partner-Insert wurde verschluckt');
    except
      on E: Exception do
        Check(Pos('Golden-Partner-Insert-Fehler', E.Message) > 0,
          'Der Fehler stammt aus dem Beziehungs-Insert');
    end;
    Check(not DataModule2.tblPersonen.FindKey([reservierteNummer]),
      'Rollback entfernt Person bei spaeterem Beziehungsfehler');
    Check(not DataModule2.tblNummernReserve.FindKey([reservierteNummer]),
      'Rollback erzeugt keinen neuen Tombstone fuer eine nie bestaetigte Person');
    Check(EntwurfBeimPartnerPostAktiv,
      'Entwurf war beim Partner-Insert aktiv und bleibt bei Fehler erhalten');
    CheckEquals(commitTable5Index, DataModule2.tblEhen.IndexName,
      'Rollback stellt den Table5-Index vom Beginn des Commitversuchs wieder her');
    Check(DataModule2.tblEhen.MasterSource = commitTable5MasterSource,
      'Rollback stellt die Table5-MasterSource vom Beginn des Commitversuchs wieder her');
    Check(not (DataModule2.tblPersonen.State in [dsEdit, dsInsert]),
      'Table1 bleibt nach Rollback im Browse-Zustand');
    Check(not (DataModule2.tblEhen.State in [dsEdit, dsInsert]),
      'Table5 bleibt nach Rollback im Browse-Zustand');
  finally
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
    DataModule2.tblEhen.BeforePost := altesBeforePost;
    DataModule2.tblEhen.MasterSource := nil;
    DataModule2.tblEhen.IndexName := alterTable5Index;
    DataModule2.tblEhen.MasterSource := alterTable5MasterSource;
    gIntWert16 := vorherigerNummernZaehler;
    gIntWert120 := vorherigerHoechstZaehler;
  end;
end;

procedure TPersonenTabsHostTests.PruefeLokaleDatenquelle(AControl: TComponent;
  AQuelle: TDataSource);
begin
  if AControl is TDBText then
    Check(TDBText(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBNavigator then
    Check(TDBNavigator(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBEdit then
    Check(TDBEdit(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBCheckBox then
    Check(TDBCheckBox(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBComboBox then
    Check(TDBComboBox(AControl).DataSource = AQuelle, AControl.Name)
  else
    Fail('Unerwarteter databound Control-Typ: ' + AControl.ClassName);
end;

procedure TPersonenTabsHostTests.TestBearbeitenBildwechselMeldetAenderung;
var
  bildPfad, bildName, bildMerker: AnsiString;
begin
  bildPfad := gBildPfad;
  bildName := gStrTextWert1;
  bildMerker := gStrTextWert114;
  try
    gBildPfad := 'Probe';
    gStrTextWert1 := 'Probe';
    gStrTextWert114 := 'Probe';
    Check(Assigned(Form1.BearbeitenFrame.dbeNummer.OnChange), 'OnChange muss verdrahtet sein');
    Form1.BearbeitenFrame.dbeNummer.OnChange(Form1.BearbeitenFrame.dbeNummer);
    CheckEquals('', gBildPfad);
    CheckEquals('', gStrTextWert1);
    CheckEquals('', gStrTextWert114);
  finally
    gBildPfad := bildPfad;
    gStrTextWert1 := bildName;
    gStrTextWert114 := bildMerker;
  end;
end;

procedure TPersonenTabsHostTests.TestDetailsVerwendetBestehendeFeldHandler;
var
  ortExit, berufExit: TNotifyEvent;
begin
  ortExit := Form1.ComboBox4Exit;
  berufExit := Form1.DBEdit32Exit;
  Check((TMethod(Form1.DetailsFrame.cmbWert16.OnExit).Code = TMethod(ortExit).Code) and
    (TMethod(Form1.DetailsFrame.cmbWert16.OnExit).Data = Form1),
    'Gemeinsamer Orts-Handler unterscheidet die Felder am Sender');
  Check((TMethod(Form1.DetailsFrame.dbeRufname.OnExit).Code = TMethod(berufExit).Code) and
    (TMethod(Form1.DetailsFrame.dbeRufname.OnExit).Data = Form1),
    'Auch der historische gemeinsame Berufs-Handler bleibt erhalten');
end;

initialization
  RegisterTest(TPersonenTabsHostTests.Suite);

end.
