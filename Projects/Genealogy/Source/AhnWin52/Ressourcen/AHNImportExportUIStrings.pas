unit AHNImportExportUIStrings;

{$mode objfpc}{$H+}

interface

const
  IEGedcomDateifilter = 'Gedcom-Dateien (*.ged)|*.ged';
  IEGedcomImportTitel = 'GEDCOM-Import';
  IEGedcomProtokollTitel = 'GEDCOM-Import - Protokoll';
  IEGedcomProtokollSpeicherfehler =
    'Das Importprotokoll konnte nicht gespeichert werden: ';
  IEGedcomProtokollPfad = 'Importprotokoll: ';
  IEGedcomProtokollOeffnen = 'Protokoll im Standard-Editor ' + #246 + 'ffnen?';
  IEGedcomProtokollOeffnenFehler =
    'Das Importprotokoll konnte nicht ge' + #246 + 'ffnet werden. Datei: ';
  IEGedcomZeichenverlustFrage =
    'Beim Fortsetzen koennen diese Zeichen ersetzt werden. ' +
    'Die Originalzeilen bleiben im Importprotokoll erhalten. ' +
    'Trotzdem importieren?';
  IEGedcomPruefhinweise = '%d Pr' + #252 + 'fhinweise im Importprotokoll.';
  IEGedcomAbgebrochen = 'GEDCOM-Import abgebrochen: ';
  IEGedcomTeilimportPruefen = 'Bereits importierte Daten bitte pr' + #252 + 'fen.';
  IEGedcomOffeneAenderungen = 'Bitte speichern oder verwerfen Sie vor dem GEDCOM-Import alle offenen Datenbank-Aenderungen.';
  IEGedcomDatenbankenVerschieden = 'Der GEDCOM-Import benoetigt alle Zieldateien in derselben Datenbank und Sitzung.';
  IEGedcomTransaktionAktiv = 'Der GEDCOM-Import kann nicht innerhalb einer laufenden Transaktion gestartet werden.';
  IEGedcomRollbackFehler = 'Rollback fehlgeschlagen: ';
  IEGedcomVerwerfenFehler = 'Fehler beim Verwerfen offener Datensaetze:';
  IEOFBVorschauNichtVerfuegbar = 'Die Druckvorschau ist nicht verfuegbar.';
  IEOFBDatenNichtLesebereit = 'Die OFB-Daten sind nicht lesebereit.';
  IEOFBDruckfelderFehlen = 'Die OFB-Druckfelder fehlen.';
  IEOFBKeineEintraege = 'Keine Eintraege.';
  IEOFBUeberschriftTitel = 'OFB';
  IEOFBUeberschriftFrage = #220'berschrift : ';
  IETextDateifilter = 'Text-Dateien (*.txt)|*.txt';
  IEAdressenSchreiben = 'Adressen schreiben';
  IEAdressenGeschrieben = ' Adresse(n) geschrieben.';
  IEAdressenNurLebende = '(Nur lebende Personen !)';
  IERegisterVorschauGeoeffnet = 'Die Druckvorschau ist bereits geoeffnet.';
  IENamensregisterTitel = 'Namens-Register';
  IEOrtsregisterTitel = 'Orts-Register';
  IEVorfahrenVon = 'Vorfahren von';
  IENachfahrenVon = 'Nachfahren von';

implementation

end.
