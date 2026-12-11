unit TestGeschwister;

{ W3-Fortsetzung 2026-12-11 (W3-Zielarchitektur, Schritt 6): DUnit-Gates
  fuer den Geschwister-Tab (TabSheet5).

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. Titel, Zeilen, Leerung, Geometrie und der Doppelklick
  laufen ueber die Ereigniskette Host -> ViewModel -> Aktion -> View.
  Der Host-DFM-Einbau und die Tab-Eintritte werden im Golden-Rumpf
  geprueft (Tests/TestGeschwisterHost.pas). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids,
  AHNGeschwister, AHNGeschwisterVM, AHNGeschwisterSignale;

type
  TGeschwisterTests = class(TTestCase)
  private
    FFrame: TGeschwisterFrame;
    FRufAnzahl: Integer;
    FRufNummer: Integer;
    FRufSender: TObject;
    FRufZelle: AnsiString;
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
    procedure PersonGeroeffnet(Sender: TObject; ANummer: Integer);
    procedure DoppelklickZelle(Sender: TObject; const AZelle: AnsiString);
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
    procedure TestDoppelklickMeldetAufListe;
    procedure TestDoppelklickKetteUeberVm;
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

procedure TGeschwisterTests.PersonGeroeffnet(Sender: TObject;
  ANummer: Integer);
begin
  Inc(FRufAnzahl);
  FRufNummer := ANummer;
  FRufSender := Sender;
end;

procedure TGeschwisterTests.DoppelklickZelle(Sender: TObject;
  const AZelle: AnsiString);
begin
  Inc(FRufAnzahl);
  FRufSender := Sender;
  FRufZelle := AZelle;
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
  FRufAnzahl := 0;
  FRufNummer := 0;
  FRufSender := nil;
  FRufZelle := '';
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
var
  handler: TGeschwisterDoppelklickEreignis;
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
  Check(Pos('(oder Eingabetaste) wechselt zur ausgew'#228'hlten Person',
    FFrame.StringGrid4.Hint) > 0,
    'Hinweistext unveraendert');
  { Die neue eigene Liste des Views: vor der ersten Abonnierung leer. }
  Check(Assigned(FFrame.DoppelklickEreignisse), 'Doppelklickliste existiert');
  handler := DoppelklickZelle;
  Check(FFrame.DoppelklickEreignisse.Enthaelt(handler) = False,
    'Die leere Doppelklickliste enthaelt noch keinen fremden Handler');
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
  Check(TGeschwisterViewModel.Kennung('vater', 8, 8, 0, 'x') = 'G',
    'Vaterseite: gleiche Mutter = G');
  Check(TGeschwisterViewModel.Kennung('vater', 8, 7, 0, 'x') = 'H',
    'Vaterseite: andere Mutter = H');
  Check(TGeschwisterViewModel.Kennung('mutter', 7, 0, 0, 'x') = 'G',
    'Mutterseite: kein Vater = G');
  Check(TGeschwisterViewModel.Kennung('mutter', 7, 0, 3, 'x') = 'H',
    'Mutterseite: anderer Vater = H');
  Check(TGeschwisterViewModel.Kennung('S', 8, 8, 0, 'bf 021972') =
    'bf 021972', 'S-Kette behaelt den Datumsmarker');
end;

procedure TGeschwisterTests.TestZeilenZellen;
var
  z: TGeschwisterZeile;
begin
  z := TGeschwisterViewModel.Zeile(7, 'CARE', 'Jack', '1950', '1951',
    '2020', '2021');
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
    'Leere setzt RowCount auf null (die VCL haelt mindestens eine Zeile)');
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

procedure TGeschwisterTests.TestDoppelklickMeldetAufListe;
var
  handler: TGeschwisterDoppelklickEreignis;
begin
  handler := DoppelklickZelle;
  FFrame.DoppelklickEreignisse.Abonnieren(handler);
  FFrame.StringGrid4.RowCount := 1;
  FFrame.StringGrid4.Row := 0;
  FFrame.StringGrid4.Cells[0, 0] := '     7';
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(1, FRufAnzahl, 'Ein Doppelklick wird genau einmal gemeldet');
  CheckEquals('     7', FRufZelle, 'Die Zelle wird roh gemeldet');
  Check(FRufSender = FFrame, 'Sender ist der Frame');
  { Das Filtern ist Aufgabe des ViewModels: selbst eine Leerzelle wird
    noch auf der Rohliste gemeldet. }
  FFrame.StringGrid4.Cells[0, 0] := ' ';
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(2, FRufAnzahl, 'Auch die Leerzelle wird roh gemeldet');
  FFrame.DoppelklickEreignisse.Abbestellen(handler);
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(2, FRufAnzahl, 'Abbestellter Empfaenger wird nicht gerufen');
  Check(FFrame.DoppelklickEreignisse.Enthaelt(handler) = False,
    'Die Liste ist danach leer');
end;

procedure TGeschwisterTests.TestDoppelklickKetteUeberVm;
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  { Der Frame besitzt das ViewModel; es wird in TearDown mit ihm frei. }
  FFrame.VerbindeViewModel(vm);
  Check(FFrame.VM = vm, 'Der View kennt sein ViewModel');
  vm.AbonniereDoppelklick(FFrame.DoppelklickEreignisse);
  vm.AktionPersonOeffnen.Abonnieren(PersonGeroeffnet);
  Check(FFrame.DoppelklickEreignisse.Enthaelt(vm.DoppelklickEingetroffen),
    'Das ViewModel ist auf der Liste des Frames angemeldet');
  Check(vm.AktionPersonOeffnen.Enthaelt(PersonGeroeffnet),
    'Der Empfaenger steht auf der PersonOeffnen-Aktionsliste');
  FFrame.StringGrid4.RowCount := 1;
  FFrame.StringGrid4.Row := 0;
  FFrame.StringGrid4.Cells[0, 0] := '     7';
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(1, FRufAnzahl, 'Der Filter laesst echte Nummern durch');
  CheckEquals(7, FRufNummer, 'Der Nummerwert wird uebernommen');
  Check(FRufSender = FFrame, 'Sender bleibt der Frame');
  FFrame.StringGrid4.Cells[0, 0] := ' ';
  FFrame.GeschwisterDoppelklick(nil);
  CheckEquals(1, FRufAnzahl, 'Die Leerzelle traegt keine Aktion');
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
    FFrame.Label26.Caption, 'Der View setzt den Titel selbst');
  CheckEquals(Round((800 - FFrame.Label26.Width) / 2.0),
    FFrame.Label26.Left,
    'Die Zentrierung folgt der Originalformel mit der Kontextbreite');
end;

procedure TGeschwisterTests.TestLeerenKette;
var
  vm: TGeschwisterViewModel;
begin
  FFrame.Leere;  { Rest von vornherein }
  FFrame.StringGrid4.RowCount := 3;
  FFrame.StringGrid4.Cells[0, 1] := 'x';
  vm := TGeschwisterViewModel.Create(0);
  { Der Frame besitzt das ViewModel; es wird in TearDown mit ihm frei. }
  FFrame.VerbindeViewModel(vm);
  FLeerenListe.Abonnieren(vm.LeerenEingetroffen);
  FLeerenListe.Melden(nil);
  Check(FFrame.ZeilenAnzahl <= 1, 'Das Gitter wurde nach der Kette geleert');
  Check(FFrame.StringGrid4.Cells[0, 1] = '', 'Alte Zellen sind geleert');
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
    FZeilenListe.Melden(nil, 1, 7, 'CARE', 'Jack', '', '', '', '',
      'vater', 8, 8, 0, '');
    CheckEquals(1, FRowAnzahl, 'Eine Zeilen-Aktion pro Meldung');
    CheckEquals('G', FRufKennung, 'vater-Zeile: gleiche Mutter = G');
    { 'H': abweichende zweite Seite. }
    FZeilenListe.Melden(nil, 1, 7, 'CARE', 'Jack', '', '', '', '',
      'vater', 8, 7, 0, '');
    CheckEquals('H', FRufKennung, 'vater-Zeile: andere Mutter = H');
    FZeilenListe.Melden(nil, 1, 7, 'CARE', 'Jack', '', '', '', '',
      'mutter', 7, 0, 0, '');
    CheckEquals('G', FRufKennung, 'mutter-Zeile: kein Vater = G');
    FZeilenListe.Melden(nil, 1, 7, 'CARE', 'Jack', '', '', '', '',
      'mutter', 7, 0, 3, '');
    CheckEquals('H', FRufKennung, 'mutter-Zeile: anderer Vater = H');
    { 'S': der Datumsmarker bleibt stehen. }
    FZeilenListe.Melden(nil, 1, 7, 'CARE', 'Jack', '', '', '', '',
      'S', 0, 0, 0, 'bf 021972');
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
  FZeilenListe.Melden(nil, 2, 7, 'CARE', 'Jack', '1950', '', '2020', '',
    'S', 0, 0, 0, 'S');
  CheckEquals(2, FFrame.StringGrid4.RowCount,
    'Der View baut die Zeilenanszahl selbst aus der Zielzeile');
  CheckEquals('     7', FFrame.StringGrid4.Cells[0, 1],
    'Zelleninhalt aus der Zeile');
  CheckEquals('CARE Jack', FFrame.StringGrid4.Cells[1, 1], 'Spalte 1');
  CheckEquals('* 1950', FFrame.StringGrid4.Cells[2, 1], 'Spalte 2');
  CheckEquals('+ 2020', FFrame.StringGrid4.Cells[3, 1], 'Spalte 3');
  CheckEquals('S', FFrame.StringGrid4.Cells[4, 1], 'Kennung S unveraendert');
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
  Check(FFrame.StringGrid4.DefaultRowHeight = 16,
    'Zeilenhoehe kommt ueber die Kette an');
  Check(FFrame.StringGrid4.ColWidths[4] = 66,
    'Spalte 4 wird durch die Skalierung verdoppelt (33 -> 66)');
  { Die Spaltenbreiten-Aktion setzt die Originalformel auf der aktuellen
    Grid-Breite neu. }
  FSpaltenbreitenListe.Melden(nil);
  Check(FFrame.StringGrid4.ColWidths[4] =
    Round(FFrame.StringGrid4.Width * 1.5 / 10),
    'Spaltenbreiten-Aktion setzt die Originalformel neu');
end;

initialization
  RegisterTest(TGeschwisterTests.Suite);
end.
