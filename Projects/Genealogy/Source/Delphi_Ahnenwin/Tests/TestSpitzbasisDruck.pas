unit TestSpitzbasisDruck;

interface

implementation

uses SysUtils, Classes, DB, DBClient, TestFramework, AHNSpitzbasisVertrag,
  AHNSpitzbasisDruckDienst, AHNZentralerBericht;

type
  TSpitzbasisDatenProbe = class(TInterfacedObject, ISpitzbasisDaten)
  public
    Ablauf: string;
    Anzahl: Integer;
    HatEltern: Boolean;
    ScanFehler: Boolean;
    function PersonenAnzahl: Integer;
    function ProbandHatEltern: Boolean;
    function Jahresfilter: Integer;
    procedure BereiteScanVor(AArt: TSpitzbasisArt; AJahresfilter: Integer;
      out AGesamt: Integer);
    procedure Scanne(AArt: TSpitzbasisArt; AGesamt: Integer;
      const AFortschritt: ISpitzbasisFortschritt);
    procedure StelleScanIndizesZurueck;
    procedure SchliesseScan(AScanErfolgreich: Boolean);
    procedure OeffneBerichtsdaten(AArt: TSpitzbasisArt);
  end;

  TSpitzbasisAnsichtProbe = class(TInterfacedObject, ISpitzbasisAnsicht)
  public
    Ablauf: string;
    VorfahrenOK: Boolean;
    procedure Fortschritt(AAktuell, AGesamt: Integer);
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure ZeigeKeineVorfahren;
    procedure SetzeProbandenModus;
    function ErmittleProbandenVorfahren: Boolean;
    procedure BereiteListenKontextVor(AArt: TSpitzbasisArt);
    procedure BereiteFortschrittVor(AArt: TSpitzbasisArt);
    procedure SchliesseFortschritt;
    procedure ZeigeJahresfilter;
    procedure BereiteBerichtVor(AArt: TSpitzbasisArt);
    procedure FinalisiereBericht;
  end;

  TSpitzbasisDruckTests = class(TTestCase)
  private
    FDatenObjekt: TSpitzbasisDatenProbe;
    FDaten: ISpitzbasisDaten;
    FAnsichtObjekt: TSpitzbasisAnsichtProbe;
    FAnsicht: ISpitzbasisAnsicht;
    FDienst: TSpitzbasisDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AllgemeineSpitzenAhnenWerdenInReihenfolgeVerarbeitet;
    procedure BasisAhnenVerwendenDieselbeScanLebensdauer;
    procedure ProbandenAbbruchUnterbindetScanUndBericht;
    procedure ProbandenPruefenElternVorfahrenUndMindestzahlZuerst;
    procedure FehlendeElternBeendenVorVorfahrenberechnung;
    procedure FehlendeProbandendatenBeendenOhneBericht;
    procedure ScanfehlerRaeumtScanUndFortschrittAuf;
    procedure BerichtskonfigurationErhaeltVariantenUndFinalisierung;
  end;

function TSpitzbasisDatenProbe.PersonenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Anzahl;';
  Result := Anzahl;
end;

function TSpitzbasisDatenProbe.ProbandHatEltern: Boolean;
begin
  Ablauf := Ablauf + 'Eltern;';
  Result := HatEltern;
end;

function TSpitzbasisDatenProbe.Jahresfilter: Integer;
begin
  Ablauf := Ablauf + 'Filter;';
  Result := 0;
end;

procedure TSpitzbasisDatenProbe.BereiteScanVor(AArt: TSpitzbasisArt;
  AJahresfilter: Integer; out AGesamt: Integer);
begin
  Ablauf := Ablauf + 'Vorbereiten;';
  AGesamt := 12;
end;

procedure TSpitzbasisDatenProbe.Scanne(AArt: TSpitzbasisArt;
  AGesamt: Integer; const AFortschritt: ISpitzbasisFortschritt);
begin
  Ablauf := Ablauf + 'Scan;';
  if ScanFehler then
    raise Exception.Create('Scanfehler');
end;

procedure TSpitzbasisDatenProbe.StelleScanIndizesZurueck;
begin
  Ablauf := Ablauf + 'Indizes;';
end;

procedure TSpitzbasisDatenProbe.SchliesseScan(AScanErfolgreich: Boolean);
begin
  if AScanErfolgreich then
    Ablauf := Ablauf + 'ScanSchliessenOK;'
  else
    Ablauf := Ablauf + 'ScanSchliessenFehler;';
end;

procedure TSpitzbasisDatenProbe.OeffneBerichtsdaten(AArt: TSpitzbasisArt);
begin
  Ablauf := Ablauf + 'DatenOeffnen;';
end;

procedure TSpitzbasisAnsichtProbe.Fortschritt(AAktuell, AGesamt: Integer);
begin
  Ablauf := Ablauf + 'Fortschritt;';
end;

procedure TSpitzbasisAnsichtProbe.SpeicherePerson;
begin
  Ablauf := Ablauf + 'Speichern;';
end;

procedure TSpitzbasisAnsichtProbe.ZeigeKeineDaten;
begin
  Ablauf := Ablauf + 'KeineDaten;';
end;

procedure TSpitzbasisAnsichtProbe.ZeigeKeineVorfahren;
begin
  Ablauf := Ablauf + 'KeineVorfahren;';
end;

procedure TSpitzbasisAnsichtProbe.SetzeProbandenModus;
begin
  Ablauf := Ablauf + 'ProbandenModus;';
end;

function TSpitzbasisAnsichtProbe.ErmittleProbandenVorfahren: Boolean;
begin
  Ablauf := Ablauf + 'Vorfahren;';
  Result := VorfahrenOK;
end;

procedure TSpitzbasisAnsichtProbe.BereiteListenKontextVor(AArt: TSpitzbasisArt);
begin
  Ablauf := Ablauf + 'Kontext;';
end;

procedure TSpitzbasisAnsichtProbe.BereiteFortschrittVor(AArt: TSpitzbasisArt);
begin
  Ablauf := Ablauf + 'FortschrittStart;';
end;

procedure TSpitzbasisAnsichtProbe.SchliesseFortschritt;
begin
  Ablauf := Ablauf + 'FortschrittEnde;';
end;

procedure TSpitzbasisAnsichtProbe.ZeigeJahresfilter;
begin
  Ablauf := Ablauf + 'Jahresfilter;';
end;

procedure TSpitzbasisAnsichtProbe.BereiteBerichtVor(AArt: TSpitzbasisArt);
begin
  Ablauf := Ablauf + 'Bericht;';
end;

procedure TSpitzbasisAnsichtProbe.FinalisiereBericht;
begin
  Ablauf := Ablauf + 'Finalisieren;';
end;

procedure TSpitzbasisDruckTests.SetUp;
begin
  inherited SetUp;
  FDatenObjekt := TSpitzbasisDatenProbe.Create;
  FDaten := FDatenObjekt;
  FAnsichtObjekt := TSpitzbasisAnsichtProbe.Create;
  FAnsicht := FAnsichtObjekt;
  FDatenObjekt.Anzahl := 12;
  FDatenObjekt.HatEltern := True;
  FAnsichtObjekt.VorfahrenOK := True;
  FDienst := TSpitzbasisDruckDienst.Create(FDaten, FAnsicht);
end;

procedure TSpitzbasisDruckTests.TearDown;
begin
  FDienst.Free;
  FAnsicht := nil;
  FDaten := nil;
  FAnsichtObjekt := nil;
  FDatenObjekt := nil;
  inherited TearDown;
end;

procedure TSpitzbasisDruckTests.AllgemeineSpitzenAhnenWerdenInReihenfolgeVerarbeitet;
begin
  Check(FDienst.Ausfuehren(sbaAlleSpitzenAhnen) = sbdeBerichtVorbereitet);
  CheckEquals('Anzahl;Filter;Vorbereiten;Scan;Indizes;ScanSchliessenOK;DatenOeffnen;',
    FDatenObjekt.Ablauf);
  CheckEquals('Speichern;Kontext;FortschrittStart;Jahresfilter;FortschrittEnde;Bericht;Finalisieren;',
    FAnsichtObjekt.Ablauf);
end;

procedure TSpitzbasisDruckTests.BasisAhnenVerwendenDieselbeScanLebensdauer;
begin
  Check(FDienst.Ausfuehren(sbaBasisAhnen) = sbdeBerichtVorbereitet);
  Check(Pos('Filter;Vorbereiten;Scan;Indizes;ScanSchliessenOK;', FDatenObjekt.Ablauf) > 0);
  Check(Pos('Speichern;Kontext;', FAnsichtObjekt.Ablauf) = 1);
  Check(Pos('Bericht;Finalisieren;', FAnsichtObjekt.Ablauf) > 0);
end;

procedure TSpitzbasisDruckTests.ProbandenAbbruchUnterbindetScanUndBericht;
begin
  FAnsichtObjekt.VorfahrenOK := False;
  Check(FDienst.Ausfuehren(sbaProbandenSpitzenAhnen) = sbdeAbgebrochen);
  CheckEquals('Eltern;', FDatenObjekt.Ablauf);
  CheckEquals('ProbandenModus;Vorfahren;', FAnsichtObjekt.Ablauf);
end;

procedure TSpitzbasisDruckTests.ProbandenPruefenElternVorfahrenUndMindestzahlZuerst;
begin
  Check(FDienst.Ausfuehren(sbaProbandenSpitzenAhnen) = sbdeBerichtVorbereitet);
  CheckEquals('Eltern;Anzahl;Filter;Vorbereiten;Scan;Indizes;ScanSchliessenOK;DatenOeffnen;',
    FDatenObjekt.Ablauf);
  Check(Pos('ProbandenModus;Vorfahren;Speichern;Kontext;', FAnsichtObjekt.Ablauf) = 1);
  Check(Pos('Bericht;Finalisieren;', FAnsichtObjekt.Ablauf) > 0);
end;

procedure TSpitzbasisDruckTests.FehlendeElternBeendenVorVorfahrenberechnung;
begin
  FDatenObjekt.HatEltern := False;
  Check(FDienst.Ausfuehren(sbaProbandenSpitzenAhnen) = sbdeKeineVorfahren);
  CheckEquals('Eltern;', FDatenObjekt.Ablauf);
  CheckEquals('KeineVorfahren;', FAnsichtObjekt.Ablauf);
end;

procedure TSpitzbasisDruckTests.FehlendeProbandendatenBeendenOhneBericht;
begin
  FDatenObjekt.Anzahl := 1;
  Check(FDienst.Ausfuehren(sbaProbandenSpitzenAhnen) = sbdeKeineDaten);
  CheckEquals('Eltern;Anzahl;', FDatenObjekt.Ablauf);
  Check(Pos('Scan', FDatenObjekt.Ablauf) = 0);
  Check(Pos('Bericht', FAnsichtObjekt.Ablauf) = 0);
end;

procedure TSpitzbasisDruckTests.ScanfehlerRaeumtScanUndFortschrittAuf;
var
  raised: Boolean;
begin
  FDatenObjekt.ScanFehler := True;
  raised := False;
  try
    FDienst.Ausfuehren(sbaBasisAhnen);
  except
    on E: Exception do
      raised := True;
  end;
  Check(raised);
  Check(Pos('Indizes;ScanSchliessenFehler;', FDatenObjekt.Ablauf) > 0);
  Check(Pos('FortschrittEnde;', FAnsichtObjekt.Ablauf) > 0);
  Check(Pos('Bericht', FAnsichtObjekt.Ablauf) = 0);
end;

procedure TSpitzbasisDruckTests.BerichtskonfigurationErhaeltVariantenUndFinalisierung;
var
  Bericht: TForm15;
  Daten: TClientDataSet;
begin
  Daten := TClientDataSet.Create(nil);
  try
    Daten.FieldDefs.Add('namvorn', ftString, 120);
    Daten.FieldDefs.Add('kn', ftString, 40);
    Daten.CreateDataSet;
    Bericht := TForm15.Create(nil);
    try
      Bericht.qrmWert1.Lines.Add('Alter Inhalt');
      Bericht.qrlWert2.Caption := 'Bisheriger Untertitel';
      Bericht.BereiteSpitzbasisBerichtVor(Daten, 'Spitzenliste', '', False);
      CheckEquals(0, Bericht.qrmWert1.Lines.Count);
      Check(Bericht.qrpWert1.DataSet = Daten);
      Check(Bericht.qrtWert1.DataSet = Daten);
      Check(Bericht.qrtWert2.DataSet = Daten);
      CheckEquals('namvorn', Bericht.qrtWert1.DataField);
      CheckEquals('kn', Bericht.qrtWert2.DataField);
      Check(Bericht.qrtWert1.Alignment = taLeftJustify);
      Check(Bericht.qrtWert2.Alignment = taRightJustify);
      Check(Bericht.qrtWert1.AutoSize);
      CheckEquals(8, Bericht.qrtWert1.Font.Size);
      CheckEquals(8, Bericht.qrtWert2.Font.Size);
      CheckEquals(55, Bericht.qrtWert1.Left);
      CheckEquals(700, Bericht.qrtWert1.Width);
      CheckEquals(10, Bericht.qrtWert2.Left);
      CheckEquals(40, Bericht.qrtWert2.Width);
      CheckEquals('Spitzenliste', Bericht.qrlWert1.Caption);
      CheckEquals('Bisheriger Untertitel', Bericht.qrlWert2.Caption);
      CheckEquals('Spitzen-Ahnen', Bericht.qrlWert3.Caption);
      CheckEquals(32, Bericht.qrbWert1.Height);
      CheckEquals(1, Bericht.qrpWert1.Page.Columns);

      Bericht.BereiteSpitzbasisBerichtVor(Daten, 'Basisliste', ' ', True);
      CheckEquals('Basisliste', Bericht.qrlWert1.Caption);
      CheckEquals(' ', Bericht.qrlWert2.Caption);
      CheckEquals('Basis-Ahnen', Bericht.qrlWert3.Caption);
      Bericht.FinalisiereSpitzbasisBericht;
      CheckEquals(10, Bericht.qrtWert1.Font.Size);
      CheckEquals(10, Bericht.qrtWert2.Font.Size);
    finally
      Bericht.Free;
    end;
  finally
    Daten.Free;
  end;
end;

initialization
  RegisterTest(TSpitzbasisDruckTests.Suite);
end.
