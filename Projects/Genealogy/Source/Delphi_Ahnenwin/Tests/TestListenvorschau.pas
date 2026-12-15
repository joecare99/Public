unit TestListenvorschau;

interface

implementation

uses SysUtils, DB, DBClient, Graphics, TestFramework, AHNListenvorschauDienst,
  AHNZentralerBericht, AHNFokoBericht, AHNFokoBearbeiten;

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
    procedure TestUebersichtsschriftUndBandhoehen;
    procedure TestFokoDruckBeschriftetBericht;
    procedure TestOFBBerichtskopfUndDatenbindung;
    procedure TestOFBDatenbindungMitFesterTextgroesse;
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

procedure TListenvorschauTests.TestUebersichtsschriftUndBandhoehen;
var
  Bericht: TForm15;
  Schrift: TFont;
begin
  Bericht := TForm15.Create(nil);
  try
    Schrift := TFont.Create;
    try
      Schrift.Name := 'Arial';
      Schrift.Size := 14;
      Schrift.Style := [fsBold, fsItalic];
      Bericht.qrbWert1.Height := 80;
      Bericht.SetzeUebersichtsschrift(Schrift);
      CheckEquals(6 + Round(Schrift.Size * Schrift.PixelsPerInch / 72),
        Bericht.qrbWert4.Height);
      CheckEquals(43, Bericht.qrbWert1.Height);
      CheckEquals(40, Bericht.qrbWert3.Top);
      CheckEquals(Schrift.Name, Bericht.qrmWert1.Font.Name);
      CheckEquals(Schrift.Size, Bericht.qrmWert1.Font.Size);
      CheckEquals(8, Bericht.qrlWert1.Font.Size);
      Check(Bericht.qrlWert1.Font.Style = []);
      CheckEquals(Schrift.Size, Bericht.qrlWert2.Font.Size);
      Check(Bericht.qrlWert2.Font.Style = []);
      Check(Bericht.qrsWert1.Font.Style = Schrift.Style);
      CheckEquals(Schrift.Size, Bericht.qrtWert1.Font.Size);
      CheckEquals(Schrift.Size, Bericht.qrtWert2.Font.Size);
      CheckEquals(Schrift.Size, Bericht.qrtWert3.Font.Size);
      CheckEquals(8, Bericht.QRSysData1.Font.Size);
      CheckEquals(8, Bericht.QRSysData2.Font.Size);
    finally
      Schrift.Free;
    end;
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestFokoDruckBeschriftetBericht;
var
  Bearbeiten: TForm21;
  AlterBericht: TForm23;
begin
  AlterBericht := Form23;
  Form23 := TForm23.Create(nil);
  try
    Bearbeiten := TForm21.Create(nil);
    try
      Bearbeiten.sbtDruckenClick(nil);
      CheckEquals('FOKO-Datei:', Form23.qrlWert1.Caption);
      CheckEquals('Name', Form23.qrlWert2.Caption);
      CheckEquals('FOKO-Datei', Form23.qrlWert3.Caption);
      CheckEquals('Bek.', Form23.qrlWert4.Caption);
      CheckEquals('Staat', Form23.qrlWert5.Caption);
      CheckEquals('PLZ', Form23.qrlWert6.Caption);
      CheckEquals('Ort', Form23.qrlWert7.Caption);
      CheckEquals('Terr.', Form23.qrlWert8.Caption);
      CheckEquals('MK', Form23.qrlWert9.Caption);
      CheckEquals('von', Form23.qrlWert10.Caption);
      CheckEquals('bis', Form23.qrlWert11.Caption);
    finally
      Bearbeiten.Free;
    end;
  finally
    Form23.Free;
    Form23 := AlterBericht;
  end;
end;

procedure TListenvorschauTests.TestOFBBerichtskopfUndDatenbindung;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  FDaten.FieldDefs.Add('nm', ftString, 40);
  FDaten.CreateDataSet;
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrmWert1.Visible := True;
    Bericht.qrmWert1.Enabled := True;
    Bericht.VersteckeOFBBerichtsmemo;
    Check(not Bericht.qrmWert1.Visible);
    Check(not Bericht.qrmWert1.Enabled);
    Bericht.BereiteOFBBerichtskopfVor('Familienbuch', '(OFB) Familienbuch');
    CheckEquals('Familienbuch', Bericht.qrlWert1.Caption);
    CheckEquals('(OFB) Familienbuch', Bericht.qrlWert3.Caption);
    CheckEquals(1, Bericht.qrpWert1.Page.Columns);
    Check(not Bericht.qrlWert2.Visible);
    Check(not Bericht.qrlWert2.Enabled);
    Check(not Bericht.qrsWert3.Visible);
    Check(not Bericht.qrsWert3.Enabled);
    CheckEquals(30, Bericht.qrbWert1.Height);
    Check(not Bericht.qrtWert4.Visible);
    Check(not Bericht.qrtWert12.Visible);

    Bericht.qrtWert2.AutoSize := True;
    Bericht.qrtWert2.AutoStretch := True;
    Bericht.BindeOFBBerichtsdaten(FDaten, otmKeinAutoStretch);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    CheckEquals('zeile', Bericht.qrtWert1.DataField);
    Check(Bericht.qrtWert2.DataSet = FDaten);
    CheckEquals('nm', Bericht.qrtWert2.DataField);
    Check(Bericht.qrtWert1.Visible and Bericht.qrtWert2.Visible);
    Check(Bericht.qrtWert1.Enabled and Bericht.qrtWert2.Enabled);
    CheckEquals(60, Bericht.qrtWert1.Left);
    CheckEquals(610, Bericht.qrtWert1.Width);
    CheckEquals(8, Bericht.qrtWert2.Left);
    CheckEquals(40, Bericht.qrtWert2.Width);
    Check(not Bericht.qrtWert2.AutoStretch);
    Check(Bericht.qrtWert2.AutoSize);
    CheckEquals(9, Bericht.qrtWert1.Font.Size);
    CheckEquals(9, Bericht.qrtWert2.Font.Size);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestOFBDatenbindungMitFesterTextgroesse;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  FDaten.FieldDefs.Add('nm', ftString, 40);
  FDaten.CreateDataSet;
  Bericht := TForm15.Create(nil);
  try
    Bericht.BereiteOFBBerichtskopfVor('Familienbuch', 'OFB');
    Bericht.qrtWert2.AutoSize := True;
    Bericht.qrtWert2.AutoStretch := True;
    Bericht.BindeOFBBerichtsdaten(FDaten, otmKeinAutoSize);
    CheckEquals('Familienbuch', Bericht.qrlWert1.Caption);
    CheckEquals('OFB', Bericht.qrlWert3.Caption);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    CheckEquals('zeile', Bericht.qrtWert1.DataField);
    Check(Bericht.qrtWert2.DataSet = FDaten);
    CheckEquals('nm', Bericht.qrtWert2.DataField);
    Check(not Bericht.qrtWert2.AutoSize);
    Check(Bericht.qrtWert2.AutoStretch);
  finally
    Bericht.Free;
  end;
end;

initialization
  RegisterTest(TListenvorschauTests.Suite);
end.
