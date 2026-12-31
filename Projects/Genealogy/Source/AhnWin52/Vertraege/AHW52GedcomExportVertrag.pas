unit AHW52GedcomExportVertrag;

{$mode objfpc}{$H+}
{$codepage utf8}

{ Lesezugriffs-Vertrag zwischen Datenmodul und GEDCOM-Export: der Snapshot
  enthaelt die fuer den Export benoetigten Personen, Ehen, Orte und Quellen
  in der Reihenfolge der Mandantentabellen. }

interface

uses AHNGedcomExportVertrag;

type
  TAHW52GedcomExportPerson = record
    Person: TGedcomExportPerson;
    Vater, Mutter: Integer;
    Geburt, Taufe, Tod, Bestattung: TGedcomPersonEreignis;
    Kommentar: string;
  end;
  TAHW52GedcomExportPersonen = array of TAHW52GedcomExportPerson;

  TAHW52GedcomExportEhe = record
    Nummer, Epnum: Integer;
    Ehe: TGedcomExportEhe;
  end;
  TAHW52GedcomExportEhen = array of TAHW52GedcomExportEhe;

  TAHW52GedcomExportOrte = array of TGedcomExportOrt;
  TAHW52GedcomExportQuellen = array of TGedcomExportQuelle;

  TAHW52GedcomExportAdoption = record
    Nummer, Av, Am: Integer;
  end;
  TAHW52GedcomExportAdoptionen = array of TAHW52GedcomExportAdoption;

implementation

end.
