unit TestGeschachtelteNachfahren;

interface

implementation

uses SysUtils, Classes, TestFramework, AHNGeschachtelteNachfahrenVertrag,
  AHNGeschachtelteNachfahrenDienst;

type
  TGeschachtelteDatenProbe = class(TInterfacedObject,
    IGeschachtelteNachfahrenDaten)
  public
    Ablauf: string;
    Anzahl: Integer;
    Nummer: Integer;
    Filter: Integer;
    function PersonenAnzahl: Integer;
    function StartNummer: Integer;
    function StartGeschlecht: string;
    function Jahresfilter: Integer;
    procedure BereiteJahresfilterVor(AJahr: Integer);
    procedure ErzeugeListe(AStartNummer: Integer; const AGeschlecht: string;
      AZeilen: TStrings; out ATitel, AUntertitel: string);
  end;

  TGeschachtelteAnsichtProbe = class(TInterfacedObject,
    IGeschachtelteNachfahrenAnsicht)
  public
    Ablauf: string;
    AuswahlVorhanden: Boolean;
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

  TGeschachtelteNachfahrenTests = class(TTestCase)
  private
    FDatenObjekt: TGeschachtelteDatenProbe;
    FDaten: IGeschachtelteNachfahrenDaten;
    FAnsichtObjekt: TGeschachtelteAnsichtProbe;
    FAnsicht: IGeschachtelteNachfahrenAnsicht;
    FDienst: TGeschachtelteNachfahrenDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ErfolgsfallVerarbeitetFilterListeUndBerichtInReihenfolge;
    procedure FehlendePersonenBeendenVorAuswahlUndDatenaufbau;
    procedure LeereAuswahlBeendetVorFilterUndBericht;
    procedure OhneJahresfilterWirdFilterSchrittUebersprungen;
  end;

function TGeschachtelteDatenProbe.PersonenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Anzahl;';
  Result := Anzahl;
end;

function TGeschachtelteDatenProbe.StartNummer: Integer;
begin
  Ablauf := Ablauf + 'Nummer;';
  Result := Nummer;
end;

function TGeschachtelteDatenProbe.StartGeschlecht: string;
begin
  Ablauf := Ablauf + 'Geschlecht;';
  Result := 'W';
end;

function TGeschachtelteDatenProbe.Jahresfilter: Integer;
begin
  Ablauf := Ablauf + 'Filterwert;';
  Result := Filter;
end;

procedure TGeschachtelteDatenProbe.BereiteJahresfilterVor(AJahr: Integer);
begin
  Ablauf := Ablauf + 'FilterSetzen;';
end;

procedure TGeschachtelteDatenProbe.ErzeugeListe(AStartNummer: Integer;
  const AGeschlecht: string; AZeilen: TStrings; out ATitel, AUntertitel: string);
begin
  Ablauf := Ablauf + 'Liste;';
  AZeilen.Add('Testzeile');
  ATitel := 'Nachfahren von';
  AUntertitel := 'Testperson';
end;

procedure TGeschachtelteAnsichtProbe.BereiteListenKontextVor;
begin
  Ablauf := Ablauf + 'Kontext;';
end;

procedure TGeschachtelteAnsichtProbe.SpeicherePerson;
begin
  Ablauf := Ablauf + 'Speichern;';
end;

procedure TGeschachtelteAnsichtProbe.ZeigeKeineDaten;
begin
  Ablauf := Ablauf + 'KeineDaten;';
end;

procedure TGeschachtelteAnsichtProbe.PruefePersonenregister;
begin
  Ablauf := Ablauf + 'Register;';
end;

function TGeschachtelteAnsichtProbe.HatAusgewaehltePerson: Boolean;
begin
  Ablauf := Ablauf + 'Auswahl;';
  Result := AuswahlVorhanden;
end;

procedure TGeschachtelteAnsichtProbe.ZeigeLeereAuswahl;
begin
  Ablauf := Ablauf + 'LeereAuswahl;';
end;

procedure TGeschachtelteAnsichtProbe.ZeigeJahresfilter;
begin
  Ablauf := Ablauf + 'FilterAnzeige;';
end;

procedure TGeschachtelteAnsichtProbe.BereiteBerichtVor(const ATitel,
  AUntertitel: string; AZeilen: TStrings);
begin
  if (AZeilen.Count <> 1) or (AZeilen[0] <> 'Testzeile') then
    raise Exception.Create('Berichtszeilen fehlen');
  Ablauf := Ablauf + 'Bericht;';
end;

procedure TGeschachtelteAnsichtProbe.FinalisiereBericht(
  const AUntertitel: string);
begin
  Ablauf := Ablauf + 'Finalisieren;';
end;

procedure TGeschachtelteNachfahrenTests.SetUp;
begin
  inherited SetUp;
  FDatenObjekt := TGeschachtelteDatenProbe.Create;
  FDaten := FDatenObjekt;
  FAnsichtObjekt := TGeschachtelteAnsichtProbe.Create;
  FAnsicht := FAnsichtObjekt;
  FDatenObjekt.Anzahl := 10;
  FDatenObjekt.Nummer := 42;
  FDatenObjekt.Filter := 1750;
  FAnsichtObjekt.AuswahlVorhanden := True;
  FDienst := TGeschachtelteNachfahrenDienst.Create(FDaten, FAnsicht);
end;

procedure TGeschachtelteNachfahrenTests.TearDown;
begin
  FDienst.Free;
  FAnsicht := nil;
  FDaten := nil;
  FAnsichtObjekt := nil;
  FDatenObjekt := nil;
  inherited TearDown;
end;

procedure TGeschachtelteNachfahrenTests.ErfolgsfallVerarbeitetFilterListeUndBerichtInReihenfolge;
begin
  Check(FDienst.Ausfuehren = gndeBerichtVorbereitet);
  CheckEquals('Anzahl;Geschlecht;Nummer;Filterwert;FilterSetzen;Liste;',
    FDatenObjekt.Ablauf);
  CheckEquals('Kontext;Speichern;Register;Auswahl;FilterAnzeige;Bericht;Finalisieren;',
    FAnsichtObjekt.Ablauf);
end;

procedure TGeschachtelteNachfahrenTests.FehlendePersonenBeendenVorAuswahlUndDatenaufbau;
begin
  FDatenObjekt.Anzahl := 1;
  Check(FDienst.Ausfuehren = gndeKeineDaten);
  CheckEquals('Anzahl;', FDatenObjekt.Ablauf);
  CheckEquals('Kontext;Speichern;KeineDaten;', FAnsichtObjekt.Ablauf);
end;

procedure TGeschachtelteNachfahrenTests.LeereAuswahlBeendetVorFilterUndBericht;
begin
  FAnsichtObjekt.AuswahlVorhanden := False;
  Check(FDienst.Ausfuehren = gndeLeereAuswahl);
  CheckEquals('Anzahl;', FDatenObjekt.Ablauf);
  CheckEquals('Kontext;Speichern;Register;Auswahl;LeereAuswahl;',
    FAnsichtObjekt.Ablauf);
end;

procedure TGeschachtelteNachfahrenTests.OhneJahresfilterWirdFilterSchrittUebersprungen;
begin
  FDatenObjekt.Filter := 1;
  Check(FDienst.Ausfuehren = gndeBerichtVorbereitet);
  CheckEquals('Anzahl;Geschlecht;Nummer;Filterwert;Liste;',
    FDatenObjekt.Ablauf);
  CheckEquals('Kontext;Speichern;Register;Auswahl;Bericht;Finalisieren;',
    FAnsichtObjekt.Ablauf);
end;

initialization
  RegisterTest(TGeschachtelteNachfahrenTests.Suite);

end.
