unit TestGeschwister;

{ W3-Fortsetzung 2026-12-10: DUnit-Gates fuer den Geschwister-Tab.

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. Der Host-DFM-Einbau wird im Golden-Rumpf geprueft
  (Tests/TestGeschwisterHost.pas). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids,
  AHNGeschwister, AHNGeschwisterVM;

type
  TGeschwisterTests = class(TTestCase)
  private
    FFrame: TGeschwisterFrame;
    FRufAnzahl: Integer;
    FRufNummer: Integer;
    FRufSender: TObject;
    procedure PersonGeroeffnet(Sender: TObject; ANummer: Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestTitelMitGeburtUndTaufe;
    procedure TestNummernKetteOhneDuplikate;
    procedure TestKennungGUndH;
    procedure TestZeilenZellen;
    procedure TestLeerenUndZeilenSetzen;
    procedure TestDoppelklickMeldenurBeiNummer;
    procedure TestSpaltenbreitenUndZentrierung;
  end;

implementation

procedure TGeschwisterTests.PersonGeroeffnet(Sender: TObject; ANummer: Integer);
begin
  Inc(FRufAnzahl);
  FRufNummer := ANummer;
  FRufSender := Sender;
end;

procedure TGeschwisterTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TGeschwisterFrame.Create(nil);
  FRufAnzahl := 0;
  FRufNummer := 0;
  FRufSender := nil;
end;

procedure TGeschwisterTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  inherited TearDown;
end;

procedure TGeschwisterTests.TestFrameDfmUndControls;
begin
  Check(FFrame.ComponentCount = 2, 'Genau zwei Controls im Frame-DFM');
  Check(FFrame.FindComponent('Label26') is TLabel, 'Label26 ist ein TLabel');
  Check(FFrame.FindComponent('StringGrid4') is TStringGrid,
    'StringGrid4 ist ein TStringGrid');
  Check(FFrame.StringGrid4.ColWidths[0] = 54, 'Spalte 0 = 54');
  Check(FFrame.StringGrid4.ColWidths[1] = 245, 'Spalte 1 = 245');
  Check(FFrame.StringGrid4.ColWidths[2] = 64, 'Spalte 2 = 64');
  Check(FFrame.StringGrid4.ColWidths[3] = 64, 'Spalte 3 = 64');
  Check(FFrame.StringGrid4.ColWidths[4] = 33, 'Spalte 4 = 33');
  Check(FFrame.StringGrid4.HelpContext = 33, 'HelpContext 33 unveraendert');
  Check(Pos('ausgew'#228'hlt', FFrame.StringGrid4.Hint) > 0, 'Hinweistext unveraendert');
  Check(Assigned(FFrame.StringGrid4.OnDblClick), 'Doppelklick im Frame verdrahtet');
  Check(TMethod(FFrame.StringGrid4.OnDblClick).Data = FFrame,
    'Doppelklick gehoert zum Frame, nicht zum Host');
end;

procedure TGeschwisterTests.TestTitelMitGeburtUndTaufe;
begin
  Check(TGeschwisterViewModel.Titel('CARE', 'Joe', '21', '01', '1971',
    'bf', '02', '1972') = 'Geschwister von: CARE Joe * 21.01.1971',
    'Geburtsdatum im Titel');
  Check(TGeschwisterViewModel.Titel('CARE', 'Joe', '', '', '',
    'bf', '02', '1972') = 'Geschwister von: CARE Joe ~ bf 021972',
    'Taufdatum ersetzt das leere Geburtsdatum');
  Check(TGeschwisterViewModel.Titel('CARE', 'Joe', '', '', '',
    '', '', '') = 'Geschwister von: CARE Joe',
    'Ohne Datum bleibt der reine Namenskopf');
end;

procedure TGeschwisterTests.TestNummernKetteOhneDuplikate;
var
  kette: AnsiString;
begin
  kette := TGeschwisterViewModel.NummernKette(7, '');
  Check(kette = '000007*', 'Sechsstellige Nummer mit Stern');
  Check(TGeschwisterViewModel.NummernKette(7, kette) = kette,
    'Wiederholte Nummer wird nicht eingetragen');
  Check(TGeschwisterViewModel.NummernKette(8, kette) = '000007*000008*',
    'Zweite Nummer wird angehaengt');
  Check(TGeschwisterViewModel.NummernKette(0, '') = '', 'Null liefert keine Kette');
end;

procedure TGeschwisterTests.TestKennungGUndH;
begin
  Check(TGeschwisterViewModel.Kennung('vater', 8, 8, 0, 'x') = 'G',
    'Vaterseite: gleiche Mutter = G');
  Check(TGeschwisterViewModel.Kennung('vater', 8, 7, 0, 'x') = 'H',
    'Vaterseite: andere Mutter = H');
  Check(TGeschwisterViewModel.Kennung('mutter', 7, 0, 0, 'x') = 'G',
    'Mutterseite: kein Vater = G');
  Check(TGeschwisterViewModel.Kennung('mutter', 7, 0, 3, 'x') = 'H',
    'Mutterseite: anderer Vater = H');
  Check(TGeschwisterViewModel.Kennung('S', 8, 8, 0, 'bf 021972') = 'bf 021972',
    'S-Kette behaelt den Datumsmarker');
end;

procedure TGeschwisterTests.TestZeilenZellen;
var
  z: TGeschwisterZeile;
begin
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '1950', '1951', '2020', '2021');
  Check(z.Nummer = '     7', 'Nummer rechtsbuendig auf sechs Stellen');
  Check(z.Name = 'CARE Jack', 'Name und Vorname');
  Check(z.Geburt = '* 1950', 'Geburtsjahr mit Stern');
  Check(z.Sterben = '+ 2020', 'Sterbejahr mit Plus');
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '', '1951', '', '2021');
  Check(z.Geburt = '~ 1951', 'Taufjahr mit Tilde');
  Check(z.Sterben = '# 2021', 'Begraebnisjahr mit Raute');
end;

procedure TGeschwisterTests.TestLeerenUndZeilenSetzen;
var
  z: TGeschwisterZeile;
begin
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '1950', '', '2020', '');
  FFrame.StringGrid4.RowCount := 4;
  FFrame.Leere;
  Check(FFrame.ZeilenAnzahl <= 1,
    'Leere setzt RowCount auf null (VCL hält mindestens eine Zeile)');
  Check(FFrame.StringGrid4.Cells[0, 0] = '', 'Alte Zelle ist geleert');
  Check(FFrame.StringGrid4.Cells[4, 0] = '', 'Alte Kennung ist geleert');
  FFrame.SetzeZeilenAnzahl(2);
  FFrame.SetzeZeile(1, z, 'G');
  FFrame.SetzeZeile(2, z, 'S');
  Check(FFrame.StringGrid4.Cells[0, 0] = '     7', 'Zeile 1, Spalte 0');
  Check(FFrame.StringGrid4.Cells[1, 1] = 'CARE Jack', 'Zeile 2, Spalte 1');
  Check(FFrame.StringGrid4.Cells[4, 0] = 'G', 'Zeile 1, Kennung G');
  Check(FFrame.StringGrid4.Cells[4, 1] = 'S', 'Zeile 2, Kennung S');
end;

procedure TGeschwisterTests.TestDoppelklickMeldenurBeiNummer;
begin
  FFrame.OnPersonOeffnen := PersonGeroeffnet;
  FFrame.StringGrid4.RowCount := 1;
  FFrame.StringGrid4.Row := 0;
  FFrame.StringGrid4.Cells[0, 0] := '     7';
  FFrame.GeschwisterDoppelklick(nil);
  Check(FRufAnzahl = 1, 'Ein Doppelklick meldet genau einmal');
  Check(FRufNummer = 7, 'Nummer aus Spalte 0');
  Check(FRufSender = FFrame, 'Sender ist der Frame');
  FFrame.StringGrid4.Cells[0, 0] := ' ';
  FFrame.GeschwisterDoppelklick(nil);
  Check(FRufAnzahl = 1, 'Leere Zelle meldet nichts');
  FFrame.OnPersonOeffnen := nil;
  FFrame.StringGrid4.Cells[0, 0] := '     8';
  FFrame.GeschwisterDoppelklick(nil);
  Check(FRufAnzahl = 1, 'Ohne Host-Callback bleibt es still');
end;

procedure TGeschwisterTests.TestSpaltenbreitenUndZentrierung;
var
  breite: Integer;
begin
  FFrame.SetzeSpaltenbreiten;
  breite := FFrame.StringGrid4.Width;
  Check(FFrame.StringGrid4.ColWidths[0] = Round(breite * 1.3 / 10),
    'Spaltenbreite 0 aus der Gridbreite');
  Check(FFrame.StringGrid4.ColWidths[4] = Round(breite * 1.5 / 10),
    'Spaltenbreite 4 aus der Gridbreite');
  FFrame.SetzeZeilenhoehe(16);
  Check(FFrame.StringGrid4.DefaultRowHeight = 16, 'Zeilenhoehe gesetzt');
  FFrame.SkaliereSpalten(2.0);
  Check(FFrame.StringGrid4.ColWidths[0] = Round(breite * 1.3 / 10) * 2,
    'Spaltenbreiten skaliert');
  FFrame.SetzeTitel('Geschwister von: CARE Joe', 800);
  Check(FFrame.Label26.Caption = 'Geschwister von: CARE Joe', 'Titel gesetzt');
  Check(FFrame.Label26.Left = Round((800 - FFrame.Label26.Width) / 2.0),
    'Titel zentriert');
end;

initialization
  RegisterTest(TGeschwisterTests.Suite);
end.
