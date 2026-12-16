unit TestOrtslisteDruck;

interface

implementation

uses SysUtils, Classes, TestFramework, AHNOrtslisteDruckDienst;

type
  TOrtslistenDruckPortProbe = class(TInterfacedObject, IOrtslistenDruckPort)
  public
    Ablauf: string;
    AnzahlVorbereitungAlle: Integer;
    Quellen: TStringList;
    Abbruch: Boolean;
    Personen: Integer;
    Spalten: Integer;
    LetzteArt: TOrtslistenArt;
    LetzterModus, LetzterTitel, LetzterNameOderOrt: string;
    LetzterPersonenNummer: Integer;
    OrtPromptStimmt, VorschautitelStimmt, BerichtsdatenStimmen: Boolean;
    procedure BereiteOrtsabfrageVor(AArt: TOrtslistenArt;
      var AName: string; out APersonNummer: Integer);
    procedure BereiteAllePersonenMenuebefehlVor(AArt: TOrtslistenArt);
    procedure SetzeDruckmodus(AModus: TOrtslistenModus);
    function PersonenAnzahl: Integer;
    procedure ZeigeKeinePersonenMeldung;
    procedure StelleBezugspersonWiederHer(APersonNummer: Integer);
    function FrageOrt(const ATitel: string; var AOrt: string): Boolean;
    procedure AktualisiereHostNachAbfrage;
    procedure SetzeDruckkontext(AModus: TOrtslistenModus; const ATitel: string);
    procedure SetzeUntertitel(const AUntertitel: string);
    function SammleOrtsOderNamensliste(const ANameOderOrt: string;
      AAllePersonen, AOrtsliste: Boolean): TStringList;
    procedure SetzeSanduhr;
    procedure SchreibeBerichtsdaten(AZeilen: TStrings);
    procedure SetzeBerichtsspalten(ASpalten: Integer);
    function NamenslistenSpalten: Integer;
    procedure BereiteVorschauVor(const ATitel: string);
    procedure OeffneListenberichtDaten;
    procedure ZeigeKeineNamenMeldung(const AOrt: string);
    procedure SetzeStandardCursor;
  end;

  TOrtslistenDruckTests = class(TTestCase)
  private
    FPortObjekt: TOrtslistenDruckPortProbe;
    FPort: IOrtslistenDruckPort;
    FDienst: TOrtslistenDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestOrtslisteBehaeltDatenUndVorschauReihenfolge;
    procedure TestAusgewaehlterNameWirdVorAuswahlwechselBewahrt;
    procedure TestOrtAbbrechenStopptVorDerDatensammlung;
    procedure TestKeineTrefferWirdAlsEigenerZweigGemeldet;
    procedure TestAllePersonenMenuepfadBereitetAnsichtVor;
    procedure TestLeereListenWerdenGemeldet;
  end;

  procedure TOrtslistenDruckTests.TestLeereListenWerdenGemeldet;
  var
    art: TOrtslistenArt;
  begin
    FPortObjekt.Quellen.Clear;
    for art := olaOrteFuerName to olaNamenFuerAllePersonen do
      if art <> olaNamenFuerOrt then
      begin
        FPortObjekt.Ablauf := '';
        Check(FDienst.Ausfuehren(art, 'Test') = oldeKeineNamen);
        Check(Pos('KeinePersonen;', FPortObjekt.Ablauf) > 0);
        Check(Pos('Vorschau;', FPortObjekt.Ablauf) = 0);
      end;
  end;

procedure TOrtslistenDruckPortProbe.BereiteOrtsabfrageVor(
  AArt: TOrtslistenArt; var AName: string; out APersonNummer: Integer);
begin
  LetzteArt := AArt;
  LetzterNameOderOrt := AName;
  Ablauf := Ablauf + 'Host;';
  APersonNummer := 4711;
end;

procedure TOrtslistenDruckPortProbe.BereiteAllePersonenMenuebefehlVor(
  AArt: TOrtslistenArt);
begin
  Inc(AnzahlVorbereitungAlle);
  Ablauf := Ablauf + 'AllePersonen;';
end;

procedure TOrtslistenDruckPortProbe.SetzeDruckmodus(AModus: TOrtslistenModus);
begin
  LetzterModus := IntToStr(Ord(AModus));
  Ablauf := Ablauf + 'Modus;';
end;

function TOrtslistenDruckPortProbe.PersonenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Anzahl;';
  Result := Personen;
end;

procedure TOrtslistenDruckPortProbe.ZeigeKeinePersonenMeldung;
begin
  Ablauf := Ablauf + 'KeinePersonen;';
end;

procedure TOrtslistenDruckPortProbe.StelleBezugspersonWiederHer(
  APersonNummer: Integer);
begin
  LetzterPersonenNummer := APersonNummer;
  Ablauf := Ablauf + 'Bezug;';
end;

function TOrtslistenDruckPortProbe.FrageOrt(const ATitel: string;
  var AOrt: string): Boolean;
begin
  OrtPromptStimmt := ATitel = 'Namensliste f' + #252 + 'r den Ort';
  Ablauf := Ablauf + 'OrtAbfrage;';
  AOrt := 'Hamburg';
  Result := not Abbruch;
end;

procedure TOrtslistenDruckPortProbe.AktualisiereHostNachAbfrage;
begin
  Ablauf := Ablauf + 'HostAktualisieren;';
end;

procedure TOrtslistenDruckPortProbe.SetzeDruckkontext(AModus: TOrtslistenModus;
  const ATitel: string);
begin
  LetzterModus := IntToStr(Ord(AModus));
  LetzterTitel := ATitel;
  Ablauf := Ablauf + 'Kontext;';
end;

procedure TOrtslistenDruckPortProbe.SetzeUntertitel(const AUntertitel: string);
begin
  Ablauf := Ablauf + 'Untertitel;';
end;

function TOrtslistenDruckPortProbe.SammleOrtsOderNamensliste(
  const ANameOderOrt: string; AAllePersonen, AOrtsliste: Boolean): TStringList;
begin
  LetzterNameOderOrt := ANameOderOrt;
  Ablauf := Ablauf + 'Sammeln;';
  Result := TStringList.Create;
  Result.Assign(Quellen);
end;

procedure TOrtslistenDruckPortProbe.SetzeSanduhr;
begin
  Ablauf := Ablauf + 'Sanduhr;';
end;

procedure TOrtslistenDruckPortProbe.SchreibeBerichtsdaten(AZeilen: TStrings);
begin
  BerichtsdatenStimmen := AZeilen.Count = Quellen.Count;
  Ablauf := Ablauf + 'Schreiben;';
end;

procedure TOrtslistenDruckPortProbe.SetzeBerichtsspalten(ASpalten: Integer);
begin
  Spalten := ASpalten;
  Ablauf := Ablauf + 'Spalten;';
end;

function TOrtslistenDruckPortProbe.NamenslistenSpalten: Integer;
begin
  Ablauf := Ablauf + 'SpaltenErmitteln;';
  Result := 4;
end;

procedure TOrtslistenDruckPortProbe.BereiteVorschauVor(const ATitel: string);
begin
  VorschautitelStimmt := LetzterTitel = ATitel;
  Ablauf := Ablauf + 'Vorschau;';
end;

procedure TOrtslistenDruckPortProbe.OeffneListenberichtDaten;
begin
  Ablauf := Ablauf + 'Oeffnen;';
end;

procedure TOrtslistenDruckPortProbe.ZeigeKeineNamenMeldung(const AOrt: string);
begin
  Ablauf := Ablauf + 'KeineNamen;';
end;

procedure TOrtslistenDruckPortProbe.SetzeStandardCursor;
begin
  Ablauf := Ablauf + 'Cursor;';
end;

procedure TOrtslistenDruckTests.SetUp;
begin
  inherited SetUp;
  FPortObjekt := TOrtslistenDruckPortProbe.Create;
  FPort := FPortObjekt;
  FPortObjekt.Quellen := TStringList.Create;
  FPortObjekt.Quellen.Add('Ort A');
  FPortObjekt.Personen := 4;
  FDienst := TOrtslistenDruckDienst.Create(FPort);
end;

procedure TOrtslistenDruckTests.TearDown;
begin
  FDienst.Free;
  FPort := nil;
  FPortObjekt.Quellen.Free;
  FPortObjekt := nil;
  inherited TearDown;
end;

procedure TOrtslistenDruckTests.TestOrtslisteBehaeltDatenUndVorschauReihenfolge;
begin
  Check(FDienst.Ausfuehren(olaOrteFuerName, 'Beispiel') =
    oldeVorschauVorbereitet);
  CheckEquals('Host;Modus;Anzahl;Bezug;Kontext;Untertitel;Sanduhr;Sammeln;Cursor;Sanduhr;Schreiben;Spalten;Vorschau;Oeffnen;Cursor;',
    FPortObjekt.Ablauf);
  CheckEquals(IntToStr(Ord(olmOrteFuerName)), FPortObjekt.LetzterModus);
  CheckEquals(4711, FPortObjekt.LetzterPersonenNummer);
  CheckEquals(2, FPortObjekt.Spalten);
  Check(FPortObjekt.BerichtsdatenStimmen, 'Zeilen werden an die Schreibgrenze übergeben');
  Check(FPortObjekt.VorschautitelStimmt, 'Reporttitel wird an die Vorschau übergeben');
end;

procedure TOrtslistenDruckTests.TestAusgewaehlterNameWirdVorAuswahlwechselBewahrt;
begin
  FDienst.Ausfuehren(olaOrteFuerName, 'Mustername');
  CheckEquals('Mustername', FPortObjekt.LetzterNameOderOrt,
    'Name geht vor Cursor-/Auswahlwechsel in den Service');
end;

procedure TOrtslistenDruckTests.TestOrtAbbrechenStopptVorDerDatensammlung;
begin
  FPortObjekt.Abbruch := True;
  Check(FDienst.Ausfuehren(olaNamenFuerOrt, '') = oldeAbgebrochen);
  Check(FPortObjekt.OrtPromptStimmt, 'Originaltitel der Ortseingabe bleibt erhalten');
  CheckEquals('Modus;Host;Anzahl;OrtAbfrage;', FPortObjekt.Ablauf);
end;

procedure TOrtslistenDruckTests.TestKeineTrefferWirdAlsEigenerZweigGemeldet;
begin
  FPortObjekt.Quellen.Clear;
  Check(FDienst.Ausfuehren(olaNamenFuerOrt, '') = oldeKeineNamen);
  CheckEquals('Modus;Host;Anzahl;OrtAbfrage;HostAktualisieren;Kontext;Sanduhr;Sammeln;KeineNamen;Cursor;',
    FPortObjekt.Ablauf);
end;

procedure TOrtslistenDruckTests.TestAllePersonenMenuepfadBereitetAnsichtVor;
begin
  Check(FDienst.Ausfuehren(olaOrteFuerAllePersonen, '') =
    oldeVorschauVorbereitet);
  CheckEquals(1, FPortObjekt.AnzahlVorbereitungAlle);
  CheckEquals('Modus;AllePersonen;Host;Anzahl;Bezug;',
    Copy(FPortObjekt.Ablauf, 1, Length('AllePersonen;Modus;Host;Anzahl;Bezug;')));
end;

initialization
  RegisterTest(TOrtslistenDruckTests.Suite);
end.
