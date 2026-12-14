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

## Experimenteller intl850-Vergleicher

`DBParadoxIntl850Experimental` stellt einen separat registrierbaren
`IComparator` mit dem Namen `intl850-experimental` und Encoding CP850 bereit.
Er wird **nicht automatisch registriert** und nicht für Indexvalidierung oder
Schreibzugriffe verwendet. Seine Gewichte beruhen auf synthetischen
BDE-Vergleichen; vollständige Übereinstimmung mit allen `intl850`-Indizes ist
nicht belegt.

Die Eingaben müssen bereits als CP850-Bytes vorliegen. Leere Strings sind
zulässig; NUL-Bytes und Eingaben über 255 Bytes lösen
`EDBParadoxComparatorError` aus, statt sie stillschweigend abzuschneiden.
`Compare` liefert -1, 0 oder 1 und berücksichtigt den Parameter
`ACaseInsensitive`. Eine eigene Factory kann den Vergleicher ausdrücklich
registrieren:

```pascal
Factory.RegisterComparator(TDBParadoxIntl850ExperimentalComparator.Create);
Comparator := Factory.GetComparator('intl850-experimental');
```

Diese begrenzte Schnittstelle ist kein allgemeiner Paradox-Feld- oder
Schlüsselencoder und öffnet keine Schreibfreigabe.

## Experimentelle `intl`- und `ANSIINTL`-Vergleicher

`DBParadoxIntlDriversExperimental` stellt separat registrierbare Vergleicher
`intl-experimental` (CP437) und `ANSIINTL-experimental` (CP1252) bereit. Sie
werden nicht automatisch registriert und weder zur Indexvalidierung noch beim
Schreiben verwendet. Der Vergleich verarbeitet die jeweiligen Legacy-Bytes;
NUL und Eingaben über 255 Bytes lösen `EDBParadoxComparatorError` aus.

Für ungeschützte, synthetische BDE-Indizes stimmten die Implementierungen auf
Windows und Linux mit je 130.050 Einzelbyte- und 100.000
Mehrbytevergleichen pro Treiber überein. Das ist begrenzte Evidenz, keine
vollständige Kollations- oder Indexspezifikation und keine Schreibfreigabe.

```pascal
Factory.RegisterComparator(TDBParadoxIntlExperimentalComparator.Create);
Factory.RegisterComparator(TDBParadoxAnsiIntlExperimentalComparator.Create);
```

## Experimenteller `DBWINUS0`-Vergleicher

`DBParadoxDBWinUS0Experimental` stellt den separat registrierbaren
`DBWINUS0-experimental`-Vergleicher mit CP1252 bereit. Er ist nicht
automatisch registriert und wird weder zur Indexvalidierung noch beim
Schreiben verwendet. Die aus synthetischen BDE-Indizes abgeleitete Regel
vergleicht Bytes lexikografisch; im case-insensitive Modus werden nur
ASCII-Kleinbuchstaben auf ihre Großbuchstaben abgebildet. Leere Eingaben sind
zulässig, NUL und mehr als 255 Bytes werden abgewiesen.

Der Vergleich stimmt auf Windows und Linux mit 130.050 BDE
Einzelbytevergleichen und 100.000 BDE-Mehrbytevektoren überein. Das belegt
nicht die vollständige Index- oder Schreibkompatibilität.

Die `ascii`-Indizes hatten in diesen synthetischen Proben dieselben
Vergleichs- und Kontextmatrizen. Für `ascii` wird dennoch kein allgemeiner
Vergleicher bereitgestellt: Die BDE-Treiberliste weist `ascii` CP1252/ANSI
zu, während der bestätigte LOC-Sentinel in der konkreten AhnWin-Tabelle CP437
benötigt. Diese Abweichung kann table-spezifisch sein; eine einzelne
Kodierung für alle `ascii`-Tabellen ist nicht belegt.

```pascal
Factory.RegisterComparator(TDBParadoxDBWinUS0ExperimentalComparator.Create);
```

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
