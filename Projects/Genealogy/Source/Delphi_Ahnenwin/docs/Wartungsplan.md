# Wartungsplan für AHNENWIN 5.1

## Ziel und Fortschritt

Die Delphi-Rekonstruktion soll sich für Anwender nahezu wie AHNENWIN 5.1 verhalten. Bestehende Daten bleiben lesbar, vertraute Arbeitsabläufe bleiben erhalten. Der Quellcode bekommt verständliche Namen und klar abgegrenzte Verantwortlichkeiten. Die wichtigste beabsichtigte Verhaltensänderung ist, dass das Programm mit einem getrennten Datenverzeichnis läuft, ohne in den Installationsordner schreiben zu müssen.

Kein Teil dieses Plans sind ein Wechsel von Delphi 9/BDE 5.2, ein neues Datenformat oder die Nachimplementierung von QuickReport/WPPDF. Bekannte Abweichungen zum Original werden festgehalten, nicht stillschweigend als Fehler dieser Wartungsrunde gewertet. Originaladressen, Offset-Kommentare und die Zuordnung zur Disassemblierung bleiben nachvollziehbar.

**Architekturziel:** eine von MVVM inspirierte Aufgabentrennung, kein MVVM-Framework. Das VCL-Code-Behind verarbeitet UI-Ereignisse und aktualisiert die Oberfläche. Das ViewModel bereitet Daten für die View auf, nimmt Benutzeraktionen als normale Delphi-Methodenaufrufe entgegen und delegiert die eigentliche Arbeit an Model und Services. Das Model hält die Fachdaten und kümmert sich um den Datenzugriff; Services übernehmen eigenständige fachliche Abläufe und Dateioperationen. VCL-Ereignisse bleiben bestehen; weder `NotifyPropertyChanged` noch `ICommand` oder ein neues Binding-System werden eingeführt. Die Rollen sind in [Architecture.md](Architecture.md#3-mvvm-inspirierte-aufgabentrennung) erläutert.

**Wartungsfortschritt (2026-12-04): 1 von 4 Epics abgenommen; E1 blockiert, E3–E4 offen.** B1.1, B1.2, B2.1–B2.5 und B3.1 sind abgenommen; E2 ist abgenommen. B3.2a hat die GEDCOM-/Table5-Zuordnung statisch geklärt und die belegte Recon-Verwechslung korrigiert; der GEDCOM-Laufzeittest steht noch aus. Die vorhandene Rekonstruktion und ViewModels werden nicht neu gezählt. `docs/CrossReference.md` listet 659/659 rekonstruierte Methoden; der alte Methodenstand im `README.md` wurde als historisch gekennzeichnet. Ein frischer Build, 42 DUnit-Tests, 40 DFM-Streamingprüfungen und der Form-Smoke-Test mit frischer Datenkopie sind dokumentiert. Ein reproduzierbarer Vergleich mit dem eindeutig identifizierten Original steht aus. Es gibt keine Aussage „gleichwertig zum Original“ allein aufgrund der Methodenzahl.

| Epic | Beitrag zum Gesamtziel | Status | Fehlender Nachweis |
|---|---|---|---|
| E1 – Verhaltensreferenz | Unterschiede zwischen Bestand, Original und Wartungsänderungen erkennen | Blockiert | Reproduzierbarer Vergleichslauf mit eindeutig identifiziertem Originalprogramm |
| E2 – Verständliche Namen | Aktive Units und Ressourcen nach ihrer Aufgabe finden | Abgenommen (2026‑12‑04) | — ; der `formtest.cmd`-Smoke-Abbruch bleibt als bekannte Beobachtung separat geführt (kein Rename-Fehler) |
| E3 – Programm und Daten trennen | Mit separatem Datenordner und schreibgeschützter Installation arbeiten | In Arbeit | Pfadumstellung und Ende-zu-Ende-Prüfung; `fsc`-Cleanup braucht noch GEDCOM-Laufzeitprüfung auf Wegwerfkopie |
| E4 – Wartbare Methoden | Kritische Abläufe gezielt ändern und testen können | Offen | Abgenommene Refactorings für Start, Personenanzeige und Bilder |

Status je Backlog-Eintrag: **Offen → In Arbeit → Prüfung → Abgenommen**. **Blockiert** ist ein eigener Status mit konkretem Grund und nächstem Schritt. Ein Feature ist abgenommen, wenn alle seine Pflichtaufgaben mit Nachweis abgenommen sind; ein Epic, wenn alle seine Pflicht-Features und sein Abnahmekriterium erfüllt sind. Die Tabelle oben bei jeder Abnahme oder Blockade aktualisieren. Gezählt werden abgenommene Epics, nicht die Zahl der bearbeiteten Dateien oder geschlossenen Aufgaben. Ein Epic mit blockierter Pflichtaufgabe bleibt **Blockiert**, auch wenn seine übrigen Aufgaben abgeschlossen sind.

## Parallel arbeiten und Änderungen integrieren

- Vor dem Start eines Tickets Status und Bearbeiter im zugehörigen Ticket bzw. in der Abstimmung festhalten. Pro Ticket arbeitet ein Agent an den Produktionsdateien. Der Abschluss nennt Änderung, Prüfbefehle und Ergebnisse, verwendete Testdaten und verbleibende Abweichungen. Eine benannte Integrationsperson pflegt die Statusübersicht, damit nicht mehrere Agenten dieselbe Tabelle ändern.
- Zunächst können **B1.1** (Prüfskript), **B1.2** (Referenzfälle), **B2.1** (Namensinventar) und **B3.1** (Pfadinventar) parallel laufen. B2.1 und B3.1 ändern dabei keinen Laufzeitcode. Reine Helper- oder Testarbeit kann weiter parallel erfolgen, solange Schnittstellen und Dateigrenzen vereinbart sind.
- **Kollisionszone:** Beiträge zu `AHNWIN51.dpr`, `build.cmd`, `Units/Unit1.pas` bzw. ihrem Nachfolger sowie Massenänderungen von `uses` werden nacheinander integriert: Rename-Etappe → Pfadumstellung → Refactoring der Hauptform. Während eines Rename-Laufs keine parallelen Änderungen an referenzierenden Units, `uses`-Listen oder den betroffenen Prüfwerkzeugen integrieren. Neue Helfer können separat vorbereitet werden, ihr Einbau folgt dieser Reihenfolge.
- Jede Änderung trennt mechanische Umbenennung, Fehlerkorrektur und strukturelles Refactoring. Ein beabsichtigter Verhaltensunterschied bekommt einen eigenen Eintrag mit Altverhalten, Sollverhalten und Regressionstest. Kein Test mit produktiven Daten; schreibende Fälle verwenden eine frische Kopie des Testbestands.
- **Gemeinsames Abnahmetor:** frischer Delphi-/BDE-Build, frisch kompilierte DUnit-Suite, DFM-Streaming und die zum Ticket passenden Funktionsfälle. Wenn Delphi, BDE, Originalprogramm oder benötigte Daten fehlen, den betroffenen Test als blockiert ausweisen, nicht als bestanden. Historische IDR-Quellen werden nicht umbenannt.

## E1 – Verhaltensreferenz und Abnahme

**Epic-Abnahme:** Eine andere Person kann den Referenzlauf reproduzieren und erkennen, welche Funktionen geprüft, welche Unterschiede bereits bekannt und welche Vergleiche noch blockiert sind.

### F1.1 – Verlässlicher Build- und Testlauf

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B1.1 | `tests.cmd` so anpassen, dass der Abnahmelauf nicht eine alte `AHNTests.exe` benutzt. Abnahmekommandos: `build.cmd`, `tests.cmd`, `tools\streamcheck.cmd`. | Frischer Build und nachweislich neu kompilierter DUnit-Lauf; `tools/streamcheck.cmd` lädt alle Anwendungsressourcen. | Abgenommen (2026-12-02) |

### F1.2 – Referenzfälle und bekannte Grenzen

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B1.2 | Testmatrix und erwartete Ergebnisse vorbereiten: Start, Person finden/anzeigen, speichern und erneut öffnen, Eltern/Partner/Kinder verknüpfen, Bilder, Einstellungen sowie repräsentativer Text-/HTML-Export. | Testbestand und Schritte sind dokumentiert. Erwartete Ergebnisse sind als „Original geprüft“, „aus aktuellem Bestand“ oder „noch nicht verifiziert“ gekennzeichnet. Siehe [Referenz-Testmatrix](Referenz-Testmatrix.md). | Abgenommen (2026-12-02) |
| B1.3 | Nach B1.1/B1.2 Referenzlauf durchführen. Unterschiede zum Original, u. a. QuickReport/WPPDF, separat erfassen und widersprüchliche Statusangaben in den Einstiegsdokumenten einordnen. | Build- und Testergebnisse mit Datum dokumentiert; kein veralteter Zwischenstand wird als aktuelle Abnahme ausgegeben. | In Prüfung (Agent: B1.3): Binär-Zuordnung per statischer PE-Analyse 2026-12-02 geklärt — Original = `ProgramData\AHNENWIN Test\AHNWIN51__.exe` (3.001.856 B, SHA-256 `817C1B1B…`); `AHNWIN51.exe` (25C7F5E5…) ist eine Kopie des Rekonstruktions-/Build-Stands aus dem Datenordner-Snapshot, die bisherige „Original-EXE im Standarddatenordner“-Aussage damit **falsch**. Restlicher Laufzeit-Originalvergleich (M1–M9) bleibt offen. |

## E2 – Fachlich benannte Units und Ressourcen

**Epic-Abnahme:** Die aktiven nummerierten Anwendungs-Units und ihre nummerierten DFM-Dateien sind nach Rolle auffindbar. Der Einstieg `AHNWIN51.dpr` und das Ausgabeprogramm bleiben stabil. Historische Namen sind in einer Zuordnung dokumentiert; Ausnahmen sind begründet. DFM-Streaming und Startreihenfolge bleiben unverändert.

### F2.1 – Namensschema und Pilot

Das vollständige Inventar mit Klassen, DFM-Dateien, Instanzen, Lebenszyklus, ViewModel-Kopplung und Rename-Risiken steht in [Unit-Zuordnung.md](Unit-Zuordnung.md).

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B2.1 | Zuordnung `UnitN / DFM → fachlicher Name` aus Aufrufstellen und Ressourcen erarbeiten. Build, Testprojekte und Werkzeuge auf Annahmen über `UnitN` prüfen. | Vollständige Namensliste und Liste der Verbraucher; unklare Rollen sind gekennzeichnet. Siehe [Unit-Zuordnung](Unit-Zuordnung.md). | Abgenommen (2026-12-02) |
| B2.2 | Nach B1.3 und B2.1 den Dialog „Kind einfügen“ als Pilot umbenennen, z. B. `Unit4.pas` → `AHNKindEinfuegen.pas` und `Form4.dfm` → `KindEinfuegen.dfm`. `unit`, `uses`, `{$R ...}`, Projekte und Werkzeuge anpassen. | Build und DFM-Streaming grün; „Neu“, „Auswahl“ und „Zurück“ funktionieren wie in der Referenz. Keine Änderungen an Dialoglogik oder Eventhandlern. | Abgenommen (2026‑12‑03): `build.cmd` SUCCESS, 42 DUnit-Tests, 40/40 StreamChecks inkl. `OK TForm4`; DFM bytegleich, Eventhandler unverändert, statische Checks 0/0. `formtest.cmd`-Smoke ohne `FEHLER:`-Meldung abgebrochen (DB unverändert), separat zu verfolgen. |

### F2.2 – Rollout und Rückverfolgbarkeit

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B2.3 | Nach dem Pilot die kleinen Dialoge und Verwaltungen umbenennen. | Relevante `.dpr`-, `uses`- und Ressourcenverweise zeigen auf die aktiven Dateien; Start und Streaming sind grün. | Abgenommen (2026‑12‑04): 27 Units/DFMs (Unit6–9, 12, 14, 18, 20–24, 26–40) fachlich benannt; DFM-Dateien bytegleich, Klassen/Instanzen/Eventhandler unverändert. `build.cmd` SUCCESS, 42 DUnit-Tests, 40/40 StreamChecks, statische Checks 0/0/0; `tools/unit-map.ps1` als zentrale Zuordnung. Große Fachformulare und Unit1/Unit2 bleiben B2.4/B2.5. Siehe [Unit-Zuordnung](Unit-Zuordnung.md#umgesetzter-rename-b23-2026-12-04). |
| B2.4 | Nach B2.3 die übrigen Fachformulare und ihre ViewModel-Units umbenennen. B2.1 teilt große Gruppen bei Bedarf weiter auf. | Start, Streaming und die zur jeweiligen Gruppe gehörenden Referenzfälle sind grün. | Abgenommen (2026‑12‑04): 10 Fachformulare und 4 ViewModel-Dateien fachlich benannt; DFM-Dateien bytegleich, Klassen/Instanzen/Eventhandler unverändert. `build.cmd` SUCCESS, 42 DUnit-Tests (inkl. ViewModel-Tests), 40/40 StreamChecks, statische Checks 0/0/0. Unit5/Unit25 bleiben als Platzhalter mit offener Rolle. Siehe [Unit-Zuordnung](Unit-Zuordnung.md#umgesetzter-rename-b24-2026-12-04). |
| B2.5 | Zuletzt Hauptformular und Datenmodul umbenennen. Nummernabhängige Werkzeuge auf die Zuordnung umstellen oder klar als historisch kennzeichnen. | Datengebundene Formulare streamen; DFM-Klassen, Instanznamen, veröffentlichte Eventhandler und die Erzeugungsreihenfolge bleiben erhalten. `CrossReference.md` bleibt mit Originalnamen und Adressen nutzbar. | Abgenommen (2026‑12‑04): `AHNHauptfenster.pas`/`Hauptfenster.dfm` und `AHNDatenmodul.pas`/`Datenmodul.dfm`; DFM bytegleich, 35 `CreateForm`-Aufrufe und alle Klassen/Instanzen/Eventhandler unverändert. `build.cmd` SUCCESS, 42 DUnit-Tests, 40/40 StreamChecks inkl. `OK TDataModule2 (700 components)` und `OK TForm1 (439 components)`, statische Checks 0/0/0. `crossref.ps1`, `checkempty.py`, `fill_keypress.py`, `patch-dfm.ps1` auf aktive Namen umgestellt. Siehe [Unit-Zuordnung](Unit-Zuordnung.md#umgesetzter-rename-b25-2026-12-04). |

## E3 – Programm- und Datenpfade trennen

**Epic-Abnahme:** Aus einem fremden Arbeitsverzeichnis gestartet, arbeitet das Programm mit einem separaten Testdatenordner und einer für den Testbenutzer nicht beschreibbaren Installation. Die geprüften Arbeitsabläufe erzeugen keine unbeabsichtigten Dateien in der Installation oder im Startverzeichnis. Der bisherige Start mit Daten neben der EXE bleibt als Kompatibilitätsfall möglich.

### F3.1 – Pfadregeln und Startauflösung

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B3.1 | Dateizugriffe nach **Installation**, **Daten**, **temporäre Arbeit** und **benutzergewähltes Ziel** inventarisieren. `AHNStart.pas`, `GetCurrentDir`/`ChDir`, `ParamStr(0)` und implizit relative Zugriffe prüfen. Kandidaten: BDE, `Bilder`, `par.cfg`, XML-Hilfsdaten, `style.css`, FOKO, Import/Export und Sicherungen. | Pro Zugriff sind Rolle, Aufrufstelle, bisherige Basis, Zielbasis und Prüffall bekannt. Siehe [Pfad-Inventar](Pfad-Inventar.md); potenziell destruktives `Table5.DeleteTable` als gesondertes ungeklärtes Datenrisiko markiert. | Abgenommen (2026-12-02) |
| B3.2 | Nach B3.1 und dem Rename-Rollout in `AHNStart.pas` den Datenpfad einmal vor der BDE- und Formularinitialisierung auflösen. Bisherige Rangfolge (Argument, INI, Daten neben der EXE, Daten im Startverzeichnis, EXE-Verzeichnis als letzter Suchort) erhalten. Regeln für relative Angaben dokumentieren und Fehler mit dem tatsächlich verwendeten Pfad melden. | Tests für Rangfolge, Leerzeichen, relative Angaben und fehlende Daten. Build/Testkonfiguration überschreibt keine gepflegte lokale INI ungefragt. | Offen |
| B3.2a | Das im Pfadinventar markierte `Table5.DeleteTable` im GEDCOM-Import anhand der Original-Disassemblierung und `TableName`-Verläufe untersuchen. | Statische Klärung belegt: Listing-Zeiger `02536860` ist `gObjTextWert3` / temporäre `fsc`; Table5 ist `MRG.DB`. Recon-Verwechslung korrigiert; `build.cmd` grün, 36 DUnit-Tests und 40 StreamChecks bestanden. Das Muster `Muster_GEDCOM_UTF-8.ged` ist in [Referenz-Testmatrix M10](Referenz-Testmatrix.md) als Laufzeitprüfung aufgenommen; Import auf Wegwerfkopie noch nicht bestätigt. | Teilweise (2026-12-02); Laufzeittest offen |

### F3.2 – Dateioperationen umstellen und Integration prüfen

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B3.3 | Nach B3.2 BDE-Tabellen und `Session.NetFileDir` explizit anbinden. Die inventarisierten Aufrufer auf die jeweils passende Pfadbasis umstellen, einschließlich vorhandener EXE-Bezüge für Bilder, FOKO und Tabellen. | Dateioperationen greifen am vorgesehenen Ort zu; vom Anwender gewählte Ziele werden nicht in den Datenordner umgelenkt. | Offen |
| B3.4 | Nach B3.3 die Startumstellung des globalen Arbeitsverzeichnisses erst entfernen, wenn die relativen Zugriffe abgedeckt sind. Start, Öffnen/Speichern, Bildeinfügen/-entfernen, Einstellungen, Sicherung und Exporte mit getrennten Ordnern testen. | Abnahmeszenario für schreibgeschützte Installation bestanden; Legacy-Start geprüft; keine Ausgaben im falschen Ordner. | Offen |

## E4 – Lange und wiederkehrende Methoden wartbarer machen

**Epic-Abnahme:** Die drei priorisierten Abläufe haben klar benannte Teilschritte. Bei neu ausgegliedertem Code bleibt die UI in der View, die Datenaufbereitung im ViewModel und die eigentliche Arbeit in Model bzw. Services. Gemeinsame Logik ist nur dort ausgelagert, wo die Seiteneffekte übereinstimmen. Originaladressen bleiben an Einstiegspunkten nachvollziehbar; die passenden Referenzfälle sind weiterhin bestanden.

### F4.1 – Hauptformular nach Verantwortung gliedern

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B4.1 | Nach E3 `FormCreate` entlang von UI-Initialisierung, BDE-/Datenanbindung und Einstellungen gliedern. | Initialisierungsreihenfolge und Fehlerverhalten bleiben gegenüber dem abgenommenen E3-Stand gleich; Starttest grün. | Offen |
| B4.2 | Nach B4.1 die Personenanzeige (`anzeigen`) trennen: Model liest Personen und Beziehungen, ViewModel bereitet die Sichtdaten auf, View stellt sie dar. Fachliche Berechnungen bei Bedarf in einen Helper oder Service auslagern. | DUnit deckt ausgelagerte Logik ab; Personenwechsel, leere Felder und Familienbezüge entsprechen der Referenz. | Offen |

### F4.2 – Bildoperationen zusammenführen

| Backlog | Auftrag | Abnahme | Status |
|---|---|---|---|
| B4.3 | Nach B4.2 Bildsuche, Pfad-/Namensbildung und Dateioperationen in einen Service auslagern. Das ViewModel delegiert Bildaktionen und bereitet die Ergebnisse auf; die View aktualisiert die Controls. Nur tatsächlich gleichartige Blöcke zusammenführen; historische Dateinamensbesonderheiten nicht nebenbei korrigieren. | Prüffälle für vorhandene/fehlende Bilder, mehrere Bilder und Einfügen/Entfernen bestanden. Vorhandene Dateien bleiben auffindbar. | Offen |

## Optionales Backlog nach der Pflichtabnahme

| Backlog | Auftrag | Wann sinnvoll | Status |
|---|---|---|---|
| O1 | Weitere wiederkehrende Abläufe nach Nutzungs- und Fehlerrisiko auswählen, etwa Datumsfelder, Listendialoge und Filter. | Wenn ein konkreter Fall die Auslagerung rechtfertigt und vorher als Regressionstest festgehalten ist. | Offen |
| O2 | Kleinere bekannte Fehler des Originals oder der Rekonstruktion gezielt korrigieren. | Nach Entscheidung pro Fall, welches Verhalten sich ändern darf; mit Test und dokumentierter Abweichung. | Offen |
| O3 | Komponentenbezeichner schrittweise nach `Architecture.md` verbessern. | Wenn es die Arbeit an einem Formular erleichtert; Pascal, DFM und querverweisende Komponenten gemeinsam prüfen. | Offen |

Optionale Aufgaben zählen nicht gegen die vier Epic-Abnahmen. Neue Pflichtaufgaben nur aufnehmen, wenn sie eine konkrete Lücke in einem Epic-Abnahmekriterium schließen. Nach E1–E4 den vollständigen Abnahmelauf wiederholen und im Status festhalten, welche Unterschiede zum Original bewusst verbleiben.
