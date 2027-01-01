# Referenz-Testmatrix für AHNENWIN 5.1

Diese Matrix bildet die Verhaltensreferenz für die Wartungsarbeiten. Jede neue oder geänderte wartbare Logik soll über DUnit-Fälle in `tests.cmd` jederzeit prüfbar sein. DUnit umfasst sowohl isolierte Unit-Tests mit Mocks als auch ausdrücklich markierte Integrationstests mit Wegwerfkopien und BDE; ein externer GUI-Klicktest ist kein Abnahme-Gate. Die Matrix trennt diese automatisierten Tests von Originalvergleich und noch offenen manuellen Beobachtungen. Ein grüner Build oder eine erfolgreiche DFM-Streamprüfung belegt **nicht** die funktionale Gleichheit der Anwendung.

## Testaufbau und sichere Durchführung

1. Compiler und BDE: Delphi 9 / RAD Studio 3.0 und BDE 5.2, entsprechend der Projektvoraussetzungen.
2. Für Funktionstests eine **frische Kopie** des vollständigen Testdatenbestands verwenden. Die Kopie enthält alle benötigten Paradox-Tabellen und Hilfsdateien, nicht nur `AWD.DB`. Der dokumentierte lokale Datenbestand enthält derzeit 178 Dateien (ca. 30,4 MB); seine Aktualität/Herkunft ist nicht als offizielle Fixture bestätigt. Vor jedem schreibenden Fall einen neuen Snapshot erstellen oder den Bestand danach verwerfen.
3. Original und Rekonstruktion jeweils auf **eigenen Datenkopien** ausführen. Nie beide Programme gleichzeitig auf dieselben Paradox-Dateien zugreifen lassen. Den Original-Kandidaten zuerst mit Hash/Provenienz erfassen und in eine isolierte Installationskopie überführen; niemals die EXE direkt aus `ProgramData` gegen vorhandene Standarddaten starten. Vorher/Nachher-Manifest von Installation, Daten und fremdem CWD sichern.
4. Nicht mit produktiven Ahnendaten testen. Für den geplanten Pfadtest eine beschreibbare Datenkopie und einen getrennten Installationsordner verwenden; die Schreibschutzprüfung erst ausführen, wenn der Testaufbau kontrolliert ist.
5. Ergebnisse mit Datum, Programmversion/EXE, Daten-Snapshot, Startargument/INI, Arbeitsverzeichnis, Schrittfolge und Beobachtung festhalten. Bei sichtbarer Abweichung Screenshot und möglichst erzeugte Datei sichern. Nichtdeterministische Werte wie Fensterposition oder Laufzeit getrennt von fachlichen Abweichungen notieren.

## Automatisierte Referenzprüfungen

**Familienaktionen im Datensatzmenü:** „Trennen“ und „Gehe zu“ listen
biologische Eltern, Partner und biologische Kinder direkt mit V/M/P/K,
Namen und Nummer; bei neutraler Elternanzeige stehen Bezugsperson 1/2.
Trennen fragt nach und entfernt bei Kindern nur den Verweis auf die aktuelle
Person; bei Partnern werden nach entsprechendem Hinweis beide Richtungen
der Paarverbindung entfernt. Adoptivbeziehungen sind nicht Teil der Menüs.
Drei fokussierte Golden-Fälle auf einer isolierten BDE-Kopie bestanden,
einschließlich Abbruch, Navigation, Trennung, Erhalt anderer Beziehungen,
Adoptivfilter, mehreren Partnern und Kindern, nativer Menüstruktur und
neutraler Elternbezeichnungen. Der Delphi-Produktbuild
bestand. Keine vollständige Suite oder physische Tastatureingabe geprüft.

**Register per Tastatur:** `Alt+1` bis `Alt+8` wählen die acht sichtbaren
Reiter; `Alt+0`, `Alt+9`, AltGr und der Ziffernblock bleiben frei. Die
Reiterhinweise nennen Kürzel und Inhalt. Drei BDE-Golden-Fälle prüfen die
VCL-Vorverarbeitung, gesperrte bzw. verborgene Ziele, Wechselereignisse,
Hinweis-Zuordnung und Entwurfserhalt. Ein separater Test auf einem privaten
Windows-Desktop prüfte sichtbare Hinweisfenster, den Suchfeld-Fokuswechsel
und den Details-Exit mit synthetischem Entwurf. Die simulierten Tastennachrichten
erzeugten nach der Korrektur kein `WM_SYSCHAR`; physische Tastatureingaben
wurden nicht getestet.

**Registerhinweise und Eingabefelder:** Der Reitertext wird erst bei
`CM_HINTSHOW` für einen getroffenen Reiter gesetzt; das PageControl behält
keinen vererbbaren Hinweistext. Der Hinweisbereich ist auf das Rechteck des
jeweiligen Reiters begrenzt. Der aktualisierte Golden-Fall prüft alle acht
Reiter, die Ablehnung im Seiteninhalt und den Erhalt eines eigenen Feld-Hints.
Delphi-Produktbuild und der fokussierte Golden-Fall auf privatem Desktop
bestanden; die 163 Fixture-Dateien blieben unverändert. Tatsächlich angezeigte
Hint-Fenster und Eingabeplatzhalter wurden bei diesem Lauf nicht geprüft.

**Eingabeplatzhalter:** `TTextHintEdit` zeichnet den Hinweistext grau, ohne
ihn in `Text` oder Suchwerte zu übernehmen. Neben den beiden Personensuch-
feldern in Auswahl erhalten jetzt auch die Namensfelder des Import/Export-
Dialogs sowie die freien Kriterienfelder und das Ortsfeld der globalen Suche
Hinweise. Die globalen Kriterien nutzen bewusst den neutralen Text
„Suchwert eingeben“, da ihr Datentyp dynamisch gewählt wird. Die gemeinsame
Komponente registriert ihre DFM-Klasse selbst; `AHNAuswahl` enthält keine
eigene Registrierung mehr. Der Frame-Test prüft Zeichnung, Ausblenden bei
Eingabe und erneutes Anzeigen nach dem Leeren. Streaming-Tests prüfen die
konfigurierten Hinweise und dass sie nicht in `Text` landen. Der aktuelle
Lauf bestand mit **410 Unit- und 98 Golden-Tests** sowie isoliertem
Delphi-Produktbuild. Die neu umgerüsteten Dialoge wurden nicht separat
visuell geprüft; datenbankgebundene Bearbeitungsfelder bleiben außerhalb des
Umfangs.

Der isolierte Delphi-Produktbuild und alle 45 Streaming-Prüfungen bestanden.
Auf dem privaten Desktop meldeten die vollständigen Suiten sieben Fehler bei
408 Unit- und sechs bei 96 Golden-Fällen; dieselben Fälle schlugen dort mit
dem vorherigen Build ebenfalls fehl. Betroffen waren Vorschau-/PDF-Prüfungen.
Vor der letzten Kürzelkorrektur bestanden beide vollständigen Suiten auf dem
normalen Desktop. Die drei neuen Golden-Fälle bestanden auch nach der
Korrektur auf dem privaten Desktop.

**QuickReport-Archivgrenze:** Ein isolierter Delphi-9-Produktbuild und die
aktive DUnit-Suite ohne Archiv- oder QuickReport-Suchpfad bestanden (404
Tests). Die vier Diagnoseprogramme und StreamCheck kompilierten ebenfalls.
StreamCheck meldete zunächst einen veralteten Erwartungswert für
`TBearbeitenFrame`: Zusätzlich zu 73 DFM-Komponenten erzeugt der Konstruktor
einen Schließen-Knopf. Nach Korrektur der Erwartung und Prüfung dieses Knopfs
bestanden alle 45 StreamChecks. Kein neuer Golden-Lauf oder physischer
Drucktest.

**Grafik und Seitenausrichtung:** Die Druck- und PDF-Schaltflächen der
Verwandtschaftsgrafik sowie der Druckknopf der Familiengrafik öffnen die
gemeinsame Vorschau. Hoch-/Querformat ist unter Optionen wählbar. Grafiken
werden proportional auf eine A4- oder A3-Seite eingepasst; eine Aufteilung
großer Bäume auf mehrere Seiten ist nicht implementiert. Die Vorschau behält
eine Metafile-Kopie, das PDF übernimmt deren Vektoren und eingebettete Bilder.
Automatisiert geprüft sind die vier Verwandtschaftsgrafikmodi, die
Familiengrafik, PDF-Texte, ein synthetisches Bitmap, A3/Hochformat und
Zustandsrücksetzung. Große Bäume, Fotos aus tatsächlichen Personendaten,
physischer Druck und visueller Originalvergleich bleiben offen.

**FOKO und gemeinsame Druckvorschau:** Der Druckknopf im FOKO-Editor öffnet
die gemeinsame Vorschau modal. Die neun Spalten werden aus einem Snapshot
des geöffneten Datasets gezeichnet; auch eine leere Liste erhält eine Seite.
Ein laufender Edit-/Insert-Zustand wird nicht implizit gespeichert oder
verworfen. Text-/HTML-Export wird für FOKO nicht angeboten. Die Vorschauklasse
und ihre globale Instanz heißen jetzt `TDruckvorschauForm` und
`DruckvorschauForm`; ihre Zeichenfläche ist ein normales `TPanel` statt
`TQRPreview`. Der damalige Stand verwendete für weitere Berichte noch
QuickReport; den aktuellen Stand beschreibt der Abschnitt zur Produktablösung.

A4/A3 und Ausrichtung werden am ausgewählten Drucker gesetzt und dessen
vorherige Einstellungen anschließend wiederhergestellt. Eine abweichende oder
nicht messbare physische Papiergröße führt vor dem Drucken zu einem Fehler.
Die PDF-Seitengröße wird von 96-dpi-Layoutpixeln in PDF-Punkte umgerechnet.
Der isolierte Delphi-9-Produktbuild und **55 fokussierte DUnit-Fälle**
(Tabellenvorschau, Listen, Familienblatt und PDF) bestanden. Die Golden-Suite
bestand mit **69 Fällen** auf einer BDE-Wegwerfkopie; die 163 Dateien der
Quellfixture blieben gemäß Inventar und SHA-256 unverändert. Für BDE mussten
Programm, Fixture und TEMP unter einem sehr kurzen Pfad direkt unter `C:\`
liegen; der längere Temp-Pfad hatte zuvor Paradox-Dateinamenfehler verursacht.
Der zusätzliche DFM-Streamcheck lädt `TDruckvorschauForm` erfolgreich;
insgesamt meldet er jedoch bei 49 Prüfungen einen davon unabhängigen Fehler:
`TBearbeitenFrame` hat 74 statt der im Test erwarteten 73 Komponenten.

Eine synthetisch ergänzte Kopie der leeren FOKO-DBF/MDX lieferte zwei Zeilen
und erhielt die Cursorposition; die Quellfixture blieb unverändert. Die vier
A4-/A3-Hoch-/Querformat-Kombinationen und die Rücksetzung wurden mit
Microsoft Print to PDF geprüft. Ein separater GDI-Druck derselben FOKO-Seiten
lieferte für A4 und A3 jeweils zwei Seiten mit allen 100 synthetischen Namen;
die PDF-Seitengrößen und der Text wurden unabhängig geprüft. Diese Druckprobe
umging den modalen Druckdialog. Ein physischer Drucker, Treiberfehler,
vollständige Testsuite und visuelle Originalparität wurden nicht geprüft.

**Namens- und Ortsregister:** Beide Register öffnen ihre gruppierten Daten
zweispaltig in der gemeinsamen modalen Listenvorschau statt im bisherigen
QuickReport-Platzhalter. Der Trenner der erzeugten Registereinträge ist
`#15`; zuvor wurde fälschlich nach `#1` gesucht. Während des Registers ist
der Listenmodus getrennt, sodass sein Schließen keine erneute Registerabfrage
auslöst. Die Golden-Suite bestand mit **70 Fällen** auf einer BDE-Wegwerfkopie.
Ein neuer Test prüft beide echten Registermethoden, Zusammenfassung,
zweispaltige Vorschau und Wiederherstellung des vorherigen Modus. Die 163
Dateien der Ausgangsfixture und ihrer bereitgestellten Kopie waren danach
hashgleich. Produktbuild bestanden; physischer Druck und Originalvergleich
der Register nicht geprüft.

**OFB:** Beide vorhandenen OFB-Erzeugungsmethoden bereiten ihre Ausgabe
für die gemeinsame Listenvorschau auf; der reguläre Menüaufruf verwendet
`ofb2`, ein direkter Aufrufer von `ofb3` ist derzeit nicht bekannt. Nummer
und Text werden in Tabellenreihenfolge übernommen; bei leeren Daten erscheint
ein Hinweis. Der bestehende TXT-/HTML-Export verwendet weiterhin die
OFB-Arbeitstabelle. Eine bereits sichtbare Vorschau wird vor Beginn der
OFB-Erzeugung abgewiesen. Isolierter Produktbuild und 32 Listenvorschau-Tests
bestanden. Die Tests prüfen Snapshot, Cursorposition, lange Ausgabe, mehrere
Seiten, A3, PDF sowie leere Daten und einen offenen Editierzustand.

Der Golden-Test `TestOFBDruckmenueOeffnetGemeinsameVorschau` durchlaeuft jetzt
den tatsaechlichen Menuehandler, den OFB-Parametervorgang, die
Ueberschriftenabfrage und die gemeinsame Vorschau auf der BDE-Wegwerfkopie.
Er prueft eine ausgewaehlte Person, den Vorschautext, den Abbruchpfad und das
unveraenderte Dateimanifest. Dabei wurde die invertierte Ergebnispruefung des
Menuehandlers korrigiert: Der Druckknopf liefert `butt1`, Abbrechen liefert
`butt8`. Die Exportdialoge, physischer Druck und visueller Originalvergleich
bleiben ungeprueft. Ein isolierter Abzug des Git-Index bestand den
Produktbuild sowie 408 Unit- und 97 Golden-Tests, darunter den neuen OFB-Test.
Im vollstaendigen Arbeitsstand bestanden 409 Unit- und 98 Golden-Tests.
Die Frame-Geometriepruefung
erwartet entsprechend der Benutzervorgabe 520 Pixel fuer Bearbeiten und Ehe;
die getesteten Frame-Fenster besassen keinen vertikalen Scrollbalkenstil.
Ein visueller Vergleich der Tabs wurde dabei nicht durchgefuehrt.

Die nicht mehr verwendeten QuickReport-Formulare 5 und 25 werden im
regulären Produkt nicht mehr erzeugt oder eingebunden. Ihre Quellen und
Diagnoseprogramme bleiben erhalten; die Ortslisten verwenden unmittelbar
ihren bestehenden Vorschaugenerator. Produktbuild und 70 Golden-Tests
bestanden ohne diese Formulare; Quellfixture und bereitgestellte Kopie
blieben anhand von 163 SHA-256-Hashes unverändert.

**Familienblatt:** Der Parameterdialog sammelt die erzeugten Textzeilen
jetzt selbst; die Druckkomposition übergibt Text, Schrift und gegebenenfalls
Personenbild unmittelbar an die gemeinsame Vorschau. Das zentrale
QuickReport-Memo wird dafür nicht mehr als Zwischenablage verwendet. Der
Schriftname wird aus der Vorschau übernommen, die Ausgangsgröße weiterhin
aus dem Kommentar. 44 Vorschau-/Familienblatt-Tests und 72 BDE-Golden-Tests
bestanden.
Ein neuer Golden-Test startet den echten Menüweg mit synthetischer Person,
prüft die Vorschau und den Namen im PDF und stellt sicher, dass das alte
Berichtsmemo unangetastet bleibt. Ein physischer Druck und visueller
Originalvergleich wurden nicht durchgeführt.

**Mehrfacheinträge und Ahnenlisten:** Der zuvor nur vorbereitete
Mehrfacheinträge-Bericht öffnet nun die gemeinsame Vorschau mit einem
Snapshot der Treffer. Der TXT-Kopf benennt die tatsächlich gewählten
Vergleichskriterien. Ein Golden-Test bestätigt den echten Menü- und
Parameterdialogweg mit zwei synthetischen Personen und prüft beide Treffer
sowie das PDF. Für Spitzen-/Basisahnen und geschachtelte Nachfahren sind
die nicht mehr benötigten Zugriffe auf den zentralen QuickReport-Bericht
entfallen. 18 zugehörige Diensttests und 72 Golden-Tests bestanden.
Der TXT-Speicherdialog und physischer Druck wurden dabei nicht geprüft.

**Quellenliste:** Der echte Menüweg öffnet die gemeinsame Listenvorschau
mit einem Snapshot der Quellentitel statt den zentralen QuickReport
vorzubereiten. Eine bereits sichtbare Vorschau wird vor der Erzeugung
abgewiesen; ohne Quellen bleibt die bisherige Meldung erhalten. Der
gemeinsame Snapshot-Helfer wird auch für Mehrfacheinträge verwendet und
erhält Cursorposition und laufende Bearbeitungen.
Ein Golden-Test ergänzt eine synthetische Quelle in einer BDE-Wegwerfkopie
und prüft Vorschau, PDF und TXT-Ausgabe; der Speicherdialog ist dabei
ersetzt, nicht interaktiv geprüft. Isolierter Produktbuild, 45 Vorschau-/
Familienblatt-Tests, 20 Diensttests und 73 Golden-Tests bestanden. Die
163 Dateien der Quellfixture und ihrer bereitgestellten Kopie waren vor
und nach dem Test hashgleich. Ein physischer Druck und visueller
Originalvergleich wurden nicht durchgeführt.

**QuickReport-Produktablösung:** Orts-, Namens-, Nachfahren- und Stammlisten
bereiten die gemeinsame Vorschau ohne den zentralen QuickReport-Host vor.
Die Ortsliste verwendet auf A4 zwei, die Namensliste drei Spalten; auf A3
passt der jeweilige Generator die Spaltenzahl an. Die Stammliste verwendet
für TXT den angezeigten Snapshot. Bei ihrer Prüfung wurden fehlerhafte
Datensatzschreibvorgänge und ein nicht existierender Index korrigiert;
außerdem werden Kindgenerationen erfasst und Listen-/Filterzustände
wiederhergestellt.

Das Produkt erzeugt `TForm15` nicht mehr und baut ohne QuickReport-Suchpfad.
Die Golden-Suite startet ebenfalls ohne diesen Host und ohne QuickReport-
Suchpfad: 73 Tests bestanden, darunter eine synthetische Stammliste über
drei Generationen mit PDF, TXT und Jahresfilter. Die isolierte vollständige
Unit-Suite bestand mit 416 Tests. Historische QuickReport-Quellen und
Kompatibilitätskomponenten bleiben für bestehende Referenz-/Diagnosetests
erhalten; sie gehören nicht mehr zum Produkt. Ein physischer Druck und
ein visueller oder vollständiger fachlicher Originalvergleich der
Stammliste wurden nicht durchgeführt.

**Ergebnisraster und Personensprung:** Plausibilitäts-, Verwandtschafts-
und Suchlisten speichern die Personennummer getrennt vom Zelltext in
`grdListe.Objects`; beim Neuaufbau werden alte Sprungdaten verworfen.
Zeilen ohne Ziel navigieren nicht. Der Schließknopf gehört zum Raster und
wird mit ihm ein- und ausgeblendet. Der Golden-Test prüft die tatsächliche
Plausibilitätsprüfung, Kopfzeile und Schließen sowie Cousinen-, Cousin-,
Namens-, Berufs- und Hofnamenlisten mit veränderten Anzeigetexten.
Ein Frame-Test prüft zusätzlich Einzelpersonen. Globale Suche, Partnersuche
und unverknüpfte Beziehungen sind hier nicht end-to-end geprüft.
Der Schließknopf wird über Windows-Mausnachrichten an das Raster getestet,
auch nach Größenänderung; Escape und erneutes Einblenden bleiben erhalten.
Der frühere untergeordnete `TButton` schlug mit `BM_CLICK` fehl, weil
`TCustomGrid.WMCommand` die Buttonbenachrichtigung nicht weiterreicht.
Der neue `TSpeedButton` verwendet den Mauspfad des Rasters. Ein physischer
Mausklick wurde nicht getestet.

**Abnahmeprinzip:** Jede neue oder geänderte Wartungslogik braucht einen benannten DUnit-Test, der über `tests.cmd` jederzeit frisch kompiliert und ausgeführt wird. Dialoge werden durch strikte Mocks mit expliziten Antworten und Aufrufprotokoll kontrolliert. Wo echter BDE-Zugriff für Paritätsnachweise erforderlich ist, wird ein als Integrationstest markierter DUnit-Fall zusätzlich registriert; er kopiert eine unveränderliche Fixture in einen neuen Temp-Datenbestand, arbeitet ausschließlich dort und vergleicht Datei-Hashes/Goldens. Manuelle GUI- oder Tastensimulation darf unterstützende Diagnose sein, aber nicht das alleinige Gate. Fehlende Fixture/Voraussetzung wird als Fehler oder ausdrücklich begründeter Skip gemeldet und niemals als bestanden gezählt.

**A3, aktueller Aufruf:** `tools\streamcheck.cmd "<leeres isoliertes Testverzeichnis>"`.
Das Verzeichnis muss bereits existieren und leer sein; keine Mandantendaten
verwenden. Der Konsolentest streamt Formular-DFMs ohne deren produktive
`OnCreate`-/`OnDestroy`-Handler, prüft ausgewählte Bindungen und geschlossene
Datasets und ersetzt keinen Programmstart (A4). Der Wrapper und aktuelle
Quellstand wurden in einer isolierten Quellkopie mit Delphi 9 gebaut und
ausgeführt: **49 Prüfungen, 0 Fehler**. Eine absichtlich falsche
Komponentenzahl ergab Exitcode 1, ein fehlendes Verzeichnisargument Exitcode 2.
Die älteren A3-Angaben in der Tabelle sind historische Läufe.

**Familienblatt-Druckbreite:** Der gemeinsame Seitenrenderer verwendet die
gewählte Textschrift ohne die frühere Verkleinerung auf zwei Drittel und
nutzt die Seitenbreite bis zum rechten Rand. Kopf, Fuß und Hauptbild wurden
entsprechend vergrößert. Für den Umbruch werden kleine und hochskalierte
Schriftmetriken mit einer Reserve berücksichtigt, damit lange Wörter beim
Druck nicht in das Hauptbild ragen.

Der isolierte Delphi-9-Produktbuild und 39 fokussierte DUnit-Fälle bestanden
(Familienblatt, Listenvorschau und PDF); darunter drei neue Layoutfälle für
A4/A3, Hoch-/Querformat, simulierte Druckerskalierung und lange Wörter am
Bild. Die neuen Fälle schlugen vor den jeweiligen Korrekturen fehl.
Zusätzlich zeichnete eine synthetische GDI-Probe denselben Seitenrenderer auf
**Microsoft Print to PDF** (A4, 600×600 dpi): Das zweitseitige PDF enthält
alle 48 Testzeilen und zwei 200-Zeichen-Wörter; Text und Bild überlappen
nicht, die Kopf- und Fußlinien erreichen mit je etwa 6,4 % Rand die nutzbare
Breite. PDF-Inhalt und Bildgrenzen wurden unabhängig ausgewertet.
Die Probe umging den modalen Druckdialog; weder ein physischer Drucker noch
beliebige Schriften und Druckertreiber wurden geprüft. Vollsuite und
Golden-Tests wurden für diese Layoutänderung nicht erneut ausgeführt.

**Familienblatt-Druckvorschau, Zwischenstand:** Die Delphi-Vorschau zerlegt
Memo-Zeilenumbrüche, wiederholt fehlende Ereignisse nicht und zeichnet das
Hauptbild als Kopie des vor dem Parameterdialog angezeigten JPG oder BMP.
Schrift, Kopf und Inhaltsbreite waren zunächst an die vorgelegte
Originalansicht angenähert; der spätere Druckbreiten-Schritt steht oben.
Vorschau und PDF verwenden denselben Seitenrenderer. Partner- und Kinderbilder werden
noch nicht ausgegeben, damit sie nicht einer falschen Person zugeordnet werden.
Die tatsächliche modale GUI-Sequenz und mehrere echte Bildslots wurden nicht
interaktiv geprüft.

Der isolierte Delphi-9-Produktbuild und 30 fokussierte DUnit-Fälle bestanden;
darunter sind Zeilenumbrüche, Seitenwechsel, JPG/BMP, A3 und PDF mit Bild.
Die Golden-Suite bestand mit 64 Fällen
auf einer frischen BDE-Fixturekopie unter kurzem Temp-Pfad; sie prüft auch
Ereignisse und Partnerkommentare. Die verwendete M12-Fixture ist lokal
vorhanden, aber nicht Teil dieses Commits; ihr Pfad kann über
`AHN_GOLDEN_DIR` angegeben werden.
Der tatsächliche Drucker und ein vollständiger visueller Vergleich mit dem
Original wurden nicht geprüft. Die Golden-Prozesse liefen mit Timeout.

**Familienblatt-Eheblock:** Standesamtliche und kirchliche Trauung samt
Trauzeugen sowie die Zuordnung zur Partnerperson sind auf einer frischen
synthetisch ergänzten BDE-Fixture geprüft. Auch eine Hochzeit ohne
standesamtlichen Eintrag sowie Trauungen mit nur Tag oder Monat werden
ausgegeben. Eine fehlende Partnerperson führt zu einem Fehler mit deren
Nummer statt zur Übernahme des vorherigen Datensatzes. Beide zusätzlichen
Fälle schlugen vor ihrer Korrektur fehl. Der isolierte Delphi-Produktbuild
und die Golden-Suite mit 64 Fällen bestanden.

**Familienblatt-Kinder:** Auf der synthetisch ergänzten BDE-Fixture werden
Töchter und Söhne für beide Ausgangseltern berücksichtigt. Vor der Korrektur
fehlte bei männlicher Ausgangsperson eine Tochter, weil die Auswahl das
Geschlecht des Kindes statt des Ausgangselternteils verwendete.

**Golden-Runner-Fehlerpfad:** Mit `AHN_GOLDEN_FAILURE_PROBE=1` wird ein
absichtlich fehlschlagender Test zusätzlich registriert. Vor der Korrektur
meldete der Runner einen Fehlschlag, beendete sich aber nicht innerhalb von
12 Sekunden. Nach Freigabe von Testresultat, Hauptformular und Datenmodul
endete derselbe 65-Fälle-Lauf mit Exitcode 1; der normale 64-Fälle-Lauf
endete mit Exitcode 0. Beide nutzten eine frische Fixturekopie unter kurzem
Temp-Pfad und einen Watchdog. Das belegt keine allgemeine Freiheit von
BDE-Hängern. `tests.cmd` behandelt auch negative Prozess-Exitcodes als
Fehler, etwa nach einem erzwungenen Abbruch.
Jeder Golden-Lauf legt seinen Arbeitsordner exklusiv neu an, auch bei erneut
vergebener Prozess-ID. Das Datenmanifest vergleicht Dateinamen unter Windows
ohne Beachtung der Grossschreibung, Dateiinhalt weiterhin byteabhaengig.

**Vorfahrenlisten-Menü:** Die frühere Einschätzung einer leeren M12-Ausgabe
war falsch: Vertauschte Operanden der rekonstruierten Generationsvergleiche
beendeten Suche und Ausgabe vorzeitig. Außerdem wurde der gemeinsame
Namensausgabeblock bei alphabetischer Auswahl übersprungen. Die Vergleiche,
die Ermittlung der tatsächlich erreichten Generation und der alphabetische
Ausgabepfad sind korrigiert; die Vorschau enthält auch die Kekulé-Nummern.
Ungültige Parameter und eine fehlende Startperson werden gemeldet.

Der Golden-Test setzt ausschließlich auf einer temporären M12-Kopie
synthetische Elternverweise für acht Personen über vier Generationen. Er
prüft den tatsächlichen Menüpfad, Meldungen, Reihenfolge und Inhalt der
chronologischen Vorschau mit Startnummer 10, die auf zwei Generationen
begrenzte alphabetische Vorschau mit Startnummer 1, eine Person ohne Eltern
und ungültige Parameter. Vor der Korrektur blieb die Vorschau aus. Die
veränderten Tabellenfamilien werden bytegleich wiederhergestellt und das
Fixture-Manifest geprüft. **67 Golden- und 400 Unit-Tests** bestanden;
ein isolierter vollständiger `AHNWIN51.dpr`-Neubau gelang mit Delphi 9.
Der Benutzer-Mandant `Ahnenwin_Muster` wurde nicht geöffnet oder verändert;
dessen konkrete Vorfahrenzahl und ein visueller Originalvergleich sind
nicht geprüft.

**Spitzen- und Basisahnen:** Die drei Menüpunkte für alle Spitzenahnen,
Spitzenahnen des Probanden und Basisahnen öffnen die vorhandene
Listenvorschau; ein leeres Ergebnis meldet dies. Die Generationsgrenze der
gemeinsamen Probanden-Vorfahrensuche vergleicht die Zweierpotenzen wieder
in der richtigen Richtung. Bei Basisahnen werden nur numerische Geburts-
und Sterbejahre für die 50-Jahre-Regel verwendet; unbekanntes Geschlecht
erzeugt keinen fingierten Nachfahrenhinweis.

Der Golden-Test benutzt eine isolierte M12-Kopie mit acht synthetisch
verknüpften Personen über vier Generationen. Er prüft alle drei echten
Menüwege, ausgewählte Namen und Kekulé-Nummern, die Begrenzung auf zwei
Generationen, Abbruch, leeres Ergebnis, nichtnumerisches Jahr und
unbekanntes Geschlecht. Eine PDF-Datei aus der Spitzenahnenvorschau wurde
erzeugt und ihre Signatur geprüft. Fixture-Manifest und Dateifamilien
wurden nach dem Lauf wiederhergestellt. **67 Golden- und 400 Unit-Tests**
bestanden; ein isolierter vollständiger Delphi-9-Produktbuild gelang.
Kein realer Mandant, physischer Druck oder visueller Originalvergleich
wurde geprüft.

**Vorfahren-Grafik vertikal:** Vertauschte Zeichenkoordinaten, falsch
berechnete Rasterindizes und der beim Neuzeichnen verlorene vertikale
Generationsversatz wurden korrigiert. Die ausgewählte Generationsgrenze
gilt wieder für beide Vorfahren-Grafiken. Menüs und Fenstertitel heißen
nun bei Vor- und Nachfahren „Grafik horiz.“ beziehungsweise „Grafik vert.“.

Der Golden-Test verwendet acht synthetisch verknüpfte Personen in einer
M12-Wegwerfkopie. Er prüft zwei und vier vorhandene Generationen, eine
höhere Auswahlgrenze, Rasterpositionen, beide Elternverbindungen auf einem
Bitmap bei drei Skalierungen und zwei Bildabständen sowie die Menütexte.
Die horizontale Vorfahrengrafik wird auf die Generationsgrenze und ihre
Spalten geprüft. Die neuen Grenz- und Rasterprüfungen schlugen vor den
jeweiligen Korrekturen fehl. **67 Golden- und 400 Unit-Tests** bestanden;
ein isolierter Delphi-9-Produktbuild gelang. Kein realer Mandant, Druck,
PDF oder visueller Vergleich mit dem Original wurde geprüft.

**Vorfahren-Grafik vertikal, überlappende Eltern:** Die Platzkorrektur für
einen Vorfahren ohne eigene Eltern wurde durch eine umgekehrte Bedingung
übersprungen. Der Golden-Test reproduziert dies mit einem fehlenden
väterlichen und einem vorhandenen mütterlichen Zweig; vor der Korrektur
lagen die beiden Eltern in derselben Spalte. Er prüft nun alle 16
Kombinationen der vier Großelternverweise, wiederholte Zeichenaufbereitung
und die Abstände der tatsächlich gezeichneten Boxen. Die bestehenden
Verbindungs- und Skalierungsprüfungen bleiben aktiv. Die veränderten
Tabellenfamilien der Wegwerfkopie werden wiederhergestellt.
**67 Golden-Tests** bestanden; kein realer Mandant oder visueller
Originalvergleich wurde geprüft.

**Vorfahren-Grafik horizontal, fehlende Eltern:** Die horizontale Anordnung
verwendet dieselbe vollständige Gruppen- und Platzierungsberechnung wie die
vertikale Nachfahrengrafik. Die Modelle werden getrennt vorbereitet; der
Vorfahrenadapter spiegelt die Reihenfolge und richtet Personen anschließend
kompakt an ihren Eltern aus. Der Proband steht wie im Original links, seine
Eltern rechts und der Vater oberhalb der Mutter. Schilder und Text bleiben
aufrecht. Fehlt ein Elternteil, bleibt genau ein Platz frei;
fehlen beide, teilen sie sich einen Leerplatz. Unbekannte Zweige werden
nicht weiter ausgebaut. Die Rasterkopie wird beim Neuaufbau vollständig
zurückgesetzt, damit bei weniger Generationen keine alten Zeilen zurückkehren.

Der Golden-Test prüft alle 16 Kombinationen der Großelternverweise, fehlenden
Vater und fehlende Mutter einzeln, keine Eltern, vier Generationen,
wiederholte Aufbereitung und zwei Zoomstufen. Er kontrolliert Raster,
Verbindungen und leere Bitmapplätze einschließlich tieferer Teilbäume.
Die vorige Fassung reservierte für ein vollständig unbekanntes Elternpaar
zwei Plätze; der angepasste Test schlug vorher fehl. Synthetische Bitmaps
für fehlenden Vater und fehlende Mutter wurden zuvor visuell geprüft.
Ein zusätzlicher Test vergleicht ein vollständiges synthetisches Drei-
Generationen-Raster mit der gespiegelten Nachfahrengrafik und prüft erneutes
Aufbereiten und horizontales Scrollen. Eine synthetische Konstellation
entsprechend dem Originalbild prüft Ausrichtung und Verbindungen; ihr Bitmap
wurde visuell geprüft. **68 Golden- und 400 Unit-Tests** bestanden; ein isolierter
Delphi-9-Produktbuild gelang. Kein realer Mandant, Druck, PDF oder visueller
Vergleich mit dem Original wurde geprüft.

**Nachfahrenliste:** Der bisherige rekonstruierte Pfad schrieb nach `Post`
erneut in `tblAusgabeZeilen` und brach mit einem Dataset-Statusfehler ab.
Für die Listenart „Nachfahrenliste“ werden nun die Generationen über die
Vater- und Mutterverweise ermittelt und in der vorhandenen Listenvorschau
angezeigt. Elternangaben, ausgewählte Personenfelder und Beziehungen werden
ausgegeben; bei aktiviertem Ahnenschwund verweisen Wiederholungen auf den
ersten Eintrag. Der Jahresfilter und der vorherige Filterzustand werden
berücksichtigt. Die Arbeitskette unterstützt wie der bisherige Ansatz nur
Personennummern von 1 bis 999999.

Der Golden-Test reproduzierte den gemeldeten Fehler vor der Änderung. Auf
einer temporären M12-Kopie prüft er den tatsächlichen Menüweg mit
Standardauswahl, drei Generationen, Eltern, eine Ehe und eine weitere
Beziehung, ausgewählte Felder, Quellen, Trauzeugen, Ahnenschwund,
Generationsgrenze, Wiederholung, alphabetische Zusatzliste, Jahresfilter
und ungültige Eingabe. Arbeitsdateien und vollständiges Fixture-Manifest
wurden wiederhergestellt. **69 Golden- und 400 DUnit-Tests** bestanden;
ein isolierter Delphi-9-Produktbuild gelang. Die separate Listenart
„Stammliste“ verwendet weiterhin den fehlerhaften alten Pfad und ist nicht
repariert. Vollständige Originalparität, reale Mandanten, PDF und Druck
wurden für die Nachfahrenliste nicht geprüft.

**Abweichung: reine Zwischendaten:** Nach Benutzerentscheidung gehören
temporäre Tabellen, die ausschließlich Zwischenstände und keine dauerhaften
Mandantendaten enthalten, nicht zum Mandanten. Ziel ist eine Verarbeitung im
Speicher; die entsprechenden Paradox-Dateien sollen dabei geschlossen bleiben.
Diese Vorgabe ist noch nicht für alle Berichte und anderen Arbeitsabläufe
umgesetzt oder inventarisiert.

Für die Listenart „Nachfahrenliste“ werden Ausgabezeilen und das optionale
alphabetische Register jetzt in Speicherlisten erstellt. Die Vorschau kopiert
die Zeilen; Textausgabe, PDF und Druck verwenden die vorbereiteten Listen-
beziehungsweise Seiteninhalte. `OUTP`, `over` und die Nummern-Zusatztabelle
werden beim Öffnen dieser Vorschau nicht benötigt. Andere Listenarten,
insbesondere die noch fehlerhafte Stammliste, bleiben auf ihrem alten Pfad.

Auf einer Wegwerfkopie prüft der Golden-Test wiederholte Vorschauen,
alphabetische Zusatzliste, ungültige Eingabe und den echten Menüweg. Die
Öffnungsereignisse der drei genannten Tabellen werden gezählt und bleiben
bei null; die vorhandenen `OUTP`-Dateien bleiben bytegleich. Die Textzeilen
werden mit der Vorschau verglichen und ein PDF wird erzeugt. 69 Golden- und
400 DUnit-Tests bestanden; ein isolierter Delphi-9-Produktbuild gelang.
Der native Speicherdialog, der PDF-Inhalt, physischer Druck, echte Mandanten
und vollständige Originalparität wurden nicht geprüft.

**Plausibilitätsprüfung – Geschlecht:** Die rekonstruierte Prüfung hatte
Suchwert und Zeichenliste bei `Pos` vertauscht und meldete dadurch auch
gültige Einzelzeichen. Der echte Menühandler wird nun auf einer Wegwerfkopie
mit `m`, `w`, `x` und deren Großbuchstaben sowie mit ungültigem und leerem
Wert geprüft. Nur die beiden letzten werden als fehlerhaft gemeldet; ein
unabhängiger Namensfehler bleibt erkennbar. Der Test schlug vor der Korrektur
für `m` fehl. 69 Golden- und 400 DUnit-Tests bestanden. Die übrigen
Plausibilitätsregeln und echte Mandanten wurden nicht umfassend geprüft.

**Nachfahren geschachtelt:** Der rekonstruierte Menüpfad bereitete bisher
Berichtsdaten vor, zeigte aber keine Vorschau. Er erstellt die Zeilen nun im
Speicher und öffnet die Listenvorschau; `OUTP` und die anderen beiden
Vorschau-Arbeitstabellen werden dafür nicht geöffnet. Vorherige Filter und
Indexnamen der verwendeten Personencursor werden wiederhergestellt. Der
Jahresfilter verändert nicht mehr die ausgewählte Hauptperson.

Der Golden-Test ruft den echten Menühandler auf einer Wegwerfkopie auf und
prüft Startperson, Partner, eingerücktes Kind und Enkel, Jahresfilter,
Filterwiederherstellung, PDF-Erzeugung und unveränderte `OUTP`-Dateien.
69 Golden- und 400 DUnit-Tests bestanden. Die vorhandene Rekonstruktion
verarbeitet nur begrenzte Ebenen und deckt nicht nachweislich alle
Familienkonstellationen des Originals ab. PDF-Inhalt, physischer Druck,
visueller Originalvergleich und echte Mandanten wurden nicht geprüft.

**Nachfahren-Grafiken, Partnerschaften:** Kinder und ihre Teilbäume werden
nach der aufgelösten Verbindung angeordnet. Partner stehen in der vertikalen
Ansicht nebeneinander, in der horizontalen untereinander. Die Aufbereitung
nutzt denselben Raum in verschiedenen Generationen und fügt bei den
geprüften Mehrpartner-Fällen nur so viel Abstand ein, wie die Trennung der
Kinderzweige erfordert. Weitere Partnerschaftslinien verlaufen parallel
hinter dazwischenliegenden Partnerboxen; Kinderzweige beginnen am jeweiligen
Verbindungssegment. Kinder mit nur einem dargestellten Elternteil erhalten
einen eigenen Zweig; ein fehlender Partner erzeugt keine Ersatzperson.
Die frühere V-Kennung entfällt.

Der Golden-Test erweitert eine Wegwerfkopie um zwei Partnerschaften, mehrere
Kinder und Enkel, einen fehlenden Partner und einen nicht dargestellten
Elternteil. In beiden Ausrichtungen und zwei Zoomstufen prüft er Gruppierung,
freie Boxpositionen, parallele Verbindungen hinter statt durch die Boxen,
getrennte Kinderlinien sowie zwei Fälle mit und ohne nötigen Zusatzabstand.
Die parallelen Linien bleiben im kompakten Fall auch bei der maximalen
Bildschirm-Linienbreite drei unterscheidbar.
Die vorige Anordnung scheiterte zuvor an der Kompaktheitsprüfung.
Wiederholte Aufbereitung und das vollständige Dateiinventar nach
Wiederherstellung werden geprüft; synthetische Bitmaps beider Richtungen
wurden visuell betrachtet.
Isolierter Delphi-Produktbuild und **68 Golden- sowie 400 DUnit-Tests**
bestanden. Komplexe Verwandtschaftsnetze und nicht als Paar dargestellte
Eltern können weiterhin Linienkreuzungen ergeben; allgemeine
Kreuzungsfreiheit ist nicht belegt. Der konkrete Mandant des Nutzers,
PDF und Druck wurden für diese Änderung nicht geprüft.

| ID | Prüffall und Schritte | Erwartung / Aussagekraft | Status und Nachweis |
|---|---|---|---|
| A1 | Im Projektordner `build.cmd` ausführen. | Alle Projektquellen werden mit Delphi 9 neu gebaut; der Lauf endet mit `[build] SUCCESS`. Das belegt Kompilierbarkeit, nicht Laufzeitgleichheit. | **Lauf 2026-12-06 nach Galerieinteraktions-Fix: SUCCESS.** Compilerwarnungen bleiben separat zu bewerten. |
| A2 | `tests.cmd` ausführen. Das Skript muss Testunits und `AHNTests.dpr` bei jedem Aufruf frisch mit `dcc32 -B` kompilieren und erst danach die Test-EXE starten. Neue Abnahme-Gates werden in dieser Suite registriert; datenabhängige Integrationstests müssen ihre Fixture, Voraussetzungen und Wegwerfkopien kontrolliert verwalten. | Alle registrierten DUnit-Tests laufen aus dem aktuellen Quellstand; kein Bestehen durch veraltete Test-EXE. Für jeden neuen wartbaren Ablauf existiert ein benannter, wiederholbar ausführbarer Test. | **Lauf 2026-12-08: 137 Unit-Tests + 8 Golden-Integrationstests, 0 Fehler** (120 + siebzehn `TestKomponentenNamen`-Faelle: O3-Pilot `Unit14`, die vier benachbarten Listenformulare `Unit28`, `Unit36`, `Unit39`, `Unit29`, die drei Umbenennen-Dialoge `Unit34`, `Unit37`, `Unit40` sowie die sechs kleinen Dialoge `Unit4`, `Unit26`, `Unit20`, `Unit21`, `Unit38`, `Unit3`) (`TestBilderGalerie` umfasst zehn Fälle: sechs ursprüngliche Struktur-/Lebenszyklus-/Klickfälle plus Scan bis `y`, isolierter Host-Callbackvertrag, Ja/Nein-Tausch, identischer zweiter Klick und fehlender Callback; `TestGolden` bestätigt Galerie-Einbettung in `Form1`). Der echte Hostdialog/`Image1`-Datenfluss ist zusätzlich durch vier Fälle in `Tests/TestGalerieHost.pas` abgedeckt: `TForm1` und `DataModule2` werden im Golden-Rumpf aus ihren echten DFMs auf der frischen M12-Temp-Kopie erzeugt, der Dialogdienst wird injiziert; Ja/Nein/Abbrechen, Dateitausch und `Image1`-Rueckmeldung sind geprueft. `tests.cmd` kompiliert den Golden-Rumpf aus `Tests\` (die `in`-Pfade werden relativ zum Compiler-CWD aufgeloest) und startet die EXE aus `build\golden\`. **Aktualisierter Lauf 2026-12-09 nach den E1-Korrekturen beider Kalender: 141 Unit-Tests + 8 Golden-Integrationstests, 0 Fehler** (vier neue Faelle in `Tests/TestKalender.pas`: Laufzeit-Groesse und Quellaufruf fuer `ScaleBy(800, 640)` und `ScaleBy(Screen.Width, 640)`). **Aktualisierter Lauf 2026-12-10 nach dem W3-Folgeschritt (Geschwister-Frame/-ViewModel): 150 Unit-Tests + 10 Golden-Integrationstests, 0 Fehler** (acht neue Faelle in `Tests/TestGeschwister.pas`, zwei in `Tests/TestGeschwisterHost.pas`). **Letzter Lauf 2026-12-10 nach dem Text-Frame: 155 Unit-Tests + 13 Golden-Integrationstests, 0 Fehler** (fuenf neue Faelle in `Tests/TestText.pas`, drei in `Tests/TestTextHost.pas`). **Aktueller Lauf 2026-12-10 nach den Tabs 7/8: 166 Unit-Tests + 19 Golden-Integrationstests, 0 Fehler** (fuenf in `Tests/TestSuche.pas`, sechs in `Tests/TestAdresse.pas`, je drei in `Tests/TestSucheHost.pas` und `Tests/TestAdresseHost.pas`). **Letzter Lauf 2026-12-10 nach W3-Zielarchitektur Schritt 1: 168 Unit-Tests + 19 Golden-Integrationstests, 0 Fehler** (zwei neue Faelle in `Tests/TestSuche.pas` fuer die Ereigniskette, erweitertes Host-Gate in `Tests/TestSucheHost.pas`). **Aktueller Lauf 2026-12-11 nach Schritt 4 (Adresse/Titel, Ort-Exit): 176 Unit-Tests + 19 Golden-Integrationstests, 0 Fehler** (drei neue Faelle in Tests/TestAdresse.pas: Titelrohdaten->Aktion, Titelaktion im View, Ort-Exit-Kette; TestComboExitCallback wurde zu TestOrtExitMeldung umgestellt; Golden-Gate prueft die Titel- und Ort-Exit-Listen per TMethod). **Aktueller Lauf 2026-12-11 nach Schritt 5 (Text/Titel, Memo-Exit): 179 Unit-Tests + 20 Golden-Integrationstests, 0 Fehler** (vier neue/veraenderte Faelle in Tests/TestText.pas: TestMemoExitMeldung statt TestMemoExitCallback, TestTitelRohdatenWerdenZurAktion, TestTitelAktionErreichtView, TestMemoExitKette; TestTextHost.pas um TestSpeicherKetteErreichtHostHandler mit Live-Probe ergaenzt). **Aktueller Lauf 2026-12-11 nach Schritt 6 (Geschwister): 185 Unit-Tests + 23 Golden-Integrationstests, 0 Fehler** (sechs neue Faelle in `Tests/TestGeschwister.pas`, neues `Tests/TestGeschwisterHost.pas` mit fünf Faellen: DFM-Einbau mit Live-Geometrie-Replay, Titelkette, Kette-Abonnements, Zeilenhoehen-Probe); Build SUCCESS; StreamCheck 45/45; checkimpl 0; checkevents nur `UpDown1Click`. **Aktueller Lauf 2026-12-12 nach Schritt 7 (Bildergalerie): 191 Unit-Tests + 23 Golden-Integrationstests, 0 Fehler** (sechs neue Faelle in `Tests/TestBilderGalerieVM.pas`; `Tests/TestBilderGalerie.pas` mit 11 Faellen auf die VM-Verdrahtung umgestellt; `Tests/TestGalerieHost.pas` prueft die Kette per `TMethod`); Build SUCCESS; StreamCheck 45/45; checkimpl 0; checkevents nur `UpDown1Click`. **Aktueller Lauf 2026-12-13 nach O1 (Datum-Pruefung): 200 Unit-Tests + 23 Golden-Integrationstests, 0 Fehler** (neues `Tests/TestDatum.pas` mit neun Faellen, zuerst rot gegen den noch fehlenden Helfer `E2003 DatumPruefMeldung`, dann gruen nach der Extraktion nach `AHNHelpers.DatumPruefMeldung`); Build SUCCESS; StreamCheck 45/45; checkimpl 0; checkevents nur `UpDown1Click`. **Aktueller Lauf 2026-12-13 nach der bewussten Abweichung (Auswahl-Filter als Inline-Panel): 220 Unit-Tests + 28 Golden-Integrationstests, 0 Fehler** (elf neue Faelle in `Tests/TestAuswahlVM.pas`: leere Felder, Zahl/`007`, `gIntWert14` am ersten Exit, NameExit ignoriert Nicht-Zahl, Namens-/Umlaut-Normalisierung, n=0, Aktiv-/Such-/Escape-Kette, Abbestellung; neun neue Faelle in `Tests/TestAuswahl.pas`: DFM/Panel 40 px mit leerem Caption, Original-Captions, Grid-Position 44/446 und neun Spalten, Suchen-/Exit-/Uebernahme-/Tasten-Meldungen, VM-Verdrahtung, Felder-Aktion; fuenf neue Faelle in `Tests/TestAuswahlHost.pas` im Golden-Rumpf: Frame-DFM mit DataSource9, unveraenderte Tab-Bindings, komplette TMethod-Kette, `Form3` unveraendert, `FindKey`/`FindNearest` ohne Schreibzugriff); Build SUCCESS; StreamCheck 46/46; checkimpl 0; checkevents nur `UpDown1Click`. **Aktueller Lauf 2026-12-13 nach dem zweiten O1-Fall (Wochentag): 228 Unit-Tests + 28 Golden-Integrationstests, 0 Fehler** (acht neue Faelle in `Tests/TestWochentag.pas`: leeres Datum, Monat 13, 31.02., alle sieben Wochentage ueber den Anker 01.01.2001 = Mo, Samstag 01.01.2000, Freitag 31.12.1999, Schaltjahr-Dienstag 29.02.2000; `ShortDateFormat`/`DateSeparator` in `SetUp`/`TearDown` auf `dd.mm.yyyy`/`.` gesetzt). Der Lauf war vor der Implementierung rot mit `E2003 WochentagName`. Build SUCCESS; StreamCheck 46/46; checkimpl 0; checkevents nur `UpDown1Click`. **Aktueller Lauf 2026-12-13 nach dem dritten O1-Fall (Zahl25): 233 Unit-Tests + 28 Golden-Integrationstests, 0 Fehler** (fuenf neue Faelle in `Tests/TestZahl25.pas`: ganze Zahl, Null, `1,5`, `-2,25`, `123,456`; `DecimalSeparator` in `SetUp`/`TearDown` auf `','` gesetzt). Der Lauf war vor der Implementierung rot mit `E2003 Zahl25`. Build SUCCESS; StreamCheck 46/46; checkimpl 0; checkevents nur `UpDown1Click`. **Aktueller Lauf 2026-12-13 nach dem Ehe-Frame und der Fehlerkorrektur: 249 Unit-Tests + 33 Golden-Integrationstests, 0 Fehler** (acht neue Faelle in `Tests/TestEheVM.pas`: Titel, Spaltenabbildung eine/mehrere/keine Zeilen, Titel-/Zeilen-/Aktion-Kette, Abbestellung; acht neue Faelle in `Tests/TestEheFrame.pas`: DFM 37 Controls, vier Verbindungs-Eintraege, Original-Captions, Titel, Zeilen, Leerung, sieben Aktionen, VM-Verdrahtung; fuenf neue Faelle in `Tests/TestEheHost.pas` im Golden-Rumpf: DFM-Einbau, DataSource5, unveraenderten Tab-Bindings, Titelkette und die reparierte Zeilenkette bis ins Partner-Gitter ohne Schreibzugriff). Vor der Implementierung rot mit `F1026 AHNEheVM.dcu nicht gefunden`. Build SUCCESS; StreamCheck 47/47; checkimpl 0; checkevents nur `UpDown1Click`. Historische A2-Läufe: 42, 50, 51, 73, 78, 93, 106, 109, 114 und 137 Unit-Tests an früheren Stichtagen. |
| A3 | `tools\streamcheck.cmd` ausführen. | DataModule, Hauptformular und selbständige Frame-Ressourcen können gestreamt werden. Belegt Ressourcen-/Komponentenstruktur, nicht die Funktion aller Events. | **Letzter Lauf 2026-12-10 nach den Tabs 7/8: 45 Prüfungen, 0 Fehler.** Neu `TSucheFrame` (zwei Controls), `TAdresseFrame` (30 Controls), `TTextFrame` (zwei Controls), `TGeschwisterFrame` (zwei Controls) und `TBilderGalerieFrame` (31 Controls); `TForm1` streamt mit 377 Komponenten (zwei Such-, 30 Adress-, zwei Text-, zwei Geschwister- und 30 Galerie-Untercontrols sind in die Frames gewandert); DataModule unverändert bei 700 Komponenten / 39 Datasets. Der Lauf erfolgte nach den Host-/Frame-Handler-Änderungen und dem Hinzufügen von `TestGalerieHost.pas`. **Aktualisierter Lauf 2026-12-13 nach der Auswahl-Abweichung: 46 Prüfungen, 0 Fehler.** Neu `TAuswahlFrame` (acht Controls: `panFilter` 40 px mit leerem Caption, drei Labels, zwei Edits, `btnSuchen`, `DBGrid1` mit verdrahtetem `OnDblClick`); `TForm1` streamt jetzt mit 378 Komponenten (das Grid ist in den Frame gewandert, der nur als eine Komponente zaehlt), DataModule unveraendert bei 700 Komponenten / 39 Datasets. **Lauf 2026-12-13 nach der Wochentags-Extraktion erneut: 46 Prüfungen, 0 Fehler.** Die Umstellung der sieben wrappers auf `AHNHelpers.WochentagName` aendert keine DFM-Struktur; `TForm1` bleibt bei 378 Komponenten. **Lauf 2026-12-13 nach der Zahl25-Extraktion erneut: 46 Prüfungen, 0 Fehler.** Der lokale Wrapper bleibt erhalten; keine DFM-Aenderung. **Aktualisierter Lauf 2026-12-13 nach dem Ehe-Frame: 47 Prüfungen, 0 Fehler.** Neu `TEheFrame` (37 Controls: 3 Shapes, 15 Labels, `StringGrid3`, elf DBEdits, `DBComboBox1`, sechs ComboBoxen; `GitterKlick`/Feld-Exits verdrahtet); `TForm1` streamt jetzt mit 341 Komponenten (37 Controls des 4. Tabs sind in den Frame gewandert, der nur als eine Komponente zaehlt), DataModule unveraendert bei 700 Komponenten / 39 Datasets. **Lauf 2026-12-14 nach dem O3-Abschluss erneut: 49 Pruefungen, 0 Fehler.** Die Umbenennung aendert keine Komponentenzahlen oder DFM-Klassen; nur Namen, Handlerbindungen und `FindComponent`-Ziele wurden angepasst. Aktuell streamt `TForm1` mit **187 Komponenten** (nach den Frame-Auslagerungen W3m/W3n; die frueher genannten 341 stammen aus dem Stand vor diesen Auslagerungen), `TEheFrame` mit **38 Komponenten** (37 Controls + der lokalen DataSource), das DataModule unveraendert bei 700 Komponenten / 39 Datasets. |
| A4 | `tools\formtest.cmd "<isoliertes Datenverzeichnis>"` ausführen. Optionales Datenverzeichnis wird an den Wrapper übergeben; der Lauf kompiliert `FormTest.dpr` frisch. | Startsequenz des DataModules und Hauptformulars; Caption, Komponentenanzahl und Tabellenstatus protokollieren. | **Letzter dokumentierter Smoke-Test (2026-12-05, vor W3):** 8-Personen-Wegwerfkopie, 187-Zeichen-Datenpfad, 439 Komponenten, `AWD.DB` aktiv. Nach W3 verschieben 30 Galerie-Untercontrols in den Frame: Form1 selbst streamt mit 409 Komponenten; der selbständige Frame hat 31 Komponenten. Nach dem W3-Folgeschritt 2026-12-10 (Geschwister-Tab) streamt Form1 mit 408 Komponenten; der zweite Frame `TGeschwisterFrame` hat zwei Komponenten. Nach dem Text-Tab am selben Tag streamt Form1 mit 407 Komponenten; der dritte Frame `TTextFrame` hat zwei Komponenten. Nach den Tabs 7/8 am selben Tag streamt Form1 mit 377 Komponenten; `TSucheFrame` hat zwei und `TAdresseFrame` 30 Komponenten. Die volle Produktions-Startsequenz wurde nach W3 im Golden-Lauf mit dieser Frame-DFM gestreamt (siehe A2/W3). `AHNWIN51.dpr`/`StartTest` streamen DataModule2 vor Form1. Leere `par.cfg` löst keinen Stream-Lesefehler aus; A4 belegt keine Einstellungs-Persistenz. M6 ist separat nachgewiesen. Frühere Abbrüche nach `nach DataModule` wurden nicht reproduziert. |

Reproduzierbarer isolierter Smoke-Test in `cmd` (Delphi-Pfad ggf. anpassen; die Datenkopie vor dem Test frisch erzeugen). Bequemer Wrapper-Aufruf: `tools\formtest.cmd "<isoliertes Datenverzeichnis>"`.

```cmd
set ROOT=C:\Projekte\Delphi\Projekte\Genealogie\Source\Delphi_Ahnenwin
set TOOL=%ROOT%\tools
set OUT=%TOOL%\build
set DATA=C:\Users\Mir\AppData\Local\Temp\mammouth\ahnwin-reference-20261202
set DCC=C:\copy\delphi\RAD Studio\3.0\Bin\DCC32.EXE
set LIB=C:\copy\delphi\RAD Studio\3.0\lib
cd /d %TOOL%
%DCC% -B -Q -TWD -N0"%OUT%" -E"%OUT%" -U"%ROOT%\Units;%ROOT%\Forms;%ROOT%\Compat\WPPDF;%ROOT%\Compat\fpPDF;%OUT%;%LIB%" FormTest.dpr
cd /d %DATA%
"%OUT%\FormTest.exe"
```
| A5 | `Tests/TestHelpers.pas` und `Tests/TestViewModel.pas` ausführen (im vollständigen Lauf A2 enthalten). | Isolierte Helper-/ViewModel-Fälle, darunter Datumsnormalisierung, Zahlenformatierung, Altersberechnung und vorhandene ViewModel-Logik. Kein vollständiger Datenbank-/UI-Workflow. | **Bestandteil der 42 bestandenen Tests am 2026-12-02.** Sechs zusätzliche GEDCOM-Datums-/Kalenderpositionstests; vollständige Ausgabe mit `tests.cmd`. |
| A6 | Nach Codeänderungen `py -3 tools/checkimpl.py Delphi_Ahnenwin` und `py -3 tools/checkevents.py Delphi_Ahnenwin` ausführen. | Quelltext-/DFM-Konsistenz-Hilfen. Statische Parser ersetzen den Delphi-Build nicht. | **Letzter Lauf 2026-12-09:** `checkimpl.py` 0 Abweichungen; `checkevents.py` 1 Meldung, der bekannte False Positive `AHNHauptfenster UpDown1Click` (`TUpDown.OnClick` hat zwei Parameter, der generic Parser erwartet einen; die Bindung stammt so aus dem Original-DFM). Frühere Läufe vom 2026-12-03/05 mit 0 Meldungen sind historische Ergebnisse. |
| A7 | Nach B3.2 `tests.cmd` mit `Tests/TestStart.pas` ausführen (Pfadauflösung). | Rangfolge Argument → INI → EXE mit `AWD.DB` → Startverzeichnis mit `AWD.DB` → EXE-Fallback, Rand-Leerzeichen, Leerzeichen im Pfad, relative Angaben und Fehlermeldung mit tatsächlich verwendetem Pfad. | **Bestanden 2026‑12‑04: 50 DUnit-Tests, 0 Fehler** (42 zuvor + 8 neue Pfadfälle). Zusätzlich Wegwerf-EXE ohne `AWD.DB` in leerem Verzeichnis: `EXCEPTION=AHNENWIN 5.1: no data file AWD.DB in C:\…\b32_errtest\`. Kein Originalvergleich, keine Produktivdaten. |
| A8 | Nach B3.3 BDE-Zugriff mit separatem Wegwerfprogramm (`B33BdeTest`) bei 51- und 210-Zeichen-Datenpfad; `Session.NetFileDir`, Alias `' '`, Tabelle `AWD.DB` vor und nach `SetCurrentDir('C:\')`. | Tabellen liegen im Datenordner, bleiben bei CWD-Wechsel lesbar; lange Pfade nutzen den dokumentierten `'.'`-Fallback. Keine Produktivdaten, keine Schreibzugriffe auf Tabellen. | **Bestanden 2026‑12‑04:** 51 Zeichen → `Alias=absolut`, 8 Sätze vor und nach CWD-Wechsel, `NetFileDir` im Datenordner; 210 Zeichen → absoluter Alias scheitert mit `Pfad nicht gefunden`, `'.'`-Fallback → 8 Sätze. Zusätzlich Build SUCCESS, 50 DUnit-Tests, 40/40 StreamChecks, `checkimpl`/`checkevents` 0/0. |
| A9 | Nach B3.4 Wegwerf-Sonde `B34ReadOnlyProbe` mit Produktions-Startsequenz ohne Langpfad-Fallback: schreibgeschützte Installation (Deny-Write-ACE), INI mit separatem Datenordner (51 Zeichen), Start aus fremdem CWD; danach Legacy-Lauf (EXE im Datenordner, keine INI). SHA-256-Ordnerdiffs vor/nach. | Für den getesteten Normalpfad (≤120 Zeichen): CWD bleibt unverändert; 439 Komponenten, `AWD.DB` aktiv mit 8 Sätzen, `NetFileDir` im Datenordner; keine Dateien in Installation, fremdem CWD oder Datenordner verändert/neu angelegt. Keine Produktivdaten, keine Original-EXE. | **Bestanden 2026‑12‑04, nur für den Normalpfad:** `CWD.vorher = CWD.nachVorbereiten = CWD.nachForm = …\fremdes-cwd`; `Komponenten=439`, `Table1=AWD.DB Active=True Recs=8`, `NetFileDir=…\daten\`; Installation/Fremd-CWD/Daten **0 Diffs**; Legacy-Lauf identisch, **0 Diffs**. Die Sonde umfasste keine Bild-, Konfigurations-, Import-, Export- oder Sicherungsaktionen und keinen >120-Zeichen-Pfad. Zusätzlich Build SUCCESS, **51 DUnit-Tests** (neuer Fall `TestVorbereitenAendertCwdNicht`), 40/40 StreamChecks, `checkimpl`/`checkevents` 0/0. |

## Berichtspfade im Hauptfenster

Der Druck der globalen Suchergebnisse ist in `TGlobaleSucheDruckDienst`
ausgelagert; `TForm1.drucken1Click` delegiert an die Komposition. Die Tests
`TestGlobaleSucheDruck` prüfen die Reihenfolge und die beiden frühen
Abbruchzweige ohne VCL-Dialoge oder BDE. Die Berichtskonfiguration liegt in
`TForm15`, die Vorschau-Controls in `TForm16`; die vorhandene `Table16` bleibt
das Dataset. Letzter Lauf: Build erfolgreich, 252 DUnit-Tests erfolgreich,
StreamCheck 49/49 und `checkimpl.py`/`checkevents.py` ohne Befund. Golden:
48 Tests, einer fehlerhaft wegen einer falschen Table5-Ausgangserwartung im
Rollback-Test. Der Test wurde anschließend so korrigiert, dass er den Zustand
am Beginn des Commitversuchs prüft und die Testumgebung separat restauriert.
Der nachfolgende Golden-Prozess wurde vom Benutzer manuell abgebrochen; der
korrigierte Stand ist nicht ausgewertet und zählt weder als bestanden noch als
fehlgeschlagen. Keine visuellen QuickReport- oder Original-Paarprüfungen
ausgeführt.

**Quellenlisten-Druck:** `TestQuellenlisteDruck` prüft die Dienstreihenfolge
und den frühen Abbruch ohne Quellen. Die BDE-Aufbereitung befindet sich in
`TDataModule2.ErzeugeQuellenliste` und nutzt nur die bestehenden `Table38` und
`Table14`; Layout und Vorschau bleiben bei ihren Formularen. Build erfolgreich,
254 DUnit-Tests erfolgreich, StreamCheck 49/49, statische Prüfungen ohne
Befund. Golden wurde nicht erneut ausgeführt; siehe Status des manuellen
Abbruchs oben.

**Orts- und Namenslisten:** `TestOrtslisteDruck` prüft die Dienstreihenfolge,
den typisierten Modus, die ausgewählte Namensübergabe vor dem Auswahlwechsel,
Abbruch der Ortseingabe, den leeren Trefferpfad und den Alle-Personen-Einstieg.
`TDataModule2.SammleOrtsliste` nutzt weiterhin die bestehenden `Table8`,
`Table10`, `Table13`; `Table14` bleibt das Berichtsdataset. `TOrtslistenModus`
ist eine Enumeration; die Kompositionsgrenze übersetzt sie zu Legacy-Strings.
Nach dem gemeinsamen vollständigen Lauf mit Quellenliste: Build SUCCESS,
**259 DUnit- und 48 Golden-Tests erfolgreich**, StreamCheck 49/49,
`checkimpl.py` und `checkevents.py` jeweils ohne Befund. Der vorherige
Rollback-Goldenfehler ist mit der Testkorrektur nun verifiziert. Keine visuelle
QuickReport-Vorschau gerendert oder mit dem Original verglichen.
**Stand 2026-12-14 nach O3-Abschluss, W3o-Tabellenbenennung und W3o-Rest:**
Build SUCCESS, **282 DUnit- und 48 Golden-Tests, 0 Fehler**, StreamCheck 49/49,
`checkimpl.py` 0, `checkevents.py` 0 Befunde. Neu sind die Gate-Faelle
`TestKeineKryptischenKomponentennamen`, `TestFachlicheTabellennamen` und
`TestKeineLegacyAliase` in `Tests/TestKomponentenNamen.pas`: ersterer liest alle
Anwendungs-DFMs und verlangt, dass kein `object <Typ><Zahl>:` mehr vorkommt
(neun ungenutzte QR/WPPDF/Login/Password-Ressourcen ausgenommen), letzterer liest
`Datenmodul.dfm` und verlangt 38 fachlich benannte `TTable`/`TDataSource` sowie
keine `TableN…`-Feldkomponenten, der dritte liest den Host und alle Units/Tests
und verlangt, dass keine Alias-Deklaration, -Zuweisung oder `Form1.<Alias>`-
Verwendung im Code steht (Strings/Kommentare sind per Tokenizer ausgenommen).
Die 837 Umbenennungen betreffen 28 Forms; danach wurden 38 Tabellen,
38 DataSources und 623 Feldkomponenten fachlich benannt und schliesslich die
140 Legacy-Aliase des Hosts mit 1 579 Ersetzungen in 28 Dateien entfernt.
Handler-Namen, Fremdreferenzen, `FindComponent`-Strings, Captions, Hints und
Offset-Kommentare bleiben unveraendert.

## Architekturpilot Ehe

| Nachweis | Reproduktion und Umfang |
|---|---|
| Echtes Frame-DFM | `Tests/TestEheFrame.pas` prüft `grdPartner`, das Fehlen des alten Frame-Namens, die gemeinsame lokale `dscEhe` und alle zwölf Feldnamen sowie den Klick mit und ohne Interface und Partnernummer. |
| BDE-Integration | `Tests/TestEheHost.pas` prüft die Identität des Datasets, Master-Detail, Auswahl per DFM und Legacy-Einstieg in beiden Richtungen des Paars, leere und nicht gefundene Partner, Anzeige von Orts-/Quellenfeldern sowie `Post`/`Cancel` auf der M12-Wegwerfkopie. Die Schreibprobe stellt den Feldwert wieder her. Kein Test gegen Produktivdaten oder die Original-EXE. |
| Build und Streaming | `build.cmd` erfolgreich, `tests.cmd`: 251 DUnit- und 35 Golden-Tests erfolgreich; `tools/streamcheck.cmd`: 47/47. `checkimpl.py`: 0 Abweichungen; `checkevents.py`: nur der bekannte `UpDown1Click`-Befund. |
| Zeilenabdeckung | `tools/ehe-coverage.ps1`: **133/133 ausführbare Zeilen** — `AHNEhe.pas` 82/82, `VerdrahteEheFrame` 29/29, `StringGrid3Click` 3/3, `VerbindungAuswaehlen` 19/19. Treffer aus DUnit und Golden werden je Datei und Zeile vereinigt. Fehlende Reports und nicht ausgeführte Zeilen lassen das Gate fehlschlagen; die Negativkontrolle weist den isolierten Lauf am nicht getroffenen Abbau des verdrahteten ViewModels ab (0/1). Das ist keine projektweite oder Zweigabdeckung. |

Coverage mit [Delphi Code Coverage 1.0.15 (Win32)](https://github.com/DelphiCodeCoverage/DelphiCodeCoverage/releases/tag/1.0.15)
aus dem Projektordner starten; die XML-Berichte liegen unter `build/coverage/ehe-*`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\ehe-coverage.ps1 -CodeCoverage C:\Tools\CodeCoverage.exe
```

## Folgeumbau Text-Frame

`TestText.pas` streamt das echte DFM und prüft die neuen Namen, die lokale
DataSource, das unveränderte Feld `Kommentar`, den direkten Interface-Aufruf
mit und ohne Empfänger sowie die Titelpriorität und die Ausgabe des Rohwerts.
`TestTextHost.pas` prüft die tatsächliche Bindung an `Table1`, den Titel beim
Tab-Eintritt und den Weg zu `speich1` über den DFM-Exit und den historischen
Wrapper. Die Speicherprobe fängt `BeforePost` auf der Golden-Wegwerfkopie ab
und bricht die Bearbeitung ab, bevor die Tabelle geschrieben wird.

**Ergebnis:** Build erfolgreich, 248 DUnit-Tests, 35 Golden-Tests und 47/47
Streaming-Prüfungen bestanden. Die niedrigere DUnit-Anzahl ergibt sich aus
dem Wegfall der internen Ereigniskette; die Tests für die fachlichen Pfade
bleiben bestehen. Der Coverage-Lauf misst **40/40 ausführbare Zeilen**: Frame 14/14,
ViewModel 12/12, die vier betroffenen Host-Methoden zusammen 14/14. Die
Negativkontrolle ohne Golden-Lauf weist die fehlende Dataset-Bindung ab (0/1).
`build.cmd -unit TextVM` kompiliert die Unit aus ihrem neuen Ordner.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\frame-coverage.ps1 -Frame Text -CodeCoverage C:\Tools\CodeCoverage.exe
```

## Folgeumbau Adress-Frame

`TestAdresse.pas` prüft das echte DFM: alle 30 Alt-/Neu-Namen, lokale Quelle
und sieben Feldnamen, ausgewählte Captions, Tab-Reihenfolge und den
senderlosen Interface-Aufruf. `TestAdresseHost.pas` prüft die echten
`Table1`-Felder, die Legacy-Aliase, den Tab-Titel und den Ortswechsel über
den DFM-Handler. Die Probe erreicht `Table1.Post` mit dem neuen Wert im
richtigen Feld und bricht über `BeforePost` vor dem Schreibzugriff ab.

**Ergebnis:** Build erfolgreich, 245 DUnit-Tests, 35 Golden-Tests und 47/47
Streaming-Prüfungen bestanden. `build.cmd -unit AdresseVM` baut aus dem neuen
Ordner. Das Coverage-Gate misst **30/30 ausführbare Zeilen**: Frame 14/14,
ViewModel 4/4, betroffene Host-Methoden 12/12. Die Negativkontrolle erkennt
die fehlende Dataset-Bindung ohne Golden-Lauf (0/1).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\frame-coverage.ps1 -Frame Adresse -CodeCoverage C:\Tools\CodeCoverage.exe
```

## Folgeumbau Such-Frame

`TestSuche.pas` sichert das echte Frame-DFM, neun Spalten, Grid-Optionen, die
lokale Datenquelle, den Fokuspfad, fünf Titelregeln und die senderlose Aktion.
`TestSucheHost.pas` prueft `Table9`, den erhaltenen Offset-Alias, den
versteckten Tab, alle fünf Titelwege am Host/Frame und die Implementierung
von `ISucheAktionen`. Der echte Tab-Eintritt wird im Golden-Rumpf nicht
ausgefuehrt: sein `SetFocus` auf dem unsichtbaren Tab ist dort nicht gueltig.

**Ergebnis:** Build erfolgreich, **241 DUnit-Tests und 36 Golden-Tests**;
StreamCheck **47/47** bestanden. `tools/frame-coverage.ps1 -Frame Suche`
weist 100 % für `AHNSuche.pas` (17/17), `AHNSucheVM.pas` (30/30),
`TForm1.VerdrahteSucheFrame` (5/5) und `TForm1.SetzeSuchTitel` (3/3) nach.
Die Negativkontrolle ohne Golden-Lauf schlägt wie vorgesehen an (0/1).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\frame-coverage.ps1 -Frame Suche -CodeCoverage C:\Tools\CodeCoverage.exe
```

## Manuelle Funktions- und Vergleichstests

Für jeden Funktionsfall dieselben Ausgangsdaten getrennt in Original und Rekonstruktion verwenden. Wo keine bestätigte Originalbeobachtung vorliegt, ist die Erwartung ein zu prüfender Vorschlag und kein bereits nachgewiesenes Soll. Ergebnis je Programm als **Original geprüft**, **Rekonstruktion geprüft**, **Abweichung**, oder **nicht ausgeführt** protokollieren.

**M6-Nachtrag (2026-12-24):** Die nachstehende 33-Byte-Annahme und das
Schreiben in `par.cfg` beschreiben den historischen Rekonstruktionsstand.
Zwischenzeitlich wurde `par.cfg` nur gelesen; jetzt wird sie als
51-Byte-Pascal-String auch wieder beschrieben. Der Anwender berichtet, dass das
Original eine von der Rekonstruktion geschriebene und in `par.cfg` umbenannte
Titeldatei erkannt und angezeigt hat. Dies bestätigt diesen konkreten Fall,
nicht die vollständige Originalkompatibilität.

| ID | Szenario / Schritte | Erwartete Vergleichspunkte | Status |
|---|---|---|---|
| M1 | Programmstart aus dem Datenordner und anschließend aus einem anderen Arbeitsverzeichnis; Splash, Hauptfenster und Hauptregisterkarten öffnen. | Erfolgreicher Start, Caption, Sichtbarkeit und Reihenfolge der Hauptfenster/-controls. Ordner und Datenbestand protokollieren. | **Historisch berichtet:** `README.md` nannte identische Fensterbäume mit 121 Controls, aber ohne Datum und Vergleichsartefakt. Frisch erneut vergleichen. **Original laut Nutzerbestätigung (2026-12-05):** `AHNWIN52__.exe` ist das Original; der Nutzer hatte die Datei zum Testen von Rekonstruktionen umbenannt. Die zuvor als Kandidat geführte `C:\ProgramData\AHNENWIN Test\AHNWIN51__.exe` ist laut Nutzer die für Rekonstruktionstests umbenannte Originaldatei `AHNWIN52__.exe`; ihr SHA-256 `817C1B1BB23469CD628C52E4A5EA26CB4DB26275B5EC84952717B218605F0AFF` wurde lokal bestätigt und sie wurde auf einer isolierten kurzen Wegwerfkopie gestartet. Die Namens-/Hash-Verknüpfung folgt der Nutzerbestätigung. `C:\ProgramData\AHNENWIN Test\AHNWIN52.exe` (SHA-256 `BAB96E6B33DFA0B8B93C8B1AF739590870408FB2165E5541E124FF99A831BB79`, PE32+, x64/Lazarus) ist ein anderer Build. M1-Vergleich aus weiteren Arbeitsverzeichnissen, M9 und weitere Paarfälle bleiben offen. `AHNWIN51.exe` (SHA-256 `25C7F5E5…`) bleibt eine Rekonstruktionskopie. `AHNWIN51_Rekonstruktion.exe` (1.942.016 B) und `AHNWIN51_.exe` (2.935.808 B) sind frühere Rekonstruktionsstände derselben PE-Familie (Linker 2.25, fixe TimeDateStamp 0x2A425E19). M1 ist damit teilweise ausgeführt; vollständiger Fensterbaum-/Registerkartenvergleich, anderer Arbeitsverzeichnis-Paarlauf und M9 bleiben offen. |
| M2 | Vorhandene Person über Liste/Suche öffnen, nächste/vorherige Person wählen und zurück zur Liste navigieren. | Richtiger Datensatz und konsistente Anzeige von Name, Orten, Datum, Eltern, Partnern und Kindern; leere Felder bleiben leer. Keine unbeabsichtigte Änderung der Personendaten beim bloßen Anzeigen. | **Originalteil geprüft, Rekonstruktion geprüft (M2-Sonde 2026‑12‑05), automatisierter Paarvergleich weiter offen (E1).** Originalkandidat umbenanntes Original `AHNWIN51__.exe` (ursprünglicher Name laut Nutzer `AHNWIN52__.exe`), SHA-256 `817C1B1BB23469CD628C52E4A5EA26CB4DB26275B5EC84952717B218605F0AFF`, Rekonstruktion `build\AHNWIN51.exe` SHA-256 `D67502226C75C900A9A7932366BA3D5D5FD9C27A454FA0D5E79A1CC19EAC9E65`; zwei getrennte frische 171-Dateien-Kopien mit `par.cfg` vor dem Start entfernt; AWD-Pfade 52 Zeichen. Beide zeigen Person 1 Care/Joe. Rekonstruktion: Eltern 7 Care Jack / 8 Müller Tanja, Partner 2 Ute Comp, Marker `o-oS1994 1993`, keine gefüllten Kinderzeilen. Original-Navigator: Person 1 → Person 2 Ute/Comp (Eltern 3 Ute Karl / 4 Ute Elsa, Orte/Daten leer, Partner zurück auf 1 Care Joe) → zurück zu Person 1; Liste zeigt dieselben acht Testpersonen. Rekonstruktion: Start-/Auswahlliste sowie Vor/Zurück-Navigation wurden visuell durchlaufen; die Personenfolge und angezeigten Eltern-/Partnerdaten entsprachen dem Original bei den überprüften Schritten. Die Oberfläche blieb jedoch auf „Bearbeiten“; Tab „Auswahl“ wurde nicht zuverlässig geöffnet, daher war der vollständige Listen-/Such-Paarvergleich (insbesondere Auswahl eines Datensatzes aus der Liste) damals noch offen; die Listenauswahl ist jetzt durch die unten beschriebene M2-Sonde ersetzt (nur der Original-Paarvergleich bleibt E1-offen). Nachher-Manifeste nach Beenden des isolierten Testprozesses (kein bestätigter regulärer GUI-Schließvorgang): in beiden Datenkopien keine Änderungen an Paradox-Tabellen/Indizes (`AWD.DB`, `NUMRES.DB`, `MRG.DB` und Indizes hashgleich); `par.cfg` wurde neu angelegt (Original 0 Bytes, Rekonstruktion 33 Bytes), `PDOXUSRS.NET` änderte sich nur in der Rekonstruktion (BDE-Netzdatei). Original-Manifeste `M2O2\before.csv` / `after.csv`, Rekonstruktionsmanifeste `M2R3\before.csv` / `after.csv`; Screenshots unter `%TEMP%\mammouth\M2O2` und `M2R3` (Original `original-nav-next.png`, `original-nav-prior.png`, `original-return-list2.png`, `original-back-to-list.png`; Rekonstruktion `recon-start.png`, `recon-list-tab.png`). Rekonstruktionsstart und Auswahlliste wurden visuell bestätigt, aber Navigator-Schritte in der Rekonstruktion sind noch nicht erfolgreich ausgelöst (frühere Hilfsprobe verursachte Access Violation, späterer Desktop-Click traf den VCL-Navigator nicht zuverlässig). Der vollständige Rekonstruktions-Navigatorlauf und fachliche Paarabgleich bleiben offen. Der frühere UI-Probeversuch ist separat und wird nicht als Ergebnis gewertet. **Original:** Nutzer bestätigte, dass das Original `AHNWIN52__.exe` hieß und zum Testen umbenannt wurde. Die 32-Bit-Datei `AHNWIN51__.exe` (SHA-256 `817C1B1BB23469CD628C52E4A5EA26CB4DB26275B5EC84952717B218605F0AFF`, PE32) wurde isoliert auf einer frischen 172-Dateien-Kopie gestartet; vor dem Start `par.cfg` entfernt (Nutzerhinweis: vorhandene Datei führt zu Streamfehler und verhindert Beenden). Hauptfenster erreichte `AHNENWIN 5.1`, Person 1 zeigte Care/Joe, Elternfelder blieben im Original zunächst `Edit1`/`Edit2`; bei einem ersten Vor/Zurück-Versuch meldete das Original `Table4: Operation bei geschlossener Datenmenge nicht ausführbar`; dieser Versuch wurde verworfen. **Anmerkung zur Diagnose:** ein späteres Öffnen der Auswahlliste zeigte die 8-Personen-Trefferliste; die vorherige Meldung war damit transient/bedienungsabhängig, nicht als dauerhafter fehlender-Tabellen-Fehler bestätigt. **Nach sauberem Neustart derselben kurzen Wegwerfkopie** funktionierte die Navigation über die vier sichtbaren Navigator-Schaltflächen: Start Person 1 Care/Joe, „Weiter“ Person 2 Ute/Comp (Eltern 3 Ute Karl / 4 Ute Elsa; Orts- und Datumsfelder leer; Partnerzeile zurück zu 1 Care Joe), „Zurück“ wieder Person 1 (Eltern 7 Care Jack / 8 Müller Tanja; Partner 2 Ute Comp); Tab „Auswahl“ öffnete die Liste mit 8 Treffern (7 Care/Jack, 1 Care/Joe, 8 Müller/Tanja, 5 Name1, 6 Name2, 2 Ute/Comp, 4 Ute/Elsa, 3 Ute/Karl); Datensatz 1 war markiert. Das modale Auswahlfenster ließ sich in der Automatisierung nicht schließen, daher keine reguläre Beendigung und keine belastbare Nachher-Hashprüfung. Artefakte `M2O\original-nav-next.png`, `original-nav-prior.png`, `original-return-list2.png`, `original-back-to-list.png`, `original-list-dismiss2.png` (lokal unter `%TEMP%\mammouth`). **Korrektur Beendigungs-/Hashprüfung:** nach dem Zurück-zur-Liste blieb das Modal „Auswahl“ offen; der Versuch wurde abgebrochen, Prozess zwangsbeendet und die Wegwerfkopie danach verworfen. Daher sind für diesen Lauf keine verlässlichen Nachher-Hashes der BDE-Tabellen beansprucht. `par.cfg` war vor dem Lauf entfernt; beim Start kam es zunächst zu „Dateiname für eine Tabelle von Paradox 5.0 zu lang“ bei `AWD.DB`, daher wurde dieselbe Kopie anschließend unter kurzem Pfad `C:\Users\Mir\AppData\Local\Temp\mammouth\M2O` angelegt (AWD.DB-Pfad 51 Zeichen) und der Navigationstest wiederholt. M2-Original-Teilablauf ist manuell beobachtet, aber vollständiger Abschluss/DB-Invariante und Paarvergleich mit der Rekonstruktion bleiben offen. Umbenennungskette `AHNWIN52__.exe` ↔ `AHNWIN51__.exe` sowie Fixture-Validität noch bestätigen. **Rekonstruktion (B4.2/M2‑Sonde, 2026‑12‑05):** frische 178‑Datei‑Wegwerfkopie (`%Temp%\opencode\m2_probe\daten`), INI mit Datenordner, Start aus `%Temp%\opencode\m2_probe\fremdes-cwd`, keine Original‑EXE. Die Sonde ruft die echte Kette `speich1` → `DBGrid1DblClick`‑FindKey → `Form1.anzeigen`. Ergebnis: Person 1 Care/Joe mit Orten Eppingen/Sulzfeld/Binau/Mosbach/Märtelstein, `21.01.1971`/Taufe `bf.02.1972`, Alter `ca. 98 J`, Kommentar `T`, Eltern `7 Care Jack`/`8 Müller Tanja`, Partner `2 Ute Comp` (`o-oS1994 1993`), kein Kind, Bild `b1a.jpg`; `NEXT` → Person 2 Ute/Comp mit **allen Orts‑ und Datumsfeldern leer**, Eltern `3 Ute Karl`/`4 Ute Elsa`, Partner zurück auf `1 Care Joe`, kein Bild; `ZURUECK` → Person 1 mit identischen Werten. Danach alle acht Personen über die Liste: 3/4 mit je einem Kind (`2 Ute Comp`, `I`) und Ehe 3↔4, 5/6 Ehe `oo`, 7/8 je ein Kind (`1 Care Joe`); Rückkehr auf `TabSheet1` mit 8 Listenzeilen. Die Werte decken sich mit dem zuvor manuell protokollierten Originalteil; `AWD.DB` ändert sich nur durch das bereits bekannte Schreiben von `Table1Alter` in `anzeigen` (A9 ohne `anzeigen`: 0 Diffs), alle übrigen `*.DB` bitgleich. Kein automatisierter Originalvergleich, keine Produktivdaten.
| M3 | In der isolierten Testkopie einen neuen Personendatensatz mit wenigen Pflicht-/Testfeldern anlegen, speichern, schließen und erneut öffnen. Anschließend den Testdatensatz nur in der Wegwerfkopie löschen. | Pflichtfeld-/Fehlermeldungen, Nummernvergabe, Speichern und erneutes Laden vergleichen. Datenbankdateien vor/nachher vergleichen, soweit BDE-Dateien dies zuverlässig zulassen. | **Nicht ausgeführt / schreibender Fall.** Neue Snapshot-Kopie nötig. |
| M4 | In separater Wegwerfkopie eine Eltern-, Partner-/Ehe- und Kindbeziehung anzeigen bzw. anlegen, speichern und erneut öffnen. | Zuordnung der Personen, Gegenbeziehungen, Reihenfolge und Anzeige in beiden Programmen vergleichen. Keine Abweichung allein aufgrund geänderter interner Satznummern annehmen. | **Nicht ausgeführt / schreibender Fall.** Neue Snapshot-Kopie nötig. |
| M5 | Für eine Person mit vorhandenen Bildern Bildanzeige und Bildwechsel prüfen; in einer weiteren Wegwerfkopie ein Bild einfügen und wieder entfernen. | Bildauswahl, Skalierung/Seitenverhältnis, Dateiname, Daten- oder Installationspfad und Wirkung des Entfernens vergleichen. Vorhandene Bilddateien sichern. | **Rekonstruktion geprüft 2026‑12‑05 (B4.3-Sonde), kein Originalvergleich.** Frische Wegwerfkopie (178-Datei-Bestand), INI mit Datenordner, Start aus fremdem CWD, `OpenPictureDialog1` durch Stub mit vorgegebenem `NEUESBILD.JPG` ersetzt. Ergebnis: Person 1 → `b1a.jpg` als `TJPEGImage`, Index 97, `UpDown1` sichtbar; Person 2 → kein Bild, Kandidaten `b2y.jpg`/`b2y.bmp`; nach Anlegen von `b1b.jpg` zeigt `btNext` `b1b.jpg`, Index 98; Einfügen erzeugt `b1=.jpg` (historischer Zaehler ab `Chr(61)`), Entfernen archiviert `_1A.JPG`, loescht `b1a.jpg`, und das folgende `anzeigen` findet `b1b.jpg`. `AWD.DB` aendert sich durch das bereits bestehende Schreiben von `Table1Alter` in `anzeigen`, nicht durch die Bildoperationen; alle uebrigen `*.DB` bitgleich. 15 DUnit-Fälle decken Suche, JPG-Vorrang, Reset bei 'z', Zaehler, Archivname und VM-Aufbereitung ab. **E3-Gesamtnachweis weiter offen:** Installations-/CWD-Manifeste unter schreibgeschuetzter Installation und Paarlauf gegen das Original fehlen. |
| M6 | Einstellungen/Konfiguration öffnen, Fenstertitel harmlos ändern, regulär schließen und erneut starten. Auf frischen Kopien eine gültige 33-Byte-, leere 0-Byte-, kurze 1–32-Byte- und fehlende `par.cfg` testen; je Lauf Datei und Caption vor/nachher sichern. | Lese-/Schreibort, exakte 33-Byte-Legacy-Kodierung und Persistenz prüfen; leere/kurze Datei darf keinen Streamfehler auslösen, fehlende Datei erhält einen gültigen Datensatz. | **Rekonstruktion geprüft 2026‑12‑05 (Code, Regressionstests und GUI-Sonde); Originalvergleich und E3-Gesamtnachweis offen.** `LadeFenstertitel`/`SpeichereFenstertitel` in `AHNKonfiguration.pas` verwenden exakt 33 Bytes mit `string[32]`; fünf DUnit-Fälle für gültige 33-Byte-Datei, leer, kurz, fehlend und gekürztes Schreiben. Build SUCCESS; 78 DUnit-Tests bestanden, 40/40 StreamChecks, statische Checks 0/0. Frisch gebaute EXE erreicht mit leerer `par.cfg` das Hauptfenster `AHNENWIN 5.1` auf der 8-Personen-Wegwerfkopie; SHA-256 von `AWD.DB`, `NUMRES.DB` und `MRG.DB` vor/nach dem Lauf identisch. GUI-Nachtest 2026‑12‑05 (`%Temp%\opencode\m6_probe`): frische Wegwerfkopien, INI mit Datenordner, Start aus fremdem CWD, `M6_MODUS` statt `ParamStr(1)` (sonst wird der Modus als Datenpfad-Argument gelesen). **Vier Startvarianten:** fehlende `par.cfg` → Caption/Title `AHNENWIN 5.1`, Datei mit 33 Bytes neu angelegt; 0-Byte-Datei → kein Streamfehler, Fallback-Titel, Datei bleibt 0 Bytes; 4-Byte-Datei `kurz` → Fallback-Titel, Datei bleibt 4 Bytes; gültiger 33-Byte-Datensatz `Alter Titel` → Caption/Title `Alter Titel`. **Persistenz:** Titel wurde über den echten `Form1.Close`→`FormClose`-Pfad (Schreiben bei Zeile 10283/10284, `fcapt`-InputBox durch vorgegebenen harmlosen Titel ersetzt) mit `M6 Probe Titel` gespeichert; die `par.cfg` hat danach 33 Bytes mit `M6 Probe Titel`, und ein neuer Prozess liest Caption/Title/`gStrWert15` = `M6 Probe Titel`. `AWD.DB` ändert sich nur durch das bereits bekannte Schreiben von `Table1Alter` in `anzeigen`, alle übrigen `*.DB` bitgleich. Kein Originalvergleich (E1), keine Produktivdaten. |
| M7 | Familienblatt als HTML erzeugen und im Browser öffnen; eine repräsentative Person mit Eltern, Ehe und Kindern verwenden. | Inhalt, Text, Reihenfolge der Familienbeziehungen, Quellen und Bilder sowie referenzierte CSS-/Bildpfade vergleichen. Generierte Datei je Lauf sichern. | **Rekonstruktion geprüft 2026‑12‑05 (M7-Sonde); Originalvergleich und E3-Gesamtnachweis offen.** `%Temp%\opencode\m7_probe`: frische 178‑Datei‑Wegwerfkopie, INI mit Datenordner, Start aus fremdem CWD, **alle 35 Formulare in DPR-Reihenfolge** erzeugt. `Form1.FamblHTML` (005F53E4) wurde ohne Parameter-Dialog direkt für Person 1 (Eltern+Ehe) und Person 3 (Ehe+Kind) gerufen. Ergebnis: `fambl.htm` mit 51 Zeilen/1314 Bytes bzw. 30 Zeilen/698 Bytes; Zeile 2 verweist mit absolutem Pfad auf `daten\style.css`, das dort vorhanden ist (1634 Bytes); das Bild von Person 1 wird als absoluter Pfad `daten\Bilder\b1a.jpg` referenziert; Inhalt enthält `Care Joe (1971 - 2069)`, Vater `CARE Jack`, Mutter `MÜLLER Tanja`, bzw. `Ute Karl`, Ehe `UTE Elsa`, Kind `UTE Comp`. Keine neuen Dateien im fremden CWD, `AWD.DB` nur durch das bekannte `Table1Alter`-Schreiben geändert. **Dabei gefundener und behobener B3.4-Restfehler:** `ChristlicheNamenstage1Click` schrieb `chnt.xml` relativ ins CWD, während `Browser()` aus `gDatenPfad` liest — die frisch erzeugte Datei (8955 Bytes) landete im fremden CWD, im Datenordner blieb die alte Datei (8928 Bytes). Nach der Korrektur auf `gDatenPfad + 'chnt.xml'` liegt die neue Datei im Datenordner, `CHNT-CWD=False`, keine Datei im CWD. Sonden-Artefakt behoben: ohne Nachrichtenschleife stürzte der `TWebBrowser` beim Exit mit `Runtime error 216` ab; mit `Application.ProcessMessages` läuft der Prozess sauber zu `ENDE`. Vorhandene Beispiel-HTMLs bzw. Screenshots aus `ProgramData` bleiben historische Artefakte, kein Originalvergleich. |
| M8 | Einen repräsentativen Bericht/Druckpfad öffnen und ausführen, falls dies mit der installierten Kompatibilitätsschicht möglich ist. | Erwartete Abweichung beachten: QuickReport-/WPPDF-Kompatibilitätsschichten rendern und drucken nicht wie die Originalbibliotheken; Text-/HTML-Export ist der unterstützte Vergleichspfad. | **Bekannte Einschränkung, kein Gleichheitsnachweis.** QuickReport nicht implementiert; WPPDFR2 erzeugt seit 2026-12-15 echte PDFs ueber fpPDF, aber ohne Byte-Paritaet zum Original - Unterschiede dokumentieren und nicht als bestandenen Drucktest zaehlen. |
| M9 | Start mit Daten neben der EXE, Start mit Datenordner aus der INI bzw. als Argument sowie Start bei fehlender `AWD.DB`. | Tatsächlich gewählter Datenpfad, BDE-Netzdatei und aussagekräftige Fehlermeldung mit gesuchtem Pfad prüfen. | **Teilweise ausgeführt 2026-12-03/04.** Rekonstruktion bis zum Hauptfenster und Pfadauflösung/Fehlermeldung automatisiert bestätigt. A9 normaler Pfad und Legacy-Start: 0 Diffs, CWD unverändert. Separater 187-Zeichen-Startnachweis wurde vor B3.4 dokumentiert; die aktuelle App setzt bei >120 Zeichen den CWD im BDE-Fallback gezielt um, die Langpfad-Integration ist für die Rekonstruktion jetzt durch M14 belegt (150 Zeichen, read-only Installation, fremdes CWD, 0 Diffs außerhalb des Datenordners). Der Originalvergleich bleibt offen.
| M10 | Das dokumentierte, frei erfundene Muster `C:\Projekte\Delphi\Data\GenData\Muster_GEDCOM_UTF-8.ged` über `Form1.GedcomDateieinlesen1Click → Form3.gedein_5` in einer **frischen Wegwerfkopie** importieren. Der Öffnen-Dialog von `Form3.OpenDialog1` wird durch eine Test-Sonde mit vorgegebenem Dateinamen ersetzt; die Rückfrage „Bestehende Daten überschreiben?" wird per Hintergrund-Thread mit **Nein** beantwortet. Vorher/nachher SHA-256 aller `MRG.*`/`AWD.*`-Dateien, `fsc.*`-Abwesenheit und Dateiliste prüfen. | Import kehrt ohne Fehler zurück; `MRG.*` bleibt erhalten, nur die temporäre `fsc`-Tabelle wird entfernt. Wegwerfkopie danach verwerfen. | **Bestanden 2026‑12‑04 (Rekonstruktion).** `RUECKFRAGE=Nein`, `Import zurueck`, `Table1=45` (8 → 45, alle 37 `INDI`), `fsc.DB=False`, `fsc.PX=False`, **keine** Datei-Zuwächse oder -Verluste. `MRG.*` (12 Dateien) bitgenau identisch — kein destruktives `Table5.DeleteTable`; `AWD.*` geändert. **Dabei gefundener und behobener Rekonstruktionsfehler:** der Header-Loop hatte kein `ReadLn` am Anfang und keine Endbedingung → Endlosschleife; Original `005C011C`/`005C0D33` liest am Anfang und prüft am Ende. Nach der Korrektur läuft der Import durch. **Abweichung separat dokumentiert:** Es wurden keine neuen Ehen in `MRG.DB` angelegt (`Table5=6` vor und nach). Die Sonde zeigt `fsc` mit 18 Sätzen, aber `v`/`m` leer, weil `Table1Geschlecht` beim `1 FAMS`-Zweig leer ist; `1 SEX` wird verarbeitet (`srcstr=M/F`). Kein Originalvergleich (E1 blockiert), daher keine Aussage zum Originalverhalten. Keine Produktivdaten. |
| M11 | Im Kalender „Gregorianischer Kalender“ mindestens ein normales Jahr (z. B. 2026) anzeigen; Anfang und Ende jeder Monatsspalte sowie den 29. Februar eines Schaltjahrs prüfen. | Alle Tageszahlen erscheinen genau einmal unter dem richtigen Wochentag, innerhalb der sieben sichtbaren Grid-Zeilen. | **Rekonstruktion an Original-Screenshot angepasst; GUI-Lauf noch ausstehend.** Das Original zeigt Wochentage in den Zeilen und Wochen horizontal (Spalten), nicht 4 unabhängige Monatsblöcke. Der alte Code transponierte diese Achsen in der Rekonstruktion. `GregorianKalenderPosition` bildet jetzt die Original-Zählerfolge ab; Helper-DUnit enthält Fälle für Monatswechsel, Wochenenden und Schaltjahr. `gridleeren` leert die sichtbaren 28×7 Zellen. |
| M12 | Auf frischer Kopie eine Sicherung `.hej` in ein vom Datenordner verschiedenes Ziel schreiben; separat den HTML-Export samt CSS-/Bild-Assets in ein gewähltes Zielverzeichnis ausführen. Vor/nachher Installations-, CWD-, Daten- und Zielordner sichern. | Benutzerauswahl bleibt maßgeblich; Backup/HTML und Abhängigkeiten landen am erwarteten Ort; keine unerwarteten Dateien oder Löschungen. | **Rekonstruktion geprüft 2026‑12‑06; E3-/Originalvergleich offen, HTML-Asset-Lücke gefunden.** Frische 8-Personen-Wegwerfkopien, Datenpfad per INI, fremdes leeres CWD; Testsonde ruft die echten Handler `TForm1.datsich` bzw. `TForm16.SpeedButton6Click` auf und begrenzt nur die Dialoge. Backup: die Meldung `Datensicherung ?` wurde gezielt über die sichtbare Schaltfläche `&Ja` bestätigt; der ersetzte SaveDialog gab das getrennte Ziel zurück. `.hej` wurde dort erzeugt (2402 B, SHA-256 `90FE7B893F37ECB58B7BCAC3C97F22986BD7F01A21F5D11A3769F418FC23E16D`), enthält 8 Personensätze und die Abschnitte `mrg`, `adop`, `ortv`, `quellv`. Im Hash-Paarlauf Backup gegen identische Start-/Anzeige-Kontrolle: **0 Dateidifferenzen** nach dem Kontrollabgleich. Vom Startzustand bis zum Prozessende ändern sich `AWD.DB` plus neun AWD-Indizes, `PDOXUSRS.NET` und die fehlende `par.cfg` (neu 33 B); genau dieselben Hashes ergeben sich in der Kontrolle ohne Sicherung. Kein zusätzlicher Datenbankeffekt der Sicherung beobachtet; keine Dateien im fremden CWD, Backup-Ziel enthält nur `.hej`. HTML: der echte Schreiber erzeugt die gewählte Datei (334 B, SHA-256 `27824299E9EAEDD5B88382556964F4498FCF497F98C37251A66E6EB2202A7226`) mit zwei Testzeilen. HTML-Lauf und gleichartiger Lauf mit Tabellen-Setup, aber ohne Export, haben identische Datenmanifeste; `OUTP.db` und vier Indizes ändern sich bereits durch das isolierte Fixture-Setup, nicht zusätzlich durch den HTML-Handler. **Asset-Befund:** HTML referenziert `ofb.css` relativ; `ofb.css` (189 B) bleibt im Datenordner und wird nicht ins benutzergewählte HTML-Ziel kopiert. Im erzeugten HTML keine Bildreferenz. Damit ist die Zielauswahl bestätigt, der Asset-Abnahmepunkt aber nicht erfüllt. Belege/Manifeste/Sondenlogs: `%TEMP%\mammouth\M12BackupEvidence5`, `M12ControlEvidence5`, `M12HtmlEvidence6`, `M12HtmlControlEvidence6`; Rekonstruktions-EXE SHA-256 `AABD558E5D6CA7B2010EFF8A3E8F5FBA0EBB97D6BEF89A7DB8DA1D6B8BD95F14`. Keine Produktivdaten. |
| M12a | Golden-Referenz für die `.hej`-Sicherung reproduzieren und als automatisiertes DUnit-Integration-Gate verwenden. Provenienz gemäß Nutzerangabe: `AHNENWIN_Empty` vollständig kopiert, `Data.hej` mit dem Original eingelesen und anschließend `Test.hej` mit dem Original geschrieben. Den vollständigen BDE-Bestand unmittelbar nach dem Import als separate, gehashte Fixture festschreiben; die Golden-Dateien selbst bleiben unverändert. | Geplant: `C:\ProgramData\AHNENWIN_Test2\Data.hej` und `C:\ProgramData\Test.hej` sind jeweils 2370 Byte und bytegleich, SHA-256 `F6EE40FEFCE09073F8056BE4AB8A39A0A49219CB10397F6D5BAF7EAFAA61BF71`. DUnit kopiert die BDE-Fixture in ein frisches Temp-Verzeichnis, ruft den echten Rekonstruktions-Sicherungsschreiber mit Mock-Antworten für Ja und den Zielpfad auf und vergleicht die Ausgabe bytegenau mit `Test.hej`; zusätzlich Daten-Manifest gegen einen gleichartigen Kontrolllauf vergleichen. Der gegenwärtige Kandidat für den importierten BDE-Bestand ist `C:\ProgramData\AHNENWIN_Test2`, Fixture-Manifest und automatisierter Vergleich sind inzwischen eingerichtet (siehe Statusspalte); die Provenienz der aus `AHNENWIN_Test2` stammenden Fixture ist im `MANIFEST.md` dokumentiert. Der Nutzer berichtet, dass das Original den separaten Ordner `AHNENWIN Test` nicht mehr öffnet; Ursache und genaue Fehlermeldung sind noch nicht reproduziert. Den Originalprozess nicht erneut gegen diesen Ordner starten; Diagnose getrennt auf frischer Kopie. Die Golden- und BDE-Fixtures liegen unter `Tests\Fixtures\M12`, damit `tests.cmd` unabhängig von `ProgramData` läuft; fehlende oder abweichende Fixtures sind ein klarer Testfehler und kein Pass. Der frühere 2402-Byte-M12-Probelauf stammt aus einem anderen Fixture und ist kein Golden-Paritätsnachweis. | **Abgenommen 2026-12-06 als Rekonstruktionsnachweis.** Fixture `Tests/Fixtures/M12` mit `MANIFEST.md` eingefroren (162 Dateien, 683259 B; `Data.hej`/`Test.hej` je 2370 B, SHA-256 `F6EE40FEFF…`). `Tests/AHNGoldenTests.dpr` schreibt auf frischer Temp-Kopie 2370 B bytegleich zu `Test.hej`, Datenmanifest gegen den Start-/Anzeige-Kontrollzustand unverändert; `tests.cmd` registriert 4 Golden-Fälle (mit W3-Host-Gates 8). Der im Auftrag genannte Weg über `AHNENWIN_Empty` mit Original-Import wurde nicht nachgeholt; die Provenienz aus `AHNENWIN_Test2` ist dokumentiert. Ein Originalvergleich (Original vs. Rekonstruktion) bleibt E1-offen. |
| M13 | AHNEN-DOS/dBase-Import aus fremdem CWD mit frischer Datenkopie und separater, wegwerfbarer Quellkopie durchführen. `ahntab`-Erzeugung, BDE-Basis, Cleanup bei Erfolg/Abbruch/Fehler und Änderungen an Quelle, Daten-, Installations- und CWD-Ordner protokollieren. | Quelle bleibt erhalten; temporäre Tabelle liegt nicht unbemerkt in Installation/CWD und wird gemäß festgelegtem Verhalten aufgeräumt. Datenänderungen sind auf die erwarteten Tabellen beschränkt. | **Rekonstruktion geprüft 2026‑12‑06 (M13-Sonde); Originalvergleich und E3-Gesamtnachweis offen.** `%Temp%\opencode\m13_probe`: je frische 178‑Datei‑Wegwerfkopie mit INI-Datenordner, getrennte wegwerfbare `ahnen.dbf`-Quelle (5016 B, mit echtem BDE-dBase-Treiber erzeugt) und leeres fremdes CWD; alle 35 Formulare in DPR-Reihenfolge. Der echte Handler `TForm1.AHNENDOSeinlesen1Click` → `TForm3.ahndosein` (005AFB9C) wurde mit Stub-OpenDialog und einem Thread für die Rückfrage „Die Bestandsdaten werden gelöscht?" (Antwort **Nein**, daher Anfügen ohne `Datenlschen1Click`) gerufen. **Erfolg:** `Table1` 8 → 10 Sätze (zwei importierte Personen), `ahntab.DB` im Datenordner neu 6144 B samt `PX`/`XG0`/`YG0`, `AHTAB.CWD=False`, `AHTAB.QUELLE=False`, `AHTAB.EXE=False`; Quelle bitgleich, keine Dateien im fremden CWD, kein Installationsartefakt. **Abbruch:** OpenDialog liefert `False`, `Table1` bleibt bei 8, `ahntab.DB` hashgleich zum Start, keine Dateizuwächse. **Fehler:** nicht vorhandene Quelldatei → `EDBEngineError: Ungültiges Verzeichnis`, `Table1` bleibt bei 8, Quelle bitgleich, keine Dateien im CWD; die bereits angelegte Hilfstabelle `ahntab.DB` bleibt im Datenordner zurück (Hash geändert, Größe unverändert) — das entspricht dem Original: Disassembly `005B1D76..005B1D81` zeigt nur `TDataSet.Close` + `TObject.Free`, kein `DeleteTable`. **Gefundener und behobener B3.4-Restfehler:** vor der Korrektur legte `local := TTable.Create(Self)` die Hilfstabelle ohne `DatabaseName` an; da der Start-CWD-Wechsel entfernt wurde, landeten sechs `ahntab*`-Dateien (`DB`, `MB`, `PX`, `VAL`, `XG0`, `YG0`) im fremden CWD. Mit `local.DatabaseName := gDatenPfad` liegt die Tabelle wieder im Datenordner. Keine produktiven Daten, kein Originalvergleich. |
| M14 | Vollständige Anwendung mit Datenpfad >120 Zeichen aus fremdem CWD starten; Installationsordner schreibgeschützt setzen. Den in `FormCreate` erwarteten CWD-Wechsel in den Datenordner beobachten und vor/nachher Installations-, Fremd-CWD- und Datenordner vergleichen. | Anwendung öffnet Tabellen über den dokumentierten `'.'`-Fallback; erwarteter CWD-Wechsel ist explizit akzeptiert; keine unbeabsichtigten Dateien außerhalb des Datenordners. | **Rekonstruktion geprüft 2026‑12‑06 (M14-Sonde); Originalvergleich und E3-Gesamtnachweis offen.** `%Temp%\opencode\m14_probe`: frische 178‑Datei‑Wegwerfkopie in einem verschachtelten **150‑Zeichen‑Datenpfad**, INI im Installationsordner, leeres fremdes CWD. Der Installer war per Deny-Write-ACE und ReadOnly-Attribut schreibgeschützt; ein direkter Schreibtest wurde verweigert (`INSTALL.SCHREIBTEST=VERWEIGERT`). Die Sonde folgt exakt der DPR-Startreihenfolge (`DatenpfadVorbereiten` → `Application.Initialize`/`SplashZeigen` → 35 `CreateForm`-Aufrufe) und ruft danach `ChristlicheNamenstage1Click` und `FamblHTML` für Person 1 auf. Ergebnis: `PFAD…LAENGE=150`, `CWD.VORHER = CWD.NACH-VORBEREITEN = …\fremdes-cwd`, `CWD.NACH-FORM` = Datenordner (`CWD-IST-DATENORDNER=True`) — genau der dokumentierte und hier akzeptierte `'.'`-Fallback; `KOMPONENTEN=439`, `NETFILEDIR` im Datenordner (`NETFILEDIR-IST-DATENORDNER=True`), `TABLE1=AWD.DB Active=True Recs=8` vor und nach den Schreibaktionen. `chnt.xml` und `fambl.htm` liegen im Datenordner. SHA-256-Vor-/Nachher-Manifeste: **Installation 0 Diffs, fremdes CWD 0 Diffs**, Daten nur `GEAENDERT: chnt.xml` und `GEAENDERT: fambl.htm`. Da der Fallback den CWD in den Datenordner setzt, sind die `CHNT.CWD`/`FAMBL.CWD`-Treffer mit `True` erwartet; der ursprüngliche fremde CWD bleibt unverändert. Kein `Application.Run`-Eventloop, kein GUI-Klicktest, keine Produktivdaten, kein Originalvergleich. |

| W1 | `IAHNDialogDienst` mit Produktionsadapter und striktem Mock; Pilot nur Sicherungsrückfrage und Zieldateiauswahl in `TForm1.datsich`. Kein pauschaler Ersatz anderer `MessageDlg`/`ShowMessage`/`InputQuery`-Aufrufe. | Benannte DUnit-Tests prüfen Adapter-Parameter/Rückgabewerte, Mock-Reihenfolge/-Protokoll und die drei Ablaufentscheidungen ohne BDE und ohne modalen Dialog. | **Abgenommen 2026‑12‑06.** Neue Unit `Units/AHNDialogDienst.pas` (`TDialogAntwort`, `IAHNDialogDienst`, `TDialogDienstVCL`, `TStriktDialogDienstMock`, reine `SicherungsDialogAblauf`-Funktion); `AHNHauptfenster.datsich` nutzt die Dienstgrenze, `SaveDialog1.FileName := ''`, der `005DCD54`-Kommentar und alle Schreib-/Anzeigeschritte bleiben erhalten. 13 neue Fälle in `Tests/TestDialogDienst.pas`: Adapter `IDYES→daJa`, `IDNO→daNein`, `IDCANCEL→daAbbrechen`, Ziel-Parameter/Execute; Mock-Antwortreihenfolge, Protokoll und unerwarteter Aufruf; Ablauf **Nein** (kein SaveDialog, `Anzeigen=True`, `Schreiben=False`), **Ja+Ziel** (`ZielDatei`, `Schreiben=True`, `Anzeigen=True`), **Ja+Abbrechen** (kein Schreiben, kein Anzeigen), **Ja+leerer Name** (kein Schreiben, Anzeigen bleibt wie im Original) und exakte Zielparameter. `tests.cmd`: **106 Tests, 0 Fehler**. Laufzeitbestätigung `%Temp%\opencode\w1_probe`: echter `TForm1.datsich` mit injiziertem Mock auf frischer 178‑Datei‑Wegwerfkopie erzeugt `probe.hej` (2402 B) außerhalb des Datenordners, `Table1=8`, fremdes CWD 0 Diffs; keine Produktivdaten, kein Originalvergleich. |

| W2 | Schmale Sicherungsschnittstelle `IAHNSicherung` mit Produktionsadapter und striktem Mock; Golden-Integrationstest auf frischer Fixture-Kopie mit echtem BDE-Leser und echtem `.hej`-Schreiber. | Bytegenauer Vergleich gegen `Test.hej` mit erster Abweichungsposition; getrenntes Datenmanifest gegen den Start-/Anzeige-Kontrollzustand. Fehlende/abweichende Fixtures sind ein klarer Fehler, niemals ein grüner Fallback. | **Abgenommen 2026‑12‑06.** `Units/AHNSicherung.pas`: `IAHNSicherung`, `TAHNSicherungVCL` (injiziert für die Dauer des Aufrufs einen W1-Mock mit Ja und dem vorgegebenen Ziel, stellt den vorherigen Dialogdienst wieder her) und `TStriktSicherungMock` für reine Flow-Tests. `Tests/Fixtures/M12` enthält 162 Dateien (683259 B, ohne Original-EXE/DLL/`PDOXUSRS.NET`) samt `MANIFEST.md`; `Data.hej`/`Test.hej` je 2370 B, SHA-256 `F6EE40FEFF…`. `Tests/AHNGoldenTests.dpr` (+ `GoldenKontext.pas`, `TestGolden.pas`) kopiert die Fixture in `%TEMP%\AHNGolden_<PID>\daten`, schreibt eine eigene INI, läuft die 35-Formular-Startsequenz aus fremdem CWD, sichert über die Schnittstelle nach `%TEMP%\AHNGolden_<PID>\golden.hej` und stellt die INI danach wieder her. Ergebnis: **2370 Byte, bytegleich zu `Test.hej` (erste Abweichung -1)**, Datenmanifest bis auf die ausgeschlossene BDE-Netzdatei unverändert, `tests.cmd` **4 Golden-Tests/0 Fehler** (zusätzlich 120 Unit-Tests/0 Fehler; mit den W3-Host-Gates insgesamt 8 Golden-Tests/0 Fehler). Keine Produktivdaten, keine Original-EXE, kein Originalvergleich (E1). Die im W2-Auftrag genannte Rekonstruktion der Fixture aus `AHNENWIN_Empty` mit Original-Import wurde nicht nachgeholt; stattdessen ist die Provenienz der direkt aus der Testkopie `AHNENWIN_Test2` stammenden Fixture im `MANIFEST.md` dokumentiert. |
| W3 | Frame-Pilot `TabSheet9`: `TBilderGalerieFrame` mit explizitem Host-Kontext; danach echtes `TForm1`-Host-Gate. | DUnit streamt Frame und Hauptformular aus ihren echten DFMs. Reine Frame-Faelle bleiben BDE-frei; der Hostdialog-/Image1-Fall laeuft im Golden-Rumpf auf einer frischen TEMP-Kopie mit Injizierung des W1-Dialogdienst-Mocks. Ja/Nein/Abbrechen, Dateispiel, `Image1`-Rueckmeldung und originale Dialogparameter sind benannte Gates. | **Abgenommen 2026-12-06 (strukturell und Hostverhalten).** `Units/AHNBilderGalerie.pas` + `Forms/BilderGalerie.dfm` mit 25 Bildslots und sechs Labels; historische Besonderheiten (Scan `a..y`, `Image26`-Verhalten, doppeltes Verstecken von `Image22`, stehenbleibendes `Label95`) per DUnit festgeschrieben. `Tests/TestBilderGalerie.pas`: zehn BDE-freie Faelle. `Tests/TestGalerieHost.pas`: vier Faelle im Golden-Lauf mit echtem `TForm1`, echtem `TabSheet9Show`, `Image2Click` und `Image1`; Mock-Protokoll bestaetigt `Bild 1 und Bild 2 vertauschen ?`, `mtConfirmation`, `[mbYes, mbNo]`, Default 0. `tests.cmd`: 120 Unit-Tests + 8 Golden-Integrationstests, 0 Fehler; StreamCheck 41/41; statische Checks 0/0. Kein visueller Originalvergleich, kein Originalpaarlauf (E1). |
| W3b | W3-Muster auf den naechsten Tab anwenden: `TabSheet5` („Geschwister") als `TGeschwisterFrame` mit eigenem Code und ViewModel auslagern. | DUnit streamt Frame und Host aus den echten DFMs; reine Frame-/ViewModel-Faelle bleiben BDE-frei. Der Golden-Lauf betreibt den echten Tab-Eintritt auf der frischen M12-Kopie. Kein versteckter `Form1`-Zugriff, keine Fachlogikänderung, Adresskommentare und Host-Wrapper bleiben. | **Umgesetzt 2026-12-10.** `Units/AHNGeschwister.pas` + `Forms/Geschwister.dfm` (Label26, StringGrid4, Titelzentrierung, Grid-Ausgabe, Doppelklick-Callback), `Units/AHNGeschwisterVM.pas` (Titel, Ketten, G/H, Zeilen). `Tests/TestGeschwister.pas` (8) und `Tests/TestGeschwisterHost.pas` (2 Golden). `tests.cmd`: 150 Unit-Tests + 10 Golden, 0 Fehler; Build SUCCESS; StreamCheck 42/42. Kein visueller Originalvergleich dieses Tabs; E1 bleibt getrennt. |
| W3c | W3-Muster auf `TabSheet6` („Text") anwenden: `TTextFrame` mit eigenem Code und ViewModel; der Host injiziert die Datenbindung und behaelt den Speicherpfad sowie die adresskompatiblen Wrapper. | Frame ohne `Form1`-Zugriff und ohne `DataModule2`; Golden-Lauf mit echter DFM und M12-Daten. Querverweisende `Form1.DBMemo1`-Zugriffe bleiben unveraendert. | **Umgesetzt 2026-12-10.** `Units/AHNText.pas` + `Forms/Text.dfm` (`Label21`, `DBMemo1`, Titel-Setter, `OnMemoExit`), `Units/AHNTextVM.pas` (Titel-Prioritaet Geburt/Taufe/Tod/Begräbnis). `TabSheet6Enter`/`DBMemo1Exit` als Wrapper, `DBMemo1` als Alias (//408). `Tests/TestText.pas` (5) und `Tests/TestTextHost.pas` (3 Golden). `tests.cmd`: 155 Unit-Tests + 13 Golden, 0 Fehler; Build SUCCESS; StreamCheck 43/43. Kein visueller Originalvergleich; E1 bleibt getrennt. |
| W3d | Such-/Adress-Frames und ViewModels für `TabSheet7` und `TabSheet8`. | DFM-Streaming, Host-Gates und BDE-Bindung auf der M12-Kopie; Offset-Aliase bleiben erhalten. | **Umgesetzt; Such-Frame vereinfacht 2026-12-13.** Suche: `grdSuchtreffer`, `lblSuchTitel`, lokale `dscSuche`, vorhandenes `Table9` einmal gebunden, `ViewModels/AHNSucheVM.pas`, senderloses `ISucheAktionen`; Adresse bleibt beim zuvor abgenommenen Stand. Aktuell: 241 DUnit + 36 Golden, Build SUCCESS, StreamCheck 47/47; Such-Coverage 17/17 Frame, 30/30 VM, 5/5 Verdrahtung, 3/3 Titel; keine visuelle Originalabnahme.
| W3e–W3g | Such-Fokus-/Titel-/DataSource-/Doppelklick-Ereigniskette schrittweise einführen. | Historische Zwischenschritte, nicht das aktuelle Zielmuster für diesen Frame. | **Historisch; Suchkette am 2026-12-13 entfernt.** Siehe [aktuellen Such-Frame-Nachweis](#folgeumbau-such-frame). `AHNSucheSignale.pas` und `AHNSucheVerdrahtung.pas` wurden gelöscht. |
| W3h | Letzte direkte Host-Zugriffe auf den Adress-View (`SetzeTitel`, `OnOrtExit`) entfernen; Host kennt kein ViewModel mehr. | Host meldet Name/Vorname auf eigener Titel-Liste; VM baut Originaltitel und meldet Aktion; View setzt `Label78.Caption` selbst; Ort-Exit geht View -> VM -> Host mit der Kombo als Sender. DataSource1/DataField-Injektion bleibt beim Host. Verdrahtung nur in `AHNAdresseVerdrahtung.pas`. | **Umgesetzt 2026-12-11.** `Units/AHNAdresseSignale.pas` mit `TAdresseTitelListe`/`TAdresseTextListe`/`TAdresseOrtExitListe`; `TForm1.FAdresseTitel`/`MeldeAdresseTitel`; VM mit `AbonniereTitel`/`AbonniereOrtExit`/`AktionTexte`/`AktionOrtExits`; Frame mit `OrtExitEreignisse`/`ViewTitelAusfuehren`. `tests.cmd`: 176 Unit-Tests + 19 Golden, 0 Fehler; Build SUCCESS; StreamCheck 45/45 (TForm1 weiter 377 Komponenten). Kein visueller Originalvergleich; E1 bleibt getrennt. |
| W3i | Letzte direkte Host-Zugriffe auf den Text-View (`SetzeTitel`, `OnMemoExit`) beseitigen; auch der statische `TTextViewModel.Titel`-Aufruf soll aus dem Host verschwinden. | Host meldet die sechs Titel-Rohdaten auf eigener Liste; VM baut Originaltitel (Trim-Pruefung, Rohwert-Ausgabe), View setzt `Label21.Caption` selbst; Memo-Exit zurueck View -> VM -> Host mit dem Memo als Sender. DBMemo1-Injektion und -Alias bleiben beim Host. Verdrahtung nur in `AHNTextVerdrahtung.pas`. | **Umgesetzt 2026-12-11.** `Units/AHNTextSignale.pas` mit `TTextTitelListe`/`TTextTextListe`/`TTextMemoExitListe`; `TForm1.FTextTitel`/`MeldeTextTitel`; VM mit `AbonniereTitel`/`AbonniereMemoExit` und zwei Aktionslisten; Frame mit `MemoExitEreignisse`/`ViewTitelAusfuehren`; `TextMemoVerlassen` wurde published, um die neutrale Verdrahtung zu ermoeglichen. `tests.cmd`: **179 Unit-Tests + 20 Golden, 0 Fehler** (vier neue/veraenderte Faelle in `TestText.pas`; Golden-Gate um eine Fall mit Live-Probe ergaenzt). Build SUCCESS; StreamCheck 45/45 (TForm1 weiter 377 Komponenten). Kein visueller Originalvergleich; E1 bleibt getrennt. |
| W3j | Titel, Zeilen, Leerung und Geometrie des Geschwister-Views bleiben als Host -> Ereignis -> ViewModel -> Aktion -> View gekettet; den Doppelklick direkt und senderlos ueber ein Fachinterface fuehren. | `IGeschwisterAktionen.GeschwisterAuswaehlen(Integer)`; der Frame behaelt die Originalfilterregel `Zelle > ' '`, die VM-Doppelklick-/PersonOeffnen-Listen entfallen. Der Host behaelt `GeschwisterPersonOeffnen(Sender, Nummer)` als Kompatibilitaetspfad. | **Folgeumbau umgesetzt 2026-12-13.** Acht Listen in `AHNGeschwisterSignale.pas` (vorher zehn); `AHNGeschwisterVerdrahtung` verbindet nur noch Titel/Zeilen/Leerung/Geometrie und setzt das Host-Interface direkt am Frame. `TestGeschwister` prueft Nummernfilter und Integer-Aufruf ohne Sender; Golden-Test prueft Interface-Injektion und echten Aufruf bis `FindKey`/Tabwechsel. Urspruengliche Abnahme: 185 DUnit + 23 Golden; Folgeumbau: **234 DUnit + 38 Golden**, Build SUCCESS, StreamCheck 47/47, `checkimpl.py` 0 und nur der bekannte `UpDown1Click`-Befund in `checkevents.py`. Kein visueller Originalvergleich; E1 getrennt. |
| W3k | Bildergalerie (`TabSheet9`) auf die Kette Host -> Ereignis -> ViewModel -> Aktion -> View umstellen, einschliesslich der Boolean-Rueckfrage; Host kennt kein VM, VM kennt keinen View. | Neutrale `Units/AHNBilderGalerieSignale.pas` mit neun Listen, `TBilderGalerieBild`/`TBilderGalerieAuswahl`/`TBilderGalerieTausch` und der Boolean-Funktion `TBilderGalerieFrageEreignis`; Host meldet Kontext/Verlassen, VM baut Scan a..y, Ueberschrift, Auswahl und Tauschreihenfolge, View fuehrt Label/Bilder/Leeren/Tausch aus; Verdrahtung nur in `AHNBilderGalerieVerdrahtung.pas`. | **Umgesetzt 2026-12-12.** `TBilderGalerieViewModel`, `TForm1.FGalerieKontext`/`FGalerieVerlassen` + `MeldeGalerieKontext`/`MeldeGalerieVerlassen`, `VerdrahteBilderGalerieFrame` in `FormCreate`; `GalerieTauschBestaetigen`/`GalerieTauschAbgeschlossen` publiziert und auf den VM-Listen abonniert; `Image22` doppelt versteckt, `Image26` originalgetreu, `bild_entf`/`bmpjpg1Click` bleiben in der View. `tests.cmd`: **191 Unit-Tests + 23 Golden, 0 Fehler** (`TestBilderGalerieVM.pas` mit sechs Faellen, `TestBilderGalerie.pas`/`TestGalerieHost.pas` auf VM-Kette umgestellt); Build SUCCESS; StreamCheck 45/45 (TForm1 weiter 377 Komponenten); statische Checks 0/0 (nur `UpDown1Click`). Kein visueller Originalvergleich; E1 bleibt getrennt. |
| W3l – Auswahl-Frame-Folgeumbau | Die Listenkette des Inline-Auswahl-Tabs durch direkten Frame-Aufruf und einen senderlosen Fachvertrag vereinfachen; Inline-Panel und `Form3`-Ausnahme erhalten. | `dscAuswahl` lokal im DFM, an bestehendes `Table9` gebunden; Suchregeln bleiben pure Funktionen; BDE-Handler unveraendert hinter `IAuswahlAktionen`; keine Produktivdaten. | **Abgenommen 2026-12-13.** `AHNAuswahlSignale.pas`/`AHNAuswahlVerdrahtung.pas` und der Event-VM-Lebenszyklus entfernt. `AuswahlAktivieren` leert Felder, setzt Fokus und refresht lokal; Suche, Doppelklick/Enter, Buchstabennavigation und Escape laufen ueber `IAuswahlAktionen`. `AHNAuswahlVM.pas` liegt unter `ViewModels/` und behaelt `SuchauftragAus`/`Namensteil`. `Form3` bleibt fuer andere Modal-Aufrufer unveraendert. Legacy-Handler-Signaturen bleiben als Adapter. `TestAuswahl.pas` (8), `TestAuswahlVM.pas` (7), `TestAuswahlHost.pas` (5); 236 DUnit + 36 Golden, Build SUCCESS, StreamCheck 47/47. Kein visueller Originalvergleich; E1 bleibt getrennt. |
| W3m – Ehe-Frame-Exit-Folgeumbau | Sechs Feld-Exit-Ketten ueber VM-/Host-Listen beseitigen, ohne die Ehe-Datenregeln, Partnerauswahl oder Legacy-Handler zu veraendern. | Senderloser Vertrag `IEheAktionen.EheFeldVerlassen`; fachliche Auswahl der sechs Orts-/Quellenfelder statt Sender; DFM-Handler, `Table5`-Bindung und Host-Wrapper erhalten. | **Abgenommen 2026-12-13.** `TEheAktionListe`, VM-Exit-Abonnements und Verdrahtungseintraege entfernt. `TestEheFrame` prueft alle zehn senderlosen Exit-Arten gegen Mock; Golden-Hostgate prueft Interface-Implementierung, alle Exit-Enum-Zweige, Titel-/Zeilenlisten, bestehende Partner- und Schreibpfade. Build SUCCESS, 235 DUnit + 37 Golden, StreamCheck 47/47; `checkimpl.py` 0, `checkevents.py` nur bekannter `UpDown1Click`-Befund. Kein visueller Originalvergleich.

| O3 | Komponentenbezeichner schrittweise nach `Architecture.md` verbessern; mechanische Renames von Logikaenderungen trennen. | Pascal, DFM und qualifizierte Fremdreferenzen gemeinsam umbenennen. Komponentenbezogene Eventnamen werden seit 2026-12-08 nach dem Elementnamen vergeben (`lstOrteClick`, `btnSuchenClick`), formularbezogene Events und Offset-/Adresskommentare bleiben unveraendert; ein benannter DUnit-Gate streamt das echte DFM und weist alte Namen zurueck. | **Abgenommen 2026-12-08: Pilot `Unit14`/`Ortsliste` sowie die vier benachbarten Listenformulare `Unit28`, `Unit36`, `Unit39`, `Unit29`.** Sechs Properties nach Typpraefix/Semantik umbenannt (`bbtFertig`, `shpTrennlinie`, `btnSuchen`, `chkGenau`, `lstOrte`, `btnSpeichern`), inklusive `ActiveControl` und den `Form14.ListBox1`-Referenzen in drei weiteren Units. Die vier Listenformulare nutzen `lstNamen`, `lstBerufe`, `lstHofnamen`, `lstQuellen`; bei `Form29`/`Quellenliste` ist `Fertig` ein `TSpeedButton` (`sbtFertig`) und das Paar `Button2`/`Button1` ist vertauscht (Suchen/Speichern) - benannt nach den DFM-Captions. Die drei Umbenennen-Dialoge `Unit34`/`Unit37`/`Unit40` sind ebenfalls mechanisch umbenannt (acht Properties je Dialog, u.a. `bbtAbbruch`, `bbtFertig`, `edtNeuerBeruf`, `shpTrennlinieOben`/`shpTrennlinieUnten`); die qualifizierten Zugriffe der aufrufenden Listenformulare wurden mitgezogen. Wichtig: ein Caption-Literal `Caption = 'Label3'` war initially mitbetroffen und wurde vom Gate erkannt und wiederhergestellt - Captions bleiben unveraendert. Sechs weitere kleine Dialoge sind ebenfalls mechanisch umbenannt; die fremdqualifizierten Zugriffe `Form3.Edit1`, `Form4.RadioButton1`/`RadioButton2` und `Form26.RadioButton1`/`RadioButton2`/`RadioButton3` in `AHNHauptfenster.pas`/`AHNImportExport.pas` wurden mitgezogen, waehrend `Form27.Edit1` und `Form1.SaveDialog1` ausdruecklich unberuehrt blieben. Caption-Literale und historische Kommentare wurden beim Ersatz ausgenommen. `Tests/TestKomponentenNamen.pas`: siebzehn Faelle (inklusive `TestEventnamenFolgenElementnamen` fuer alle 18 DFMs), registriert in `AHNTests.dpr`/`tests.cmd`. `tests.cmd` heute 166 Unit-Tests + 19 Golden-Tests, 0 Fehler; StreamCheck 45/45; statische Checks 0/0 (nur der bekannte `UpDown1Click`-False-Positive). E1 ist seit 2026-12-09 fuer beide Kalender und das Familienblatt nachgewiesen (siehe Tabelle „Zu beseitigende Abweichungen"); die uebrigen zwei Bereiche (Vorf./Nachf. Grafik I/II, GEDCOM) bleiben offen. |

### W3n – Bearbeiten und Details als Frames

`TestPersonenTabsHost` prüft in sieben Golden-Fällen auf der M12-Kopie den
DFM-Einbau, die Control-Aliase, die Popupmenüs, je eine lokale
Personen-DataSource auf dem bestehenden `Table1`, Tab-Ereignisse/-Reihenfolge
ausgewählte bestehende Handler einschließlich `DBEdit69.OnChange` sowie den
Abbruchpfad des flüchtigen Details-Entwurfs. `TestPersonenEntwurf` prüft
Beziehungsmodell, Schema, Validierung und Auftragssnapshot. StreamCheck lädt
beide Frame-DFMs separat (75 bzw. 85 Komponenten) und das Hauptformular
(187 statt 341 Komponenten). Aktueller Gate-Lauf: 245 DUnit + 45 Golden,
Build erfolgreich,
StreamCheck 49/49, `checkimpl.py` 0 und nur der bekannte
`UpDown1Click`-Befund in `checkevents.py`. Kein visueller Originalvergleich.

## Zu beseitigende Abweichungen (E1-Abnahme, Nutzerentscheidung 2026-12-08)

Die folgenden Bereiche sind **ungewollte Abweichungen**; Gleichheit mit dem Original ist Abnahmekriterium und kein akzeptierter Unterschied. Ein DUnit-Erfolg, ein Build oder eine DFM-Prüfung ersetzt den Originalvergleich nicht (siehe Einleitung).

| Bereich | Status | Vorhandene Belege / offener Schritt |
|---|---|---|
| Französischer Revolutionskalender (Unit7) | **Behoben (E1-Paarlauf 2026-12-09)** | Original `TForm7` 1546×897 (bei 2560 px Bildschirmbreite), Rekonstruktion 136×83. IDR-Listing `Unit7.pas` 005CF100/005CF107 belegt `ScaleBy(Screen.Width, 640)`, Rekonstruktion hatte `ScaleBy(640, Screen.Width)`. Korrektur plus zwei Gate-Fälle; nach dem Rebuild exakt 1546×897 und deckungsgleiche Sicht (native Combo-Pfeildarstellung minimal anders). |
| Gregorianischer Kalender (Unit6) | **Behoben (E1-Paarlauf 2026-12-09)** | Original-EXE `C:\ProgramData\AHNENWIN_Muster\AHNWIN51.exe` (SHA `817C1B1B…`) gegen frisch gebaute Rekonstruktion auf getrennten Wegwerfkopien von `C:\ProgramData\AHNENWIN_Test2`. Befund: `TForm6` war 487×380 statt 757×578; IDR-Listing `Unit6.pas` 005CDB00/005CDB05 belegt `ScaleBy(800, 640)`, Rekonstruktion hatte `ScaleBy(640, 800)`. Korrektur plus Gate `Tests/TestKalender.pas` (zwei Fälle); nach dem Rebuild deckungsgleiche Fenstergeometrie und Zellsicht. |
| Familienblatt (Unit1/17/32) | **Behoben (E1-Paarlauf 2026-12-09)** | Frische Paarläufe mit Menü `Familienblatt HTML` (ID 55) und `Fertig` erzeugten 1100 vs. 1180 Byte. Drei Abweichungen nach IDR `Unit1.pas`: Namenszeile ohne `ucase` und mit doppeltem Leerzeichen (005F5A94/005F5AD0), Taufpaten ohne CheckBox4 (005F60AF), Kommentar ohne CheckBox3 (005F661E). Nach der Korrektur 1100/1100 Byte und nach Normalisierung des stylesheet-Pfads bytegleich. Gate `Tests/TestFamilienblatt.pas`. |
| Vorfahrengrafik I und II (Unit13) | Offen | `Recon-Notizen.md` L143 (Root-Merker `gIntReserve133`), `Restplan.md` `Vorf_erm1`/`vorf_erm2`; GUI-Laufzeitvergleich ausstehend. |
| Nachfahrengrafik I und II (Unit13) | Offen | `Restplan.md` `nachf_neu`/`nz1`; GUI-Laufzeitvergleich ausstehend. |
| GEDCOM-Import und -Export (Unit3/26/27) | Offen | M10/M13/Sonden und `Recon-Notizen.md` L140-142 belegen Rekonstruktionsläufe, aber keinen Originalvergleich; vom Nutzer als nicht funktionierend bezeichnet. Ein begrenzter Familienimport ist inzwischen abgesichert (siehe unten); vollständige Kompatibilität und Originalverhalten bleiben offen. |

### GEDCOM-Geschlecht und Familienverknüpfung (2026-12-18)

- In `gedein_5` war die `Pos`-Suche bei `1 SEX` vertauscht: einzelne Werte wie `M` und `F` wurden nicht erkannt. `GedcomGeschlecht` übernimmt jetzt `M`, `F`/`W` und `X`/`U` unabhängig von Groß- und Kleinschreibung; unbekannte Werte belassen den bisherigen Inhalt.
- `TestGedcomPersonStartKopie` prüft die Zuordnung. `TestGedcomImport` ruft den echten Import auf der vorhandenen BDE-Wegwerfkopie auf: drei synthetische Personen, eine Familie, Anfügen an bestehende Daten. Er prüft Geschlechter, beide Elternnummern, beide Partnereinträge und das Entfernen von `fsc.DB`. Die regulären Importdialoge werden automatisiert beantwortet; die Zusammenfassung kann kurz sichtbar sein.
- `build.cmd`: erfolgreich; `tests.cmd`: **418 Unit-Tests, 111 Golden-Tests und ein Import-Integrationstest bestanden**. Ein erster Lauf hatte einen Fehler im nicht zum Import gehörenden visuellen Text-Hinweis-Test; beim erneuten vollständigen Lauf bestand er.
- Dieser Test deckt nur eine kleine ANSI-Datei mit `FAMS`/`FAMC` ab. Weitere GEDCOM-Varianten, fehlerhafte Dateien, Wiederherstellung nach Importfehlern, Export und Originalvergleich sind nicht nachgewiesen. Vor realen Importen Daten sichern; keine Aussage über allgemeine Importtauglichkeit.

### Musterdatei: hierarchische GEDCOM-Zuordnung (Stand 2026-12-22)

- Die vom Nutzer benannte `Muster_GEDCOM_UTF-8.ged` (SHA-256 `AF7C40324776A707815A43D38BFDEFCEE4A3F7264D4F9D279D7C30593E1582CD`) enthält 37 Personen und 18 Familien. Der Test verwendet die Datei direkt und verändert sie nicht; importiert wird ausschließlich in eine frische M12-Wegwerfkopie.
- `FAMS`-Verweise werden nach dem vollständigen Personendatensatz aufgelöst, sodass eine nachfolgende `SEX`-Zeile berücksichtigt wird. Der frühere I3-Befund (Geburtsort ` Bayern, Deutschland` statt `München`) ist behoben; der aktuelle Muster-BDE-Test prüft I3s Geburtsjahr, Geburtsort sowie leiblichen Vater und Mutter.
- Familienereignisse werden anhand ihrer direkten Unterstruktur gelesen. Der Test prüft F1s standesamtliche und kirchliche Trauung trotz `TYPE` nach `DATE`. I6s leibliche Eltern aus F6 und seine getrennten Adoptiveltern aus F7/F8 (`PEDI birth`/`adopted`) werden ebenfalls unabhängig geprüft.
- Die Musterprüfung kontrolliert außerdem weitere Personenfelder und Namen, referenzierte Ortsdetails, F4-Familienadressen, Partnerdatensätze sowie die Übernahme der 37 Personen. Sie prüft, dass aufgelöste GEDCOM-UIDs nicht als interne Referenzen im Kommentar zurückbleiben und dass `fsc.DB` entfernt wird.
- Gezielter Lauf: `AHN_GEDCOM_NUR_MUSTER=1` und `AHN_GEDCOM_MUSTER` auf den vollständigen Dateipfad setzen und `build\golden\AHNGoldenTests.exe` ausführen. Zuletzt bestanden: `tests.cmd` mit 574 Unit-, 194 Golden- und 10 GEDCOM-BDE-Tests; auch der Muster-Speziallauf bestand.
- Dies ist eine breite Regression für die konkret abgebildeten Musterinhalte, aber kein vollständiger GEDCOM-Konformitäts- oder verlustfreier Rundlauf. Nicht unterstützte Tags und Medien werden nicht automatisch vollständig in Fachfelder übernommen; Protokoll und sichtbare Kommentare sind weiterhin zu prüfen. UTF-8-Zeichen, die BDEs ANSI-Codepage nicht darstellen kann, erfordern die ausdrückliche Importbestätigung. Vor Produktivimporten ist eine Sicherung erforderlich.

### Ersatz durch zweistufige GEDCOM-Pipeline (2026-12-18)

- `Units/AHNGedcomBaum.pas` liest GEDCOM vollständig leveltreu ein. Nodes enthalten Level, Tag, Kennung, Wert, Eltern und Kinder; Sprünge über fehlende Level, ungültige Zeilen, leere Dateien und doppelte Kennungen werden nicht als gültiger Baum akzeptiert. BDS 3 wandelt UTF-8 weiterhin in ANSI um; unter XE bewahren Baum und Modell Unicode bis zur Datenbankgrenze. `Tests/TestGedcomBaum.pas` prüft Hierarchie, Referenzen als Wert, `CONT`/`CONC`, fehlerhafte Level und unter XE Unicode außerhalb der lokalen Codepage.
- `Units/AHNGedcomModell.pas` ist die Trennstufe zum Datenmodell. Personen, Familien, `FAMS`/`FAMC`, `PEDI`, mehrfach auftretende Ereignisse und deren direkte `DATE`/`PLAC`/`TYPE`-Kinder werden ohne globalen Ereigniszustand aufgelöst. Test für die Musterdatei: **37 Personen, 18 Familien, I6 mit drei getrennten Familienbezügen, F1 mit Verlobung und zwei unterschiedlichen Trauungsarten**.
- `Units/AHNGedcomBDEImport.pas` ist der nachgelagerte Tabellenadapter. Der bestehende zeilenweise `gedein_5`-Algorithmus ist aus dem UI-Pfad entfernt und liegt nur noch als unaufgerufene `gedein_5_legacy`-Methode vor. Der Adapter fügt Personen an, löst Kennungen auf, schreibt Geburts-/Tauf-/Sterbe-/Bestattungsdaten, Ort, Beruf, Religion, zwei Partnerdatensätze sowie leibliche Eltern und Adoptionen.
- Der Adapter stellt nach dem Import die Master-Detail-Bindung der Ehetabelle wieder her. `REFN` wird als IDNR übernommen (maximal 10 Zeichen); ein längerer oder weiterer Wert und seine Unterfelder bleiben zusätzlich im Personenkommentar.
- Pro Person wird ein Adoptivvater und eine Adoptivmutter in `ADP.DB` und `Kistat` gespeichert. `ADOP/FAMC/ADOP HUSB`, `WIFE` und `BOTH` unterscheiden die betroffenen Elternteile; ohne Rollenangabe werden die Eltern der als adoptiert markierten Familie verwendet. Weitere unterschiedliche Adoptiveltern werden als Hinweis im Kommentar festgehalten. Der frühere BDE-Indexfehler beim Adoptionszugriff wurde durch einen indexfreien Scan ersetzt.
- Integration auf frischer M12-Wegwerfkopie mit `Muster_GEDCOM_UTF-8.ged`: 37 Personen, getrennte Eltern und Partnerschaften sowie für I6 der Adoptivvater aus F7 und die Adoptivmutter aus F8 geprüft. Testaufruf mit `AHN_GEDCOM_NUR_MUSTER=1` und `AHN_GEDCOM_MUSTER=<Pfad>` bei `build\golden\AHNGoldenTests.exe`.
- Verifikation: `tests.cmd` vollständig bestanden (**424 DUnit-Tests, 111 Golden-Tests, 1 GEDCOM-BDE-Integrationstest**). Der Muster-GEDCOM-Speziallauf ist zusätzlich grün. Damit ist die Pipeline gegen die vorhandene Regression abgeriegelt; die fachliche Abdeckung des BDE-Adapters bleibt wie unten beschrieben unvollständig.
- Der BDE-Adapter ist weiterhin **nicht vollständig**: Noch nicht auf eigene Felder abgebildete Objekte/Fakten werden teils nur als Hinweise gezählt oder im Kommentar bewahrt. Header, Medien, Namenstypen, alle Zusatzattribute und der vollständige GEDCOM-Export-Rundlauf sind nicht umfassend abgedeckt. Quellen- und Fehler-Rollback-Verarbeitung sind inzwischen integriert und auf Wegwerfkopien geprüft; ein produktiver Import erfordert weiterhin Sicherung und anschließende Kontrolle des Importprotokolls.

### GEDCOM-Datumsmodifikatoren

- Für die bisher abgebildeten Personen- und Familienereignisse werden `BEF`, `AFT`, `ABT`, `CAL`, `EST` als `vo`, `na`, `um`, `er`, `gs` im zweistelligen AW51-Tagesfeld gespeichert. Ein konkreter Tag geht dabei aus dem Datumsfeld verloren; der vollständige GEDCOM-Wert wird im Personenkommentar mit Kennung und Ereignis festgehalten. Bei Familienereignissen erhalten beide Partner den Hinweis.
- `FROM` und `FROM … TO …` werden mit der ersten Datumsgrenze als `ab` gespeichert; `BET … AND …` näherungsweise als `na`. Ein konkreter Tag und die zweite Grenze entfallen dabei aus den Datumsfeldern. `na`/`AFT` ist nicht bedeutungsgleich mit der inklusiven unteren `BET`-Grenze; deshalb wird bei jeder dieser Angaben der vollständige Originalwert im Personenkommentar gespeichert und im Abschlussdialog gezählt. Bei Familienereignissen erhalten beide Partner den Hinweis. Das Dropdown bietet `ab` ebenfalls an.
- `INT`, andere Kalender sowie ungültige und unbekannte Datumsformen bleiben ohne Datumsfeldabbildung im Kommentar erhalten. Dies gilt nur für die bereits auf Tabellenfelder abgebildeten Ereignisse und Familien mit zwei zugeordneten Partnern; insbesondere die Zeitangaben bisher nicht abgebildeter Ereignisse wie `EDUC`, `RESI` und `OCCU` werden hierdurch nicht importiert.
- Der Export `AHNHelpers.GedcomDatum` schreibt `vo` als `BEF`, `na` als `AFT`, `ab` als `FROM`, `um`/`ca` als `ABT`, `er` als `CAL` und `gs` als `EST`, bei vorhandenem Monat mit Monat und Jahr, sonst mit Jahr. Er rekonstruiert weder den ausgelassenen Tag noch die zweite Zeitgrenze oder `INT` aus dem Kommentar als `DATE`. Personen- und Familienexport schreiben Datum nur bei gefülltem Jahr. Bei den bisherigen Kürzeln kann der numerische Monat `00` eine leere Ausgabe ergeben; nicht erkannte Kürzel sowie unvollständige Daten sind im Altformatter nicht zuverlässig als GEDCOM-Datum darstellbar.
- Die DUnit-Tests prüfen die Zuordnungen und den Formatierer, Teildaten, ungültige Formen und den Tagverlust. Der BDE-Integrationstest prüft Personen-, Familien- und Kommentarwerte auf einer Wegwerfkopie. `tests.cmd` bestand mit **427 Unit- und 111 Golden-Tests sowie einem GEDCOM-Integrationstest**; `build.cmd` erzeugte den Produktbuild erfolgreich. Dies ist kein verlustfreier GEDCOM-Rundlauf und keine Freigabe des gesamten Imports.

### GEDCOM-Personenfakten im Kommentar

- Direkte Personenfelder `UID`/`_UID`, `CHAN` und `TITL` werden am Kommentar-Anfang als neutrale `!UID:`, `!Letzte Aenderung:` und `!Titel:` gespeichert; jede Zeile des Blocks beginnt mit `!`. Wiederholte Einträge bleiben getrennt, untergeordnete Felder eingerückt erhalten. `CONT` und `CONC` werden beim Text zusammengefügt. Nur direkte Kinder von `INDI` werden so behandelt, nicht etwa der Titel einer Quelle. Die früheren `!GEDCOM`-Bezeichnungen bleiben lesbar und werden erst beim regulären Speichern des betreffenden Datensatzes normalisiert, ohne Massenmigration.
- Der erste nichtleere `PROP`-Wert kommt in `Hausname` (Hofname/Besitz, maximal 70 Zeichen). Bei längeren oder mehrzeiligen Werten bleibt der vollständige Wert im Kommentar; weitere `PROP`-Einträge und Unterangaben werden dort ebenfalls bewahrt und im Abschlussdialog als nicht vollständig abgebildet gezählt.
- Der Text-Tab blendet den zusammenhängenden `!`-Präfix aus und bewahrt ihn beim Speichern. Der Detail-Tab bearbeitet Titel einzeilig, mit Semikolon getrennten Titeln; ein Semikolon im Titel wird als `\;` geschrieben. Unterfelder und weitere virtuelle Zeilen bleiben bei der Bearbeitung erhalten. Neue Personen erhalten eine GUID-UID, und der Änderungszeitpunkt wird bei geänderten Personenfeldern aktualisiert. Der GEDCOM-Import bewahrt Datum und Uhrzeit auch einzeln; nur wenn beide fehlen oder leer sind, wird der aktuelle Zeitpunkt verwendet. Für bestehende Datensätze ohne `!`-Format werden alte Kommentarzeilen nicht automatisch versteckt oder umgeschrieben.
- Neue virtuelle Blöcke werden auch bei einem abschließenden Kommentar ohne Zeilenumbruch sauber getrennt. Bereits fehlerhaft zusammengefügte Altblöcke werden nicht automatisch repariert. Die vier alten, nur für den Bildschirmdruck vorgesehenen Orts-Textfelder im Bearbeiten-Tab wurden entfernt; die datenverbundenen Ortsfelder bleiben erhalten.
- Die automatischen Felder werden für Tabellen `tblPersonen`, `tblPersonen6` und `tblPersonen7` gepflegt. Vergleich vor/nach einer Bearbeitung ignoriert Grafikfelder; Änderungen an einem Bild allein aktualisieren daher `CHAN` nicht. Der vorhandene Export rekonstruiert die versteckten Zeilen nicht als GEDCOM-Tags und kann sie als allgemeine Notizen ausgeben, sofern Texte nicht ausgeschlossen werden; `PROP` wird nicht aus ihnen rekonstruiert. Andere Fakten und der übrige Import bleiben unvollständig.
- `tests.cmd` bestand mit **429 Unit- und 111 Golden-Tests sowie einem GEDCOM-BDE-Integrationstest**. Ein zusätzlicher Musterdatei-Lauf auf einer Wegwerfkopie prüfte UID (I1), Titel (I5/I31/I32), `CHAN` mit Uhrzeit (I10) und Besitz (I31/I32). `build.cmd` erzeugte den Produktbuild erfolgreich.

### Druckausgabe und vollständige Sicherung

- Familienblatt (auch HTML), Vor-/Nachfahrenlisten und OFB geben als Kommentar nur den sichtbaren Text aus. Ein als `\!` gespeichertes führendes Ausrufezeichen erscheint wieder als `!`. Verborgene Ereignis-, Quellen- und GEDCOM-Daten werden nicht als Text gedruckt.
- Personentitel erscheinen unabhängig von der Textoption als `Titel: ...`; UID und Änderungszeitpunkt können in den jeweiligen Parameterdialogen getrennt angewählt werden. Die Auswahl ist zunächst aus; „alle markieren“ und „alle löschen“ schließen beide ein. Listen und Familienblatt berücksichtigen die jeweilige Person, das OFB auch Partner und Kinder.
- Die `.hej`-Sicherung bleibt dagegen vollständig: Ein BDE-Integrationstest prüft Titel, UID, Änderungszeitpunkt, sonstige verborgene Angaben und den sichtbaren Originaltext in der geschriebenen Datei. Der Golden-Vergleich der unveränderten Fixture bleibt bytegleich.
- Die konkret gemeldete OFB-Überschrift wird als `Überschrift` angezeigt. Der Regressionstest kontrolliert den Text im geöffneten Dialog.
- `tests.cmd`: **443 Unit- und 115 Golden-Tests sowie ein synthetischer GEDCOM-BDE-Test**; die Muster-GEDCOM wurde zusätzlich auf einer frischen Wegwerfkopie geprüft. `build.cmd` erzeugt weiterhin den getesteten BDS-3-Build.
- Der pixelbasierte UI-Test `TestTextHintsZeichnenOhneDatenZuAendern` schlug bei einem Lauf fehl und bestand beim Wiederholen; seine Bildschirmprüfung ist damit nicht zuverlässig reproduzierbar.

### Änderungszeit beim Laden

- Die Anzeige einer Person berechnet weiterhin das Alter, behandelt diese interne Berechnung aber nicht als Benutzeränderung. Bereits begonnene tatsächliche Änderungen werden vorher regulär gespeichert und aktualisieren die Änderungszeit.
- Die Altersberechnung liegt jetzt in `TAHNWinModel`; das Datenmodul übernimmt Lesen und Speichern des Alters sowohl bei der Personenanzeige als auch nach Änderungen an den Geburts-, Tauf- und Sterbedaten. 449 BDS-3-Unit-Tests und die fokussierten GEDCOM-BDE-Tests bestanden, einschließlich Altersfeld und Erhalt der Änderungszeit.
- Auch die Wochentagsanzeige liest ihre Personen- und Ehedaten nun über `TDataModule2`; `TAHNWinModel` berechnet den Wochentag. Die semantisch benannten Wochentagslabels werden durch ihre Frames aktualisiert. Die zwölf Datums-Exits des Bearbeiten-Frames behandeln Anzeige und Datumsmeldung selbst und rufen Datenoperationen über injizierte Methoden auf; die Ereignisse der anderen Tabs verbleiben vorerst im Hauptfenster.
- Die drei Ehe-Datums-Exits aktualisieren Wochentag und Datumsprüfung nun im `TEheFrame`; das Datenmodul liefert den Wochentag per injizierter Abfrage. `IEheAktionen` wird dadurch nur noch für Verbindungs-, Orts- und Quellen-Exits verwendet.
- `TestBearbeitenDatumEreignisse` prüft alle zwölf Bindungen, die Ereignisreihenfolge und die ID-Übernahme bei vorhandenem bzw. leerem Geburtsmonat; der GEDCOM-BDE-Test prüft den Geburts-Exit mit dem tatsächlich verdrahteten Datenmodul.
- `TestDatumsExitsAktualisierenWochentagImFrame` prueft die drei Ehe-Exits und ihr Frame-Label; `TestWochentagsabfrageImFrame` prueft die Datenmodulbindung auf der BDE-Wegwerfkopie.
- Aktueller Lauf: 451 BDS-3-Unit-Tests, 117 Golden-Tests und 8 GEDCOM-BDE-Tests bestanden; Anwendungsbuild erfolgreich. `checkimpl` meldet 0 Abweichungen; `checkevents` meldet zwei andere Bindungen (`pagWert1MouseMove`, `grdSuchtrefferKeyDown`).
- Lesen der Personenkopfdaten sowie das Sichern/Wiederherstellen des aktuellen Personenzeigers und der höchsten Nummer liegen ebenfalls im Datenmodul; das Hauptfenster setzt die Controls und verwaltet seine angezeigte Personennummer.
- GEDCOM-Import und `.hej`-Wiederherstellung verwenden einen geschachtelten, auch bei Fehlern beendeten Lademodus. Vorhandene Änderungszeiten bleiben erhalten; beim GEDCOM-Import wird eine fehlende Zeit weiterhin neu gesetzt. Eine Sicherung ohne Änderungszeit erhält bei der Wiederherstellung keine neue Zeit.
- Beim Lesen von `.hej` wird das einleitende Kommentar-Trennzeichen nicht mehr als zusätzliche Leerzeile übernommen. Ein leerer Sicherungskommentar ersetzt auch bei der ersten Person einen vorhandenen Kommentar.
- BDS-3-Integrationstests auf Wegwerfkopien prüfen GEDCOM-Zeit nach der Anzeige und echte Bearbeitung, Sicherungszeiten beim Bearbeiten und Einfügen, fehlende Zeiten, leere Kommentare sowie `Einträge` im Importdialog. Die Musterdatei wurde zusätzlich einschließlich Anzeige von I10 geprüft; der BDS-3-Anwendungsbuild gelang. Bereits früher überschriebene Zeitpunkte können daraus nicht wiederhergestellt werden.

### BDS 3 und spätere UTF-8-Umstellung

- Für die aktuelle Programmversion bleibt BDS 3 die Basis. Ein Umstieg auf XE und eine zwischenzeitliche Umstellung der Anwendung auf UTF-16 sind nicht vorgesehen. Die einheitliche UTF-8-Kodierung außerhalb des Datenmoduls ist für eine spätere Lazarus-Version vorgesehen; Benutzertexte müssen dabei höchstens den lokalen ANSI-Zeichenraum abdecken. Datenmodul und `.hej` behalten ihre kompatiblen Kodierungen.

- Der Compiler unter `C:\copy\delphi\RAD Studio\8.0\bin` ist Delphi XE (Version 22). Seine VCL verwendet Unicode-Zeichenfolgen (UTF-16); daraus folgt weder eine automatische UTF-8-Kodierung der Dateien noch eine Unicode-fähige BDE-/Paradox-Datenhaltung.
- Der Anwendungsbuild mit Delphi XE gelingt isoliert nach Anpassungen an ANSI-Schnittstellen und Dialogtypen, meldete zuletzt 5505 Warnungen, darunter potenziell verlustbehaftete Konvertierungen. Der Absturz im Unit-Testlauf wurde auf eine zu große Zeichenpufferangabe für `GetTempPath` zurückgeführt und behoben. Binärvergleiche der Galerietests verwenden Bytes; Bilddateinamen überspringen ungültige Windows-Zeichen. Die PDF-Verarbeitung bewahrt UTF-8 bis zur Ausgabe als WinAnsi; der Umlauttest besteht mit beiden Compilern.
- Der XE-Unit-Testlauf besteht alle 444 Tests. Grafik-Rohdaten werden mit Bytezeigern statt mit unter XE breiteren Zeichenzeigern adressiert; damit verschwanden die zuvor reproduzierten Zugriffsverletzungen in den Grafiktests. Ein neuer Test prüft die tatsächlichen Raster- und Personenoffsets. Leere glyphindizierte EMF-Textdatensätze werden ignoriert; nichtleerer glyphindizierter Text wird weiterhin ausdrücklich abgewiesen. Zwei falsche Enum-Werte in der Druckvorschau wurden korrigiert.
- Der XE-BDE-Integrationstest lief auf einer Wegwerfkopie durch; die `.hej`-Fixture war bytegleich, ein zusätzlicher Umlautname wurde in der bestehenden lokalen Bytekodierung gesichert, und der synthetische Importtest bestand. Auf einem unsichtbaren Desktop ergaben sechs PDF-Bildprüfungen leere Ausgaben; exakt dieselben sechs Prüfungen scheiterten dort auch mit BDS 3. Ein vollständiger XE-Integrationstest auf einem normalen Desktop steht noch aus. Der XE-Build ist experimentell und nicht für Produktivdaten freigegeben.
- Der experimentelle XE-Stand verwendet an vielen Stellen UTF-16-`string`; er ist keine Umsetzung der für die spätere Lazarus-Version vorgesehenen UTF-8-Architektur.
- Der GEDCOM-Import prüft unter BDS 3 und experimentell unter XE vor dem Einfügen die ursprünglichen Quellzeilen auf Darstellbarkeit in der lokalen Windows-ANSI-Codepage. Nur bei nicht darstellbaren Zeichen erscheint eine Rückfrage mit „Nein“ als Standard; ohne Zustimmung werden keine Datensätze importiert. Bei Zustimmung stehen die originalen UTF-8-Zeilen und Zeilennummern im Importprotokoll. Bei Windows-Systemcodepage UTF-8 wird der Import weiterhin vorsorglich abgebrochen.
- Eine separate XE-Diagnose auf einer frischen M12-Wegwerfkopie fand die BDE-Sprachtreiber `intl850` für Personen, `intl` für Ehen und Adoptionen, `ANSIINTL` für Quellentitel sowie `ascii` für Orte. Bei byteweiser ANSI-Native-ANSI-Probe meldeten die Treiber beispielsweise für ANSI-Byte 128 teilweise Datenverlust; `intl` und `ascii` wandelten auch Byte 192 in `A` um. Dies sind Ergebnisse dieser Fixture und keine Aussage über andere Datenbestände. Die reine ANSI-Prüfung schützt deshalb nicht einmal alle ANSI-Zeichen vor Verlust.
- Die separate Rundlaufprüfung der BDE-Sprachtreiber für Personen-, Ehe-, Quellen- und Ortstabellen erzeugt bei möglichem Verlust keine zusätzliche Rückfrage mehr, sondern vorsorgliche Hinweise im Importprotokoll. Sie kann auch Texte erfassen, die nicht in die betreffende Tabelle geschrieben werden; deshalb werden nicht alle markierten Zeilen zwangsläufig verändert. Wichtig: Manche Tabellenkonvertierungen können selbst ANSI-Zeichen verlieren. Die automatische Übernahme ist deshalb nicht generell verlustfrei; das Protokoll sollte überprüft werden.
- Die Musterdatei enthält `Chełmno` mit einem in Windows-1252 nicht darstellbaren Zeichen. Die ANSI-Rückfrage ist daher bei dieser Codepage weiterhin berechtigt; ohne Zustimmung werden keine Datensätze importiert. Die Regression prüft beide Dialogwege sowie unterschiedliche BDE-Treiber auf einer Wegwerfkopie.
- Für diese Änderung bestanden 449 BDS-3- und 450 experimentelle XE-Unit-Tests sowie die jeweiligen fokussierten GEDCOM-BDE-Integrationstests. Der Musterimport bestand unter BDS 3 auf einer Wegwerfkopie; der Anwendungsbuild wurde erneuert. Die Tests prüfen unter anderem Umlaute, ein ANSI-Zeichen mit möglichem BDE-Verlust, die Rückfrage bei einem nicht darstellbaren Zeichen und die originalen Protokollzeilen.
- Alternative `NAME`-Einträge referenzierter `_LOC`-Datensätze einschließlich verknüpfter Ortsdatensätze werden mit `LANG` und `TYPE` im Modell erfasst und als geschützter `GEDCOM Ortsnamen`-Kommentar beim importierten Ereignis erhalten. Die Orts-Tabelle hat weiterhin keine Aliasfelder; diese Namen sind dort nicht suchbar. Die BDE-/ANSI-Zeichensatzgrenzen gelten auch für diese Kommentarwerte. Nicht referenzierte `_LOC`-Datensätze werden weiterhin nicht eingetragen.
- Vor einer Umstellung sind Quelltextkodierung, alle Byte-/Zeichen- und Dateischnittstellen, PDF und insbesondere Datenbankspeicherung sowie ein verlustfrei geprüfter Migrations- und Rückweg zu behandeln. Die bestehende BDE-Speicherung und der GEDCOM-Import verwenden weiterhin die lokale ANSI-Zeichenbelegung; nicht darin darstellbare Zeichen können verloren gehen. Keine Produktivdaten wurden konvertiert.

### GEDCOM-Notizen und Stand der Tag-Abbildung

- Im Text-Tab stehen zuerst direkte Personen-`NOTE`, danach Notizen und nicht anders abgebildete Angaben direkter Personenereignisse. `CONT` erzeugt einen Zeilenumbruch, `CONC` setzt unmittelbar fort; zusätzliche Leerzeichen bleiben erhalten. Referenzierte Notizen werden aufgelöst. Nicht auflösbare Verweise werden gezählt, aber nicht als genealogischer Text gespeichert; vorhandener eigener Fortsetzungstext bleibt erhalten. Notizen anderer Unterstrukturen und Familienangaben werden im geschützten Kommentarpräfix abgelegt und im neuen Text-Tab nicht angezeigt; im Originalprogramm ist das Präfix sichtbar. Ohne auflösbaren Familienpartner können Familiennotizen nicht einer Person zugeordnet werden. Quellen-`TEXT` ist keine `NOTE` und wird weiterhin nicht importiert.
- Mehrere direkte Ereignisse gleichen Typs stehen unter einer gemeinsamen deutschen Überschrift, z. B. „Ausbildung“, „Konfirmation“, „Ordination“ oder „Einbürgerung“. Jedes Ereignis erhält eine eigene Zeile mit seinen zugehörigen Angaben, Notizen und gegebenenfalls Quellenfundstellen; sie werden nicht untereinander vertauscht. `FROM … TO …` wird als „von … bis …“ dargestellt, `BET … AND …` als „zwischen … und …“, damit ein unsicherer Zeitraum nicht als sicherer Anfang und Abschluss erscheint. Nicht erkannte Datumsformen bleiben unverändert.
- Die UID-Anzeige unter der ID in Bearbeiten und Details ist schreibgeschützt und liest die erste nichtleere `UID` oder `_UID` aus dem geschützten Kommentarpräfix. Der Tooltip zeigt den vollständigen Wert. Bei einem neuen, noch nicht gespeicherten Entwurf wird `UID: -` angezeigt. `OCCU` verwendet seinen eigentlichen Wert als Beruf; eine untergeordnete `NOTE` ersetzt ihn nicht.
- Im Details-Reiter stehen Nummer und ID nebeneinander im Kopf; die UID steht direkt darunter oberhalb der Trennlinie. Der Golden-Test prüft Position und unveränderte Datenbindung; 113 Golden-Tests und der Produktbuild bestanden.
- Weitere Personentags der Musterdatei, die weiterhin nicht vollständig auf Fachfelder abgebildet sind: `CONF`, `EDUC`, `EMIG`, `EVEN`, `FACT`, `GRAD`, `IDNO`, `IMMI`, `NATU`, `ORDN`, `PROB`, `RETI`, `SSN`, `SUBM`, `WILL`. Personen-`NCHI` und `NMR` bleiben mit ihren Unterstrukturen im sichtbaren Kommentar; die entsprechenden Familienangaben werden weiterhin nicht als Familienfakten übernommen. `ASSO` wird bei auflösbaren Personenverweisen mit dem Namen der Bezugsperson sowie `RELA` und inline `NOTE` im sichtbaren Kommentar erhalten; eine Datenbankbeziehung wird nicht angelegt, Familienverweise und Quellendetails sind nicht vollständig aufgelöst. `DSCR` und `NATI` bleiben mit Beschreibung/Nationalität sowie vorhandenen Datums-, Orts- und Notizangaben im sichtbaren Kommentar erhalten, nicht in eigenen Fachfeldern. `NPFX`, `SPFX` und `NSFX` werden ebenfalls nicht als eigene Fachfelder, sondern mit Bezug auf den jeweiligen Namen im sichtbaren Kommentar erhalten. Notizen bleiben nach den obigen Regeln erhalten, aber nicht alle übrigen Inhalte.
- Bei Familien wird `ENGA` bei zwei auflösbaren Partnern als beidseitige Verbindungsart „Verlobung“ übernommen, sofern kein `MARR` vorliegt. Eine Eheschließung hat unabhängig von der Reihenfolge Vorrang. Das Verlobungsdatum bleibt im geschützten Personenkommentar, nicht im Heiratsfeld; bei nur einem auflösbaren Partner bleibt es bei diesem erhalten. Der GEDCOM-Export gibt die Verbindungsart „Verlobung“ als `ENGA` aus, rekonstruiert aber Datum und Ort aus dem Personenkommentar nicht als Ereignisdaten. Nach einer späteren Eheschließung ist das frühere `ENGA` als Ereignis ebenfalls nicht rekonstruierbar. `EVEN`, `NCHI`, `SUBM`, `CHAN` und `_UID` werden nicht als Familienfakten übernommen; zugehörige Notizen bleiben erhalten. Familien-Wohnsitze und -Adressen werden wie unten beschrieben zugeordnet. Ein `CHIL`-Verweis ergänzt die Elternfelder, wenn für dasselbe Kind keine `FAMC`-Beziehung zur Familie vorliegt; so bleiben explizite Geburts- und Adoptivbezüge aus `FAMC/PEDI` maßgeblich. Widersprüche zu bereits gesetzten Eltern werden protokolliert statt überschrieben. `FAMS` allein legt keine Partnerschaft an. Familien ohne zwei auflösbare Partner erzeugen keine Partnerdatensätze.
- Der Gesamtexport bildet gemeinsame biologische Eltern ohne gespeicherte Partnerschaft ausschließlich in seiner Paartabelle als Familie ab, ohne eine Hochzeit oder einen Beziehungsstatus zu erfinden. Mehrere Kinder werden zusammengeführt; Personen- und Familienverweise werden auch ohne Geschlechtsangabe und bei einem ausgefilterten Elternteil ausgegeben. Unterschiedliche ausgefilterte Elternteile ergeben getrennte Familien, auch wenn derselbe sichtbare Elternteil beteiligt ist. Die Ehetabelle wird dafür nicht verändert. Dies gilt für die neu abgeleiteten Familien; die vollständige Behandlung aller Filter- und Referenzfälle des Altexports ist nicht nachgewiesen.
- Auf oberster Ebene werden `OBJE`, `REPO`, `SUBM` und `SUBN` nicht in die entsprechenden Tabellen importiert. Frei stehende `NOTE`-Datensätze werden nur über Verweise verwendet. `NPFX`/`NSFX`/`SPFX`, Quellen-`DATA/TEXT` und `QUAY`, Adressen, Zeugen und Vertraulichkeit werden überwiegend nicht gespeichert. Zur Abbildung von `NICK` und Todesursachen siehe unten. Nichtleere Ereigniswerte außer `Y`, die nicht ins Fachfeld passen, bleiben im sichtbaren Kommentar und werden im Importprotokoll kenntlich gemacht. Mehrere Ereignisse, die dasselbe Personenfeld belegen (z. B. `BAPM` und `CHR`), überschreiben einander nicht mehr: Der erste nichtleere Wert bleibt im Feld; weitere Datums-, Orts- und Ereignisangaben werden im sichtbaren Kommentar erhalten und im Importprotokoll kenntlich gemacht. `DIVF` wird wie `DIV` in die Scheidungsfelder geschrieben. Kein Anspruch auf vollständige GEDCOM-Abdeckung oder verlustfreien Export.

### GEDCOM-Namensvarianten, Bekenntnisse, Quellen und Orte

- Weitere `NAME`, textuelle `AKA`/`ALIA` und auflösbare `ALIA`-Personenverweise werden in „Andere Namensschreibweisen“ zusammengeführt; Personen werden nicht verschmolzen. Doppelte Namen werden ausgelassen. Namen über der 60-Zeichen-Grenze stehen im Personenkommentar. Nicht auflösbare Verweise werden als Hinweis gezählt, nicht gespeichert.
- Direktes `RELI` wird anhand der vorhandenen Bekenntnisliste in das zweistellige Kürzelfeld übertragen. Unbekannte oder zusätzliche abweichende Werte und Unterstrukturen bleiben im Kommentar. `RELI` unter einem Ereignis beschreibt das Ereignis und wird kontextbezogen im Kommentar gesichert, nicht als persönliches Bekenntnis behauptet.
- `SOUR`-Verweise werden auf `TITL` aufgelöst; Inline-Titel bleiben möglich. Der erste passende Titel steht im zugehörigen Personen- bzw. Ehequellenfeld und wird in der Quellenliste angelegt, vorhandene Einträge bleiben unverändert. Damit die vorhandene exakte Titelsuche funktioniert, steht `PAGE` nicht im Fachfeld, sondern mit Titel und Kontext im Kommentar; bei Familien und nicht unmittelbar personenbezogenen Angaben im geschützten Teil. Fehlende Titel werden als Importhinweis gezählt. Interne Quellenschlüssel werden nicht gespeichert. Die Kommentarfundstellen werden beim Export nicht wieder als `PAGE` rekonstruiert.
- Ereignis-`PLAC` legt fehlende Ortsnamen in `LOC` an und referenziert sie über den Namen. `_LOC`, `_GOV`, `_POST`, `_MAIDENHEAD` und `MAP` liefern, soweit passend, GOV, Postleitzahl, Maidenhead und Koordinaten; `PLAC/FORM` oder `HEAD/PLAC/FORM` ordnet eindeutig bezeichnete Kreis-, Landes-, Regierungsbezirks- und Staatswerte zu. Vollständige direkte Ortsangaben bleiben im geschützten Kommentarpräfix; referenzierte Ortsdatensätze werden nicht mehr in den Personenkommentar kopiert. Nicht abgebildete historische Ortsdetails verbleiben daher nur in der GEDCOM-Datei. Bestehende Ortsdatensätze werden nicht überschrieben; bei erkennbar widersprüchlichen Daten oder überlangen Namen wird kein falscher Ortsverweis gesetzt und ein Hinweis ausgegeben. Gleichnamige Orte ohne unterscheidende Daten und historische Verwaltungshierarchien können nicht sicher aufgelöst werden. Unreferenzierte `_LOC`- und `SOUR`-Datensätze werden nicht eigenständig eingetragen.
- Verifikation: `tests.cmd` bestand mit 438 Unit- und 113 Golden-Tests sowie einem synthetischen BDE-Import; anschließend bestanden der erweiterte synthetische Import und der Musterdatei-Test auf frischen Wegwerfkopien. Der Produktbuild wurde direkt mit dem Delphi-Compiler erzeugt. Frühere Importe werden nicht rückwirkend ergänzt; ein erneuter Import ist nur in einen geeigneten sauberen Datenbestand sinnvoll.
- Nach der Bereinigung des Text-Tabs bestanden dieselben Tests und der erneute Musterimport. Für alle 37 importierten Musterpersonen prüft der Test, dass keine internen Personen-, Familien-, Orts-, Quellen- oder Notizkennungen im Kommentar stehen. Vorhandene importierte Kommentare werden nicht automatisch verändert.

### Familienwohnsitz und persönliche Adressen

- `FAM/RESI` mit Datum, Ort, Adresse, direkter Notiz und aufgelöster Quellenfundstelle sowie direktes `FAM/ADDR` erscheinen bei jedem auflösbaren Partner im sichtbaren Text unter `Wohnort (Familie)`. Wiederholte identische Einträge werden zusammengefasst. Ein einzelner auflösbarer Partner erhält die Angaben ebenfalls; Kinder erhalten sie nicht automatisch. Ohne auflösbaren Partner werden die Angaben als Importhinweis gezählt.
- Eigene `INDI/ADDR` und `INDI/RESI/ADDR` stehen vor den Familienangaben; eine mit einer persönlichen Adresse identische direkte Familienadresse wird nicht doppelt ausgegeben. Persönliche Wohnort- und Adressfelder werden durch Familienangaben nicht überschrieben. Historische Adressen werden nicht als aktuelle Anschrift in die Adressfelder eingetragen; Telefonnummern und weitere Kontaktangaben bleiben unverändert nicht vollständig abgebildet.
- Adresszeilen mit `CONT`/`CONC` und Bestandteile `ADR1`–`ADR3`, `POST`, `CITY`, `STAE`, `CTRY` werden zusammengeführt. Der Export rekonstruiert daraus keine Familienangaben. Bereits importierte Datensätze werden nicht nachträglich ergänzt.
- BDS-3-Tests prüften die Modellverarbeitung, Zeiträume, beide Partner, persönliche Priorität, Duplikate, ein Kind und einen nicht auflösbaren Partner. In der Musterdatei wurde die Adresse aus F4 bei I11 und I16 geprüft; auch der Musterimport auf einer Wegwerfkopie bestand.

### Quellenverwaltung

- „Fertig“ speichert nur die tatsächlich bearbeiteten Quellenfelder; leere Felder bleiben leer. Auch ohne Änderungen schließt der Dialog, ohne die fachfremde FOKO-Tabelle zu öffnen oder deren Index zu verändern. „Abbruch“ und das Fensterschließen verwerfen ungespeicherte Quellenänderungen.
- Beim Ändern eines Titels werden die exakten Quellenverweise in Personen- und Ehefeldern gemeinsam mit dem Quellendatensatz transaktional umgestellt. Dabei bleibt der Personenkommentar samt UID erhalten und CHAN wird aktualisiert. Leere und bereits vergebene Titel werden abgewiesen; ungespeicherte Personen- oder Familienänderungen müssen zuerst abgeschlossen werden. Die Auswahlfelder werden aktualisiert. Quellen, die nur einen Titel enthalten, bleiben beim Aktualisieren der Listen bestehen.
- Bereits durch den alten Fehler mit dem Titel gefüllte Felder werden nicht automatisch bereinigt, da echte Einträge nicht sicher davon zu unterscheiden sind. Der BDE-Integrationstest verwendet eine frische Fixture-Kopie und prüft den modalen Listenweg, Speichern, Abbruch, Konflikte, Referenzen, Rollback nach einem Post-Fehler und den Erhalt reiner Titelquellen.
- Verifiziert: 438 Unit-Tests, 114 Golden-Tests und der synthetische GEDCOM-BDE-Import bestanden; der Produktbuild wurde neu erstellt.

### GEDCOM-Importprotokoll

- Jeder abgeschlossene Import erzeugt eine eigene UTF-8-Textdatei mit BOM unter `%LOCALAPPDATA%\Ahnenwin\Importprotokolle` (ersatzweise `%TEMP%`); vorhandene Protokolle werden nicht überschrieben. Die Zusammenfassung zeigt Anzahl und Pfad und bietet an, die Datei mit dem für `.txt` eingestellten Standardprogramm zu öffnen. Ein Speicher- oder Öffnungsfehler wird gesondert angezeigt; ein bereits durchgeführter Import wird dadurch nicht rückgängig gemacht.
- Die Hinweise enthalten GEDCOM-Datensatzkennung, tatsächliche Quellzeile samt Zeilennummer und gegebenenfalls ihre Unterstruktur. Erfasst werden insbesondere unbekannte oder nur teilweise ausgewertete Tags, fehlende Verweise, nicht abbildbare Datumsangaben, Feldkonflikte und mögliche Zeichenverluste. Die Prüfung ist vorsorglich: Auch auszugsweise ausgewertete Datensätze und Einträge, die nur als Kommentar übernommen wurden, erscheinen zur Kontrolle. Sie ist keine Garantie für eine vollständige Erkennung jedes fachlichen Verlusts.
- Originale UTF-8-Quellzeilen bleiben im Protokoll auch erhalten, wenn BDS 3 diese Zeichen nicht in seiner ANSI-Codepage darstellen kann. Bei einem Fehler wird der Abbruch mit der vollständigen nummerierten Quelldatei protokolliert. Der BDE-Import verwendet für Personen, Ehen, Adoptionen, Quellen und Orte eine gemeinsame Transaktion und versucht bei Schreibfehlern einen Rollback. Dieser wurde auf einer Wegwerfkopie nach Personen-, Ehe- und Adoptions-Post durch Vergleich der Tabelleninhalte und einen erneuten Import geprüft. Offene Bearbeitungen im Datenmodul, unterschiedliche Datenbanken und bereits laufende Transaktionen werden abgewiesen. Fehler beim Rollback, Abstürze und externe Zugriffe sind nicht abgesichert; Sicherungen bleiben erforderlich. Protokolle können personenbezogene Daten enthalten und werden nicht automatisch gelöscht.
- `TestGedcomBaum` prüft Originalbytes, Leerzeilen, Unterstrukturen, fehlende Referenzen, eindeutige Dateinamen und Abbruchprotokoll. `TestGedcomImport` prüft Datumswarnung, Zusammenfassungsdialog, Öffnen nach Zustimmung und den Fehlerfall auf einer BDE-Wegwerfkopie.
- Letzte Prüfung: Build erfolgreich, `tests.cmd` erfolgreich mit 574 Unit-, 194 Golden- und 10 GEDCOM-BDE-Tests; der Musterimport sowie `checkimpl.py` und `checkevents.py` bestanden. Der Bildschirmtest `TestTextHintsZeichnenOhneDatenZuAendern` vergleicht jetzt die tatsächliche Darstellung mit und ohne Hinweistext statt exakte Graupixel vorauszusetzen; zwei zusätzliche Unit-Läufe bestanden ebenfalls. Ein früherer Golden-Lauf meldete einmal zu wenig Festplattenspeicher, spätere frische Golden-Läufe bestanden.

### GEDCOM-Rufname, Spitzname und Todesursache

- Personen-`NAME/_RUFNAME` und direktes `INDI/_RUFNAME` werden in das Feld Rufname übernommen; Angaben des ersten Namens haben Vorrang. `NAME/NICK` wird nur in das Feld „Andere Namensschreibweisen“ eingetragen, wenn dieses nach der Verarbeitung anderer Namen und Aliasangaben noch leer ist. `INDI/DEAT/CAUS` wird als Todesursache übernommen; `CAUS` bei anderen Ereignissen ist keine Todesursache.
- Bei mehreren abweichenden Werten bleibt der erste im Fachfeld erhalten. Überlange Werte werden nicht abgeschnitten; sie und zusätzliche abweichende Werte stehen im sichtbaren Personenkommentar und mit Originalzeile im Importprotokoll. Zeilenfortsetzungen werden für einzeilige Felder zusammengeführt und das Original wird bei einem Zeilenumbruch zusätzlich erhalten. Erfolgreich übernommene Tags werden nicht mehr pauschal als unbekannt protokolliert.
- Die neuen Werte durchlaufen dieselbe BDE-Zeichenprüfung wie die bisherigen Importfelder. Die Modell- und BDE-Integrationstests prüfen Vorrang, Konflikte, Längen und den Ereigniskontext; im Musterimport wurden Rufname I1, Spitzname I21 und Todesursachen von I12, I17 und I22 geprüft. Bereits importierte Datensätze werden nicht nachträglich geändert.

## Bereits bekannte Abweichungen und Abgrenzungen

- `docs/Recon-Notizen.md` dokumentiert die am **2026-12-01** beschlossene Abweichung, Bild-/HTML-Pfade über `gDatenPfad` statt grundsätzlich über den EXE-Ordner zu beziehen. Das ist für getrennte Datenpfade beabsichtigt und muss bei M5/M7 im E3-Zielordner geprüft werden.
- Die Panel-Caption des Kind-Einfügen-Dialogs (`KindEinfuegen.dfm`, ehemals `Form4.dfm`; Klasse/Instanz weiter `TForm4`/`Form4`) wurde laut Rekonstruktionsnotizen absichtlich gegenüber der Originalressource entfernt, um eine Textüberlagerung zu vermeiden. Bei einem Vergleich als bekannte UI-Abweichung kennzeichnen.
- Die QuickReport-Kompatibilitätsschicht liefert keine Original-Druck-/Vorschaufunktion; WPPDFR2 schreibt seit 2026-12-15 echte PDF-Dateien ueber fpPDF. Keine Gleichheit fuer Druckausgaben behaupten.
- Für normale Datenpfade (≤120 Zeichen) wird das Arbeitsverzeichnis beim Start nicht geändert; bei >120 Zeichen setzt der BDE-Fallback in `FormCreate` es weiterhin auf den Datenordner. A9 belegt nur den Normalpfad und den Legacy-Fall; der Langpfad-Fallback ist seit 2026‑12‑06 separat durch M14 für die Rekonstruktion belegt. M9 ist weiterhin keine pauschale Bestätigung vollständiger Pfadtrennung und kein Originalvergleich.
- **Beabsichtigte Verhaltensänderung (2026‑12‑05, B3.4b/M7, `chnt.xml`):** Altverhalten — `ChristlicheNamenstage1Click` schrieb `chnt.xml` relativ ins Prozess-CWD, `Browser()` öffnete aber `gDatenPfad + 'chnt.xml'`; bei getrenntem Datenordner und fremdem CWD wurde die Anzeige daher nicht aktualisiert. Sollverhalten — identischer Dateiname, aber Pfadbasis `gDatenPfad`; historischer `005FA138`-Adresskommentar bleibt erhalten. Regressionstest — M7-Sonde: nach dem Aufruf liegt die frische 8955-Byte-Datei im Datenordner, `CHNT-CWD=False`, fremdes CWD ohne Dateizuwächse. Kein Originalvergleich (E1); das Originalverhalten ist nur statisch aus dem relativen `Assign` belegt.
- **B3.4-Wiederherstellung (2026‑12‑06, M13, `ahntab`):** Das Original erzeugte die Hilfstabelle ohne `DatabaseName` und erreichte den Datenordner über den CWD-Wechsel beim Start. Nach dessen Entfernung landete `ahntab` im fremden CWD. Sollverhalten — `local.DatabaseName := gDatenPfad` in `TForm3.ahndosein` (`AHNImportExport.pas`), Dateiname `ahntab`, `TableType`, 43 FieldDefs, Indizes und der `Close`+`Free`-Pfad ohne `DeleteTable` bleiben unverändert. Dies ist keine neue beabsichtigte Verhaltensänderung, sondern die Wiederherstellung des ursprünglich wirksamen Zielordners. Regressionstest — M13-Sonde: `AHTAB.CWD=False`, keine `ahntab*`-Dateien im CWD, Datenordner enthält `ahntab.DB`/`PX`/`XG0`/`YG0`; Benutzerquelle `Table23` bleibt von der Korrektur unberührt. Kein Originalvergleich (E1).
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

## Delphi-interner PDF-Export mit portiertem fpPDF (2026-12-15)

- **Entscheidung:** Auf Nutzerentscheidung wurde fpPDF trotz FPC-Abhaengigkeiten und LGPL-Pflicht portiert; SynPDF und ein eigener Minimal-Writer wurden nicht verwendet.
- **Quelle/Lizenz:** `C:\lazarus\fpc\3.2.2\source\packages\fcl-pdf\src\fppdf.pp` (5.376 Zeilen) und `fontmetrics_stdpdf.inc`, LGPL 2.1 mit FPC-Static-Linking-Ausnahme. Port: `Compat\fpPDF\fpPDF.pas` (0 Compilerfehler unter Delphi 9 / RAD Studio 3.0; nur bekannte Warnungen). Bild-, TTF- und Font-Cache-Pfade sind bewusst Stubs; `md5` und `DefaultFormatSettings` wurden durch Delphi-Aequivalente ersetzt.
- **Tests:** Neue Suite `Tests\TestFpPdf.pas` (drei Faelle) in `AHNTests.dpr` und `tests.cmd`: echter PDF-Header `%PDF-1.`, Seitenobjekt, Text-/Linienoperationen, Multipage und JPEG-Einbettung ueber `WPPDFR2.TWPPDFPrinter`.
- **Integration:** `Compat\WPPDF\WPPDFR2.pas` zeichnet weiter auf eine TBitmap; `EndDoc` legt eine Seite als JPEG ab, `FinishDocument` erzeugt mit fpPDF eine echte PDF-Datei (ein Bild pro Seite). `TForm13.sbtPDFClick` (`VGr1/2.pdf`, `NGr1/2.pdf`) und `TForm16.sbtPDFClick` (`<Modus>.pdf`) schreiben jetzt echte Dateien. `Compat\fpPDF` steht in `build.cmd`/`tests.cmd` im `-U`-Suchpfad.
- **Lizenzhinweis:** `Compat\fpPDF\LIZENZ-HINWEIS.txt` nennt die Herkunft (FPC 3.2.2 `fcl-pdf`, Copyright 2014 Michael Van Canneyt) und die LGPL 2.1 oder spaeter mit der FPC-Statisch-Linking-Ausnahme; die geaenderten Units liegen vollstaendig in diesem Repository und sind damit offengelegt.
- **Visuelles Audit (2026-12-15):** Zwei Seiten eines `TWPPDFPrinter`-Exports wurden mit PyMuPDF gerendert und sichtgeprueft (Text, Linien, Kasten, Ellipse aufrecht und vollstaendig in der MediaBox). Dabei wurde ein Platzierungsfehler gefunden und behoben: mit `poPageOriginAtTop` lag das Bild bei `cm ... 0 3200` ausserhalb der MediaBox; jetzt `uomPixels` und `Y = Bildhoehe`, Regressionstest in `TestFpPdf.pas`. Keine Gleichheit mit dem WPPDF-Original behauptet.
- **E1-Grenze:** Keine Byte-Paritaet und keine visuelle Gleichheit zum lizenzierten WPPDF-Original behauptet (die DLL ist nicht vorhanden). Der Nachweis bleibt auf Dateiexistenz, PDF-Header, Seitenzahl und eingebetteter JPEG-Struktur.
- **Golden-Test:** `TestGrafikHost` setzte den Datensatzzeiger auf Person #7, erwartete aber #1; die Erwartung wurde auf den tatsaechlich gesetzten Zeiger (#7 / Jack) korrigiert, im Einklang mit dem Testnamen ("behaelt den aktuellen Datensatzzeiger bei").
- **Gates:** `build.cmd` SUCCESS; `tests.cmd` **289 Unit-Tests + 49 Golden, 0 Fehler**; `tools\streamcheck.cmd` RESULT OK; `tools\checkimpl.py` 0; `tools\checkevents.py` 0.

## Namens- und Ortslisten: Vorschau

- Die Listen verwenden den Seitenrenderer der Familienblattvorschau mit
  zwei bzw. drei Spalten und angepasster A3-Spaltenzahl. Leere Listen melden
  sich; der Wohnortfilter durchsucht den Wohnort statt umgekehrt.
- Ein isolierter Delphi-9-Build mit der 49-Unit-Sequenz aus `build.cmd`
  bestand. 46 fokussierte Druck-/Listentests und 66 Golden-Tests bestanden.
  Letztere riefen beide Menuepunkte "alle Personen" auf einer kurzpfadigen
  M12-Kopie auf und prueften sichtbare, nichtleere Vorschauen; ein weiterer
  Fall pruefte einen unbekannten Ortsfilter.
- Die gefilterten Menuepfade, ein nativer Drucker und visueller Vergleich
  mit dem Original wurden fuer Listen nicht end-to-end geprueft. Der
  QuickReport-Ersatz belegt keine vollstaendige Layoutparitaet.

## Nachfahrenlayout, Datumsformat und Namex-Familienname

- Die Nachfahrengrafiken pruefen beide Orientierungen mit den neuen
  Layoutmodi; Ereigniszeilen teilen sich die zentrale Datumsformatierung.
  Die automatisierten Tests pruefen Raster, Text und Regressionen, ersetzen
  aber keine visuelle Kontrolle der Verbindungslinien und Partnergruppen.
- `TestVirtuelleFelder.TestFamiliennameAlsNamexAnteil` und
  `TestNamexEditorenSynchronisierenVirtuelleWerte` pruefen die Marker,
  Klammerform, AKA-/Familiennamen-Synchronisierung und das 60-Zeichen-Limit.
  `TestGedcomModell.TestTypisierteNamensvarianten` prueft birth/maiden und
  married `NAME`-Varianten; der Import-Goldenfall prueft die Ablage in `Namex`.
- Der Export schreibt AKA und verheiratete Namensvarianten als separate
  typisierte GEDCOM-`NAME`-Datensaetze. Weder `FAM.NAME` noch eine
  nichtstandardisierte Familienzuordnung werden ausgegeben.
- **Frischer Windows-Lauf:** `tests.cmd` SUCCESS, 674 DUnit-, 205 Golden- und
  12 Wiederherstellungstests bestanden. Kein Original-GUI-Vergleich oder
  visueller Diagrammvergleich wurde in diesem Lauf ausgefuehrt. Der Import
  fuer AhnWin52 sowie die Zeugen-/Patenreferenz-UI und Rueckverweise bleiben
  offene Arbeit.
