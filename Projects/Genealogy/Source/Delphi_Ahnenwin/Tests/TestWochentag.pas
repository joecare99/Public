unit TestWochentag;

{ Regressionstest fuer die Wochentags-Berechnung des Modells
  (sub_005D7C50). Der fachliche Kern wird vor der Auslagerung an
  AHNHelpers.WochentagName festgehalten: deutsches Datum "Tag.Monat.Jahr",
  StrToDate und die Abbildung DayOfWeek 1..7 auf 'So'..'Sa'; ein nicht
  lesbares Datum ergibt ''. Die Frames aktualisieren ihre eigenen Labels.

  Das Datumsformat wird im Test ausdruecklich auf das deutsche Format
  gestellt, damit die Erwartungen unabhaengig von der Systemlocale gelten. }

interface

uses
  TestFramework, SysUtils, AHNHelpers, AHNWinModel, AHNDatumsDaten,
  AHNPersonenDaten, AHNEheDaten, AHNDatumsAnzeigeVM;

type
  TWochentagTests = class(TTestCase)
  private
    FAlterShortDateFormat: string;
    FAlterDateSeparator: Char;
    FPersonenDatum: TAHNPersonenDatum;
    FEheDatum: TAHNEheDatum;
    FAlter: string;
    FAlterSpeicherungen: Integer;
    procedure LesePersonenDatum(ADatum: TAHNPersonenDatum;
      out ATeile: TAHNDatumsTeile);
    procedure LeseEheDatum(ADatum: TAHNEheDatum;
      out ATeile: TAHNDatumsTeile);
    procedure SpeichereAlter(ABerechnen: TPersonenalterBerechnen);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLeeresDatum;
    procedure TestModelMontag;
    procedure TestUngueltigerMonat;
    procedure TestUngueltigerTag;
    procedure TestMontag;
    procedure TestDienstagBisSonntag;
    procedure TestSamstagJahrtausendwende;
    procedure TestFreitagVorJahrtausendwende;
    procedure TestSchaltjahr;
    procedure TestDatumsAnzeigeVerwendetDieAngeforderteDatenart;
    procedure TestAltersanzeigeBeauftragtDieBerechnung;
  end;

implementation

procedure TWochentagTests.LesePersonenDatum(ADatum: TAHNPersonenDatum;
  out ATeile: TAHNDatumsTeile);
begin
  FPersonenDatum := ADatum;
  ATeile.Tag := '01';
  ATeile.Monat := '01';
  ATeile.Jahr := '2001';
end;

procedure TWochentagTests.LeseEheDatum(ADatum: TAHNEheDatum;
  out ATeile: TAHNDatumsTeile);
begin
  FEheDatum := ADatum;
  ATeile.Tag := '31';
  ATeile.Monat := '02';
  ATeile.Jahr := '2001';
end;

procedure TWochentagTests.TestDatumsAnzeigeVerwendetDieAngeforderteDatenart;
var
  Anzeige: TDatumsAnzeigeViewModel;
begin
  Anzeige := TDatumsAnzeigeViewModel.Create(LesePersonenDatum, LeseEheDatum, nil);
  try
    CheckEquals('Mo', Anzeige.PersonenWochentag(apdBeerdigung));
    Check(FPersonenDatum = apdBeerdigung);
    CheckEquals('', Anzeige.EheWochentag(aedTrennung));
    Check(FEheDatum = aedTrennung);
  finally
    Anzeige.Free;
  end;
end;

procedure TWochentagTests.SpeichereAlter(ABerechnen: TPersonenalterBerechnen);
var
  Daten: TPersonenAltersdaten;
begin
  Inc(FAlterSpeicherungen);
  Daten.Geburt.Tag := '21';
  Daten.Geburt.Monat := '01';
  Daten.Geburt.Jahr := '1971';
  Daten.Tod.Tag := '03';
  Daten.Tod.Monat := '03';
  Daten.Tod.Jahr := '2069';
  FAlter := ABerechnen(Daten);
end;

procedure TWochentagTests.TestAltersanzeigeBeauftragtDieBerechnung;
var
  Anzeige: TDatumsAnzeigeViewModel;
begin
  Anzeige := TDatumsAnzeigeViewModel.Create(LesePersonenDatum, LeseEheDatum,
    SpeichereAlter);
  try
    Anzeige.PersonenalterFeldVerlassen(nil);
    CheckEquals('13 T1 M 98 J ', FAlter);
    CheckEquals(1, FAlterSpeicherungen);
    Anzeige.AktualisierePersonenalter;
    CheckEquals(2, FAlterSpeicherungen);
  finally
    Anzeige.Free;
  end;
end;

procedure TWochentagTests.SetUp;
begin
  inherited SetUp;
  FAlterShortDateFormat := ShortDateFormat;
  FAlterDateSeparator := DateSeparator;
  ShortDateFormat := 'dd.mm.yyyy';
  DateSeparator := '.';
end;

procedure TWochentagTests.TearDown;
begin
  ShortDateFormat := FAlterShortDateFormat;
  DateSeparator := FAlterDateSeparator;
  inherited TearDown;
end;

procedure TWochentagTests.TestLeeresDatum;
begin
  CheckEquals('', AHNHelpers.WochentagName(''));
end;

procedure TWochentagTests.TestModelMontag;
begin
  CheckEquals('Mo', TAHNWinModel.WochentagName('01.01.2001'));
end;

procedure TWochentagTests.TestUngueltigerMonat;
begin
  CheckEquals('', AHNHelpers.WochentagName('01.13.2000'));
end;

procedure TWochentagTests.TestUngueltigerTag;
begin
  CheckEquals('', AHNHelpers.WochentagName('31.02.2000'));
end;

procedure TWochentagTests.TestMontag;
begin
  { 01.01.2001 war ein Montag. }
  CheckEquals('Mo', AHNHelpers.WochentagName('01.01.2001'));
end;

procedure TWochentagTests.TestDienstagBisSonntag;
begin
  { Dieselbe Woche wie der Montag: die fortlaufenden Tage 02..07.01.2001. }
  CheckEquals('Di', AHNHelpers.WochentagName('02.01.2001'));
  CheckEquals('Mi', AHNHelpers.WochentagName('03.01.2001'));
  CheckEquals('Do', AHNHelpers.WochentagName('04.01.2001'));
  CheckEquals('Fr', AHNHelpers.WochentagName('05.01.2001'));
  CheckEquals('Sa', AHNHelpers.WochentagName('06.01.2001'));
  CheckEquals('So', AHNHelpers.WochentagName('07.01.2001'));
end;

procedure TWochentagTests.TestSamstagJahrtausendwende;
begin
  CheckEquals('Sa', AHNHelpers.WochentagName('01.01.2000'));
end;

procedure TWochentagTests.TestFreitagVorJahrtausendwende;
begin
  CheckEquals('Fr', AHNHelpers.WochentagName('31.12.1999'));
end;

procedure TWochentagTests.TestSchaltjahr;
begin
  { 29.02.2000: Schaltjahr und zugleich ein Dienstag. }
  CheckEquals('Di', AHNHelpers.WochentagName('29.02.2000'));
end;

initialization
  RegisterTest(TWochentagTests.Suite);
end.
