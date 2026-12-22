unit TestEheVM;

{ Regressionstest des Ehe-ViewModels. Der hier zuerst festgehaltene Kern ist
  der Grund fuer den beobachteten Fehler: Das Original (005D6604/ehenanz)
  kopiert die Verbindungszeilen von StringGrid1 Spalte 1..5 in das
  Partner-Gitter StringGrid3 Spalte 0..4. Die Rekonstruktion hatte diesen
  Block nie uebernommen, daher blieben Partner, Orte und Quellen leer.
  Die Regel ist pur und wird hier vor der Implementierung festgehalten. }

interface

uses
  TestFramework, SysUtils, Classes, AHNEheSignale, AHNEheVM;

type
  TEheVMTests = class(TTestCase)
  private
    FTitelQuelle: TEheTitelListe;
    FZeilenQuelle: TEheZeilenListe;
    FTextAktionen: Integer;
    FLetzterText: AnsiString;
    FZeilenAktionen: Integer;
    FLetzteZeilen: TEheZeilen;
    procedure TextEmpfangen(Sender: TObject; const AText: AnsiString);
    procedure ZeilenEmpfangen(Sender: TObject; const AZeilen: TEheZeilen);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestTitel;
    procedure TestVerbindungsartNormalisieren;
    procedure TestZeilenLeer;
    procedure TestZeilenEineZeile;
    procedure TestZeilenMehrereZeilen;
    procedure TestTitelKette;
    procedure TestZeilenKette;
    procedure TestAbbestellungBeiDestroy;
  end;

implementation

procedure TEheVMTests.TextEmpfangen(Sender: TObject; const AText: AnsiString);
begin
  Inc(FTextAktionen);
  FLetzterText := AText;
end;

procedure TEheVMTests.ZeilenEmpfangen(Sender: TObject; const AZeilen: TEheZeilen);
begin
  Inc(FZeilenAktionen);
  FLetzteZeilen := AZeilen;
end;

procedure TEheVMTests.SetUp;
begin
  inherited SetUp;
  FTitelQuelle := TEheTitelListe.Create;
  FZeilenQuelle := TEheZeilenListe.Create;
  FTextAktionen := 0;
  FLetzterText := '';
  FZeilenAktionen := 0;
  SetLength(FLetzteZeilen, 0);
end;

procedure TEheVMTests.TearDown;
begin
  FTitelQuelle.Free;
  FZeilenQuelle.Free;
  inherited TearDown;
end;

procedure TEheVMTests.TestTitel;
begin
  CheckEquals('Verbindung(en) von : Mustermann Max',
    TEheViewModel.Titel('Mustermann', 'Max'));
end;

procedure TEheVMTests.TestVerbindungsartNormalisieren;
var
  Wert, Neu: string;
begin
  Check(TEheViewModel.NormalisiereVerbindungsart('Eheschl', evrEheschliessung, Wert));
  CheckEquals('Eheschliessung', Wert);
  Check(TEheViewModel.NormalisiereVerbindungsart('andere Bez', evrAndere, Wert));
  CheckEquals('andere Beziehung', Wert);
  Check(TEheViewModel.NormalisiereVerbindungsart('andere Beziehung Eheschl',
    evrEheschliessung, Wert));
  CheckEquals('Eheschliessung', Wert);
  Check(not TEheViewModel.NormalisiereVerbindungsart(Wert, evrAndere, Neu),
    'Die zweite Regel prueft den nach der ersten Regel gespeicherten Wert');
  CheckEquals('Eheschliessung', Neu);
  Check(TEheViewModel.NormalisiereVerbindungsart('Eheschliessung', evrEheschliessung, Wert),
    'Auch der kanonische Wert loest historisch einen Speicherauftrag aus');
  CheckEquals('Eheschliessung', Wert);
  Check(not TEheViewModel.NormalisiereVerbindungsart('EHESCHL', evrEheschliessung, Wert),
    'Gross-/Kleinschreibung bleibt relevant');
  CheckEquals('EHESCHL', Wert);
  Check(not TEheViewModel.NormalisiereVerbindungsart('', evrAndere, Wert));
  CheckEquals('', Wert);
end;

procedure TEheVMTests.TestZeilenLeer;
var
  quell: TEheZeilen;
  ziel: TEheZeilen;
begin
  SetLength(quell, 0);
  ziel := TEheViewModel.Zeilen(quell);
  CheckEquals(0, Length(ziel));
end;

procedure TEheVMTests.TestZeilenEineZeile;
var
  quell, ziel: TEheZeilen;
begin
  SetLength(quell, 1);
  quell[0].Spalte[0] := '';
  quell[0].Spalte[1] := '     12';
  quell[0].Spalte[2] := 'Meier Hans';
  quell[0].Spalte[3] := 'J';
  quell[0].Spalte[4] := '';
  quell[0].Spalte[5] := 'oo';
  ziel := TEheViewModel.Zeilen(quell);
  CheckEquals(1, Length(ziel));
  { Spalte 0 des Quellgitters (immer leer) faellt weg. }
  CheckEquals('     12', ziel[0].Spalte[0]);
  CheckEquals('Meier Hans', ziel[0].Spalte[1]);
  CheckEquals('J', ziel[0].Spalte[2]);
  CheckEquals('', ziel[0].Spalte[3]);
  CheckEquals('oo', ziel[0].Spalte[4]);
end;

procedure TEheVMTests.TestZeilenMehrereZeilen;
var
  quell, ziel: TEheZeilen;
  i: Integer;
begin
  SetLength(quell, 3);
  for i := 0 to 2 do
  begin
    quell[i].Spalte[0] := 'weg';
    quell[i].Spalte[1] := IntToStr(i + 1);
    quell[i].Spalte[2] := 'Name' + IntToStr(i);
    quell[i].Spalte[3] := 'G';
    quell[i].Spalte[4] := 'T';
    quell[i].Spalte[5] := 'K1900';
  end;
  ziel := TEheViewModel.Zeilen(quell);
  CheckEquals(3, Length(ziel));
  for i := 0 to 2 do
  begin
    CheckEquals(IntToStr(i + 1), ziel[i].Spalte[0]);
    CheckEquals('Name' + IntToStr(i), ziel[i].Spalte[1]);
    CheckEquals('K1900', ziel[i].Spalte[4]);
  end;
end;

procedure TEheVMTests.TestTitelKette;
var
  vm: TEheViewModel;
begin
  vm := TEheViewModel.Create(0);
  try
    vm.AbonniereTitel(FTitelQuelle);
    vm.AktionTexte.Abonnieren(TextEmpfangen);
    FTitelQuelle.Melden(Self, 'Mustermann', 'Max');
    CheckEquals(1, FTextAktionen);
    CheckEquals('Verbindung(en) von : Mustermann Max', FLetzterText);
  finally
    vm.Free;
  end;
end;

procedure TEheVMTests.TestZeilenKette;
var
  vm: TEheViewModel;
  quell: TEheZeilen;
begin
  SetLength(quell, 1);
  quell[0].Spalte[1] := '7';
  quell[0].Spalte[2] := 'Schulz Anna';
  vm := TEheViewModel.Create(0);
  try
    vm.AbonniereZeilen(FZeilenQuelle);
    vm.AktionZeilen.Abonnieren(ZeilenEmpfangen);
    FZeilenQuelle.Melden(Self, quell);
    CheckEquals(1, FZeilenAktionen);
    CheckEquals(1, Length(FLetzteZeilen));
    CheckEquals('7', FLetzteZeilen[0].Spalte[0]);
    CheckEquals('Schulz Anna', FLetzteZeilen[0].Spalte[1]);
  finally
    vm.Free;
  end;
end;

procedure TEheVMTests.TestAbbestellungBeiDestroy;
var
  vm: TEheViewModel;
begin
  vm := TEheViewModel.Create(0);
  vm.AbonniereTitel(FTitelQuelle);
  vm.AbonniereZeilen(FZeilenQuelle);
  Check(FTitelQuelle.Enthaelt(vm.TitelEingetroffen), 'Titel abonniert');
  vm.Free;
  CheckEquals(0, FTitelQuelle.Anzahl);
  CheckEquals(0, FZeilenQuelle.Anzahl);
end;

initialization
  RegisterTest(TEheVMTests.Suite);
end.
