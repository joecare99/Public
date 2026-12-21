unit AHNGedcomExportModell;

interface

type
  TGedcomExportPerson = record
    Nummer: Integer;
    Vornamen, Name, Namex, Rufname, Hausname: AnsiString;
    Geschlecht, Beruf, Religion, ID, Lebt: AnsiString;
    Taufpaten, Todesursache: AnsiString;
    Quelle, Geburtsquelle, Taufquelle, Sterbequelle, Bestattungsquelle: AnsiString;
    Lebensort, Adresse1, Adresse2, Adresszusatz, PLZ, Ort: AnsiString;
    Telefon, Email, Webseite: AnsiString;
  end;

  TGedcomExportQuelle = record
    Nummer, Satznummer: Integer;
    Titel, Abkuerzung, Ereignis, Von, Bis, Standort: AnsiString;
    Publikation, Bestand, Bemerkung, Medium: AnsiString;
  end;

  TGedcomExportOrt = record
    Name, Abkuerzung, PLZ, Kreis, Bundesland, Land: AnsiString;
    GOV, Maidenhead, Breite, Laenge: AnsiString;
  end;

  TGedcomPaarEreignis = record
    Datum, Ort, Zeugen, Quelle: AnsiString;
  end;
  TGedcomExportPaar = record
    Nummer, Vater, Mutter, Kinder, Verbindung: AnsiString;
    Kirche, Standesamt, Scheidung: TGedcomPaarEreignis;
  end;

  TGedcomFamilienQuellen = record
    Kirche, Standesamt, Scheidung: AnsiString;
  end;

  TGedcomFamilienEreignisArt = (gfeKirche, gfeStandesamt, gfeScheidung);
  TGedcomFamilienEreignis = record
    Tag, Monat, Jahr, Ort, Zeugen: AnsiString;
  end;
  TGedcomExportEhe = record
    Verbindung: AnsiString;
    Kirche, Standesamt, Scheidung: TGedcomFamilienEreignis;
    Quellen: TGedcomFamilienQuellen;
  end;

  TGedcomFamilienverweisEmpfaenger = procedure(AKind: Boolean;
    const ANummer: AnsiString) of object;

  TGedcomPersonEreignisArt = (gpeGeburt, gpeTaufe, gpeTod, gpeBestattung);
  TGedcomPersonEreignis = record
    Art: TGedcomPersonEreignisArt;
    Tag, Monat, Jahr, Ort: AnsiString;
  end;
  TGedcomEreignisOrt = record
    Kreis, Bundesland, Land: AnsiString;
  end;

function GedcomExportVornamen(const AVornamen: AnsiString;
  AVorfahren: Boolean): AnsiString;

implementation

uses SysUtils;

function GedcomExportVornamen(const AVornamen: AnsiString;
  AVorfahren: Boolean): AnsiString;
begin
  Result := Trim(AVornamen);
  if Pos('!', Result) > 0 then
    if AVorfahren then
      Delete(Result, Pos('!', Result), 1)
    else
      Delete(Result, Pos('!', AVornamen), 1);
end;

end.
