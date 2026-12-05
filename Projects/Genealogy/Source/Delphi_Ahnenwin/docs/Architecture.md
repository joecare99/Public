# AHNENWIN 5.1 - Namens- und Architekturkonvention (ab 2026-11-30)

## 1. Ziel

Die Rekonstruktion ist abgeschlossen (659/659 Methoden). Die naechste Stufe macht
den Code wartbar, ohne die Verhaltenstreue und die Rueckverfolgbarkeit auf den
Original-Binary zu verlieren:

1. **Sprechende Properties/Komponenten** mit 3-Zeichen-Typpraefix (View-Schicht).
2. **MVVM-inspirierte Aufgabentrennung**: View (Form) -> ViewModel -> Model und Services.
3. **Tests** fuer alle neuen/geaenderten Helper und ViewModel-Methoden (DUnit).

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
  das ViewModel auf und stellt dessen Ergebnisse dar. Dialoge, Fokus, Cursor
  und Grid-Aktualisierung bleiben hier.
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
Die DUnit-Suite umfasst 93 Tests.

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
- `tests.cmd` im Projektwurzelverzeichnis: baut und startet die Testsuite.

## 5. Verifikation nach jeder Aenderung

- `.\build.cmd` -> `[build] SUCCESS`
- `measure.ps1` auf allen geaenderten Dateien (Units/DFM: kein BOM, CRLF,
  tabs=0, shy=0; Docs: BOM+CRLF)
- `tests.cmd` -> alle Tests gruen
- `svn commit` mit exakt den geaenderten Dateien (nie `chunk8_dump2.txt`)
