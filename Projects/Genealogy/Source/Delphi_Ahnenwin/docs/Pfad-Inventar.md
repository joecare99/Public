# Inventar der Laufzeitpfade

Dieses Inventar ist die statische Bestandsaufnahme für **B3.1**. Es beschreibt, wo der vorhandene Code Dateien und BDE-Tabellen findet, anlegt, verändert oder löscht; es ist noch keine Freigabe, das Verhalten zu ändern. Vor jedem Schreib- oder Löschpfad die konkrete Laufzeitwirkung mit einer frischen Datenkopie prüfen. Original-EXE-gegen-Rekonstruktionstests sind in [Referenz-Testmatrix.md](Referenz-Testmatrix.md) separat erfasst.

## Pfadmodell vor B3.2 (Bestandsaufnahme)

`AHNStart.DatenVerzeichnis` löst den Datenordner in dieser Reihenfolge auf: Kommandozeilenargument → `AHNWIN51.ini` neben der EXE → EXE-Ordner bei vorhandenem `AWD.DB` → aktuelles Prozessverzeichnis bei vorhandenem `AWD.DB` → EXE-Ordner als letzter Suchort (`Units/AHNStart.pas`, ca. Zeilen 43–80). INI und Argument werden mit `ExpandFileName` relativ zum geerbten Prozess-CWD ausgewertet; das Programm prüft `SetCurrentDir` nicht auf Erfolg. Die INI wurde bei jedem Aufruf erneut gelesen, der CWD konnte sich zwischen zwei Aufrufen ändern.

## B3.2 – einmalige Pfadauflösung (2026‑12‑04)

Der Datenpfad wird jetzt **einmal** vor der BDE- und Formularinitialisierung aufgelöst (`AHNWIN51.dpr`: `DatenpfadVorbereiten` vor `Application.Initialize`) und in `AHNStart` gecacht. Weitere Aufrufe von `DatenVerzeichnis`, `DatenVerzeichnisSetzen` oder `DatenpfadVorbereiten` lesen weder Argument/INI noch CWD erneut. Damit können spätere CWD-Wechsel (Bildeinfügen, Importe) den Datenpfad nicht mehr verändern. Der Kompatibilitäts-CWD-Wechsel selbst wurde mit B3.4 aus dem Start entfernt (siehe Abschnitt B3.4).

**Rangfolge (unverändert):** Argument → `AHNWIN51.ini` neben der EXE → EXE-Ordner mit `AWD.DB` → geerbtes Startverzeichnis mit `AWD.DB` → EXE-Ordner als letzter Suchort.

**Regeln für relative Angaben:** Die INI liegt immer neben der EXE. Relative Werte von Argument und INI werden gegen das **beim Programmstart geerbte Arbeitsverzeichnis** aufgelöst und dann eingefroren (bisheriges Verhalten, jetzt ausdrücklich festgelegt); absolute Werte mit Laufwerksbuchstabe, führendem Backslash oder UNC bleiben unverändert. Rand-Leerzeichen werden entfernt, Leerzeichen innerhalb des Pfads bleiben erhalten. Jedes Ergebnis endet mit einem Backslash.

**Fehlerfall:** Enthält der aufgelöste Ordner kein `AWD.DB`, wirft `DatenpfadVorbereiten` eine Exception mit dem tatsächlich verwendeten Pfad (`DatenVerzeichnisFehler`). Das ist eine beabsichtigte, neue Meldung anstelle eines späteren kryptischen BDE-Fehlers; der ursprüngliche Suchort bleibt im Text sichtbar. Der INI-Schutz greift ebenfalls hier: `build.cmd` erzeugt `build\AHNWIN51.ini` nur, wenn sie noch nicht existiert; eine lokal gepflegte INI wird nicht überschrieben.

Die Auflösung steckt in der reinen Funktion `DatenVerzeichnisAufloesen(ExeName, Argument, IniVerzeichnis, StartVerzeichnis)` und ist damit ohne Veränderung von Prozessargumenten oder CWD testbar (`Tests/TestStart.pas`: Rangfolge, Leerzeichen, relative Angaben, fehlende Daten).

## B3.3 – explizite BDE-/Dateipfadbasis (2026‑12‑04)

**Umgestellt auf die aufgelöste Pfadbasis `gDatenPfad` (`AHNStart.DatenVerzeichnis`, gecacht):**

- `TForm1.FormCreate`: `gDatenPfad` kommt nicht mehr aus `GetCurrentDir`, sondern aus `DatenVerzeichnis`. Damit hängen Hilfe (`AHNWIN50.chm` / `AHNWIN51.HLP`), `Bilder`-Anlage, `par.cfg`, `style.css`-Referenzen, `chnt.xml`, `fambl.htm` und die Versionsprüfung `FileOpen(gDatenPfad + 'AWD.DB')` nicht mehr vom CWD ab. **Korrektur 2026‑12‑05 (B3.4b/M7):** der Schreibpfad von `chnt.xml` in `ChristlicheNamenstage1Click` (`005FA138`) war noch relativ und wurde auf `gDatenPfad` gestellt; vorher landete die frisch erzeugte Datei im fremden CWD, während `Browser()` die alte Datei im Datenordner zeigte.
- `Session.NetFileDir := gDatenPfad` — die BDE-Netzdatei liegt im Datenordner. Das gilt unverändert auch für `DlgTest.dpr`, `ImgTest.dpr`, `StreamCheck.dpr` und `TestSmoke.pas`.
- BDE-Alias `' '`: bei Pfaden bis 120 Zeichen wird **explizit `gDatenPfad`** registriert; die Tabellen sind dann CWD-unabhängig. `alineu` bindet zusätzlich Tabelle 34 (`LOC2.db`) und 36 (`lfbh.db`) an, die vorher keine `DatabaseName`-Zuweisung hatten.
- `FileOpen('AHNWIN51.exe')` → `ExtractFilePath(ParamStr(0)) + 'AHNWIN51.exe'` (Installationsressource).
- Bilder einfügen/entfernen und `bild_entf`: `bilder\` und das Bildarchiv liegen unter `gDatenPfad` statt unter `ExtractFilePath(ParamStr(0))`; die dortigen `ChDir`-Aufrufe zielen jetzt auf den Datenordner (Entfernung des Wechsels selbst folgt in B3.4).
- GEDCOM-Import: die temporäre Tabelle `fsc` wird mit `DatabaseName := gDatenPfad` angelegt statt neben der EXE. Der `DeleteTable`-Cleanup betrifft denselben Pfad.

**Bewusst nicht umgestellt:**

- `foko.abk` wird in `AHNFokoAbkuerzungen.FormShow` nur **lesend** aus `ExtractFilePath(ParamStr(0))` geöffnet; es ist eine Installationsressource, kein beschreibbares Benutzerdatum.
- `AHNStart` liest `AHNWIN51.ini` weiterhin neben der EXE (Konfigurationsdatei der Installation, von `build.cmd` nur bei fehlender Datei erzeugt).
- `Table23` behält seinen dynamischen `DatabaseName`: OSB-/AHNEN-DOS-Importe öffnen `kibu.dbf`/`ahnen.dbf` aus **benutzergewählten Quellverzeichnissen**. Diese Ziele dürfen nicht in den Datenordner umgelenkt werden.
- Historische `ExtractFilePath(ParamStr(0))`-Erwähnungen in Kommentaren (alte Originaladressen `005D4E57` usw.) bleiben erhalten.

**BDE-Pfadlimit (Laufzeitnachweis 2026‑12‑04):** Mit einem Wegwerf-BDE-Test (`B33BdeTest`) wurde `AWD.DB` über den expliziten Alias geöffnet:

| Datenpfad | Alias | Ergebnis |
|---|---|---|
| 51 Zeichen | absolut (`gDatenPfad`) | 8 Sätze; nach `SetCurrentDir('C:\')` weiterhin 8 Sätze; `NetFileDir` im Datenordner |
| 210 Zeichen | absolut | `EDBEngineError: Pfad nicht gefunden` (Pfad beim Öffnen abgeschnitten) |
| 210 Zeichen | relativ `'.'` (Fallback) | 8 Sätze; `NetFileDir` im Datenordner |

Ein 8.3-Kurzpfad war auf dem verwendeten Volume nicht verfügbar (`%~sI` lieferte den langen Pfad unverändert), daher die konservative 120-Zeichen-Grenze mit dokumentiertem Fallback.

## B3.4 – CWD-Entkopplung (2026‑12‑04)

**Start:** `DatenpfadVorbereiten` löst nur noch auf und prüft `AWD.DB`, es ruft nicht mehr `DatenVerzeichnisSetzen` bzw. `SetCurrentDir` auf. `AHNWIN51.dpr` startet mit dem geerbten Arbeitsverzeichnis; alle Konsumenten nutzen `gDatenPfad` bzw. den BDE-Alias explizit. `DatenVerzeichnisSetzen` bleibt als ausdrücklicher Helfer für Tools/Tests erhalten, die den alten Wechsel gezielt wollen.

**Relative Zugriffe, die jetzt explizit an `gDatenPfad` gebunden sind:**

- `style.css`, `corr.css` und das erzeugte `ostern.xml` in `AHNBrowserOstern.pas` (vorher CWD-relative `AssignFile`/`DeleteFile`/`RenameFile`).
- `fambl.htm` und `nvbez.HTM` löschen in `AHNHauptfenster.pas` (vorher CWD-relativ).
- `vorfa.txt`, `kn.txt` und die `_q*.*`-Liste in `FormClose`: `FileListBox2.Directory := gDatenPfad`, Löschen mit `gDatenPfad + Dateiname` (vorher Löschen im CWD).
- Bildeinfügen und BMP→JPEG: `OpenPictureDialog1.InitialDir := gDatenPfad + 'bilder\'` statt `ChDir`; `bmpjpg1Click` speichert unter `gDatenPfad + 'Bilder\'` statt `GetCurrentDir + '\Bilder'`.
- `bild_entf`, Bilderübernahme und GEDCOM-Import: die `ChDir`-Aufrufe entfallen, weil alle Quell- und Zielnamen absolut sind. `Table23` und benutzergewählte Dialogziele bleiben unverändert.

**Einzige verbleibende CWD-Kopplung:** Der BDE-Alias `'.'` für Datenpfade über 120 Zeichen. Ein zusätzlicher Probe (`B34AliasProbe`) mit `NetFileDir` = Datenpfad und CWD = `C:\` schlug mit `Tabelle nicht vorhanden / Datei: C:.\AWD.DB` fehl — BDE löst `'.'` gegen den Prozess-CWD auf, **nicht** gegen `NetFileDir`. Ein 8.3-Kurzpfad ist auf dem Volume nicht verfügbar. Deshalb setzt genau diese eine Stelle in `FormCreate` den CWD auf den Datenordner; für Pfade ≤120 Zeichen gibt es keinen CWD-Wechsel mehr. **Laufzeitnachweis 2026‑12‑06 (M14):** Die volle Startsequenz mit **150‑Zeichen-Datenpfad** aus fremdem CWD und schreibgeschützter Installation läuft über genau diesen Fallback: `CWD.NACH-FORM` ist der Datenordner, `NetFileDir` liegt dort, 439 Komponenten, `AWD.DB` aktiv mit 8 Sätzen; Installation und fremdes CWD haben 0 Hash-Diffs, nur `chnt.xml` und `fambl.htm` ändern sich im Datenordner. Eine Junction/Mapping-Basis ist für 150 Zeichen nicht nötig; die Windows-/BDE-Grenze bei sehr langen Pfaden (A8: absoluter Alias scheitert bei 210 Zeichen) bleibt eine Deployment-Grenze, nicht eine Code-Änderung.

**Historischer Zustand vor B3.4 (Bestandsaufnahme):** `AHNWIN51.dpr` wechselte beim Start in den gefundenen Ordner und setzte `Session.NetFileDir` dorthin. `Unit1.FormCreate` setzte danach `gDatenPfad := IncludeTrailingPathDelimiter(GetCurrentDir)`, richtete den sitzungslokalen BDE-Alias ein und rief `alineu` auf. Prozess-Arbeitsverzeichnis und Datenverzeichnis waren damit absichtlich gekoppelt; unqualifizierte Dateizugriffe, einige BDE-Tabellen, ClientDataSets aus der DFM und temporäre Dateien verließen sich indirekt auf dieses CWD. Beim Entfernen des Wechsels mussten deshalb nicht nur die `ParamStr(0)`-Stellen, sondern auch DFM-Dateinamen, Datasets ohne explizite DatabaseName, dynamische BDE-Tabellen und alle relativen Lösch-/Import-/Exportpfade behandelt werden.

## Inventar nach Verantwortung (B3.1-Baseline; vor Umsetzung)

Die folgende Tabelle hält den historischen Zustand vor B3.2–B3.4 fest. Für aktuelle Entscheidungen gelten die Abschnitte B3.2–B3.4 und „Noch offene Abnahme-Lücken“ oben; frühere Formulierungen „offen“ sind keine aktuellen Statusangaben.

| Bereich / Ressource | Historischer Pfad / Fundstellen | Rolle / damaliges Risiko |
|---|---|---|
| `AHNWIN51.ini` | (Baseline) Neben der EXE über `ExtractFilePath(ParamStr(0))`; Build schreibt `build\AHNWIN51.ini`. | Programmkonfiguration für Auswahl des Datenordners. Damals relative Werte gegen Prozess-CWD ausgewertet; aktuelle, eingefrorene Regel ist im B3.2-Abschnitt dokumentiert. |
| `par.cfg` | Historisch Lesen, Anlegen und Schreiben im Datenordner. | Aktuell ausschliesslich lesend; geaenderte Fenstertitel stehen separat in `AHNWIN51.rekonstruktion.cfg` im Mandanten. |
| BDE-Netzdatei | `Session.NetFileDir := DatenVerzeichnis` im Anwendungsstart und in den Smoke-/Streamingtests. | BDE-Laufzeitdatei neben den Daten; Mehrbenutzer-/Benutzerrechte gesondert klären. |
| Hilfe | (Baseline) `AHNWIN50.chm` bzw. `AHNWIN51.HLP` wurde über `gDatenPfad` angesetzt. | Aktuell weiterhin datenpfadbasiert; historische Bereitstellung aus Installationsordnern/Altinstallationen noch im GUI-Workflow prüfen. |
| `foko.abk` | Explizit aus `ExtractFilePath(ParamStr(0)) + 'foko.abk'` (`Unit38.pas`, ca. 37–64). | Installationsressource oder benutzerveränderbare Daten? Herkunft/Schreibverhalten prüfen. |
| Start-/Versionsprüfung | `FileOpen('AHNWIN51.exe', …)` und `FileOpen('awd.db', …)` relativ zum CWD (`Unit1.pas`, ca. 9932–9958). | Erster Zugriff kann nach Entkopplung die falsche/nicht vorhandene EXE finden; zweiter hängt von der aktuellen BDE-/CWD-Basis ab. Explizite Pfadbasis festlegen. |
| BDE-Tabellen | DataModule-DFM enthält meist nur Dateinamen; FormCreate richtet `' '` als sitzungslokalen Standardalias für `gDatenPfad` ein und `alineu` setzt DatabaseName für Tabelle 1–22, 24–33, 35, 37 und 38 (`Unit1.pas`, ca. 9863–9882, 11556–11595). | Tabelle 23, 34 und 36 werden dort nicht gesetzt. DFM-Dateinamen und Laufzeitzuweisungen vor Umstellung vollständig abgleichen. |

### Datenbankdateien aus `DataModule2.dfm` (B3.1-Baseline; aktuelle Disposition siehe B3.3)

Die folgenden Tabellen sind über die DFM an Dateinamen ohne Pfad gebunden. Die effektive BDE-Basis kann zusätzlich vom Alias, `DatabaseName`, Session-Zustand und CWD abhängen.

| Tabellen | DFM-Dateiname | DFM-Zeile(n), ungefähr |
|---|---|---:|
| Table1, Table3, Table6–9, Table17 | `AWD.DB` / `awd.db` | 15, 246, 580, 799, 1015, 1227, 1858 |
| Table2 | `lc.db` | 227 |
| Table4 | `NUMRES.DB` | 462 |
| Table5, Table10, Table15, Table18 | `MRG.DB` | 478, 1443, 1682, 2069 |
| Table11 | `chnt.db` | 1546 |
| Table12 | `NM.db` | 1571 |
| Table13 | `LOC.db` | 1580 |
| Table14 | `OUTP.db` | 1651 |
| Table16 | `over.db` | 1776 |
| Table19 | `FKMG.db` | 2168 |
| Table20 | `FOKO.DBF` | 2186 |
| Table21 | `FKHF.DB` | 2252 |
| Table22 | `nol.db` | 2282 |
| Table24 | `VORF.DB` | 2316 |
| Table25 | `gedh.db` | 2357 |
| Table26 | `repso.db` | 2372 |
| Table27 | `alfls.db` | 2397 |
| Table28, Table30 | `ng2h` | 2433, 2489 |
| Table29 | `sour` | 2475 |
| Table31 | `adp` | 2528 |
| Table32 | `ftab` | 2547 |
| Table33 | `gede.db` | 2638 |
| Table34 | `LOC2.db` | 2651 |
| Table35 | `occ.db` | 2717 |
| Table36 | `lfbh.db` | 2735 |
| Table37 | `ndh.db` | 2766 |
| Table38 | `sour2` | 2785 |

**Runtime/table-name exceptions:**

- Table23 is created/configured for dBase imports; it has no fixed DFM `TableName` (`DataModule2.dfm`, about 2300–2303). OSB and AHNEN-DOS imports derive its database directory from the user-selected `OpenDialog1.FileName` and assign `kibu.dbf` or `ahnen.dbf` (`Unit3.pas`, about 8773–8793 and 8970–9048). These are selected **source directories**, not automatically the application's own data directory.
- Table14 temporarily gets `TableName := 'outp.db'` in `Unit17.pas` around 1368.
- Table34 and Table36 need explicit verification: although they have DFM filenames, they are omitted from the listed `alineu` DatabaseName assignments.
- GEDCOM import `gedein_5` created a Paradox table named `fsc` next to the EXE in the original (`Unit3.pas`, about 5176–5208) — an obstacle to a read-only installation. **B3.3:** `DatabaseName := gDatenPfad`. Cancellation paths close and delete the table; M10 bestätigt den Erfolgspfad (siehe unten).
- GEDCOM/AHNEN-DOS processing also creates/uses `ahntab` (`AHNImportExport.pas`, `TForm3.ahndosein`). Das Original erzeugte die Hilfstabelle ohne `DatabaseName` und erreichte den Datenordner nur über den Start-CWD-Wechsel; nach B3.4 landete sie im fremden CWD. **Korrektur 2026‑12‑06 (M13):** `local.DatabaseName := gDatenPfad` vor `CreateTable`, damit die Tabelle wieder im Datenordner entsteht. Ein `DeleteTable`-Cleanup ist weder im Original (`005B1D76..005B1D81`: nur `Close` + `Free`) noch in der Rekonstruktion vorhanden; bei Fehlern bleibt die angelegte Hilfstabelle bewusst liegen. Die benutzergewählte dBase-Quelle `Table23` bleibt unverändert.
- **Zuordnungsfehler behoben am 2026-12-02:** Im GEDCOM-Import wurde `fsc` im rekonstruierten Auswertungsblock fälschlich über `DataModule2.Table5` angesprochen; am Ende stand entsprechend `DataModule2.Table5.Close; DataModule2.Table5.DeleteTable`. Die Disassemblierung in `Projects_AhnenWin/Unit3.pas` an `005C4801–005C4AE0` und `005C5370–005C537F` verwendet stattdessen durchgängig den globalen Zeiger `gvar_02536860:TTable`. `AHNGlobals.pas` ordnet ihn als `gObjTextWert3` zu; `gedein_5` erstellt dieses Objekt mit `TableName='fsc'` und EXE-DatabaseName (`Unit3.pas`, ca. 5186–5208). Table5 am Komponentenoffset `$80` ist laut DFM `MRG.DB`, wird im selben Import als Ehe-Zieltabelle geöffnet und befüllt. Die Rekonstruktion verwendet nun `gObjTextWert3` in beiden fsc-Schleifen (Index, First/Next, EOF und Felder `v/m/k`) und für Close/Delete am Ende. Damit entspricht die Löschung dem Listing und bewahrt Table5/MRG.DB. **Laufzeitbestätigung M10 (2026‑12‑04):** Import des Musters auf frischer Wegwerfkopie; danach `fsc.DB`/`fsc.PX` abwesend, `MRG.*` bitgenau identisch, keine Datei-Zuwächse oder -Verluste, `AWD.DB` um 37 Personen ergänzt. Der Import war vorher nicht ausführbar: der Header-Loop hatte weder das `ReadLn` am Anfang (`005C011C`) noch die Endbedingung (`005C0D33`) und lief in einer Endlosschleife; beides ist jetzt nach dem Listing korrigiert. **Separate Beobachtung:** keine neuen Ehesätze (`Table5=6` vor/nach, `fsc.v/m` leer); ohne Originalvergleich (E1 blockiert) keine Aussage zum Originalverhalten.

### Bilder

- **Datenpfad-Leser:** Personenanzeige (`Unit1.pas`, ca. 10496–10539), Bildlisten (`5848–5994`), Bildwechsel (`12245–12296`), Familienblattdruck (`13609–13633`), Diagramme (`Unit13.pas`, ca. 1973–2040 und 3321–3325) greifen auf `gDatenPfad + 'bilder\…'` zu. `Unit32` verwendet `gDatenPfad + 'Bilder/'` (`Unit32.pas`, ca. 194–247). FormCreate legt `gDatenPfad + 'Bilder'` an (`Unit1.pas`, ca. 9850–9859). Groß-/Kleinschreibung und vereinzelte zusätzliche Separatoren prüfen.
- **EXE-Pfad-Schreiber/Verwalter:** Bild einfügen und entfernen bilden `ExtractFilePath(ParamStr(0)) + 'bilder\'` (`Unit1.pas`, ca. 12125–12230); `bild_entf` listet/archiviert ebenfalls unter dem EXE-Ordner und legt dort den Unterordner an (`13431–13484`). Das steht im Konflikt mit Datenpfad-Anzeige/Verzeichnisanlage.
- **Bildauswahl:** `Unit32` schreibt ausgewählte externe Bildpfade in `gBildPfad` (`Unit32.pas`, ca. 57–143); `FamblHTML` verwendet den Spezialpfad, wenn passend, sonst den Datenpfad (`Unit1.pas`, ca. 12534–12549). Diese Auswahl nicht versehentlich in einen generischen Datenordner umbiegen.
- **Import aus Verzeichnis:** `Unit1.pas`, ca. 7607–7649; Ziel-/Quellargumentreihenfolge der dortigen `CopyFile`-Aufrufe muss separat getestet werden.
- `bmpjpg1Click` und `sub_005FCB74` wechseln zwischen CWD, `Bilder` und abgeleiteten Dateinamen (`Unit1.pas`, ca. 13418–13515). Das ist ein eigener Pfad-/CWD-Ablauf.

### XML / HTML / CSS und Ressourcen

| Dateien | Zugriff/Fundstelle | Aktuelles Risiko |
|---|---|---|
| `lfbh2.xml`, `repso2.xml` | DFM `FileName`-Properties in `Forms/Form1.dfm`, ca. Zeilen 4626 und 4743; `TClientDataSet`, `Active=False`. | Relativ zum CWD. Öffnen/Schließen kann implizites Lesen/Schreiben bewirken; explizite `SaveToFile`-Aufrufe nicht gefunden. Laufzeitverhalten nachweisen. |
| `style.css`, `corr.css` | `Unit10.pas`, ca. 132–174; Lesen des Stylesheets, Erzeugen temporärer CSS-Datei, Löschen und Umbenennen. | CWD-relativ, löschend/schreibend; Fehler zwischen Delete/Rename kann das Stylesheet verlieren. |
| `ostern.xml` | `Unit10.pas`, ca. 245–309. | Wird relativ zum CWD geschrieben, aber mit `gDatenPfad + 'ostern.xml'` geöffnet. Pfade können auseinanderlaufen. |
| `chnt.xml` | `Unit1.pas`, ca. 11621–11694. | Relativ zum CWD geschrieben, danach aus Datenpfad geöffnet; mögliche Abweichung. |
| `fambl.htm` | Menü-Handler löscht CWD-relativ (`Unit1.pas`, ca. 1386–1387), Generator schreibt explizit in `gDatenPfad` und öffnet diesen Pfad (ca. 12424–12479, 12898). | Löschen und Erzeugen können unterschiedliche Dateien treffen. |
| `ofb.css` | Referenz in benutzergewähltem HTML-Export (`AHNDruckvorschau.pas`, `TForm16.SpeedButton6Click`). | M12-Sonde 2026-12-06: HTML speichert den relativen Verweis `ofb.css` im vom Nutzer gewählten Ziel, kopiert das Stylesheet aber nicht dorthin; die Datei bleibt nur im Datenordner. Browser-Auflösung im Zielordner ist daher ungeklärt/fehlerhaft, Asset-Kopie bleibt offen. |
| `c:\programme\xml\heri1\karteik.xml` | Harte URL in `Unit1.pas`, ca. 13203–13206. | Maschinenfester Fremdpfad; nicht durch Datenordner ersetzen, ohne Sollverhalten zu entscheiden. |
| PDF-Dateinamen | `Forms/Form13.dfm`, `Filename='xxx.pdf'`; `Unit13.pas` weist `VGr1/2.pdf`, `NGr1/2.pdf` zu. | Relativ zum CWD, falls PDF-Backend aktiv ist. Seit 2026-12-15 erzeugt WPPDFR2 echte PDFs ueber den portierten fpPDF; der Laufzeitpfad ist im Test `TestFpPdf` abgedeckt. |

### Benutzergewählte Pfade: Import, Export und Sicherung

Open-/SaveDialog-Dateien sind in aller Regel **explizite Benutzerziele**. Eine Pfadkorrektur darf sie nicht zwangsweise in den Datenordner umleiten. Zu prüfende Gruppen:

- GEDCOM-Import und Export: `Unit3.pas` (u. a. ca. 5153–5309, 7645–7680, 9741–9807, 11626–11689, 12867–12931, 13509–13595), Dialogfluss in `Unit26.pas` ca. 254–305.
- OSB-/AHNEN-DOS-Import: `Unit1.pas` ca. 3493–3594; `Unit3.pas` ca. 8768–8793, 8964–9048.
- Sicherungsdateien `.hej`: `Unit1.pas` ca. 10906–10939 und 11272–11298.
- Text-/HTML- und Berichts-Exporte: `Unit1.pas` ca. 5071–5092, 5415–5464, 14793–14826; `Unit3.pas` ca. 7289–7319; `Unit16.pas` ca. 186–226 und 601–632; `Unit18.pas` ca. 351–366; `Unit21.pas` ca. 67–110.
- Browser-„Speichern unter“ in `Unit10.pas` ca. 90–123; Diagramm als JPEG in `Unit13.pas` ca. 4640–4705.
- Die Dialoge stehen u. a. in `Forms/Form1.dfm`, `Form3.dfm`, `Form10.dfm` und `Form13.dfm`. Nicht alle DFM-Dialoge weisen `InitialDir` aus; Dialogverhalten/CWD separat erfassen.

### Temporäre Dateien und relative Nebenwirkungen

- `FileListBox2` hat in `Forms/Form1.dfm` ca. Zeilen 561–569 Maske `_q*.*`; FormClose löscht alle gelisteten Dateien (`Unit1.pas`, ca. 10130–10145). CWD-Basis und Löschumfang prüfen.
- `vorfa.txt`, `kn.txt` werden CWD-relativ beim Schließen gelöscht (`Unit1.pas`, ca. 10178–10181); passender Erzeuger nicht gefunden.
- `fambl.htm` und `nvbez.HTM` werden CWD-relativ gelöscht (`Unit1.pas`, ca. 1386–1387 und 7506–7507); `corr.css` wird CWD-relativ erzeugt (`Unit10.pas`, ca. 151–173).
- BDE-Hilfstabellen `fsc` und `ahntab` siehe Abschnitt BDE.

## CWD-Wechsel mit Nebenwirkungen — aktueller Stand nach B3.4 (Langpfad-Fallback ausgenommen)

| Stelle | Früher | Heute |
|---|---|---|
| Start (`AHNStart.pas`) | Prozess-CWD auf Datenordner gesetzt | **Entfernt.** `DatenpfadVorbereiten` löst nur auf und prüft `AWD.DB`. |
| BDE-Alias (`FormCreate`) | Alias `'.'` plus Start-CWD | ≤120 Zeichen: absoluter Alias, kein Wechsel. >120 Zeichen: `'.'` und **ein** gezielter `SetCurrentDir(gDatenPfad)` (BDE-Limit, dokumentiert). |
| Bild einfügen / BMP→JPEG | `ChDir` in `bilder\`, danach zurück | `OpenPictureDialog1.InitialDir`; keine CWD-Änderung. |
| `bild_entf`, Bilderübernahme | `ChDir` in Bild-/Datenordner | Entfernt; alle Namen absolut. |
| Importabläufe (`AHNENDOSeinlesen1Click`, `OSBeinlesen1Click`) | CWD sichern und mit `ChDir(voldir)` restaurieren | Lokale Sicherung/Restore bleibt als Schutz; `voldir` ist jetzt der geerbte CWD, es gibt keinen persistenten Wechsel. |
| GEDCOM-Import | am Ende `ChDir(gDatenPfad)` | **Entfernt**; `listen_akt` und Tabellen laufen über Alias/explizite Namen. |
| `FileListBox2` (`_q*.*`) | CWD-relativ gelesen und gelöscht | `Directory := gDatenPfad`; Löschen mit absoluten Namen. |
| Dialoge | teils ohne `InitialDir` | Bilddialoge nutzen jetzt `InitialDir`; benutzergewählte Save-/Open-Ziele bleiben bewusst beim Benutzer. |

## Historische offene Punkte und aktueller Stand (Prüfdatum 2026-12-05)

Die folgenden Einträge stammen aus der B3.1-Bestandsaufnahme vor Umsetzung. Sie sind keine aktuellen offenen Entscheidungen, soweit unten ein Beschluss/Ergebnis genannt ist. Aktuelle Abnahme-Lücken stehen danach.

### Beschlossene oder erledigte Punkte

1. Relative Argument-/INI-Pfade: Bezug zum beim Start geerbten CWD, einmalig eingefroren; absolute Pfade bleiben absolut (B3.2).
2. Start-CWD-Wechsel ist für Pfade bis 120 Zeichen entfernt (B3.4). Der dokumentierte BDE-Fallback >120 Zeichen setzt ihn weiterhin gezielt auf den Datenordner.
3. BDE-Netzdatei, normaler Alias, Tabellen 34/36 und GEDCOM-`fsc` sind explizit an die Datenbasis gebunden; Bildpfad-Umstellung ist mit der M5-Sonde Ende-zu-Ende verifiziert; `foko.abk` bleibt Installationsressource (B3.3).
4. `Table5.DeleteTable`-Risiko ist statisch und per M10 geklärt: gelöscht wird `fsc`, `MRG.*` bleibt bitgenau erhalten.

### Noch offene Abnahme-Lücken

1. Herkunft/Rolle der Hilfe und Legacy-Bilder neben der EXE muss für Umgebungen mit Altinstallationen festgehalten werden; vorhandene externe Bildpfade (`gBildPfad`) bleiben ausdrücklich erhalten.
2. `ahntab` im AHNEN-DOS-Import: M13-Sonde 2026‑12‑06 ausgewertet — Erfolg (2 Personen importiert, Hilfstabelle im Datenordner, Quelle bitgleich), Abbruch (keine Tabelle, keine Zuwächse), Fehler (Exception, Hilfstabelle bleibt ohne `DeleteTable` liegen). Kein CWD-/Installationsartefakt, kein Originalvergleich. Abnahme für die Rekonstruktion erbracht.
3. Bildanzeige/-wechsel/-einfügen/-entfernen, `par.cfg`-Persistenz und HTML/CSS/Bild-Assets auf Wegwerfkopien prüfen (M5/M6/M7/M12). Die Bildpfade/-namen und Dateioperationen liegen seit B4.3 im Service `AHNBildService.pas`; die Bilder bleiben unter `gDatenPfad + 'bilder\'`, der Einfüge-Zaehler `Chr(61)` ist historisch bedingt unverändert. Die M5-Sonde auf frischer Wegwerfkopie ist 2026-12-05 bestanden (Anzeige, Bildwechsel, Einfügen, Entfernen); Originalvergleich und Installationsmanifeste fehlen weiterhin. Der Code für das Legacy-33-Byte-Format wurde 2026-12-05 in `AHNKonfiguration.pas` korrigiert; Build und 93 DUnit-Tests sind grün. Der GUI-Persistenznachweis ist 2026-12-05 mit der M6-Sonde erbracht: fehlende/leere/kurze/gültige `par.cfg` starten ohne Streamfehler, und ein über den echten `FormClose`-Pfad gespeicherter Fenstertitel wird beim Neustart gelesen. M12-Rekonstruktionssonde 2026-12-06 bestätigt `.hej`-/HTML-Zielauswahl und identifiziert die nicht mitkopierte `ofb.css`; der bytegenaue Golden-Vergleich der Rekonstruktion ist als DUnit-Integrationstest umgesetzt (2370 B bytegleich zu `Test.hej`); ein Originalvergleich bleibt E1-offen. M13-Sonde 2026-12-06: dBase-Import aus fremdem CWD, Erfolg/Abbruch/Fehler, `ahntab` nach Korrektur im Datenordner und Quelle bitgleich.
4. Sicherung, benutzergewählte Import-/Exportziele und dBase-Quellverzeichnis getrennt prüfen; die Quelle darf nicht verändert oder in den Datenordner umgelenkt werden (M12/M13). Für M12 sind `C:\ProgramData\AHNENWIN_Test2\Data.hej` und `C:\ProgramData\Test.hej` als gleiche Originaldateien benannt; der vollständige BDE-Ausgangs-Snapshot nach Einlesen ist als `Tests/Fixtures/M12` mit Hashes im `MANIFEST.md` gesichert und liegt dem Golden-Test zugrunde.
5. M14-Sonde 2026‑12‑06: vollständiger BDE-/App-Start mit 150‑Zeichen-Datenpfad, fremdem CWD und schreibgeschützter Installation geprüft — Fallback greift, Installation/fremdes CWD 0 Diffs; kein Originalvergleich. Keine Scope-Einschränkung nötig.
6. DFM-ClientDataSet-XML-Verhalten und `_q*.*`-Löschumfang bleiben nur offen, falls die entsprechenden Funktionen weiterhin im E3-Abnahmescope liegen; dafür jeweils vor/nachher Manifeste auf einer frischen Kopie sichern.

**Kernabnahme für E3 (aktualisiert 2026-12-06):** Start aus fremdem CWD mit schreibgeschützter Installation und separatem, beschreibbarem Datenordner. Der dokumentierte A9-Nachweis deckt nur den Start-/Tabellenzugriff für ≤120 Zeichen sowie Legacy-Start ab; er ist keine Abnahme der übrigen Datei-Workflows. M5 (Bilder), M6 (33-Byte-`par.cfg` samt GUI-Persistenz), M7 (Familienblatt-HTML) und die Rekonstruktionssonde M12 sind auf Wegwerfkopien geprüft; M12 fand die fehlende `ofb.css`-Kopie. `Data.hej` und `Test.hej` sind laut Nutzer die identische Original-Import-/Erwartungsdatei (2370 B, SHA-256 `F6EE40FEFCE09073F8056BE4AB8A39A0A49219CB10397F6D5BAF7EAFAA61BF71`). Der vollständige BDE-Snapshot ist als versionierte Fixture `Tests/Fixtures/M12` (162 Dateien, 683259 B, `MANIFEST.md`) eingefroren; der bytegenaue Golden-Integrationstest ist umgesetzt und berichtet 2370 B, SHA-256 `F6EE40FEFF…`, bytegleich zu `Test.hej`. Der Fixture-/Manifest-Schritt ist damit nicht mehr offen; der im Auftrag genannte Weg über `AHNENWIN_Empty` wurde nicht nachgeholt, die Provenienz aus `AHNENWIN_Test2` ist im `MANIFEST.md` dokumentiert. W3 ergänzt vier DUnit-Gates für den echten `TForm1`-Bildertausch auf der TEMP-Kopie; kein visueller Originalvergleich. M13 ist für die Rekonstruktion geprüft (dBase-Import, `ahntab` im Datenordner, Erfolg/Abbruch/Fehler); alle betreffenden Fälle haben weiterhin keinen Rekonstruktions-Original-Paarvergleich. Für jeden offenen Fall frische Kopie und Vor-/Nachher-Manifeste über Installation, CWD, Daten, Quelle und Ziel erfassen. M14 ist für die Rekonstruktion abgedeckt (150‑Zeichen-Datenpfad, fremdes CWD, read-only Installation, erwarteter CWD-Wechsel in den Datenordner, 0 Diffs außerhalb des Datenordners); der Originalvergleich bleibt offen.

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
