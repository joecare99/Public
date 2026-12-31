unit AHNFamilienblattDruckKomposition;

interface

procedure FamilienblattDruckbefehlAusfuehren;

implementation

uses
  SysUtils, Dialogs, Graphics, AHNGlobals, AHNDatenmodul, AHNHauptfenster,
  AHNFamilienblattParameter, AHNDruckvorschau,
  AHNFamilienblattDruckDienst, AHNFamilienblattDruckVM,
  AHNInterneBerichtOptionen, AHNTabellenLeerlauf;

type
  TFamilienblattDruckDatenPort = class(TInterfacedObject,
    IFamilienblattDruckDaten)
  public
    procedure BereiteQuellenVor;
    function PersonenAnzahl: Integer;
  end;

  TFamilienblattDruckAnsichtPort = class(TInterfacedObject,
    IFamilienblattDruckAnsicht)
  private
    FPersonenbild: TPicture;
    FSchrift: TFont;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetzeDruckkontext;
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure AktivierePersonenregister;
    procedure SetzeBerichtstitel;
    function ZeigeParameter: Boolean;
    procedure BereiteBerichtVor;
    procedure BereiteVorschauVor;
    procedure FinalisiereBerichtlayout;
    procedure LadeBilder;
  end;

constructor TFamilienblattDruckAnsichtPort.Create;
begin
  inherited Create;
  FPersonenbild := TPicture.Create;
  FSchrift := TFont.Create;
end;

destructor TFamilienblattDruckAnsichtPort.Destroy;
begin
  FPersonenbild.Free;
  FSchrift.Free;
  inherited Destroy;
end;

procedure TFamilienblattDruckDatenPort.BereiteQuellenVor;
begin
  DataModule2.BereiteFamilienblattQuellenVor;
end;

function TFamilienblattDruckDatenPort.PersonenAnzahl: Integer;
begin
  Result := DataModule2.FamilienblattPersonenAnzahl;
end;

procedure TFamilienblattDruckAnsichtPort.SetzeDruckkontext;
begin
  gModus := 'famb';
  gStrTextWert114 := '';
  gStrTextWert15 := '';
  gStrTextWert16 := '';
  gStrTextWert17 := '';
  gStrTextWert110 := '';
  gStrTextWert111 := '';
  gStrTextWert112 := '';
  Form1.aus1.Click;
end;

procedure TFamilienblattDruckAnsichtPort.SpeicherePerson;
begin
  Form1.speich1;
end;

procedure TFamilienblattDruckAnsichtPort.ZeigeKeineDaten;
begin
  ShowMessage('Keine Daten verf' + #252 + 'gbar.');
end;

procedure TFamilienblattDruckAnsichtPort.AktivierePersonenregister;
begin
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
end;

procedure TFamilienblattDruckAnsichtPort.SetzeBerichtstitel;
begin
  gStrWert1 := 'Familienblatt';
  gUntertitel := '';
end;

function TFamilienblattDruckAnsichtPort.ZeigeParameter: Boolean;
begin
  FPersonenbild.Assign(Form1.BearbeitenFrame.imgPersonenbild.Picture);
  Form17.BindeDaten(DataModule2.AusgabeZeilenDataSet,
    DataModule2.Personen2DataSet, DataModule2.Personen7DataSet,
    DataModule2.PersonenDataSet, DataModule2.Ehen2DataSet,
    DataModule2.Ehen3DataSet, DataModule2.Ehen4DataSet,
    DataModule2.GedcomQuellenTitelDataSet, DataModule2.AdoptionenDataSet,
    DataModule2.OrteDataSet);
  Result := Form17.ShowModal <> 2;
end;

procedure TFamilienblattDruckAnsichtPort.BereiteBerichtVor;
begin
  FSchrift.Assign(DruckvorschauForm.VorschauSchrift);
  FSchrift.Size := Form1.BearbeitenFrame.memKommentar.Font.Size;
end;

procedure TFamilienblattDruckAnsichtPort.BereiteVorschauVor;
begin
  DruckvorschauForm.BereiteFamilienblattVorschauVor(gStrWert1,
    gUntertitel, Form17.FamilienblattZeilen, FSchrift, FPersonenbild.Graphic);
  ZeigeInterneBerichtOptionen(DruckvorschauForm, Form1.Familienblatt2Click);
  DruckvorschauForm.Show;
end;

procedure TFamilienblattDruckAnsichtPort.FinalisiereBerichtlayout;
begin
end;

procedure TFamilienblattDruckAnsichtPort.LadeBilder;
begin
  if not Form17.chkBilder.Checked then
    FPersonenbild.Assign(nil);
end;

procedure FamilienblattDruckbefehlAusfuehren;
var
  daten: IFamilienblattDruckDaten;
  ansicht: IFamilienblattDruckAnsicht;
  dienst: TFamilienblattDruckDienst;
  viewModel: TFamilienblattDruckViewModel;
begin
  BeginneProgrammarbeit;
  try
  daten := TFamilienblattDruckDatenPort.Create;
  ansicht := TFamilienblattDruckAnsichtPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TFamilienblattDruckDienst.Create(daten, ansicht);
    viewModel := TFamilienblattDruckViewModel.Create(dienst);
    viewModel.Druckbefehl;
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
