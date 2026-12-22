unit TestGeschachtelteNachfahren;

interface

implementation

uses SysUtils, Classes, TestFramework, AHNGeschachtelteNachfahrenVertrag,
  AHNGeschachtelteNachfahrenDienst, AHNGeschachtelteNachfahrenFormat,
  AHNGeschachtelteNachfahrenDaten;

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
    procedure StartpersonFormatiertGeburtUndTod;
    procedure StartpersonVerwendetTaufeUndFehlendeJahre;
    procedure PersonenzeilenBewahrenDatumswahlUndPartnerabstand;
    procedure GeburtsortHatVorrangAuchOhneGeburtsdatum;
    procedure PartnerketteBewahrtDatumswahlUndHistorischeNummer;
    procedure PartnerketteBewahrtUeberlangeFelder;
    procedure EinrueckungBewahrtDieEbenen;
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

procedure TGeschachtelteNachfahrenTests.StartpersonFormatiertGeburtUndTod;
var
  Person: TGeschachtelteStartperson;
  Zeile, Titel, Untertitel: string;
begin
  Person.Name := 'Mueller';
  Person.Vornamen := 'Anna';
  Person.Beruf := 'Lehrerin';
  Person.Religion := 'ev';
  Person.Gebtag := '01';
  Person.Gebmonat := '02';
  Person.Gebjahr := '1900';
  Person.Taufjahr := '1901';
  Person.Sttag := '03';
  Person.Stmonat := '04';
  Person.Stjahr := '1980';
  FormatiereGeschachtelteStartperson(Person, Zeile, Titel, Untertitel);
  CheckEquals('MUELLER Anna, Lehrerin  ev * 01.02.1900 + 03.04.1980', Zeile);
  CheckEquals('Nachfahren von', Titel);
  CheckEquals('MUELLER Anna, Lehrerin  ev (1900 - 1980)', Untertitel);
end;

procedure TGeschachtelteNachfahrenTests.StartpersonVerwendetTaufeUndFehlendeJahre;
var
  Person: TGeschachtelteStartperson;
  Zeile, Titel, Untertitel: string;
begin
  Person.Name := 'Test';
  Person.Vornamen := 'Max';
  Person.Tauftag := '05';
  Person.Taufmonat := '06';
  Person.Taufjahr := '1800';
  FormatiereGeschachtelteStartperson(Person, Zeile, Titel, Untertitel);
  CheckEquals('TEST Max,    ~ 05.06.1800', Zeile);
  CheckEquals('TEST Max,    ( - )', Untertitel);
  Person.Taufjahr := '';
  FormatiereGeschachtelteStartperson(Person, Zeile, Titel, Untertitel);
  CheckEquals('TEST Max,   ', Zeile);
  CheckEquals('TEST Max,    ( - )', Untertitel);
end;

procedure TGeschachtelteNachfahrenTests.PersonenzeilenBewahrenDatumswahlUndPartnerabstand;
var
  Person: TGeschachteltePerson;
begin
  Person.Name := 'Max';
  Person.Vornamen := 'Emil';
  Person.Tauftag := '05';
  Person.Taufmonat := '06';
  Person.Taufjahr := '1800';
  Person.Begtag := '19';
  Person.Begmonat := '07';
  Person.Begjahr := '1860';
  CheckEquals('- - MAX Emil  ~ 05.06.180019.07.1860',
    FormatiereGeschachteltePerson(Person, '- - ', '', '', False));
  CheckEquals('oo01.02.1900 : MAX Emil  ~ 05.06.180019.07.1860',
    FormatiereGeschachteltePerson(Person, '', 'oo', '01.02.1900', True));
  CheckEquals('   o-o 01.02.1900 : MAX Emil  ~ 05.06.180019.07.1860',
    FormatiereGeschachteltePerson(Person, '   ', 'o-o', '01.02.1900', True));
  Person.Sttag := '18';
  Person.Stmonat := '07';
  Person.Stjahr := '1860';
  CheckEquals('MAX Emil  ~ 05.06.180018.07.1860',
    FormatiereGeschachteltePerson(Person, '', '', '', False));
end;

procedure TGeschachtelteNachfahrenTests.GeburtsortHatVorrangAuchOhneGeburtsdatum;
var
  Person: TGeschachteltePerson;
begin
  Person.Name := 'Test';
  Person.Gebort := 'Ort';
  Person.Taufjahr := '1800';
  CheckEquals('TEST   * ',
    FormatiereGeschachteltePerson(Person, '', '', '', False));
end;

procedure TGeschachtelteNachfahrenTests.PartnerketteBewahrtDatumswahlUndHistorischeNummer;
var
  Regeln: TGeschachtelteFormatRegeln;
  Partner: TGeschachteltePartnerDaten;
  Kette: string;
begin
  Regeln := GeschachtelteFormatRegeln;
  Partner.Nummer := 1000042;
  Partner.Htag := '1';
  Partner.Hmonat := '2';
  Partner.Hjahr := '1900';
  Partner.Verbindung := 'Eheschliessung';
  Kette := Regeln.Ergaenzen('', Partner);
  CheckEquals('000042 1. 2.1900E', Kette);
  CheckEquals(1, Regeln.Anzahl(Kette));
  CheckEquals(42, Regeln.Nummer(Kette, 1));
  CheckEquals(' 1. 2.1900', Regeln.Datum(Kette, 1));
  CheckEquals('oo', Regeln.Marke(Kette, 1));
  Partner.Nummer := 5;
  Partner.Saort := 'Ort';
  Partner.Satag := '03';
  Partner.Samonat := '04';
  Partner.Sajahr := '1901';
  Partner.Verbindung := 'andere Beziehung';
  Kette := Regeln.Ergaenzen(Kette, Partner);
  CheckEquals(2, Regeln.Anzahl(Kette));
  CheckEquals(5, Regeln.Nummer(Kette, 2));
  CheckEquals('03.04.1901', Regeln.Datum(Kette, 2));
  CheckEquals('o-o', Regeln.Marke(Kette, 2));
end;

procedure TGeschachtelteNachfahrenTests.PartnerketteBewahrtUeberlangeFelder;
var
  Regeln: TGeschachtelteFormatRegeln;
  Partner: TGeschachteltePartnerDaten;
  Kette: string;
begin
  Regeln := GeschachtelteFormatRegeln;
  Partner.Nummer := 7;
  Partner.Htag := '123';
  Partner.Hmonat := '04';
  Partner.Hjahr := '1900';
  Partner.Verbindung := 'Ehes';
  Kette := Regeln.Ergaenzen('', Partner);
  CheckEquals('000007123.04.1900E', Kette);
  CheckEquals(1, Regeln.Anzahl(Kette));
  CheckEquals('123.04.190', Regeln.Datum(Kette, 1));
  CheckEquals('o-o', Regeln.Marke(Kette, 1));
end;

procedure TGeschachtelteNachfahrenTests.EinrueckungBewahrtDieEbenen;
var
  Regeln: TGeschachtelteFormatRegeln;
begin
  Regeln := GeschachtelteFormatRegeln;
  CheckEquals('- -     ', Regeln.Einrueckung(1));
  CheckEquals('- - -       ', Regeln.Einrueckung(2));
  CheckEquals('- - - -         ', Regeln.Einrueckung(3));
  CheckEquals('', Regeln.PartnerEinrueckung(0));
  CheckEquals('        ', Regeln.PartnerEinrueckung(1));
  CheckEquals('             ', Regeln.PartnerEinrueckung(2));
end;

initialization
  RegisterTest(TGeschachtelteNachfahrenTests.Suite);

end.
