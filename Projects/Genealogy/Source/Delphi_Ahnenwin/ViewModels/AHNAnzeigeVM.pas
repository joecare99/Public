unit AHNAnzeigeVM;

{-------------------------------------------------------------------------------
  AHNAnzeigeVM (formerly Unit1) - ViewModel der Personenanzeige (TForm1).

  Die Funktionen dieser Unit bereiten die Sichtdaten der Personenanzeige auf:
  Auswahl der Aktionen, Kommentar-Markierung, Verbindungstexte, Elternzeile,
  Geburts-/Sterbe-Marker und das Personenalter. Sie enthalten keine Forms oder
  direkten BDE-Zugriffe und sind darum ohne UI per
  DUnit testbar (Tests\TestAnzeige.pas). Seit B4.3 bereitet sie ausserdem
  die Ergebnisse der Bildsuche auf; die Dateiarbeit liegt im Service
  AHNBildService.

  Die View bleibt in AHNHauptfenster.pas: TForm1.anzeigen (005D42BC) und die
  von ihr gerufenen Teilschritte setzen die Ergebnisse in die Controls. Das
  Die fachliche Altersrechnung liegt in AHNWinModel (005D3A70).
  Historische Adressen und Besonderheiten
  werden nicht veraendert.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, AHNViewModel, AHNWinModel, AHNBildService, AHNEheSignale,
  AHNPersonenlisteVertrag, AHNPersonenDaten, AHNVorfahrenVertrag;

type
  TKindAnzeigezeile = record
    Rasterzeile: TPersonenKindRasterzeile;
    Beziehungen: TKindBeziehungen;
  end;
  TKindAnzeigezeilen = array of TKindAnzeigezeile;

  TBeziehungsListeViewModel = class
  private
    FPersonen: TBeziehungsPersonenModel;
    FDarstellen: TBeziehungsPersonDarstellen;
    FAnzahl: Integer;
  public
    constructor Create(ADarstellen: TBeziehungsPersonDarstellen);
    destructor Destroy; override;
    procedure EmpfangePerson(ANummer: Integer;
      const AName, AVornamen: string);
    property Anzahl: Integer read FAnzahl;
  end;

  TAnzeigeViewModel = class(TViewModelBase)
  public
    { 005D42EC/005D42FC: neu1 und schen1 nur bei ausgewaehlter Person. }
    class function IstPersonAusgewaehlt(ANummer: Integer): Boolean; static;
    { Ein Kommentar wird in Label20 mit "T" markiert. }
    class function KommentarMarker(const AKommentar: AnsiString): AnsiString; static;
    { Label6 der Verbindungsliste. }
    class function VerbindungenText(ANAnzahl: Integer): AnsiString; static;
    { "o-o" bzw. "oo" bei Ehes - die im Original korrigierte Invertierung. }
    class function VerbindungsKennung(const AVerbind: AnsiString): AnsiString; static;
    class function Verbindungszeilen(
      const ADaten: TPersonenVerbindungen): TEheZeilen; static;
    class function Kinderzeile(const AKind: TPersonenKindDaten;
      const AVerbindung: string): TPersonenKindRasterzeile; static;
    class function Kinderzeilen(const AEintraege: TKindEintraege;
      const APartner: TPersonenPartnerNummern): TKindAnzeigezeilen; static;
    class function GesammelteKinderzeilen(
      const APrimaer, AZusatz, AAdoptiv: TPersonenKinder;
      const APartner: TPersonenPartnerNummern; APerson: Integer;
      const AGeschlecht: string; out AHatAdoptiv,
      AHatZusatz: Boolean): TKindAnzeigezeilen; static;
    class function Verwandtenzeile(const APerson: TVerwandtenPerson):
      TVerwandtenRasterzeile; static;
    class function PartnersucheZeile(const ADaten: TPartnersucheDaten):
      TVerwandtenRasterzeile; static;
    class function VorfahrenUntertitel(const AName, AVornamen: string;
      const ADaten: TVorfahrentitelDaten; AMitReligion: Boolean): string; static;
    { Spalte 3 der Verbindungsliste: Geburts- oder Taufjahr. }
    class function GeburtsMarker(const AGebjahr, ATaufjahr: AnsiString): AnsiString; static;
    { Spalte 4 der Verbindungsliste: Sterbe- oder Beerdigungsjahr. }
    class function TodesMarker(const ASttag, ASmonat, ASjahr,
      ABegtag, ABegmonat, ABegjahr: AnsiString): AnsiString; static;
    { Edit1/Edit2 der Eltern: Nummer sechsstellig rechtsbuendig. }
    class function ElternZeile(ANummer: Integer; const AName,
      AVornamen: AnsiString): AnsiString; static;
    class function PersonenElternAnzeige(
      const AEltern: TPersonenElternDaten): TPersonenElternAnzeige; static;
    { 005D3A70: Personenalter, delegiert an das Modell. }
    class function PersonenAlter(const AGebtag, AGebmonat, AGebjahr,
      AStjahr, AStmonat, ASttag, ATaufjahr, ATaufmonat,
      ATauftag: AnsiString): AnsiString; static;
    { B4.3/005D4E57: Bildsuche an den Service delegieren. AIndex entspricht
      gIntWert129, AJpg/ABmp den Original-Kandidaten gStrWert12/14. }
    class function PersonenbildArt(const ADatenPfad: string; ANummer: Integer;
      var AIndex: Integer; var AJpg, ABmp: string): TBildArt; static;
  end;

function VorfahrenAlphabetzeile(const ADaten: TVorfahrenAlphabetDaten):
  TVorfahrenAlphabetZeile;
function VorfahrenVorschauzeile(const ANummer, AText: string): string;
function VorfahrenDoppelverweis(ANummer: Integer): string;
procedure VorfahrenEhequelleErmitteln(const ADaten: TVorfahrenEheDaten;
  AMitQuellen: Boolean; const AZugriff: TVorfahrenQuelleZugriff;
  out AQuellentitel: string);
function SpitzVorfahrenStandesamtFormatieren(
  ALeseWert: TSpitzVorfahrenEheWertLesen; AMitQuellen, AMitTrauzeugen: Boolean;
  out AText: AnsiString): Boolean;
function VorfahrenEhezeile(const ADaten: TVorfahrenEheDaten;
  const AText, ALetzteQuelle: string; AMitQuellen, AMitTrauzeugen: Boolean;
  var ANummerText, ADatumText: string): string;
function VorfahrenPersonenkopf(const ADaten: TVorfahrenPersonenKopf;
  const AOptionen: TVorfahrenPersonenOptionen): TVorfahrenPersonenAnzeige;
function VorfahrenLebenszeilen(const ADaten: TVorfahrenLebensdaten;
  const AText: string; AMitQuellen: Boolean; var ANummerText,
  ADatumText: string): string;

implementation

uses AHNHelpers, StrUtils, AHNVorfahrenUIStrings, AHNFamilienname,
  AHNPersonenBezeichnung;

function SpitzVorfahrenStandesamtFormatieren(
  ALeseWert: TSpitzVorfahrenEheWertLesen; AMitQuellen, AMitTrauzeugen: Boolean;
  out AText: AnsiString): Boolean;
var
  Teil: AnsiString;
begin
  { Der historische Verbindungslauf liest das Feld auch ohne Ausgabezeichen. }
  TAnzeigeViewModel.VerbindungsKennung(ALeseWert(sveVerbindung));
  Result := (ALeseWert(sveSaJahr) <> '') or (ALeseWert(sveSaOrt) <> '');
  if not Result then Exit;
  AText := VorfahrenStandesamtPraefix;
  Teil := DatumNormalisiertUnit1(ALeseWert(sveSaTag));
  AText := AText + Teil + '.';
  Teil := DatumNormalisiertUnit1(ALeseWert(sveSaMonat));
  AText := AText + Teil + '.';
  Teil := DatumNormalisiertUnit1(ALeseWert(sveSaJahr));
  AText := AText + Teil + '.';
  Teil := DatumNormalisiertUnit1(ALeseWert(sveSaOrt));
  AText := AText + Teil;
  if AMitQuellen and (ALeseWert(sveQuelle) <> '') then
    AText := AText + VorfahrenQuellePraefix + ALeseWert(sveQuelle) +
      VorfahrenQuelleSuffix;
  if AMitTrauzeugen and (ALeseWert(sveTrauzeugen) <> '') then
    AText := AText + VorfahrenTrauzeugenPraefix + ALeseWert(sveTrauzeugen);
end;

procedure VorfahrenEhequelleErmitteln(const ADaten: TVorfahrenEheDaten;
  AMitQuellen: Boolean; const AZugriff: TVorfahrenQuelleZugriff;
  out AQuellentitel: string);
var
  QuelleSuchen: Boolean;
begin
  if Pos('Ehes', ADaten.Verbindung) > 0 then
    QuelleSuchen := (Trim(ADaten.SaJahr) <> '') or (Trim(ADaten.SaOrt) <> '')
  else
    QuelleSuchen := (Trim(ADaten.HJahr) <> '') or (Trim(ADaten.HOrt) <> '');
  if AMitQuellen and QuelleSuchen then
    AZugriff.Suchen(Trim(ADaten.Verbindung));
  if AMitQuellen and (QuelleSuchen or ((Pos('Ehes', ADaten.Verbindung) = 0)
    and (Pos('geschieden', ADaten.Verbindung) > 0))) then
    AQuellentitel := AZugriff.Lesen
  else
    AQuellentitel := '';
end;

constructor TBeziehungsListeViewModel.Create(ADarstellen: TBeziehungsPersonDarstellen);
begin
  inherited Create;
  FPersonen := TBeziehungsPersonenModel.Create;
  FDarstellen := ADarstellen;
end;

destructor TBeziehungsListeViewModel.Destroy;
begin
  FPersonen.Free;
  inherited Destroy;
end;

procedure TBeziehungsListeViewModel.EmpfangePerson(ANummer: Integer;
  const AName, AVornamen: string);
begin
  if FPersonen.MerkePerson(ANummer) then
    FAnzahl := FDarstellen(ANummer, AName, AVornamen);
end;

class function TAnzeigeViewModel.IstPersonAusgewaehlt(ANummer: Integer): Boolean;
begin
  Result := ANummer > 0;
end;

class function TAnzeigeViewModel.KommentarMarker(
  const AKommentar: AnsiString): AnsiString;
begin
  if Trim(AKommentar) <> '' then
    Result := 'T'
  else
    Result := '';
end;

class function TAnzeigeViewModel.VerbindungenText(ANAnzahl: Integer): AnsiString;
begin
  if ANAnzahl = 0 then
    Result := 'Keine Verbindung'
  else if ANAnzahl = 1 then
    Result := '1 Verbindung'
  else
    Result := IntToStr(ANAnzahl) + ' Verbindungen';
end;

class function TAnzeigeViewModel.VerbindungsKennung(
  const AVerbind: AnsiString): AnsiString;
begin
  if Pos('Ehes', AVerbind) > 0 then
    Result := 'oo'
  else
    Result := 'o-o';
end;

class function TAnzeigeViewModel.Verbindungszeilen(
  const ADaten: TPersonenVerbindungen): TEheZeilen;
var
  I: Integer;
  Kennung, Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
  NamexParts: TNamexTeile;
begin
  SetLength(Result, Length(ADaten));
  for I := 0 to High(ADaten) do
  begin
    Result[I].Nummer := ADaten[I].Nummer;
    if ADaten[I].Nummer > 0 then
    begin
      Result[I].Spalte[1] := Format('%6s', [IntToStr(ADaten[I].Nummer)]);
      ZerlegeNamex(ADaten[I].Namex, NamexParts);
      ErzeugePersonenKursbezeichnung(ADaten[I].Name, ADaten[I].Vornamen,
        NamexParts.Familienname, ADaten[I].Gebjahr, ADaten[I].Taufjahr,
        ADaten[I].Stjahr, ADaten[I].Begjahr, ADaten[I].Beruf,
        ADaten[I].Lebensort, ADaten[I].Stort, ADaten[I].Gebort, Name,
        BirthYear, DeathYear, Beruf, Ort);
      BerufOrt := PersonenBerufOrt(Beruf, Ort);
      Result[I].Spalte[2] := Name;
      if BerufOrt <> '' then
        Result[I].Spalte[2] := Result[I].Spalte[2] + ' ' + BerufOrt;
      Result[I].Spalte[3] := BirthYear;
      Result[I].Spalte[4] := DeathYear;
    end;
    Kennung := VerbindungsKennung(ADaten[I].Verbindungsart);
    Result[I].Spalte[5] := Kennung;
    if Trim(ADaten[I].Trennungsjahr) <> '' then
      Result[I].Spalte[5] := Result[I].Spalte[5] + 'S' + ADaten[I].Trennungsjahr;
    if Trim(ADaten[I].Heiratsjahr) <> '' then
      if Kennung = 'oo' then
        Result[I].Spalte[5] := Result[I].Spalte[5] + 'K' + ADaten[I].Heiratsjahr
      else
        Result[I].Spalte[5] := Result[I].Spalte[5] + ' ' + ADaten[I].Heiratsjahr;
  end;
end;

class function TAnzeigeViewModel.Kinderzeile(const AKind: TPersonenKindDaten;
  const AVerbindung: string): TPersonenKindRasterzeile;
var
  Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
  NamexParts: TNamexTeile;
begin
  Result.Nummer := AKind.Nummer;
  Result.Spalte[0] := '';
  Result.Spalte[1] := Format('%6s', [IntToStr(AKind.Nummer)]);
  ZerlegeNamex(AKind.Namex, NamexParts);
  ErzeugePersonenKursbezeichnung(AKind.Name, AKind.Vornamen,
    NamexParts.Familienname, AKind.Gebjahr, AKind.Taufjahr,
    AKind.Stjahr, AKind.Begjahr, AKind.Beruf, AKind.Lebensort,
    AKind.Stort, AKind.Gebort, Name, BirthYear, DeathYear, Beruf, Ort);
  BerufOrt := PersonenBerufOrt(Beruf, Ort);
  Result.Spalte[2] := Name;
  if BerufOrt <> '' then
    Result.Spalte[2] := Result.Spalte[2] + ' ' + BerufOrt;
  Result.Spalte[3] := BirthYear;
  Result.Spalte[4] := DeathYear;
  Result.Spalte[5] := AVerbindung;
end;

class function TAnzeigeViewModel.GesammelteKinderzeilen(
  const APrimaer, AZusatz, AAdoptiv: TPersonenKinder;
  const APartner: TPersonenPartnerNummern; APerson: Integer;
  const AGeschlecht: string; out AHatAdoptiv,
  AHatZusatz: Boolean): TKindAnzeigezeilen;
var
  Sammlung: TKindSammlung;
begin
  Sammlung := TKindSammlung.Create;
  try
    Sammlung.Sammle(APrimaer, AZusatz, AAdoptiv, APerson, AGeschlecht);
    Result := Kinderzeilen(Sammlung.Eintraege, APartner);
    AHatAdoptiv := Sammlung.HatAdoptiv;
    AHatZusatz := Sammlung.ZusatzKinder;
  finally
    Sammlung.Free;
  end;
end;

class function TAnzeigeViewModel.Kinderzeilen(const AEintraege: TKindEintraege;
  const APartner: TPersonenPartnerNummern): TKindAnzeigezeilen;
var
  I, J: Integer;
  PrimaerRoman, ZusatzRoman, Verbindung: AnsiString;
begin
  SetLength(Result, Length(AEintraege));
  for I := 0 to High(AEintraege) do
  begin
    Verbindung := '';
    for J := 0 to High(APartner) do
      if (AEintraege[I].PartnerNummer > 0) and
         (AEintraege[I].PartnerNummer = APartner[J]) then
      begin
        if AEintraege[I].Herkunft = khZusatz then
        begin
          RoemischeZahl(J + 1, ZusatzRoman);
          Verbindung := '   ' + ZusatzRoman;
        end
        else
        begin
          RoemischeZahl(J + 1, PrimaerRoman);
          Verbindung := '   ' + PrimaerRoman;
        end;
        Break;
      end;
    Result[I].Rasterzeile := Kinderzeile(AEintraege[I].Daten, Verbindung);
    Result[I].Beziehungen := AEintraege[I].Beziehungen;
    if kbAdoptiert in Result[I].Beziehungen then
      Result[I].Rasterzeile.Spalte[0] := 'A';
  end;
end;

function VorfahrenAlphabetzeile(
  const ADaten: TVorfahrenAlphabetDaten): TVorfahrenAlphabetZeile;
var
  Tag, Monat, Jahr, Zeichen: string;
  Zeile: TVorfahrenAlphabetZeile;

  function Datum: string;
  begin
    Zeile.LetzterDatumstext := Tag + '.' + Monat + '.' + Jahr;
    Zeile.LetztesDatum := DatumNormalisiertUnit1(Zeile.LetzterDatumstext);
    Result := Zeichen + Zeile.LetztesDatum + '.';
  end;

begin
  Zeile.Name := ADaten.Name + ' ' + ADaten.Vornamen;
  Zeile.Geburtszusatz := '';
  Zeile.Sterbezusatz := '';
  Zeile.Geburtsjahr := '';
  Zeile.Sterbejahr := '';
  Zeile.LetzterDatumstext := '';
  Zeile.LetztesDatum := '';
  Zeile.HatGeburt := False;
  Zeile.HatTod := False;
  if Trim(ADaten.Gebjahr) <> '' then
  begin
    Tag := ADaten.Gebtag; Monat := ADaten.Gebmonat; Jahr := ADaten.Gebjahr;
    Zeichen := ' * ';
    Zeile.HatGeburt := True;
  end
  else if Trim(ADaten.Taufjahr) <> '' then
  begin
    Tag := ADaten.Tauftag; Monat := ADaten.Taufmonat; Jahr := ADaten.Taufjahr;
    Zeichen := ' ~ ';
    Zeile.HatGeburt := True;
  end;
  if Zeile.HatGeburt then
  begin
    Zeile.Geburtsjahr := Jahr;
    Zeile.Geburtszusatz := Datum;
  end;
  if Trim(ADaten.Stjahr) <> '' then
  begin
    Tag := ADaten.Sttag; Monat := ADaten.Stmonat; Jahr := ADaten.Stjahr;
    Zeile.HatTod := True;
  end
  else if Trim(ADaten.Begjahr) <> '' then
  begin
    Tag := ADaten.Begtag; Monat := ADaten.Begmonat; Jahr := ADaten.Begjahr;
    Zeile.HatTod := True;
  end;
  if Zeile.HatTod then
  begin
    Zeichen := ' + ';
    Zeile.Sterbejahr := Jahr;
    Zeile.Sterbezusatz := Datum;
  end;
  Result := Zeile;
end;

function VorfahrenDoppelverweis(ANummer: Integer): string;
begin
  Result := VorfahrenDoppelverweisPraefix + IntToStr(ANummer);
end;

function VorfahrenVorschauzeile(const ANummer, AText: string): string;
var
  Nummer: string;
begin
  Result := AText;
  Nummer := Trim(ANummer);
  if (Nummer <> '') and (Nummer <> Trim(AText)) then
    Result := Nummer + ' ' + AText;
end;

function VorfahrenEhezeile(const ADaten: TVorfahrenEheDaten;
  const AText, ALetzteQuelle: string; AMitQuellen, AMitTrauzeugen: Boolean;
  var ANummerText, ADatumText: string): string;

  procedure SetzeDatum(const ATag, AMonat, AJahr: string);
  begin
    ANummerText := ATag + '.' + AMonat + '.' + AJahr;
    ADatumText := DatumNormalisiertUnit1(ANummerText);
  end;


begin
  Result := AText;
  if Pos('Ehes', ADaten.Verbindung) > 0 then
  begin
    if (Trim(ADaten.SaJahr) <> '') or (Trim(ADaten.SaOrt) <> '') then
    begin
      SetzeDatum(ADaten.SaTag, ADaten.SaMonat, ADaten.SaJahr);
      Result := Result + #13#10 + 'ooS ' + ADatumText + ' ' + ADaten.SaOrt;
      if AMitTrauzeugen and (Trim(ADaten.SaTrauzeugen) <> '') then
        Result := Result + ' (TZ: ' + ADaten.SaTrauzeugen + ')';
      if AMitQuellen and (Trim(ADaten.Verbindung) <> ALetzteQuelle) then
        Result := Result + #13#10 + '[Qu: ' + ADaten.Quellentitel + ']';
    end;
  end
  else
  begin
    if (Trim(ADaten.HJahr) <> '') or (Trim(ADaten.HOrt) <> '') then
    begin
      SetzeDatum(ADaten.HTag, ADaten.HMonat, ADaten.HJahr);
      if ADaten.HTag = 'HK' then
        Result := Result + #13#10 + 'oo ' + ADatumText + ' ' + ADaten.HOrt
      else
        Result := Result + #13#10 + 'ooK ' + ADatumText + ' ' + ADaten.HOrt;
      if AMitTrauzeugen and (Trim(ADaten.Trauzeugen) <> '') then
        Result := Result + ' (TZ: ' + ADaten.Trauzeugen + ')';
      if AMitQuellen then
        Result := Result + #13#10 + '[Qu: ' + ADaten.Quellentitel + ']';
    end
    else if Pos('ander', ADaten.Verbindung) > 0 then
      Result := Result + #13#10 + 'oo';
    if Pos('geschieden', ADaten.Verbindung) > 0 then
    begin
      SetzeDatum(ADaten.SchTag, ADaten.SchMonat, ADaten.SchJahr);
      Result := Result + #13#10 + 'o-o ' + ADatumText + ' ' + ADaten.SchOrt;
      if AMitQuellen then
        Result := Result + #13#10 + '[Qu: ' + ADaten.Quellentitel + ']';
    end;
  end;
end;

function VorfahrenPersonenkopf(const ADaten: TVorfahrenPersonenKopf;
  const AOptionen: TVorfahrenPersonenOptionen): TVorfahrenPersonenAnzeige;
var
  Name: string;
begin
  Result.Kek := Trim(RightStr('            ' + Trim(Zahl25(ADaten.Kek)), 12));
  Result.LetzterTextpuffer := Result.Kek;
  Name := ADaten.Name;
  if AOptionen.Grossbuchstaben then
  begin
    Name := UmlautObercase(Name);
    Result.LetzterTextpuffer := Name;
  end;
  Result.Name := Name + ' ' + ADaten.Vornamen;
  Result.Sortierzeile := ADaten.Name + ' ' + ADaten.Vornamen + #15 +
    Zahl25(ADaten.Kek);
  Result.Text := Result.Name;
  if AOptionen.Religion and (Trim(ADaten.Religion) <> '') then
    Result.Text := Result.Text + ', ' + ADaten.Religion;
  if AOptionen.Beruf and (Trim(ADaten.Beruf) <> '') then
    Result.Text := Result.Text + ', ' + ADaten.Beruf;
  if AOptionen.Hausname and (Trim(ADaten.Hausname) <> '') then
    Result.Text := Result.Text + ', ' + ADaten.Hausname;
  if AOptionen.ID and (Trim(ADaten.ID) <> '') then
    Result.Text := Result.Text + ' [ID: ' + ADaten.ID + ']';
  if AOptionen.Datensatznummer then
    Result.Text := Result.Text + ' [DS: ' + IntToStr(ADaten.Nummer) + ']';
  Result.Untertitel := Result.Text + ' (' + ADaten.Geburtsjahr + '-' +
    ADaten.Sterbejahr + ')';
end;


function VorfahrenLebenszeilen(const ADaten: TVorfahrenLebensdaten;
  const AText: string; AMitQuellen: Boolean; var ANummerText,
  ADatumText: string): string;

  procedure Ereignis(const AMarker, ATag, AMonat, AJahr, AOrt: string);
  begin
    ANummerText := ATag + '.' + AMonat + '.' + AJahr;
    ADatumText := DatumNormalisiertUnit1(ANummerText);
    Result := Result + #13#10 + AMarker + ' ' + ADatumText + ' ' + AOrt;
  end;

begin
  Result := AText;
  if (Trim(ADaten.Gebjahr) <> '') or (Trim(ADaten.Gebort) <> '') then
    Ereignis('*', ADaten.Gebtag, ADaten.Gebmonat, ADaten.Gebjahr, ADaten.Gebort);
  if (Trim(ADaten.Taufjahr) <> '') or (Trim(ADaten.Taufort) <> '') then
    Ereignis('~', ADaten.Tauftag, ADaten.Taufmonat, ADaten.Taufjahr, ADaten.Taufort);
  if (Trim(ADaten.Stjahr) <> '') or (Trim(ADaten.Stort) <> '') then
  begin
    Ereignis('+', ADaten.Sttag, ADaten.Stmonat, ADaten.Stjahr, ADaten.Stort);
    if AMitQuellen then
      Result := Result + ' [Qu.: ' + ADaten.Quellet + ']';
  end;
  if (Trim(ADaten.Begjahr) <> '') or (Trim(ADaten.Begort) <> '') then
  begin
    Ereignis('#', ADaten.Begtag, ADaten.Begmonat, ADaten.Begjahr, ADaten.Begort);
    if AMitQuellen then
      Result := Result + ' [Qu.: ' + ADaten.Quelleb + ']';
  end;
  if Trim(ADaten.Lebensort) <> '' then
    Result := Result + #13#10 + 'lebt(e) in ' + ADaten.Lebensort +
      ' [Qu.: ' + ADaten.Quelleg + ']';
  if Trim(ADaten.Quelleg) <> '' then
    Result := Result + #13#10 + 'Quelle: ' + ADaten.Quelleg;
end;

class function TAnzeigeViewModel.VorfahrenUntertitel(const AName, AVornamen: string;
  const ADaten: TVorfahrentitelDaten; AMitReligion: Boolean): string;
begin
  Result := 'Vorfahren von' + UmlautObercase(AName) + ' ' + AVornamen;
  if AMitReligion and (ADaten.Religion <> '') then
    Result := Result + '; ' + ADaten.Religion;
  if ADaten.Geburtsjahr <> '' then
    Result := Result + ', ' + ADaten.Geburtsjahr + ' - '
  else
    Result := Result + ' ( - ';
  Result := Result + ADaten.Sterbejahr + ')';
end;

class function TAnzeigeViewModel.Verwandtenzeile(
  const APerson: TVerwandtenPerson): TVerwandtenRasterzeile;
var
  Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
  NamexParts: TNamexTeile;
begin
  Result.Nummer := APerson.Nummer;
  Result.Spalte[0] := IntToStr(APerson.Nummer);
  ZerlegeNamex(APerson.Namex, NamexParts);
  ErzeugePersonenKursbezeichnung(APerson.Name, APerson.Vornamen,
    NamexParts.Familienname, APerson.Gebjahr, APerson.Taufjahr,
    APerson.Sterbejahr, APerson.Begjahr, APerson.Beruf, APerson.Lebensort,
    APerson.Stort, APerson.Gebort, Name, BirthYear, DeathYear, Beruf, Ort);
  BerufOrt := PersonenBerufOrt(Beruf, Ort);
  Result.Spalte[1] := Name;
  if BerufOrt <> '' then
    Result.Spalte[1] := Result.Spalte[1] + ' ' + BerufOrt;
  Result.Spalte[2] := BirthYear;
  Result.Spalte[3] := DeathYear;
end;

class function TAnzeigeViewModel.PartnersucheZeile(
  const ADaten: TPartnersucheDaten): TVerwandtenRasterzeile;
var
  Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
  NamexParts: TNamexTeile;
begin
  Result.Nummer := ADaten.Nummer;
  Result.Spalte[0] := IntToStr(ADaten.Nummer);
  ZerlegeNamex(ADaten.Namex, NamexParts);
  ErzeugePersonenKursbezeichnung(ADaten.Name, ADaten.Vornamen,
    NamexParts.Familienname, ADaten.Gebjahr, ADaten.Taufjahr,
    ADaten.Stjahr, ADaten.Begjahr, ADaten.Beruf, ADaten.Lebensort,
    ADaten.Stort, ADaten.Gebort, Name, BirthYear, DeathYear, Beruf, Ort);
  BerufOrt := PersonenBerufOrt(Beruf, Ort);
  Result.Spalte[1] := Name;
  if BerufOrt <> '' then
    Result.Spalte[1] := Result.Spalte[1] + ' ' + BerufOrt;
  Result.Spalte[2] := Trim(PersonenJahresklammern(BirthYear, DeathYear));
  if Trim(ADaten.SaJahr) <> '' then
    Result.Spalte[3] := 'ooS ' + ADaten.SaJahr
  else if Pos('Ehes', ADaten.Verbindung) > 0 then
    Result.Spalte[3] := 'ooK ' + ADaten.HJahr
  else
    Result.Spalte[3] := 'o-o ' + ADaten.HJahr;
end;

class function TAnzeigeViewModel.GeburtsMarker(const AGebjahr,
  ATaufjahr: AnsiString): AnsiString;
begin
  if Trim(AGebjahr) <> '' then
    Result := '* ' + AGebjahr
  else if Trim(ATaufjahr) <> '' then
    Result := '~ ' + ATaufjahr
  else
    Result := '';
end;

class function TAnzeigeViewModel.TodesMarker(const ASttag, ASmonat, ASjahr,
  ABegtag, ABegmonat, ABegjahr: AnsiString): AnsiString;
begin
  if Trim(ASttag + ' ' + ASmonat + ' ' + ASjahr) <> '' then
    Result := ASjahr + '+ '
  else if Trim(ABegtag + ' ' + ABegmonat + ' ' + ABegjahr) <> '' then
    Result := '# ' + ABegjahr
  else
    Result := '';
end;

class function TAnzeigeViewModel.ElternZeile(ANummer: Integer;
  const AName, AVornamen: AnsiString): AnsiString;
begin
  Result := Format('%6s', [IntToStr(ANummer)]) + ' ' + AName + ' ' + AVornamen;
end;

class function TAnzeigeViewModel.PersonenElternAnzeige(
  const AEltern: TPersonenElternDaten): TPersonenElternAnzeige;

  function ElternPersonenText(const APerson: TElternPersonDaten): string;
  var
    Name, BirthYear, DeathYear, Beruf, Ort: string;
    NamexParts: TNamexTeile;
  begin
    ZerlegeNamex(APerson.Namex, NamexParts);
    ErzeugePersonenKursbezeichnung(APerson.Name, APerson.Vornamen,
      NamexParts.Familienname, APerson.Gebjahr, APerson.Taufjahr,
      APerson.Stjahr, APerson.Begjahr, APerson.Beruf, APerson.Lebensort,
      APerson.Stort, APerson.Gebort, Name, BirthYear, DeathYear, Beruf, Ort);
    Result := Name + PersonenKursZusatz(BirthYear, DeathYear, Beruf, Ort);
  end;

  function ElternZeilePerson(const APerson: TElternPersonDaten): string;
  begin
    Result := Format('%6s', [IntToStr(APerson.Nummer)]) + ' ' +
      ElternPersonenText(APerson);
  end;
begin
  Result.NeutraleEltern := TElternModel.SindNeutraleEltern(AEltern);
  Result.VaterNummer := 0;
  Result.VaterText := '';
  if AEltern.Vater.Gefunden then
  begin
    Result.VaterNummer := AEltern.Vater.Nummer;
    Result.VaterText := ElternZeilePerson(AEltern.Vater);
  end;
  Result.MutterNummer := 0;
  Result.MutterText := '';
  if AEltern.Mutter.Gefunden then
  begin
    Result.MutterNummer := AEltern.Mutter.Nummer;
    Result.MutterText := ElternZeilePerson(AEltern.Mutter);
  end;

  Result.AdoptivvaterSichtbar := AEltern.AdoptivvaterNummer > 0;
  Result.AdoptivvaterSprungnummer := 0;
  Result.AdoptivvaterText := '';
  Result.AdoptivvaterHinweis := '';
  if Result.AdoptivvaterSichtbar then
  begin
    if AEltern.Adoptivvater.Gefunden then
    begin
      Result.AdoptivvaterSprungnummer := AEltern.Adoptivvater.Nummer;
      Result.AdoptivvaterText := 'A: ' + ElternZeilePerson(AEltern.Adoptivvater);
    end
    else
      Result.AdoptivvaterText := 'A: ' +
        IntToStr(AEltern.AdoptivvaterNummer) + ' ?';
    Result.AdoptivvaterHinweis := 'Adoptivvater: ' +
      Result.AdoptivvaterText;
  end;

  Result.AdoptivmutterSichtbar := AEltern.AdoptivmutterNummer > 0;
  Result.AdoptivmutterSprungnummer := 0;
  Result.AdoptivmutterText := '';
  Result.AdoptivmutterHinweis := '';
  if Result.AdoptivmutterSichtbar then
  begin
    if AEltern.Adoptivmutter.Gefunden then
    begin
      Result.AdoptivmutterSprungnummer := AEltern.Adoptivmutter.Nummer;
      Result.AdoptivmutterText := 'A: ' + ElternZeilePerson(AEltern.Adoptivmutter);
    end
    else
      Result.AdoptivmutterText := 'A: ' +
        IntToStr(AEltern.AdoptivmutterNummer) + ' ?';
    Result.AdoptivmutterHinweis := 'Adoptivmutter: ' +
      Result.AdoptivmutterText;
  end;
end;

class function TAnzeigeViewModel.PersonenAlter(const AGebtag, AGebmonat,
  AGebjahr, AStjahr, AStmonat, ASttag, ATaufjahr, ATaufmonat,
  ATauftag: AnsiString): AnsiString;
begin
  Result := TAHNWinModel.PersonenAlter(AGebtag, AGebmonat, AGebjahr,
    AStjahr, AStmonat, ASttag, ATaufjahr, ATaufmonat, ATauftag);
end;

class function TAnzeigeViewModel.PersonenbildArt(const ADatenPfad: string;
  ANummer: Integer; var AIndex: Integer; var AJpg, ABmp: string): TBildArt;
begin
  AIndex := Ord('a');
  AJpg := TBildService.FindeBild(ADatenPfad, ANummer, AIndex, '.jpg');
  ABmp := TBildService.FindeBild(ADatenPfad, ANummer, AIndex, '.bmp');
  Result := TBildService.BildArt(AJpg, ABmp);
end;

end.
