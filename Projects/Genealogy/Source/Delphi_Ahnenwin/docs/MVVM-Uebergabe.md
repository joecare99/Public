# MVVM-Umbau des Hauptfensters – Übergabe

Arbeitskopie: `C:\Projekte\Lazarus\Public_Genealogy\Projects\Genealogy\Source\Delphi_Ahnenwin` (nicht die frühere Delphi-Arbeitskopie).

Ziel: `TForm1` ist View. DFM-Handler stoßen Anwendungsfälle an; sie führen deren Schritte nicht selbst aus. ViewModels vermitteln Befehle und Zustand, Anwendungsdienste koordinieren den Ablauf, die Datenschicht besitzt die BDE-Operationen, und jedes Formular konfiguriert seine eigenen Controls. Nach Anwendungsfällen schneiden, nicht pro Tabelle oder Control einen Wrapper erzeugen.

## Erster Schnitt: Listenvorschau

- `TForm1.druck` und `QRDefault` sind Legacy-Einstiege mit jeweils einem Aufruf an `AHNListenvorschauVM`.
- `Units/AHNListenvorschauDienst.pas` hält die bisherige Reihenfolge: `Table14` schließen, Vorschauwerkzeuge setzen, Report- und Vorschau-Standard herstellen, Report binden, dieselbe Tabelle wieder öffnen. Der Dienst kennt weder `Form1` noch die globalen Formularinstanzen oder BDE-Klassen.
- `Units/AHNZentralerBericht.pas` und `Units/AHNDruckvorschau.pas` konfigurieren ihre eigenen Controls; `Units/AHNDatenmodul.pas` liefert die vorhandene `Table14` und öffnet sie wieder. Kein neues Produktionsdataset.
- `ViewModels/AHNListenvorschauVM.pas` verdrahtet die bestehenden Instanzen vorerst beim Aufruf, da `Form15` und `Form16` erst nach `Form1` erzeugt werden. Bei weiteren Berichtsfällen diese Legacy-Verdrahtung in eine eigene Kompositionsgrenze ziehen, statt die Zahl globaler Referenzen im ViewModel zu vergrößern.
- `Tests/TestListenvorschau.pas` prüft Reihenfolge, Weitergabe der Datenquelle und Titel sowie den Abbruch vor dem erneuten Öffnen bei Bindefehler. Die QuickReport-Kompatibilitätsschicht rendert keine Vorschau; kein visueller Drucknachweis.

## Verifikation und nächster Schritt

Build erfolgreich, 249 DUnit-Fälle bestanden, StreamCheck 49/49, `checkimpl.py` und `checkevents.py` je 0 Meldungen. Golden: 48 ausgeführt, 1 Fehler im bestehenden `TestPersonenentwurfCommitFehlerRaeumtRollbackAuf`. Der Test erfasst `IndexName = 'num'` vor dem Setup, setzt dann vor dem Commitversuch `IndexName := ''` und `MasterSource := nil`, erwartet danach aber die Werte **vor dem Testsetup**. Die Rückkehr auf die Werte **vor dem Commitversuch** und die getrennte Testbereinigung prüfen; nicht den Rollback nur für die falsche Erwartung ändern. Dieser Test wurde im Listenvorschau-Schnitt nicht geändert.

Danach den nächsten Berichtspfad vollständig schneiden, beispielsweise `drucken1Click`. Dort zuerst Datenaufbereitung, Reportlayout und Vorschau-Steuerung trennen, dann die Ablaufsteuerung in den Dienst verschieben. Der erste Schnitt deckt nur die Vorbereitung über `druck` und den Standardzustand über `QRDefault` ab; die aufrufenden Großabläufe und sonstige direkte Zugriffe in `AHNHauptfenster.pas` sind noch nicht migriert.
