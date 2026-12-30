unit AHNGlobaleSucheVertrag;

{ Portierter Vertrag fuer die Globale Suche. Die Referenz arbeitet mit
  BDE-Hilfstabellen und einem SQL-String; der Port uebergibt die geprueften
  Kriterien als Wertesatz an das Datenmodul und erhaelt die Treffer als
  unveraenderliche Zeilen. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TGlobaleSucheKriterium = record
    Verknuepfung: string;
    Negiert: Boolean;
    Feld: string;
    GehoertZuEhe: Boolean;
    Bedingung: string;
    Wert: string;
  end;
  TGlobaleSucheKriterien = array of TGlobaleSucheKriterium;

  TGlobaleSucheAuftrag = record
    Kriterien: TGlobaleSucheKriterien;
    OrtFilter: string;
    PartnerName: string;
    PartnerBedingung: string;
  end;

  TGlobaleSuchePerson = record
    Nummer: Integer;
    Name, Vornamen, Rufname, Geschlecht, Religion, Beruf, Hausname, IDNR,
      Namex, Lebt, Kommentar: string;
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufpat, Lebensort: string;
    Sttag, Stmonat, Stjahr, Stort, Todesurs: string;
    Begtag, Begmonat, Begjahr, Begort: string;
  end;
  TGlobaleSuchePersonen = array of TGlobaleSuchePerson;

  TGlobaleSucheEhe = record
    Nummer, Epnum: Integer;
    Htag, Hmonat, Hjahr, Hort, Trauz: string;
    Satag, Samonat, Sajahr, Saort, Satrauz: string;
    Verbind, Schtag, Schmonat, Schjahr, Schort: string;
  end;
  TGlobaleSucheEhen = array of TGlobaleSucheEhe;

  TGlobaleSucheErgebnis = record
    Nummer: Integer;
    Geschlecht, Name: string;
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Sttag, Stmonat, Stjahr, Stort: string;
    Htag, Hmonat, Hjahr, Hort, Hname: string;
  end;
  TGlobaleSucheErgebnisse = array of TGlobaleSucheErgebnis;

  TGlobaleSucheZeileEingabe = record
    Verknuepfung, Feld, Bedingung, Wert: string;
  end;
  TGlobaleSucheZeilenEingaben = array[0..8] of TGlobaleSucheZeileEingabe;

implementation

end.
