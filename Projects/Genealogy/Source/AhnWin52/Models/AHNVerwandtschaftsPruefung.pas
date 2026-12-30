unit AHNVerwandtschaftsPruefung;

interface

type
  TVerwandtschaftPerson = record
    Nummer, Vater, Mutter: Integer;
  end;
  TVerwandtschaftAnzeigePerson = record
    Nummer: Integer;
    Name, Vornamen, Geburtsjahr, Taufjahr: AnsiString;
  end;
  TVerwandtschaftsQuelle = class
  public
    procedure Oeffne; virtual; abstract;
    function SuchePerson(ANummer: Integer;
      out APerson: TVerwandtschaftPerson): Boolean; virtual; abstract;
    function SucheVerbindungen(ANummer: Integer): Boolean; virtual; abstract;
    function VerbindungVerfuegbar: Boolean; virtual; abstract;
    function VerbindungsPerson: Integer; virtual; abstract;
    function VerbindungsPartner: Integer; virtual; abstract;
    procedure NaechsteVerbindung; virtual; abstract;
  end;

function HabenGemeinsameVorfahren(AQuelle: TVerwandtschaftsQuelle;
  AErste, AZweite: Integer): Boolean;
function FormatiereVerwandtschaftsperson(
  const APerson: TVerwandtschaftAnzeigePerson): AnsiString;

implementation

uses SysUtils, AHNVerwandtschaftsFormat, AHNLebensdatenUIStrings;

function FormatiereVerwandtschaftsperson(
  const APerson: TVerwandtschaftAnzeigePerson): AnsiString;
begin
  Result := APerson.Name + ' ' + APerson.Vornamen;
  if Trim(APerson.Geburtsjahr) <> '' then
    Result := Result + LebensdatenGeburt + APerson.Geburtsjahr
  else if Trim(APerson.Taufjahr) <> '' then
    Result := Result + LebensdatenTaufe + APerson.Taufjahr;
  Result := Result + ' [DS: ' + IntToStr(APerson.Nummer) + ']';
end;

function HabenGemeinsameVorfahren(AQuelle: TVerwandtschaftsQuelle;
  AErste, AZweite: Integer): Boolean;
var
  ErsteListe, ZweiteListe, NummerText, Block: AnsiString;
  Person: TVerwandtschaftPerson;
  I, Nummer: Integer;

  procedure NummerAnhaengen(var AListe: AnsiString; ANummer: Integer);
  var
    S: AnsiString;
  begin
    S := '';
    FormatiereGrafikNummer(ANummer, S);
    AListe := AListe + S + '*';
  end;

  function IstInErsterListe(ANummer: Integer): Boolean;
  var
    S: AnsiString;
  begin
    S := '';
    FormatiereGrafikNummer(ANummer, S);
    Result := Pos(S + '*', ErsteListe) > 0;
  end;

begin
  Result := False;
  ErsteListe := '';
  NummerText := '';
  AQuelle.Oeffne;
  if AQuelle.SuchePerson(AErste, Person) then
    NummerAnhaengen(ErsteListe, Person.Nummer);
  I := 1;
  while Length(ErsteListe) >= 7 * I do
  begin
    Block := Copy(ErsteListe, 7 * I - 6, 6);
    if Trim(Block) = '000000' then Break;
    Nummer := StrToInt(Block);
    if Nummer > 0 then
    begin
      if AQuelle.SuchePerson(Nummer, Person) then
      begin
        if Person.Vater > 0 then NummerAnhaengen(ErsteListe, Person.Vater);
        if Person.Mutter > 0 then NummerAnhaengen(ErsteListe, Person.Mutter);
      end;
      if (Nummer <> AErste) and AQuelle.SucheVerbindungen(Nummer) then
        while AQuelle.VerbindungVerfuegbar and
          (AQuelle.VerbindungsPerson = AErste) do
        begin
          if AQuelle.VerbindungsPartner > 0 then
          begin
            FormatiereGrafikNummer(AQuelle.VerbindungsPartner, NummerText);
            if Pos(NummerText, ErsteListe) = 0 then
              ErsteListe := ErsteListe + NummerText + '*';
          end;
          AQuelle.NaechsteVerbindung;
        end;
    end;
    Inc(I);
  end;

  ZweiteListe := '';
  AQuelle.Oeffne;
  if AQuelle.SuchePerson(AZweite, Person) then
  begin
    if IstInErsterListe(Person.Nummer) then
    begin
      Result := True;
      Exit;
    end;
    NummerAnhaengen(ZweiteListe, Person.Nummer);
  end;
  I := 1;
  while Length(ZweiteListe) >= 7 * I do
  begin
    Block := Copy(ZweiteListe, 7 * I - 6, 6);
    if Trim(Block) = '000000' then Exit;
    Nummer := StrToInt(Block);
    if (Nummer > 0) and AQuelle.SuchePerson(Nummer, Person) then
    begin
      if Person.Vater > 0 then
      begin
        if IstInErsterListe(Person.Vater) then
        begin
          Result := True;
          Exit;
        end;
        NummerAnhaengen(ZweiteListe, Person.Vater);
      end;
      if Person.Mutter > 0 then
      begin
        if IstInErsterListe(Person.Mutter) then
        begin
          Result := True;
          Exit;
        end;
        NummerAnhaengen(ZweiteListe, Person.Mutter);
      end;
    end;
    Inc(I);
  end;
end;

end.
