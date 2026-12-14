unit AHNOrtslisteDruckDienst;

interface

uses Classes;

type
  TOrtslistenModus = (olmOrteFuerName, olmOrteAllePersonen,
    olmNamenFuerOrt, olmNamenAllePersonen);
  TOrtslistenArt = (olaOrteFuerName, olaOrteFuerAllePersonen,
    olaNamenFuerOrt, olaNamenFuerAllePersonen);
  TOrtslistenDruckErgebnis = (oldeKeinePersonen, oldeAbgebrochen,
    oldeKeineNamen, oldeVorschauVorbereitet);

  IOrtslistenDruckPort = interface
    ['{C9A0642F-B6C1-4F70-9C30-8AFA58AF42D1}']
    procedure BereiteAllePersonenMenuebefehlVor(AArt: TOrtslistenArt);
    procedure BereiteOrtsabfrageVor(AArt: TOrtslistenArt;
      var AName: string; out APersonNummer: Integer);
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

  TOrtslistenDruckDienst = class
  private
    FPort: IOrtslistenDruckPort;
    function IstOrtsliste(AArt: TOrtslistenArt): Boolean;
    function IstAllePersonen(AArt: TOrtslistenArt): Boolean;
    function Modus(AArt: TOrtslistenArt): TOrtslistenModus;
    function ErzeugeTitel(AArt: TOrtslistenArt; const ANameOderOrt: string): string;
  public
    constructor Create(const APort: IOrtslistenDruckPort);
    function Ausfuehren(AArt: TOrtslistenArt;
      const AAusgewaehlterName: string): TOrtslistenDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TOrtslistenDruckDienst.Create(const APort: IOrtslistenDruckPort);
begin
  inherited Create;
  if APort = nil then
    raise Exception.Create('Der Druck-Port der Orts-/Namensliste fehlt.');
  FPort := APort;
end;

function TOrtslistenDruckDienst.IstOrtsliste(AArt: TOrtslistenArt): Boolean;
begin
  Result := AArt in [olaOrteFuerName, olaOrteFuerAllePersonen];
end;

function TOrtslistenDruckDienst.IstAllePersonen(
  AArt: TOrtslistenArt): Boolean;
begin
  Result := AArt in [olaOrteFuerAllePersonen, olaNamenFuerAllePersonen];
end;

function TOrtslistenDruckDienst.Modus(
  AArt: TOrtslistenArt): TOrtslistenModus;
begin
  case AArt of
    olaOrteFuerName: Result := olmOrteFuerName;
    olaOrteFuerAllePersonen: Result := olmOrteAllePersonen;
    olaNamenFuerOrt: Result := olmNamenFuerOrt;
  else
    Result := olmNamenAllePersonen;
  end;
end;

function TOrtslistenDruckDienst.ErzeugeTitel(AArt: TOrtslistenArt;
  const ANameOderOrt: string): string;
begin
  case AArt of
    olaOrteFuerName:
      Result := 'Ortsliste f' + #252 + 'r Name: ' + ANameOderOrt;
    olaOrteFuerAllePersonen:
      Result := 'Ortsliste (alle Personen)';
    olaNamenFuerOrt:
      Result := 'Namensliste f' + #252 + 'r den Ort ' + ANameOderOrt;
  else
    Result := 'Namensliste (alle Personen) ';
  end;
end;

function TOrtslistenDruckDienst.Ausfuehren(AArt: TOrtslistenArt;
  const AAusgewaehlterName: string): TOrtslistenDruckErgebnis;
var
  nameOderOrt, titel: string;
  personenNummer: Integer;
  zeilen: TStringList;
begin
  nameOderOrt := AAusgewaehlterName;
  if AArt = olaNamenFuerOrt then
    FPort.SetzeDruckmodus(olmNamenFuerOrt);
  if AArt = olaOrteFuerAllePersonen then
    FPort.SetzeDruckmodus(olmOrteAllePersonen);
  if AArt = olaNamenFuerAllePersonen then
    FPort.SetzeDruckmodus(olmNamenAllePersonen);
  if IstAllePersonen(AArt) then
    FPort.BereiteAllePersonenMenuebefehlVor(AArt);
  FPort.BereiteOrtsabfrageVor(AArt, nameOderOrt, personenNummer);
  if AArt = olaOrteFuerName then
    FPort.SetzeDruckmodus(olmOrteFuerName);

  if (IstOrtsliste(AArt) and (FPort.PersonenAnzahl < 2)) or
     ((not IstOrtsliste(AArt)) and (FPort.PersonenAnzahl - 1 <= 0)) then
  begin
    FPort.ZeigeKeinePersonenMeldung;
    Result := oldeKeinePersonen;
    Exit;
  end;
  if IstOrtsliste(AArt) then
    FPort.StelleBezugspersonWiederHer(personenNummer)
  else if AArt = olaNamenFuerOrt then
  begin
    if not FPort.FrageOrt('Namensliste f' + #252 + 'r den Ort', nameOderOrt) then
    begin
      Result := oldeAbgebrochen;
      Exit;
    end;
    FPort.AktualisiereHostNachAbfrage;
  end;

  if AArt = olaNamenFuerAllePersonen then
    nameOderOrt := '';

  titel := ErzeugeTitel(AArt, nameOderOrt);
  FPort.SetzeDruckkontext(Modus(AArt), titel);
  if AArt in [olaOrteFuerName, olaOrteFuerAllePersonen] then
    FPort.SetzeUntertitel('');

  FPort.SetzeSanduhr;
  try
    zeilen := FPort.SammleOrtsOderNamensliste(nameOderOrt,
      IstAllePersonen(AArt),
      IstOrtsliste(AArt));
    if IstOrtsliste(AArt) then
      FPort.SetzeStandardCursor;
    try
      if (AArt = olaNamenFuerOrt) and (zeilen.Count = 0) then
      begin
        FPort.ZeigeKeineNamenMeldung(nameOderOrt);
        Result := oldeKeineNamen;
        Exit;
      end;
      if (AArt = olaNamenFuerAllePersonen) and (zeilen.Count = 0) then
      begin
        FPort.SetzeStandardCursor;
        Result := oldeKeineNamen;
        Exit;
      end;

      if IstOrtsliste(AArt) then
        FPort.SetzeSanduhr;
      FPort.SchreibeBerichtsdaten(zeilen);
      if IstOrtsliste(AArt) then
        FPort.SetzeBerichtsspalten(2)
      else
        FPort.SetzeBerichtsspalten(FPort.NamenslistenSpalten);
      FPort.BereiteVorschauVor(titel);
      FPort.OeffneListenberichtDaten;
      Result := oldeVorschauVorbereitet;
    finally
      zeilen.Free;
    end;
  finally
    FPort.SetzeStandardCursor;
  end;
end;

end.
