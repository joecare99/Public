unit AHNPersonenlisteDruckKomposition;

interface

uses AHNPersonenlisteVertrag;

procedure PersonenlisteDruckbefehlAusfuehren(APersonenlistenArt: TPersonenlistenArt);

implementation

uses
  SysUtils, Forms, Controls, Dialogs, Graphics, StdCtrls, AHNGlobals, AHNDatenmodul,
  AHNHauptfenster, AHNFokoVergleichParameter, AHNDruckvorschau, AHNAusgabezeilenVorschau,
  AHNPersonenlisteDruckDienst, AHNPersonenlisteDruckVM, AHNTabellenLeerlauf;

type
  TPersonenlistenDatenPort = class(TInterfacedObject, IPersonenlistenDaten)
  public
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

  TPersonenlistenAnsichtPort = class(TInterfacedObject, IPersonenlistenAnsicht)
  private
    FTitel, FUntertitel: string;
  public
    function BereiteVor(APersonenlistenArt: TPersonenlistenArt;
      out AOptionen: TPersonenlistenOptionen;
      out ADuplikatFilter: string): Boolean;
    procedure BereiteFortschrittVor(APersonenlistenArt: TPersonenlistenArt);
    procedure Fortschritt(ANummer: Integer);
    procedure SchliesseFortschritt;
    procedure ZeigeKeineDaten;
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    procedure ZeigeKeineTreffer;
    procedure BereiteBerichtVor(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
  end;

function TPersonenlistenDatenPort.PersonenAnzahl: Integer;
begin
  Result := DataModule2.PersonenlistenAnzahl;
end;

function TPersonenlistenDatenPort.BereiteScanVor: Integer;
begin
  Result := DataModule2.BereitePersonenlistenScanVor;
end;

procedure TPersonenlistenDatenPort.Scanne(APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  out ARasterZeilen: TPersonenlistenRaster);
var
  Duplikate: IPersonenlistenDuplikatVerarbeitung;
begin
  if APersonenlistenArt = plaMehrfachEintraege then
    Duplikate := TPersonenlistenDuplikatVerarbeitung.Create;
  DataModule2.ScannePersonenliste(APersonenlistenArt, AOptionen, AFortschritt,
    PersonenlistenOptionenText, EinzelpersonenText, Duplikate, ARasterZeilen);
end;

procedure TPersonenlistenDatenPort.SchliesseScan(APersonenNummer: Integer);
begin
  DataModule2.SchliessePersonenlistenScan(APersonenNummer);
end;

function TPersonenlistenDatenPort.BerichtZeilenAnzahl: Integer;
begin
  Result := DataModule2.BerichtZeilenAnzahl;
end;

procedure TPersonenlistenDatenPort.OeffneBerichtsdaten;
begin
  DataModule2.OeffneBerichtsdaten;
end;

function TPersonenlistenAnsichtPort.BereiteVor(
  APersonenlistenArt: TPersonenlistenArt;
  out AOptionen: TPersonenlistenOptionen;
  out ADuplikatFilter: string): Boolean;
begin
  Result := True;
  AOptionen := [];
  ADuplikatFilter := '';
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
  Form1.aus1Click(nil);
  Form1.speich1;

  if APersonenlistenArt = plaEinzelpersonen then
  begin
    gModus := 'Einz';
    Exit;
  end;

  gModus := 'Dopp';
  gIntWert140 := 0;
  gIntWert141 := 0;
  gIntWert142 := 0;
  gIntWert143 := 0;
  gIntWert144 := 0;
  gIntWert145 := 0;
  gIntWert146 := 0;
  gIntWert147 := 0;
  gIntWert148 := 0;
  gIntWert149 := 0;
  gIntWert150 := 0;
  gStrTextWert117 := '';
  Form35.ShowModal;
  if gIntWert150 <> 1 then
  begin
    Result := False;
    Exit;
  end;

  if gIntWert140 = 1 then Include(AOptionen, ploGeburtsjahr);
  if gIntWert141 = 1 then Include(AOptionen, ploGeburtsort);
  if gIntWert142 = 1 then Include(AOptionen, ploTaufjahr);
  if gIntWert143 = 1 then Include(AOptionen, ploTaufort);
  if gIntWert144 = 1 then Include(AOptionen, ploSterbejahr);
  if gIntWert145 = 1 then Include(AOptionen, ploSterbeort);
  if gIntWert146 = 1 then Include(AOptionen, ploBestattungsjahr);
  if gIntWert147 = 1 then Include(AOptionen, ploBestattungsort);
  if gIntWert148 = 1 then Include(AOptionen, ploBeruf);
  if gIntWert149 = 1 then Include(AOptionen, ploIDNR);
  ADuplikatFilter := gStrTextWert117;
end;

procedure TPersonenlistenAnsichtPort.BereiteFortschrittVor(
  APersonenlistenArt: TPersonenlistenArt);
begin
  if APersonenlistenArt = plaEinzelpersonen then
    Form1.BearbeitenFrame.lblWert19.Caption := 'Einzelpers.ermitt. '
  else
    Form1.BearbeitenFrame.lblWert19.Caption := 'Mehrfach-Eintr.ermitt. ';
  Form1.lab18ein;
  Form1.BearbeitenFrame.BereitePersonenlistenRasterVor;
end;

procedure TPersonenlistenAnsichtPort.Fortschritt(ANummer: Integer);
begin
  Form1.BearbeitenFrame.SetzeFortschrittswert(IntToStr(ANummer));
end;

procedure TPersonenlistenAnsichtPort.SchliesseFortschritt;
begin
  Form1.BearbeitenFrame.VerbergeFortschritt;
end;

procedure TPersonenlistenAnsichtPort.ZeigeKeineDaten;
begin
  ShowMessage('Keine Daten verf' + #252 + 'gbar.');
end;

procedure TPersonenlistenAnsichtPort.ZeigeEinzelpersonen(
  const ARasterZeilen: TPersonenlistenRaster);
begin
  Form1.BearbeitenFrame.ZeigeEinzelpersonen(ARasterZeilen);
end;

procedure TPersonenlistenAnsichtPort.ZeigeKeineTreffer;
begin
  ShowMessage('Keine Treffer gefunden.');
end;

procedure TPersonenlistenAnsichtPort.BereiteBerichtVor(
  APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
begin
  DruckvorschauForm.sbtWert3.Visible := True;
  DruckvorschauForm.sbtWert6.Visible := False;
  Form1.BearbeitenFrame.lblWert19.Caption := 'Mehrfach-Eintr.ermitt. ';
  DruckvorschauForm.SetzeVorschaustandard;
  FTitel := 'Doppel-/Mehrfach-Eintr' + #228 + 'ge';
  FUntertitel := '(Name, Vorname' + ADuplikatFilter + ' gleich.)';
end;

procedure PersonenlisteDruckbefehlAusfuehren(
  APersonenlistenArt: TPersonenlistenArt);
var
  daten: IPersonenlistenDaten;
  ansicht: IPersonenlistenAnsicht;
  ansichtObjekt: TPersonenlistenAnsichtPort;
  dienst: TPersonenlisteDruckDienst;
  viewModel: TPersonenlisteDruckViewModel;
begin
  BeginneProgrammarbeit;
  try
  if (APersonenlistenArt = plaMehrfachEintraege) and
    ((DruckvorschauForm = nil) or DruckvorschauForm.Visible) then
    raise Exception.Create('Die Druckvorschau ist nicht verfuegbar.');
  daten := TPersonenlistenDatenPort.Create;
  ansichtObjekt := TPersonenlistenAnsichtPort.Create;
  ansicht := ansichtObjekt;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TPersonenlisteDruckDienst.Create(daten, ansicht);
    viewModel := TPersonenlisteDruckViewModel.Create(dienst);
    if viewModel.Druckbefehl(APersonenlistenArt) = pldeBerichtVorbereitet then
    begin
      BereiteAusgabezeilenVorschauVor(DruckvorschauForm,
        DataModule2.AusgabeZeilenDataSet, ansichtObjekt.FTitel,
        ansichtObjekt.FUntertitel);
      DruckvorschauForm.Show;
    end;
  finally
    viewModel.Free;
    dienst.Free;
    ansicht := nil;
    daten := nil;
  end;
  finally
    BeendeProgrammarbeit;
  end;
end;

end.
