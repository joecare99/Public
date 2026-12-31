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

uses SysUtils, Math;

function ErmittleFaecher(AQuelle: TFaecherQuelle; AProband,
  AGenerationen: Integer): TFaecherPersonen;
var
  I, Nummer: Integer;
  Person: TFaecherPerson;
begin
  Result := nil;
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

function IstGueltigesUTF8(const S: AnsiString): Boolean;
var
  I, N: Integer;
  B, B2: Byte;
begin
  Result := False;
  I := 1;
  N := Length(S);
  while I <= N do
  begin
    B := Byte(S[I]);
    if B < $80 then
    begin
      Inc(I);
      Continue;
    end;
    if (B >= $C2) and (B <= $DF) then
    begin
      if I + 1 > N then Exit;
      if (Byte(S[I + 1]) and $C0) <> $80 then Exit;
      Inc(I, 2);
      Continue;
    end;
    if (B >= $E0) and (B <= $EF) then
    begin
      if I + 2 > N then Exit;
      B2 := Byte(S[I + 1]);
      if (B2 and $C0) <> $80 then Exit;
      if (B = $E0) and (B2 < $A0) then Exit;
      if (B = $ED) and (B2 >= $A0) then Exit;
      if (Byte(S[I + 2]) and $C0) <> $80 then Exit;
      Inc(I, 3);
      Continue;
    end;
    if (B >= $F0) and (B <= $F4) then
    begin
      if I + 3 > N then Exit;
      B2 := Byte(S[I + 1]);
      if (B2 and $C0) <> $80 then Exit;
      if (B = $F0) and (B2 < $90) then Exit;
      if (B = $F4) and (B2 >= $90) then Exit;
      if (Byte(S[I + 2]) and $C0) <> $80 then Exit;
      if (Byte(S[I + 3]) and $C0) <> $80 then Exit;
      Inc(I, 4);
      Continue;
    end;
    Exit;
  end;
  Result := True;
end;

{ Liefert die UTF-16-Darstellung des Textes. Gueltiges UTF-8 wird strikt
  dekodiert; ungueltige Bytes werden wie in der Delphi-Referenz als
  Rohbytes (hier Latin-1) erhalten, damit Legacy-Namen nicht zerfallen. }
function BreitText(const S: AnsiString): WideString;
var
  I: Integer;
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
  if HatOberesBit and IstGueltigesUTF8(S) then
  begin
    Result := UTF8Decode(S);
    if Result <> '' then Exit;
  end;
  SetLength(Result, Length(S));
  for I := 1 to Length(S) do
    Result[I] := WideChar(Byte(S[I]));
end;

{ LCL-Zeichenketten sind UTF-8; die Anzeige bleibt daher UTF-8. Gueltiges
  UTF-8 wird unveraendert durchgereicht, Legacy-Bytes werden in UTF-8
  ueberfuehrt. }
function FaecherAnzeigeText(const S: AnsiString): AnsiString;
var
  Breit: WideString;
begin
  Result := S;
  if S = '' then Exit;
  Breit := BreitText(S);
  if Breit = '' then Exit;
  Result := UTF8Encode(Breit);
  if Result = '' then Result := S;
end;

function FaecherClusterText(const ACluster: WideString): AnsiString;
begin
  Result := '';
  if ACluster = '' then Exit;
  Result := UTF8Encode(ACluster);
  if Result = '' then Result := '?';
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
  Result := nil;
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
