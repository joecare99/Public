unit AHNVirtuelleFelder;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, SysUtils, AHNGedcomTags;

procedure TrenneKommentar(const AKommentar: string; out AVirtuell,
  ASichtbar: string);
function SichtbarerKommentar(const AKommentar: string): string;
function PersonenfelderFuerAusgabe(const AKommentar: string;
  AMitUID, AMitAenderung: Boolean): string;
function KommentarMitText(const AKommentar, AText: string): string;
function KommentarVirtuellErgaenzen(const AKommentar, AText: string): string;
function NormalisiereVirtuelleFelder(const AKommentar: string): string;
function PersonenUID(const AKommentar: string): string;
function HatPersonenUID(const AKommentar: string): Boolean;
function HatPersonenCHAN(const AKommentar: string): Boolean;
function PersonenUIDErgaenzen(const AKommentar: string): string;
function PersonenCHANSetzen(const AKommentar: string; AZeit: TDateTime): string;
function TitelFuerBearbeitung(const AKommentar: string): string;
function TitelImKommentarSetzen(const AKommentar, ATitel: string): string;

implementation

procedure NaechsteZeile(const S: string; var APosition: Integer;
  out AZeile, ARoh: string);
var
  Anfang, Ende: Integer;
begin
  Anfang := APosition;
  while (APosition <= Length(S)) and not (S[APosition] in [#10, #13]) do
    Inc(APosition);
  Ende := APosition;
  if (APosition <= Length(S)) and (S[APosition] = #13) then Inc(APosition);
  if (APosition <= Length(S)) and (S[APosition] = #10) then Inc(APosition);
  AZeile := Copy(S, Anfang, Ende - Anfang);
  ARoh := Copy(S, Anfang, APosition - Anfang);
end;

function IstKopf(const AZeile, ATag: string): Boolean;
begin
  Result := SameText(Copy(AZeile, 1, Length('!GEDCOM ' + ATag + ':')),
    '!GEDCOM ' + ATag + ':');
  if SameText(ATag, GedTagUID) or SameText(ATag, GedTagExtUID) then
    Result := Result or SameText(Copy(AZeile, 1, Length('!UID:')), '!UID:')
  else if SameText(ATag, GedTagTITL) then
    Result := Result or SameText(Copy(AZeile, 1, Length('!Titel:')), '!Titel:')
  else if SameText(ATag, GedTagCHAN) then
    Result := Result or SameText(Copy(AZeile, 1, Length('!Letzte Aenderung:')),
      '!Letzte Aenderung:');
end;

function IstObersteVirtuelleZeile(const AZeile: string): Boolean;
begin
  Result := (Copy(AZeile, 1, 1) = '!') and
    ((Length(AZeile) = 1) or (AZeile[2] <> ' '));
end;

function SichtbareZeile(const ARoh: string): string;
begin
  if Copy(ARoh, 1, 3) = '\\!' then
    Result := Copy(ARoh, 2, MaxInt)
  else if Copy(ARoh, 1, 2) = '\!' then
    Result := Copy(ARoh, 2, MaxInt)
  else
    Result := ARoh;
end;

function SichtbarerKommentar(const AKommentar: string): string;
var
  Virtuell: string;
begin
  TrenneKommentar(AKommentar, Virtuell, Result);
end;

function SicherenKommentartext(const AText: string): string;
var
  P: Integer;
  Zeile, Roh: string;
begin
  Result := '';
  P := 1;
  while P <= Length(AText) do
  begin
    NaechsteZeile(AText, P, Zeile, Roh);
    if Copy(Zeile, 1, 2) = '\!' then
      Result := Result + '\' + Roh
    else if Copy(Zeile, 1, 1) = '!' then
      Result := Result + '\' + Roh
    else
      Result := Result + Roh;
  end;
end;

procedure TrenneKommentar(const AKommentar: string; out AVirtuell,
  ASichtbar: string);
var
  P: Integer;
  Zeile, Roh: string;
  InVirtuellemKopf: Boolean;
begin
  AVirtuell := '';
  ASichtbar := '';
  InVirtuellemKopf := True;
  P := 1;
  while P <= Length(AKommentar) do
  begin
    NaechsteZeile(AKommentar, P, Zeile, Roh);
    if InVirtuellemKopf and (Copy(Zeile, 1, 1) = '!') then
      AVirtuell := AVirtuell + Roh
    else
    begin
      InVirtuellemKopf := False;
      ASichtbar := ASichtbar + SichtbareZeile(Roh);
    end;
  end;
end;

function OhneAbschliessendeZeilenumbrueche(const S: string): string;
begin
  Result := S;
  while (Result <> '') and (Result[Length(Result)] in [#10, #13]) do
    Delete(Result, Length(Result), 1);
end;

function VerbindeKommentar(const AVirtuell, ASichtbar: string): string;
var
  V, S: string;
begin
  V := AVirtuell;
  S := SicherenKommentartext(OhneAbschliessendeZeilenumbrueche(ASichtbar));
  if V = '' then
    Result := S
  else if S = '' then
    Result := OhneAbschliessendeZeilenumbrueche(V)
  else
  begin
    if not (V[Length(V)] in [#10, #13]) then V := V + #13#10;
    Result := V + S;
  end;
end;

function KommentarMitText(const AKommentar, AText: string): string;
var
  Virtuell, AltSichtbar: string;
begin
  TrenneKommentar(AKommentar, Virtuell, AltSichtbar);
  Result := VerbindeKommentar(Virtuell, AText);
end;

function TextAlsVirtuellenBlock(const AText: string): string;
var
  P: Integer;
  Zeile, Roh: string;
begin
  Result := '';
  P := 1;
  while P <= Length(AText) do
  begin
    NaechsteZeile(AText, P, Zeile, Roh);
    Result := Result + '!' + Zeile;
    if (P <= Length(AText)) or (Roh <> '') then Result := Result + #13#10;
  end;
end;

function KommentarVirtuellErgaenzen(const AKommentar, AText: string): string;
var
  Virtuell, Sichtbar: string;
begin
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  if (Virtuell <> '') and not (Virtuell[Length(Virtuell)] in [#10, #13]) then
    Virtuell := Virtuell + #13#10;
  Result := VerbindeKommentar(Virtuell + TextAlsVirtuellenBlock(AText), Sichtbar);
end;

function ChanUnterwerte(const AVirtuell: string; APosition: Integer): string;
var
  Zeile, Roh, Datum, Zeit: string;
begin
  Datum := '';
  Zeit := '';
  while APosition <= Length(AVirtuell) do
  begin
    NaechsteZeile(AVirtuell, APosition, Zeile, Roh);
    if IstObersteVirtuelleZeile(Zeile) then Break;
    if SameText(Copy(Zeile, 1, 8), '!  DATE:') then
      Datum := Trim(Copy(Zeile, 9, MaxInt))
    else if SameText(Copy(Zeile, 1, 10), '!    TIME:') then
      Zeit := Trim(Copy(Zeile, 11, MaxInt));
  end;
  Result := Datum;
  if Zeit <> '' then
  begin
    if Result <> '' then Result := Result + ' ';
    Result := Result + Zeit;
  end;
end;

function PersonenfelderFuerAusgabe(const AKommentar: string;
  AMitUID, AMitAenderung: Boolean): string;
var
  Virtuell, Sichtbar, Zeile, Roh, Titel, UID, Aenderung, Wert: string;
  P: Integer;
begin
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  Titel := '';
  UID := '';
  Aenderung := '';
  P := 1;
  while P <= Length(Virtuell) do
  begin
    NaechsteZeile(Virtuell, P, Zeile, Roh);
    Wert := Trim(Copy(Zeile, Pos(':', Zeile) + 1, MaxInt));
    if IstKopf(Zeile, GedTagTITL) and (Wert <> '') then
    begin
      if Titel <> '' then Titel := Titel + '; ';
      Titel := Titel + Wert;
    end
    else if AMitUID and (UID = '') and
      (IstKopf(Zeile, GedTagUID) or IstKopf(Zeile, GedTagExtUID)) then
      UID := Wert
    else if AMitAenderung and (Aenderung = '') and IstKopf(Zeile, GedTagCHAN) then
    begin
      Aenderung := Wert;
      if Aenderung = '' then Aenderung := ChanUnterwerte(Virtuell, P);
    end;
  end;
  Result := '';
  if Titel <> '' then Result := 'Titel: ' + Titel;
  if UID <> '' then
  begin
    if Result <> '' then Result := Result + #13#10;
    Result := Result + 'UID: ' + UID;
  end;
  if Aenderung <> '' then
  begin
    if Result <> '' then Result := Result + #13#10;
    Result := Result + string('Letzte Änderung: ') + Aenderung;
  end;
end;

function NormalisiereVirtuelleFelder(const AKommentar: string): string;
var
  Virtuell, Sichtbar, Zeile, Roh, Neu, Wert, Zeilenende: string;
  P: Integer;
begin
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  Neu := '';
  P := 1;
  while P <= Length(Virtuell) do
  begin
    NaechsteZeile(Virtuell, P, Zeile, Roh);
    if SameText(Copy(Zeile, 1, Length('!GEDCOM ' + GedTagUID + ':')),
         '!GEDCOM ' + GedTagUID + ':') or
       SameText(Copy(Zeile, 1, Length('!GEDCOM ' + GedTagExtUID + ':')),
         '!GEDCOM ' + GedTagExtUID + ':') then
      Roh := '!UID:' + Copy(Roh, Pos(':', Zeile) + 1, MaxInt)
    else if SameText(Copy(Zeile, 1, Length('!GEDCOM ' + GedTagTITL + ':')),
      '!GEDCOM ' + GedTagTITL + ':') then
      Roh := '!Titel:' + Copy(Roh, Pos(':', Zeile) + 1, MaxInt)
    else if SameText(Copy(Zeile, 1, Length('!GEDCOM ' + GedTagCHAN + ':')),
      '!GEDCOM ' + GedTagCHAN + ':') then
    begin
      Wert := Trim(Copy(Zeile, Pos(':', Zeile) + 1, MaxInt));
      if Wert = '' then Wert := ChanUnterwerte(Virtuell, P);
      Zeilenende := Copy(Roh, Length(Zeile) + 1, MaxInt);
      Roh := '!Letzte Aenderung:';
      if Wert <> '' then Roh := Roh + ' ' + Wert;
      Roh := Roh + Zeilenende;
    end;
    Neu := Neu + Roh;
  end;
  Result := Neu + Copy(AKommentar, Length(Virtuell) + 1, MaxInt);
end;

function PersonenUID(const AKommentar: string): string;
var
  Virtuell, Sichtbar, Zeile, Roh: string;
  P: Integer;
begin
  Result := '';
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  P := 1;
  while P <= Length(Virtuell) do
  begin
    NaechsteZeile(Virtuell, P, Zeile, Roh);
    if IstKopf(Zeile, GedTagUID) or IstKopf(Zeile, GedTagExtUID) then
    begin
      Result := Trim(Copy(Zeile, Pos(':', Zeile) + 1, MaxInt));
      if Result <> '' then Exit;
    end;
  end;
end;

function HatPersonenUID(const AKommentar: string): Boolean;
begin
  Result := PersonenUID(AKommentar) <> '';
end;

function HatPersonenCHAN(const AKommentar: string): Boolean;
var
  Virtuell, Sichtbar, Zeile, Roh: string;
  P: Integer;
begin
  Result := False;
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  P := 1;
  while P <= Length(Virtuell) do
  begin
    NaechsteZeile(Virtuell, P, Zeile, Roh);
    if IstKopf(Zeile, GedTagCHAN) then
    begin
      Result := Trim(Copy(Zeile, Pos(':', Zeile) + 1, MaxInt)) <> '';
      if not Result then Result := ChanUnterwerte(Virtuell, P) <> '';
      if Result then Exit;
    end;
  end;
end;

function GUIDAlsUID: string;
var
  G: TGUID;
begin
  if CreateGUID(G) <> 0 then
    raise Exception.Create('Die Personen-UID konnte nicht erzeugt werden.');
  Result := Copy(GUIDToString(G), 2, 36);
end;

function PersonenUIDErgaenzen(const AKommentar: string): string;
begin
  if HatPersonenUID(AKommentar) then
    Result := AKommentar
  else
    Result := KommentarVirtuellErgaenzen(AKommentar,
      'UID: ' + GUIDAlsUID);
end;

function ChanBlock(AZeit: TDateTime): string;
begin
  Result := '!Letzte Aenderung: ' +
    FormatDateTime('yyyy"-"mm"-"dd hh":"nn":"ss', AZeit);
end;

function PersonenCHANSetzen(const AKommentar: string; AZeit: TDateTime): string;
var
  Virtuell, Sichtbar, Zeile, Roh, NeuVirtuell: string;
  P: Integer;
  InChan, Geschrieben: Boolean;
begin
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  NeuVirtuell := '';
  InChan := False;
  Geschrieben := False;
  P := 1;
  while P <= Length(Virtuell) do
  begin
    NaechsteZeile(Virtuell, P, Zeile, Roh);
    if IstKopf(Zeile, GedTagCHAN) then
    begin
      InChan := True;
      if not Geschrieben then
      begin
        NeuVirtuell := NeuVirtuell + ChanBlock(AZeit) +
          Copy(Roh, Length(Zeile) + 1, MaxInt);
        Geschrieben := True;
      end;
    end
    else
    begin
      if IstObersteVirtuelleZeile(Zeile) then InChan := False;
      if not InChan or
        (not SameText(Copy(Zeile, 1, 8), '!  DATE:') and
         not SameText(Copy(Zeile, 1, 10), '!    TIME:')) then
        NeuVirtuell := NeuVirtuell + Roh;
    end;
  end;
  if not Geschrieben then
  begin
    if (NeuVirtuell <> '') and not (NeuVirtuell[Length(NeuVirtuell)] in [#10, #13]) then
      NeuVirtuell := NeuVirtuell + #13#10;
    NeuVirtuell := NeuVirtuell + ChanBlock(AZeit);
  end;
  if (Length(AKommentar) > Length(Virtuell)) and (NeuVirtuell <> '') and
    not (NeuVirtuell[Length(NeuVirtuell)] in [#10, #13]) then
    NeuVirtuell := NeuVirtuell + #13#10;
  Result := NeuVirtuell + Copy(AKommentar, Length(Virtuell) + 1, MaxInt);
end;

function TitelAlsEingabe(const AWert: string): string;
begin
  Result := StringReplace(AWert, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, ';', '\;', [rfReplaceAll]);
end;

procedure TitelEingabeTeilen(const AEingabe: string; ATitel: TStrings);
var
  I: Integer;
  Teil: string;
begin
  ATitel.Clear;
  Teil := '';
  I := 1;
  while I <= Length(AEingabe) do
  begin
    if (AEingabe[I] = '\') and (I < Length(AEingabe)) and
      ((AEingabe[I + 1] = '\') or (AEingabe[I + 1] = ';')) then
    begin
      Inc(I);
      Teil := Teil + AEingabe[I];
    end
    else if AEingabe[I] = ';' then
    begin
      if Trim(Teil) <> '' then ATitel.Add(Trim(Teil));
      Teil := '';
    end
    else
      Teil := Teil + AEingabe[I];
    Inc(I);
  end;
  if Trim(Teil) <> '' then ATitel.Add(Trim(Teil));
end;

function TitelFuerBearbeitung(const AKommentar: string): string;
var
  Virtuell, Sichtbar, Zeile, Roh, Titel: string;
  P: Integer;
begin
  Result := '';
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  P := 1;
  while P <= Length(Virtuell) do
  begin
    NaechsteZeile(Virtuell, P, Zeile, Roh);
    if IstKopf(Zeile, GedTagTITL) then
    begin
      Titel := Trim(Copy(Zeile, Pos(':', Zeile) + 1, MaxInt));
      if Result <> '' then Result := Result + '; ';
      Result := Result + TitelAlsEingabe(Titel);
    end;
  end;
end;

function TitelImKommentarSetzen(const AKommentar, ATitel: string): string;
var
  Virtuell, Sichtbar, Zeile, Roh, NeueTitel, NeuVirtuell: string;
  Titel: TStringList;
  P, I: Integer;

  function NaechstenTitel(out AWert: string): Boolean;
  begin
    Result := I < Titel.Count;
    if Result then
    begin
      AWert := Trim(Titel[I]);
      Inc(I);
    end
    else
      AWert := '';
  end;

begin
  TrenneKommentar(AKommentar, Virtuell, Sichtbar);
  Titel := TStringList.Create;
  try
    TitelEingabeTeilen(ATitel, Titel);
    NeuVirtuell := '';
    I := 0;
    P := 1;
    while P <= Length(Virtuell) do
    begin
      NaechsteZeile(Virtuell, P, Zeile, Roh);
      if IstKopf(Zeile, GedTagTITL) then
      begin
        if NaechstenTitel(NeueTitel) then
          NeuVirtuell := NeuVirtuell + '!Titel: ' + NeueTitel +
            Copy(Roh, Length(Zeile) + 1, MaxInt);
      end
      else if Copy(Zeile, 1, 7) = '!GEDCOM' then
      begin
        NeuVirtuell := NeuVirtuell + Roh;
      end
      else
        NeuVirtuell := NeuVirtuell + Roh;
    end;
    while I < Titel.Count do
    begin
      NeueTitel := Trim(Titel[I]);
      Inc(I);
      if (NeuVirtuell <> '') and not (NeuVirtuell[Length(NeuVirtuell)] in [#10, #13]) then
        NeuVirtuell := NeuVirtuell + #13#10;
      NeuVirtuell := NeuVirtuell + '!Titel: ' + NeueTitel;
    end;
    Result := VerbindeKommentar(NeuVirtuell, Sichtbar);
  finally
    Titel.Free;
  end;
end;

end.
