# Referenz-Testmatrix für AHNENWIN 5.1

Diese Matrix bildet die Verhaltensreferenz für die Wartungsarbeiten. Sie trennt automatisierte Quellcode-/Ressourcentests von manuellen Funktionsprüfungen und vom direkten Vergleich mit dem Original. Ein grüner Build oder eine erfolgreiche DFM-Streamprüfung belegt **nicht** die funktionale Gleichheit der Anwendung.

## Testaufbau und sichere Durchführung

1. Compiler und BDE: Delphi 9 / RAD Studio 3.0 und BDE 5.2, entsprechend der Projektvoraussetzungen.
2. Für Funktionstests eine **frische Kopie** des vollständigen Testdatenbestands verwenden. Die Kopie enthält alle benötigten Paradox-Tabellen und Hilfsdateien, nicht nur `AWD.DB`. Der dokumentierte lokale Datenbestand enthält derzeit 178 Dateien (ca. 30,4 MB); seine Aktualität/Herkunft ist nicht als offizielle Fixture bestätigt. Vor jedem schreibenden Fall einen neuen Snapshot erstellen oder den Bestand danach verwerfen.
3. Original und Rekonstruktion jeweils auf **eigenen Datenkopien** ausführen. Nie beide Programme gleichzeitig auf dieselben Paradox-Dateien zugreifen lassen.
4. Nicht mit produktiven Ahnendaten testen. Für den geplanten Pfadtest eine beschreibbare Datenkopie und einen getrennten Installationsordner verwenden; die Schreibschutzprüfung erst ausführen, wenn der Testaufbau kontrolliert ist.
5. Ergebnisse mit Datum, Programmversion/EXE, Daten-Snapshot, Startargument/INI, Arbeitsverzeichnis, Schrittfolge und Beobachtung festhalten. Bei sichtbarer Abweichung Screenshot und möglichst erzeugte Datei sichern. Nichtdeterministische Werte wie Fensterposition oder Laufzeit getrennt von fachlichen Abweichungen notieren.

## Automatisierte Referenzprüfungen

| ID | Prüffall und Schritte | Erwartung / Aussagekraft | Status und Nachweis |
|---|---|---|---|
| A1 | Im Projektordner `build.cmd` ausführen. | Alle Projektquellen werden mit Delphi 9 neu gebaut; der Lauf endet mit `[build] SUCCESS`. Das belegt Kompilierbarkeit, nicht Laufzeitgleichheit. | **Bestanden 2026-12-03.** Vollständiger Build erfolgreich, auch nach der `par.cfg`-Korrektur; vorhandene Compilerwarnungen bleiben separat zu bewerten. |
| A2 | `tests.cmd` ausführen. Das Skript muss Testunits und `AHNTests.dpr` bei jedem Aufruf frisch mit `dcc32 -B` kompilieren und erst danach die Test-EXE starten. | Alle registrierten DUnit-Tests laufen aus dem aktuellen Quellstand; kein Bestehen durch veraltete `AHNTests.exe`. | **Bestanden 2026-12-03: 42 Tests, 0 Fehler.** |
| A3 | `tools\streamcheck.cmd` ausführen. | DataModule und alle Formularressourcen können gestreamt werden. Belegt Ressourcen-/Komponentenstruktur, nicht die Funktion aller Events. | **Bestanden 2026-12-03: 40 Prüfungen, 0 Fehler.** DataModule: 700 Komponenten / 39 Datasets. |
| A4 | `tools\formtest.cmd "<isoliertes Datenverzeichnis>"` ausführen. Optionales Datenverzeichnis wird an den Wrapper übergeben; der Lauf kompiliert `FormTest.dpr` frisch. | Startsequenz des DataModules und Hauptformulars; Caption, Komponentenanzahl und Tabellenstatus protokollieren. | **Build- und Smoke-Test bestanden 2026-12-03.** Die vollständige Wegwerfkopie mit 8 Personen funktioniert auch im 187-Zeichen-Datenpfad: `FormTest` erreicht `nach Create`, 439 Komponenten, `AWD.DB` aktiv. Die produktive EXE läuft bis zum Hauptfenster `AHNENWIN 5.1`. `AHNENWIN51.dpr` und `StartTest` streamen DataModule2 vor Form1. Ursache des wiederholten Stream-Lesefehlers war zusätzlich `par.cfg` mit 0 Bytes; `FormCreate` forderte trotzdem 33 Bytes an. Die korrigierte Logik liest nur vollständige 33-Byte-Datensätze und behält bei leerer/kurzer Datei die DFM-Caption. Tests wurden nur mit Wegwerfkopien ausgeführt; Datenbanktabellen blieben hash-identisch. |

Reproduzierbarer isolierter Smoke-Test in `cmd` (Delphi-Pfad ggf. anpassen; die Datenkopie vor dem Test frisch erzeugen). Bequemer Wrapper-Aufruf: `tools\formtest.cmd "<isoliertes Datenverzeichnis>"`.

```cmd
set ROOT=C:\Projekte\Delphi\Projekte\Genealogie\Source\Delphi_Ahnenwin
set TOOL=%ROOT%\tools
set OUT=%TOOL%\build
set DATA=C:\Users\Mir\AppData\Local\Temp\mammouth\ahnwin-reference-20261202
set DCC=C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE
set LIB=C:\copy\delphi\RAD Studio\3.0\lib
cd /d %TOOL%
%DCC% -B -Q -TWD -N0"%OUT%" -E"%OUT%" -U"%ROOT%\Units;%ROOT%\Forms;%ROOT%\Compat\QuickReport;%ROOT%\Compat\WPPDF;%OUT%;%LIB%" FormTest.dpr
cd /d %DATA%
"%OUT%\FormTest.exe"
```
| A5 | `Tests/TestHelpers.pas` und `Tests/TestViewModel.pas` ausführen (im vollständigen Lauf A2 enthalten). | Isolierte Helper-/ViewModel-Fälle, darunter Datumsnormalisierung, Zahlenformatierung, Altersberechnung und vorhandene ViewModel-Logik. Kein vollständiger Datenbank-/UI-Workflow. | **Bestandteil der 42 bestandenen Tests am 2026-12-02.** Sechs zusätzliche GEDCOM-Datums-/Kalenderpositionstests; vollständige Ausgabe mit `tests.cmd`. |
| A6 | Nach Codeänderungen `py -3 tools/checkimpl.py Delphi_Ahnenwin` und `py -3 tools/checkevents.py Delphi_Ahnenwin` ausführen. | Quelltext-/DFM-Konsistenz-Hilfen. Statische Parser ersetzen den Delphi-Build nicht. | **Bestanden 2026-12-03:** `checkimpl.py` 0 Abweichungen; `checkevents.py` 0 auffällige Bindungen. |

## Manuelle Funktions- und Vergleichstests

Für jeden Funktionsfall dieselben Ausgangsdaten getrennt in Original und Rekonstruktion verwenden. Wo keine bestätigte Originalbeobachtung vorliegt, ist die Erwartung ein zu prüfender Vorschlag und kein bereits nachgewiesenes Soll. Ergebnis je Programm als **Original geprüft**, **Rekonstruktion geprüft**, **Abweichung**, oder **nicht ausgeführt** protokollieren.

| ID | Szenario / Schritte | Erwartete Vergleichspunkte | Status |
|---|---|---|---|
| M1 | Programmstart aus dem Datenordner und anschließend aus einem anderen Arbeitsverzeichnis; Splash, Hauptfenster und Hauptregisterkarten öffnen. | Erfolgreicher Start, Caption, Sichtbarkeit und Reihenfolge der Hauptfenster/-controls. Ordner und Datenbestand protokollieren. | **Historisch berichtet:** `README.md` nannte identische Fensterbäume mit 121 Controls, aber ohne Datum und Vergleichsartefakt. Frisch erneut vergleichen. **Binär-Zuordnung geklärt (2026-12-02):** Original = `ProgramData\AHNENWIN Test\AHNWIN51__.exe` (3.001.856 B, SHA-256 `817C1B1B…`); `AHNWIN51.exe` (25C7F5E5…) ist eine Kopie des Rekonstruktions-/Build-Stands aus dem Datenordner-Snapshot, die bisherige „Original-EXE im Standarddatenordner“-Aussage damit **falsch**. `AHNWIN51_Rekonstruktion.exe` (1.942.016 B) und `AHNWIN51_.exe` (2.935.808 B) sind frühere Rekonstruktionsstände derselben PE-Familie (Linker 2.25, fixe TimeDateStamp 0x2A425E19). Der eigentliche Funktions-Originalvergleich M1–M9 bleibt offen. |
| M2 | Vorhandene Person über Liste/Suche öffnen, nächste/vorherige Person wählen und zurück zur Liste navigieren. | Richtiger Datensatz und konsistente Anzeige von Name, Orten, Datum, Eltern, Partnern und Kindern; leere Felder bleiben leer. Keine unbeabsichtigte Änderung der Personendaten beim bloßen Anzeigen. | **Nicht ausgeführt / Originalvergleich offen.** |
| M3 | In der isolierten Testkopie einen neuen Personendatensatz mit wenigen Pflicht-/Testfeldern anlegen, speichern, schließen und erneut öffnen. Anschließend den Testdatensatz nur in der Wegwerfkopie löschen. | Pflichtfeld-/Fehlermeldungen, Nummernvergabe, Speichern und erneutes Laden vergleichen. Datenbankdateien vor/nachher vergleichen, soweit BDE-Dateien dies zuverlässig zulassen. | **Nicht ausgeführt / schreibender Fall.** Neue Snapshot-Kopie nötig. |
| M4 | In separater Wegwerfkopie eine Eltern-, Partner-/Ehe- und Kindbeziehung anzeigen bzw. anlegen, speichern und erneut öffnen. | Zuordnung der Personen, Gegenbeziehungen, Reihenfolge und Anzeige in beiden Programmen vergleichen. Keine Abweichung allein aufgrund geänderter interner Satznummern annehmen. | **Nicht ausgeführt / schreibender Fall.** Neue Snapshot-Kopie nötig. |
| M5 | Für eine Person mit vorhandenen Bildern Bildanzeige und Bildwechsel prüfen; in einer weiteren Wegwerfkopie ein Bild einfügen und wieder entfernen. | Bildauswahl, Skalierung/Seitenverhältnis, Dateiname, Daten- oder Installationspfad und Wirkung des Entfernens vergleichen. Vorhandene Bilddateien sichern. | **Nicht ausgeführt.** `docs/Recon-Notizen.md` protokolliert frühere Skalierungs- und Pfadkorrekturen; das ersetzt keinen erneuten Vergleich. |
| M6 | Einstellungen/Konfiguration öffnen, eine harmlose Einstellung ändern, Programm regulär schließen und erneut starten. | Lese-/Schreibort von `par.cfg`, Persistenz des Werts und Verhalten bei fehlender bzw. kürzerer Konfigurationsdatei prüfen. Nur mit wiederherstellbarer Kopie. | **Nicht ausgeführt.** Pfadtrennung ist E3 und bleibt bis dahin ausdrücklich offen. |
| M7 | Familienblatt als HTML erzeugen und im Browser öffnen; eine repräsentative Person mit Eltern, Ehe und Kindern verwenden. | Inhalt, Text, Reihenfolge der Familienbeziehungen, Quellen und Bilder sowie referenzierte CSS-/Bildpfade vergleichen. Generierte Datei je Lauf sichern. | **Nicht ausgeführt / Originalvergleich offen.** Vorhandene Beispiel-HTMLs bzw. Screenshots aus `ProgramData` sind historische Artefakte, kein frisch protokollierter Abnahmelauf. |
| M8 | Einen repräsentativen Bericht/Druckpfad öffnen und ausführen, falls dies mit der installierten Kompatibilitätsschicht möglich ist. | Erwartete Abweichung beachten: QuickReport-/WPPDF-Kompatibilitätsschichten rendern und drucken nicht wie die Originalbibliotheken; Text-/HTML-Export ist der unterstützte Vergleichspfad. | **Bekannte Einschränkung, kein Gleichheitsnachweis.** QuickReport/WPPDF nicht implementiert; Unterschiede dokumentieren und nicht als bestandenen Drucktest zählen. |
| M9 | Start mit Daten neben der EXE, Start mit Datenordner aus der INI bzw. als Argument sowie Start bei fehlender `AWD.DB`. | Tatsächlich gewählter Datenpfad, BDE-Netzdatei und aussagekräftige Fehlermeldung mit gesuchtem Pfad prüfen. | **Teilweise ausgeführt 2026-12-03.** Produktive EXE lief auf einer vollständigen Wegwerfkopie mit 187 Zeichen Pfad bis zum Hauptfenster; der relative BDE-Alias verhindert den früheren `AWD.DB`-Pfadfehler. Fehlender-DB-Fall und Originalvergleich offen. |
| M10 | Das dokumentierte, frei erfundene Muster `C:\Projekte\Delphi\Data\GenData\Muster_GEDCOM_UTF-8.ged` über `Form1.GedcomDateieinlesen1Click → Form3.gedein_5` in einer **frischen Wegwerfkopie** importieren. Im Öffnen-Dialog exakt die Musterdatei auswählen. Bei Rückfrage zu vorhandenen Datensätzen **Nein/Behalten** wählen, damit kein `EmptyTable`-Zweig läuft. Vorher/nachher SHA-256 aller `MRG.*`-Dateien vergleichen; nach Programmende Existenz/Abwesenheit von `fsc.*` und geänderte Datentabellen prüfen. | Import kehrt ohne Fehler zur Hauptform zurück; `MRG.*` bleibt erhalten, Ehebeziehungen werden ergänzt und nur die temporäre `fsc`-Tabelle wird entfernt. Wegwerfkopie danach verwerfen. | **Noch nicht ausgeführt.** Musterdatei geprüft; zwei UI-Dialogversuche erreichten den Öffnen-Dialog, konnten die Datei in dieser Umgebung aber nicht zuverlässig auswählen. Import nicht bestätigt; `MRG.*` blieb in beiden frischen Kopien bitgenau unverändert. Interaktiven Lauf manuell wiederholen. |
| M11 | Im Kalender „Gregorianischer Kalender“ mindestens ein normales Jahr (z. B. 2026) anzeigen; Anfang und Ende jeder Monatsspalte sowie den 29. Februar eines Schaltjahrs prüfen. | Alle Tageszahlen erscheinen genau einmal unter dem richtigen Wochentag, innerhalb der sieben sichtbaren Grid-Zeilen. | **Rekonstruktion an Original-Screenshot angepasst; GUI-Lauf noch ausstehend.** Das Original zeigt Wochentage in den Zeilen und Wochen horizontal (Spalten), nicht 4 unabhängige Monatsblöcke. Der alte Code transponierte diese Achsen in der Rekonstruktion. `GregorianKalenderPosition` bildet jetzt die Original-Zählerfolge ab; Helper-DUnit enthält Fälle für Monatswechsel, Wochenenden und Schaltjahr. `gridleeren` leert die sichtbaren 28×7 Zellen. |

## Bereits bekannte Abweichungen und Abgrenzungen

- `docs/Recon-Notizen.md` dokumentiert die am **2026-12-01** beschlossene Abweichung, Bild-/HTML-Pfade über `gDatenPfad` statt grundsätzlich über den EXE-Ordner zu beziehen. Das ist für getrennte Datenpfade beabsichtigt und muss bei M5/M7 im E3-Zielordner geprüft werden.
- Die Panel-Caption des Kind-Einfügen-Dialogs (`KindEinfuegen.dfm`, ehemals `Form4.dfm`; Klasse/Instanz weiter `TForm4`/`Form4`) wurde laut Rekonstruktionsnotizen absichtlich gegenüber der Originalressource entfernt, um eine Textüberlagerung zu vermeiden. Bei einem Vergleich als bekannte UI-Abweichung kennzeichnen.
- Die QuickReport-/WPPDF-Kompatibilitätsschichten liefern keine Original-Druck-/Vorschaufunktion. Keine Gleichheit für Druckausgaben behaupten.
- Das Arbeitsverzeichnis wird beim Start bisher auf das Datenverzeichnis gesetzt. M9 ist deshalb zunächst eine Verhaltens- und Pfadaufnahme, keine Behauptung, dass Installation und Daten bereits unabhängig voneinander sind.
- Historische Aussagen in `README.md` über 6 Datensätze und 121 identische Controls sind nicht auf einen aktuellen frischen Lauf datiert. Bis zur Wiederholung bleiben sie als historische Angaben markiert.

## Protokollvorlage für einen Vergleich

```text
Test-ID / Datum:
Programm: Original | Rekonstruktion (EXE/Pfad/Build):
Daten-Snapshot / Kopie:
Startargument / INI / Arbeitsverzeichnis:
Schritte:
Ergebnis Original:
Ergebnis Rekonstruktion:
Abweichung und Einordnung (beabsichtigt / Fehler / unklar):
Belege (Screenshot, Log, erzeugte Datei, DB-Snapshot):
Teststatus: Original geprüft | Rekonstruktion geprüft | Abweichung | nicht ausgeführt
```
