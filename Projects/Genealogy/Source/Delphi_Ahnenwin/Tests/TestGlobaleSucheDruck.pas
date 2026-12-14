unit TestGlobaleSucheDruck;

interface

implementation

uses SysUtils, DB, DBClient, TestFramework, AHNGlobaleSucheDruckDienst;

type
  TGlobaleSucheDruckPortProbe = class(TInterfacedObject,
    IGlobaleSucheDruckPort)
  public
    Ablauf: string;
    Anzahl: Integer;
    AbbruchTitel: Boolean;
    Daten: TDataSet;
    Titel: string;
    Untertitel: string;
    Meldung: string;
    DialogTitel: string;
    DialogPrompt: string;
    DatenquelleStimmt: Boolean;
    KopfStimmt: Boolean;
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

  TGlobaleSucheDruckTests = class(TTestCase)
  private
    FPortObjekt: TGlobaleSucheDruckPortProbe;
    FPort: IGlobaleSucheDruckPort;
    FDaten: TClientDataSet;
    FDienst: TGlobaleSucheDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestErgebnisseWerdenMitEingegebenemTitelGedruckt;
    procedure TestKeineTrefferBeendenDenAblaufVorDemDialog;
    procedure TestTitelabbruchOeffnetKeinenBericht;
  end;

procedure TGlobaleSucheDruckPortProbe.SetzeDruckmodus;
begin
  Ablauf := Ablauf + 'Modus;';
end;

function TGlobaleSucheDruckPortProbe.Trefferzahl: Integer;
begin
  Ablauf := Ablauf + 'Treffer;';
  Result := Anzahl;
end;

procedure TGlobaleSucheDruckPortProbe.ZeigeMeldung(const AText: string);
begin
  Meldung := AText;
  Ablauf := Ablauf + 'Meldung;';
end;

function TGlobaleSucheDruckPortProbe.FrageBerichtstitel(const ATitel,
  APrompt: string; var AWert: string): Boolean;
begin
  DialogTitel := ATitel;
  DialogPrompt := APrompt;
  Ablauf := Ablauf + 'Titelabfrage;';
  AWert := 'Trefferliste';
  Result := not AbbruchTitel;
end;

procedure TGlobaleSucheDruckPortProbe.MerkeBerichtstitel(const ATitel,
  AUntertitel: string);
begin
  Titel := ATitel;
  Untertitel := AUntertitel;
  Ablauf := Ablauf + 'Titelmerken;';
end;

function TGlobaleSucheDruckPortProbe.Druckdaten: TDataSet;
begin
  Ablauf := Ablauf + 'Datenquelle;';
  Result := Daten;
end;

procedure TGlobaleSucheDruckPortProbe.RichteBerichtEin(ADataSet: TDataSet);
begin
  DatenquelleStimmt := ADataSet = Daten;
  Ablauf := Ablauf + 'Bericht;';
end;

procedure TGlobaleSucheDruckPortProbe.OeffneDruckdaten;
begin
  Ablauf := Ablauf + 'DatenOeffnen;';
end;

procedure TGlobaleSucheDruckPortProbe.SetzeBerichtskopf(const ATitel,
  AUntertitel: string);
begin
  KopfStimmt := (Titel = ATitel) and (Untertitel = AUntertitel);
  Ablauf := Ablauf + 'Kopf;';
end;

procedure TGlobaleSucheDruckPortProbe.BereiteVorschauVor;
begin
  Ablauf := Ablauf + 'Vorschau;';
end;

procedure TGlobaleSucheDruckTests.SetUp;
begin
  inherited SetUp;
  FDaten := TClientDataSet.Create(nil);
  FPortObjekt := TGlobaleSucheDruckPortProbe.Create;
  FPort := FPortObjekt;
  FPortObjekt.Daten := FDaten;
  FPortObjekt.Anzahl := 3;
  FDienst := TGlobaleSucheDruckDienst.Create(FPort);
end;

procedure TGlobaleSucheDruckTests.TearDown;
begin
  FDienst.Free;
  FPort := nil;
  FPortObjekt := nil;
  FDaten.Free;
  inherited TearDown;
end;

procedure TGlobaleSucheDruckTests.TestErgebnisseWerdenMitEingegebenemTitelGedruckt;
begin
  Check(FDienst.Ausfuehren = gsdeVorschauVorbereitet);
  CheckEquals('Modus;Treffer;Titelabfrage;Titelmerken;Datenquelle;Bericht;DatenOeffnen;Kopf;Vorschau;',
    FPortObjekt.Ablauf);
  CheckEquals('Trefferliste', FPortObjekt.Titel);
  CheckEquals('Nr.       Name geb.am in ...', FPortObjekt.Untertitel);
  CheckEquals('Globale Suche', FPortObjekt.DialogTitel);
  CheckEquals('Überschrift: ', FPortObjekt.DialogPrompt);
  Check(FPortObjekt.DatenquelleStimmt, 'Vorhandene Suchdaten werden gebunden');
  Check(FPortObjekt.KopfStimmt, 'Eingegebene Überschrift wird am Report gesetzt');
end;

procedure TGlobaleSucheDruckTests.TestKeineTrefferBeendenDenAblaufVorDemDialog;
begin
  FPortObjekt.Anzahl := 0;
  Check(FDienst.Ausfuehren = gsdeKeineTreffer);
  CheckEquals('Modus;Treffer;Meldung;', FPortObjekt.Ablauf);
  CheckEquals('Keine Suchergebnisse vorhanden.', FPortObjekt.Meldung);
end;

procedure TGlobaleSucheDruckTests.TestTitelabbruchOeffnetKeinenBericht;
begin
  FPortObjekt.AbbruchTitel := True;
  Check(FDienst.Ausfuehren = gsdeAbgebrochen);
  CheckEquals('Modus;Treffer;Titelabfrage;', FPortObjekt.Ablauf);
end;

initialization
  RegisterTest(TGlobaleSucheDruckTests.Suite);
end.
