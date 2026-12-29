unit AHNDatenmodulUIStrings;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

resourcestring
  DMBezugspersonFehlt = 'Die Bezugsperson wurde nicht gefunden.';
  DMAusgewaehltePersonFehlt = 'Die ausgewaehlte Person wurde nicht gefunden.';
  DMElternKindKreis = 'Diese Verbindung wuerde einen Eltern-Kind-Kreis erzeugen.';
  DMVerbindungBesteht = 'Die Verbindung besteht bereits.';
  DMEheMehrdeutig = 'Die Verbindung ist mehrfach vorhanden und kann nicht eindeutig gespiegelt werden.';
  DMEheUngueltig = 'Die Verbindung hat keine gueltigen Personen und kann nicht gespeichert werden.';
  DMEheTransaktion = 'Die Verbindung kann nicht innerhalb einer anderen Transaktion gespeichert werden.';
  DMEheWiederherstellung = 'Die bearbeitete Verbindung konnte nach dem Rollback nicht wiedergefunden werden.';
  DMEhePersonenquelleUngueltig = 'Die Verbindung benoetigt die Personentabelle derselben Datenbank und Sitzung.';
  DMVerbindungTransaktion = 'Die Verbindung kann nicht in einer laufenden Transaktion angelegt werden.';
  DMFamilienbeziehungVeraltet = 'Die Familienbeziehung ist nicht mehr aktuell.';
  DMFamilienpersonFehlt = 'Die Familienperson wurde nicht gefunden.';
  DMTrennenTransaktion = 'Trennen innerhalb einer laufenden Transaktion ist nicht moeglich.';
  DMVerbindungFehlt = 'Die Verbindung besteht nicht mehr.';
  DMKindFehlt = 'Das Kind wurde nicht gefunden.';
  DMElternbeziehungFehlt = 'Die Elternbeziehung besteht nicht mehr.';
  DMElternverweisPersonFehlt = 'Person fuer Elternverweis nicht gefunden.';
  DMElternstelleBelegt = 'Die Elternstelle ist bereits belegt und wird nicht ueberschrieben.';
  DMBeziehungsplanUngueltig = 'Der Personen-Beziehungsplan ist ungueltig.';
  DMBestaetigungBezugspersonFehlt = 'Die Bezugsperson konnte beim Bestaetigen nicht gefunden werden.';
  DMNummerVergeben = 'Die reservierte Personen-Nummer ist bereits vergeben.';
  DMQuelleNichtGefunden = 'Die ausgewählte Quelle wurde nicht gefunden.';
  DMQuellentitelLeer = 'Bitte geben Sie einen Quellentitel ein.';
  DMQuelleOffeneAenderungen = 'Bitte speichern oder verwerfen Sie zuerst die Änderungen an Personen und Familien.';
  DMQuellentitelVorhanden = 'Ein Eintrag mit diesem Quellentitel besteht bereits.';
  DMQuelleTransaktion = 'Die Quelle kann während einer anderen Transaktion nicht umbenannt werden.';
  DMPlausibilitaetDatumsfehler = 'Schreibfehler in Datum o.ä.';

implementation

end.
