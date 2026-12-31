unit TestFilterDaten;

interface

uses
  TestFramework, SysUtils, AHNFilterDaten, AHNDatenmodul;

type
  TFilterDatenTests = class(TTestCase)
  published
    procedure TestFeldlisteKommtAusDatenmodul;
    procedure TestUndOderPraezedenz;
    procedure TestUndNichtUndTextzone;
    procedure TestOrtFilter;
    procedure TestErsteVerknuepfungWirdIgnoriert;
  end;

implementation

procedure TFilterDatenTests.TestFeldlisteKommtAusDatenmodul;
var
  Info: TFilterFeldInfo;
begin
  Info := TDataModule2.FilterFeldInfo(ffName);
  CheckEquals('Name', Info.Anzeige);
  CheckEquals('a.name', Info.Feld);
  Check(not Info.Textzone);

  Info := TDataModule2.FilterFeldInfo(ffVerbind);
  CheckEquals('Verbindung', Info.Anzeige);
  CheckEquals('b.verbind', Info.Feld);
  Check(Info.Textzone);

  Info := TDataModule2.FilterFeldInfo(ffSchort);
  CheckEquals('Scheidungsort', Info.Anzeige);
  CheckEquals('b.schort', Info.Feld);
  Check(Info.Textzone);

  Info := TDataModule2.FilterFeldInfo(ffNummer);
  CheckEquals('Datensatz-Nr.', Info.Anzeige);
  CheckEquals('a.nummer', Info.Feld);
  Check(not Info.Textzone);

  Info := TDataModule2.FilterFeldInfo(ffPartnerName);
  CheckEquals('Partner-Name', Info.Anzeige);
  CheckEquals('', Info.Feld);
end;

procedure TFilterDatenTests.TestUndOderPraezedenz;
var
  Builder: TFilterBaumBuilder;
  SQL: string;
begin
  Builder := TFilterBaumBuilder.Create;
  try
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffName, foGleich, 'A'), 'and');
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffVornamen, foGleich, 'B'), 'and');
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffGebort, foEnthaelt, 'X'), 'or');
    SQL := TDataModule2.GlobaleSucheSQL(Builder.Baum);
    Check(Pos('where ((a.name="A" and a.vornamen="B") or ' +
      'a.gebort like "%X%")', SQL) > 0, SQL);
    Check(Pos('left outer join mrg b', SQL) > 0, SQL);
  finally
    Builder.Free;
  end;
end;

procedure TFilterDatenTests.TestUndNichtUndTextzone;
var
  Builder: TFilterBaumBuilder;
  SQL: string;
begin
  Builder := TFilterBaumBuilder.Create;
  try
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffVerbind, foGleich, 'Ehe'), 'and');
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffName, foGleich, 'X'),
      'and not');
    SQL := TDataModule2.GlobaleSucheSQL(Builder.Baum);
    Check(Pos('from awd a, mrg b', SQL) > 0, SQL);
    Check(Pos('where b.nummer=a.nummer and (b.verbind="Ehe" and ' +
      'not (a.name="X"))', SQL) > 0, SQL);
  finally
    Builder.Free;
  end;
end;

procedure TFilterDatenTests.TestOrtFilter;
var
  Builder: TFilterBaumBuilder;
  SQL: string;
begin
  Builder := TFilterBaumBuilder.Create;
  try
    Builder.StarteMit(TFilterKnoten.Oder(
      TFilterKnoten.Blatt(ffLebensort, foEnthaelt, 'Berlin'),
      TFilterKnoten.Blatt(ffGebort, foBeginntMit, 'Ber')));
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffName, foGleich, 'A'), 'and');
    SQL := TDataModule2.GlobaleSucheSQL(Builder.Baum);
    Check(Pos('where ((a.lebensort like "%Berlin%" or ' +
      'a.gebort like "Ber%") and a.name="A")', SQL) > 0, SQL);
    Check(Pos('left outer join mrg b', SQL) > 0, SQL);
  finally
    Builder.Free;
  end;
end;

procedure TFilterDatenTests.TestErsteVerknuepfungWirdIgnoriert;
var
  Builder: TFilterBaumBuilder;
  SQL: string;
begin
  Builder := TFilterBaumBuilder.Create;
  try
    Builder.Hinzufuegen(TFilterKnoten.Blatt(ffName, foGleich, 'A'),
      'and not');
    SQL := TDataModule2.GlobaleSucheSQL(Builder.Baum);
    Check(Pos('where a.name="A"', SQL) > 0, SQL);
    Check(Pos('not (', SQL) = 0, SQL);
  finally
    Builder.Free;
  end;
end;

initialization
  RegisterTest(TFilterDatenTests.Suite);
end.
