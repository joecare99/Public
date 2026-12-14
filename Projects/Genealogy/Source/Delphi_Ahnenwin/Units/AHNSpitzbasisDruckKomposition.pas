unit AHNSpitzbasisDruckKomposition;

interface

uses AHNSpitzbasisVertrag;

procedure SpitzbasisDruckbefehlAusfuehren(AArt: TSpitzbasisArt);

implementation

uses
  SysUtils, Classes, Forms, Controls, Dialogs, StdCtrls, Graphics, QRCtrls,
  AHNGlobals, AHNDatenmodul,
  AHNHelpers, AHNHauptfenster, AHNZentralerBericht, AHNDruckvorschau,
  AHNSpitzbasisDruckDienst, AHNSpitzbasisDruckVM;

type
  TSpitzbasisDatenPort = class(TInterfacedObject, ISpitzbasisDaten)
  public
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

  TSpitzbasisAnsichtPort = class(TInterfacedObject, ISpitzbasisAnsicht)
  private
    FAktuellesLabel: string;
  public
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

function TSpitzbasisDatenPort.PersonenAnzahl: Integer;
begin
  Result := DataModule2.SpitzbasisPersonenAnzahl;
end;

function TSpitzbasisDatenPort.ProbandHatEltern: Boolean;
begin
  Result := DataModule2.SpitzbasisProbandHatEltern;
end;

function TSpitzbasisDatenPort.Jahresfilter: Integer;
begin
  Result := gJahresFilter;
end;

procedure TSpitzbasisDatenPort.BereiteScanVor(AArt: TSpitzbasisArt;
  AJahresfilter: Integer; out AGesamt: Integer);
begin
  DataModule2.BereiteSpitzbasisScanVor(
    AArt = sbaProbandenSpitzenAhnen, AJahresfilter, AGesamt);
end;

procedure TSpitzbasisDatenPort.Scanne(AArt: TSpitzbasisArt;
  AGesamt: Integer; const AFortschritt: ISpitzbasisFortschritt);
begin
  DataModule2.ScanneSpitzbasis(AArt, AGesamt, AFortschritt);
end;

procedure TSpitzbasisDatenPort.StelleScanIndizesZurueck;
begin
  DataModule2.StelleSpitzbasisScanIndizesZurueck;
end;

procedure TSpitzbasisDatenPort.SchliesseScan(AScanErfolgreich: Boolean);
begin
  DataModule2.SchliesseSpitzbasisScan(AScanErfolgreich);
end;

procedure TSpitzbasisDatenPort.OeffneBerichtsdaten(AArt: TSpitzbasisArt);
begin
  DataModule2.OeffneSpitzbasisBerichtsdaten(AArt);
end;

procedure TSpitzbasisAnsichtPort.Fortschritt(AAktuell, AGesamt: Integer);
begin
  if AGesamt > 0 then
    Form1.BearbeitenFrame.lblWert18.Caption := IntToStr(Round(AAktuell / AGesamt * 100)) + ' %'
  else
    Form1.BearbeitenFrame.lblWert18.Caption := '0 %';
  Form1.BearbeitenFrame.lblWert18.Refresh;
end;

procedure TSpitzbasisAnsichtPort.SpeicherePerson;
begin
  Form1.speich1;
end;

procedure TSpitzbasisAnsichtPort.ZeigeKeineDaten;
begin
  ShowMessage('Keine Daten verf' + #252 + 'gbar.');
end;

procedure TSpitzbasisAnsichtPort.ZeigeKeineVorfahren;
begin
  ShowMessage('Keine Vorfahren gefunden.');
end;

procedure TSpitzbasisAnsichtPort.SetzeProbandenModus;
begin
  gModus := 'Sppr';
end;

function TSpitzbasisAnsichtPort.ErmittleProbandenVorfahren: Boolean;
begin
  Form1.vorf_erm2(StrToInt(Form1.BearbeitenFrame.dbtNummer.Field.AsString),
    Form1.BearbeitenFrame.dbtNummer.Field.AsString, gIntWert121);
  Result := gIntWert121 <> 1;
  gIntWert121 := 0;
end;

procedure TSpitzbasisAnsichtPort.BereiteListenKontextVor(
  AArt: TSpitzbasisArt);
begin
  if Form1.pagWert1.PageCount <> 2 then
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
  gUntertitel := '';
  case AArt of
    sbaAlleSpitzenAhnen:
      begin
        gStrWert1 := 'Spitzen-Ahnen (d.h.keine Eltern gefunden)';
        FAktuellesLabel := 'Spitzenahnen erm.';
        gModus := 'basa';
      end;
    sbaProbandenSpitzenAhnen:
      begin
        gStrWert1 := 'Spitzen-Ahnen von ' +
          AHNHelpers.UmlautObercase(DataModule2.tblPersonenName.AsString) + ' ' +
          DataModule2.tblPersonenVornamen.AsString;
        FAktuellesLabel := 'Spitzenahnen erm.';
      end;
  else
    begin
      gStrWert1 := 'Basis-Ahnen (d.h. keine (eheliche) Verbindung gefunden und mindestens 50 Jahre alt)';
      FAktuellesLabel := 'Basis-Ahnen erm.';
      gModus := 'basa';
    end;
  end;
  Form1.BearbeitenFrame.lblWert19.Caption := FAktuellesLabel;
end;

procedure TSpitzbasisAnsichtPort.BereiteFortschrittVor(AArt: TSpitzbasisArt);
begin
  gIntWert130 := 1;
  Form1.lab18ein;
  Form1.BearbeitenFrame.lblWert18.Caption := '0 %';
  Form1.BearbeitenFrame.lblWert18.Refresh;
end;

procedure TSpitzbasisAnsichtPort.SchliesseFortschritt;
begin
  Form1.BearbeitenFrame.lblWert18.Visible := False;
  Form1.BearbeitenFrame.lblWert19.Visible := False;
  gIntWert130 := 0;
end;

procedure TSpitzbasisAnsichtPort.ZeigeJahresfilter;
begin
  if gJahresFilter > 1 then
    Form1.BearbeitenFrame.dbtNummer.Color := $00FFFF;
end;

procedure TSpitzbasisAnsichtPort.BereiteBerichtVor(AArt: TSpitzbasisArt);
begin
  Form16.ZeigeListenwerkzeuge;
  Form1.QRDefault;
  Form15.qrmWert1.Lines.Clear;
  Form15.qrpWert1.DataSet := DataModule2.tblAlphabetListe;
  Form15.qrtWert1.DataSet := DataModule2.tblAlphabetListe;
  Form15.qrtWert2.DataSet := DataModule2.tblAlphabetListe;
  Form15.qrtWert1.DataField := 'namvorn';
  Form15.qrtWert2.DataField := 'kn';
  Form15.qrtWert1.Alignment := taLeftJustify;
  Form15.qrtWert2.Alignment := taRightJustify;
  Form15.qrtWert1.AutoSize := True;
  Form15.qrtWert1.Font.Size := 8;
  Form15.qrtWert2.Font.Size := 8;
  Form15.qrtWert1.Left := 55;
  Form15.qrtWert1.Width := 700;
  Form15.qrtWert2.Left := 10;
  Form15.qrtWert2.Width := 40;
  Form15.qrlWert1.Caption := gStrWert1;
  Form15.qrbWert1.Height := 32;
  if AArt = sbaBasisAhnen then
    Form15.qrlWert3.Caption := 'Basis-Ahnen'
  else
    Form15.qrlWert3.Caption := 'Spitzen-Ahnen';
  if gUntertitel <> '' then
    Form15.qrlWert2.Caption := gUntertitel;
  Form15.qrpWert1.Page.Columns := 1;
end;

procedure TSpitzbasisAnsichtPort.FinalisiereBericht;
begin
  Form15.qrtWert1.Font.Size := 10;
  Form15.qrtWert2.Font.Size := 10;
end;

procedure SpitzbasisDruckbefehlAusfuehren(AArt: TSpitzbasisArt);
var
  daten: ISpitzbasisDaten;
  ansicht: ISpitzbasisAnsicht;
  dienst: TSpitzbasisDruckDienst;
  viewModel: TSpitzbasisDruckViewModel;
begin
  daten := TSpitzbasisDatenPort.Create;
  ansicht := TSpitzbasisAnsichtPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TSpitzbasisDruckDienst.Create(daten, ansicht);
    viewModel := TSpitzbasisDruckViewModel.Create(dienst);
    viewModel.Druckbefehl(AArt);
  finally
    viewModel.Free;
    dienst.Free;
    ansicht := nil;
    daten := nil;
  end;
end;

end.
