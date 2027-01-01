unit TestAnzeige;

{-------------------------------------------------------------------------------
  TestAnzeige - DUnit cases for the person display ViewModel (B4.2).

  The cases cover the pure preparations of TForm1.anzeigen: selection of the
  actions, the "T" marker for comments, the connection texts and markers of the
  family references, the parent lines and the age at the wedding from
  AHNHelpers. The cases run without forms and without the database, so no
  process argument, INI file, BDE or data directory is touched.
-------------------------------------------------------------------------------}

interface

uses
  TestFramework, SysUtils, AHNAnzeigeVM, AHNHelpers, AHNPersonenlisteVertrag,
  AHNWinModel, AHNEheSignale, AHNPersonenDaten, AHNPlausibilitaetsVertrag,
  AHNVorfahrenVertrag, AHNAdoptionVertrag;

type
  TAnzeigeViewModelTests = class(TTestCase)
  published
    procedure TestErstesNamenskomma;
    procedure TestSuchtrefferElternZuordnung;
    procedure TestPartnersucheRegelnUndZeilen;
    procedure TestPersonAusgewaehltNull;
    procedure TestPersonAusgewaehltPositiv;
    procedure TestPersonAusgewaehltNegativ;
    procedure TestKommentarLeer;
    procedure TestKommentarNurLeerzeichen;
    procedure TestKommentarMitText;
    procedure TestVerbindungenNull;
    procedure TestVerbindungenEins;
    procedure TestVerbindungenDrei;
    procedure TestVerbindungsKennungStandard;
    procedure TestVerbindungsKennungEhes;
    procedure TestVerbindungszeilen;
    procedure TestKinderzeile;
    procedure TestKindSammlungUndAnzeige;
    procedure TestBeziehungslisteBehaeltHistorischeDeduplizierung;
    procedure TestElterngeschwisterSammlung;
    procedure TestVorfahrenlauf;
    procedure TestVorfahrenDuplikate;
    procedure TestVorfahrenGenerationsgrenzen;
    procedure TestVorfahrenNamensgruppen;
    procedure TestSpitzVorfahrenlauf;
    procedure TestVerwandtenzeile;
    procedure TestVorfahrenUntertitel;
    procedure TestVorfahrenAlphabetzeile;
    procedure TestVorfahrenVorschauzeile;
    procedure TestVorfahrenDoppelverweis;
    procedure TestVorfahrenEhequellensuche;
    procedure TestSpitzVorfahrenStandesamtFormatierung;
    procedure TestVorfahrenEhezeile;
    procedure TestVorfahrenPersonenkopf;
    procedure TestVorfahrenLebenszeilen;
    procedure TestFamilienNummerierung;
    procedure TestAdoptionsAuswahlzustand;
    procedure TestAdoptionsSchreibregel;
    procedure TestPlausibilitaetsGrunddaten;
    procedure TestPlausibilitaetsLebensdaten;
    procedure TestPlausibilitaetsElternteil;
    procedure TestPlausibilitaetsEhe;
    procedure TestPlausibilitaetsPartnergeschlecht;
    procedure TestPlausibilitaetsElternLebenszeit;
    procedure TestGeburtsMarkerGeburt;
    procedure TestGeburtsMarkerTaufe;
    procedure TestGeburtsMarkerLeer;
    procedure TestTodesMarkerSterbe;
    procedure TestTodesMarkerBeerdigung;
    procedure TestTodesMarkerLeer;
    procedure TestElternZeile;
    procedure TestElternZeileGrosseNummer;
    procedure TestPersonenElternAnzeige;
    procedure TestPersonenElternAnzeigeAdoptionFehlt;
    procedure TestElternModelNeutralstatus;
    procedure TestPersonenAlterGenau;
    procedure TestPersonenAlterAusTaufe;
    procedure TestPersonenAlterLeer;
    procedure TestSprungdatenUmordnenUndLeeren;
  end;

implementation

type
  TAdoptionsSchreibprobe = class
    Art, Ablauf: string;
    AendereArt: Boolean;
    procedure Setzen(AFeld: TAdoptionsFeld; ANummer: Integer);
  end;

  TSpitzVorfahrenEheProbe = class
    Werte: array[TSpitzVorfahrenEheWert] of AnsiString;
    Ablauf: string;
    QuelleBeimLesenAendern: Boolean;
    function Lesen(AWert: TSpitzVorfahrenEheWert): AnsiString;
  end;

  TVorfahrenQuelleProbe = class
    Ablauf, Suchbegriff, Titel: string;
    procedure Suchen(const ATitel: string);
    function Lesen: string;
  end;

function TSpitzVorfahrenEheProbe.Lesen(
  AWert: TSpitzVorfahrenEheWert): AnsiString;
const
  Kennungen: array[TSpitzVorfahrenEheWert] of Char =
    ('V', 'J', 'O', 'T', 'M', 'Q', 'Z');
begin
  Ablauf := Ablauf + Kennungen[AWert];
  Result := Werte[AWert];
  if (AWert = sveQuelle) and QuelleBeimLesenAendern then
    Werte[sveQuelle] := 'Aktuell';
end;

procedure TAnzeigeViewModelTests.TestSpitzVorfahrenStandesamtFormatierung;
var
  Probe: TSpitzVorfahrenEheProbe;
  Text: AnsiString;
begin
  Probe := TSpitzVorfahrenEheProbe.Create;
  try
    Check(not SpitzVorfahrenStandesamtFormatieren(Probe.Lesen, True, True, Text));
    CheckEquals('VJO', Probe.Ablauf);
    Probe.Ablauf := '';
    Probe.Werte[sveVerbindung] := 'Eheschliessung';
    Probe.Werte[sveSaTag] := '1';
    Probe.Werte[sveSaMonat] := '2';
    Probe.Werte[sveSaJahr] := '1900';
    Probe.Werte[sveSaOrt] := 'Ort';
    Probe.Werte[sveQuelle] := 'Vorher';
    Probe.Werte[sveTrauzeugen] := 'Zeuge';
    Probe.QuelleBeimLesenAendern := True;
    Check(SpitzVorfahrenStandesamtFormatieren(Probe.Lesen, True, True, Text));
    CheckEquals('(S) 1.2.1900.Ort [Aktuell]; TZ: Zeuge', string(Text));
    CheckEquals('VJTMJOQQZZ', Probe.Ablauf);
    Probe.Ablauf := '';
    Check(SpitzVorfahrenStandesamtFormatieren(Probe.Lesen, False, False, Text));
    CheckEquals('(S) 1.2.1900.Ort', string(Text));
    CheckEquals('VJTMJO', Probe.Ablauf);
  finally
    Probe.Free;
  end;
end;

procedure TVorfahrenQuelleProbe.Suchen(const ATitel: string);
begin
  Ablauf := Ablauf + 'S';
  Suchbegriff := ATitel;
  Titel := 'Gefunden';
end;

function TVorfahrenQuelleProbe.Lesen: string;
begin
  Ablauf := Ablauf + 'L';
  Result := Titel;
end;

procedure TAnzeigeViewModelTests.TestVorfahrenEhequellensuche;
var
  Daten: TVorfahrenEheDaten;
  Probe: TVorfahrenQuelleProbe;
  Zugriff: TVorfahrenQuelleZugriff;
  Titel: string;
begin
  Probe := TVorfahrenQuelleProbe.Create;
  try
    Zugriff.Suchen := Probe.Suchen;
    Zugriff.Lesen := Probe.Lesen;
    Daten.Verbindung := ' Ehes ';
    Daten.SaJahr := '1900';
    VorfahrenEhequelleErmitteln(Daten, True, Zugriff, Titel);
    CheckEquals('SL', Probe.Ablauf);
    CheckEquals('Ehes', Probe.Suchbegriff);
    CheckEquals('Gefunden', Titel);
    Probe.Ablauf := '';
    Daten.SaJahr := '';
    Daten.HJahr := '1900';
    VorfahrenEhequelleErmitteln(Daten, True, Zugriff, Titel);
    CheckEquals('', Probe.Ablauf);
    CheckEquals('', Titel);
    Daten.Verbindung := 'geschieden';
    Daten.HJahr := '';
    Probe.Titel := 'Vorher';
    VorfahrenEhequelleErmitteln(Daten, True, Zugriff, Titel);
    CheckEquals('L', Probe.Ablauf);
    CheckEquals('Vorher', Titel);
    Probe.Ablauf := '';
    Daten.HOrt := 'Ort';
    VorfahrenEhequelleErmitteln(Daten, False, Zugriff, Titel);
    CheckEquals('', Probe.Ablauf);
    CheckEquals('', Titel);
  finally
    Probe.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestErstesNamenskomma;
begin
  CheckEquals('', TAHNWinModel.ErsetzeErstesNamenskomma(''));
  CheckEquals('Name', TAHNWinModel.ErsetzeErstesNamenskomma('Name'));
  CheckEquals(' A,B', TAHNWinModel.ErsetzeErstesNamenskomma(',A,B'));
  CheckEquals('A ', TAHNWinModel.ErsetzeErstesNamenskomma('A,'));
end;

procedure TAnzeigeViewModelTests.TestSuchtrefferElternZuordnung;
var
  Eltern: TKindElternZuordnung;
begin
  Eltern := TAHNWinModel.SuchtrefferKindEltern('male', 10, 20);
  Check(Eltern.Setzen);
  CheckEquals(10, Eltern.Vater);
  CheckEquals(20, Eltern.Mutter);
  Eltern := TAHNWinModel.SuchtrefferKindEltern('w', 10, 20);
  Check(Eltern.Setzen);
  CheckEquals(20, Eltern.Vater);
  CheckEquals(10, Eltern.Mutter);
  Eltern := TAHNWinModel.SuchtrefferKindEltern('d', 10, 20);
  CheckFalse(Eltern.Setzen);
  CheckEquals('M', TAHNWinModel.SuchtrefferElternfeld('m'));
  CheckEquals('W', TAHNWinModel.SuchtrefferElternfeld('w'));
  CheckEquals('', TAHNWinModel.SuchtrefferElternfeld('male'));
  CheckEquals('', TAHNWinModel.SuchtrefferElternfeld(' M'));
end;

procedure TAnzeigeViewModelTests.TestPartnersucheRegelnUndZeilen;
var
  Daten: TPartnersucheDaten;
  Zeile: TVerwandtenRasterzeile;
begin
  Check(TAHNWinModel.PasstPartnersucheMann('name', 'EinName', 'M'));
  CheckFalse(TAHNWinModel.PasstPartnersucheMann('name', 'EinName', 'm'));
  CheckFalse(TAHNWinModel.PasstPartnersucheMann('fehlt', 'EinName', 'M'));
  Check(TAHNWinModel.PasstPartnersucheVorname('anna', 'JoAnna'));
  CheckFalse(TAHNWinModel.PasstPartnersucheVorname('anna', 'Berta'));
  Initialize(Daten);
  Daten.Nummer := 12;
  Daten.Name := 'Name'; Daten.Vornamen := 'Vorname';
  Daten.Namex := 'AKA verh. Familie';
  Daten.Beruf := 'Lehrerin'; Daten.Lebensort := 'Leipzig';
  Daten.Gebjahr := '1900'; Daten.Taufjahr := '1901';
  Daten.Begjahr := '1980';
  Daten.SaJahr := '1920'; Daten.HJahr := '1921'; Daten.Verbindung := 'Ehes';
  Zeile := TAnzeigeViewModel.PartnersucheZeile(Daten);
  CheckEquals('12', Zeile.Spalte[0]);
  CheckEquals('Name, Vorname v: Familie Lehrerin in Leipzig',
    Zeile.Spalte[1]);
  CheckEquals('(1900-1980)', Zeile.Spalte[2]);
  CheckEquals('ooS 1920', Zeile.Spalte[3]);
  Daten.Gebjahr := ''; Daten.SaJahr := '';
  Zeile := TAnzeigeViewModel.PartnersucheZeile(Daten);
  CheckEquals('(1901-1980)', Zeile.Spalte[2]);
  CheckEquals('ooK 1921', Zeile.Spalte[3]);
  Daten.Taufjahr := ''; Daten.Verbindung := 'andere';
  Zeile := TAnzeigeViewModel.PartnersucheZeile(Daten);
  CheckEquals('(-1980)', Zeile.Spalte[2]);
  CheckEquals('o-o 1921', Zeile.Spalte[3]);
end;

type
  TBeziehungsZeilenTest = class
    Nummern: string;
    Anzahl: Integer;
    function Hinzufuegen(ANummer: Integer;
      const AName, AVornamen: string): Integer;
  end;
  TPlausibilitaetsTest = class
    Meldungen: string;
    Anzahl: Integer;
    function Melden(ANummer: Integer; const AText: string): Integer;
  end;

procedure TAdoptionsSchreibprobe.Setzen(AFeld: TAdoptionsFeld; ANummer: Integer);
begin
  if AFeld = afVater then Ablauf := Ablauf + 'V'
  else Ablauf := Ablauf + 'M';
  Ablauf := Ablauf + IntToStr(ANummer) + ';';
  if AendereArt then
  begin
    Art := 'VM';
    AendereArt := False;
  end;
end;

procedure BisherigeAdoptionsregel(const AArt: string; AVater, ANummer: Integer;
  ASetzen: TAdoptionswertSetzen);
begin
  if AArt = 'V' then ASetzen(afVater, ANummer);
  if AArt = 'M' then ASetzen(afMutter, ANummer);
  if AArt = 'VM' then
  begin
    ASetzen(afVater, AVater);
    ASetzen(afMutter, ANummer);
  end;
end;

procedure TAnzeigeViewModelTests.TestAdoptionsSchreibregel;
var
  Probe: TAdoptionsSchreibprobe;
  BisherigerAblauf: string;
begin
  Probe := TAdoptionsSchreibprobe.Create;
  try
    SetzeAdoptionswerte('V', 7, 9, Probe.Setzen);
    CheckEquals('V9;', Probe.Ablauf);
    Probe.Ablauf := '';
    SetzeAdoptionswerte('M', 7, 9, Probe.Setzen);
    CheckEquals('M9;', Probe.Ablauf);
    Probe.Ablauf := '';
    SetzeAdoptionswerte('VM', 7, 9, Probe.Setzen);
    CheckEquals('V7;M9;', Probe.Ablauf);
    Probe.Ablauf := '';
    SetzeAdoptionswerte('v', 7, 9, Probe.Setzen);
    CheckEquals('', Probe.Ablauf);
    Probe.Art := 'V';
    Probe.AendereArt := True;
    BisherigeAdoptionsregel(Probe.Art, 7, 9, Probe.Setzen);
    BisherigerAblauf := Probe.Ablauf;
    Probe.Ablauf := '';
    Probe.Art := 'V';
    Probe.AendereArt := True;
    SetzeAdoptionswerte(Probe.Art, 7, 9, Probe.Setzen);
    CheckEquals(BisherigerAblauf, Probe.Ablauf, 'Artwechsel beim Schreiben');
  finally
    Probe.Free;
  end;
end;

function TPlausibilitaetsTest.Melden(ANummer: Integer; const AText: string): Integer;
begin
  Inc(Anzahl);
  Meldungen := Meldungen + IntToStr(ANummer) + ':' + AText + ';';
  Result := Anzahl;
end;

procedure TAnzeigeViewModelTests.TestAdoptionsAuswahlzustand;
var
  Zustand: TAdoptionsAuswahlZustand;
begin
  Check(TAdoptionsAuswahlModel.IstArtZulaessig('V'));
  Check(TAdoptionsAuswahlModel.IstArtZulaessig('M'));
  Check(TAdoptionsAuswahlModel.IstArtZulaessig('VM'));
  Check(not TAdoptionsAuswahlModel.IstArtZulaessig(''));
  Check(not TAdoptionsAuswahlModel.IstArtZulaessig('v'));
  Zustand.Person := 42;
  Zustand.AlterStatus := 'M';
  Zustand.Abgebrochen := True;
  Zustand.Art := 'VM';
  Zustand.Vater := 0;
  Check(TAdoptionsAuswahlModel.WartetAufVater(Zustand));
  Zustand.Vater := 17;
  Check(not TAdoptionsAuswahlModel.WartetAufVater(Zustand));
  TAdoptionsAuswahlModel.BeendeAuswahl(Zustand);
  CheckEquals('', Zustand.Art);
  CheckEquals(0, Zustand.Vater);
  CheckEquals(42, Zustand.Person);
  CheckEquals('M', Zustand.AlterStatus);
  Check(Zustand.Abgebrochen);
end;

procedure TAnzeigeViewModelTests.TestFamilienNummerierung;
var
  Nummerierung: TFamilienNummerierung;
  I: Integer;
begin
  Nummerierung := TFamilienNummerierung.Create;
  try
    Nummerierung.Beginne(12);
    CheckEquals('01', Nummerierung.NaechsteNummer(12));
    CheckEquals('02', Nummerierung.NaechsteNummer(12));
    CheckEquals('01', Nummerierung.NaechsteNummer(13));
    for I := 2 to 99 do Nummerierung.NaechsteNummer(13);
    CheckEquals('00', Nummerierung.NaechsteNummer(13));
    CheckEquals('01', Nummerierung.NaechsteNummer(12));
    CheckEquals('1902', TFamilienNummerierung.Indexjahr('1900', '1902'));
    CheckEquals('1902', TFamilienNummerierung.Indexjahr('1902', '1900'));
    CheckEquals('', TFamilienNummerierung.Indexjahr('', ''));
  finally
    Nummerierung.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestVorfahrenPersonenkopf;
var
  Daten: TVorfahrenPersonenKopf;
  Optionen: TVorfahrenPersonenOptionen;
  Anzeige: TVorfahrenPersonenAnzeige;
begin
  Daten.Nummer := 42;
  Daten.Kek := 10;
  Daten.Name := 'Muster';
  Daten.Vornamen := 'Anna';
  Daten.Religion := 'ev.';
  Daten.Beruf := 'Lehrerin';
  Daten.Hausname := 'Hof';
  Daten.ID := 'A1';
  Daten.Geburtsjahr := '1900';
  Daten.Sterbejahr := '1980';
  Optionen.Grossbuchstaben := True;
  Optionen.Religion := True;
  Optionen.Beruf := True;
  Optionen.Hausname := True;
  Optionen.ID := True;
  Optionen.Datensatznummer := True;
  Anzeige := AHNAnzeigeVM.VorfahrenPersonenkopf(Daten, Optionen);
  CheckEquals('10', Anzeige.Kek);
  CheckEquals('MUSTER Anna', Anzeige.Name);
  CheckEquals('MUSTER', Anzeige.LetzterTextpuffer);
  CheckEquals('MUSTER Anna, ev., Lehrerin, Hof [ID: A1] [DS: 42]', Anzeige.Text);
  CheckEquals(Anzeige.Text + ' (1900-1980)', Anzeige.Untertitel);
  CheckEquals('Muster Anna' + #15 + AHNHelpers.Zahl25(10), Anzeige.Sortierzeile);
  Optionen.Grossbuchstaben := False;
  Optionen.Religion := False;
  Optionen.Beruf := False;
  Optionen.Hausname := False;
  Optionen.ID := False;
  Optionen.Datensatznummer := False;
  Anzeige := AHNAnzeigeVM.VorfahrenPersonenkopf(Daten, Optionen);
  CheckEquals('Muster Anna', Anzeige.Text);
  CheckEquals('10', Anzeige.LetzterTextpuffer);
end;

procedure TAnzeigeViewModelTests.TestVorfahrenLebenszeilen;
var
  Daten: TVorfahrenLebensdaten;
  Nummer, Datum, Zeile: string;
begin
  Nummer := 'alt'; Datum := 'alt';
  Daten.Lebensort := 'Dorf';
  Daten.Quelleg := 'G';
  Zeile := AHNAnzeigeVM.VorfahrenLebenszeilen(Daten, 'Person', False, Nummer, Datum);
  CheckEquals('Person' + #13#10 + 'lebt(e) in Dorf [Qu.: G]' +
    #13#10 + 'Quelle: G', Zeile);
  CheckEquals('alt', Nummer);
  CheckEquals('alt', Datum);
  Daten.Gebtag := '1'; Daten.Gebmonat := '2'; Daten.Gebjahr := '1900';
  Daten.Gebort := 'A';
  Daten.Taufort := 'B';
  Daten.Stjahr := '1980'; Daten.Stort := 'C'; Daten.Quellet := 'T';
  Daten.Begjahr := '1981'; Daten.Begort := 'D'; Daten.Quelleb := 'B';
  Zeile := AHNAnzeigeVM.VorfahrenLebenszeilen(Daten, 'Person', True, Nummer, Datum);
  CheckEquals('Person' + #13#10 + '* 1.2.1900 A' + #13#10 + '~  B' +
    #13#10 + '+ ..1980 C [Qu.: T]' + #13#10 + '# ..1981 D [Qu.: B]' +
    #13#10 + 'lebt(e) in Dorf [Qu.: G]' + #13#10 + 'Quelle: G', Zeile);
  CheckEquals('..1981', Nummer);
  CheckEquals('..1981', Datum);
  Zeile := AHNAnzeigeVM.VorfahrenLebenszeilen(Daten, '', False, Nummer, Datum);
  Check(Pos('[Qu.: T]', Zeile) = 0);
  Check(Pos('[Qu.: B]', Zeile) = 0);
  Check(Pos('[Qu.: G]', Zeile) > 0);
end;

procedure TAnzeigeViewModelTests.TestVorfahrenEhezeile;
var
  Daten: TVorfahrenEheDaten;
  Nummer, Datum, Zeile: string;
begin
  Daten.Verbindung := 'Ehes';
  Daten.SaTag := '1'; Daten.SaMonat := '2'; Daten.SaJahr := '1900';
  Daten.SaOrt := 'Ort'; Daten.SaTrauzeugen := 'Anna';
  Daten.Quellentitel := 'Kirchenbuch';
  Nummer := 'vorher'; Datum := 'vorher';
  Zeile := AHNAnzeigeVM.VorfahrenEhezeile(Daten, 'Person', '', True, True,
    Nummer, Datum);
  CheckEquals('Person' + #13#10 + 'ooS 1.2.1900 Ort (TZ: Anna)' +
    #13#10 + '[Qu: Kirchenbuch]', Zeile);
  CheckEquals('1.2.1900', Nummer);
  CheckEquals('1.2.1900', Datum);
  Zeile := AHNAnzeigeVM.VorfahrenEhezeile(Daten, '', 'Ehes', True, False,
    Nummer, Datum);
  CheckEquals(#13#10 + 'ooS 1.2.1900 Ort', Zeile);
  Daten.Verbindung := 'ander geschieden';
  Daten.HJahr := ''; Daten.HOrt := '';
  Daten.SchTag := '3'; Daten.SchMonat := '4'; Daten.SchJahr := '1950';
  Daten.SchOrt := 'Stadt';
  Zeile := AHNAnzeigeVM.VorfahrenEhezeile(Daten, '', '', True, False,
    Nummer, Datum);
  CheckEquals(#13#10 + 'oo' + #13#10 + 'o-o 3.4.1950 Stadt' +
    #13#10 + '[Qu: Kirchenbuch]', Zeile);
  CheckEquals('3.4.1950', Nummer);
  Daten.Verbindung := 'verheiratet';
  Daten.HTag := '5'; Daten.HMonat := '6'; Daten.HJahr := '1910';
  Daten.HOrt := 'Dorf'; Daten.Trauzeugen := 'Karl';
  Zeile := AHNAnzeigeVM.VorfahrenEhezeile(Daten, '', '', False, True,
    Nummer, Datum);
  CheckEquals(#13#10 + 'ooK 5.6.1910 Dorf (TZ: Karl)', Zeile);
end;

procedure TAnzeigeViewModelTests.TestVorfahrenNamensgruppen;
var
  Letzter: string;
begin
  Letzter := '000000';
  Check(not TVorfahrenAusgabeModel.NeueNamensgruppe('000000', Letzter));
  Check(TVorfahrenAusgabeModel.NeueNamensgruppe('Muster', Letzter));
  Check(not TVorfahrenAusgabeModel.NeueNamensgruppe('Muster', Letzter));
  Check(TVorfahrenAusgabeModel.NeueNamensgruppe('muster', Letzter));
  CheckEquals('muster', Letzter);
end;

procedure TAnzeigeViewModelTests.TestVorfahrenDoppelverweis;
begin
  CheckEquals('s.Nr. 42', AHNAnzeigeVM.VorfahrenDoppelverweis(42));
  CheckEquals('s.Nr. -2', AHNAnzeigeVM.VorfahrenDoppelverweis(-2));
end;

procedure TAnzeigeViewModelTests.TestVorfahrenVorschauzeile;
begin
  CheckEquals('12 Muster', AHNAnzeigeVM.VorfahrenVorschauzeile(' 12 ', 'Muster'));
  CheckEquals(' s.Nr. 12 ', AHNAnzeigeVM.VorfahrenVorschauzeile(
    's.Nr. 12', ' s.Nr. 12 '));
  CheckEquals(' ', AHNAnzeigeVM.VorfahrenVorschauzeile('', ' '));
end;

procedure TAnzeigeViewModelTests.TestVorfahrenGenerationsgrenzen;
begin
  Check(TVorfahrenAusgabeModel.GenerationsAktion(14, 10, 3, 1) = vgaWeiter);
  Check(TVorfahrenAusgabeModel.GenerationsAktion(20, 10, 3, 1) = vgaUeberschrift);
  Check(TVorfahrenAusgabeModel.GenerationsAktion(80, 10, 3, 2) = vgaEnde);
  Check(TVorfahrenAusgabeModel.GenerationsAktion(79, 10, 3, 2) = vgaEnde,
    'Die historische Rundung wird vor dem Grenzvergleich angewendet');
end;

procedure TAnzeigeViewModelTests.TestVorfahrenAlphabetzeile;
var
  Daten: TVorfahrenAlphabetDaten;
  Zeile: TVorfahrenAlphabetZeile;
begin
  Daten.Name := 'Muster';
  Daten.Vornamen := 'Anna';
  Daten.Gebtag := '1'; Daten.Gebmonat := '2'; Daten.Gebjahr := '1900';
  Daten.Tauftag := '3'; Daten.Taufmonat := '4'; Daten.Taufjahr := '1901';
  Daten.Sttag := '5'; Daten.Stmonat := '6'; Daten.Stjahr := '1980';
  Daten.Begtag := '7'; Daten.Begmonat := '8'; Daten.Begjahr := '1981';
  Zeile := AHNAnzeigeVM.VorfahrenAlphabetzeile(Daten);
  CheckEquals('Muster Anna', Zeile.Name);
  CheckEquals(' * 1.2.1900.', Zeile.Geburtszusatz);
  CheckEquals(' + 5.6.1980.', Zeile.Sterbezusatz);
  CheckEquals('1900', Zeile.Geburtsjahr);
  CheckEquals('1980', Zeile.Sterbejahr);
  CheckEquals('5.6.1980', Zeile.LetzterDatumstext);
  Daten.Gebjahr := '';
  Daten.Stjahr := '';
  Zeile := AHNAnzeigeVM.VorfahrenAlphabetzeile(Daten);
  CheckEquals(' ~ 3.4.1901.', Zeile.Geburtszusatz);
  CheckEquals(' + 7.8.1981.', Zeile.Sterbezusatz);
  CheckEquals('1901', Zeile.Geburtsjahr);
  CheckEquals('1981', Zeile.Sterbejahr);
  Daten.Taufjahr := '';
  Daten.Begjahr := '';
  Zeile := AHNAnzeigeVM.VorfahrenAlphabetzeile(Daten);
  Check(not Zeile.HatGeburt);
  Check(not Zeile.HatTod);
  CheckEquals('', Zeile.Geburtszusatz);
  CheckEquals('', Zeile.Sterbezusatz);
end;

procedure TAnzeigeViewModelTests.TestVorfahrenDuplikate;
var
  Duplikate: TVorfahrenDuplikateModel;
begin
  Duplikate := TVorfahrenDuplikateModel.Create;
  try
    Check(not Duplikate.IstDuplikat(43));
    Check(not Duplikate.IstDuplikat(44));
    Check(Duplikate.IstDuplikat(43));
    Check(Duplikate.IstDuplikat(1000043), 'Historische Sechsstellenkollision');
  finally
    Duplikate.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestSpitzVorfahrenlauf;
var
  Lauf: TSpitzVorfahrenlaufModel;
begin
  Lauf := TSpitzVorfahrenlaufModel.Create(1);
  try
    CheckEquals(1, Lauf.Suchindex);
    CheckEquals(1, Lauf.Laufnummer);
    CheckEquals(1, Lauf.Personen);
    Check(Lauf.BeginneZeile(1));
    CheckEquals(1, Lauf.Generation);
    CheckEquals(2, Lauf.Suchindex);
    Check(not Lauf.ReserviereElternteil(0));
    Check(Lauf.ReserviereElternteil(42));
    CheckEquals(2, Lauf.Laufnummer);
    CheckEquals(1, Lauf.Personen, 'Fehlender Personensatz reserviert nur die Laufnummer');
    Check(Lauf.ReserviereElternteil(43));
    Lauf.MerkeElternteil(43);
    CheckEquals(3, Lauf.Laufnummer);
    CheckEquals(2, Lauf.Personen);
    CheckEquals('000043*', Lauf.Nummern);
    Check(not Lauf.ReserviereElternteil(43));
    Check(not Lauf.ReserviereElternteil(1000043), 'Historische Sechsstellenkollision');
    Check(Lauf.NeueHoechsteGeneration);
    Check(not Lauf.NeueHoechsteGeneration);
    Check(not Lauf.BeginneZeile(2));
    CheckEquals(2, Lauf.Generation);
  finally
    Lauf.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestVorfahrenUntertitel;
var
  Daten: TVorfahrentitelDaten;
begin
  Daten.Religion := 'ev.';
  Daten.Geburtsjahr := '1900';
  Daten.Sterbejahr := '1980';
  CheckEquals('Vorfahren vonMUSTER Anna; ev., 1900 - 1980)',
    TAnzeigeViewModel.VorfahrenUntertitel('Muster', 'Anna', Daten, True));
  Daten.Geburtsjahr := '';
  Daten.Sterbejahr := '';
  CheckEquals('Vorfahren vonMUSTER Anna ( - )',
    TAnzeigeViewModel.VorfahrenUntertitel('Muster', 'Anna', Daten, False));
  Daten.Religion := '';
  Daten.Sterbejahr := '1980';
  CheckEquals('Vorfahren vonMUSTER Anna ( - 1980)',
    TAnzeigeViewModel.VorfahrenUntertitel('Muster', 'Anna', Daten, True));
end;

procedure TAnzeigeViewModelTests.TestVerwandtenzeile;
var
  Person: TVerwandtenPerson;
  Zeile: TVerwandtenRasterzeile;
begin
  Person.Nummer := 42;
  Person.Name := 'Muster';
  Person.Vornamen := 'Anna';
  Person.Namex := 'AKA verh. Schmidt';
  Person.Beruf := 'Bäcker'; Person.Lebensort := 'Leipzig';
  Person.Gebjahr := '';
  Person.Taufjahr := '1900';
  Person.Sterbejahr := '1980';
  Person.Begjahr := '1981';
  Zeile := TAnzeigeViewModel.Verwandtenzeile(Person);
  CheckEquals(42, Zeile.Nummer);
  CheckEquals('42', Zeile.Spalte[0]);
  CheckEquals('Muster, Anna v: Schmidt Bäcker in Leipzig', Zeile.Spalte[1]);
  CheckEquals('1900', Zeile.Spalte[2]);
  CheckEquals('1980', Zeile.Spalte[3]);
  Person.Gebjahr := '1899';
  Person.Sterbejahr := '';
  Zeile := TAnzeigeViewModel.Verwandtenzeile(Person);
  CheckEquals('1899', Zeile.Spalte[2]);
  CheckEquals('1981', Zeile.Spalte[3]);
end;

procedure TAnzeigeViewModelTests.TestVorfahrenlauf;
var
  Lauf: TVorfahrenlaufModel;
begin
  Lauf := TVorfahrenlaufModel.Create(10, 3, 5);
  try
    Check(Lauf.InnerhalbGrenze(40));
    CheckFalse(Lauf.InnerhalbGrenze(80));
    CheckEquals(0, Lauf.Generation(19));
    CheckEquals(1, Lauf.Generation(20));
    CheckEquals(3, Lauf.Generation(80));
    Lauf.MerkeElternteil(12);
    Lauf.MerkeElternteil(12);
    Lauf.MerkeElternteil(1000012);
    CheckEquals(2, Lauf.PersonenAnzahl, 'sechsstellige Nummern bleiben dedupliziert');
    Check(Lauf.Weiter(20));
    Check(Lauf.Weiter(10));
    CheckFalse(Lauf.Weiter(10));
  finally
    Lauf.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestElterngeschwisterSammlung;
var
  Sammlung: TElterngeschwisterModel;
begin
  Sammlung := TElterngeschwisterModel.Create;
  try
    Sammlung.FuegeHinzu(10, 10, 'M', False);
    Sammlung.FuegeHinzu(11, 10, 'm', False);
    Sammlung.FuegeHinzu(11, 10, 'M', False);
    Sammlung.FuegeHinzu(11, 10, 'M', True);
    Sammlung.FuegeHinzu(12, 10, 'w', True);
    Sammlung.FuegeHinzu(12, 10, 'W', True);
    Sammlung.FuegeHinzu(13, 10, 'X', False);
    CheckEquals('000011*000011*', Sammlung.Maenner);
    CheckEquals('000012*', Sammlung.Frauen);
  finally
    Sammlung.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsElternLebenszeit;
var
  Ergebnis: TPlausibilitaetsTest;
  Anzahl, Elternmonate: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeElterngeburt(42, 1900, True, '1900',
      Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElterngeburt(42, 1900, False, '1901',
      Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElterngeburt(42, 1900, True, '',
      Anzahl, Ergebnis.Melden);
    Elternmonate := TPlausibilitaetsModel.Monatszahl('1900', '01');
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate + 9,
      Elternmonate, True, Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate + 10,
      Elternmonate, True, Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate,
      Elternmonate, False, Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate + 1,
      Elternmonate, False, Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbejahr(42, 1900, True, '1900',
      Anzahl, Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbejahr(42, 1900, False, '1901',
      Anzahl, Ergebnis.Melden);
    CheckEquals(5, Anzahl);
    CheckEquals('42:Kind vor Vater geboren;42:Kind vor Mutter geboren;' +
      '42:Vater bei Geb.d.Kindes > 9 Mon.tot;' +
      '42:Mutter bei Geb.d.Kindes tot;42:Mutter bei Geb.d.Kindes tot ?;',
      Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsPartnergeschlecht;
var
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Anzahl := 5;
    TPlausibilitaetsModel.PruefePartnergeschlecht(42, 'm', 'W', Anzahl,
      Ergebnis.Melden);
    CheckEquals(5, Anzahl);
    TPlausibilitaetsModel.PruefePartnergeschlecht(42, 'm', 'M', Anzahl,
      Ergebnis.Melden);
    TPlausibilitaetsModel.PruefePartnergeschlecht(42, '', '', Anzahl,
      Ergebnis.Melden);
    CheckEquals(2, Anzahl);
    CheckEquals('42:Warnung: EP gleichgeschlechtlich;' +
      '42:Warnung: EP gleichgeschlechtlich;', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsEhe;
var
  Daten: TPlausibilitaetsEhe;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
  Fehler: Boolean;
  Pruefen: string;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Pruefen := '-Daten ' + #252 + 'berpr' + #252 + 'fen;';
    Daten.Heiratsort := 'A,B';
    Daten.Standesamtsort := 'C,D';
    Daten.Scheidungsort := 'E,F';
    Daten.Geburtsjahr := '2000';
    Daten.Taufjahr := '2001';
    Daten.Sterbejahr := '2002';
    Daten.Bestattungsjahr := '2002';
    Daten.Heiratsjahr := '2011';
    Daten.Standesamtsjahr := '2011';
    Daten.Scheidungsjahr := '2011';
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeEhe(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(15, Anzahl);
    CheckEquals('42:, in k.Heiratsort;42:, in s.Heiratsort;42:, in Scheidungsort;' +
      '42:Geburts-/k.Heirats' + Pruefen + '42:Geburts-/st.Heirats' + Pruefen +
      '42:Geburts-/Scheidungs' + Pruefen + '42:Tauf-/k.Heirats' + Pruefen +
      '42:Tauf-/st.Heirats' + Pruefen + '42:Tauf-/Scheidungs' + Pruefen +
      '42:k.Heirats-/Sterbe' + Pruefen + '42:st.Heirats-/Sterbe' + Pruefen +
      '42:Scheidungs-/Sterbe' + Pruefen + '42:k.Heirats-/Bestatt.' + Pruefen +
      '42:st.Heirats-/Bestatt.' + Pruefen + '42:Scheidungs-/Bestatt.' + Pruefen,
      Ergebnis.Meldungen);
    Daten.Heiratsort := '';
    Daten.Standesamtsort := '';
    Daten.Scheidungsort := '';
    Daten.Taufjahr := '';
    Daten.Sterbejahr := '2012';
    Daten.Bestattungsjahr := '2012';
    Daten.Heiratsjahr := '2012';
    Daten.Standesamtsjahr := '';
    Daten.Scheidungsjahr := '';
    Ergebnis.Meldungen := '';
    Anzahl := 99;
    TPlausibilitaetsModel.PruefeEhe(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals('', Ergebnis.Meldungen);
    CheckEquals(99, Anzahl);
    Daten.Heiratsort := 'A,B';
    Daten.Heiratsjahr := 'ungueltig';
    Fehler := False;
    try
      TPlausibilitaetsModel.PruefeEhe(42, Daten, Anzahl, Ergebnis.Melden);
    except
      on E: EConvertError do Fehler := True;
    end;
    Check(Fehler, 'Ungueltige Jahreszahl wird an den Aufrufer weitergegeben');
    CheckEquals('42:, in k.Heiratsort;', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsElternteil;
var
  Daten: TPlausibilitaetsElternteil;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Anzahl := 7;
    Daten.Verweis := 0;
    Daten.Nummer := 99;
    Daten.Geschlecht := '';
    TPlausibilitaetsModel.PruefeElternteil(42, True, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(7, Anzahl);
    Daten.Verweis := 42;
    Daten.Nummer := 42;
    Daten.Geschlecht := 'w';
    TPlausibilitaetsModel.PruefeElternteil(42, True, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals('42:Vater identisch mit Kind;' +
      '42:Geschlecht des Vaters [ = 42] fehlend oder falsch;', Ergebnis.Meldungen);
    Ergebnis.Meldungen := '';
    Daten.Verweis := 51;
    Daten.Nummer := 99;
    Daten.Geschlecht := 'm';
    TPlausibilitaetsModel.PruefeElternteil(42, False, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals('42:Geschlecht der Mutter [ = 99] fehlend oder falsch;',
      Ergebnis.Meldungen);
    Ergebnis.Meldungen := '';
    Daten.Geschlecht := 'w';
    TPlausibilitaetsModel.PruefeElternteil(42, False, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals('', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsLebensdaten;
var
  Daten: TPlausibilitaetsLebensdaten;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
  DatumFormat: string;
  Trenner: Char;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  DatumFormat := ShortDateFormat;
  Trenner := DateSeparator;
  try
    ShortDateFormat := 'dd.mm.yyyy';
    DateSeparator := '.';
    Daten.Lebt := 'j';
    Daten.Geburtsjahr := '2000';
    Daten.Taufjahr := '2001';
    Daten.Sterbejahr := '1900';
    Daten.Sterbemonat := '01';
    Daten.Sterbetag := '02';
    Daten.Bestattungsjahr := '1900';
    Daten.Bestattungsmonat := '01';
    Daten.Bestattungstag := '01';
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeLebensdaten(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(6, Anzahl);
    CheckEquals('42:lebt ? ; Sterbe-/Begr.-Daten ' + #252 + 'berpr' + #252 + 'fen;' +
      '42:Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen;' +
      '42:Geburts-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen;' +
      '42:Tauf-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen;' +
      '42:Tauf-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen;' +
      '42:Sterbe-/Bestattungsdaten ' + #252 + 'berpr' + #252 + 'fen;',
      Ergebnis.Meldungen);
    Daten.Lebt := '';
    Daten.Geburtsjahr := '1900';
    Daten.Taufjahr := '';
    Daten.Sterbejahr := '2010';
    Daten.Bestattungsjahr := '2010';
    Daten.Bestattungstag := 'ungueltig';
    Ergebnis.Meldungen := '';
    Anzahl := 99;
    TPlausibilitaetsModel.PruefeLebensdaten(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(99, Anzahl);
    CheckEquals('', Ergebnis.Meldungen);
    Daten.Sterbejahr := '2011';
    Daten.Bestattungsjahr := '';
    TPlausibilitaetsModel.PruefeLebensdaten(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals('42:Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen (Alter);',
      Ergebnis.Meldungen);
  finally
    ShortDateFormat := DatumFormat;
    DateSeparator := Trenner;
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsGrunddaten;
var
  Daten: TPlausibilitaetsGrunddaten;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Daten.Name := 'A/B,C';
    Daten.Vornamen := 'Max';
    Daten.Geburtsort := 'A,B';
    Daten.Taufort := '';
    Daten.Sterbeort := '';
    Daten.Bestattungsort := '';
    Daten.Geschlecht := 'd';
    Daten.Rufname := 'Anna';
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeGrunddaten(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(5, Anzahl);
    CheckEquals('42:/ in Name;42:, in Name;42:, in Geburtsort;' +
      '42:Geschlecht fehlend oder falsch;42:Rufname nicht in Vornamen enthalten;',
      Ergebnis.Meldungen);
    Daten.Name := 'Muster';
    Daten.Geburtsort := '';
    Daten.Geschlecht := '';
    Daten.Rufname := ' ';
    Anzahl := 10;
    Ergebnis.Meldungen := '';
    TPlausibilitaetsModel.PruefeGrunddaten(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(6, Anzahl);
    CheckEquals('42:Geschlecht fehlend oder falsch;', Ergebnis.Meldungen);
    Daten.Geschlecht := 'm';
    Anzahl := 10;
    Ergebnis.Meldungen := '';
    TPlausibilitaetsModel.PruefeGrunddaten(42, Daten, Anzahl, Ergebnis.Melden);
    CheckEquals(10, Anzahl);
    CheckEquals('', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

function TBeziehungsZeilenTest.Hinzufuegen(ANummer: Integer;
  const AName, AVornamen: string): Integer;
begin
  Inc(Anzahl);
  Nummern := Nummern + IntToStr(ANummer) + ':' + AName + ' ' + AVornamen + ';';
  Result := Anzahl;
end;

procedure TAnzeigeViewModelTests.TestBeziehungslisteBehaeltHistorischeDeduplizierung;
var
  Zeilen: TBeziehungsZeilenTest;
  Liste: TBeziehungsListeViewModel;
begin
  Zeilen := TBeziehungsZeilenTest.Create;
  Liste := TBeziehungsListeViewModel.Create(Zeilen.Hinzufuegen);
  try
    Liste.EmpfangePerson(123, 'A', 'B');
    Liste.EmpfangePerson(123, 'Andere', 'Person');
    Liste.EmpfangePerson(23, 'Historischer', 'Teilstring');
    Liste.EmpfangePerson(124, 'C', 'D');
    CheckEquals(2, Liste.Anzahl);
    CheckEquals('123:A B;124:C D;', Zeilen.Nummern);
  finally
    Liste.Free;
    Zeilen.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestKindSammlungUndAnzeige;
var
  Sammlung: TKindSammlung;
  Kind: TPersonenKindDaten;
  Eintraege: TKindEintraege;
  Partner: TPersonenPartnerNummern;
  Zeilen: TKindAnzeigezeilen;
  Primaer, Zusatz, Adoptiv: TPersonenKinder;
  HatAdoptiv, HatZusatz: Boolean;
begin
  Sammlung := TKindSammlung.Create;
  try
    CheckEquals(0, Length(Sammlung.Eintraege));
    Kind.Nummer := 10;
    Kind.Mutter := 20;
    Kind.Vater := 30;
    Kind.Name := 'Eins';
    Sammlung.FuegePrimaerHinzu(Kind, 'M');
    Sammlung.FuegeZusatzHinzu(Kind, 30);
    Check(not Sammlung.ZusatzKinder);
    Kind.Nummer := 11;
    Kind.Name := 'Zwei';
    Kind.Mutter := 30;
    Kind.Vater := 40;
    Sammlung.FuegeZusatzHinzu(Kind, 30);
    Sammlung.FuegeAdoptivHinzu(Kind);
    Kind.Nummer := 12;
    Kind.Name := 'Drei';
    Sammlung.FuegeAdoptivHinzu(Kind);
    Eintraege := Sammlung.Eintraege;
    CheckEquals(3, Length(Eintraege));
    Check(Sammlung.ZusatzKinder);
    Check(Sammlung.HatAdoptiv);
    Check(kbBiologisch in Eintraege[0].Beziehungen);
    Check(not (kbAdoptiert in Eintraege[0].Beziehungen));
    Check(kbBiologisch in Eintraege[1].Beziehungen);
    Check(kbAdoptiert in Eintraege[1].Beziehungen);
    Check(not (kbBiologisch in Eintraege[2].Beziehungen));
    SetLength(Partner, 2);
    Partner[0] := 40;
    Partner[1] := 20;
    Zeilen := TAnzeigeViewModel.Kinderzeilen(Eintraege, Partner);
    CheckEquals('   II', Zeilen[0].Rasterzeile.Spalte[5]);
    CheckEquals('   I', Zeilen[1].Rasterzeile.Spalte[5]);
    CheckEquals('A', Zeilen[1].Rasterzeile.Spalte[0]);
    CheckEquals('A', Zeilen[2].Rasterzeile.Spalte[0]);
    CheckEquals('', Zeilen[2].Rasterzeile.Spalte[5]);
    SetLength(Primaer, 1);
    Primaer[0] := Eintraege[0].Daten;
    SetLength(Zusatz, 2);
    Zusatz[0] := Eintraege[0].Daten;
    Zusatz[1] := Eintraege[1].Daten;
    SetLength(Adoptiv, 2);
    Adoptiv[0] := Eintraege[1].Daten;
    Adoptiv[1] := Eintraege[2].Daten;
    Zeilen := TAnzeigeViewModel.GesammelteKinderzeilen(Primaer, Zusatz,
      Adoptiv, Partner, 30, 'M', HatAdoptiv, HatZusatz);
    CheckEquals(3, Length(Zeilen));
    Check(HatAdoptiv and HatZusatz);
    CheckEquals(10, Zeilen[0].Rasterzeile.Nummer);
    CheckEquals(11, Zeilen[1].Rasterzeile.Nummer);
    Check(kbBiologisch in Zeilen[1].Beziehungen);
    Check(kbAdoptiert in Zeilen[1].Beziehungen);
    CheckEquals('   I', Zeilen[1].Rasterzeile.Spalte[5]);
    SetLength(Primaer, 0);
    SetLength(Adoptiv, 0);
    SetLength(Zusatz, 1);
    Zeilen := TAnzeigeViewModel.GesammelteKinderzeilen(Primaer, Zusatz,
      Adoptiv, Partner, 30, 'M', HatAdoptiv, HatZusatz);
    CheckEquals(1, Length(Zeilen));
    Check(HatZusatz and not HatAdoptiv);
  finally
    Sammlung.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestElternModelNeutralstatus;
var
  Eltern: TPersonenElternDaten;
  Model: TElternModel;
begin
  Model := TElternModel.Create;
  try
    Check(not Model.NeutraleEltern);
    Eltern.Vater.Gefunden := True;
    Eltern.Vater.Geschlecht := ' d ';
    Eltern.Mutter.Gefunden := False;
    Model.SetzeDaten(Eltern);
    Check(Model.NeutraleEltern);
    Eltern.Vater.Gefunden := False;
    Eltern.Mutter.Geschlecht := 'd';
    Model.SetzeDaten(Eltern);
    Check(not Model.NeutraleEltern);
    Eltern.Mutter.Gefunden := True;
    Model.SetzeDaten(Eltern);
    Check(Model.NeutraleEltern);
    Eltern.Mutter.Geschlecht := 'W';
    Model.SetzeDaten(Eltern);
    Check(not Model.NeutraleEltern);
  finally
    Model.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestKinderzeile;
var
  Kind: TPersonenKindDaten;
  Zeile: TPersonenKindRasterzeile;
begin
  Kind.Nummer := 12;
  Kind.Name := 'Muster';
  Kind.Vornamen := 'Anna';
  Kind.Namex := 'AKA verh. Schmidt';
  Kind.Beruf := 'Lehrerin'; Kind.Lebensort := 'Leipzig';
  Kind.Gebjahr := '1900';
  Kind.Taufjahr := '1901';
  Kind.Stjahr := '1980';
  Kind.Begjahr := '1981';
  Zeile := TAnzeigeViewModel.Kinderzeile(Kind, '   II');
  CheckEquals('    12', Zeile.Spalte[1]);
  CheckEquals('Muster, Anna v: Schmidt Lehrerin in Leipzig',
    Zeile.Spalte[2]);
  CheckEquals('1900', Zeile.Spalte[3]);
  CheckEquals('1980', Zeile.Spalte[4]);
  CheckEquals('   II', Zeile.Spalte[5]);
  Kind.Gebjahr := '';
  Kind.Stjahr := '';
  Zeile := TAnzeigeViewModel.Kinderzeile(Kind, '');
  CheckEquals('1901', Zeile.Spalte[3]);
  CheckEquals('1981', Zeile.Spalte[4]);
  CheckEquals('', Zeile.Spalte[5]);
end;

procedure TAnzeigeViewModelTests.TestVerbindungszeilen;
var
  Daten: TPersonenVerbindungen;
  Zeilen: TEheZeilen;
begin
  SetLength(Daten, 3);
  Daten[0].Nummer := 42;
  Daten[0].Name := 'Muster';
  Daten[0].Vornamen := 'Anna';
  Daten[0].Namex := 'AKA verh. Schmidt';
  Daten[0].Beruf := 'Lehrerin'; Daten[0].Lebensort := 'Leipzig';
  Daten[0].Taufjahr := '1900';
  Daten[0].Stjahr := '1980';
  Daten[0].Verbindungsart := 'Ehes';
  Daten[0].Trennungsjahr := '1940';
  Daten[0].Heiratsjahr := '1920';
  Daten[1].Nummer := 0;
  Daten[1].Name := 'Nicht anzeigen';
  Daten[1].Heiratsjahr := '1910';
  Daten[2].Nummer := 17;
  Daten[2].Gebjahr := '1905';
  Daten[2].Begjahr := '1990';
  Zeilen := TAnzeigeViewModel.Verbindungszeilen(Daten);
  CheckEquals(3, Length(Zeilen));
  CheckEquals('    42', Zeilen[0].Spalte[1]);
  CheckEquals('Muster, Anna v: Schmidt Lehrerin in Leipzig',
    Zeilen[0].Spalte[2]);
  CheckEquals('1900', Zeilen[0].Spalte[3]);
  CheckEquals('1980', Zeilen[0].Spalte[4]);
  CheckEquals('ooS1940K1920', Zeilen[0].Spalte[5]);
  CheckEquals('', Zeilen[1].Spalte[2]);
  CheckEquals('o-o 1910', Zeilen[1].Spalte[5]);
  CheckEquals('1905', Zeilen[2].Spalte[3]);
  CheckEquals('1990', Zeilen[2].Spalte[4]);
  SetLength(Daten, 0);
  Zeilen := TAnzeigeViewModel.Verbindungszeilen(Daten);
  CheckEquals(0, Length(Zeilen));
end;

procedure TAnzeigeViewModelTests.TestSprungdatenUmordnenUndLeeren;
var
  daten: TPersonenSprungdaten;
  nummer: Integer;
begin
  daten := TPersonenSprungdaten.Create;
  try
    daten.Setze(0, 12);
    daten.Setze(1, 0);
    daten.Setze(2, 34);
    Check(daten.Verschiebe(0, 2));
    Check(not daten.Nummer(0, nummer));
    Check(daten.Nummer(1, nummer));
    CheckEquals(34, nummer);
    Check(daten.Nummer(2, nummer));
    CheckEquals(12, nummer);
    Check(daten.Verschiebe(2, 0));
    Check(daten.Nummer(0, nummer));
    CheckEquals(12, nummer);
    Check(not daten.Verschiebe(-1, 0));
    Check(not daten.Nummer(3, nummer));
    daten.Leeren;
    Check(not daten.Nummer(0, nummer));
  finally
    daten.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPersonAusgewaehltNull;
begin
  CheckFalse(TAnzeigeViewModel.IstPersonAusgewaehlt(0),
    'Nummer 0 ist keine Auswahl');
end;

procedure TAnzeigeViewModelTests.TestPersonAusgewaehltPositiv;
begin
  Check(TAnzeigeViewModel.IstPersonAusgewaehlt(8), 'Nummer 8 ist Auswahl');
end;

procedure TAnzeigeViewModelTests.TestPersonAusgewaehltNegativ;
begin
  CheckFalse(TAnzeigeViewModel.IstPersonAusgewaehlt(-1),
    'negative Nummern sind keine Auswahl');
end;

procedure TAnzeigeViewModelTests.TestKommentarLeer;
begin
  CheckEquals('', TAnzeigeViewModel.KommentarMarker(''), 'kein Marker');
end;

procedure TAnzeigeViewModelTests.TestKommentarNurLeerzeichen;
begin
  CheckEquals('', TAnzeigeViewModel.KommentarMarker('   '),
    'Leerzeichen ist kein Kommentar');
end;

procedure TAnzeigeViewModelTests.TestKommentarMitText;
begin
  CheckEquals('T', TAnzeigeViewModel.KommentarMarker('adoptierte Kinder'),
    'Kommentar wird mit T markiert');
end;

procedure TAnzeigeViewModelTests.TestVerbindungenNull;
begin
  CheckEquals('Keine Verbindung',
    TAnzeigeViewModel.VerbindungenText(0));
end;

procedure TAnzeigeViewModelTests.TestVerbindungenEins;
begin
  CheckEquals('1 Verbindung',
    TAnzeigeViewModel.VerbindungenText(1));
end;

procedure TAnzeigeViewModelTests.TestVerbindungenDrei;
begin
  CheckEquals('3 Verbindungen',
    TAnzeigeViewModel.VerbindungenText(3));
end;

procedure TAnzeigeViewModelTests.TestVerbindungsKennungStandard;
begin
  CheckEquals('o-o', TAnzeigeViewModel.VerbindungsKennung('lebzeitl. Gemeinschaft'));
end;

procedure TAnzeigeViewModelTests.TestVerbindungsKennungEhes;
begin
  CheckEquals('oo', TAnzeigeViewModel.VerbindungsKennung('Ehes. 1890'));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarkerGeburt;
begin
  CheckEquals('* 1884',
    TAnzeigeViewModel.GeburtsMarker('1884', ''));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarkerTaufe;
begin
  CheckEquals('~ 1879',
    TAnzeigeViewModel.GeburtsMarker('', '1879'));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarkerLeer;
begin
  CheckEquals('', TAnzeigeViewModel.GeburtsMarker('', ''));
end;

procedure TAnzeigeViewModelTests.TestTodesMarkerSterbe;
begin
  CheckEquals('1963+ ',
    TAnzeigeViewModel.TodesMarker('02', '02', '1963', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestTodesMarkerBeerdigung;
begin
  CheckEquals('# 1963',
    TAnzeigeViewModel.TodesMarker('', '', '', '02', '02', '1963'));
end;

procedure TAnzeigeViewModelTests.TestTodesMarkerLeer;
begin
  CheckEquals('',
    TAnzeigeViewModel.TodesMarker('', '', '', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestElternZeile;
begin
  CheckEquals('     7 Mustermann Hans',
    TAnzeigeViewModel.ElternZeile(7, 'Mustermann', 'Hans'));
end;

procedure TAnzeigeViewModelTests.TestElternZeileGrosseNummer;
begin
  CheckEquals('1234567 Mustermann Hans',
    TAnzeigeViewModel.ElternZeile(1234567, 'Mustermann', 'Hans'),
    'Nummern ueber fuenf Stellen bleiben unverkuerzt');
end;

procedure TAnzeigeViewModelTests.TestPersonenElternAnzeige;
var
  Eltern: TPersonenElternDaten;
  Anzeige: TPersonenElternAnzeige;
begin
  Initialize(Eltern);
  Eltern.Vater.Gefunden := True;
  Eltern.Vater.Nummer := 12;
  Eltern.Vater.Name := 'Beispiel';
  Eltern.Vater.Vornamen := 'Alex';
  Eltern.Vater.Namex := 'AKA verh. Geburtsfamilie';
  Eltern.Vater.Beruf := 'Bauer'; Eltern.Vater.Lebensort := 'Hof';
  Eltern.Vater.Geschlecht := 'D';
  Eltern.Vater.Gebjahr := '1900';
  Eltern.Vater.Stjahr := '1980';
  Eltern.Mutter.Gefunden := True;
  Eltern.Mutter.Nummer := 34;
  Eltern.Mutter.Name := 'Muster';
  Eltern.Mutter.Vornamen := 'Sam';
  Eltern.Mutter.Taufjahr := '1901';
  Eltern.Mutter.Begjahr := '1981';
  Eltern.Mutter.Geschlecht := 'W';
  Eltern.Adoptivvater.Gefunden := False;
  Eltern.Adoptivvater.Nummer := 0;
  Eltern.Adoptivvater.Name := '';
  Eltern.Adoptivvater.Vornamen := '';
  Eltern.Adoptivvater.Geschlecht := '';
  Eltern.Adoptivmutter.Gefunden := False;
  Eltern.Adoptivmutter.Nummer := 0;
  Eltern.Adoptivmutter.Name := '';
  Eltern.Adoptivmutter.Vornamen := '';
  Eltern.Adoptivmutter.Geschlecht := '';
  Eltern.AdoptivvaterNummer := 0;
  Eltern.AdoptivmutterNummer := 0;

  Anzeige := TAnzeigeViewModel.PersonenElternAnzeige(Eltern);

  Check(Anzeige.NeutraleEltern);
  CheckEquals('    12 Beispiel, Alex v: Geburtsfamilie (1900-1980) Bauer in Hof',
    Anzeige.VaterText);
  CheckEquals('    34 Muster, Sam (1901-1981)', Anzeige.MutterText);
  CheckEquals(12, Anzeige.VaterNummer);
  CheckEquals(34, Anzeige.MutterNummer);
  Check(not Anzeige.AdoptivvaterSichtbar);
  Check(not Anzeige.AdoptivmutterSichtbar);
end;

procedure TAnzeigeViewModelTests.TestPersonenElternAnzeigeAdoptionFehlt;
var
  Eltern: TPersonenElternDaten;
  Anzeige: TPersonenElternAnzeige;
begin
  Initialize(Eltern);
  Eltern.Vater.Gefunden := False;
  Eltern.Vater.Nummer := 0;
  Eltern.Vater.Name := '';
  Eltern.Vater.Vornamen := '';
  Eltern.Vater.Geschlecht := '';
  Eltern.Mutter.Gefunden := False;
  Eltern.Mutter.Nummer := 0;
  Eltern.Mutter.Name := '';
  Eltern.Mutter.Vornamen := '';
  Eltern.Mutter.Geschlecht := '';
  Eltern.Adoptivvater.Gefunden := False;
  Eltern.Adoptivvater.Nummer := 0;
  Eltern.Adoptivvater.Name := '';
  Eltern.Adoptivvater.Vornamen := '';
  Eltern.Adoptivvater.Geschlecht := '';
  Eltern.Adoptivmutter.Gefunden := False;
  Eltern.Adoptivmutter.Nummer := 0;
  Eltern.Adoptivmutter.Name := '';
  Eltern.Adoptivmutter.Vornamen := '';
  Eltern.Adoptivmutter.Geschlecht := '';
  Eltern.AdoptivvaterNummer := 900;
  Eltern.AdoptivmutterNummer := 0;

  Anzeige := TAnzeigeViewModel.PersonenElternAnzeige(Eltern);

  Check(Anzeige.AdoptivvaterSichtbar);
  CheckEquals('A: 900 ?', Anzeige.AdoptivvaterText);
  CheckEquals('Adoptivvater: A: 900 ?', Anzeige.AdoptivvaterHinweis);
  CheckEquals(0, Anzeige.AdoptivvaterSprungnummer);
  CheckEquals('', Anzeige.VaterText);
  Check(not Anzeige.NeutraleEltern);
end;

procedure TAnzeigeViewModelTests.TestPersonenAlterGenau;
begin
  CheckEquals('13 T1 M 98 J ',
    TAnzeigeViewModel.PersonenAlter(
    '21', '01', '1971', '2069', '03', '03', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestPersonenAlterAusTaufe;
begin
  { Ohne Geburtsjahr greift die Taufe; dann nur Jahre. }
  CheckEquals('60 J ',
    TAnzeigeViewModel.PersonenAlter(
    '', '', '', '1950', '01', '01', '1890', '01', '01'));
end;

procedure TAnzeigeViewModelTests.TestPersonenAlterLeer;
begin
  CheckEquals('',
    TAnzeigeViewModel.PersonenAlter(
    '', '', '', '', '', '', '', '', ''));
end;

initialization
  RegisterTest(TAnzeigeViewModelTests.Suite);
end.
