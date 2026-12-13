unit TestDatum;

interface

uses
  TestFramework, SysUtils, AHNHelpers;

type
  { Regressionstest fuer die Datum-Pruefung aus TForm1.datcheck (005D859C).
    Der fachliche Kern wird vor der Auslagerung an AHNHelpers.DatumPruefMeldung
    festgehalten: Trim-Pruefung je Teil, Punkt-Konkatenation der Rohwerte und
    der originale Meldetext bei einem ungueltigen Datum. }
  TDatumTests = class(TTestCase)
  published
    procedure TestAlleTeileLeer;
    procedure TestLeerNachTrim;
    procedure TestGueltigesDatum;
    procedure TestTeilweiseGefuellt;
    procedure TestUngueltigerMonat;
    procedure TestUngueltigerTag;
    procedure TestSchaltjahrGueltig;
    procedure TestSchaltjahrUngueltig;
    procedure TestNurJahr;
  end;

implementation

procedure TDatumTests.TestAlleTeileLeer;
begin
  { Drei leere Teile -> keine Pruefung, keine Meldung. }
  CheckEquals('', AHNHelpers.DatumPruefMeldung('', '', ''));
end;

procedure TDatumTests.TestLeerNachTrim;
begin
  { Trim gilt je Teil: reine Leerzeichen zaehlen als leer. }
  CheckEquals('', AHNHelpers.DatumPruefMeldung(' ', '  ', '   '));
end;

procedure TDatumTests.TestGueltigesDatum;
begin
  CheckEquals('', AHNHelpers.DatumPruefMeldung('01', '02', '1990'));
end;

procedure TDatumTests.TestTeilweiseGefuellt;
begin
  { Schon ein gefuellter Teil loest die Pruefung aus; die Rohwerte werden
    mit Punkten konkateniert, auch wenn ein Teil leer bleibt. }
  CheckEquals('Datum : 01..1990   Okay ?',
    AHNHelpers.DatumPruefMeldung('01', '', '1990'));
end;

procedure TDatumTests.TestUngueltigerMonat;
begin
  CheckEquals('Datum : 01.13.1990   Okay ?',
    AHNHelpers.DatumPruefMeldung('01', '13', '1990'));
end;

procedure TDatumTests.TestUngueltigerTag;
begin
  CheckEquals('Datum : 31.02.1990   Okay ?',
    AHNHelpers.DatumPruefMeldung('31', '02', '1990'));
end;

procedure TDatumTests.TestSchaltjahrGueltig;
begin
  CheckEquals('', AHNHelpers.DatumPruefMeldung('29', '02', '2000'));
end;

procedure TDatumTests.TestSchaltjahrUngueltig;
begin
  CheckEquals('Datum : 29.02.1900   Okay ?',
    AHNHelpers.DatumPruefMeldung('29', '02', '1900'));
end;

procedure TDatumTests.TestNurJahr;
begin
  { Nur das Jahr gefuellt: '..Jahr' ist kein gueltiges Datum. }
  CheckEquals('Datum : ..1990   Okay ?',
    AHNHelpers.DatumPruefMeldung('', '', '1990'));
end;

initialization
  RegisterTest(TDatumTests.Suite);
end.
