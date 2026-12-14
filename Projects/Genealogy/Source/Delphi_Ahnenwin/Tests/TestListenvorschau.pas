unit TestListenvorschau;

interface

implementation

uses SysUtils, DB, DBClient, TestFramework, AHNListenvorschauDienst;

type
  TListenvorschauTests = class(TTestCase)
  private
    FAblauf: string;
    FDaten: TClientDataSet;
    FBindungFehlschlaegt: Boolean;
    function DatenZurBindung: TDataSet;
    procedure Werkzeuge;
    procedure BerichtStandard;
    procedure VorschauStandard;
    procedure BerichtEinrichten(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure DatenOeffnen;
    procedure Vorbereiten;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestSchliessenBindenOeffnenInLegacyReihenfolge;
    procedure TestBindefehlerOeffnetDatenNicht;
  end;

procedure TListenvorschauTests.SetUp;
begin
  inherited SetUp;
  FAblauf := '';
  FBindungFehlschlaegt := False;
  FDaten := TClientDataSet.Create(nil);
end;

procedure TListenvorschauTests.TearDown;
begin
  FDaten.Free;
  inherited TearDown;
end;

function TListenvorschauTests.DatenZurBindung: TDataSet;
begin
  FAblauf := FAblauf + 'Schliessen;';
  Result := FDaten;
end;

procedure TListenvorschauTests.Werkzeuge;
begin
  FAblauf := FAblauf + 'Werkzeuge;';
end;

procedure TListenvorschauTests.BerichtStandard;
begin
  FAblauf := FAblauf + 'BerichtStandard;';
end;

procedure TListenvorschauTests.VorschauStandard;
begin
  FAblauf := FAblauf + 'VorschauStandard;';
end;

procedure TListenvorschauTests.BerichtEinrichten(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  Check(ADataSet = FDaten, 'Die vorhandene Datenquelle wird weitergereicht');
  CheckEquals('Personenliste', ATitel);
  CheckEquals('Auswahl', AUntertitel);
  FAblauf := FAblauf + 'Binden;';
  if FBindungFehlschlaegt then
    raise Exception.Create('Bindefehler');
end;

procedure TListenvorschauTests.DatenOeffnen;
begin
  FAblauf := FAblauf + 'Oeffnen;';
end;

procedure TListenvorschauTests.Vorbereiten;
begin
  ListenvorschauVorbereiten('Personenliste', 'Auswahl', DatenZurBindung,
    Werkzeuge, BerichtStandard, VorschauStandard, BerichtEinrichten,
    DatenOeffnen);
end;

procedure TListenvorschauTests.TestSchliessenBindenOeffnenInLegacyReihenfolge;
begin
  Vorbereiten;
  CheckEquals('Schliessen;Werkzeuge;BerichtStandard;VorschauStandard;Binden;Oeffnen;',
    FAblauf);
end;

procedure TListenvorschauTests.TestBindefehlerOeffnetDatenNicht;
begin
  FBindungFehlschlaegt := True;
  try
    Vorbereiten;
  except
    on E: Exception do
    begin
      CheckEquals('Bindefehler', E.Message);
      CheckEquals('Schliessen;Werkzeuge;BerichtStandard;VorschauStandard;Binden;',
        FAblauf);
      Exit;
    end;
  end;
  Fail('Der Dienst muss den Bindefehler weitergeben');
end;

initialization
  RegisterTest(TListenvorschauTests.Suite);
end.
