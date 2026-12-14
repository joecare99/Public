unit TestGolden;

{ W2 Golden-Integrationstest. Die echte Startsequenz, der echte BDE-Leser
  und der echte .hej-Schreiber laufen im Programm-Rumpf (AHNGoldenTests.dpr)
  auf einer frischen Temp-Kopie der Fixture. Diese DUnit-Faelle pruefen die
  dabei festgehaltenen Ergebnisse: bytegenaue Ausgabe gegen Test.hej,
  erste Abweichungsposition bei Fehler, und das Datenmanifest gegen den
  Start-/Anzeige-Kontrollzustand. Kein Produktivbestand, keine Original-EXE. }

interface

uses
  TestFramework;

type
  TGoldenTests = class(TTestCase)
  published
    procedure TestFixtureVoraussetzungen;
    procedure TestGoldenByteGleich;
    procedure TestDatenmanifest;
    procedure TestBilderGalerieImHauptformular;
  end;

implementation

uses
  SysUtils, GoldenKontext, AHNHauptfenster, AHNBilderGalerie;

procedure TGoldenTests.TestFixtureVoraussetzungen;
var
  erste: Integer;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Check(FileExists(FixturePfad + 'Data.hej'), 'Data.hej vorhanden');
  Check(FileExists(FixturePfad + 'Test.hej'), 'Test.hej vorhanden');
  Check(FileExists(FixturePfad + 'AWD.DB'), 'AWD.DB der Fixture vorhanden');
  Check(DateienGleich(FixturePfad + 'Data.hej', FixturePfad + 'Test.hej',
    erste), 'Data.hej und Test.hej sind bytegleich; erste Abweichung Byte ' +
    IntToStr(erste));
end;

procedure TGoldenTests.TestGoldenByteGleich;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Check(FileExists(ZielDatei), 'Zieldatei wurde erzeugt: ' + ZielDatei);
  Check(GoldenVergleichErgebnis,
    '.hej bytegleich zu Test.hej; erste Abweichung bei Byte ' +
    IntToStr(ErsteAbweichungGolden));
end;

procedure TGoldenTests.TestDatenmanifest;
var
  unterschied: string;
begin
  Check(Assigned(ManifestVorher), 'Kontrollmanifest vorhanden');
  Check(Assigned(ManifestNachher), 'Manifest nach der Sicherung vorhanden');
  if Assigned(ManifestVorher) and Assigned(ManifestNachher) then
    Check(ManifestGleich(ManifestVorher, ManifestNachher, unterschied),
      'Datenmanifest unveraendert: ' + unterschied);
end;

procedure TGoldenTests.TestBilderGalerieImHauptformular;
begin
  Check(Assigned(Form1), 'Hauptformular ist fuer den Golden-Start erzeugt');
  if Assigned(Form1) then
  begin
    Check(Assigned(Form1.BilderGalerie), 'Galerie-Frame ist in Form1 gestreamt');
    CheckEquals(31, Form1.BilderGalerie.ComponentCount,
      'Frame enthaelt 25 Bildslots und sechs Labels');
    Check(Form1.BilderGalerie.FindComponent('imgWert26') <> nil,
      'letzter Bildslot wird aus Frame-DFM geladen');
  end;
end;

initialization
  RegisterTest(TGoldenTests.Suite);
end.
