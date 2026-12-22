unit TestSpitzbasisDruck;

interface

implementation

uses SysUtils, Classes, DB, DBClient, TestFramework, AHNSpitzbasisVertrag,
  AHNSpitzbasisDruckDienst, AHNSpitzbasisDruckVM, AHNSpitzbasisAuswahl;

type
  TSpitzbasisLebensdatenProbe = class
  public
    Werte: array[TSpitzbasisWert] of string;
    Text: string;
    Schreibanzahl: Integer;
    Nummer: Integer;
    NummerText: string;
    Kek: Double;
    KekLeseanzahl: Integer;
    SetzeNameNachNummer: Boolean;
    Vater, Mutter: Integer;
    Leseprotokoll: string;
    SetzeUnbekanntenNameNachLesen: Boolean;
    SetzeSterbejahrNachErstemSchreiben: Boolean;
    function LeseWert(AWert: TSpitzbasisWert): string;
    function LeseVater: Integer;
    function LeseMutter: Integer;
    function LeseNummer: Integer;
    function LeseKek: Double;
    function LeseText: string;
    procedure SchreibeNummer(const AText: string);
    procedure SchreibeText(const AText: string);
  end;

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
    procedure LebensdatenFormatierenNutztRueckfallUndAktuelleFelder;
    procedure KopfFormatierenNutztAktuelleFelderUndHinweise;
    procedure AuswahlregelnBewahrenGrenzenUndFeldlesereihenfolge;
  end;

function TSpitzbasisLebensdatenProbe.LeseWert(AWert: TSpitzbasisWert): string;
begin
  Result := Werte[AWert];
  case AWert of
    sbName: begin
      Leseprotokoll := Leseprotokoll + 'N';
      if SetzeUnbekanntenNameNachLesen then
        Werte[sbName] := 'NN';
    end;
    sbGebjahr: Leseprotokoll := Leseprotokoll + 'G';
    sbStjahr: Leseprotokoll := Leseprotokoll + 'S';
  end;
end;

function TSpitzbasisLebensdatenProbe.LeseVater: Integer;
begin
  Leseprotokoll := Leseprotokoll + 'V';
  Result := Vater;
end;

function TSpitzbasisLebensdatenProbe.LeseMutter: Integer;
begin
  Leseprotokoll := Leseprotokoll + 'M';
  Result := Mutter;
end;

procedure TSpitzbasisDruckTests.AuswahlregelnBewahrenGrenzenUndFeldlesereihenfolge;
var
  Probe: TSpitzbasisLebensdatenProbe;
  Zugriff: TSpitzbasisAuswahlZugriff;
begin
  Probe := TSpitzbasisLebensdatenProbe.Create;
  try
    Zugriff.LeseWert := Probe.LeseWert;
    Zugriff.LeseVater := Probe.LeseVater;
    Zugriff.LeseMutter := Probe.LeseMutter;
    Probe.Vater := 1;
    Check(not IstSpitzenAhn(Zugriff));
    CheckEquals('V', Probe.Leseprotokoll);
    Probe.Vater := 0;
    Probe.Leseprotokoll := '';
    Probe.Werte[sbName] := 'Anna';
    Probe.SetzeUnbekanntenNameNachLesen := True;
    Check(not IstSpitzenAhn(Zugriff));
    CheckEquals('VMNN', Probe.Leseprotokoll);
    Probe.SetzeUnbekanntenNameNachLesen := False;
    Probe.Werte[sbName] := 'Anna';
    Probe.Werte[sbGebjahr] := ' 1900 ';
    Probe.Werte[sbStjahr] := '1949';
    Probe.Leseprotokoll := '';
    Check(not HatBasisAlter(Zugriff));
    CheckEquals('NGS', Probe.Leseprotokoll);
    Probe.Werte[sbStjahr] := '1950';
    Check(HatBasisAlter(Zugriff));
    Probe.Werte[sbGebjahr] := '?';
    Probe.Leseprotokoll := '';
    Check(not HatBasisAlter(Zugriff));
    CheckEquals('NG', Probe.Leseprotokoll);
    Probe.Werte[sbName] := ' ';
    Probe.Werte[sbGebjahr] := '1900';
    Check(HatBasisAlter(Zugriff));
    Check(not IstSpitzenAhn(Zugriff));
  finally
    Probe.Free;
  end;
end;

function TSpitzbasisLebensdatenProbe.LeseNummer: Integer;
begin
  Result := Nummer;
end;

function TSpitzbasisLebensdatenProbe.LeseKek: Double;
begin
  Inc(KekLeseanzahl);
  Result := Kek;
end;

procedure TSpitzbasisLebensdatenProbe.SchreibeNummer(const AText: string);
begin
  NummerText := AText;
  if SetzeNameNachNummer then
    Werte[sbName] := 'Aktuell';
end;

procedure TSpitzbasisDruckTests.KopfFormatierenNutztAktuelleFelderUndHinweise;
var
  Probe: TSpitzbasisLebensdatenProbe;
  Zugriff: TSpitzbasisKopfZugriff;
begin
  CheckEquals(', oo', SpitzbasisHinweisFormatieren(sbhVerbindung, 'Eheschliessung'));
  CheckEquals(', o-o', SpitzbasisHinweisFormatieren(sbhVerbindung, 'Ehe'));
  CheckEquals(', o-o', SpitzbasisHinweisFormatieren(sbhVerbindung, 'eheschliessung'));
  CheckEquals('(Nachfahren)', SpitzbasisHinweisFormatieren(sbhNachfahren, ''));
  Probe := TSpitzbasisLebensdatenProbe.Create;
  try
    Zugriff.LeseWert := Probe.LeseWert;
    Zugriff.LeseNummer := Probe.LeseNummer;
    Zugriff.LeseKek := Probe.LeseKek;
    Zugriff.SchreibeNummer := Probe.SchreibeNummer;
    Zugriff.SchreibeText := Probe.SchreibeText;
    Probe.Nummer := 12;
    Probe.Kek := 0.125;
    Probe.Werte[sbName] := 'Alt';
    Probe.Werte[sbVornamen] := 'Anna';
    Probe.SetzeNameNachNummer := True;
    SpitzbasisKopfFormatieren(Zugriff, False, '(Nachfahren)');
    CheckEquals('    12', Probe.NummerText);
    CheckEquals('Aktuell Anna (Nachfahren)', Probe.Text);
    CheckEquals(0, Probe.KekLeseanzahl);
    SpitzbasisKopfFormatieren(Zugriff, True, ', oo');
    CheckEquals('[' + FloatToStr(Probe.Kek) + '] Aktuell Anna , oo', Probe.Text);
    CheckEquals(1, Probe.KekLeseanzahl);
  finally
    Probe.Free;
  end;
end;

function TSpitzbasisLebensdatenProbe.LeseText: string;
begin
  Result := Text;
end;

procedure TSpitzbasisLebensdatenProbe.SchreibeText(const AText: string);
begin
  Text := TrimRight(AText);
  Inc(Schreibanzahl);
  if (Schreibanzahl = 1) and SetzeSterbejahrNachErstemSchreiben then
    Werte[sbStjahr] := '1980';
end;

procedure TSpitzbasisDruckTests.LebensdatenFormatierenNutztRueckfallUndAktuelleFelder;
var
  Probe: TSpitzbasisLebensdatenProbe;
  Zugriff: TSpitzbasisLebensdatenZugriff;
begin
  Probe := TSpitzbasisLebensdatenProbe.Create;
  try
    Zugriff.LeseWert := Probe.LeseWert;
    Zugriff.LeseText := Probe.LeseText;
    Zugriff.SchreibeText := Probe.SchreibeText;
    Probe.Text := 'Person';
    Probe.Werte[sbTaufort] := 'Kirche';
    Probe.Werte[sbBegort] := 'Friedhof';
    SpitzbasisLebensdatenFormatieren(Zugriff);
    CheckEquals('Person ~  Kirche #  Friedhof', Probe.Text);
    CheckEquals(2, Probe.Schreibanzahl);
    Probe.Text := 'Person';
    Probe.Schreibanzahl := 0;
    Probe.SetzeSterbejahrNachErstemSchreiben := True;
    SpitzbasisLebensdatenFormatieren(Zugriff);
    CheckEquals('Person ~  Kirche + ..1980', Probe.Text);
    CheckEquals(2, Probe.Schreibanzahl);
  finally
    Probe.Free;
  end;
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

initialization
  RegisterTest(TSpitzbasisDruckTests.Suite);
end.
