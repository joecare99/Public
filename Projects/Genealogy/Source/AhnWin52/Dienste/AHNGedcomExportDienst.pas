unit AHNGedcomExportDienst;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNDatenmodul, AHNGedcomExportVertrag, AHNGedcomExportSchreiber;

type
  PGedcomQuellenliste = ^AnsiString;

procedure SchreibeGedcomVorfahrenEhe(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const AEhe: TGedcomExportEhe;
  const AEintrag: AnsiString; var AOrtsliste, AQuellenliste: AnsiString;
  AUtf8: Boolean); overload;
procedure SchreibeGedcomVorfahrenEhe(ADaten: TDataModule2;
  var ADatei: TextFile; const AEhe: TGedcomExportEhe;
  const AEintrag: AnsiString; var AOrtsliste, AQuellenliste: AnsiString;
  AUtf8: Boolean); overload;
procedure SchreibeGedcomPaarEreignisse(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const APaar: TGedcomExportPaar;
  var AOrtsliste: AnsiString; AUtf8: Boolean); overload;
procedure SchreibeGedcomPaarEreignisse(ADaten: TDataModule2;
  var ADatei: TextFile; const APaar: TGedcomExportPaar;
  var AOrtsliste: AnsiString; AUtf8: Boolean); overload;
procedure SchreibeGefundenenGedcomQuellenverweis(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const ATitel: AnsiString; APerson: Boolean;
  AQuellenliste: PGedcomQuellenliste); overload;
procedure SchreibeGefundenenGedcomQuellenverweis(ADaten: TDataModule2;
  var ADatei: TextFile; const ATitel: AnsiString; APerson: Boolean;
  AQuellenliste: PGedcomQuellenliste); overload;
procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean); overload;
procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean); overload;
procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean); overload;
procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean); overload;

implementation

uses SysUtils, AHNHelpers;

procedure SchreibeGedcomPaarEreignisse(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const APaar: TGedcomExportPaar;
  var AOrtsliste: AnsiString; AUtf8: Boolean);

  procedure SchreibeHeiratsdetails(const AEreignis: TGedcomPaarEreignis);
  begin
    if Trim(AEreignis.Ort) = '' then Exit;
    SchreibeGedcomGefundenenEreignisOrt(ADaten, ADatei, AEreignis.Ort,
      AOrtsliste, AUtf8);
    SchreibeGedcomTrauzeugen(ADatei, AEreignis.Zeugen, AUtf8);
    if AEreignis.Quelle <> '' then
      SchreibeGefundenenGedcomQuellenverweis(ADaten, ADatei, AEreignis.Quelle,
        False, nil);
  end;

begin
  SchreibeGedcomPaarVerlobung(ADatei, APaar.Verbindung);
  if SchreibeGedcomPaarEreigniskopf(ADatei, APaar, APaar.Kirche, gfeKirche) then
  begin
    SchreibeHeiratsdetails(APaar.Kirche);
    SchreibeGedcomPaarEheStatus(ADatei, APaar.Verbindung);
  end;
  if SchreibeGedcomPaarEreigniskopf(ADatei, APaar, APaar.Standesamt,
    gfeStandesamt) then
    SchreibeHeiratsdetails(APaar.Standesamt);
  if SchreibeGedcomPaarEreigniskopf(ADatei, APaar, APaar.Scheidung,
    gfeScheidung) and (Trim(APaar.Scheidung.Ort) <> '') then
  begin
    SchreibeGedcomEreignisOrtMitVerweis(ADaten, ADatei, APaar.Scheidung.Ort,
      AOrtsliste, AUtf8);
    if Trim(APaar.Scheidung.Quelle) <> '' then
      SchreibeGefundenenGedcomQuellenverweis(ADaten, ADatei,
        APaar.Scheidung.Quelle, False, nil);
  end;
  SchreibeGedcomPaarEheNotiz(ADatei, APaar);
end;

procedure SchreibeGedcomVorfahrenEhe(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const AEhe: TGedcomExportEhe;
  const AEintrag: AnsiString; var AOrtsliste, AQuellenliste: AnsiString;
  AUtf8: Boolean);

  procedure SchreibeHeirat(const AEreignis: TGedcomFamilienEreignis;
    AArt: TGedcomFamilienEreignisArt; const AQuelle: AnsiString);
  begin
    if not SchreibeGedcomVorfahrenFamilienEreignis(ADatei, AEreignis, AArt) then
      Exit;
    if Trim(AEreignis.Ort) <> '' then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(ADaten, ADatei, AEreignis.Ort,
        AOrtsliste, AUtf8);
      SchreibeGedcomTrauzeugen(ADatei, AEreignis.Zeugen, AUtf8);
      SchreibeGefundenenGedcomQuellenverweis(ADaten, ADatei, AQuelle,
        False, @AQuellenliste);
    end;
  end;

begin
  SchreibeGedcomEheStatus(ADatei, AEhe.Verbindung);
  SchreibeHeirat(AEhe.Kirche, gfeKirche, AEhe.Quellen.Kirche);
  SchreibeHeirat(AEhe.Standesamt, gfeStandesamt, AEhe.Quellen.Standesamt);
  if SchreibeGedcomVorfahrenFamilienEreignis(ADatei, AEhe.Scheidung,
    gfeScheidung) then
  begin
    SchreibeGedcomEreignisOrtMitVerweis(ADaten, ADatei, AEhe.Scheidung.Ort,
      AOrtsliste, AUtf8);
    SchreibeGefundenenGedcomQuellenverweis(ADaten, ADatei,
      AEhe.Quellen.Scheidung, False, @AQuellenliste);
  end;
  SchreibeGedcomVorfahrenEheNotiz(ADatei, AEhe.Verbindung, AEintrag);
end;

procedure SchreibeGefundenenGedcomQuellenverweis(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const ATitel: AnsiString; APerson: Boolean;
  AQuellenliste: PGedcomQuellenliste);
var
  Nummer: Integer;
begin
  if ADaten.SucheGedcomQuellentitel(ATitel, Nummer) then
  begin
    SchreibeGedcomQuellenverweis(ADatei, Nummer, APerson);
    if AQuellenliste <> nil then
      AQuellenliste^ := AQuellenliste^ + Zahl6(Nummer) + '*';
  end;
end;

procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
begin
  if Trim(AOrt) = '' then Exit;
  if ADaten.SucheGedcomEreignisOrt(AOrt) then
  begin
    SchreibeGedcomEreignisOrt(ADatei, AOrt, ADaten.LeseGedcomEreignisOrt, AUtf8);
    SchreibeGedcomEreignisOrtVerweis(ADatei, ADaten.GedcomEreignisOrtSatznummer,
      AOrtsliste);
  end;
end;

procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  ADatei: TGedcomDatei; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
begin
  if Trim(AOrt) = '' then Exit;
  ADaten.SucheGedcomEreignisOrt(AOrt);
  SchreibeGedcomEreignisOrt(ADatei, AOrt, ADaten.LeseGedcomEreignisOrt, AUtf8);
  if ADaten.SucheGedcomEreignisOrt(AOrt) then
    SchreibeGedcomEreignisOrtVerweis(ADatei, ADaten.GedcomEreignisOrtSatznummer,
      AOrtsliste);
end;

procedure SchreibeGedcomPaarEreignisse(ADaten: TDataModule2;
  var ADatei: TextFile; const APaar: TGedcomExportPaar;
  var AOrtsliste: AnsiString; AUtf8: Boolean);
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
    SchreibeGedcomPaarEreignisse(ADaten, TextDatei, APaar, AOrtsliste, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomVorfahrenEhe(ADaten: TDataModule2;
  var ADatei: TextFile; const AEhe: TGedcomExportEhe;
  const AEintrag: AnsiString; var AOrtsliste, AQuellenliste: AnsiString;
  AUtf8: Boolean);
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
    SchreibeGedcomVorfahrenEhe(ADaten, TextDatei, AEhe, AEintrag,
      AOrtsliste, AQuellenliste, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGefundenenGedcomQuellenverweis(ADaten: TDataModule2;
  var ADatei: TextFile; const ATitel: AnsiString; APerson: Boolean;
  AQuellenliste: PGedcomQuellenliste);
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
    SchreibeGefundenenGedcomQuellenverweis(ADaten, TextDatei, ATitel,
      APerson, AQuellenliste);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
    SchreibeGedcomEreignisOrtMitVerweis(ADaten, TextDatei, AOrt, AOrtsliste,
      AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
    SchreibeGedcomGefundenenEreignisOrt(ADaten, TextDatei, AOrt, AOrtsliste,
      AUtf8);
  finally
    TextDatei.Free;
  end;
end;

end.
