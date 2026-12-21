unit AHNFamilienblattHTML;

interface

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

implementation

uses SysUtils, AHNHelpers;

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
