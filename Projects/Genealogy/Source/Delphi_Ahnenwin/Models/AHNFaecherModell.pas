unit AHNFaecherModell;

interface

uses AHNFaecherQuelle;

const
  FaecherMaxGenerationen = 8;
  FaecherHalbwinkel = 112;

type
  TFaecherPersonen = array of TFaecherPerson;
  TFaecherCluster = array of WideString;

function ErmittleFaecher(AQuelle: TFaecherQuelle; AProband,
  AGenerationen: Integer): TFaecherPersonen;
function FaecherRadius(AGeneration, AGenerationen: Integer;
  AProbandRadius, AAussenRadius: Double): Double;
function FaecherWinkel(AGeneration, AIndex: Integer): Double;
function FaecherBogenZeichenwinkel(AMittelwinkel, AAbstand,
  ARadius: Double): Double;
function FaecherTextWinkel(AWinkel, AX, AY, AUntenX,
  AUntenY: Double): Double;
function FaecherAnzeigeText(const S: AnsiString): AnsiString;
function FaecherTextCluster(const S: AnsiString): TFaecherCluster;
function FaecherClusterText(const ACluster: WideString): AnsiString;
function FaecherName(const APerson: TFaecherPerson): AnsiString;
function FaecherJahre(const APerson: TFaecherPerson;
  AInnersterOderMittlererRing: Boolean): AnsiString;

implementation

uses SysUtils, Math, Windows;

function ErmittleFaecher(AQuelle: TFaecherQuelle; AProband,
  AGenerationen: Integer): TFaecherPersonen;
var
  I, Nummer: Integer;
  Person: TFaecherPerson;
begin
  if (AQuelle = nil) or (AProband <= 0) or (AGenerationen < 1) or
    (AGenerationen > FaecherMaxGenerationen) then
    raise Exception.Create('Ungueltige Faecherdiagramm-Parameter.');
  SetLength(Result, 1 shl AGenerationen);
  AQuelle.Oeffne;
  for I := 1 to High(Result) do
  begin
    if I = 1 then
      Nummer := AProband
    else if (I mod 2) = 0 then
      Nummer := Result[I div 2].Vater
    else
      Nummer := Result[I div 2].Mutter;
    if Nummer <= 0 then Continue;
    if AQuelle.LesePerson(Nummer, Person) then
      Result[I] := Person
    else if I = 1 then
      raise Exception.Create('Der Proband wurde nicht gefunden.');
  end;
end;

function FaecherRadius(AGeneration, AGenerationen: Integer;
  AProbandRadius, AAussenRadius: Double): Double;
var
  Anteil: Double;
begin
  if (AGenerationen < 2) or (AGenerationen > FaecherMaxGenerationen) or
    (AGeneration < 0) or
    (AGeneration >= AGenerationen) or (AProbandRadius < 0) or
    (AAussenRadius <= AProbandRadius) then
    raise Exception.Create('Ungueltige Faechergeometrie.');
  Anteil := ((1 shl (AGeneration + 1)) - 2) /
    ((1 shl AGenerationen) - 2);
  Result := Sqrt(Sqr(AProbandRadius) +
    Anteil * (Sqr(AAussenRadius) - Sqr(AProbandRadius)));
end;

function FaecherWinkel(AGeneration, AIndex: Integer): Double;
begin
  if (AGeneration < 1) or (AGeneration >= FaecherMaxGenerationen) or
    (AIndex < 0) or (AIndex > (1 shl AGeneration)) then
    raise Exception.Create('Ungueltiger Faecherwinkel.');
  Result := -FaecherHalbwinkel + 2.0 * FaecherHalbwinkel *
    AIndex / (1 shl AGeneration);
end;

function FaecherBogenZeichenwinkel(AMittelwinkel, AAbstand,
  ARadius: Double): Double;
begin
  if ARadius <= 0 then
    raise Exception.Create('Ungueltiger Radius fuer Faechertext.');
  Result := AMittelwinkel + RadToDeg(AAbstand / ARadius);
end;

{ Escapement-Winkel fuer die gerade Feldschrift: zuerst kanonisch auf
  (-180, 180] bringen, nicht auf [-90, 90] falten. Danach zwischen den
  beiden um 180 Grad versetzten Leserichtungen diejenige waehlen, deren
  Text-Unten (Bildschirmvektor (sin W, cos W)) dem Vektor vom
  Textmittelpunkt (AX, AY) zum unteren Seitenrandpunkt (AUntenX,
  AUntenY) am naechsten kommt. Der Differenzwinkel wird ueber
  atan2(Kreuzprodukt, Skalarprodukt) bestimmt; liegt sein Betrag ueber
  90 Grad, wird die um 180 Grad gedrehte Richtung genommen. So zeigen
  die Texte der aeusseren Ringe (radial oder tangential) mit ihrer
  Unterseite zur unteren Seitenmitte und kippen nicht auf den Kopf. }
function FaecherTextWinkel(AWinkel, AX, AY, AUntenX,
  AUntenY: Double): Double;
var
  VX, VY, UntenX, UntenY, Skalar, Kreuz, Differenz: Double;
begin
  Result := AWinkel;
  while Result > 180 do Result := Result - 360;
  while Result <= -180 do Result := Result + 360;
  VX := AUntenX - AX;
  VY := AUntenY - AY;
  if (Abs(VX) < 1.0E-12) and (Abs(VY) < 1.0E-12) then Exit;
  UntenX := Sin(DegToRad(Result));
  UntenY := Cos(DegToRad(Result));
  Skalar := UntenX * VX + UntenY * VY;
  Kreuz := UntenX * VY - UntenY * VX;
  Differenz := ArcTan2(Kreuz, Skalar);
  if Abs(Differenz) > Pi / 2 then
  begin
    Result := Result + 180;
    if Result > 180 then Result := Result - 360;
  end;
end;

function BreitText(const S: AnsiString): WideString;
var
  Anzahl, I: Integer;
  HatOberesBit: Boolean;
begin
  Result := '';
  if S = '' then Exit;
  HatOberesBit := False;
  for I := 1 to Length(S) do
    if Byte(S[I]) >= 128 then
    begin
      HatOberesBit := True;
      Break;
    end;
  if HatOberesBit then
  begin
    Anzahl := MultiByteToWideChar(CP_UTF8, $00000008, PAnsiChar(S),
      Length(S), nil, 0);
    if Anzahl > 0 then
    begin
      SetLength(Result, Anzahl);
      if MultiByteToWideChar(CP_UTF8, $00000008, PAnsiChar(S),
        Length(S), PWideChar(Result), Anzahl) > 0 then Exit;
      Result := '';
    end;
  end;
  Anzahl := MultiByteToWideChar(CP_ACP, 0, PAnsiChar(S), Length(S), nil, 0);
  if Anzahl = 0 then Exit;
  SetLength(Result, Anzahl);
  MultiByteToWideChar(CP_ACP, 0, PAnsiChar(S), Length(S), PWideChar(Result),
    Anzahl);
end;

function FaecherAnzeigeText(const S: AnsiString): AnsiString;
var
  Breit: WideString;
  Anzahl: Integer;
begin
  Result := S;
  if S = '' then Exit;
  Breit := BreitText(S);
  if Breit = '' then Exit;
  Anzahl := WideCharToMultiByte(CP_ACP, 0, PWideChar(Breit), Length(Breit),
    nil, 0, nil, nil);
  if Anzahl = 0 then Exit;
  SetLength(Result, Anzahl);
  if WideCharToMultiByte(CP_ACP, 0, PWideChar(Breit), Length(Breit),
    PAnsiChar(Result), Anzahl, nil, nil) = 0 then
    Result := S;
end;

function FaecherClusterText(const ACluster: WideString): AnsiString;
var
  Anzahl: Integer;
begin
  Result := '';
  if ACluster = '' then Exit;
  Anzahl := WideCharToMultiByte(CP_ACP, 0, PWideChar(ACluster),
    Length(ACluster), nil, 0, nil, nil);
  if Anzahl = 0 then
  begin
    Result := '?';
    Exit;
  end;
  SetLength(Result, Anzahl);
  if WideCharToMultiByte(CP_ACP, 0, PWideChar(ACluster), Length(ACluster),
    PAnsiChar(Result), Anzahl, nil, nil) = 0 then
    Result := '?';
end;

function IstAnschlusszeichen(C: WideChar): Boolean;
begin
  Result := ((C >= #$300) and (C <= #$36F)) or
    ((C >= #$1AB0) and (C <= #$1AFF)) or
    ((C >= #$1DC0) and (C <= #$1DFF)) or
    ((C >= #$20D0) and (C <= #$20FF)) or
    ((C >= #$FE00) and (C <= #$FE0F)) or
    ((C >= #$FE20) and (C <= #$FE2F)) or
    (C = #$200D);
end;

function FaecherTextCluster(const S: AnsiString): TFaecherCluster;
var
  Breit: WideString;
  I, Anzahl: Integer;
  Neu: Boolean;
begin
  SetLength(Result, 0);
  Breit := BreitText(S);
  if Breit = '' then Exit;
  Anzahl := 0;
  for I := 1 to Length(Breit) do
  begin
    Neu := True;
    if Anzahl > 0 then
    begin
      if IstAnschlusszeichen(Breit[I]) then Neu := False
      else if Breit[I - 1] = #$200D then Neu := False
      else if (Breit[I] >= #$DC00) and (Breit[I] <= #$DFFF) then Neu := False
      else if (Breit[I - 1] >= #$D800) and (Breit[I - 1] <= #$DBFF) then
        Neu := False
      else if (Breit[I - 1] = #13) and (Breit[I] = #10) then Neu := False;
    end;
    if Neu then
    begin
      Inc(Anzahl);
      SetLength(Result, Anzahl);
      Result[Anzahl - 1] := Breit[I];
    end
    else
      Result[Anzahl - 1] := Result[Anzahl - 1] + Breit[I];
  end;
end;

function FaecherName(const APerson: TFaecherPerson): AnsiString;
begin
  Result := Trim(APerson.Name);
  if Trim(APerson.Vornamen) <> '' then
  begin
    if Result <> '' then Result := Result + ', ';
    Result := Result + Trim(APerson.Vornamen);
  end;
end;

function FaecherJahre(const APerson: TFaecherPerson;
  AInnersterOderMittlererRing: Boolean): AnsiString;
begin
  Result := '';
  if not AInnersterOderMittlererRing then Exit;
  if (Trim(APerson.Geburtsjahr) <> '') or (Trim(APerson.Sterbejahr) <> '') then
    Result := Trim(APerson.Geburtsjahr) + '-' + Trim(APerson.Sterbejahr);
end;

end.
