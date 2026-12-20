unit TestWochentag;

{ Regressionstest fuer die Wochentags-Berechnung des Hauptformulars
  (sub_005D7C50). Der fachliche Kern wird vor der Auslagerung an
  AHNHelpers.WochentagName festgehalten: deutsches Datum "Tag.Monat.Jahr",
  StrToDate und die Abbildung DayOfWeek 1..7 auf 'So'..'Sa'; ein nicht
  lesbares Datum ergibt ''. Die sieben wrappers wt33..wt39 bleiben im Host
  und besitzen weiterhin Lesezugriff und Label-Sichtbarkeit.

  Das Datumsformat wird im Test ausdruecklich auf das deutsche Format
  gestellt, damit die Erwartungen unabhaengig von der Systemlocale gelten. }

interface

uses
  TestFramework, SysUtils, AHNHelpers, AHNWinModel;

type
  TWochentagTests = class(TTestCase)
  private
    FAlterShortDateFormat: string;
    FAlterDateSeparator: Char;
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
  end;

implementation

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
