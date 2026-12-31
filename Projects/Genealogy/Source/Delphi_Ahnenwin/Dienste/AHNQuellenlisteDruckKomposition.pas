unit AHNQuellenlisteDruckKomposition;

interface

procedure QuellenlisteDruckbefehlAusfuehren;

implementation

uses
  SysUtils, Forms, Controls, Dialogs, AHNGlobals, AHNDatenmodul,
  AHNDruckvorschau, AHNAusgabezeilenVorschau, AHNQuellenlisteDruckDienst,
  AHNQuellenlisteDruckVM, AHNTabellenLeerlauf;

type
  TQuellenlisteDruckPort = class(TInterfacedObject, IQuellenlisteDruckPort)
  public
    procedure SetzeDruckkontext;
    procedure SetzeSanduhr;
    function ErzeugeQuellenliste: Boolean;
    procedure ZeigeKeineQuellenMeldung;
    procedure BereiteVorschauVor;
    procedure OeffneListenberichtDaten;
    procedure SetzeStandardCursor;
  end;

procedure TQuellenlisteDruckPort.SetzeDruckkontext;
begin
  gModus := 'QL';
  gStrWert1 := 'Quellenliste';
  gUntertitel := '';
end;

procedure TQuellenlisteDruckPort.SetzeSanduhr;
begin
  Screen.Cursor := crHourGlass;
end;

function TQuellenlisteDruckPort.ErzeugeQuellenliste: Boolean;
begin
  Result := DataModule2.ErzeugeQuellenliste;
end;

procedure TQuellenlisteDruckPort.ZeigeKeineQuellenMeldung;
begin
  ShowMessage('Keine Quellenangaben verf' + #252 + 'gbar.');
end;

procedure TQuellenlisteDruckPort.BereiteVorschauVor;
begin
  DruckvorschauForm.SetzeVorschaustandard;
end;

procedure TQuellenlisteDruckPort.OeffneListenberichtDaten;
begin
  DataModule2.OeffneListenberichtDaten;
end;

procedure TQuellenlisteDruckPort.SetzeStandardCursor;
begin
  Screen.Cursor := crDefault;
end;

procedure QuellenlisteDruckbefehlAusfuehren;
var
  port: IQuellenlisteDruckPort;
  dienst: TQuellenlisteDruckDienst;
  viewModel: TQuellenlisteDruckViewModel;
begin
  BeginneProgrammarbeit;
  try
  if (DruckvorschauForm = nil) or DruckvorschauForm.Visible then
    raise Exception.Create('Die Druckvorschau ist nicht verfuegbar.');
  port := TQuellenlisteDruckPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TQuellenlisteDruckDienst.Create(port);
    viewModel := TQuellenlisteDruckViewModel.Create(dienst);
    if viewModel.Druckbefehl = qldeVorschauVorbereitet then
    begin
      BereiteAusgabezeilenVorschauVor(DruckvorschauForm,
        DataModule2.AusgabeZeilenDataSet, gStrWert1, gUntertitel);
      DruckvorschauForm.Show;
    end;
  finally
    Screen.Cursor := crDefault;
    viewModel.Free;
    dienst.Free;
    port := nil;
  end;
  finally
    BeendeProgrammarbeit;
  end;
end;

end.
