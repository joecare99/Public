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
