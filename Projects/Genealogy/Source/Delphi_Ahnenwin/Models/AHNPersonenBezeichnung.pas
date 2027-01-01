unit AHNPersonenBezeichnung;

interface

procedure ErzeugePersonenKursbezeichnung(const ANachname, AVornamen,
  AFamilienname, AGeburtsjahr, ATaufjahr, ASterbejahr, ABegrabnisjahr: string;
  out AName, AGeburtsjahrAnzeige, ASterbejahrAnzeige: string); overload;
procedure ErzeugePersonenKursbezeichnung(const ANachname, AVornamen,
  AFamilienname, AGeburtsjahr, ATaufjahr, ASterbejahr, ABegrabnisjahr,
  ABeruf, ALebensort, ATodort, AGeburtsort: string;
  out AName, AGeburtsjahrAnzeige, ASterbejahrAnzeige, ABerufAnzeige,
  AOrtsanzeige: string); overload;
function PersonenJahresklammern(const AGeburtsjahr,
  ASterbejahr: string): string;
function PersonenBerufOrt(const ABeruf, AOrt: string): string;
function PersonenKursZusatz(const AGeburtsjahr, ASterbejahr, ABeruf,
  AOrt: string): string;
function PersonenNameSuchePasst(const ANachname, AVornamen, AFamilienname,
  AAKA, ASuche1, ASuche2: string): Boolean;

implementation

uses SysUtils;

function PrefixInList(const AWert, ASuche: string): Boolean;
var
  Wert, Suche: string;
  Start, Ende: Integer;
begin
  Suche := AnsiLowerCase(Trim(ASuche));
  Wert := AnsiLowerCase(Trim(AWert));
  Result := False;
  if Suche = '' then Exit;
  Start := 1;
  while Start <= Length(Wert) do
  begin
    while (Start <= Length(Wert)) and (Wert[Start] <= ' ') do Inc(Start);
    if (Start <= Length(Wert)) and
       (Copy(Wert, Start, Length(Suche)) = Suche) then
    begin
      Result := True;
      Exit;
    end;
    Ende := Start;
    while (Ende <= Length(Wert)) and not (Wert[Ende] in [',', ';']) do
      Inc(Ende);
    Start := Ende + 1;
  end;
end;

function PersonenNameSuchePasst(const ANachname, AVornamen, AFamilienname,
  AAKA, ASuche1, ASuche2: string): Boolean;
var
  Suche1, Suche2: string;

  function Passt(const ASuche: string): Boolean;
  begin
    Result := PrefixInList(ANachname, ASuche) or
      PrefixInList(AVornamen, ASuche) or
      PrefixInList(AFamilienname, ASuche) or PrefixInList(AAKA, ASuche);
  end;

begin
  Suche1 := Trim(ASuche1);
  Suche2 := Trim(ASuche2);
  Result := ((Suche1 <> '') or (Suche2 <> '')) and
    ((Suche1 = '') or Passt(Suche1)) and
    ((Suche2 = '') or Passt(Suche2));
end;

procedure ErzeugePersonenKursbezeichnung(const ANachname, AVornamen,
  AFamilienname, AGeburtsjahr, ATaufjahr, ASterbejahr, ABegrabnisjahr: string;
  out AName, AGeburtsjahrAnzeige, ASterbejahrAnzeige: string); overload;
var
  Nachname, Vornamen, Familienname: string;
begin
  Nachname := Trim(ANachname);
  Vornamen := Trim(AVornamen);
  Familienname := Trim(AFamilienname);
  if (Nachname <> '') and (Vornamen <> '') then
    AName := Nachname + ', ' + Vornamen
  else
    AName := Trim(Nachname + ' ' + Vornamen);
  if Familienname <> '' then
    AName := AName + ' v: ' + Familienname;

  AGeburtsjahrAnzeige := Trim(AGeburtsjahr);
  if AGeburtsjahrAnzeige = '' then
    AGeburtsjahrAnzeige := Trim(ATaufjahr);
  ASterbejahrAnzeige := Trim(ASterbejahr);
  if ASterbejahrAnzeige = '' then
    ASterbejahrAnzeige := Trim(ABegrabnisjahr);
end;

procedure ErzeugePersonenKursbezeichnung(const ANachname, AVornamen,
  AFamilienname, AGeburtsjahr, ATaufjahr, ASterbejahr, ABegrabnisjahr,
  ABeruf, ALebensort, ATodort, AGeburtsort: string;
  out AName, AGeburtsjahrAnzeige, ASterbejahrAnzeige, ABerufAnzeige,
  AOrtsanzeige: string); overload;
begin
  ErzeugePersonenKursbezeichnung(ANachname, AVornamen, AFamilienname,
    AGeburtsjahr, ATaufjahr, ASterbejahr, ABegrabnisjahr, AName,
    AGeburtsjahrAnzeige, ASterbejahrAnzeige);
  ABerufAnzeige := Trim(ABeruf);
  AOrtsanzeige := Trim(ALebensort);
  if AOrtsanzeige = '' then AOrtsanzeige := Trim(ATodort);
  if AOrtsanzeige = '' then AOrtsanzeige := Trim(AGeburtsort);
end;

function PersonenJahresklammern(const AGeburtsjahr,
  ASterbejahr: string): string;
var
  Geburtsjahr, Sterbejahr: string;
begin
  Geburtsjahr := Trim(AGeburtsjahr);
  Sterbejahr := Trim(ASterbejahr);
  if (Geburtsjahr = '') and (Sterbejahr = '') then
  begin
    Result := '';
    Exit;
  end;
  Result := ' (' + Geburtsjahr + '-' + Sterbejahr + ')';
end;

function PersonenKursZusatz(const AGeburtsjahr, ASterbejahr, ABeruf,
  AOrt: string): string;
var
  BerufOrt: string;
begin
  Result := PersonenJahresklammern(AGeburtsjahr, ASterbejahr);
  BerufOrt := PersonenBerufOrt(ABeruf, AOrt);
  if (Result <> '') and (BerufOrt <> '') then Result := Result + ' ';
  Result := Result + BerufOrt;
end;

function PersonenBerufOrt(const ABeruf, AOrt: string): string;
var
  Beruf, Ort: string;
begin
  Beruf := Trim(ABeruf);
  Ort := Trim(AOrt);
  Result := Beruf;
  if Ort <> '' then
  begin
    if Beruf <> '' then Result := Result + ' in '
    else Result := Result + 'in ';
    Result := Result + Ort;
  end;
end;

end.
