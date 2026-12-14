unit TestFamilienblattDruck;

interface

implementation

uses TestFramework, AHNFamilienblattDruckDienst;

type
  TFamilienblattDatenProbe = class(TInterfacedObject,
    IFamilienblattDruckDaten)
  public
    Ablauf: string;
    Anzahl: Integer;
    procedure BereiteQuellenVor;
    function PersonenAnzahl: Integer;
  end;

  TFamilienblattAnsichtProbe = class(TInterfacedObject,
    IFamilienblattDruckAnsicht)
  public
    Ablauf: string;
    DialogOK: Boolean;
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

  TFamilienblattDruckTests = class(TTestCase)
  private
    FDatenObjekt: TFamilienblattDatenProbe;
    FDaten: IFamilienblattDruckDaten;
    FAnsichtObjekt: TFamilienblattAnsichtProbe;
    FAnsicht: IFamilienblattDruckAnsicht;
    FDienst: TFamilienblattDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BestaetigungBereitetBerichtUndVorschauInReihenfolgeVor;
    procedure DialogabbruchUnterbindetBerichtUndBilder;
    procedure FehlendePersonenUnterbindenDenDialog;
  end;

procedure TFamilienblattDatenProbe.BereiteQuellenVor;
begin
  Ablauf := Ablauf + 'Quellen;';
end;

function TFamilienblattDatenProbe.PersonenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Anzahl;';
  Result := Anzahl;
end;

procedure TFamilienblattAnsichtProbe.SetzeDruckkontext;
begin
  Ablauf := Ablauf + 'Kontext;';
end;

procedure TFamilienblattAnsichtProbe.SpeicherePerson;
begin
  Ablauf := Ablauf + 'Speichern;';
end;

procedure TFamilienblattAnsichtProbe.ZeigeKeineDaten;
begin
  Ablauf := Ablauf + 'KeineDaten;';
end;

procedure TFamilienblattAnsichtProbe.AktivierePersonenregister;
begin
  Ablauf := Ablauf + 'Register;';
end;

procedure TFamilienblattAnsichtProbe.SetzeBerichtstitel;
begin
  Ablauf := Ablauf + 'Titel;';
end;

function TFamilienblattAnsichtProbe.ZeigeParameter: Boolean;
begin
  Ablauf := Ablauf + 'Dialog;';
  Result := DialogOK;
end;

procedure TFamilienblattAnsichtProbe.BereiteBerichtVor;
begin
  Ablauf := Ablauf + 'Bericht;';
end;

procedure TFamilienblattAnsichtProbe.BereiteVorschauVor;
begin
  Ablauf := Ablauf + 'Vorschau;';
end;

procedure TFamilienblattAnsichtProbe.FinalisiereBerichtlayout;
begin
  Ablauf := Ablauf + 'Layout;';
end;

procedure TFamilienblattAnsichtProbe.LadeBilder;
begin
  Ablauf := Ablauf + 'Bilder;';
end;

procedure TFamilienblattDruckTests.SetUp;
begin
  inherited SetUp;
  FDatenObjekt := TFamilienblattDatenProbe.Create;
  FDaten := FDatenObjekt;
  FAnsichtObjekt := TFamilienblattAnsichtProbe.Create;
  FAnsicht := FAnsichtObjekt;
  FDatenObjekt.Anzahl := 8;
  FAnsichtObjekt.DialogOK := True;
  FDienst := TFamilienblattDruckDienst.Create(FDaten, FAnsicht);
end;

procedure TFamilienblattDruckTests.TearDown;
begin
  FDienst.Free;
  FAnsicht := nil;
  FDaten := nil;
  FAnsichtObjekt := nil;
  FDatenObjekt := nil;
  inherited TearDown;
end;

procedure TFamilienblattDruckTests.BestaetigungBereitetBerichtUndVorschauInReihenfolgeVor;
begin
  Check(FDienst.Ausfuehren = fbdeVorschauVorbereitet);
  CheckEquals('Kontext;Speichern;Register;Titel;Dialog;Bericht;Vorschau;Layout;Bilder;',
    FAnsichtObjekt.Ablauf);
  CheckEquals('Quellen;Anzahl;', FDatenObjekt.Ablauf);
end;

procedure TFamilienblattDruckTests.DialogabbruchUnterbindetBerichtUndBilder;
begin
  FAnsichtObjekt.DialogOK := False;
  Check(FDienst.Ausfuehren = fbdeAbgebrochen);
  CheckEquals('Kontext;Speichern;Register;Titel;Dialog;', FAnsichtObjekt.Ablauf);
end;

procedure TFamilienblattDruckTests.FehlendePersonenUnterbindenDenDialog;
begin
  FDatenObjekt.Anzahl := 1;
  Check(FDienst.Ausfuehren = fbdeKeineDaten);
  CheckEquals('Kontext;Speichern;KeineDaten;', FAnsichtObjekt.Ablauf);
  CheckEquals('Quellen;Anzahl;', FDatenObjekt.Ablauf);
end;

initialization
  RegisterTest(TFamilienblattDruckTests.Suite);
end.
