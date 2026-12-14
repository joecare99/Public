unit AHNGlobaleSucheDruckKomposition;

interface

procedure GlobaleSucheDruckbefehlAusfuehren;

implementation

uses
  DB, Dialogs, AHNGlobals, AHNDatenmodul,
  AHNZentralerBericht, AHNDruckvorschau, AHNGlobaleSucheDruckDienst,
  AHNGlobaleSucheDruckVM;

type
  TGlobaleSucheDruckPort = class(TInterfacedObject, IGlobaleSucheDruckPort)
  public
    procedure SetzeDruckmodus;
    function Trefferzahl: Integer;
    procedure ZeigeMeldung(const AText: string);
    function FrageBerichtstitel(const ATitel, APrompt: string;
      var AWert: string): Boolean;
    procedure MerkeBerichtstitel(const ATitel, AUntertitel: string);
    function Druckdaten: TDataSet;
    procedure RichteBerichtEin(ADataSet: TDataSet);
    procedure OeffneDruckdaten;
    procedure SetzeBerichtskopf(const ATitel, AUntertitel: string);
    procedure BereiteVorschauVor;
  end;

procedure TGlobaleSucheDruckPort.SetzeDruckmodus;
begin
  gModus := 'Over';
end;

function TGlobaleSucheDruckPort.Trefferzahl: Integer;
begin
  Result := DataModule2.GlobaleSuchergebnisseAnzahl;
end;

procedure TGlobaleSucheDruckPort.ZeigeMeldung(const AText: string);
begin
  ShowMessage(AText);
end;

function TGlobaleSucheDruckPort.FrageBerichtstitel(const ATitel,
  APrompt: string; var AWert: string): Boolean;
begin
  Result := InputQuery(ATitel, APrompt, AWert);
end;

function TGlobaleSucheDruckPort.Druckdaten: TDataSet;
begin
  Result := DataModule2.GlobaleSuchergebnisseDaten;
end;

procedure TGlobaleSucheDruckPort.RichteBerichtEin(ADataSet: TDataSet);
begin
  Form15.RichteGlobaleSucheEin(ADataSet);
end;

procedure TGlobaleSucheDruckPort.OeffneDruckdaten;
begin
  DataModule2.OeffneGlobaleSuchergebnisse;
end;

procedure TGlobaleSucheDruckPort.MerkeBerichtstitel(const ATitel,
  AUntertitel: string);
begin
  gStrWert1 := ATitel;
  gUntertitel := AUntertitel;
end;

procedure TGlobaleSucheDruckPort.SetzeBerichtskopf(const ATitel,
  AUntertitel: string);
begin
  Form15.SetzeGlobaleSucheKopf(ATitel, AUntertitel);
end;

procedure TGlobaleSucheDruckPort.BereiteVorschauVor;
begin
  Form16.BereiteGlobaleSucheVorschauVor;
end;

procedure GlobaleSucheDruckbefehlAusfuehren;
var
  port: IGlobaleSucheDruckPort;
  dienst: TGlobaleSucheDruckDienst;
  viewModel: TGlobaleSucheDruckViewModel;
begin
  port := TGlobaleSucheDruckPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TGlobaleSucheDruckDienst.Create(port);
    viewModel := TGlobaleSucheDruckViewModel.Create(dienst);
    viewModel.Druckbefehl;
  finally
    viewModel.Free;
    dienst.Free;
    port := nil;
  end;
end;

end.
