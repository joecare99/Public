unit TestListenvorschau;

interface

implementation

uses SysUtils, Classes, DB, DBClient, Graphics, TestFramework, AHNListenvorschauDienst,
  AHNZentralerBericht, AHNDruckvorschau, AHNFokoBericht, AHNFokoBearbeiten,
  AHNFamilienblattParameter, AHNGlobals;

type
  TListenvorschauTests = class(TTestCase)
  private
    FAblauf: string;
    FDaten: TClientDataSet;
    FBindungFehlschlaegt: Boolean;
    FAusgabeVorEnde: Boolean;
    FAusgabeAenderungen: Integer;
    function DatenZurBindung: TDataSet;
    procedure Werkzeuge;
    procedure BerichtStandard;
    procedure VorschauStandard;
    procedure BerichtEinrichten(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure DatenOeffnen;
    procedure Vorbereiten;
    procedure FehlerBeiZweiterZeile(Sender: TDataSet);
    procedure BeobachteTextausgabe(Sender: TObject);
    procedure FehlerBeiZweiterTextausgabe(Sender: TObject);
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
    procedure TestRegisterdatenbindungVorDatenoeffnung;
    procedure TestRegisterlayoutVarianten;
    procedure TestNachfahrenlistenMemoVorDatenzugriff;
    procedure TestNachfahrenlistenLayoutUndUntertitel;
    procedure TestVorfahrenlistenLayoutUndUntertitel;
    procedure TestListenschriftUndWerkzeuge;
    procedure TestFamilienblattVorschauwerkzeuge;
    procedure TestVorfahrenlistenVorschauwerkzeuge;
    procedure TestVorfahrenlisteVorschauMitTitelUndMehrerenSeiten;
    procedure TestMehrfacheintraegeBericht;
    procedure TestTinyTafelBericht;
    procedure TestTinyTafelVorschauwerkzeuge;
    procedure TestFamilienblattTextmemoVorDatenzugriff;
    procedure TestFamilienblattTextzeilen;
    procedure TestFamilienblattTextzeilenLesefehler;
    procedure TestFamilienblattTextzeilenAusgabefehler;
    procedure TestFamilienblattAusgabeNachEinlesen;
    procedure TestFamilienblattTextbericht;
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

procedure TListenvorschauTests.TestRegisterdatenbindungVorDatenoeffnung;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('no', ftString, 120);
  FDaten.FieldDefs.Add('zus', ftMemo);
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrbWert1.Height := 91;
    Bericht.qrlWert3.Caption := 'Vorher';
    Bericht.BindeRegisterdaten(FDaten);
    Check(not FDaten.Active);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    Check(Bericht.qrtWert2.DataSet = FDaten);
    CheckEquals('zus', Bericht.qrtWert1.DataField);
    CheckEquals('no', Bericht.qrtWert2.DataField);
    CheckEquals(91, Bericht.qrbWert1.Height);
    CheckEquals('Vorher', Bericht.qrlWert3.Caption);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestRegisterlayoutVarianten;
var
  Bericht: TForm15;
begin
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrlWert1.Caption := 'Unveraenderter Titel';
    Bericht.qrtWert1.AutoStretch := True;
    Bericht.qrtWert2.AutoStretch := False;
    Bericht.qrtWert1.Visible := False;
    Bericht.qrtWert2.Visible := False;
    Bericht.RichteRegisterberichtEin(rbaNamen, 'Vorfahren von');
    CheckEquals('Unveraenderter Titel', Bericht.qrlWert1.Caption);
    CheckEquals('Namens-Register', Bericht.qrlWert3.Caption);
    CheckEquals(37, Bericht.qrbWert1.Height);
    CheckEquals(14, Bericht.qrbWert3.Height);
    CheckEquals(18, Bericht.qrbWert4.Height);
    Check(Bericht.qrsWert1.Visible);
    Check(Bericht.qrsWert3.Visible);
    Check(Bericht.qrlWert2.Visible);
    CheckEquals(9, Bericht.qrtWert1.Font.Size);
    CheckEquals(9, Bericht.qrtWert2.Font.Size);
    Check(not Bericht.qrtWert1.AutoStretch);
    Check(Bericht.qrtWert2.AutoStretch);
    Check(Bericht.qrtWert1.Visible and Bericht.qrtWert2.Visible);
    CheckEquals(235, Bericht.qrtWert1.Left);
    CheckEquals(46, Bericht.qrtWert1.Width);
    CheckEquals(1, Bericht.qrtWert2.Left);
    CheckEquals(230, Bericht.qrtWert2.Width);
    CheckEquals(2, Bericht.qrpWert1.Page.Columns);

    Bericht.RichteRegisterberichtEin(rbaOrte, 'Sonstige');
    CheckEquals('Orts-Register', Bericht.qrlWert3.Caption);
    CheckEquals(30, Bericht.qrbWert1.Height);
    Check(not Bericht.qrsWert3.Visible);
    Check(not Bericht.qrlWert2.Visible);
    CheckEquals(155, Bericht.qrtWert1.Left);
    CheckEquals(150, Bericht.qrtWert1.Width);
    CheckEquals(1, Bericht.qrtWert2.Left);
    CheckEquals(150, Bericht.qrtWert2.Width);

    Bericht.RichteRegisterberichtEin(rbaNamen, 'VORFAHREN VON');
    CheckEquals(30, Bericht.qrbWert1.Height);
    Check(not Bericht.qrlWert2.Visible);
    Bericht.RichteRegisterberichtEin(rbaOrte, 'Nachfahren von');
    CheckEquals(37, Bericht.qrbWert1.Height);
    Check(Bericht.qrsWert3.Visible);
    Check(Bericht.qrlWert2.Visible);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestNachfahrenlistenMemoVorDatenzugriff;
var
  Bericht: TForm15;
begin
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrmWert1.Enabled := False;
    Bericht.qrmWert1.Visible := False;
    Bericht.qrmWert1.Lines.Add('Alter Inhalt');
    Bericht.qrbWert1.Height := 91;
    Bericht.BereiteNachfahrenlistenMemoVor(220, 11);
    Check(Bericht.qrmWert1.Enabled);
    Check(not Bericht.qrmWert1.Visible);
    CheckEquals(5, Bericht.qrmWert1.Left);
    CheckEquals(220, Bericht.qrmWert1.Width);
    CheckEquals(11, Bericht.qrmWert1.Font.Size);
    CheckEquals(0, Bericht.qrmWert1.Lines.Count);
    CheckEquals(91, Bericht.qrbWert1.Height);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestNachfahrenlistenLayoutUndUntertitel;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  FDaten.FieldDefs.Add('nm', ftString, 40);
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrmWert1.Lines.Add('Zwischeninhalt');
    Bericht.qrpWert1.Page.Columns := 3;
    Bericht.qrlWert2.Caption := 'Vorher';
    Bericht.qrlWert2.Visible := False;
    Bericht.qrlWert2.Enabled := False;
    Bericht.qrsWert1.Enabled := False;
    Bericht.qrsWert3.Enabled := False;
    Bericht.qrsWert3.Visible := False;
    Bericht.qrtWert1.Alignment := taRightJustify;
    Bericht.qrtWert2.Alignment := taRightJustify;
    Bericht.qrtWert1.Enabled := False;
    Bericht.qrtWert2.Enabled := False;
    Bericht.RichteNachfahrenlisteEin(FDaten, 'Nachfahren', 'Titel', '   ');
    Check(not FDaten.Active);
    Check(Bericht.qrpWert1.DataSet = nil);
    CheckEquals(3, Bericht.qrpWert1.Page.Columns);
    CheckEquals(55, Bericht.qrbWert1.Height);
    CheckEquals(20, Bericht.qrbWert3.Height);
    CheckEquals(24, Bericht.qrbWert4.Height);
    Check(Bericht.qrsWert1.Enabled and Bericht.qrsWert3.Enabled);
    Check(Bericht.qrsWert3.Visible);
    Check(Bericht.qrlWert2.Enabled and Bericht.qrlWert2.Visible);
    CheckEquals('Nachfahren', Bericht.qrlWert3.Caption);
    CheckEquals('Titel', Bericht.qrlWert1.Caption);
    CheckEquals('Vorher', Bericht.qrlWert2.Caption);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    Check(Bericht.qrtWert2.DataSet = FDaten);
    CheckEquals('zeile', Bericht.qrtWert1.DataField);
    CheckEquals('nm', Bericht.qrtWert2.DataField);
    CheckEquals(10, Bericht.qrtWert1.Font.Size);
    CheckEquals(10, Bericht.qrtWert2.Font.Size);
    Check(Bericht.qrtWert1.Alignment = taLeftJustify);
    Check(Bericht.qrtWert2.Alignment = taLeftJustify);
    Check(Bericht.qrtWert1.Enabled and Bericht.qrtWert2.Enabled);
    CheckEquals(65, Bericht.qrtWert1.Left);
    CheckEquals(640, Bericht.qrtWert1.Width);
    CheckEquals(10, Bericht.qrtWert2.Left);
    CheckEquals(50, Bericht.qrtWert2.Width);
    CheckEquals(0, Bericht.qrmWert1.Lines.Count);

    Bericht.RichteNachfahrenlisteEin(FDaten, 'Nachfahren', 'Titel', '  Inhalt  ');
    CheckEquals('  Inhalt  ', Bericht.qrlWert2.Caption);
    Bericht.RichteNachfahrenlisteEin(FDaten, 'Nachfahren', 'Titel', '');
    CheckEquals('  Inhalt  ', Bericht.qrlWert2.Caption);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestVorfahrenlistenLayoutUndUntertitel;
var
  Bericht: TForm15;
begin
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrpWert1.DataSet := FDaten;
    Bericht.qrtWert1.DataSet := FDaten;
    Bericht.qrpWert1.Page.Columns := 3;
    Bericht.qrmWert1.Lines.Add('Bereits gefuellter Text');
    Bericht.qrbWert3.Height := 91;
    Bericht.qrlWert2.Caption := 'Vorher';
    Bericht.qrlWert2.Visible := False;
    Bericht.qrlWert2.Enabled := False;
    Bericht.qrlWert2.AutoStretch := False;
    Bericht.qrtWert1.Visible := False;
    Bericht.qrtWert1.AutoStretch := False;
    Bericht.qrtWert2.Visible := False;
    Bericht.qrtWert2.Enabled := False;
    Bericht.qrtWert2.AutoStretch := False;

    Bericht.RichteVorfahrenlisteEin('Zwischentitel', 'Titel', '');
    CheckEquals(55, Bericht.qrlWert1.Height);
    CheckEquals(20, Bericht.qrlWert3.Height);
    CheckEquals(24, Bericht.qrbWert1.Height);
    Check(Bericht.qrtWert1.AutoStretch and Bericht.qrtWert2.AutoStretch);
    Check(Bericht.qrlWert2.Visible and Bericht.qrlWert2.AutoStretch);
    Check(Bericht.qrtWert2.Visible);
    CheckEquals('Zwischentitel', Bericht.qrlWert3.Caption);
    CheckEquals('Titel', Bericht.qrlWert1.Caption);
    CheckEquals('Vorher', Bericht.qrlWert2.Caption);
    Check(not Bericht.qrlWert2.Enabled and not Bericht.qrtWert2.Enabled);
    Check(not Bericht.qrtWert1.Visible);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    Check(not FDaten.Active);
    CheckEquals(3, Bericht.qrpWert1.Page.Columns);
    CheckEquals(91, Bericht.qrbWert3.Height);
    CheckEquals(1, Bericht.qrmWert1.Lines.Count);
    CheckEquals('Bereits gefuellter Text', Bericht.qrmWert1.Lines[0]);

    Bericht.RichteVorfahrenlisteEin('Neue Auswahl', 'Neuer Titel', '   ');
    CheckEquals('Neue Auswahl', Bericht.qrlWert3.Caption);
    CheckEquals('Neuer Titel', Bericht.qrlWert1.Caption);
    CheckEquals('Vorher', Bericht.qrlWert2.Caption);
    Bericht.RichteVorfahrenlisteEin('Auswahl', 'Titel', '  Inhalt  ');
    CheckEquals('  Inhalt  ', Bericht.qrlWert2.Caption);
    Bericht.RichteVorfahrenlisteEin('Auswahl', 'Titel', '');
    CheckEquals('  Inhalt  ', Bericht.qrlWert2.Caption);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestListenschriftUndWerkzeuge;
var
  Vorschau: TForm16;
begin
  Vorschau := TForm16.Create(nil);
  try
    Vorschau.lblSchriftart.Visible := False;
    Vorschau.btnA.Visible := False;
    Vorschau.sbtWert3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.btnA3.Visible := False;
    Vorschau.btnA.Enabled := False;
    Vorschau.sbtWert3.Enabled := False;
    Vorschau.sbtWert6.Enabled := True;
    Vorschau.ZeigeListenschriftUndWerkzeuge;
    Check(Vorschau.lblSchriftart.Visible);
    Check(Vorschau.btnA.Visible);
    Check(Vorschau.sbtWert3.Visible);
    Check(not Vorschau.sbtWert6.Visible);
    Check(not Vorschau.btnA3.Visible);
    Check(not Vorschau.btnA.Enabled);
    Check(not Vorschau.sbtWert3.Enabled);
    Check(Vorschau.sbtWert6.Enabled);

    Vorschau.btnA3.Visible := True;
    Vorschau.ZeigeListenschriftUndWerkzeuge;
    Check(Vorschau.lblSchriftart.Visible and Vorschau.btnA.Visible);
    Check(Vorschau.sbtWert3.Visible and not Vorschau.sbtWert6.Visible);
    Check(Vorschau.btnA3.Visible);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattVorschauwerkzeuge;
var
  Vorschau: TForm16;
  Bericht, alterBericht: TForm15;
  alteSeitenzahl: Integer;
begin
  Vorschau := nil;
  Bericht := nil;
  alterBericht := Form15;
  alteSeitenzahl := gSeitenZahl;
  try
    Bericht := TForm15.Create(nil);
    Form15 := Bericht;
    Bericht.qrmWert1.Lines.Add('Synthetische Familienblattzeile');
    Vorschau := TForm16.Create(nil);
    Vorschau.lblSchriftart.Visible := False;
    Vorschau.btnA.Visible := False;
    Vorschau.btnA3.Visible := False;
    Vorschau.sbtWert3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.lblSchriftart.Enabled := False;
    Vorschau.btnA.Enabled := False;
    Vorschau.btnA3.Enabled := False;
    Vorschau.sbtWert3.Enabled := False;
    Vorschau.sbtWert6.Enabled := True;
    Vorschau.sbtWert1.Visible := False;
    Vorschau.sbtWert1.Enabled := False;

    Vorschau.BereiteFamilienblattVorschauVor;
    Check(Vorschau.lblSchriftart.Visible);
    Check(Vorschau.btnA.Visible);
    Check(Vorschau.btnA3.Visible);
    Check(Vorschau.sbtWert3.Visible);
    Check(not Vorschau.sbtWert6.Visible);
    Check(not Vorschau.lblSchriftart.Enabled);
    Check(not Vorschau.btnA.Enabled);
    Check(not Vorschau.btnA3.Enabled);
    Check(not Vorschau.sbtWert3.Enabled);
    Check(Vorschau.sbtWert6.Enabled);
    Check(not Vorschau.sbtWert1.Visible);
    Check(not Vorschau.sbtWert1.Enabled);

    Vorschau.btnA3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.BereiteFamilienblattVorschauVor;
    Check(Vorschau.btnA3.Visible);
    Check(not Vorschau.sbtWert6.Visible);
    Check(not Vorschau.btnA3.Enabled);
    Check(Vorschau.sbtWert6.Enabled);
  finally
    Vorschau.Free;
    Bericht.Free;
    Form15 := alterBericht;
    gSeitenZahl := alteSeitenzahl;
  end;
end;

procedure TListenvorschauTests.TestVorfahrenlistenVorschauwerkzeuge;
var
  Vorschau: TForm16;
begin
  Vorschau := TForm16.Create(nil);
  try
    Vorschau.btnA3.Visible := False;
    Vorschau.btnA.Visible := False;
    Vorschau.btnWert2.Visible := False;
    Vorschau.btnWert1.Visible := True;
    Vorschau.btnA3.Enabled := False;
    Vorschau.btnA.Enabled := False;
    Vorschau.btnWert2.Enabled := False;
    Vorschau.btnWert1.Enabled := False;
    Vorschau.lblSchriftart.Visible := False;
    Vorschau.sbtWert3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.lblWert2.Caption := 'Vorher';

    Vorschau.BereiteVorfahrenlistenVorschauVor;
    Check(Vorschau.btnA3.Visible and Vorschau.btnA.Visible);
    Check(Vorschau.btnWert2.Visible and not Vorschau.btnWert1.Visible);
    Check(not Vorschau.btnA3.Enabled and not Vorschau.btnA.Enabled);
    Check(not Vorschau.btnWert2.Enabled and not Vorschau.btnWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.sbtWert3.Visible and Vorschau.sbtWert6.Visible);
    CheckEquals('Vorher', Vorschau.lblWert2.Caption);

    Vorschau.btnA3.Visible := False;
    Vorschau.btnWert2.Visible := False;
    Vorschau.btnWert1.Visible := True;
    Vorschau.BereiteVorfahrenlistenVorschauVor;
    Check(Vorschau.btnA3.Visible and Vorschau.btnA.Visible);
    Check(Vorschau.btnWert2.Visible and not Vorschau.btnWert1.Visible);
    Check(not Vorschau.btnWert2.Enabled and not Vorschau.btnWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Visible);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestVorfahrenlisteVorschauMitTitelUndMehrerenSeiten;
var
  Bericht: TForm15;
  Vorschau: TForm16;
  Zeilen: TStringList;
  alteBericht: TForm15;
  i: Integer;
begin
  alteBericht := Form15;
  Bericht := TForm15.Create(nil);
  Vorschau := TForm16.Create(nil);
  Zeilen := TStringList.Create;
  try
    Form15 := Bericht;
    Bericht.qrpWert1.Page.Columns := 3;
    for i := 1 to 100 do
      Zeilen.Add('Person ' + IntToStr(i) + ' * 01.01.1800 Beispielort');

    Vorschau.BereiteListenVorschauVor('Vorfahren von',
      Zeilen, 'Beispielperson (1800-1870)', 1);
    Zeilen[0] := 'geaenderte Quelle';

    Check(Vorschau.FamilienblattVorschauAktiv);
    Check(Vorschau.FamilienblattSeitenzahl > 1);
    CheckEquals('Vorfahren von', Vorschau.ListenTitel);
    CheckEquals('Beispielperson (1800-1870)', Vorschau.ListenUntertitel);
    CheckEquals(1, Vorschau.ListenSpalten);
    CheckEquals(100, Vorschau.ListenZeilen.Count);
    CheckEquals('Person 1 * 01.01.1800 Beispielort',
      Vorschau.ListenZeilen[0]);
  finally
    Zeilen.Free;
    Vorschau.Free;
    Bericht.Free;
    Form15 := alteBericht;
  end;
end;

procedure TListenvorschauTests.TestMehrfacheintraegeBericht;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrmWert1.Lines.Add('Alter Inhalt');
    Bericht.qrpWert1.Page.Columns := 3;
    Bericht.qrtWert1.Font.Name := 'Courier New';
    Bericht.qrtWert2.Font.Name := 'Courier New';
    Bericht.qrtWert1.Font.Size := 15;
    Bericht.qrtWert2.Font.Size := 13;
    Bericht.qrtWert2.DataSet := FDaten;
    Bericht.RichteMehrfacheintraegeBerichtEin(FDaten, 'Mehrfacheintraege',
      '(Name, Vorname, Beruf gleich.)');
    Check(not FDaten.Active);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    CheckEquals('zeile', Bericht.qrtWert1.DataField);
    Check(Bericht.qrtWert2.DataSet = nil);
    CheckEquals(0, Bericht.qrmWert1.Lines.Count);
    CheckEquals(1, Bericht.qrpWert1.Page.Columns);
    CheckEquals('Mehrfacheintraege', Bericht.qrlWert1.Caption);
    CheckEquals('Mehrfacheintraege', Bericht.qrlWert3.Caption);
    CheckEquals('(Name, Vorname, Beruf gleich.)', Bericht.qrlWert2.Caption);
    CheckEquals('Arial', Bericht.qrtWert1.Font.Name);
    CheckEquals('Arial', Bericht.qrtWert2.Font.Name);
    CheckEquals(10, Bericht.qrtWert1.Font.Size);
    CheckEquals(13, Bericht.qrtWert2.Font.Size);
    CheckEquals(10, Bericht.qrtWert1.Left);
    CheckEquals(258, Bericht.qrtWert1.Width);
    CheckEquals(0, Bericht.qrtWert2.Left);
    CheckEquals(0, Bericht.qrtWert2.Width);

    Bericht.RichteMehrfacheintraegeBerichtEin(FDaten, 'Neuer Titel', '');
    CheckEquals('', Bericht.qrlWert2.Caption);
    CheckEquals('Neuer Titel', Bericht.qrlWert1.Caption);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestTinyTafelBericht;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrmWert1.Lines.Add('Alter Inhalt');
    Bericht.qrpWert1.Page.Columns := 3;
    Bericht.qrsWert3.Visible := True;
    Bericht.qrlWert2.Caption := 'Vorher';
    Bericht.qrtWert1.Enabled := False;
    Bericht.qrtWert1.Font.Size := 15;
    Bericht.qrtWert2.Font.Size := 13;
    Bericht.qrtWert2.DataSet := FDaten;
    Bericht.qrtWert2.DataField := 'beibehalten';

    Bericht.BereiteTinyTafelBerichtVor(FDaten, 'Titel', '');
    Check(not FDaten.Active);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    CheckEquals('zeile', Bericht.qrtWert1.DataField);
    Check(Bericht.qrtWert2.DataSet = nil);
    CheckEquals('beibehalten', Bericht.qrtWert2.DataField);
    CheckEquals(0, Bericht.qrmWert1.Lines.Count);
    CheckEquals(10, Bericht.qrtWert1.Font.Size);
    CheckEquals(13, Bericht.qrtWert2.Font.Size);
    CheckEquals(10, Bericht.qrtWert1.Left);
    CheckEquals(258, Bericht.qrtWert1.Width);
    Check(Bericht.qrtWert1.Enabled);
    CheckEquals(0, Bericht.qrtWert2.Left);
    CheckEquals(0, Bericht.qrtWert2.Width);
    CheckEquals('Titel', Bericht.qrlWert1.Caption);
    CheckEquals('Tiny-Tafel', Bericht.qrlWert3.Caption);
    CheckEquals('Vorher', Bericht.qrlWert2.Caption);
    CheckEquals(20, Bericht.qrbWert1.Height);
    CheckEquals(3, Bericht.qrpWert1.Page.Columns);
    Check(Bericht.qrsWert3.Visible);

    Bericht.BereiteTinyTafelBerichtVor(FDaten, 'Neuer Titel', '   ');
    CheckEquals('Neuer Titel', Bericht.qrlWert1.Caption);
    CheckEquals('   ', Bericht.qrlWert2.Caption);
    Bericht.BereiteTinyTafelBerichtVor(FDaten, 'Titel', 'Auswahl');
    CheckEquals('Auswahl', Bericht.qrlWert2.Caption);
    Bericht.BereiteTinyTafelBerichtVor(FDaten, 'Titel', '');
    CheckEquals('Auswahl', Bericht.qrlWert2.Caption);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.TestTinyTafelVorschauwerkzeuge;
var
  Vorschau: TForm16;
begin
  Vorschau := TForm16.Create(nil);
  try
    Vorschau.btnA.Visible := True;
    Vorschau.sbtWert1.Visible := True;
    Vorschau.lblSchriftart.Visible := True;
    Vorschau.btnA.Enabled := False;
    Vorschau.sbtWert1.Enabled := False;
    Vorschau.lblSchriftart.Enabled := False;
    Vorschau.btnA3.Visible := False;
    Vorschau.sbtWert3.Visible := True;
    Vorschau.lblWert2.Caption := 'Vorher';

    Vorschau.VerbergeTinyTafelVorschauwerkzeuge;
    Check(not Vorschau.btnA.Visible);
    Check(not Vorschau.sbtWert1.Visible);
    Check(not Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.btnA.Enabled and not Vorschau.sbtWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Enabled);
    Check(not Vorschau.btnA3.Visible and Vorschau.sbtWert3.Visible);
    CheckEquals('Vorher', Vorschau.lblWert2.Caption);

    Vorschau.ZeigeTinyTafelVorschauwerkzeuge;
    Check(Vorschau.btnA.Visible and Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.sbtWert1.Visible);
    Check(not Vorschau.btnA.Enabled and not Vorschau.sbtWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Enabled);
    Check(not Vorschau.btnA3.Visible and Vorschau.sbtWert3.Visible);

    Vorschau.sbtWert1.Visible := True;
    Vorschau.VerbergeTinyTafelVorschauwerkzeuge;
    Vorschau.ZeigeTinyTafelVorschauwerkzeuge;
    Check(Vorschau.btnA.Visible and Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.sbtWert1.Visible);
    CheckEquals('Vorher', Vorschau.lblWert2.Caption);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattTextmemoVorDatenzugriff;
var
  Bericht: TForm15;
begin
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrmWert1.Enabled := False;
    Bericht.qrmWert1.Visible := False;
    Bericht.qrmWert1.Lines.Add('Alter Inhalt');
    Bericht.qrbWert1.Height := 91;
    Bericht.qrpWert1.Page.Columns := 3;
    Bericht.qrpWert1.DataSet := FDaten;

    Bericht.BereiteFamilienblattTextmemoVor(220, 11);
    Check(Bericht.qrmWert1.Visible);
    Check(not Bericht.qrmWert1.Enabled);
    CheckEquals(5, Bericht.qrmWert1.Left);
    CheckEquals(220, Bericht.qrmWert1.Width);
    CheckEquals(11, Bericht.qrmWert1.Font.Size);
    CheckEquals(0, Bericht.qrmWert1.Lines.Count);
    CheckEquals(91, Bericht.qrbWert1.Height);
    CheckEquals(3, Bericht.qrpWert1.Page.Columns);
    Check(Bericht.qrpWert1.DataSet = FDaten);
    Check(not FDaten.Active);

    Bericht.qrmWert1.Lines.Add('Zwischeninhalt');
    Bericht.BereiteFamilienblattTextmemoVor(300, 14);
    CheckEquals(300, Bericht.qrmWert1.Width);
    CheckEquals(14, Bericht.qrmWert1.Font.Size);
    CheckEquals(0, Bericht.qrmWert1.Lines.Count);
    Check(not Bericht.qrmWert1.Enabled);
  finally
    Bericht.Free;
  end;
end;

procedure TListenvorschauTests.FehlerBeiZweiterZeile(Sender: TDataSet);
begin
  if Sender.RecNo = 2 then
    raise Exception.Create('Lesefehler');
end;

procedure TListenvorschauTests.BeobachteTextausgabe(Sender: TObject);
begin
  Inc(FAusgabeAenderungen);
  if not FDaten.EOF then
    FAusgabeVorEnde := True;
end;

procedure TListenvorschauTests.FehlerBeiZweiterTextausgabe(Sender: TObject);
begin
  Inc(FAusgabeAenderungen);
  if FAusgabeAenderungen = 2 then
    raise Exception.Create('Ausgabefehler');
end;

procedure TListenvorschauTests.TestFamilienblattTextzeilen;
var
  Parameter: TForm17;
  Bericht: TForm15;
  Feld: TField;
begin
  FDaten.FieldDefs.Add('zeile', ftMemo);
  FDaten.CreateDataSet;
  Feld := FDaten.FieldByName('zeile');
  Parameter := TForm17.Create(nil);
  try
    Bericht := TForm15.Create(nil);
    try
      Bericht.qrmWert1.Lines.Add('Vorhanden');
      Parameter.UebertrageFamilienblattTextzeilen(FDaten, Feld, Bericht);
      Check(FDaten.EOF);
      CheckEquals(1, Bericht.qrmWert1.Lines.Count);

      FDaten.Append;
      Feld.AsString := '  Alpha  ';
      FDaten.Post;
      FDaten.Append;
      Feld.Clear;
      FDaten.Post;
      FDaten.Append;
      Feld.AsString := 'Eins' + #13#10 + 'Zwei';
      FDaten.Post;
      FDaten.Last;
      Parameter.UebertrageFamilienblattTextzeilen(FDaten, Feld, Bericht);
      Check(FDaten.EOF);
      CheckEquals(4, Bericht.qrmWert1.Lines.Count);
      CheckEquals('Vorhanden', Bericht.qrmWert1.Lines[0]);
      CheckEquals('  Alpha  ', Bericht.qrmWert1.Lines[1]);
      CheckEquals('', Bericht.qrmWert1.Lines[2]);
      CheckEquals('Eins' + #13#10 + 'Zwei', Bericht.qrmWert1.Lines[3]);
    finally
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattTextzeilenLesefehler;
var
  Parameter: TForm17;
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 40);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Erste']);
  FDaten.AppendRecord(['Zweite']);
  FDaten.First;
  Parameter := TForm17.Create(nil);
  try
    Bericht := TForm15.Create(nil);
    try
      Bericht.qrmWert1.Lines.Add('Vorhanden');
      FDaten.AfterScroll := FehlerBeiZweiterZeile;
      try
        Parameter.UebertrageFamilienblattTextzeilen(FDaten,
          FDaten.FieldByName('zeile'), Bericht);
        Fail('Der Lesefehler muss weitergegeben werden');
      except
        on E: Exception do
          CheckEquals('Lesefehler', E.Message);
      end;
      CheckEquals(2, FDaten.RecNo);
      CheckEquals(2, Bericht.qrmWert1.Lines.Count);
      CheckEquals('Vorhanden', Bericht.qrmWert1.Lines[0]);
      CheckEquals('Erste', Bericht.qrmWert1.Lines[1]);
    finally
      FDaten.AfterScroll := nil;
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattAusgabeNachEinlesen;
var
  Parameter: TForm17;
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 40);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Erste']);
  FDaten.AppendRecord(['Zweite']);
  FAusgabeVorEnde := False;
  FAusgabeAenderungen := 0;
  Parameter := TForm17.Create(nil);
  try
    Bericht := TForm15.Create(nil);
    try
      Bericht.qrmWert1.Lines.OnChange := BeobachteTextausgabe;
      Parameter.UebertrageFamilienblattTextzeilen(FDaten,
        FDaten.FieldByName('zeile'), Bericht);
      Check(not FAusgabeVorEnde, 'Ausgabe erst nach dem Einlesen');
      CheckEquals(2, FAusgabeAenderungen);
      CheckEquals('Erste', Bericht.qrmWert1.Lines[0]);
      CheckEquals('Zweite', Bericht.qrmWert1.Lines[1]);
    finally
      Bericht.qrmWert1.Lines.OnChange := nil;
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattTextzeilenAusgabefehler;
var
  Parameter: TForm17;
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 40);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Erste']);
  FDaten.AppendRecord(['Zweite']);
  FDaten.AppendRecord(['Dritte']);
  FAusgabeAenderungen := 0;
  Parameter := TForm17.Create(nil);
  try
    Bericht := TForm15.Create(nil);
    try
      Bericht.qrmWert1.Lines.Add('Vorhanden');
      Bericht.qrmWert1.Lines.OnChange := FehlerBeiZweiterTextausgabe;
      try
        Parameter.UebertrageFamilienblattTextzeilen(FDaten,
          FDaten.FieldByName('zeile'), Bericht);
        Fail('Der Ausgabefehler muss weitergegeben werden');
      except
        on E: Exception do
          CheckEquals('Ausgabefehler', E.Message);
      end;
      CheckEquals(2, FAusgabeAenderungen);
      CheckEquals(3, Bericht.qrmWert1.Lines.Count);
      CheckEquals('Vorhanden', Bericht.qrmWert1.Lines[0]);
      CheckEquals('Erste', Bericht.qrmWert1.Lines[1]);
      CheckEquals('Zweite', Bericht.qrmWert1.Lines[2]);
      Check(FDaten.EOF, 'Die Quelle wurde vor der Ausgabe vollstaendig gelesen');
    finally
      Bericht.qrmWert1.Lines.OnChange := nil;
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattTextbericht;
var
  Bericht: TForm15;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  Bericht := TForm15.Create(nil);
  try
    Bericht.qrpWert1.DataSet := FDaten;
    Bericht.qrtWert1.DataSet := FDaten;
    Bericht.qrtWert2.DataSet := FDaten;
    Bericht.qrpWert1.Page.Columns := 3;
    Bericht.qrmWert1.Lines.Add('Bereits gefuellter Text');
    Bericht.qrsWert1.Enabled := False;
    Bericht.qrsWert3.Enabled := False;
    Bericht.qrsWert1.Visible := False;
    Bericht.qrsWert3.Visible := False;
    Bericht.qrtWert1.Visible := True;
    Bericht.qrtWert2.Visible := True;
    Bericht.qrlWert1.Visible := False;
    Bericht.qrlWert2.Visible := False;
    Bericht.qrlWert2.Enabled := False;
    Bericht.qrlWert2.Caption := 'Vorher';

    Bericht.RichteFamilienblattTextberichtEin('Familienblatt', '');
    Check(not FDaten.Active);
    Check(Bericht.qrpWert1.DataSet = nil);
    Check(Bericht.qrtWert1.DataSet = FDaten);
    Check(Bericht.qrtWert2.DataSet = FDaten);
    CheckEquals(55, Bericht.qrbWert1.Height);
    CheckEquals(20, Bericht.qrbWert3.Height);
    CheckEquals(24, Bericht.qrbWert4.Height);
    Check(Bericht.qrsWert1.Visible and Bericht.qrsWert3.Visible);
    Check(not Bericht.qrsWert1.Enabled and not Bericht.qrsWert3.Enabled);
    Check(not Bericht.qrtWert1.Visible and not Bericht.qrtWert2.Visible);
    CheckEquals('Familienblatt', Bericht.qrlWert1.Caption);
    Check(Bericht.qrlWert1.Visible and Bericht.qrlWert2.Visible);
    Check(not Bericht.qrlWert2.Enabled);
    CheckEquals('Vorher', Bericht.qrlWert2.Caption);
    CheckEquals(1, Bericht.qrmWert1.Lines.Count);
    CheckEquals('Bereits gefuellter Text', Bericht.qrmWert1.Lines[0]);
    CheckEquals(3, Bericht.qrpWert1.Page.Columns);

    Bericht.RichteFamilienblattTextberichtEin('Titel', '   ');
    CheckEquals('Titel', Bericht.qrlWert1.Caption);
    CheckEquals('Vorher', Bericht.qrlWert2.Caption);
    Bericht.RichteFamilienblattTextberichtEin('Titel', '  Inhalt  ');
    CheckEquals('  Inhalt  ', Bericht.qrlWert2.Caption);
    Bericht.RichteFamilienblattTextberichtEin('Titel', '');
    CheckEquals('  Inhalt  ', Bericht.qrlWert2.Caption);
  finally
    Bericht.Free;
  end;
end;

initialization
  RegisterTest(TListenvorschauTests.Suite);
end.
