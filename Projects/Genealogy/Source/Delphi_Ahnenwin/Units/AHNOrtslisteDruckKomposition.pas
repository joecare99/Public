unit AHNOrtslisteDruckKomposition;

interface

uses AHNOrtslisteDruckDienst;

procedure OrtslistenDruckbefehlAusfuehren(AArt: TOrtslistenArt;
  const AAusgewaehlterName: string);
procedure ProbandennameDruckbefehlAusfuehren(const AAusgewaehlterName: string);
procedure NamenslisteOrtDruckbefehlAusfuehren;
procedure AllePersonenNamenslisteDruckbefehlAusfuehren;
procedure AllePersonenOrtslisteDruckbefehlAusfuehren;

implementation

uses
  Classes, Forms, Controls, Dialogs, AHNGlobals, AHNDatenmodul,
  AHNZentralerBericht, AHNDruckvorschau, AHNBericht5, AHNHauptfenster,
  AHNListenvorschauKomposition,
  AHNOrtslisteDruckVM;

type
  TOrtslistenDruckPort = class(TInterfacedObject, IOrtslistenDruckPort)
  private
    FZeilen: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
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

constructor TOrtslistenDruckPort.Create;
begin
  inherited Create;
  FZeilen := TStringList.Create;
end;

destructor TOrtslistenDruckPort.Destroy;
begin
  FZeilen.Free;
  inherited Destroy;
end;

procedure TOrtslistenDruckPort.BereiteOrtsabfrageVor(AArt: TOrtslistenArt;
  var AName: string; out APersonNummer: Integer);
begin
  if AArt in [olaOrteFuerName, olaOrteFuerAllePersonen] then
  begin
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    APersonNummer := DataModule2.tblPersonenNummer.AsInteger;
    Form1.aus1Click(nil);
    Form1.speich1;
    if AArt = olaOrteFuerAllePersonen then
      AName := '';
    if AArt = olaOrteFuerName then
      AName := Form1.BearbeitenFrame.cmbWert4.Text;
  end
  else
  begin
    if AArt = olaNamenFuerAllePersonen then
    begin
      AName := 'Namensliste (alle Personen)';
    end
    else
    begin
      AName := 'Namensliste f' + #252 + 'r den Ort';
      Form1.speich1;
      Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
      Form1.aus1Click(nil);
    end;
    APersonNummer := 0;
  end;
end;

procedure TOrtslistenDruckPort.BereiteAllePersonenMenuebefehlVor(
  AArt: TOrtslistenArt);
begin
  if AArt in [olaOrteFuerAllePersonen, olaNamenFuerAllePersonen] then
  begin
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Form1.aus1Click(nil);
  end;
end;

function LegacyOrtslistenModus(AModus: TOrtslistenModus): string;
begin
  case AModus of
    olmOrteFuerName: Result := 'OLPN';
    olmOrteAllePersonen: Result := 'OLAP';
    olmNamenFuerOrt: Result := 'NLBO';
  else
    Result := 'NLAP';
  end;
end;

procedure TOrtslistenDruckPort.SetzeDruckmodus(AModus: TOrtslistenModus);
begin
  gModus := LegacyOrtslistenModus(AModus);
  if AModus = olmOrteAllePersonen then
    Form5.Caption := 'Ortsliste (alle Personen)'
  else if AModus = olmNamenAllePersonen then
    Form5.Caption := 'Namensliste (alle Personen)';
end;

function TOrtslistenDruckPort.PersonenAnzahl: Integer;
begin
  Result := DataModule2.OrtslistenPersonenAnzahl;
end;

procedure TOrtslistenDruckPort.ZeigeKeinePersonenMeldung;
begin
  ShowMessage('Keine Daten verf' + #252 + 'gbar.');
end;

procedure TOrtslistenDruckPort.StelleBezugspersonWiederHer(
  APersonNummer: Integer);
begin
  DataModule2.tblPersonen.FindKey([APersonNummer]);
end;

function TOrtslistenDruckPort.FrageOrt(const ATitel: string;
  var AOrt: string): Boolean;
begin
  Result := InputQuery(ATitel, '', AOrt);
end;

procedure TOrtslistenDruckPort.AktualisiereHostNachAbfrage;
begin
  Form1.Refresh;
  if Form1.pagWert1.PageCount <> 2 then
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
end;

procedure TOrtslistenDruckPort.SetzeDruckkontext(AModus: TOrtslistenModus;
  const ATitel: string);
begin
  gStrWert1 := ATitel;
  if AModus = olmOrteAllePersonen then
    Form5.Caption := 'Ortsliste (alle Personen)'
  else if AModus = olmOrteFuerName then
    Form5.Caption := ATitel
  else if (AModus = olmNamenAllePersonen) and
          (ATitel = 'Namensliste (alle Personen) ') then
    Form5.Caption := 'Namensliste (alle Personen)';
end;

procedure TOrtslistenDruckPort.SetzeUntertitel(const AUntertitel: string);
begin
  gUntertitel := AUntertitel;
end;

function TOrtslistenDruckPort.SammleOrtsOderNamensliste(
  const ANameOderOrt: string;
  AAllePersonen, AOrtsliste: Boolean): TStringList;
begin
  Result := DataModule2.SammleOrtsliste(ANameOderOrt, AAllePersonen, AOrtsliste);
end;

procedure TOrtslistenDruckPort.SetzeSanduhr;
begin
  Screen.Cursor := crHourGlass;
end;

procedure TOrtslistenDruckPort.SchreibeBerichtsdaten(AZeilen: TStrings);
begin
  DataModule2.SchreibeOrtsliste(AZeilen);
  FZeilen.Assign(AZeilen);
end;

procedure TOrtslistenDruckPort.SetzeBerichtsspalten(ASpalten: Integer);
begin
  Form15.SetzeQuellenlisteSpalten(ASpalten);
end;

function TOrtslistenDruckPort.NamenslistenSpalten: Integer;
begin
  Result := 3;
  if Form16.btnA3.Caption = 'A 4' then
    Result := 4;
end;

procedure TOrtslistenDruckPort.BereiteVorschauVor(const ATitel: string);
begin
  ListenberichtVorbereiten(ATitel, '');
  Form16.BereiteListenVorschauVor(ATitel, FZeilen);
end;

procedure TOrtslistenDruckPort.OeffneListenberichtDaten;
begin
  DataModule2.OeffneListenberichtDaten;
end;

procedure TOrtslistenDruckPort.ZeigeKeineNamenMeldung(const AOrt: string);
begin
  ShowMessage('Keine Namen f' + #252 + 'r "' + AOrt + '" gefunden.');
end;

procedure TOrtslistenDruckPort.SetzeStandardCursor;
begin
  Screen.Cursor := crDefault;
end;

procedure OrtslistenDruckbefehlAusfuehren(AArt: TOrtslistenArt;
  const AAusgewaehlterName: string);
var
  port: IOrtslistenDruckPort;
  dienst: TOrtslistenDruckDienst;
  viewModel: TOrtslistenDruckViewModel;
  ergebnis: TOrtslistenDruckErgebnis;
begin
  port := TOrtslistenDruckPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TOrtslistenDruckDienst.Create(port);
    viewModel := TOrtslistenDruckViewModel.Create(dienst);
    ergebnis := viewModel.Druckbefehl(AArt, AAusgewaehlterName);
    if ergebnis = oldeVorschauVorbereitet then
      Form16.Show;
  finally
    viewModel.Free;
    dienst.Free;
    port := nil;
  end;
end;

procedure ProbandennameDruckbefehlAusfuehren(const AAusgewaehlterName: string);
begin
  if gModus = 'OLAP' then
    OrtslistenDruckbefehlAusfuehren(olaOrteFuerAllePersonen, '')
  else
    OrtslistenDruckbefehlAusfuehren(olaOrteFuerName, AAusgewaehlterName);
end;

procedure NamenslisteOrtDruckbefehlAusfuehren;
begin
  if gModus = 'NLAP' then
    OrtslistenDruckbefehlAusfuehren(olaNamenFuerAllePersonen, '')
  else
    OrtslistenDruckbefehlAusfuehren(olaNamenFuerOrt, '');
end;

procedure AllePersonenNamenslisteDruckbefehlAusfuehren;
begin
  OrtslistenDruckbefehlAusfuehren(olaNamenFuerAllePersonen, '');
end;

procedure AllePersonenOrtslisteDruckbefehlAusfuehren;
begin
  OrtslistenDruckbefehlAusfuehren(olaOrteFuerAllePersonen, '');
end;

end.
