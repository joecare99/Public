unit TestPersonenlisteDruck;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, fpcunit, testregistry, AHNPersonenlisteVertrag,
  AHNPersonenlisteDruckDienst;

type
  TDuplikatDatenProbe = class(TInterfacedObject, IPersonenlistenDuplikatDaten)
  public
    Nachname, Vorname, Optionen, NeuerName, Zeilentext: string;
    Personennummer, Anhaenge, Optionszugriffe: Integer;
    FehlerBeimPost: Boolean;
    Zeilen: TStringList;
    constructor Create;
    destructor Destroy; override;
    function Name: string;
    function Vornamen: string;
    function Nummer: Integer;
    function OptionenText: string;
    procedure BeginneZeile;
    procedure SetzeZeilentext(const AText: string);
    procedure SpeichereZeile;
  end;

  TEinzelpersonenWertProbe = class
  public
    Werte: array[TEinzelpersonenWert] of string;
    Zugriffe: array[TEinzelpersonenWert] of Integer;
    function Lesen(AWert: TEinzelpersonenWert): string;
  end;

  TPersonenlistenDatenProbe = class(TInterfacedObject, IPersonenlistenDaten)
  public
    Ablauf: string;
    Anzahl: Integer;
    BerichtZeilen: Integer;
    RaiseBeimScan: Boolean;
    function PersonenAnzahl: Integer;
    function BereiteScanVor: Integer;
    procedure Scanne(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      out ARasterZeilen: TPersonenlistenRaster);
    procedure SchliesseScan(APersonenNummer: Integer);
    function BerichtZeilenAnzahl: Integer;
    procedure OeffneBerichtsdaten;
  end;

  TPersonenlistenAnsichtProbe = class(TInterfacedObject, IPersonenlistenAnsicht)
  public
    Ablauf: string;
    VorbereitenOK: Boolean;
    Optionen: TPersonenlistenOptionen;
    Filter: string;
    Raster: TPersonenlistenRaster;
    procedure Fortschritt(ANummer: Integer);
    function BereiteVor(APersonenlistenArt: TPersonenlistenArt;
      out AOptionen: TPersonenlistenOptionen;
      out ADuplikatFilter: string): Boolean;
    procedure BereiteFortschrittVor(APersonenlistenArt: TPersonenlistenArt);
    procedure SchliesseFortschritt;
    procedure ZeigeKeineDaten;
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    procedure ZeigeKeineTreffer;
    procedure BereiteBerichtVor(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
  end;

  TPersonenlistenDruckTests = class(TTestCase)
  private
    FDatenObjekt: TPersonenlistenDatenProbe;
    FDaten: IPersonenlistenDaten;
    FAnsichtObjekt: TPersonenlistenAnsichtProbe;
    FAnsicht: IPersonenlistenAnsicht;
    FDienst: TPersonenlisteDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EinzelpersonenWerdenAnRasterUebergeben;
    procedure MehrfachtrefferBereitenBerichtVor;
    procedure AbbruchVerhindertDenScan;
    procedure ScanfehlerSchliesstFortschrittUndStelltDatenZurueck;
    procedure KeineTrefferOeffnenKeinenBericht;
    procedure KeinePersonenStartenKeinenScan;
    procedure OptionenFormatierenBewahrtReihenfolgeUndLeerzeichen;
    procedure EinzelpersonenFormatierungBevorzugtGeburtUndTod;
    procedure EinzelpersonenFormatierungNutztErsatzdaten;
    procedure DuplikateGruppierenUndUnbekannteNamenAuslassen;
    procedure DuplikateLesenNachAppendErneutUndBehaltenZustandBeiFehler;
    procedure TestHelferDatumUndUmlaut;
    procedure TestListenVorschauSeitenWerdenPaginiert;
  end;

implementation

uses SysUtils, Graphics, Types, AHNPersonenlisteDruckVM, AHNHelpers,
  AHW52ListenVorschauSeiten, ReportPdfContracts;

constructor TDuplikatDatenProbe.Create;
begin
  inherited Create;
  Zeilen := TStringList.Create;
end;

destructor TDuplikatDatenProbe.Destroy;
begin
  Zeilen.Free;
  inherited Destroy;
end;

function TDuplikatDatenProbe.Name: string;
begin
  Result := Nachname;
end;

function TDuplikatDatenProbe.Vornamen: string;
begin
  Result := Vorname;
end;

function TDuplikatDatenProbe.Nummer: Integer;
begin
  Result := Personennummer;
end;

function TDuplikatDatenProbe.OptionenText: string;
begin
  Inc(Optionszugriffe);
  Result := Optionen;
end;

procedure TDuplikatDatenProbe.BeginneZeile;
begin
  Inc(Anhaenge);
  if (Anhaenge = 2) and (NeuerName <> '') then
    Nachname := NeuerName;
end;

procedure TDuplikatDatenProbe.SetzeZeilentext(const AText: string);
begin
  Zeilentext := AText;
end;

procedure TDuplikatDatenProbe.SpeichereZeile;
begin
  if FehlerBeimPost then
    raise Exception.Create('Postfehler');
  Zeilen.Add(Zeilentext);
end;

function TEinzelpersonenWertProbe.Lesen(AWert: TEinzelpersonenWert): string;
begin
  Inc(Zugriffe[AWert]);
  Result := Werte[AWert];
end;

function TPersonenlistenDatenProbe.PersonenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Anzahl;';
  Result := Anzahl;
end;

function TPersonenlistenDatenProbe.BereiteScanVor: Integer;
begin
  Ablauf := Ablauf + 'Vorbereiten;';
  Result := 4711;
end;

procedure TPersonenlistenDatenProbe.Scanne(
  APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  out ARasterZeilen: TPersonenlistenRaster);
begin
  ARasterZeilen := nil;
  if (APersonenlistenArt = plaEinzelpersonen) and (AOptionen = []) and
     (AFortschritt = nil) then ;
  Ablauf := Ablauf + 'Scannen;';
  if RaiseBeimScan then
    raise Exception.Create('Scanfehler');
  SetLength(ARasterZeilen, 1);
  ARasterZeilen[0].Name := 'Name Beispiel';
  ARasterZeilen[0].Nummer := 12;
end;

procedure TPersonenlistenDatenProbe.SchliesseScan(APersonenNummer: Integer);
begin
  if APersonenNummer <> 4711 then
    raise Exception.Create('Unerwartete Personennummer beim Scanabschluss.');
  Ablauf := Ablauf + 'Schliessen;';
end;

function TPersonenlistenDatenProbe.BerichtZeilenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Berichtzeilen;';
  Result := BerichtZeilen;
end;

procedure TPersonenlistenDatenProbe.OeffneBerichtsdaten;
begin
  Ablauf := Ablauf + 'Oeffnen;';
end;

procedure TPersonenlistenAnsichtProbe.Fortschritt(ANummer: Integer);
begin
  if ANummer = 0 then ;
end;

function TPersonenlistenAnsichtProbe.BereiteVor(
  APersonenlistenArt: TPersonenlistenArt;
  out AOptionen: TPersonenlistenOptionen;
  out ADuplikatFilter: string): Boolean;
begin
  if APersonenlistenArt = plaEinzelpersonen then ;
  Ablauf := Ablauf + 'Ansicht;';
  AOptionen := Optionen;
  ADuplikatFilter := Filter;
  Result := VorbereitenOK;
end;

procedure TPersonenlistenAnsichtProbe.BereiteFortschrittVor(
  APersonenlistenArt: TPersonenlistenArt);
begin
  if APersonenlistenArt = plaEinzelpersonen then ;
  Ablauf := Ablauf + 'Fortschritt;';
end;

procedure TPersonenlistenAnsichtProbe.SchliesseFortschritt;
begin
  Ablauf := Ablauf + 'FortschrittEnde;';
end;

procedure TPersonenlistenAnsichtProbe.ZeigeKeineDaten;
begin
  Ablauf := Ablauf + 'KeineDaten;';
end;

procedure TPersonenlistenAnsichtProbe.ZeigeEinzelpersonen(
  const ARasterZeilen: TPersonenlistenRaster);
begin
  Raster := ARasterZeilen;
  Ablauf := Ablauf + 'Raster;';
end;

procedure TPersonenlistenAnsichtProbe.ZeigeKeineTreffer;
begin
  Ablauf := Ablauf + 'KeineTreffer;';
end;

procedure TPersonenlistenAnsichtProbe.BereiteBerichtVor(
  APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
begin
  if APersonenlistenArt = plaEinzelpersonen then ;
  if AOptionen <> Optionen then
    raise Exception.Create('Die Personenlisten-Optionen wurden nicht erhalten.');
  if ADuplikatFilter <> Filter then
    raise Exception.Create('Der Duplikatfilter wurde nicht erhalten.');
  Ablauf := Ablauf + 'Bericht;';
end;

procedure TPersonenlistenDruckTests.DuplikateGruppierenUndUnbekannteNamenAuslassen;
var
  Probe: TDuplikatDatenProbe;
  Daten: IPersonenlistenDuplikatDaten;
  Verarbeitung: IPersonenlistenDuplikatVerarbeitung;
begin
  Probe := TDuplikatDatenProbe.Create;
  Daten := Probe;
  Verarbeitung := TPersonenlistenDuplikatVerarbeitung.Create;
  Probe.Nachname := 'Muster';
  Probe.Vorname := 'Max';
  Probe.Optionen := ' * 1900';
  Probe.Personennummer := 11;
  Verarbeitung.Verarbeite(Daten);
  Probe.Personennummer := 12;
  Verarbeitung.Verarbeite(Daten);
  Probe.Personennummer := 13;
  Verarbeitung.Verarbeite(Daten);
  AssertEquals(3, Probe.Zeilen.Count);
  AssertEquals('(11) MUSTER Max * 1900', Probe.Zeilen[0]);
  AssertEquals('(12) MUSTER Max * 1900', Probe.Zeilen[1]);
  AssertEquals('(13) MUSTER Max * 1900', Probe.Zeilen[2]);
  AssertEquals(6, Probe.Optionszugriffe);
  Verarbeitung.Zuruecksetzen;
  Probe.Zeilen.Clear;
  Probe.Nachname := 'NN';
  Verarbeitung.Verarbeite(Daten);
  Verarbeitung.Verarbeite(Daten);
  Probe.Nachname := '?';
  Verarbeitung.Verarbeite(Daten);
  Verarbeitung.Verarbeite(Daten);
  AssertEquals(0, Probe.Zeilen.Count);
end;

procedure TPersonenlistenDruckTests.DuplikateLesenNachAppendErneutUndBehaltenZustandBeiFehler;
var
  Probe: TDuplikatDatenProbe;
  Daten: IPersonenlistenDuplikatDaten;
  Verarbeitung: IPersonenlistenDuplikatVerarbeitung;
  Fehler: Boolean;
begin
  Probe := TDuplikatDatenProbe.Create;
  Daten := Probe;
  Verarbeitung := TPersonenlistenDuplikatVerarbeitung.Create;
  Probe.Nachname := 'Muster';
  Probe.Vorname := 'Max';
  Probe.Personennummer := 11;
  Verarbeitung.Verarbeite(Daten);
  Probe.Personennummer := 12;
  Probe.FehlerBeimPost := True;
  Fehler := False;
  try
    Verarbeitung.Verarbeite(Daten);
  except
    on E: Exception do
      if E.Message = 'Postfehler' then
        Fehler := True
      else
        raise;
  end;
  AssertTrue(Fehler);
  Probe.FehlerBeimPost := False;
  Probe.Anhaenge := 0;
  Probe.NeuerName := 'Nachher';
  Verarbeitung.Verarbeite(Daten);
  AssertEquals(2, Probe.Zeilen.Count);
  AssertEquals('(11) MUSTER Max', Probe.Zeilen[0]);
  AssertEquals('(12) NACHHER Max', Probe.Zeilen[1]);
end;

procedure TPersonenlistenDruckTests.EinzelpersonenFormatierungBevorzugtGeburtUndTod;
var
  Probe: TEinzelpersonenWertProbe;
begin
  Probe := TEinzelpersonenWertProbe.Create;
  try
    Probe.Werte[epName] := 'Muster';
    Probe.Werte[epVornamen] := 'Max';
    Probe.Werte[epBeruf] := 'Beruf';
    Probe.Werte[epGeburtstag] := '1';
    Probe.Werte[epGeburtsmonat] := '2';
    Probe.Werte[epGeburtsjahr] := '1900';
    Probe.Werte[epGeburtsort] := 'Bonn';
    Probe.Werte[epTaufjahr] := '1901';
    Probe.Werte[epSterbetag] := '3';
    Probe.Werte[epSterbemonat] := '4';
    Probe.Werte[epSterbejahr] := '1980';
    Probe.Werte[epSterbeort] := 'Koeln';
    Probe.Werte[epBestattungsjahr] := '1981';
    AssertEquals('MUSTER Max, Beruf  * 1.2.1900 Bonn3.4.1980 Koeln',
      EinzelpersonenText(@Probe.Lesen));
    AssertEquals(0, Probe.Zugriffe[epTaufjahr]);
    AssertEquals(0, Probe.Zugriffe[epBestattungsjahr]);
    AssertEquals(2, Probe.Zugriffe[epGeburtsjahr]);
  finally
    Probe.Free;
  end;
end;

procedure TPersonenlistenDruckTests.EinzelpersonenFormatierungNutztErsatzdaten;
var
  Probe: TEinzelpersonenWertProbe;
begin
  Probe := TEinzelpersonenWertProbe.Create;
  try
    Probe.Werte[epName] := 'Test';
    AssertEquals('TEST ,  ', EinzelpersonenText(@Probe.Lesen));
    Probe.Werte[epTaufort] := 'Taufort';
    Probe.Werte[epBestattungsort] := 'Friedhof';
    AssertEquals('TEST ,   ~  Taufort Friedhof', EinzelpersonenText(@Probe.Lesen));
  finally
    Probe.Free;
  end;
end;

procedure TPersonenlistenDruckTests.OptionenFormatierenBewahrtReihenfolgeUndLeerzeichen;
var
  Werte: TPersonenlistenOptionswerte;
begin
  Werte := Default(TPersonenlistenOptionswerte);
  Werte[ploGeburtsjahr] := '1900';
  Werte[ploGeburtsort] := '  Bonn  ';
  Werte[ploTaufjahr] := '1901';
  Werte[ploTaufort] := ' Taufort ';
  Werte[ploSterbejahr] := '1980';
  Werte[ploSterbeort] := 'Sterbeort';
  Werte[ploBestattungsjahr] := '';
  Werte[ploBestattungsort] := 'Friedhof';
  Werte[ploBeruf] := 'Beruf';
  Werte[ploIDNR] := 'ID';
  AssertEquals('', PersonenlistenOptionenText(Werte, []));
  AssertEquals(' * 1900 Bonn ~ 1901  Taufort  + 1980 Sterbeort #  Friedhof Beruf ID',
    PersonenlistenOptionenText(Werte, [Low(TPersonenlistenOption)..High(TPersonenlistenOption)]));
  AssertEquals(' Bonn  Taufort  Beruf', PersonenlistenOptionenText(Werte,
    [ploGeburtsort, ploTaufort, ploBeruf]));
end;

procedure TPersonenlistenDruckTests.SetUp;
begin
  inherited SetUp;
  FDatenObjekt := TPersonenlistenDatenProbe.Create;
  FDaten := FDatenObjekt;
  FAnsichtObjekt := TPersonenlistenAnsichtProbe.Create;
  FAnsicht := FAnsichtObjekt;
  FDatenObjekt.Anzahl := 10;
  FDatenObjekt.BerichtZeilen := 2;
  FAnsichtObjekt.VorbereitenOK := True;
  FAnsichtObjekt.Optionen := [ploGeburtsjahr, ploBeruf];
  FAnsichtObjekt.Filter := ', Geb.Jahr, Beruf';
  FDienst := TPersonenlisteDruckDienst.Create(FDaten, FAnsicht);
end;

procedure TPersonenlistenDruckTests.TearDown;
begin
  FDienst.Free;
  FAnsicht := nil;
  FDaten := nil;
  FAnsichtObjekt := nil;
  FDatenObjekt := nil;
  inherited TearDown;
end;

procedure TPersonenlistenDruckTests.EinzelpersonenWerdenAnRasterUebergeben;
begin
  AssertTrue(FDienst.Ausfuehren(plaEinzelpersonen) = pldeEinzelpersonenAngezeigt);
  AssertEquals('Name Beispiel', FAnsichtObjekt.Raster[0].Name);
  AssertEquals(12, FAnsichtObjekt.Raster[0].Nummer);
  AssertTrue(Pos('Raster;', FAnsichtObjekt.Ablauf) > 0);
  AssertTrue(Pos('Scannen;', FDatenObjekt.Ablauf) > 0);
  AssertTrue(Pos('Schliessen;', FDatenObjekt.Ablauf) > 0);
end;

procedure TPersonenlistenDruckTests.MehrfachtrefferBereitenBerichtVor;
begin
  AssertTrue(FDienst.Ausfuehren(plaMehrfachEintraege) = pldeBerichtVorbereitet);
  AssertTrue(Pos('Bericht;', FAnsichtObjekt.Ablauf) > 0);
  AssertTrue(Pos('Berichtzeilen;Oeffnen;', FDatenObjekt.Ablauf) > 0);
end;

procedure TPersonenlistenDruckTests.AbbruchVerhindertDenScan;
begin
  FAnsichtObjekt.VorbereitenOK := False;
  AssertTrue(FDienst.Ausfuehren(plaMehrfachEintraege) = pldeKeineTreffer);
  AssertEquals('Ansicht;', FAnsichtObjekt.Ablauf);
  AssertEquals('', FDatenObjekt.Ablauf);
end;

procedure TPersonenlistenDruckTests.ScanfehlerSchliesstFortschrittUndStelltDatenZurueck;
begin
  FDatenObjekt.RaiseBeimScan := True;
  try
    FDienst.Ausfuehren(plaEinzelpersonen);
    Fail('Der Scanfehler muss weitergereicht werden.');
  except
    on E: Exception do
      if E.Message <> 'Scanfehler' then
        raise;
  end;
  AssertTrue(Pos('FortschrittEnde;', FAnsichtObjekt.Ablauf) > 0);
  AssertTrue(Pos('Schliessen;', FDatenObjekt.Ablauf) > 0);
end;

procedure TPersonenlistenDruckTests.KeineTrefferOeffnenKeinenBericht;
begin
  FDatenObjekt.BerichtZeilen := 0;
  AssertTrue(FDienst.Ausfuehren(plaMehrfachEintraege) = pldeKeineTreffer);
  AssertTrue(Pos('KeineTreffer;', FAnsichtObjekt.Ablauf) > 0);
  AssertTrue(Pos('Oeffnen;', FDatenObjekt.Ablauf) = 0);
end;

procedure TPersonenlistenDruckTests.KeinePersonenStartenKeinenScan;
begin
  FDatenObjekt.Anzahl := 1;
  AssertTrue(FDienst.Ausfuehren(plaMehrfachEintraege) = pldeKeineDaten);
  AssertEquals('Anzahl;', FDatenObjekt.Ablauf);
  AssertTrue(Pos('KeineDaten;', FAnsichtObjekt.Ablauf) > 0);
end;

procedure TPersonenlistenDruckTests.TestHelferDatumUndUmlaut;
begin
  AssertEquals('', DatumNormalisiertUnit1('..'));
  AssertEquals('HK 12.1990', DatumNormalisiertUnit1('HK 12.1990'));
  AssertEquals('01.02.1990', DatumNormalisiertUnit1('01.02.1990'));
  AssertEquals('MÜLLER', UmlautObercase('müller'));
  AssertEquals('gebjahr<=1950 and taufjahr<=1950', jahrFilterText(1950));
end;

procedure TPersonenlistenDruckTests.TestListenVorschauSeitenWerdenPaginiert;
var
  Lines: TStringList;
  Pages: IReportPageSource;
  Definition: TReportPageDefinition;
  Bitmap: TBitmap;
  I: Integer;
begin
  Lines := TStringList.Create;
  Bitmap := nil;
  try
    for I := 1 to 46 do
      Lines.Add('Zeile ' + IntToStr(I));
    Pages := CreateAHW52ListenVorschauSeiten('Titel', 'Untertitel', Lines);
    AssertEquals(2, Pages.GetPageCount);
    Definition := Pages.GetPageDefinition(0);
    AssertEquals(595, Definition.WidthPoints);
    AssertEquals(842, Definition.HeightPoints);
    AssertTrue(Definition.Orientation = rpoPortrait);
    Bitmap := TBitmap.Create;
    Bitmap.SetSize(595, 842);
    Pages.RenderPage(0, Bitmap.Canvas, Rect(0, 0, 595, 842));
    Pages.RenderPage(1, Bitmap.Canvas, Rect(0, 0, 595, 842));
  finally
    Bitmap.Free;
    Lines.Free;
  end;
end;

initialization
  RegisterTest(TPersonenlistenDruckTests);
end.
