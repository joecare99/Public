# AHNENWIN 5.1 - Namens- und Architekturkonvention (ab 2026-11-30)

## 1. Ziel

Die Rekonstruktion ist abgeschlossen (659/659 Methoden). Die naechste Stufe macht
den Code wartbar, ohne die Verhaltenstreue und die Rueckverfolgbarkeit auf den
Original-Binary zu verlieren:

1. **Sprechende Properties/Komponenten** mit 3-Zeichen-Typpraefix (View-Schicht).
2. **MVVM-inspirierte Aufgabentrennung**: View (Form) -> ViewModel -> Model und Services.
3. **Automatisierte Gates** fuer neue/geaenderte Logik: DUnit-Unit-Tests sowie klar markierte, ueber `tests.cmd` laufende Integrationstests auf Wegwerf-Fixtures.

## 2. Typpraefixe (3 Zeichen, verbindlich)

| Praefix | Komponententyp | Beispiel |
|---|---|---|
| `btn` | TButton | `btnFertig` |
| `bbt` | TBitBtn | `bbtAbbruch` |
| `sbt` | TSpeedButton | `sbtDrucken` |
| `lbl` | TLabel | `lblGenerationen` |
| `edt` | TEdit | `edtGenerationen` |
| `mem` | TMemo | `memKommentar` |
| `chk` | TCheckBox | `chkQuellen` |
| `rad` | TRadioButton | `radAlleMarkieren` |
| `cmb` | TComboBox | `cmbListenart` |
| `pan` | TPanel | `panQuellen` |
| `pag` | TPageControl | `pagHaupt` |
| `tab` | TTabSheet | `tabListe` |
| `grd` | TStringGrid / TDrawGrid | `grdFehler` |
| `lst` | TListBox | `lstDateien` |
| `img` | TImage | `imgWappen` |
| `shp` | TShape | `shpRahmen` |
| `scr` | TScrollBar | `scrVertikal` |
| `scb` | TScrollBox | `scbGrafik` |
| `pnt` | TPaintBox | `pntGrafik` |
| `upd` | TUpDown | `updGenerationen` |
| `spn` | TSpinEdit | `spnJahr` |
| `tbl` | TTable | `tblPersonen` |
| `qry` | TQuery | `qrySuche` |
| `dsc` | TDataSource | `dscPersonen` |
| `fld` | TField-Nachkomme | `fldPersonNummer` |
| `dbg` | TDBGrid | `dbgPersonen` |
| `dbe` | TDBEdit | `dbeName` |
| `dbt` | TDBText | `dbtName` |
| `dlg` | TOpenDialog/TSaveDialog | `dlgOeffnen` |
| `tmr` | TTimer | `tmrVerzoegerung` |
| `prg` | TProgressBar | `prgFortschritt` |
| `grp` | TGroupBox | `grpOptionen` |
| `rgr` | TRadioGroup | `rgrModus` |
| `mnu` | TMainMenu/TMenuItem | `mnuDatei` |
| `wb` | TWebBrowser | `wbBrowser` |
| `qrp` | TQuickRep | `qrpListe` |
| `qrl` | TQRLabel | `qrlTitel` |
| `qrt` | TQRDBText | `qrtZeile` |

Regeln:
- Der Semantikteil kommt aus dem DFM-`Caption` (bereinigt, ohne Sonderzeichen),
  aus der Verwendung im Code oder - falls beides fehlt - aus der Rolle im Form.
- Nummerierte Namen ohne Caption behalten ihre Ordnungszahl nur als letztes
  Segment (`edtWert1`, `edtWert2`), nie als alleinigen Namen (`edt1`).
- Tabellenfelder folgen `fld<Entitaet><Feld>`, z.B. `fldPersonNummer` statt
  `Table1Nummer`. Die Entitaet wird ueber die Tabelle bestimmt (Table1=Person,
  Table5=Ehe, Table9=Kind, Table10=Ehe, Table14=Liste, Table17=Person_alt,
  Table18=Ehe_alt, Table24=Ahnen, Table38=Quelle, ...).
- **Eventhandler-Namen bleiben unveraendert** (sie sind Teil der DFM-Verdrahtung
  und der Originaladressen). Nur die Properties werden umbenannt.
- Die Offset-Kommentare (`//2F0`, `//944`, ...) bleiben unveraendert: sie sind
  die Originaladressen und jederzeit mit dem Disassembly vergleichbar.

## 3. MVVM-inspirierte Aufgabentrennung

Das ist eine Rollenverteilung, kein MVVM-Framework. VCL-Events und bestehende
DFM-Bindungen bleiben erhalten. Neue Aufrufe sind normale Delphi-Methoden;
es werden weder `NotifyPropertyChanged` noch `ICommand` oder ein neues
Binding-System eingefuehrt.

- **View / Code-Behind**: Reagiert auf VCL-Events, liest Controls aus, ruft
  das ViewModel auf und stellt dessen Ergebnisse dar. Fokus, Cursor und
  Grid-Aktualisierung bleiben hier. Modal-Dialoge werden schrittweise hinter
  `IAHNDialogDienst` gekapselt; die produktive Implementierung bewahrt VCL-
  Verhalten, Tests verwenden einen strikten Mock mit vorgegebenen Antworten
  und Aufrufprotokoll. Neue/geänderte Logik erhält benannte DUnit-Gates in
  `tests.cmd`; BDE-abhängige Fälle sind Integrationstests auf frischen
  Wegwerfkopien, keine Tests gegen Produktiv- oder Golden-Dateien.
- **ViewModel**: Bereitet Daten fuer die View auf (z. B. Anzeigetexte und
  Grid-Zeilen), nimmt Benutzeraktionen entgegen und delegiert sie an Model
  oder Service. Es kennt keine Forms oder Controls und fuehrt weder
  BDE-Zugriffe noch Dateioperationen selbst aus.
- **Model**: Haelt Fachdaten und kapselt deren Lesen und Schreiben. Das
  bestehende Datenmodul und seine Tabellen/Datenquellen bleiben die Basis
  fuer den BDE-Zugriff und die bestehenden DFM-Bindungen.
- **Legacy-Ausnahme bei daten-gebundenen VCL-Formularen**: Zur Bewahrung der
  vorhandenen DFM-/DataSource-Bindungen darf Code-Behind weiterhin Felder aus
  `DataModule2` lesen oder bearbeiten. Neue, reine Formatierung und
  Darstellungsentscheidungen sollen im ViewModel liegen; neue BDE-Zugriffe
  sollen nicht in ViewModels eingefuehrt werden. Diese Ausnahme ist kein
  Beleg fuer eine vollstaendige View -> ViewModel -> Model-Kapselung. Eine
  spaetere Daten-Snapshot-Grenze waere ein separates Refactoring mit eigenem
  Regressionstest.
- **Services**: Fuehren die eigentliche fachliche oder technische Arbeit aus,
  z. B. Berechnungen, Bilddateioperationen oder Export. Bei Bedarf greifen
  sie ueber das Model auf Fachdaten zu. Model und Services kennen weder
  View noch ViewModel.
- Die urspruenglichen Methoden bleiben als **duenne Kompatibilitaets-Wrapper**
  erhalten (Name + Originaladresse + Aufruf ins ViewModel). Damit bleiben
  CrossReference, Adresskommentare und das Verhalten dokumentiert.

Die Rollen werden schrittweise bei den im [Wartungsplan](Wartungsplan.md)
priorisierten Ablaeufen eingefuehrt. Vorhandene ViewModels werden nicht
allein wegen einer Abweichung von diesem Zielbild umgebaut.

**Fortschritt (2026-11-30):** umbenannt und mit ViewModel versehen sind
Unit19 (`Unit19VM`), Unit11 (`Unit11VM`), Unit13 (`Unit13VM`) und Unit10
(`Unit10VM`). Die DUnit-Suite umfasst 32 Tests (Helper, ViewModels,
UI/DB-Smoke). Dieser Stand beschreibt die damalige Einfuehrung, nicht die
Abnahme nach dem heutigen Zielbild.

**Fortschritt (2026-12-05, B4.3):** Bildsuche, Namensbildung und
Dateioperationen der Personenanzeige liegen im Service `AHNBildService.pas`;
`TAnzeigeViewModel.PersonenbildArt` delegiert dorthin und bereitet JPG-/
BMP-Kandidaten sowie den Original-Zaehler auf. `TForm1` aktualisiert nur
`Image1` und `UpDown1`. Nicht gleichartige Bildbloecke (Bildgalerie
`TabSheet9Show`, `bild_entf`, `bmpjpg1Click`) bleiben bewusst in der View.
Vor dem W3-Pilot umfasste die DUnit-Suite 109 Unit-Tests plus 3 Golden-Integrationstests (2026-12-06). Nach W3: 114 Unit-Tests plus 4 Golden-Integrationstests (0 Fehler).

**Testbarkeitsgrenze (W1 und W2 abgenommen 2026-12-06):** Neue und
geaenderte Logik erhaelt benannte DUnit-Gates. Der Dialogablauf der
Datensicherung ist ueber `IAHNDialogDienst` (`AHNDialogDienst.pas`) hinter
einen Produktionsadapter gekapselt; `TStriktDialogDienstMock` liefert
Antworten in vorgegebener Reihenfolge und protokolliert jeden Aufruf. Die
reine Funktion `SicherungsDialogAblauf` enthaelt die Ja/Nein/Abbrechen-
Entscheidung ohne BDE und ohne Formular; `TForm1.datsich` uebernimmt nur noch
die VCL-Ausfuehrung. Weitere `MessageDlg`/`ShowMessage`/`InputQuery`-Aufrufe
bleiben bewusst unangetastet. Die schmale Sicherungsschnittstelle
`IAHNSicherung` (`AHNSicherung.pas`) umschliesst den echten BDE-Leser und
`.hej`-Schreiber; der Adapter injiziert nur fuer die Testdauer den W1-Mock.
Der Golden-BDE-Integrationstest (`AHNGoldenTests.dpr`) ist ueber `tests.cmd`
registriert und laeuft ausschliesslich auf einer frisch angelegten Temp-Kopie
des versionierten Snapshots `Tests/Fixtures/M12`.
`Data.hej` und `Test.hej` sind unveraenderliche Eingabe-/Erwartungsdateien;
Bytes werden exakt verglichen, Datennebenwirkungen gegen einen Kontrolllauf
getrennt geprueft. Fehlende Fixtures sind ein klarer Testfehler bzw. expliziter
Skip mit Ursache, niemals ein gruener Fallback.

**W3 Frame-Pilot (2026-12-06):** `TabSheet9` hostet nun `TBilderGalerieFrame`
(`AHNBilderGalerie.pas`, `BilderGalerie.dfm`). Der Frame besitzt die 25
Bildslots und sechs lokalen Beschriftungen; der Host reicht Datenpfad,
Personennummer, Nachname und Vorname als expliziten Kontext und bleibt
Eigentuemer der BDE-Abfrage sowie des Hauptbildes `Image1`. Es gibt keinen
versteckten Zugriff des Frames auf globales `Form1`. `TForm1.TabSheet9Show`,
`TabSheet9Exit` und `Image2Click` bleiben als adress-/DFM-kompatible Wrapper.
Zehn `TestBilderGalerie`-DUnit-Faelle pruefen echtes Frame-DFM-Streaming,
Slotzuordnung bis `y`/`Image26`, Personenwechsel, Exit-Cleanup, Klickauswahl,
Ja/Nein-Tausch, Dateiunveraendertheit bei Nein, Bestaetigung/Neuladen und den
isolierten Host-Callbackvertrag; ein Golden-Integrationstest prueft die Frame-
Einbettung in der Form1-DFM. Ein End-to-End-DUnit-Gate des echten Form1-
TabShow-/Klickdatenflusses ist noch offen.
Der bestaetigte Originalablauf fragt ueber `IAHNDialogDienst` mit den Originalparametern
`mtCustom`, `[mbYes, mbNo]`, Default 0; danach laesst der Host `Image1` aktualisieren. Das
Legacy-Verhalten `Image26` nicht verbergen/nicht leeren und das doppelte
Verbergen von `Image22` bleiben absichtlich erhalten. Visueller Vergleich
gegen das Original bleibt offen.

**Abnahme E4 (2026-12-05):** Alle drei priorisierten Ablaeufe haben benannte
Teilschritte: `FormCreate` (B4.1, 12 Schritte), `anzeigen` (B4.2, 9 Schritte)
und die Bildoperationen (B4.3, Service + ViewModel + View). Reine
Sichtdaten-Aufbereitung liegt in `AHNAnzeigeVM.pas` und `AHNHelpers`, die
UI-Aktualisierung bleibt in `TForm1`, Datei- und Facharbeit liegt in den
Services `AHNBildService` und `AHNKonfiguration`. Der direkte Zugriff auf
`DataModule2` im Code-Behind bleibt die oben beschriebene, ausdruecklich
dokumentierte Legacy-Grenze der datengebundenen VCL-Formulare; sie ist kein
Beleg fuer eine vollstaendige View->ViewModel->Model-Kapselung. Die M2-Sonde
auf einer frischen Wegwerfkopie bestaetigt Personenwechsel, leere Felder und
Familienbezuege fuer alle acht Personen; der Originalvergleich ist davon
getrennt und bleibt in E1 blockiert.

## 6. Globale Variablen (gvar_* -> sprechende Namen)

Alle 351 in `AHNGlobals.pas` deklarierten `gvar_<ADRESSE>`-Variablen wurden
umbenannt (6159 Ersetzungen in 30 Units und 2 Docs). Kein `gvar_` bleibt im
Quelltext; die Originaladresse steht unveraendert im Kommentar hinter der
Deklaration.

Namensschema: `g` + Typpraefix (`Int`, `Str`, `Num`, `Boo`, `Lst`, `Frm`,
`Arr`, `Ptr`, `Obj`) + Rolle + optional Einheit/Ordinal.

Bekannte Globale haben semantische Namen, z.B.:
`gvar_0253692C -> gModus`, `gvar_02536BA0 -> gJahresFilter`,
`gvar_02536B9C -> gDatenPfad`, `gvar_0061F028 -> gListenTitel`,
`gvar_0061F050 -> gSortierteNamen`, `gvar_0061F054 -> gSortierteKekZeilen`,
`gvar_0061F01C -> gNummernKette`, `gvar_0061F040 -> gSuchKette`,
`gvar_0061F120 -> gGrafikSkala`, `gvar_011AE1C4 -> gChartRasterA`,
`gvar_019764C4 -> gChartRasterB`, `gvar_0061F30C -> gPersonenSpiegel`,
`gvar_02536960 -> gHtmlDatei`, `gvar_0061F0A0 -> gBildPfad`.

Die uebrigen (haeufig unbenutzten) Reservevariablen folgen dem Schema
`gIntReserveNN` / `gStrTextWertNN` usw.; sie bleiben ausschliesslich zur
Adressdokumentation erhalten.

## 4. Tests

- `Tests/AHNTests.dpr`: DUnit-Konsolenläufer (`TextTestRunner`), headless.
- `Tests/TestHelpers.pas`: reine Helper (zahl6, datumNormalisieren,
  jahrFilterText, datumAusFeldern, ucase, roem).
- `Tests/TestViewModel.pas`: ViewModel-Methoden ohne UI.
- `Tests/TestSmoke.pas`: erzeugt DataModule2 und die Formen gegen das konfigurierte
  BDE-Datenverzeichnis und prueft Komponenten/Initialisierung.
- Dialoge werden für testbare Abläufe hinter `IAHNDialogDienst` abstrahiert.
  Der Produktionsadapter ruft VCL auf; DUnit-Mocks liefern Antworten und
  protokollieren/prüfen Aufrufe. Der Dienst ersetzt weder die fachliche
  Sicherungslogik noch den echten Schreiber in Integrationstests.
- BDE-Integrationstests laufen über dieselbe DUnit-Suite, aber ausschließlich
  auf zur Laufzeit frisch angelegten Wegwerfkopien. Eingabe-Fixtures und Golden
  Referenzen sind schreibgeschützt; fehlende Fixture/Voraussetzung muss als
  expliziter Fehler/Skip mit Begründung erscheinen und darf nicht als Erfolg
  gezählt werden.
- `tests.cmd` im Projektwurzelverzeichnis: baut und startet die Suite samt
  registrierten Unit- und Integrationstests.

## 5. Verifikation nach jeder Aenderung

- `.\build.cmd` -> `[build] SUCCESS`
- `measure.ps1` auf allen geaenderten Dateien (Units/DFM: kein BOM, CRLF,
  tabs=0, shy=0; Docs: BOM+CRLF)
- `tests.cmd` -> alle Tests gruen
- `svn commit` mit exakt den geaenderten Dateien (nie `chunk8_dump2.txt`)
