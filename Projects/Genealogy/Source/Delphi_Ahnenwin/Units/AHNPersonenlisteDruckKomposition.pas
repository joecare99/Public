unit AHNPersonenlisteDruckKomposition;

interface

uses AHNPersonenlisteVertrag;

procedure PersonenlisteDruckbefehlAusfuehren(APersonenlistenArt: TPersonenlistenArt);

implementation

uses
  SysUtils, Forms, Controls, Dialogs, Graphics, StdCtrls, QRCtrls, AHNGlobals, AHNDatenmodul,
  AHNHauptfenster, AHNFokoVergleichParameter, AHNZentralerBericht,
  AHNDruckvorschau, AHNPersonenlisteDruckDienst, AHNPersonenlisteDruckVM;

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
begin
  DataModule2.ScannePersonenliste(APersonenlistenArt, AOptionen, AFortschritt,
    ARasterZeilen);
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
  Form1.BearbeitenFrame.grdListe.RowCount := 1;
  Form1.BearbeitenFrame.grdListe.Cells[1, 0] := 'Einzelpersonen';
end;

procedure TPersonenlistenAnsichtPort.Fortschritt(ANummer: Integer);
begin
  Form1.BearbeitenFrame.lblWert18.Caption := IntToStr(ANummer);
  Form1.BearbeitenFrame.lblWert18.Refresh;
end;

procedure TPersonenlistenAnsichtPort.SchliesseFortschritt;
begin
  Form1.BearbeitenFrame.lblWert18.Visible := False;
  Form1.BearbeitenFrame.lblWert19.Visible := False;
end;

procedure TPersonenlistenAnsichtPort.ZeigeKeineDaten;
begin
  ShowMessage('Keine Daten verf' + #252 + 'gbar.');
end;

procedure TPersonenlistenAnsichtPort.ZeigeEinzelpersonen(
  const ARasterZeilen: TPersonenlistenRaster);
var
  i: Integer;
begin
  Form1.BearbeitenFrame.grdListe.RowCount := Length(ARasterZeilen) + 1;
  for i := 0 to High(ARasterZeilen) do
  begin
    Form1.BearbeitenFrame.grdListe.Cells[0, i + 1] := ARasterZeilen[i].Name;
    Form1.BearbeitenFrame.grdListe.Cells[1, i + 1] := ARasterZeilen[i].Nummer;
  end;
  Form1.BearbeitenFrame.grdListe.Visible := True;
end;

procedure TPersonenlistenAnsichtPort.ZeigeKeineTreffer;
begin
  ShowMessage('Keine Treffer gefunden.');
end;

procedure TPersonenlistenAnsichtPort.BereiteBerichtVor(
  APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
var
  titel, untertitel: string;
begin
  Form16.sbtWert3.Visible := True;
  Form16.sbtWert6.Visible := False;
  Form1.BearbeitenFrame.lblWert19.Caption := 'Mehrfach-Eintr.ermitt. ';
  Form1.QRDefault;
  titel := 'Doppel-/Mehrfach-Eintr' + #228 + 'ge';
  untertitel := '(Name, Vorname' + ADuplikatFilter + ' gleich.)';
  Form15.RichteListenberichtEin(DataModule2.tblAusgabeZeilen, titel, untertitel);
  Form15.qrpWert1.Page.Columns := 1;
  Form15.qrlWert2.Caption := untertitel;
  Form15.qrtWert1.Font.Name := 'Arial';
  Form15.qrtWert2.Font.Name := 'Arial';
  Form15.qrtWert1.Font.Size := 10;
  Form15.qrtWert2.DataSet := nil;
  Form15.qrtWert1.Left := 10;
  Form15.qrtWert1.Width := 258;
  Form15.qrtWert2.Left := 0;
  Form15.qrtWert2.Width := 0;
end;

procedure PersonenlisteDruckbefehlAusfuehren(
  APersonenlistenArt: TPersonenlistenArt);
var
  daten: IPersonenlistenDaten;
  ansicht: IPersonenlistenAnsicht;
  dienst: TPersonenlisteDruckDienst;
  viewModel: TPersonenlisteDruckViewModel;
begin
  daten := TPersonenlistenDatenPort.Create;
  ansicht := TPersonenlistenAnsichtPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TPersonenlisteDruckDienst.Create(daten, ansicht);
    viewModel := TPersonenlisteDruckViewModel.Create(dienst);
    viewModel.Druckbefehl(APersonenlistenArt);
  finally
    viewModel.Free;
    dienst.Free;
    ansicht := nil;
    daten := nil;
  end;
end;

end.
