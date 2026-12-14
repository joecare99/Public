unit TestQuellenlisteDruck;

interface

implementation

uses TestFramework, AHNQuellenlisteDruckDienst;

type
  TQuellenlisteDruckPortProbe = class(TInterfacedObject,
    IQuellenlisteDruckPort)
  public
    Ablauf: string;
    QuellenVorhanden: Boolean;
    Spalten: Integer;
    procedure SetzeDruckkontext;
    procedure SetzeSanduhr;
    function ErzeugeQuellenliste: Boolean;
    procedure ZeigeKeineQuellenMeldung;
    procedure BereiteVorschauVor;
    procedure OeffneListenberichtDaten;
    procedure SetzeStandardCursor;
  end;

  TQuellenlisteDruckTests = class(TTestCase)
  private
    FPortObjekt: TQuellenlisteDruckPortProbe;
    FPort: IQuellenlisteDruckPort;
    FDienst: TQuellenlisteDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestQuellenlisteWirdInVorgegebenerReihenfolgeVorbereitet;
    procedure TestKeineQuellenBrechenVorLayoutUndVorschauAb;
  end;

procedure TQuellenlisteDruckPortProbe.SetzeDruckkontext;
begin
  Ablauf := Ablauf + 'Kontext;';
end;

procedure TQuellenlisteDruckPortProbe.SetzeSanduhr;
begin
  Ablauf := Ablauf + 'Sanduhr;';
end;

function TQuellenlisteDruckPortProbe.ErzeugeQuellenliste: Boolean;
begin
  Ablauf := Ablauf + 'Daten;';
  Result := QuellenVorhanden;
end;

procedure TQuellenlisteDruckPortProbe.ZeigeKeineQuellenMeldung;
begin
  Ablauf := Ablauf + 'Meldung;';
end;

procedure TQuellenlisteDruckPortProbe.BereiteVorschauVor;
begin
  Spalten := 1;
  Ablauf := Ablauf + 'Vorschau;';
end;

procedure TQuellenlisteDruckPortProbe.OeffneListenberichtDaten;
begin
  Ablauf := Ablauf + 'DatenOeffnen;';
end;

procedure TQuellenlisteDruckPortProbe.SetzeStandardCursor;
begin
  Ablauf := Ablauf + 'Cursor;';
end;

procedure TQuellenlisteDruckTests.SetUp;
begin
  inherited SetUp;
  FPortObjekt := TQuellenlisteDruckPortProbe.Create;
  FPort := FPortObjekt;
  FPortObjekt.QuellenVorhanden := True;
  FDienst := TQuellenlisteDruckDienst.Create(FPort);
end;

procedure TQuellenlisteDruckTests.TearDown;
begin
  FDienst.Free;
  FPort := nil;
  FPortObjekt := nil;
  inherited TearDown;
end;

procedure TQuellenlisteDruckTests.TestQuellenlisteWirdInVorgegebenerReihenfolgeVorbereitet;
begin
  Check(FDienst.Ausfuehren = qldeVorschauVorbereitet);
  CheckEquals('Kontext;Sanduhr;Daten;Vorschau;DatenOeffnen;Cursor;',
    FPortObjekt.Ablauf);
  CheckEquals(1, FPortObjekt.Spalten);
end;

procedure TQuellenlisteDruckTests.TestKeineQuellenBrechenVorLayoutUndVorschauAb;
begin
  FPortObjekt.QuellenVorhanden := False;
  Check(FDienst.Ausfuehren = qldeKeineQuellen);
  CheckEquals('Kontext;Sanduhr;Daten;Meldung;', FPortObjekt.Ablauf);
end;

initialization
  RegisterTest(TQuellenlisteDruckTests.Suite);
end.
