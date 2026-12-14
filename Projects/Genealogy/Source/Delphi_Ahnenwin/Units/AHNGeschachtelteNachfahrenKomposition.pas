unit AHNGeschachtelteNachfahrenKomposition;

interface

procedure GeschachtelteNachfahrenBefehlAusfuehren;

implementation

uses
  SysUtils, Forms, Dialogs, AHNGlobals, AHNDatenmodul, AHNHauptfenster,
  AHNZentralerBericht, AHNDruckvorschau,
  AHNGeschachtelteNachfahrenVertrag, AHNGeschachtelteNachfahrenDienst,
  AHNGeschachtelteNachfahrenVM;

type
  TGeschachtelteNachfahrenDatenPort = class(TInterfacedObject,
    IGeschachtelteNachfahrenDaten)
  public
    function PersonenAnzahl: Integer;
    function StartNummer: Integer;
    function StartGeschlecht: string;
    function Jahresfilter: Integer;
    procedure BereiteJahresfilterVor(AJahr: Integer);
    procedure ErzeugeListe(AStartNummer: Integer; const AGeschlecht: string;
      out ATitel, AUntertitel: string);
    procedure OeffneBerichtsdaten;
  end;

  TGeschachtelteNachfahrenAnsichtPort = class(TInterfacedObject,
    IGeschachtelteNachfahrenAnsicht)
  public
    procedure BereiteListenKontextVor;
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure PruefePersonenregister;
    function HatAusgewaehltePerson: Boolean;
    procedure ZeigeLeereAuswahl;
    procedure ZeigeJahresfilter;
    procedure BereiteBerichtVor(const ATitel, AUntertitel: string);
    procedure FinalisiereBericht(const AUntertitel: string);
  end;

function TGeschachtelteNachfahrenDatenPort.PersonenAnzahl: Integer;
begin
  Result := DataModule2.GeschachtelteNachfahrenPersonenAnzahl;
end;

function TGeschachtelteNachfahrenDatenPort.StartNummer: Integer;
begin
  Result := DataModule2.GeschachtelteNachfahrenStartNummer;
end;

function TGeschachtelteNachfahrenDatenPort.StartGeschlecht: string;
begin
  Result := DataModule2.GeschachtelteNachfahrenStartGeschlecht;
end;

function TGeschachtelteNachfahrenDatenPort.Jahresfilter: Integer;
begin
  Result := gJahresFilter;
end;

procedure TGeschachtelteNachfahrenDatenPort.BereiteJahresfilterVor(
  AJahr: Integer);
begin
  DataModule2.BereiteGeschachtelteNachfahrenJahresfilterVor(AJahr);
end;

procedure TGeschachtelteNachfahrenDatenPort.ErzeugeListe(
  AStartNummer: Integer; const AGeschlecht: string;
  out ATitel, AUntertitel: string);
begin
  DataModule2.ErzeugeGeschachtelteNachfahren(AStartNummer, AGeschlecht,
    ATitel, AUntertitel);
end;

procedure TGeschachtelteNachfahrenDatenPort.OeffneBerichtsdaten;
begin
  DataModule2.tblAusgabeZeilen.Open;
end;

procedure TGeschachtelteNachfahrenAnsichtPort.BereiteListenKontextVor;
begin
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
  Form1.aus1.Click;
  gModus := 'Schacht';
end;

procedure TGeschachtelteNachfahrenAnsichtPort.SpeicherePerson;
begin
  Form1.speich1;
end;

procedure TGeschachtelteNachfahrenAnsichtPort.ZeigeKeineDaten;
begin
  ShowMessage('Keine Daten verf' + #252 + 'gbar.');
end;

procedure TGeschachtelteNachfahrenAnsichtPort.PruefePersonenregister;
begin
  if Form1.pagWert1.PageCount <> 2 then
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
end;

function TGeschachtelteNachfahrenAnsichtPort.HatAusgewaehltePerson: Boolean;
begin
  Result := Form1.BearbeitenFrame.grdKinder.Cells[1, 0] <> '';
end;

procedure TGeschachtelteNachfahrenAnsichtPort.ZeigeLeereAuswahl;
begin
  Application.MessageBox('', '', 0);
end;

procedure TGeschachtelteNachfahrenAnsichtPort.ZeigeJahresfilter;
begin
  Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;
end;

procedure TGeschachtelteNachfahrenAnsichtPort.BereiteBerichtVor(
  const ATitel, AUntertitel: string);
begin
  Form16.ZeigeListenwerkzeuge;
  Form1.QRDefault;
  gStrWert1 := ATitel;
  gUntertitel := AUntertitel;
  Form15.BereiteGeschachtelteNachfahrenVor(DataModule2.tblAusgabeZeilen,
    ATitel, AUntertitel);
end;

procedure TGeschachtelteNachfahrenAnsichtPort.FinalisiereBericht(
  const AUntertitel: string);
begin
  Form15.qrpWert1.Page.Columns := 1;
  if AUntertitel <> '' then
    Form15.qrlWert2.Caption := AUntertitel;
end;

procedure GeschachtelteNachfahrenBefehlAusfuehren;
var
  daten: IGeschachtelteNachfahrenDaten;
  ansicht: IGeschachtelteNachfahrenAnsicht;
  dienst: TGeschachtelteNachfahrenDienst;
  viewModel: TGeschachtelteNachfahrenViewModel;
begin
  daten := TGeschachtelteNachfahrenDatenPort.Create;
  ansicht := TGeschachtelteNachfahrenAnsichtPort.Create;
  dienst := nil;
  viewModel := nil;
  try
    dienst := TGeschachtelteNachfahrenDienst.Create(daten, ansicht);
    viewModel := TGeschachtelteNachfahrenViewModel.Create(dienst);
    viewModel.BefehlAusfuehren;
  finally
    viewModel.Free;
    dienst.Free;
    ansicht := nil;
    daten := nil;
  end;
end;

end.
