# Genealogie/source
Source files for genealogical programms 

## AHNENWIN 5.2

Das Lazarus-Produktprojekt ist `FPC/AHNWIN52.lpi` (relativ zum
Genealogie-Projektverzeichnis). `Delphi_Ahnenwin` bleibt die Delphi/BDE-Referenz
für 5.1. Der frühere `FPC/AHNWIN52.dpr` bleibt als Listing erhalten; gebaut wird
`FPC/AHNWIN52.lpr`. Das normale Produkt startet über das neue Hauptfenster
`AhnWin52/Views/AHNHauptfenster.pas`; es kann ohne Mandant starten, Mandanten
öffnen/wechseln und schließen. Das alte `frmAhnenWinMain.pas` ist nicht mehr
Produktpfad und dient nur noch als Übergangsbestand für Tests. Die alte
`AhnWin52/AHNWIN51.dpr/.lpi/.lps` sowie mORMot-/SynPDF-/wPDF-Altpfade wurden
entfernt.

```powershell
C:\Lazarus\lazbuild.exe -B FPC\AHNWIN52.lpi
& 'C:\Projekte\Delphi\bin\x86_64-win64\AHNWIN52.exe' --read-only '<Testdatenverzeichnis>'
```

Der Vorschaumodus liest `AWD.DB` und, falls vorhanden, `MRG.DB` aus dem
explizit angegebenen Verzeichnis.
Er öffnet weder die alten Bearbeitungsformulare noch einen BDE-/SQLDB-Datensatz.
Bitte nur eine isolierte, unverschlüsselte Testkopie verwenden, die nicht
gleichzeitig bearbeitet wird. Die Vorschau unterstützt Personen-Nr. oder das
exakte Paar aus Nach- und Vornamen, ohne Beachtung der Groß-/Kleinschreibung.
Bei `intl850`-Tabellen liest sie Namen als CP850, einschließlich Umlauten,
`ß` und Akzenten. `Müller`, `Muller` und `Mueller` bleiben verschiedene Namen.
Ein leerer Vorname sucht nach einem tatsächlich leeren Vornamen, nicht nach
allen Personen mit gleichem Nachnamen. Mehrere Treffer werden angeboten; ein
Nichttreffer oder Zurücksetzen löscht die bisherige Anzeige.

Die Detailansicht zeigt, soweit vorhanden, Geburt, Taufe, Tod und Bestattung
mit Datum und Ort sowie Beruf und Lebensort. Teilangaben bleiben erhalten;
fehlende Datumsbestandteile werden nicht ergänzt. Die Detailansicht ist
schreibgeschützt. Vater und Mutter werden über `Vater`/`Mutter` per Personen-Nr.
in derselben `AWD.DB` aufgelöst. Leere, nicht auflösbare und ungültige Verweise
werden getrennt angezeigt. Aus `MRG.DB` zeigt die Vorschau Partnername und
-nummer, Verbindungsart sowie Heiratsdatum und -ort, soweit vorhanden. Pro
Person werden nur deren eigene `Nummer`-Zeilen angezeigt; getrennte Ereignisse
zum gleichen Partner bleiben getrennt. Die Anzeige umfasst Heirat, Standesamt
und Trennung mit den jeweils vorhandenen Datums- und Ortsfeldern sowie den
zugehörigen gespeicherten Belegverweisen. Die Belegfelder `Hqu`, `Saqu` und
`Schqu` enthalten laut historischem Zugriff den Titeltext selbst (Suche über
`Table38.Titel`); sie werden deshalb unverändert als Titel angezeigt.
Bei vorhandenem `sour2.DB` zeigt die Vorschau zusätzliche Quellmetadaten nur
bei eindeutigem Titel nach OS-Locale-Vergleich; mehrdeutige Titel werden als
solche markiert. Unix-`C`/`POSIX`-Sortierumgebungen ohne aktive Locale werden
bei vorhandenen Quellzeilen abgelehnt. Memo-Felder werden nicht gelesen. Die
Partnerliste folgt der `num`-Indexfolge (`Nummer`, `Indj`, `Indm`, Datensatz-Nr.);
die BDE-Reihenfolge wurde mit synthetischen ASCII-Sortierwerten abgeglichen.
Eine optionale BDE-Probe zeigt eine abweichende `intl`-Sortierung für
Nicht-ASCII-Sortierwerte; solche Werte werden deshalb weiterhin abgelehnt. Die
Anzeige weist bei auflösbaren Partnern auf fehlende oder mehrdeutige passende Gegenzeilen hin;
sie wählt bei Mehrdeutigkeit keine Gegenzeile aus, fasst Datensätze nicht
automatisch zusammen und repariert sie nicht. Memo-Texte werden nicht gelesen.

Kinder und Geschwister werden aus den Elternverweisen in `AWD.DB` ermittelt.
Die Vorschau zeigt bei Geschwistern, ob Vater, Mutter oder beide Elternteile
gemeinsam sind. Fehlende oder ungültige Verweise begründen keine
Geschwisterbeziehung. Stiefgeschwister werden nicht aus Partnerverbindungen
abgeleitet.

Über **Verknüpfte Personen** lässt sich jedes auflösbare Familienmitglied per
**Öffnen**, Doppelklick oder Enter anzeigen. **Zurück** geht den Weg zur
vorherigen Person zurück. Suchfelder und Trefferliste bleiben dabei erhalten;
eine neue Suche oder Trefferauswahl startet einen neuen Navigationsverlauf.

Innerhalb einer Trefferliste verwendet die Vorschau die Datumsfelder des
`geba`-Index und die Personen-Nr. als letztes Sortierfeld. Die allgemeine
`intl850`-Reihenfolge zwischen unterschiedlichen Namen wird nicht nachgebildet.
Für `DBWINUS0`-Tabellen bleibt das Lesen auf ASCII beschränkt; unbekannte
Sortierkennungen werden abgelehnt. Dieser Modus ist keine Freigabe der
Bearbeitungs- oder Speicherfunktionen.

Siehe [Testanleitung](AhnWin52Tests/README.md) und
[BDE-Vergleich zur Namenssuche](AhnWin52/ReverseEngineering/PersonSearchGebaBDEProbe.md).

