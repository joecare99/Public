# DBParadox: Memo- und Blob-Felder

`TDBParadoxConnection` liest und schreibt Paradox-Memo- und Blob-Felder über
SQLDB. Schreibzugriffe erfolgen wie bei den übrigen Feldtypen per
parametrisiertem `INSERT`, `UPDATE` oder `DELETE` in einer explizit gestarteten
`TSQLTransaction` mit `stoExplicitStart`. Ein `SELECT` derselben Transaktion
sieht die vorgemerkten Änderungen; vor `Commit` werden keine Tabellendaten
oder Sidecars veröffentlicht.

| Paradox-Feld | SQLDB | Zugriff |
| --- | --- | --- |
| Memo (`$0C`), Formatted Memo (`$0E`) | `ftMemo` | `AsUnicodeString`, `AsMemo` oder `AsString` für Parameter; `AsUnicodeString` zum Lesen |
| Binary/Blob (`$0D`), OLE (`$0F`) | `ftBlob` | Parameter `AsBlob`; Ergebnis `AsBytes` oder Blob-Stream |
| Graphic (`$10`) | `ftGraphic` | Parameter `AsBlob`; Ergebnis `AsBytes` oder Blob-Stream |

Formatted Memo wird wie in der C#-Referenz als Text behandelt; die Komponente
interpretiert keine Formatierungsbefehle. Binärdaten werden unverändert
gespeichert, einschließlich Nullbytes und Bytes oberhalb von `$7F`. Text wird
als Windows-1252 gespeichert; beim Schreiben werden `LF`, `CR` und `CRLF` zu
`CRLF` vereinheitlicht. Nicht darstellbare Zeichen lösen einen Fehler aus. Die
Nullrepräsentation des Formats (Länge null) wird auch für leeren Text und leere
Binärdaten verwendet; diese Werte werden als SQL-`NULL` zurückgelesen.

## Dateiformat und Transaktionen

- Kurze Werte bleiben im Datensatz. Größere Werte landen in gemeinsam genutzten
  (Typ 3) oder eigenständigen (Typ 2) `.MB`-Blöcken. Das Layout folgt dem
  `ParadoxMemoReader` / `ParadoxMemoWriter` der C#-Referenz; Tests übernehmen
  unter anderem deren 200-Memo-Packfall und die 2.048-Byte-Grenze.
- Bei verschlüsselten Familien verwendet `.MB` den Paradox-Schlüssel aus dem
  `.DB`-Header. Lesen, Commit und Recovery benötigen keine separate `.MB`-Option.
- Die erste `.MB` wird nur erzeugt, wenn ein Wert ausgelagert werden muss.
  Eine bestehende `.MB` bleibt Teil des Snapshots und wird zusammen mit `.DB`,
  `.PX` und den unterstützten Sekundärindizes validiert und veröffentlicht.
  Bei einem abgebrochenen Commit stellt das Journal eine bestehende `.MB`
  wieder her oder entfernt eine neu angelegte `.MB`. Die erste Veröffentlichung
  kennzeichnet die bisher fehlende Datei im Journal mit `-` statt eines Hashes.
- Bestehende `.MB`-Dateien werden beim Neuaufbau fortgeschrieben, nicht
  kompaktiert. Gelöschte oder ersetzte Werte geben ihren alten Platz nicht frei.
  Die bisherigen Einschränkungen für beschreibbare Tabellen bleiben bestehen:
  eine Tabellenfamilie pro Transaktion, unterstützter einspaltiger Primärschlüssel,
  keine Memo-/Blob-Indexschlüssel, kein Commit einer vollständig leeren Tabelle.

## Autoincrement-Primärschlüssel

SQLDB-DML unterstützt einen vier Byte breiten Autoincrement-Primärschlüssel.
`INSERT` muss das Feld auslassen; der Provider erzeugt den Wert. Andere
Felder können bearbeitet und Zeilen über den Schlüssel geändert oder gelöscht
werden. Ein expliziter Schlüssel beim Einfügen oder Ändern wird abgewiesen.
Mehrere oder nicht zum Primärschlüssel gehörende Autoincrement-Felder sind
nicht unterstützt.

Der Headerzähler wird beim Commit auch dann fortgeschrieben, wenn eine in
derselben Transaktion erzeugte Zeile vor dem Commit gelöscht wurde. Rollback
veröffentlicht den Zähler nicht. Der synthetische SQLDB-Test prüft diese Fälle
mit `.DB` und `.PX` sowie nach erneutem Verbindungsaufbau. Windows und
WSL/Linux: je 168 Tests, keine Fehler oder Fehlschläge, fünf optionale
Fixture-Skips. Dies belegt weder Sekundärindex-Kombinationen mit
Autoincrement noch die Eignung realer Mandanten für Schreibzugriffe.

Nächster Schritt: den tatsächlich verwendeten SQLDB-Dataset-Editierpfad
(`Insert`/`Post`/`ApplyUpdates`) mit einem synthetischen
Autoincrement-Primärschlüssel und Commit/Reopen untersuchen, insbesondere die
Verfügbarkeit des erzeugten Schlüssels und Fehler-/Rollback-Verhalten.

## Getestete Vergleicher (`intl850`, `intl`, `ANSIINTL`, `DBWINUS0`, `ascii`)

Die früher als experimentell geführten Vergleicher sind als getestet
freigegeben. Sie werden weiterhin nicht automatisch registriert, sondern über
eine `TDBParadoxComparatorFactory` ausdrücklich für ihre Sortierkennung
registriert. Der Name (`GetCompName`) entspricht jetzt der Sortierkennung:
`intl850`, `intl`, `ANSIINTL`, `DBWINUS0` und `ascii`.

- `DBParadoxIntl850Comparator` (`TDBParadoxIntl850Comparator`, CP850)
- `DBParadoxIntlDriversComparator` (`TDBParadoxIntlComparator`, CP437, und
  `TDBParadoxAnsiIntlComparator`, CP1252)
- `DBParadoxDBWinUS0Comparator` (`TDBParadoxDBWinUS0Comparator`, CP1252)
- `DBParadoxAsciiComparator` (`TDBParadoxAsciiComparator`, CP437 für die
  AhnWin-LOC-Tabelle)

Die Eingaben müssen bereits in der jeweiligen Code Page vorliegen. Leere
Strings sind zulässig; NUL-Bytes und Eingaben über 255 Bytes lösen
`EDBParadoxComparatorError` aus. `Compare` liefert -1, 0 oder 1 und
berücksichtigt `ACaseInsensitive`.

Die Vergleichsregeln wurden auf Windows und Linux gegen BDE-erzeugte
synthetische Indizes geprüft: `intl850`, `intl` und `ANSIINTL` mit je 130.050
Einzelbyte- und 100.000 Mehrbytevergleichen pro Treiber, `DBWINUS0` mit
130.050 Einzelbyte- und 100.000 Mehrbytevektoren. Die synthetischen
`ascii`-Proben hatten dieselben Vergleichs- und Kontextmatrizen wie
`DBWINUS0`; der `ascii`-Vergleicher verwendet deshalb dieselbe Regel, aber
CP437 als Encoding entsprechend dem bestätigten LOC-Sentinel und dem
Lesepfad. Die Kodierung anderer `ascii`-Tabellen bleibt eine
Tabelleneigenschaft.

```pascal
Factory.RegisterComparatorForSortOrder('intl850',
  TDBParadoxIntl850Comparator.Create);
Factory.RegisterComparatorForSortOrder('intl', TDBParadoxIntlComparator.Create);
Factory.RegisterComparatorForSortOrder('ANSIINTL',
  TDBParadoxAnsiIntlComparator.Create);
Factory.RegisterComparatorForSortOrder('DBWINUS0',
  TDBParadoxDBWinUS0Comparator.Create);
Factory.RegisterComparatorForSortOrder('ascii',
  TDBParadoxAsciiComparator.Create);
```

## String-Primärschlüssel

Tabellen mit Alpha-Primärschlüssel verwenden dieselbe Comparator-Logik wie
Sekundärindizes. Der Tabellen-Builder liest die Sortierkennung aus dem
Datenbank-Template, holt den Comparator aus der übergebenen Factory und
sortiert die Datensätze sowie die Einträge des Primärindex (`DB`/`PX`) damit.
Der Primärschlüssel wird case-sensitiv verglichen; eine fallfaltende
Sekundärindex-Option darf Alpha-Primärschlüsselfelder enthalten, sobald eine
Comparator-Factory übergeben ist. Fehlt die Factory oder die Sortierkennung
bzw. ist sie nicht registriert, wird der Schreibvorgang abgewiesen.
`TDBParadoxStagedTable` verwendet denselben Comparator für Schlüsselvergleich
und Eindeutigkeit. Im SQLDB-Schreibpfad wird die Factory aus
`SetSecondaryComparatorFactory` an Staging, Builder und Validator
weitergegeben; `StrictAlphaCodePageWrites` akzeptiert nun auch `ascii`
(CP437).

## Tabellenfamilien komplett ersetzen und Cache freigeben

`TDBParadoxConnection.ReplaceTableData(ATableName, AColumnNames, ARows)`
veröffentlicht alle Zeilen einer bestehenden Tabelle in einem Schritt über
Snapshot, Family-Builder, Validator und `PublishFamily`. Die Verbindung muss
schreibbar sein und darf keine aktive SQLDB-Transaktion haben; `AColumnNames`
wählt die gelieferten Spalten, nicht gelieferte Felder bleiben leer. Ein
Autoincrement-Primärschlüssel wird fortlaufend mit `1..n` vergeben und darf in
`ARows` nicht angegeben werden. Leere Tabellen werden wegen der bestehenden
DBParadox-Grenze (mindestens eine Zeile) abgewiesen; Aufrufer müssen leere
Sicherungssektionen überspringen. `ReleaseTableCache` gibt die geparsten
Read-only-Tabellenbilder frei, ohne offene Cursor zu schließen;
`OpenCursorCount` meldet die noch offenen Tabellen-Cursor. Beim
`DoInternalDisconnect` wird der Tabellen-Cache jetzt ebenfalls geleert, damit
ein Ruhemodus die DB-Dateien schließen und beim Aufwachen frisch einlesen
kann.

## Tests

```powershell
lazbuild -B Tests\DBParadoxTests.lpi
# DBParadoxTests.exe aus dem im Projekt konfigurierten Ausgabeverzeichnis:
DBParadoxTests.exe --all --format=plain
```

Die Memo-Tests decken Inline-Werte, Blockgrenzen, beschädigte Referenzen,
CP1252/CRLF, bytegenaue Blob-Roundtrips, verschlüsselte Familien, Commit,
Rollback und Journal-Recovery ab. Sie verwenden selbst erzeugte Fixtures;
optionale BDE-Vergleichstests benötigen zusätzlich externe Fixtures.
