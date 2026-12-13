# MVVM-Umbau des Hauptfensters – Übergabe

Arbeitskopie: `C:\Projekte\Lazarus\Public_Genealogy\Projects\Genealogy\Source\Delphi_Ahnenwin` (nicht die frühere Delphi-Arbeitskopie).

Ziel: `TForm1` ist View. DFM-Handler stoßen Anwendungsfälle an; sie führen deren Schritte nicht selbst aus. ViewModels vermitteln Befehle und Zustand, Anwendungsdienste koordinieren den Ablauf, die Datenschicht besitzt die BDE-Operationen, und jedes Formular konfiguriert seine eigenen Controls. Nach Anwendungsfällen schneiden, nicht pro Tabelle oder Control einen Wrapper erzeugen.

## Erster Schnitt: Listenvorschau

- `TForm1.druck` und `QRDefault` sind Legacy-Einstiege mit jeweils einem Aufruf an `AHNListenvorschauKomposition`; erst dort werden ViewModel, vorhandene Daten und Formulare verdrahtet.
- `Units/AHNListenvorschauDienst.pas` hält die bisherige Reihenfolge: `Table14` schließen, Vorschauwerkzeuge setzen, Report- und Vorschau-Standard herstellen, Report binden, dieselbe Tabelle wieder öffnen. Der Dienst kennt weder `Form1` noch die globalen Formularinstanzen oder BDE-Klassen.
- `Units/AHNZentralerBericht.pas` und `Units/AHNDruckvorschau.pas` konfigurieren ihre eigenen Controls; `Units/AHNDatenmodul.pas` liefert die vorhandene `Table14` und öffnet sie wieder. Kein neues Produktionsdataset.
- `ViewModels/AHNListenvorschauVM.pas` erhält die benötigten Schritte als Callback-Ports und hat keine globalen Formular- oder Datenmodulreferenzen. `Form15`/`Form16` werden in der Komposition beim Aufruf verdrahtet, da sie später als `Form1` entstehen.
- `Tests/TestListenvorschau.pas` prüft Reihenfolge, Weitergabe der Datenquelle und Titel sowie den Abbruch vor dem erneuten Öffnen bei Bindefehler. Die QuickReport-Kompatibilitätsschicht rendert keine Vorschau; kein visueller Drucknachweis.

## Zweiter Schnitt: Druck der globalen Suche

- `TForm1.drucken1Click` delegiert an `GlobaleSucheDruckbefehlAusfuehren` in `Units/AHNGlobaleSucheDruckKomposition.pas`; Dialoge und globale Formular-/Datenmodul-Instanzen werden dort verdrahtet, nicht im Host oder ViewModel.
- `TGlobaleSucheDruckViewModel` delegiert den UI-Befehl an `TGlobaleSucheDruckDienst`. Der Dienst besitzt die Folge Modus setzen → Treffer prüfen/Meldung → Titel abfragen/Abbruch → Berichtsdaten binden → vorhandene Table16 öffnen → Berichtskopf setzen → Vorschau konfigurieren.
- `TForm15` besitzt `RichteGlobaleSucheEin` und `SetzeGlobaleSucheKopf`; `TForm16` besitzt `BereiteGlobaleSucheVorschauVor`; `TDataModule2` kapselt Trefferanzahl, die vorhandene Table16 und das Öffnen. Es wird kein zusätzliches Dataset erzeugt.
- `Tests/TestGlobaleSucheDruck.pas` deckt Reihenfolge, Titel/Datenquellenbindung, keine Treffer und Titelabbruch ab.

## Dritter Schnitt: Quellenliste

- `TForm1.Quellenliste1Click` delegiert jetzt vollständig an `QuellenlisteDruckbefehlAusfuehren` in `Units/AHNQuellenlisteDruckKomposition.pas`.
- `TQuellenlisteDruckDienst` orchestriert Kontext setzen → Sanduhr → vorhandene Quellenliste erzeugen/keine-Quellen-Zweig → Vorschau vorbereiten → `Table14` öffnen → Standardcursor. Das ungewöhnliche Legacy-Verhalten bei fehlenden Quellen bleibt erhalten: Die Methode zeigt die Meldung und verlässt den Ablauf, ohne den Cursor explizit zurückzusetzen.
- `TDataModule2.ErzeugeQuellenliste` kapselt den Zugriff auf die bestehende `Table38` (Index `tit`) und leert/befüllt die vorhandene `Table14` in gleicher Reihenfolge, einschließlich der führenden Leerzeile. `TForm15.SetzeQuellenlisteSpalten` und der vorhandene Listenvorschaupfad konfigurieren den Report; es werden keine Datasets dupliziert.
- `Tests/TestQuellenlisteDruck.pas` prüft Reihenfolge/Einspaltenlayout sowie den frühen Zweig ohne Quellen.

## Vierter Schnitt: Orts- und Namenslisten

- Die Einstiegspunkte `TForm1.Probandenname1Click`, `frbestimmtenOrt1Click`, `allePersonen1Click` und `allePersonen2Click` delegieren an `Units/AHNOrtslisteDruckKomposition.pas`; die „alle Personen“-Aufrufer umgehen nun die alten DFM-Handler-Klickketten und reichen den Fall direkt als Befehl weiter.
- `TOrtslistenDruckDienst` führt vier Anwendungsfälle (Orte nach markiertem Namen / für alle Personen; Namen an einem Ort / alle Namen) mit Modus-, Leer-Daten-, Abbruch-, Treffer- und Vorschauzweigen aus. Port und Dienst sind ohne VCL/BDE über `Tests/TestOrtslisteDruck.pas` prüfbar.
- Der fachliche Druckmodus ist `TOrtslistenModus` (Enumeration), nicht mehr ein Magic-String im Dienst. Nur die Kompositionsgrenze konvertiert zur Laufzeit in die Legacy-Kennungen für `gModus`; die übrigen alten Berichte/Exports erwarten weiterhin Strings.
- `TDataModule2.SammleOrtsliste` kapselt die Schleifen über bestehende `Table8`, `Table10` und `Table13`; `SchreibeOrtsliste` verwendet weiterhin `Table14`. Keine Datasets neu angelegt. Reportspalten, Titel und Listenvorschau werden über Bericht-/Kompositionsmethoden konfiguriert.
- Die vorhandene Sortierung (`TStringList.Sorted`, `dupIgnore`), die Orts-/Namensfilter einschließlich der Lebensort-`Pos`-Regel, Partnerorte, leere erste Zeile, A4-Spaltenzahl und Daten-/Cursor-Reihenfolge bleiben erhalten. Die mehrfachen alten `aus1`-/Tab-/Speicheraufrufe der Menüpfade sind ausdrücklich im Port nachgebildet.
- Unit-Tests prüfen erfolgreichen Ortslistenpfad, den ausgewählten Namen vor dem Auswahlwechsel, Ort-Dialogabbruch, leere Treffer und den „alle Personen“-Einstieg. Nach dem vollen `tests.cmd`-Lauf mit Enum: **259 Unit-Tests + 48 Golden-Tests bestanden**, Build erfolgreich, StreamCheck 49/49, `checkimpl.py`/`checkevents.py` je 0 Meldungen. Golden ist vollständig und ohne Abbruch durchgelaufen.

## Fünfter Schnitt: Personenlisten

- `Einzelpersonenmarkieren1Click` und `Einzelpersonen1Click` delegieren an `PersonenlisteDruckbefehlAusfuehren(plaEinzelpersonen)`; `DoppelteEintrge1Click` delegiert an den Mehrfachtreffer-Fall. Die Handler enthalten nur noch den jeweiligen Befehl.
- `TPersonenlisteDruckDienst` koordiniert Vorbereitung/Dialog, Mindestanzahl, Scan, Fortschrittsabschluss, Datenwiederherstellung, Raster-/Keine-Treffer-Zweig sowie Berichtsvorbereitung. Ein Dialogabbruch verlässt den Ablauf vor jedem BDE-Scan.
- `TDataModule2` scannt mit den vorhandenen Tabellen, befüllt weiterhin `Table14` und stellt Index, Cursorposition und deaktivierte Controls wieder her. Es werden keine Dataset-Kopien angelegt. Das Öffnen der Berichtsdaten liegt im Daten-Port; die Ansicht konfiguriert nur Bericht und Vorschau.
- Der Mehrfachtreffer-Dialog `Form35` behält unverändert seinen `gIntWert140..150`-/`gStrTextWert117`-Vertrag. `Tests/TestPersonenlisteDruck.pas` prüft Einzelpersonen-Raster, Mehrfachtreffer-Bericht, Dialogabbruch, fehlende Daten, Trefferlosigkeit und Scanfehler mit Abschluss/Wiederherstellung.
- Verifiziert: Voll-Build erfolgreich; **265 DUnit-Tests und 48 Golden-Tests bestanden**, StreamCheck **49/49**, `checkimpl.py` und `checkevents.py` je **0 Befunde**. Die QuickReport-Kompatibilitätsschicht rendert die eigentliche Vorschau nicht; ein visueller Originalvergleich bleibt offen.

## Verifikation und nächster Schritt

Nach dem ersten Schnitt: Build erfolgreich, 249 DUnit-Fälle bestanden, StreamCheck 49/49, `checkimpl.py` und `checkevents.py` je 0 Meldungen.

Aktueller Personenlistenstand: Build erfolgreich, **265 DUnit-Tests und 48 Golden-Tests erfolgreich**, StreamCheck **49/49**, `checkimpl.py` und `checkevents.py` je **0 Befunde**. Der ältere Golden-Fehler aus `TestPersonenentwurfCommitFehlerRaeumtRollbackAuf` ist mit der korrigierten Commit-Anfangszustand-Erwartung im vollständigen Lauf verifiziert. Die QuickReport-Kompatibilitätsschicht rendert die eigentliche Vorschau nicht; ein visueller Originalvergleich bleibt offen.

Als Nächstes: die verbleibenden `Form15`-Aufrufer nach Anwendungsfällen priorisieren. Noch nicht migriert sind insbesondere `geschachtelt1Click`, `Vorlist`, `spitzbas` und `Famblatt`; sie enthalten deutlich mehr Fach- und Datenlogik. Quellenliste, globale Suche sowie Orts-/Namens- und Personenlisten sind migriert; die umfassende Durcharbeitung von `AHNHauptfenster.pas` bleibt offen.
