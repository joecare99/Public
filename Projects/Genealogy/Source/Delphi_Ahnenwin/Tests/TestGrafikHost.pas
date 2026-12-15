unit TestGrafikHost;

{ Regression gate for the selected-person cursor when clearing filters before
  a relationship chart. Runs only against the isolated M12 Golden data copy. }

interface

uses
  TestFramework;

type
  TGrafikHostTests = class(TTestCase)
  published
    procedure TestFilterEntfernenBewahrtAktuelleGrafikperson;
  end;

implementation

uses
  SysUtils, AHNDatenmodul, AHNHauptfenster, AHNGlobals, GoldenKontext;

procedure TGrafikHostTests.TestFilterEntfernenBewahrtAktuelleGrafikperson;
var
  originalNummer: Integer;
  originalIndex, originalFilter, filter4, filter6, filter7: string;
  originalFiltered, filtered4, filtered6, filtered7: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  Check(Assigned(Form1) and Assigned(DataModule2),
    'Hauptformular und Datamodul muessen geladen sein');
  if (not Assigned(Form1)) or (not Assigned(DataModule2)) then
    Exit;

  originalNummer := DataModule2.tblPersonenNummer.AsInteger;
  originalIndex := DataModule2.tblPersonen.IndexName;
  originalFilter := DataModule2.tblPersonen.Filter;
  originalFiltered := DataModule2.tblPersonen.Filtered;
  filter4 := DataModule2.tblPersonen4.Filter;
  filtered4 := DataModule2.tblPersonen4.Filtered;
  filter6 := DataModule2.tblPersonen6.Filter;
  filtered6 := DataModule2.tblPersonen6.Filtered;
  filter7 := DataModule2.tblPersonen7.Filter;
  filtered7 := DataModule2.tblPersonen7.Filtered;
  try
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := '';
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([7]),
      'Fixture-Person Jack Care (#7) ist ueber den Personenindex auffindbar');
    Check(SameText(DataModule2.tblPersonenVornamen.AsString, 'Jack'),
      'Person #7 ist Jack Care');
    Form1.anzeigen;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([7]),
      'Table17 kann Jack Care (#7) auffinden');
    CheckEquals(0, DataModule2.tblPersonen7Vater.AsInteger,
      'Fixture Table17 enthaelt fuer Jack Care keinen Vater');
    CheckEquals(0, DataModule2.tblPersonen7Mutter.AsInteger,
      'Fixture Table17 enthaelt fuer Jack Care keine Mutter');
    Check(DataModule2.tblPersonen7.FindKey([1]),
      'Table17 kann Joe Care (#1) auffinden');
    CheckEquals(7, DataModule2.tblPersonen7Vater.AsInteger,
      'Fixture Table17 verknuepft Joe Care (#1) als Sohn von Jack Care (#7)');
    DataModule2.tblPersonen7.IndexName := 'vat';
    Check(DataModule2.tblPersonen7.FindKey([7]),
      'BDE-Index vat findet Kinder von Jack Care');
    CheckEquals(7, DataModule2.tblPersonen7Vater.AsInteger,
      'Index vat positioniert auf einen Datensatz mit Vater #7');
    CheckEquals(1, DataModule2.tblPersonen7Nummer.AsInteger,
      'Index vat liefert Joe Care (#1) als Kind von Jack Care');
    DataModule2.tblPersonen7.IndexName := '';
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.IndexName := 'num';
    Check(not DataModule2.tblEhen4.FindKey([7]),
      'Fixture hat keinen Ehe-/Partnerdatensatz fuer Jack (#7); die ' +
      'Testfall deckt direkte Kinder ohne Eheeintrag ab');
    DataModule2.tblEhen4.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([7]),
      'Table17 vor dem Wechsel wieder auf Jack Care stellen');
    DataModule2.tblPersonen7.Close;
    Check(DataModule2.tblPersonen.FindKey([1]),
      'Fixture-Person Joe Care (#1) ist auffindbar');
    CheckEquals(7, DataModule2.tblPersonenVater.AsInteger,
      'Joe Care (#1) ist in der Fixture als Sohn von Jack Care (#7) verknuepft');
    Check(DataModule2.tblPersonen.FindKey([7]),
      'vor dem Grafikaufruf wieder Jack Care (#7) aktivieren');
    Form1.aus1Click(nil);
    CheckEquals(7, DataModule2.tblPersonenNummer.AsInteger,
      'aus1Click behaelt den aktuellen Datensatzzeiger bei');
    Check(SameText(DataModule2.tblPersonenVornamen.AsString, 'Jack'),
      'der wiederhergestellte Zeiger steht auf Jack Care');
  finally
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := originalFilter;
    DataModule2.tblPersonen4.Filtered := False;
    DataModule2.tblPersonen4.Filter := filter4;
    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen6.Filter := filter6;
    DataModule2.tblPersonen7.Filtered := False;
    DataModule2.tblPersonen7.Filter := filter7;

    DataModule2.tblPersonen.IndexName := '';
    if originalNummer > 0 then
      DataModule2.tblPersonen.FindKey([originalNummer]);
    DataModule2.tblPersonen.IndexName := originalIndex;

    DataModule2.tblPersonen.Filtered := originalFiltered;
    DataModule2.tblPersonen4.Filtered := filtered4;
    DataModule2.tblPersonen6.Filtered := filtered6;
    DataModule2.tblPersonen7.Filtered := filtered7;
  end;
end;

initialization
  RegisterTest(TGrafikHostTests.Suite);
end.
