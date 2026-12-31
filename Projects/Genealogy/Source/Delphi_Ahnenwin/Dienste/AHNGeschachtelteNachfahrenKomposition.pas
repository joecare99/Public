unit AHNGeschachtelteNachfahrenKomposition;

interface

procedure GeschachtelteNachfahrenBefehlAusfuehren;

implementation

uses
  SysUtils, Classes, Forms, Dialogs, DB, AHNGlobals, AHNDatenmodul, AHNHauptfenster,
  AHNDruckvorschau, AHNInterneBerichtOptionen,
  AHNGeschachtelteNachfahrenVertrag, AHNGeschachtelteNachfahrenDienst,
  AHNGeschachtelteNachfahrenVM, AHNGeschachtelteNachfahrenFormat,
  AHNGeschachtelteNachfahrenScan;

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
      AZeilen: TStrings; out ATitel, AUntertitel: string);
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
    procedure BereiteBerichtVor(const ATitel, AUntertitel: string;
      AZeilen: TStrings);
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
  AStartNummer: Integer; const AGeschlecht: string; AZeilen: TStrings;
  out ATitel, AUntertitel: string);
begin
  ErzeugeGeschachtelteNachfahren(DataModule2, DataModule2.PersonenDataSet,
    DataModule2.Personen6DataSet, DataModule2.Personen7DataSet,
    DataModule2.Ehen4DataSet, AStartNummer, AGeschlecht,
    AZeilen, FormatiereGeschachtelteStartperson,
    FormatiereGeschachteltePerson, GeschachtelteFormatRegeln,
    ATitel, AUntertitel);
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
  ShowMessage('Bitte zuerst eine Person auswaehlen.');
end;

procedure TGeschachtelteNachfahrenAnsichtPort.ZeigeJahresfilter;
begin
  Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;
end;

procedure TGeschachtelteNachfahrenAnsichtPort.BereiteBerichtVor(
  const ATitel, AUntertitel: string; AZeilen: TStrings);
begin
  DruckvorschauForm.ZeigeListenschriftUndWerkzeuge;
  DruckvorschauForm.SetzeVorschaustandard;
  gStrWert1 := ATitel;
  gUntertitel := AUntertitel;
  DruckvorschauForm.BereiteListenVorschauVor(ATitel, AZeilen, AUntertitel, 1, True);
  ZeigeInterneBerichtOptionen(DruckvorschauForm, nil);
end;

procedure TGeschachtelteNachfahrenAnsichtPort.FinalisiereBericht(
  const AUntertitel: string);
begin
  DruckvorschauForm.Show;
end;

procedure GeschachtelteNachfahrenBefehlAusfuehren;
var
  daten: IGeschachtelteNachfahrenDaten;
  ansicht: IGeschachtelteNachfahrenAnsicht;
  dienst: TGeschachtelteNachfahrenDienst;
  viewModel: TGeschachtelteNachfahrenViewModel;
  filter6, filter7: string;
  index6, index7: TSortierung;
  gefiltert6, gefiltert7: Boolean;
  Personen6, Personen7: TDataSet;
begin
  Personen6 := DataModule2.Personen6DataSet;
  Personen7 := DataModule2.Personen7DataSet;
  filter6 := Personen6.Filter;
  filter7 := Personen7.Filter;
  gefiltert6 := Personen6.Filtered;
  gefiltert7 := Personen7.Filtered;
  index6 := DataModule2.AktuelleSortierung(Personen6);
  index7 := DataModule2.AktuelleSortierung(Personen7);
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
    Personen6.Filtered := False;
    Personen7.Filtered := False;
    Personen6.Filter := filter6;
    Personen7.Filter := filter7;
    DataModule2.Sortiere(Personen6, index6);
    DataModule2.Sortiere(Personen7, index7);
    Personen6.Filtered := gefiltert6;
    Personen7.Filtered := gefiltert7;
  end;
end;

end.
