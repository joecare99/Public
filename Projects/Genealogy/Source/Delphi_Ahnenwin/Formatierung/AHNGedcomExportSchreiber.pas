unit AHNGedcomExportSchreiber;

interface

uses Classes, AHNGedcomExportVertrag;

type
  TGedcomAbsender = record
    Name, Vorname, PLZ, Ort, Telefon, Email: AnsiString;
  end;
  PGedcomExportDatei = ^TextFile;
  TGedcomFamilienverweisSchreiber = class
  private
    FDatei: PGedcomExportDatei;
  public
    constructor Create(var ADatei: TextFile);
    procedure Schreibe(AKind: Boolean; const ANummer: AnsiString);
  end;

// procedure SchreibeGedcomGefalteteZeile(var ADatei: TextFile;
//  const APraefix, AFortsetzung, AText: AnsiString; AUtf8: Boolean);
procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean);
procedure SchreibeGedcomKopf(var ADatei: TextFile; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer);
procedure SchreibeGedcomPersonKennung(var ADatei: TextFile; ANummer: Integer);
procedure SchreibeGedcomPersonFelder(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomPersonZusatzNotizen(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; var ANotizMerker: Integer;
  AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomKommentar(var ADatei: TextFile; AZeilen: TStrings;
  var ANotizMerker, AIndex: Integer; AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomQuellenBemerkung(var ADatei: TextFile;
  const AText: AnsiString; var AIndex, AKindIndex: Integer;
  AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomQuelle(var ADatei: TextFile;
  const AQuelle: TGedcomExportQuelle; var AIndex, AKindIndex: Integer;
  AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomOrt(var ADatei: TextFile; ANummer: Integer;
  const AOrt: TGedcomExportOrt; AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomWohnsitz(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean);
procedure SchreibeGedcomVorfahrenFamilienverweise(var ADatei: TextFile;
  APaare, AKinder: TStrings; ALaufnummer: Integer);
procedure SchreibeGedcomVorfahrenFamilienkopf(var ADatei: TextFile;
  const AEintrag: AnsiString);
procedure SchreibeGedcomPaarFamilienkopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar);
function SchreibeGedcomPersonEreigniskopf(var ADatei: TextFile;
  const AEreignis: TGedcomPersonEreignis): Boolean;
procedure SchreibeGedcomTaufpaten(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean);
procedure SchreibeGedcomTodesursache(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean);
procedure SchreibeGedcomQuellenverweis(var ADatei: TextFile;
  ASatznummer: Integer; APerson: Boolean);
procedure SchreibeGedcomEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString);
procedure SchreibeGedcomVorfahrenEheNotiz(var ADatei: TextFile;
  const AVerbindung, AEintrag: AnsiString);
function SchreibeGedcomVorfahrenFamilienEreignis(var ADatei: TextFile;
  const AEreignis: TGedcomFamilienEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean;
procedure SchreibeGedcomTrauzeugen(var ADatei: TextFile;
  const AZeugen: AnsiString; AUtf8: Boolean);
function SchreibeGedcomPaarEreigniskopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar; const AEreignis: TGedcomPaarEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean;
procedure SchreibeGedcomPaarEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString);
procedure SchreibeGedcomPaarVerlobung(var ADatei: TextFile;
  const AVerbindung: AnsiString);
procedure SchreibeGedcomPaarEheNotiz(var ADatei: TextFile;
  const APaar: TGedcomExportPaar);
procedure SchreibeGedcomEreignisOrt(var ADatei: TextFile;
  const AName: AnsiString; const AOrt: TGedcomEreignisOrt; AUtf8: Boolean);
procedure SchreibeGedcomEreignisOrtVerweis(var ADatei: TextFile;
  ANummer: Integer; var AOrtsliste: AnsiString);

implementation

uses SysUtils, StrUtils, AHNHelpers, AHNZeichenHelfer, AHNImportExportFormatStrings,
  AHNGedcomExportModell, AHNEheDaten;

function SchreibeGedcomPaarEreigniskopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar; const AEreignis: TGedcomPaarEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean;
begin
  if AArt = gfeKirche then
    Result := (Trim(APaar.Verbindung) = 'E') or (Trim(APaar.Verbindung) = 'A')
  else
    Result := ((Trim(AEreignis.Datum) <> '') and
      (Trim(AEreignis.Datum) <> '.  .')) or (Trim(AEreignis.Ort) <> '');
  if not Result then Exit;
  if AArt = gfeScheidung then
    WriteLn(ADatei, IEGedcomScheidung)
  else
  begin
    WriteLn(ADatei, IEGedcomHeirat);
    if (AArt = gfeKirche) and (Trim(APaar.Verbindung) = 'E') and
       (((Trim(AEreignis.Datum) <> '') and
         (Trim(AEreignis.Datum) <> '.  .')) or
        (Trim(AEreignis.Ort) <> '')) then
      WriteLn(ADatei, IEGedcomHeiratKirchlich)
    else if (AArt = gfeStandesamt) and
      ((Trim(AEreignis.Datum) <> '') or (Trim(AEreignis.Ort) <> '')) then
      WriteLn(ADatei, IEGedcomHeiratStandesamt);
  end;
  if Trim(AEreignis.Datum) <> '' then
    WriteLn(ADatei, IEGedcomEreignisDatum + AEreignis.Datum);
end;

procedure SchreibeGedcomPaarEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString);
begin
  if Pos('E', AVerbindung) > 0 then WriteLn(ADatei, IEGedcomVerheiratet);
  if Pos('A', AVerbindung) > 0 then WriteLn(ADatei, IEGedcomNichtVerheiratet);
end;

procedure SchreibeGedcomPaarVerlobung(var ADatei: TextFile;
  const AVerbindung: AnsiString);
begin
  if Trim(AVerbindung) = GedcomPaarVerlobung then
    WriteLn(ADatei, IEGedcomVerlobung);
end;

procedure SchreibeGedcomPaarEheNotiz(var ADatei: TextFile;
  const APaar: TGedcomExportPaar);
begin
  if (APaar.Verbindung = 'A') and (Trim(APaar.Vater) <> '') and
     (Trim(APaar.Mutter) <> '') then
    WriteLn(ADatei, IEGedcomNichtVerheiratetNotiz);
end;

procedure SchreibeGedcomEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString);
begin
  if SameText(Trim(AVerbindung), EheVerbindungVerlobung) then
    WriteLn(ADatei, IEGedcomVerlobung);
  if Pos('Ehes', AVerbindung) > 0 then WriteLn(ADatei, IEGedcomVerheiratet);
  if Pos('and', AVerbindung) > 0 then WriteLn(ADatei, IEGedcomNichtVerheiratet);
end;

procedure SchreibeGedcomVorfahrenEheNotiz(var ADatei: TextFile;
  const AVerbindung, AEintrag: AnsiString);
begin
  if (Pos('and', AVerbindung) > 0) and
     (Trim(Copy(AEintrag, 1, 6)) <> '') and
     (Trim(Copy(AEintrag, 7, 6)) <> '') then
    WriteLn(ADatei, IEGedcomNichtVerheiratetNotiz);
end;

function SchreibeGedcomVorfahrenFamilienEreignis(var ADatei: TextFile;
  const AEreignis: TGedcomFamilienEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean;
begin
  Result := (Trim(AEreignis.Jahr) > '..') or (Trim(AEreignis.Ort) <> '');
  if not Result then Exit;
  if AArt = gfeScheidung then
    WriteLn(ADatei, IEGedcomScheidung)
  else
  begin
    WriteLn(ADatei, IEGedcomHeirat);
    if AArt = gfeKirche then WriteLn(ADatei, IEGedcomHeiratKirchlich)
    else WriteLn(ADatei, IEGedcomHeiratStandesamt);
  end;
  if Trim(AEreignis.Jahr) <> '' then
    WriteLn(ADatei, IEGedcomEreignisDatum +
      GedcomDatum(AEreignis.Tag, AEreignis.Monat, AEreignis.Jahr));
end;

procedure SchreibeGedcomTrauzeugen(var ADatei: TextFile;
  const AZeugen: AnsiString; AUtf8: Boolean);
var
  Text: AnsiString;
begin
  if Trim(AZeugen) = '' then Exit;
  Text := AZeugen;
  if AUtf8 then Text := AnsiToUtf8(Text);
  WriteLn(ADatei, IEGedcomTrauzeugen + Text);
end;

procedure SchreibeGedcomQuellenverweis(var ADatei: TextFile;
  ASatznummer: Integer; APerson: Boolean);
begin
  if APerson then
    WriteLn(ADatei, IEGedcomPersonQuellenverweis + IntToStr(ASatznummer) + '@')
  else
    WriteLn(ADatei, IEGedcomEreignisQuellenverweis + IntToStr(ASatznummer) + '@');
end;

procedure SchreibeGedcomPersonZusatzfeld(var ADatei: TextFile;
  const APraefix, AWert: AnsiString; AUtf8: Boolean);
var
  Text: AnsiString;
begin
  if Trim(AWert) = '' then Exit;
  Text := AWert;
  if AUtf8 then Text := AnsiToUtf8(Text);
  WriteLn(ADatei, APraefix + Text);
end;

procedure SchreibeGedcomTaufpaten(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean);
begin
  SchreibeGedcomPersonZusatzfeld(ADatei, IEGedcomTaufpaten,
    APerson.Taufpaten, AUtf8);
end;

procedure SchreibeGedcomTodesursache(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean);
begin
  SchreibeGedcomPersonZusatzfeld(ADatei, IEGedcomTodesursache,
    APerson.Todesursache, AUtf8);
end;

procedure SchreibeGedcomEreignisOrt(var ADatei: TextFile;
  const AName: AnsiString; const AOrt: TGedcomEreignisOrt; AUtf8: Boolean);
var
  Text: AnsiString;
begin
  Text := AName + ',' + AOrt.Kreis + ',' + AOrt.Bundesland + ',' + AOrt.Land;
  if AUtf8 then Text := AnsiToUtf8(Text);
  WriteLn(ADatei, IEGedcomEreignisOrt + Text);
end;

procedure SchreibeGedcomEreignisOrtVerweis(var ADatei: TextFile;
  ANummer: Integer; var AOrtsliste: AnsiString);
var
  Nummer: AnsiString;
begin
  WriteLn(ADatei, IEGedcomEreignisOrtVerweis + IntToStr(ANummer) + '@');
  Nummer := Zahl6(ANummer);
  if Pos(Nummer, AOrtsliste) = 0 then
    AOrtsliste := AOrtsliste + Nummer + '*';
end;

function SchreibeGedcomPersonEreigniskopf(var ADatei: TextFile;
  const AEreignis: TGedcomPersonEreignis): Boolean;
begin
  Result := (Trim(AEreignis.Jahr) <> '') or (Trim(AEreignis.Ort) <> '');
  if not Result then Exit;
  case AEreignis.Art of
    gpeGeburt: WriteLn(ADatei, IEGedcomGeburt);
    gpeTaufe: WriteLn(ADatei, IEGedcomTaufe);
    gpeTod: WriteLn(ADatei, IEGedcomTod);
    gpeBestattung: WriteLn(ADatei, IEGedcomBestattung);
  end;
  if Trim(AEreignis.Jahr) <> '' then
    WriteLn(ADatei, IEGedcomEreignisDatum +
      GedcomDatum(AEreignis.Tag, AEreignis.Monat, AEreignis.Jahr));
end;

constructor TGedcomFamilienverweisSchreiber.Create(var ADatei: TextFile);
begin
  inherited Create;
  FDatei := @ADatei;
end;

procedure TGedcomFamilienverweisSchreiber.Schreibe(AKind: Boolean;
  const ANummer: AnsiString);
begin
  if AKind then
    WriteLn(FDatei^, IEGedcomFamilieAlsKind + IntToStr(StrToInt(ANummer)) + '@')
  else
    WriteLn(FDatei^, IEGedcomFamilieAlsPartner + IntToStr(StrToInt(ANummer)) + '@');
end;

procedure SchreibeGedcomVorfahrenFamilienkopf(var ADatei: TextFile;
  const AEintrag: AnsiString);
var
  Vater, Mutter, Kinder: AnsiString;
  I, Anzahl: Integer;
begin
  WriteLn(ADatei, IEGedcomFamilieKennung +
    IntToStr(StrToInt(RightStr(AEintrag, 6))) + IEGedcomFamilieKennungEnde);
  Vater := Copy(AEintrag, 1, 6);
  if Vater <> '000000' then
    WriteLn(ADatei, IEGedcomFamilieVater + IntToStr(StrToInt(Vater)) + '@');
  Mutter := Copy(AEintrag, 7, 6);
  if Mutter <> '000000' then
    WriteLn(ADatei, IEGedcomFamilieMutter + IntToStr(StrToInt(Mutter)) + '@');
  if Length(AEintrag) > 18 then
  begin
    Kinder := Copy(AEintrag, 13, Length(AEintrag) - 18);
    Anzahl := Round(Length(Kinder) / 7);
    for I := 1 to Anzahl do
      WriteLn(ADatei, IEGedcomFamilieKind +
        IntToStr(StrToInt(Copy(AEintrag, 7 * (I - 1) + 14, 6))) + '@');
  end;
end;

procedure SchreibeGedcomPaarFamilienkopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar);
var
  I: Integer;
begin
  WriteLn(ADatei, IEGedcomFamilieKennung + APaar.Nummer +
    IEGedcomFamilieKennungEnde);
  if APaar.Vater <> '000000' then
    WriteLn(ADatei, IEGedcomFamilieVater +
      IntToStr(StrToInt(APaar.Vater)) + '@');
  if APaar.Mutter <> '000000' then
    WriteLn(ADatei, IEGedcomFamilieMutter +
      IntToStr(StrToInt(APaar.Mutter)) + '@');
  if Length(APaar.Kinder) > 0 then
    for I := 1 to Round(Length(APaar.Kinder) / 7) do
      WriteLn(ADatei, IEGedcomFamilieKind +
        IntToStr(StrToInt(Copy(APaar.Kinder, 7 * (I - 1) + 1, 6))) + '@');
end;

procedure SchreibeGedcomVorfahrenFamilienverweise(var ADatei: TextFile;
  APaare, AKinder: TStrings; ALaufnummer: Integer);
var
  I: Integer;
  Nummer, Eintrag: AnsiString;
begin
  Nummer := Zahl6(ALaufnummer);
  for I := 0 to APaare.Count - 1 do
  begin
    Eintrag := APaare[I];
    if (Copy(Eintrag, 1, 6) = Nummer) or
       (Copy(Eintrag, 7, 6) = Nummer) then
      WriteLn(ADatei, IEGedcomFamilieAlsPartner +
        IntToStr(StrToInt(RightStr(Eintrag, 6))) + '@');
  end;
  for I := 0 to AKinder.Count - 1 do
  begin
    Eintrag := AKinder[I];
    if Pos('*' + Nummer, Eintrag) > 0 then
      WriteLn(ADatei, IEGedcomFamilieAlsKind +
        IntToStr(StrToInt(RightStr(Eintrag, 6))) + '@');
  end;
end;

procedure SchreibeGedcomWohnsitz(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean);
var
  HatWohnsitz: Boolean;
  Text: AnsiString;

  procedure SchreibeFeld(const APraefix, AWert: AnsiString);
  begin
    if Trim(AWert) = '' then Exit;
    if AVorfahren then Text := AWert else Text := Trim(AWert);
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, APraefix + Text);
  end;

begin
  HatWohnsitz := (Trim(APerson.Lebensort) <> '') or
    (Trim(APerson.Adresse1) <> '');
  if HatWohnsitz then WriteLn(ADatei, IEGedcomWohnsitz);
  if not (AVorfahren or HatWohnsitz) then Exit;
  SchreibeFeld(IEGedcomWohnsitzOrt, APerson.Lebensort);
  if Trim(APerson.Adresse1) <> '' then
  begin
    if AVorfahren then
      WriteLn(ADatei, IEGedcomWohnsitzAdresse + ' ')
    else
      WriteLn(ADatei, IEGedcomWohnsitzAdresse);
    SchreibeFeld(IEGedcomWohnsitzAdresse1, APerson.Adresse1);
  end;
  SchreibeFeld(IEGedcomWohnsitzAdresse2, APerson.Adresse2);
  SchreibeFeld(IEGedcomWohnsitzAdresse3, APerson.Adresszusatz);
  SchreibeFeld(IEGedcomWohnsitzPLZ, APerson.PLZ);
  SchreibeFeld(IEGedcomWohnsitzStadt, APerson.Ort);
  SchreibeFeld(IEGedcomWohnsitzTelefon, APerson.Telefon);
  SchreibeFeld(IEGedcomWohnsitzEmail, APerson.Email);
  SchreibeFeld(IEGedcomWohnsitzWebseite, APerson.Webseite);
end;

procedure SchreibeGedcomOrt(var ADatei: TextFile; ANummer: Integer;
  const AOrt: TGedcomExportOrt; AUtf8, AVorfahren: Boolean);
var
  Text: AnsiString;

  procedure SchreibeFeld(const APraefix, AWert: AnsiString;
    AKonvertieren: Boolean);
  begin
    Text := AWert;
    if AKonvertieren then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, APraefix + Text);
  end;

begin
  WriteLn(ADatei, IEGedcomOrtKennung + IntToStr(ANummer) +
    IEGedcomOrtKennungEnde);
  SchreibeFeld(IEGedcomOrtName, AOrt.Name, AUtf8);
  if Trim(AOrt.Abkuerzung) <> '' then
    SchreibeFeld(IEGedcomOrtAbkuerzung, AOrt.Abkuerzung, AUtf8);
  if Trim(AOrt.PLZ) <> '' then
    SchreibeFeld(IEGedcomOrtPLZ, AOrt.PLZ, False);
  if Trim(AOrt.Kreis) <> '' then
    SchreibeFeld(IEGedcomOrtKreis, AOrt.Kreis, AUtf8);
  if Trim(AOrt.Bundesland) <> '' then
    SchreibeFeld(IEGedcomOrtBundesland, AOrt.Bundesland, AUtf8);
  if Trim(AOrt.Land) <> '' then
    SchreibeFeld(IEGedcomOrtLand, AOrt.Land, AUtf8);
  if (Trim(AOrt.Name) <> '') and (Trim(AOrt.Maidenhead) <> '') then
    SchreibeFeld(IEGedcomOrtGOV, AOrt.GOV, AUtf8);
  if AVorfahren then
  begin
    if Trim(AOrt.Maidenhead) <> '' then
    begin
      SchreibeFeld(IEGedcomOrtKarte + ' ', AOrt.Maidenhead, False);
      WriteLn(ADatei, IEGedcomOrtMaidenheadTyp);
    end;
  end
  else
  begin
    if (Trim(AOrt.Breite) <> '') or (Trim(AOrt.Laenge) <> '') then
      WriteLn(ADatei, IEGedcomOrtKarte);
    if (Trim(AOrt.Name) <> '') and (Trim(AOrt.Laenge) <> '') then
      SchreibeFeld(IEGedcomOrtLaenge, AOrt.Laenge, AUtf8);
    if (Trim(AOrt.Name) <> '') and (Trim(AOrt.Breite) <> '') then
      SchreibeFeld(IEGedcomOrtBreite, AOrt.Breite, AUtf8);
    if Trim(AOrt.Maidenhead) <> '' then
      SchreibeFeld(IEGedcomOrtMaidenhead, AOrt.Maidenhead, False);
    if Trim(AOrt.GOV) <> '' then
      SchreibeFeld(IEGedcomOrtGOV, AOrt.GOV, False);
  end;
end;

procedure SchreibeGedcomQuelle(var ADatei: TextFile;
  const AQuelle: TGedcomExportQuelle; var AIndex, AKindIndex: Integer;
  AUtf8, AVorfahren: Boolean);
var
  Zeitraum, Text: AnsiString;

  procedure SchreibeFeld(const APraefix, AWert: AnsiString);
  begin
    if Trim(AWert) = '' then Exit;
    Text := AWert;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, APraefix + Text);
  end;

begin
  if AVorfahren then
    WriteLn(ADatei, IEGedcomQuelleKennung + IntToStr(AQuelle.Nummer) +
      IEGedcomQuelleKennungEnde)
  else
    WriteLn(ADatei, IEGedcomQuelleKennung + IntToStr(AQuelle.Satznummer) +
      IEGedcomQuelleKennungEnde);
  SchreibeFeld(IEGedcomQuelleTitel, AQuelle.Titel);
  SchreibeFeld(IEGedcomQuelleAbkuerzung, AQuelle.Abkuerzung);
  SchreibeFeld(IEGedcomQuelleEreignis, AQuelle.Ereignis);
  Zeitraum := '';
  if Trim(AQuelle.Von) <> '' then
    Zeitraum := IEGedcomQuelleVon + AQuelle.Von;
  if Trim(AQuelle.Bis) <> '' then
  begin
    if AVorfahren then Zeitraum := Trim(Zeitraum);
    Zeitraum := Zeitraum + IEGedcomQuelleBis + AQuelle.Bis;
  end;
  if AVorfahren or (Trim(AQuelle.Von + AQuelle.Bis) <> '') then
    SchreibeFeld(IEGedcomQuelleDatum, Zeitraum);
  SchreibeFeld(IEGedcomQuelleStandort, AQuelle.Standort);
  SchreibeFeld(IEGedcomQuellePublikation, AQuelle.Publikation);
  SchreibeFeld(IEGedcomQuelleBestand, AQuelle.Bestand);
  SchreibeGedcomQuellenBemerkung(ADatei, AQuelle.Bemerkung,
    AIndex, AKindIndex, AUtf8, AVorfahren);
  SchreibeFeld(IEGedcomQuelleMedium, AQuelle.Medium);
end;

procedure SchreibeGedcomQuellenBemerkung(var ADatei: TextFile;
  const AText: AnsiString; var AIndex, AKindIndex: Integer;
  AUtf8, AVorfahren: Boolean);
var
  I, Anzahl: Integer;
  Text: AnsiString;

  procedure SchreibeZeile(const APraefix, AWert: AnsiString);
  begin
    Text := AWert;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, APraefix + Text);
  end;

begin
  if Length(AText) + 7 < 253 then
    SchreibeZeile(IEGedcomQuellenNotiz, AText)
  else
  begin
    SchreibeZeile(IEGedcomQuellenNotiz, Copy(AText, 1, 245));
    Anzahl := Round(Length(AText) / 245);
    if AVorfahren then
    begin
      AIndex := Anzahl;
      if AIndex > 0 then
      begin
        AKindIndex := 1;
        repeat
          SchreibeZeile(IEGedcomQuellenNotizFortsetzung,
            Copy(AText, AKindIndex * 245 + 1, 245));
          Inc(AKindIndex);
          Dec(AIndex);
        until AIndex = 0;
      end;
    end
    else
      for I := 1 to Anzahl do
        SchreibeZeile(IEGedcomQuellenNotizFortsetzung,
          Copy(AText, I * 245 + 1, 245));
  end;
end;

procedure SchreibeGedcomKommentar(var ADatei: TextFile; AZeilen: TStrings;
  var ANotizMerker, AIndex: Integer; AUtf8, AVorfahren: Boolean);
var
  Text, Praefix: AnsiString;
begin
  if AZeilen.Count = 0 then Exit;
  if ANotizMerker = 0 then
  begin
    Praefix := IEGedcomNotiz;
    if not AVorfahren then ANotizMerker := 1;
  end
  else
    Praefix := IEGedcomNotizFortsetzung;
  Text := AZeilen[0];
  if AUtf8 then Text := AnsiToUtf8(Text);
  WriteLn(ADatei, Praefix + Text);
  if not AVorfahren then ANotizMerker := 1;
  if AVorfahren then AIndex := 1;
  while AIndex < AZeilen.Count do
  begin
    if (not AVorfahren) and (ANotizMerker = 0) then
    begin
      ANotizMerker := 1;
      Praefix := IEGedcomNotiz;
      Text := AZeilen[0];
    end
    else
    begin
      if not AVorfahren then ANotizMerker := 1;
      Praefix := IEGedcomNotizFortsetzung;
      Text := AZeilen[AIndex];
    end;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, Praefix + Text);
    Inc(AIndex);
  end;
end;

procedure SchreibeGedcomPersonZusatzNotizen(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; var ANotizMerker: Integer;
  AUtf8, AVorfahren: Boolean);
var
  Praefix, Text: AnsiString;
begin
  if Trim(APerson.Namex) <> '' then
  begin
    if ANotizMerker = 0 then
    begin
      Praefix := IEGedcomNotiz;
      ANotizMerker := 1;
    end
    else
      Praefix := IEGedcomNotizFortsetzung;
    Text := APerson.Namex;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, Praefix + IEGedcomSchreibweise + Text);
    ANotizMerker := 1;
  end;
  if AVorfahren then
  begin
    if Trim(APerson.Lebt) = 'j' then
    begin
      if ANotizMerker = 0 then Praefix := IEGedcomNotiz
      else Praefix := IEGedcomNotizFortsetzung;
      WriteLn(ADatei, Praefix + IEGedcomLebt + APerson.Lebt);
      ANotizMerker := 1;
    end;
  end
  else if Trim(APerson.Lebt) <> '' then
  begin
    if ANotizMerker = 0 then
    begin
      ANotizMerker := 1;
      if APerson.Lebt = 'j' then
        WriteLn(ADatei, IEGedcomNotiz + IEGedcomLebt + AnsiToUtf8(APerson.Lebt));
    end
    else
    begin
      if APerson.Lebt = 'j' then
        WriteLn(ADatei, IEGedcomNotizFortsetzung + IEGedcomLebt +
          AnsiToUtf8(APerson.Lebt));
      ANotizMerker := 1;
    end;
  end;
end;

procedure SchreibeGedcomPersonKennung(var ADatei: TextFile; ANummer: Integer);
begin
  WriteLn(ADatei, IEGedcomPerson + IntToStr(ANummer) + IEGedcomPersonEnde);
end;

procedure SchreibeGedcomPersonFelder(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean);
var
  Vorname, Text, Geschlecht: AnsiString;
begin
  Vorname := GedcomExportVornamen(APerson.Vornamen, AVorfahren);
  Text := Vorname + ' /' + Trim(APerson.Name) + '/';
  if AUtf8 then Text := AnsiToUtf8(Text);
  WriteLn(ADatei, IEGedcomName + Text);
  if Trim(APerson.Namex) <> '' then
  begin
    Text := APerson.Namex;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, IEGedcomName + '/' + Text + '/');
    WriteLn(ADatei, IEGedcomNameVariante);
  end;
  if Trim(APerson.Rufname) <> '' then
    WriteLn(ADatei, IEGedcomRufname + APerson.Rufname);
  if Trim(APerson.Hausname) <> '' then
  begin
    Text := APerson.Hausname;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, IEGedcomName + '/' + Text + '/');
    WriteLn(ADatei, IEGedcomNameHof);
  end;
  if AVorfahren then
    Geschlecht := UpperCase(APerson.Geschlecht)
  else
    Geschlecht := UCaseOSB(APerson.Geschlecht);
  if Geschlecht = 'W' then
    WriteLn(ADatei, IEGedcomSexF)
  else if Geschlecht = 'M' then
    WriteLn(ADatei, IEGedcomSexM)
  else if (Geschlecht = 'X') or (Trim(APerson.Geschlecht) = '') then
    WriteLn(ADatei, IEGedcomSexU);
  if Trim(APerson.Beruf) <> '' then
  begin
    Text := APerson.Beruf;
    if AUtf8 then Text := AnsiToUtf8(Text);
    WriteLn(ADatei, IEGedcomBeruf + Text);
  end;
  if Trim(APerson.Religion) <> '' then
    WriteLn(ADatei, IEGedcomReligion + APerson.Religion);
  if Trim(APerson.ID) <> '' then
    WriteLn(ADatei, IEGedcomID + APerson.ID);
end;

procedure SchreibeGedcomKopf(var ADatei: TextFile; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer);
var
  St4, St5, Tag, Monat, Jahr: AnsiString;
begin
  if AUtf8 then
    WriteLn(ADatei, #$EF#$BB#$BF + IEGedcomKopf)
  else
    WriteLn(ADatei, IEGedcomKopf);
  AAnsiFlag := 0;
  AUtf8Flag := 0;
  AWeiteresFlag := 0;
  if AAnsi then
  begin
    AAnsiFlag := 1;
    WriteLn(ADatei, IEGedcomZeichensatzANSI);
  end
  else if AUtf8 then
  begin
    AUtf8Flag := 1;
    WriteLn(ADatei, IEGedcomZeichensatzUTF8);
  end
  else if AUnicode then
  begin
    AUtf8Flag := 1;
    WriteLn(ADatei, IEGedcomZeichensatzUnicode);
  end;
  WriteLn(ADatei, IEGedcomQuelle);
  WriteLn(ADatei, IEGedcomProgrammversion);
  WriteLn(ADatei, IEGedcomZiel);
  St4 := DateToStr(Date);
  Jahr := Copy(St4, 7, 4);
  St5 := DateToStr(Date);
  Monat := Copy(St5, 4, 2);
  St4 := DateToStr(Date);
  Tag := Copy(St4, 1, 2);
  WriteLn(ADatei, IEGedcomDatum + GedcomDatum(Tag, Monat, Jahr));
  if AUtf8Flag = 1 then
    WriteLn(ADatei, IEGedcomDatei + AnsiToUtf8(ExtractFileName(ADateiname)))
  else
    WriteLn(ADatei, IEGedcomDatei + ExtractFileName(ADateiname));
  WriteLn(ADatei, IEGedcomAbsenderVerweis);
  WriteLn(ADatei, IEGedcomVersionKopf);
  WriteLn(ADatei, IEGedcomVersion);
  WriteLn(ADatei, IEGedcomForm);
  WriteLn(ADatei, IEGedcomOrtKopf);
  WriteLn(ADatei, IEGedcomOrtForm);
end;

procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean);

  procedure SchreibeFeld(const APraefix, AWert: AnsiString);
  begin
    if Trim(AWert) <> '' then
      if AUtf8 then
        WriteLn(ADatei, APraefix + AnsiToUtf8(AWert))
      else
        WriteLn(ADatei, APraefix + AWert);
  end;

begin
  WriteLn(ADatei, IEGedcomSprache);
  WriteLn(ADatei, IEGedcomAbsender);
  if Trim(AAbsender.Name) = '' then
    WriteLn(ADatei, IEGedcomAbsenderUnbekannt)
  else
  begin
    WriteLn(ADatei, IEGedcomAdresse);
    SchreibeFeld(IEGedcomAdresse1, AAbsender.Name);
    SchreibeFeld(IEGedcomAdresse2, AAbsender.Vorname);
    SchreibeFeld(IEGedcomPostleitzahl, AAbsender.PLZ);
    SchreibeFeld(IEGedcomOrt, AAbsender.Ort);
    SchreibeFeld(IEGedcomTelefon, AAbsender.Telefon);
    SchreibeFeld(IEGedcomEmail, AAbsender.Email);
  end;
end;

end.
