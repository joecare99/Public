unit TestGeschwister;

{ W3-Fortsetzung 2026-12-11 (W3-Zielarchitektur, Schritt 6): DUnit-Gates
  fuer den Geschwister-Tab (TabSheet5).

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. Titel, Zeilen, Leerung und Geometrie laufen ueber die
  Ereigniskette; der Doppelklick wird direkt und senderlos ueber
  IGeschwisterAktionen gemeldet.
  Der Host-DFM-Einbau und die Tab-Eintritte werden im Golden-Rumpf
  geprueft (Tests/TestGeschwisterHost.pas). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids, Menus,
  AHNGeschwister, AHNGeschwisterVM, AHNGeschwisterSignale;

type
  TGeschwisterTests = class(TTestCase)
  private
    FFrame: TGeschwisterFrame;
    FTitelRufe: Integer;
    FTitelText: AnsiString;
    FRowAnzahl: Integer;
    FRufZeile: Integer;
    FRufKennung: AnsiString;
    FTitelListe: TGeschwisterTitelListe;
    FLeerenListe: TGeschwisterLeerenListe;
    FZeilenListe: TGeschwisterZeilenListe;
    FSkalierenListe: TGeschwisterSkalierenListe;
    FZeilenhoeheListe: TGeschwisterZeilenhoeheListe;
    FSpaltenbreitenListe: TGeschwisterSpaltenbreitenListe;
    procedure TitelMelder(Sender: TObject; const AText: AnsiString;
      AKontextBreite: Integer);
    procedure ZeilenMelder(Sender: TObject; AZeile: Integer;
      const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestTitelMitGeburtUndTaufe;
    procedure TestAnhaengeNummerKetteOhneDuplikate;
    procedure TestKennungGUndH;
    procedure TestZeilenZellen;
    procedure TestLeerenUndZeilenSetzen;
    procedure TestDoppelklickDirektUndSenderlos;
    procedure TestSprungdatenBleibenBeimAktualisierenEindeutig;
    procedure TestKontextmenueStartetEntwurfNurBeiVorhandenerAktion;
    procedure TestTitelRohdatenWerdenZurAktion;
    procedure TestTitelAktionErreichtView;
    procedure TestLeerenKette;
    procedure TestZeileEingetroffenBautKennung;
    procedure TestZeileAktionErreichtView;
    procedure TestGeometrieKette;
  end;

implementation

uses
  AHNHelpers;

type
  TGeschwisterAktionenProbe = class(TInterfacedObject, IGeschwisterAktionen)
  public
    Anzahl: Integer;
    Nummer: Integer;
    BruderEntwuerfe: Integer;
    SchwesterEntwuerfe: Integer;
    procedure GeschwisterAuswaehlen(ANummer: Integer);
    procedure BruderEntwurfBeginnen;
    procedure SchwesterEntwurfBeginnen;
  end;

procedure TGeschwisterAktionenProbe.GeschwisterAuswaehlen(ANummer: Integer);
begin
  Inc(Anzahl);
  Nummer := ANummer;
end;

procedure TGeschwisterAktionenProbe.BruderEntwurfBeginnen;
begin
  Inc(BruderEntwuerfe);
end;

procedure TGeschwisterAktionenProbe.SchwesterEntwurfBeginnen;
begin
  Inc(SchwesterEntwuerfe);
end;

procedure TGeschwisterTests.TitelMelder(Sender: TObject; const AText: AnsiString;
  AKontextBreite: Integer);
begin
  Inc(FTitelRufe);
  FTitelText := AText;
end;

procedure TGeschwisterTests.ZeilenMelder(Sender: TObject; AZeile: Integer;
  const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
begin
  Inc(FRowAnzahl);
  FRufZeile := AZeile;
  FRufKennung := AKennung;
end;

procedure TGeschwisterTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TGeschwisterFrame.Create(nil);
  FTitelRufe := 0;
  FTitelText := '';
  FRowAnzahl := 0;
  FRufZeile := 0;
  FRufKennung := '';
  FTitelListe := TGeschwisterTitelListe.Create;
  FLeerenListe := TGeschwisterLeerenListe.Create;
  FZeilenListe := TGeschwisterZeilenListe.Create;
  FSkalierenListe := TGeschwisterSkalierenListe.Create;
  FZeilenhoeheListe := TGeschwisterZeilenhoeheListe.Create;
  FSpaltenbreitenListe := TGeschwisterSpaltenbreitenListe.Create;
end;

procedure TGeschwisterTests.TearDown;
begin
  { Der Frame freigibt ein an ihn verdrahtetes ViewModel; er tritt dabei
    aus den eigenen Testlisten wieder aus, solange sie noch leben. Erst
    danach duerfen die eigenen Testlisten weg. }
  FFrame.Free;
  FFrame := nil;
  FSpaltenbreitenListe.Free;
  FZeilenhoeheListe.Free;
  FSkalierenListe.Free;
  FZeilenListe.Free;
  FLeerenListe.Free;
  FTitelListe.Free;
  inherited TearDown;
end;

procedure TGeschwisterTests.TestFrameDfmUndControls;
begin
  Check(FFrame.ComponentCount = 5, 'Frame streamt Controls und Kontextmenue');
  Check(FFrame.FindComponent('lblWert26') is TLabel, 'Label26 ist ein TLabel');
  Check(FFrame.FindComponent('grdGeschwister') is TStringGrid,
    'StringGrid4 ist ein TStringGrid');
  Check(FFrame.grdGeschwister.ColWidths[0] = 54, 'Spalte 0 = 54');
  Check(FFrame.grdGeschwister.ColWidths[1] = 245, 'Spalte 1 = 245');
  Check(FFrame.grdGeschwister.ColWidths[2] = 64, 'Spalte 2 = 64');
  Check(FFrame.grdGeschwister.ColWidths[3] = 64, 'Spalte 3 = 64');
  Check(FFrame.grdGeschwister.ColWidths[4] = 33, 'Spalte 4 = 33');
  Check(FFrame.grdGeschwister.HelpContext = 33, 'HelpContext 33 unveraendert');
  Check(Pos('(oder Eingabetaste) wechselt zur ausgew'#228'hlten Person',
    FFrame.grdGeschwister.Hint) > 0,
    'Hinweistext unveraendert');
  Check(not Assigned(FFrame.GeschwisterAktionen),
    'Das Host-Interface wird erst durch die Verdrahtung gesetzt');
  Check(FFrame.FindComponent('pmnGeschwister') is TPopupMenu);
  Check(FFrame.FindComponent('mniBruderHinzufuegen') is TMenuItem);
  Check(FFrame.FindComponent('mniSchwesterHinzufuegen') is TMenuItem);
end;

procedure TGeschwisterTests.TestTitelMitGeburtUndTaufe;
begin
  { Die Originalregel: Geburt, sonst Taufe, sonst der reine Kopf. }
  Check(TGeschwisterViewModel.Titel('CARE', 'Joe', '21', '01', '1971',
    'bf', '02', '1972') = 'Geschwister von: CARE Joe * 21.01.1971',
    'Geburtsdatum im Titel');
  Check(TGeschwisterViewModel.Titel('CARE', 'Joe', '', '', '', 'bf',
    '02', '1972') = 'Geschwister von: CARE Joe ~ bf 021972',
    'Taufdatum ersetzt das leere Geburtsdatum');
  Check(TGeschwisterViewModel.Titel('CARE', 'Joe', '', '', '', '', '',
    '') = 'Geschwister von: CARE Joe',
    'Ohne Datum bleibt der reine Namenskopf');
end;

procedure TGeschwisterTests.TestAnhaengeNummerKetteOhneDuplikate;
var
  kette: AnsiString;
begin
  kette := AnhaengeNummerKette(7, '');
  Check(kette = '000007*', 'Sechsstellige Nummer mit Stern (Zahl6)');
  Check(AnhaengeNummerKette(7, kette) = kette,
    'Wiederholte Nummer wird nicht eingetragen');
  Check(AnhaengeNummerKette(8, kette) = '000007*000008*',
    'Zweite Nummer wird angehaengt');
  Check(AnhaengeNummerKette(0, '') = '', 'Null liefert keine Kette');
end;

procedure TGeschwisterTests.TestKennungGUndH;
begin
  Check(TGeschwisterViewModel.Kennung('vater', 8, 7, 8, 'x') = 'G',
    'Vaterseite: gleiche Mutter = G');
  Check(TGeschwisterViewModel.Kennung('vater', 8, 7, 9, 'x') = 'H',
    'Vaterseite: andere Mutter = H');
  Check(TGeschwisterViewModel.Kennung('mutter', 7, 7, 8, 'x') = 'G',
    'Mutterseite: gleicher Vater = G');
  Check(TGeschwisterViewModel.Kennung('mutter', 7, 3, 8, 'x') = 'H',
    'Mutterseite: anderer Vater = H');
  Check(TGeschwisterViewModel.Kennung('S', 8, 8, 0, 'bf 021972') =
    'bf 021972', 'S-Kette behaelt den Datumsmarker');
end;

procedure TGeschwisterTests.TestZeilenZellen;
var
  z: TGeschwisterZeile;
begin
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '', '1950', '1951',
    '2020', '2021');
  Check(z.Nummer = '     7', 'Nummer rechtsbuendig auf sechs Stellen');
  Check(z.Name = 'CARE, Jack', 'Name und Vorname');
  Check(z.Geburt = '1950', 'Geburtsjahr wird vereinheitlicht');
  Check(z.Sterben = '2020', 'Sterbejahr wird vereinheitlicht');
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '', '', '1951', '', '2021');
  Check(z.Geburt = '1951', 'Taufjahr ersetzt ein fehlendes Geburtsjahr');
  Check(z.Sterben = '2021', 'Beerdigungsjahr ersetzt ein fehlendes Sterbejahr');
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '', 'Bäcker',
    'Leipzig', 'Bonn', 'Limbach', '1950', '', '2020', '');
  Check(z.Name = 'CARE, Jack Bäcker in Leipzig',
    'Kurzbezeichnung ergänzt Beruf und bevorzugten Lebensort');
end;

procedure TGeschwisterTests.TestLeerenUndZeilenSetzen;
var
  z: TGeschwisterZeile;
begin
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '', '1950', '', '2020', '');
  FFrame.grdGeschwister.RowCount := 4;
  FFrame.Leere;
  Check(FFrame.ZeilenAnzahl <= 1,
    'Leere setzt RowCount auf null (die VCL haelt mindestens eine Zeile)');
  Check(FFrame.grdGeschwister.Cells[0, 0] = '', 'Alte Zelle ist geleert');
  Check(FFrame.grdGeschwister.Cells[4, 0] = '', 'Alte Kennung ist geleert');
  FFrame.SetzeZeilenAnzahl(2);
  FFrame.SetzeZeile(1, z, 'G');
  FFrame.SetzeZeile(2, z, 'S');
  Check(FFrame.grdGeschwister.Cells[0, 0] = '     7', 'Zeile 1, Spalte 0');
  Check(FFrame.grdGeschwister.Cells[1, 1] = 'CARE, Jack', 'Zeile 2, Spalte 1');
  Check(FFrame.grdGeschwister.Cells[4, 0] = 'G', 'Zeile 1, Kennung G');
  Check(FFrame.grdGeschwister.Cells[4, 1] = 'S', 'Zeile 2, Kennung S');
end;

procedure TGeschwisterTests.TestDoppelklickDirektUndSenderlos;
var
  probe: TGeschwisterAktionenProbe;
  aktionen: IGeschwisterAktionen;
  vm: TGeschwisterViewModel;
begin
  probe := TGeschwisterAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeGeschwisterAktionen(aktionen);
  vm := TGeschwisterViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.ZeilenEingetroffen(nil, 1, 7, 'Test', '', '', '', '', '', '', '', '', '',
    '', 'S', 0, 0, 0, 'S');
  FFrame.grdGeschwister.Cells[0, 0] := 'nicht die Identitaet';
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(1, probe.Anzahl, 'Eine Nummer wird genau einmal gemeldet');
  CheckEquals(7, probe.Nummer, 'Der Sprung kommt aus den aufgebauten Daten');
  vm.LeerenEingetroffen(nil);
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(1, probe.Anzahl, 'Nach dem Leeren gibt es keinen Sprung');
end;

procedure TGeschwisterTests.TestSprungdatenBleibenBeimAktualisierenEindeutig;
var
  vm: TGeschwisterViewModel;
  nummer: Integer;
begin
  vm := TGeschwisterViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.ZeilenEingetroffen(nil, 1, 12, 'A', '', '', '', '', '', '', '', '', '', '',
    'S', 0, 0, 0, 'S');
  vm.ZeilenEingetroffen(nil, 2, 12, 'A', '', '', '', '', '', '', '', '', '', '',
    'S', 0, 0, 0, 'S');
  vm.ZeilenEingetroffen(nil, 3, 24, 'B', '', '', '', '', '', '', '', '', '', '',
    'S', 0, 0, 0, 'S');
  CheckEquals(2, FFrame.ZeilenAnzahl);
  Check(vm.Sprungnummer(1, nummer));
  CheckEquals(24, nummer);
  Check(not vm.Sprungnummer(2, nummer));
  vm.LeerenEingetroffen(nil);
  Check(not vm.Sprungnummer(0, nummer));
  vm.ZeilenEingetroffen(nil, 1, 35, 'C', '', '', '', '', '', '', '', '', '', '',
    'S', 0, 0, 0, 'S');
  Check(vm.Sprungnummer(0, nummer));
  CheckEquals(35, nummer);
end;

procedure TGeschwisterTests.TestKontextmenueStartetEntwurfNurBeiVorhandenerAktion;
var
  probe: TGeschwisterAktionenProbe;
  aktionen: IGeschwisterAktionen;
begin
  FFrame.pmnGeschwisterPopup(nil);
  Check(not FFrame.mniBruderHinzufuegen.Enabled,
    'Ohne Host-Aktion ist der neue Bruderpfad deaktiviert');
  Check(not FFrame.mniSchwesterHinzufuegen.Enabled,
    'Ohne Host-Aktion ist der neue Schwesterpfad deaktiviert');

  probe := TGeschwisterAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeGeschwisterAktionen(aktionen);
  FFrame.pmnGeschwisterPopup(nil);
  Check(FFrame.mniBruderHinzufuegen.Enabled);
  Check(FFrame.mniSchwesterHinzufuegen.Enabled);
  FFrame.BruderHinzufuegenClick(nil);
  CheckEquals(1, probe.BruderEntwuerfe);
  FFrame.SchwesterHinzufuegenClick(nil);
  CheckEquals(1, probe.SchwesterEntwuerfe);
end;

procedure TGeschwisterTests.TestTitelRohdatenWerdenZurAktion;
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  try
    FTitelListe.Abonnieren(vm.TitelEingetroffen);
    vm.AktionTexte.Abonnieren(TitelMelder);
    FTitelListe.Melden(nil, 'CARE', 'Joe', '', '', '', 'bf', '02', '1972',
      800);
    CheckEquals(1, FTitelRufe, 'Genau eine Titel-Aktion pro Meldung');
    CheckEquals('Geschwister von: CARE Joe ~ bf 021972',
      FTitelText, 'Der Satz des ViewModels steht auf der Aktion');
  finally
    vm.Free;
  end;
end;

procedure TGeschwisterTests.TestTitelAktionErreichtView;
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  { Der Frame besitzt das ViewModel; es wird in TearDown mit ihm frei. }
  FFrame.VerbindeViewModel(vm);
  Check(vm.AktionTexte.Enthaelt(FFrame.ViewTitelAusfuehren),
    'Der View steht in der Titel-Aktionsliste');
  FTitelListe.Abonnieren(vm.TitelEingetroffen);
  FTitelListe.Melden(nil, 'CARE', 'Joe', '', '', '', 'bf', '02', '1972',
    800);
  CheckEquals('Geschwister von: CARE Joe ~ bf 021972',
    FFrame.lblWert26.Caption, 'Der View setzt den Titel selbst');
  CheckEquals(Round((800 - FFrame.lblWert26.Width) / 2.0),
    FFrame.lblWert26.Left,
    'Die Zentrierung folgt der Originalformel mit der Kontextbreite');
end;

procedure TGeschwisterTests.TestLeerenKette;
var
  vm: TGeschwisterViewModel;
begin
  FFrame.Leere;  { Rest von vornherein }
  FFrame.grdGeschwister.RowCount := 3;
  FFrame.grdGeschwister.Cells[0, 1] := 'x';
  vm := TGeschwisterViewModel.Create(0);
  { Der Frame besitzt das ViewModel; es wird in TearDown mit ihm frei. }
  FFrame.VerbindeViewModel(vm);
  FLeerenListe.Abonnieren(vm.LeerenEingetroffen);
  FLeerenListe.Melden(nil);
  Check(FFrame.ZeilenAnzahl <= 1, 'Das Gitter wurde nach der Kette geleert');
  Check(FFrame.grdGeschwister.Cells[0, 0] = '', 'Alte Zellen sind geleert');
end;

procedure TGeschwisterTests.TestZeileEingetroffenBautKennung;
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  try
    FZeilenListe.Abonnieren(vm.ZeilenEingetroffen);
    vm.AktionZeilen.Abonnieren(ZeilenMelder);
    { 'G': gleiche zweite Elternseite. }
    FZeilenListe.Melden(nil, 1, 7, 'CARE', 'Jack', '', '', '', '', '', '', '',
      '', '', 'vater', 8, 7, 8, '');
    CheckEquals(1, FRowAnzahl, 'Eine Zeilen-Aktion pro Meldung');
    CheckEquals('G', FRufKennung, 'vater-Zeile: gleiche Mutter = G');
    { 'H': abweichende zweite Seite. }
    FZeilenListe.Melden(nil, 2, 8, 'CARE', 'Jack', '', '', '', '', '', '', '',
      '', '', 'vater', 8, 7, 9, '');
    CheckEquals('H', FRufKennung, 'vater-Zeile: andere Mutter = H');
    FZeilenListe.Melden(nil, 3, 9, 'CARE', 'Jack', '', '', '', '', '', '', '',
      '', '', 'mutter', 7, 7, 8, '');
    CheckEquals('G', FRufKennung, 'mutter-Zeile: kein Vater = G');
    FZeilenListe.Melden(nil, 4, 10, 'CARE', 'Jack', '', '', '', '', '', '', '',
      '', '', 'mutter', 7, 3, 8, '');
    CheckEquals('H', FRufKennung, 'mutter-Zeile: anderer Vater = H');
    { 'S': der Datumsmarker bleibt stehen. }
    FZeilenListe.Melden(nil, 5, 11, 'CARE', 'Jack', '', '', '', '', '', '', '',
      '', '', 'S', 0, 0, 0, 'bf 021972');
    CheckEquals('bf 021972', FRufKennung, 'S-Zeile behaelt den Marker');
    CheckEquals(5, FRowAnzahl, 'Alle fuenf Meldungen kamen an');
  finally
    { Kein Frame-VM hier: das ViewModel ist isoliert und wird heruntergezoehlt. }
    vm.Free;
  end;
end;

procedure TGeschwisterTests.TestZeileAktionErreichtView;
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  { Der Frame besitzt das ViewModel; es wird in TearDown mit ihm frei. }
  FFrame.VerbindeViewModel(vm);
  Check(vm.AktionZeilen.Enthaelt(FFrame.ViewZeileAusfuehren),
    'Der View steht in der Zeilen-Aktionsliste');
  FZeilenListe.Abonnieren(vm.ZeilenEingetroffen);
  FFrame.Leere;  { Das Wachstum der Zeilenzahl muss einmal gezaehlt werden. }
  FZeilenListe.Melden(nil, 1, 6, 'FIRST', '', '', '', '', '', '', '', '', '',
    '', 'S', 0, 0, 0, 'S');
  FZeilenListe.Melden(nil, 2, 7, 'CARE', 'Jack', '', '', '', '', '', '1950',
    '', '2020', '', 'S', 0, 0, 0, 'S');
  CheckEquals(2, FFrame.grdGeschwister.RowCount,
    'Der View baut die Zeilenanszahl selbst aus der Zielzeile');
  CheckEquals('     7', FFrame.grdGeschwister.Cells[0, 1],
    'Zelleninhalt aus der Zeile');
  CheckEquals('CARE, Jack', FFrame.grdGeschwister.Cells[1, 1], 'Spalte 1');
  CheckEquals('1950', FFrame.grdGeschwister.Cells[2, 1], 'Spalte 2');
  CheckEquals('2020', FFrame.grdGeschwister.Cells[3, 1], 'Spalte 3');
  CheckEquals('S', FFrame.grdGeschwister.Cells[4, 1], 'Kennung S unveraendert');
end;

procedure TGeschwisterTests.TestGeometrieKette;
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  { Der Frame besitzt das ViewModel; es wird in TearDown mit ihm frei. }
  FFrame.VerbindeViewModel(vm);
  FSkalierenListe.Abonnieren(vm.SkalierenEingetroffen);
  FZeilenhoeheListe.Abonnieren(vm.ZeilenhoeheEingetroffen);
  FSpaltenbreitenListe.Abonnieren(vm.SpaltenbreitenEingetroffen);
  FSkalierenListe.Melden(nil, 2.0);
  FZeilenhoeheListe.Melden(nil, 16);
  Check(FFrame.grdGeschwister.DefaultRowHeight = 16,
    'Zeilenhoehe kommt ueber die Kette an');
  Check(FFrame.grdGeschwister.ColWidths[4] = 66,
    'Spalte 4 wird durch die Skalierung verdoppelt (33 -> 66)');
  { Die Spaltenbreiten-Aktion setzt die Originalformel auf der aktuellen
    Grid-Breite neu. }
  FSpaltenbreitenListe.Melden(nil);
  Check(FFrame.grdGeschwister.ColWidths[4] =
    Round(FFrame.grdGeschwister.Width * 1.5 / 10),
    'Spaltenbreiten-Aktion setzt die Originalformel neu');
end;

initialization
  RegisterTest(TGeschwisterTests.Suite);
end.
