unit AHNQuellenlisteDruckKomposition;

interface

procedure QuellenlisteDruckbefehlAusfuehren;

implementation

uses
  Forms, Controls, Dialogs, AHNGlobals, AHNDatenmodul, AHNZentralerBericht,
  AHNListenvorschauKomposition, AHNQuellenlisteDruckDienst,
  AHNQuellenlisteDruckVM;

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
  Form15.SetzeQuellenlisteSpalten(1);
  ListenberichtVorbereiten(gStrWert1, gUntertitel);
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
  port := TQuellenlisteDruckPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TQuellenlisteDruckDienst.Create(port);
    viewModel := TQuellenlisteDruckViewModel.Create(dienst);
    viewModel.Druckbefehl;
  finally
    viewModel.Free;
    dienst.Free;
    port := nil;
  end;
end;

end.
