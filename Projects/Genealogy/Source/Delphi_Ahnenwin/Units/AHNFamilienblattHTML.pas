unit AHNFamilienblattHTML;

interface

uses Classes;

type
  TFamilienblattEheDaten = record
    Verbindung, HTag, HMonat, HJahr, HOrt, HTrauzeugen, HQuelle: string;
    SaTag, SaMonat, SaJahr, SaOrt, SaTrauzeugen, SaQuelle: string;
    SchTag, SchMonat, SchJahr, SchOrt, SchQuelle: string;
  end;
  TFamilienblattAdoptivPerson = record
    Vorhanden: Boolean;
    Name, Vornamen, Beruf: string;
  end;
  TFamilienblattAdoptivEltern = record
    Vater, Mutter: TFamilienblattAdoptivPerson;
  end;
  TFamilienblattAdoptivPersonen = array of TFamilienblattAdoptivPerson;
  TFamilienblattPersonKopf = record
    Name, Vornamen, ID, Religion, Beruf, Hausname, Geburtsjahr, Sterbejahr: string;
  end;
  TFamilienblattKopfOptionen = record
    ID, Religion, Beruf, Hausname, Datensatznummer: Boolean;
  end;
  TFamilienblattLebensdaten = record
    Gebtag, Gebmonat, Gebjahr, Gebort, Gebquelle: string;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufquelle, Taufpaten: string;
    Sttag, Stmonat, Stjahr, Stort, Stquelle, Todesursache, Alter: string;
    Begtag, Begmonat, Begjahr, Begort, Begquelle, Lebensort: string;
  end;
  TFamilienblattLebensOptionen = record
    Quellen, Taufpaten, Todesursachen, SterbeAlter: Boolean;
  end;
  TFamilienblattPersonZusatz = record
    Quelle, Schreibweisen: string;
  end;
  TFamilienblattVerwandtenKopf = record
    Nummer: Integer;
    Name, Vornamen, Religion, ID, Quelle, Schreibweisen, Beruf, Hausname: string;
  end;
  TFamilienblattVerwandtenOptionen = record
    Religion, ID, Datensatznummer, Quellen, Schreibweisen, Beruf, Hausname: Boolean;
  end;
  TFamilienblattOrtAktion = (foaGeburt, foaTaufe, foaTod, foaBestattung);
  TFamilienblattOrtVorbereiten = procedure(AArt: TFamilienblattOrtAktion;
    const AOrt: string) of object;
  TFamilienblattEhepartner = record
    Gefunden: Boolean;
    Partner, Vater, Mutter: TFamilienblattAdoptivPerson;
    Leben: TFamilienblattLebensdaten;
  end;
  TFamilienblattEhenBeginnen = function: Boolean of object;
  TFamilienblattEheLesen = function(out AEhe: TFamilienblattEheDaten;
    out APartner: TFamilienblattEhepartner): Boolean of object;
  TFamilienblattEheWeiter = procedure of object;

procedure SchreibeFamilienblattEhe(var ADatei: TextFile;
  const ADaten: TFamilienblattEheDaten; AQuellen, ATrauzeugen: Boolean);
procedure SchreibeFamilienblattElternEhe(var ADatei: TextFile;
  const ADaten: TFamilienblattEheDaten; AQuellen: Boolean);
procedure SchreibeFamilienblattAdoption(var ADatei: TextFile;
  const ADaten: TFamilienblattAdoptivEltern);
procedure SchreibeFamilienblattPersonKopf(var ADatei: TextFile; ANummer: Integer;
  const ADaten: TFamilienblattPersonKopf; const AOptionen: TFamilienblattKopfOptionen);
procedure SchreibeFamilienblattLebensdaten(var ADatei: TextFile;
  const ADaten: TFamilienblattLebensdaten; const AOptionen: TFamilienblattLebensOptionen);
procedure SchreibeFamilienblattPersonZusatz(var ADatei: TextFile;
  const ADaten: TFamilienblattPersonZusatz; AQuellen, ASchreibweisen: Boolean);
function PersonenfelderAlsHTML(const AKommentar: string;
  AMitUID, AMitAenderung: Boolean): string;
procedure SchreibeFamilienblattKommentar(var ADatei: TextFile;
  const AKommentar: string; AMitUID, AMitAenderung, AMitText: Boolean);
procedure SchreibeFamilienblattVerwandtenPersonenfelder(var ADatei: TextFile;
  const AKommentar: string; AMitUID, AMitAenderung: Boolean);
procedure SchreibeFamilienblattKommentarzeilen(var ADatei: TextFile;
  AZeilen: TStrings);
procedure SchreibeFamilienblattVerwandtenKopf(var ADatei: TextFile;
  const APraefix: string; const ADaten: TFamilienblattVerwandtenKopf;
  const AOptionen: TFamilienblattVerwandtenOptionen);
procedure SchreibeFamilienblattDokumentKopf(var ADatei: TextFile;
  const ADatenpfad: string);
procedure SchreibeFamilienblattDokumentFuss(var ADatei: TextFile;
  const ADatum: string);
procedure SchreibeFamilienblattVerwandtenLebensdaten(var ADatei: TextFile;
  const ADaten: TFamilienblattLebensdaten; const AOptionen: TFamilienblattLebensOptionen;
  AOrtVorbereiten: TFamilienblattOrtVorbereiten);
function FamilienblattVerwandtenEhePraefix(const ADaten: TFamilienblattEheDaten): string;
function FamilienblattVerwandtenEhepartner(const ADaten: TFamilienblattEhepartner;
  AOrtVorbereiten: TFamilienblattOrtVorbereiten): string;
procedure SchreibeFamilienblattVerwandtenEhen(var ADatei: TextFile;
  ABeginnen: TFamilienblattEhenBeginnen; ALesen: TFamilienblattEheLesen;
  AWeiter: TFamilienblattEheWeiter; AOrtVorbereiten: TFamilienblattOrtVorbereiten);
function SchreibeFamilienblattVerwandtenAdoptiveltern(var ADatei: TextFile;
  const ADaten: TFamilienblattAdoptivEltern): Boolean;
function SchreibeFamilienblattAdoptivkinder(var ADatei: TextFile;
  const ADaten: TFamilienblattAdoptivPersonen): Boolean;

implementation

uses SysUtils, AHNHelpers, AHNVirtuelleFelder;

function FamilienblattAdoptivName(const APerson: TFamilienblattAdoptivPerson): string;
begin
  Result := APerson.Name + ' ' + APerson.Vornamen;
  if Trim(APerson.Beruf) <> '' then Result := Result + ', ' + APerson.Beruf;
end;

function SchreibeFamilienblattVerwandtenAdoptiveltern(var ADatei: TextFile;
  const ADaten: TFamilienblattAdoptivEltern): Boolean;
var
  Text: string;
begin
  Text := '';
  if ADaten.Vater.Vorhanden then
  begin
    Text := FamilienblattAdoptivName(ADaten.Vater);
    if ADaten.Mutter.Vorhanden then
    begin
      if Trim(Text) <> '' then Text := Text + ' und ';
      Text := Text + FamilienblattAdoptivName(ADaten.Mutter);
    end;
  end;
  Result := Trim(Text) <> '';
  if Result then WriteLn(ADatei, 'adoptiert von ' + Text + '<BR>');
end;

function SchreibeFamilienblattAdoptivkinder(var ADatei: TextFile;
  const ADaten: TFamilienblattAdoptivPersonen): Boolean;
var
  I: Integer;
  Text: string;
begin
  Text := '';
  for I := 0 to Length(ADaten) - 1 do
  begin
    if I > 0 then Text := Text + '; ';
    Text := Text + FamilienblattAdoptivName(ADaten[I]);
  end;
  Result := Trim(Text) <> '';
  if Result then WriteLn(ADatei, 'adoptierte: ' + Text + '<BR>');
end;

procedure SchreibeFamilienblattVerwandtenEhen(var ADatei: TextFile;
  ABeginnen: TFamilienblattEhenBeginnen; ALesen: TFamilienblattEheLesen;
  AWeiter: TFamilienblattEheWeiter; AOrtVorbereiten: TFamilienblattOrtVorbereiten);
var
  Ehe: TFamilienblattEheDaten;
  Partner: TFamilienblattEhepartner;
  Text: string;
begin
  if not ABeginnen then Exit;
  while ALesen(Ehe, Partner) do
  begin
    Text := FamilienblattVerwandtenEhePraefix(Ehe) +
      FamilienblattVerwandtenEhepartner(Partner, AOrtVorbereiten);
    WriteLn(ADatei, Text + '<BR>');
    AWeiter;
  end;
end;

function FamilienblattVerwandtenEhepartner(const ADaten: TFamilienblattEhepartner;
  AOrtVorbereiten: TFamilienblattOrtVorbereiten): string;
var
  Datum: string;

  function Name(const APerson: TFamilienblattAdoptivPerson;
    AVornamenTrimmen: Boolean): string;
  var
    Vornamen: string;
  begin
    Vornamen := APerson.Vornamen;
    if AVornamenTrimmen then Vornamen := Trim(Vornamen);
    Result := UmlautObercase(APerson.Name) + ' ' + Vornamen;
    if Trim(APerson.Beruf) <> '' then Result := Result + ', ' + APerson.Beruf;
  end;
begin
  Result := '';
  if ADaten.Gefunden then Result := Name(ADaten.Partner, False);
  if ADaten.Vater.Vorhanden or ADaten.Mutter.Vorhanden then
  begin
    if ADaten.Vater.Vorhanden then
      Result := Result + ' &lt' + Name(ADaten.Vater, False);
    Result := Result + '/';
    if ADaten.Mutter.Vorhanden then
      Result := Result + Name(ADaten.Mutter, True) + '&gt'
    else
      Result := Result + '&gt;';
  end;
  if (Trim(ADaten.Leben.Gebjahr) <> '') or (Trim(ADaten.Leben.Gebort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.Leben.Gebtag + '.' +
      ADaten.Leben.Gebmonat + '.' + ADaten.Leben.Gebjahr);
    Result := Result + ' * ' + Datum + ' ' + ADaten.Leben.Gebort;
  end;
  if (Trim(ADaten.Leben.Taufjahr) <> '') or (Trim(ADaten.Leben.Taufort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.Leben.Tauftag + '.' +
      ADaten.Leben.Taufmonat + '.' + ADaten.Leben.Taufjahr);
    Result := Result + ' ~ ' + Datum + ' ' + ADaten.Leben.Taufort;
  end;
  if (Trim(ADaten.Leben.Stjahr) <> '') or (Trim(ADaten.Leben.Stort) <> '') then
  begin
    AOrtVorbereiten(foaTod, ADaten.Leben.Stort);
    Datum := DatumNormalisiertUnit1(ADaten.Leben.Sttag + '.' +
      ADaten.Leben.Stmonat + '.' + ADaten.Leben.Stjahr);
    Result := Result + ' + ' + Datum + ' ' + ADaten.Leben.Stort;
  end;
end;

function FamilienblattVerwandtenEhePraefix(const ADaten: TFamilienblattEheDaten): string;
var
  Datum: string;
begin
  if (Trim(ADaten.SaJahr) <> '') or (Trim(ADaten.SaOrt) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.SaTag + '.' + ADaten.SaMonat + '.' + ADaten.SaJahr);
    Result := 'oo (S) ' + Datum + ' ' + ADaten.SaOrt + ': ';
  end
  else if (Trim(ADaten.HJahr) <> '') or (Trim(ADaten.HOrt) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.HTag + '.' + ADaten.HMonat + '.' + ADaten.HJahr);
    if Pos('Ehes', ADaten.Verbindung) > 0 then
    begin
      if ADaten.Verbindung = 'HK' then
        Result := 'oo (K) ' + Datum + ' ' + ADaten.HOrt + ' '
      else
        Result := 'oo ' + Datum + ' ' + ADaten.HOrt + ' ';
    end
    else
      Result := 'o-o ' + Datum + ' ' + ADaten.HOrt + ': ';
  end
  else if Pos('Ehes', ADaten.Verbindung) > 0 then
    Result := 'oo : '
  else
    Result := 'o-o ' + ADaten.HJahr + ' ' + ADaten.HOrt + ': ';
end;

procedure SchreibeFamilienblattVerwandtenLebensdaten(var ADatei: TextFile;
  const ADaten: TFamilienblattLebensdaten; const AOptionen: TFamilienblattLebensOptionen;
  AOrtVorbereiten: TFamilienblattOrtVorbereiten);
const
  Einrueckung = '              ';
var
  Quelle, Datum, Todesursache, Alter: string;

  function Quellenzusatz(const AQuelle: string): string;
  begin
    Result := '';
    if AOptionen.Quellen and (Trim(AQuelle) <> '') then
      Result := ' [' + AQuelle + ']';
  end;
begin
  if (ADaten.Gebjahr <> '') or (ADaten.Gebort <> '') then
  begin
    Quelle := Quellenzusatz(ADaten.Gebquelle);
    AOrtVorbereiten(foaGeburt, ADaten.Gebort);
    Datum := DatumNormalisiertUnit1(ADaten.Gebtag + '.' + ADaten.Gebmonat + '.' + ADaten.Gebjahr);
    WriteLn(ADatei, Einrueckung + '* ' + Datum + ' ' + ADaten.Gebort + Quelle + '<BR>');
  end;
  if (ADaten.Taufjahr <> '') or (ADaten.Taufort <> '') then
  begin
    Quelle := Quellenzusatz(ADaten.Taufquelle);
    AOrtVorbereiten(foaTaufe, ADaten.Taufort);
    Datum := DatumNormalisiertUnit1(ADaten.Tauftag + '.' + ADaten.Taufmonat + '.' + ADaten.Taufjahr);
    WriteLn(ADatei, Einrueckung + '~ ' + Datum + ' ' + ADaten.Taufort + Quelle + '<BR>');
  end;
  if AOptionen.Taufpaten and (Trim(ADaten.Taufpaten) <> '') then
    WriteLn(ADatei, Einrueckung + '   Taufpate(n): ' + ADaten.Taufpaten + '<BR>');
  Todesursache := '';
  if AOptionen.Todesursachen and (Trim(ADaten.Todesursache) <> '') then
    Todesursache := ' (' + ADaten.Todesursache + ')';
  if (ADaten.Stjahr <> '') or (ADaten.Stort <> '') then
  begin
    Alter := '';
    if AOptionen.SterbeAlter and (ADaten.Alter <> '') then
      Alter := ' (' + ADaten.Alter + ')';
    Quelle := Quellenzusatz(ADaten.Stquelle);
    AOrtVorbereiten(foaTod, ADaten.Stort);
    Datum := DatumNormalisiertUnit1(ADaten.Sttag + '.' + ADaten.Stmonat + '.' + ADaten.Stjahr);
    WriteLn(ADatei, Einrueckung + '+ ' + Datum + ' ' + ADaten.Stort +
      Todesursache + Alter + Quelle + '<BR>');
  end;
  if (ADaten.Begjahr <> '') or (ADaten.Begort <> '') then
  begin
    Quelle := Quellenzusatz(ADaten.Begquelle);
    AOrtVorbereiten(foaBestattung, ADaten.Begort);
    Datum := DatumNormalisiertUnit1(ADaten.Begtag + '.' + ADaten.Begmonat + '.' + ADaten.Begjahr);
    WriteLn(ADatei, Einrueckung + '# ' + Datum + ' ' + ADaten.Begort + Quelle + '<BR>');
  end;
  if Trim(ADaten.Lebensort) <> '' then
    WriteLn(ADatei, Einrueckung + 'Lebt(e) in ' + ADaten.Lebensort + '<BR>');
end;

procedure SchreibeFamilienblattDokumentKopf(var ADatei: TextFile;
  const ADatenpfad: string);
begin
  WriteLn(ADatei, '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0//EN//">');
  WriteLn(ADatei, '<link rel="stylesheet" href="' + ADatenpfad +
    'style.css" type="text/css">');
  WriteLn(ADatei, '<!--Converted from AHNENWIN 5.1 (2013) by Heribert Reitmeier-->');
  WriteLn(ADatei, '<HTML>');
  WriteLn(ADatei, '<BODY>');
  WriteLn(ADatei, '<B>Familienblatt</B><HR>');
end;

procedure SchreibeFamilienblattDokumentFuss(var ADatei: TextFile;
  const ADatum: string);
begin
  WriteLn(ADatei, '<BR><BR><BR>');
  WriteLn(ADatei, '<HR>');
  WriteLn(ADatei, 'AHNENWIN 5.1 / ' + ADatum);
  WriteLn(ADatei, '</BODY>');
  WriteLn(ADatei, '</HTML>');
end;

procedure SchreibeFamilienblattVerwandtenKopf(var ADatei: TextFile;
  const APraefix: string; const ADaten: TFamilienblattVerwandtenKopf;
  const AOptionen: TFamilienblattVerwandtenOptionen);
var
  Info, Text: string;
begin
  Info := '';
  if AOptionen.Religion and (Trim(ADaten.Religion) <> '') then
    Info := ', ' + ADaten.Religion;
  if AOptionen.ID and (ADaten.ID <> '') then
    Info := Info + ' (ID: ' + ADaten.ID + ')';
  WriteLn(ADatei, '<DL><DT>');
  Text := APraefix + '<b>' + UmlautObercase(ADaten.Name) + ' ' + ADaten.Vornamen;
  if AOptionen.Datensatznummer then
    Text := Text + ' (DS ' + IntToStr(ADaten.Nummer) + ')';
  WriteLn(ADatei, Text + Info + '</B><BR>');
  WriteLn(ADatei, '</DT><DD>');
  if AOptionen.Quellen and (Trim(ADaten.Quelle) <> '') then
    WriteLn(ADatei, 'Qu.: ' + ADaten.Quelle + '<BR>');
  if AOptionen.Schreibweisen and (Trim(ADaten.Schreibweisen) <> '') then
    WriteLn(ADatei, 'Schreibweisen: ' + Trim(ADaten.Schreibweisen) + '<BR>');
  if AOptionen.Beruf and (Trim(ADaten.Beruf) <> '') then
    WriteLn(ADatei, '              ' + ADaten.Beruf + '<BR>');
  if AOptionen.Hausname and (Trim(ADaten.Hausname) <> '') then
    WriteLn(ADatei, '              ' + ADaten.Hausname + '<BR>');
end;

procedure SchreibeFamilienblattPersonZusatz(var ADatei: TextFile;
  const ADaten: TFamilienblattPersonZusatz; AQuellen, ASchreibweisen: Boolean);
begin
  if AQuellen and (ADaten.Quelle <> '') then
    WriteLn(ADatei, 'Qu.: ' + ADaten.Quelle + '<BR>');
  if ASchreibweisen and (Trim(ADaten.Schreibweisen) <> '') then
    WriteLn(ADatei, 'Schreibweisen: ' + Trim(ADaten.Schreibweisen) + '<BR>');
end;

function PersonenfelderAlsHTML(const AKommentar: string;
  AMitUID, AMitAenderung: Boolean): string;
begin
  Result := PersonenfelderFuerAusgabe(AKommentar, AMitUID, AMitAenderung);
  if Result = '' then Exit;
  Result := StringReplace(Result, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, '<BR>', [rfReplaceAll]) + '<BR>';
end;

procedure SchreibeFamilienblattVerwandtenPersonenfelder(var ADatei: TextFile;
  const AKommentar: string; AMitUID, AMitAenderung: Boolean);
var
  Text: string;
begin
  Text := PersonenfelderAlsHTML(AKommentar, AMitUID, AMitAenderung);
  if Text <> '' then WriteLn(ADatei, '              ' + Text);
end;

procedure SchreibeFamilienblattKommentarzeilen(var ADatei: TextFile;
  AZeilen: TStrings);
var
  I: Integer;
begin
  for I := 0 to AZeilen.Count - 1 do
    WriteLn(ADatei, AZeilen[I] + '<BR>');
end;

procedure SchreibeFamilienblattKommentar(var ADatei: TextFile;
  const AKommentar: string; AMitUID, AMitAenderung, AMitText: Boolean);
var
  Text, Zeile: string;
begin
  Text := PersonenfelderAlsHTML(AKommentar, AMitUID, AMitAenderung);
  if Text <> '' then WriteLn(ADatei, Text);
  if AMitText and (Trim(SichtbarerKommentar(AKommentar)) <> '') then
  begin
    Text := SichtbarerKommentar(AKommentar);
    while Pos(#10, Text) > 0 do
    begin
      Zeile := Copy(Text, 1, Pos(#10, Text) - 1);
      if (Zeile <> '') and (Zeile[Length(Zeile)] = #13) then
        Delete(Zeile, Length(Zeile), 1);
      WriteLn(ADatei, Zeile + '<BR>');
      Delete(Text, 1, Pos(#10, Text));
    end;
    WriteLn(ADatei, Text + '<BR>');
  end;
end;

procedure SchreibeFamilienblattLebensdaten(var ADatei: TextFile;
  const ADaten: TFamilienblattLebensdaten; const AOptionen: TFamilienblattLebensOptionen);
var
  Quelle, Datum, Todesursache, Alter: string;

  function Quellenzusatz(const AQuelle: string): string;
  begin
    Result := '';
    if AOptionen.Quellen and (AQuelle <> '') then Result := ' [' + AQuelle + ']';
  end;
begin
  Quelle := Quellenzusatz(ADaten.Gebquelle);
  if (Trim(ADaten.Gebjahr) <> '') or (Trim(ADaten.Gebort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.Gebtag + '.' + ADaten.Gebmonat + '.' + ADaten.Gebjahr);
    WriteLn(ADatei, '* ' + Datum + ' ' + ADaten.Gebort + Quelle + '<BR>');
  end;
  Quelle := Quellenzusatz(ADaten.Taufquelle);
  if (Trim(ADaten.Taufjahr) <> '') or (Trim(ADaten.Taufort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.Tauftag + '.' + ADaten.Taufmonat + '.' + ADaten.Taufjahr);
    WriteLn(ADatei, '~ ' + Datum + ' ' + ADaten.Taufort + Quelle + '<BR>');
  end;
  if AOptionen.Taufpaten and (Trim(ADaten.Taufpaten) <> '') then
    WriteLn(ADatei, '   Taufpate(n): ' + ADaten.Taufpaten + '<BR>');
  Quelle := Quellenzusatz(ADaten.Stquelle);
  if (Trim(ADaten.Stjahr) <> '') or (Trim(ADaten.Stort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.Sttag + '.' + ADaten.Stmonat + '.' + ADaten.Stjahr);
    Todesursache := '';
    Alter := '';
    if AOptionen.Todesursachen and (Trim(ADaten.Todesursache) <> '') then
      Todesursache := ' (' + ADaten.Todesursache + ')';
    if AOptionen.SterbeAlter and (Trim(ADaten.Alter) <> '') then
      Alter := ' (' + ADaten.Alter + ')';
    WriteLn(ADatei, '+ ' + Datum + ' ' + ADaten.Stort + Todesursache + Alter + Quelle + '<BR>');
  end;
  Quelle := Quellenzusatz(ADaten.Begquelle);
  if (Trim(ADaten.Begjahr) <> '') or (Trim(ADaten.Begort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(ADaten.Begtag + '.' + ADaten.Begmonat + '.' + ADaten.Begjahr);
    WriteLn(ADatei, '# ' + Datum + ' ' + ADaten.Begort + Quelle + '<BR>');
  end;
  if Trim(ADaten.Lebensort) <> '' then
    WriteLn(ADatei, 'Lebt(e) in ' + ADaten.Lebensort + '<BR>');
end;

procedure SchreibeFamilienblattPersonKopf(var ADatei: TextFile; ANummer: Integer;
  const ADaten: TFamilienblattPersonKopf; const AOptionen: TFamilienblattKopfOptionen);
var
  Zusatz, Text: string;
begin
  Zusatz := '';
  if AOptionen.ID and (ADaten.ID <> '') then
    Zusatz := ' (ID: ' + ADaten.ID + ')';
  if AOptionen.Religion and (Trim(ADaten.Religion) <> '') then
    Zusatz := ', ' + ADaten.Religion + Zusatz;
  if AOptionen.Beruf and (Trim(ADaten.Beruf) <> '') then
    Zusatz := Zusatz + ', ' + ADaten.Beruf;
  if AOptionen.Hausname and (Trim(ADaten.Hausname) <> '') then
    Zusatz := Zusatz + ', ' + ADaten.Hausname;
  if Trim(ADaten.Geburtsjahr) <> '' then
  begin
    Zusatz := Zusatz + ' (' + ADaten.Geburtsjahr + ' - ';
    if Trim(ADaten.Sterbejahr) <> '' then
      Zusatz := Zusatz + ADaten.Sterbejahr + ')'
    else
      Zusatz := Zusatz + ')';
  end
  else if Trim(ADaten.Sterbejahr) <> '' then
    Zusatz := Zusatz + ' ( - ' + ADaten.Sterbejahr + ')';
  Text := '<small><B>' + UmlautObercase(ADaten.Name) + ' ' + ADaten.Vornamen;
  if AOptionen.Datensatznummer then
    Text := Text + ' (DS ' + IntToStr(ANummer) + ')';
  WriteLn(ADatei, Text + Zusatz + '</B><HR>');
end;

procedure SchreibeFamilienblattAdoption(var ADatei: TextFile;
  const ADaten: TFamilienblattAdoptivEltern);
var
  Text: string;

  procedure Ergaenze(const APerson: TFamilienblattAdoptivPerson);
  begin
    if not APerson.Vorhanden then Exit;
    if Text <> '' then Text := Text + ' und ';
    Text := Text + APerson.Name + ' ' + APerson.Vornamen;
    if Trim(APerson.Beruf) <> '' then
      Text := Text + ', ' + APerson.Beruf;
  end;
begin
  Text := '';
  Ergaenze(ADaten.Vater);
  Ergaenze(ADaten.Mutter);
  if Trim(Text) <> '' then
    WriteLn(ADatei, 'adoptiert von ' + Text + '<BR>');
end;

procedure SchreibeFamilienblattElternEhe(var ADatei: TextFile;
  const ADaten: TFamilienblattEheDaten; AQuellen: Boolean);
var
  Datum, Quelle, Text: AnsiString;
begin
  if Pos('Ehes', ADaten.Verbindung) > 0 then
  begin
    Quelle := '';
    if AQuellen and (Trim(ADaten.HQuelle) <> '') then
      Quelle := ' [' + ADaten.HQuelle + ']';
    if Trim(ADaten.HJahr) <> '' then
    begin
      Datum := ADaten.HTag + '.' + ADaten.HMonat + '.' + ADaten.HJahr;
      Text := DatumNormalisiertUnit1(Datum);
      WriteLn(ADatei, 'oo (S) ' + Text + ' ' + ADaten.HOrt + Quelle + '<BR>');
    end;
    if ADaten.HTag = 'HK' then
      WriteLn(ADatei, 'oo (K) ' + ADaten.HJahr + ' ' + ADaten.HOrt + '<BR>')
    else
      WriteLn(ADatei, 'oo ' + ADaten.HJahr + ' ' + ADaten.HOrt + '<BR>');
  end
  else
    WriteLn(ADatei, 'oo <BR>');
  if Pos('geschieden', ADaten.Verbindung) > 0 then
  begin
    Datum := ADaten.SchTag + '.' + ADaten.SchMonat + '.' + ADaten.SchJahr;
    Text := DatumNormalisiertUnit1(Datum);
    WriteLn(ADatei, 'o-o ' + Text + ' ' + ADaten.SchOrt + '<BR>');
  end;
  if Pos('getrennt', ADaten.Verbindung) > 0 then
  begin
    Datum := ADaten.SchTag + '.' + ADaten.SchMonat + '.' + ADaten.SchJahr;
    Text := DatumNormalisiertUnit1(Datum);
    WriteLn(ADatei, 'o|o ' + Text + ' ' + ADaten.SchOrt + '<BR>');
  end;
end;

procedure SchreibeFamilienblattEhe(var ADatei: TextFile;
  const ADaten: TFamilienblattEheDaten; AQuellen, ATrauzeugen: Boolean);
var
  Datum, Quelle, Text: AnsiString;
begin
  Quelle := '';
  if AQuellen and (Trim(ADaten.SaQuelle) <> '') then
    Quelle := ' [' + ADaten.SaQuelle + ']';
  if (Trim(ADaten.SaJahr) <> '') or (Trim(ADaten.SaOrt) <> '') then
  begin
    Datum := ADaten.SaTag + '.' + ADaten.SaMonat + '.' + ADaten.SaJahr;
    Text := DatumNormalisiertUnit1(Datum);
    WriteLn(ADatei, 'oo (S): ' + Text + ' ' + ADaten.SaOrt + Quelle + '<BR>');
    if ATrauzeugen and (Trim(ADaten.SaTrauzeugen) <> '') then
      WriteLn(ADatei, 'TZ: ' + ADaten.SaTrauzeugen + '<BR>');
  end;
  Quelle := '';
  if AQuellen and (Trim(ADaten.HQuelle) <> '') then
    Quelle := ' [' + ADaten.HQuelle + ']';
  if (Trim(ADaten.HJahr) <> '') or (Trim(ADaten.HOrt) <> '') then
  begin
    Datum := ADaten.HTag + '.' + ADaten.HMonat + '.' + ADaten.HJahr;
    Text := DatumNormalisiertUnit1(Datum);
    if Pos('Ehes', ADaten.Verbindung) > 0 then
    begin
      if ADaten.HTag = 'HK' then
        WriteLn(ADatei, 'oo (K) ' + Text + ' ' + ADaten.HOrt + Quelle + '<BR>')
      else
        WriteLn(ADatei, 'oo ' + Text + ' ' + ADaten.HOrt + Quelle + '<BR>');
    end
    else if Pos('and', ADaten.Verbindung) > 0 then
      WriteLn(ADatei, 'o-o ' + Text + ' ' + ADaten.HOrt + Quelle + '<BR>');
    if ATrauzeugen and (Trim(ADaten.HTrauzeugen) <> '') then
      WriteLn(ADatei, 'TZ: ' + ADaten.HTrauzeugen + '<BR>');
  end;
  Quelle := '';
  if AQuellen and (Trim(ADaten.SchQuelle) <> '') then
    Quelle := ' [' + ADaten.SchQuelle + ']';
  if (Trim(ADaten.SchJahr) <> '') or (Trim(ADaten.SchOrt) <> '') then
  begin
    Datum := ADaten.SchTag + '.' + ADaten.SchMonat + '.' + ADaten.SchJahr;
    Text := DatumNormalisiertUnit1(Datum);
    WriteLn(ADatei, 'o|o ' + Text + ' ' + ADaten.SchOrt + Quelle + '<BR>');
  end;
end;

end.
