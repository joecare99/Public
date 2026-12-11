# M12 / W2 Golden-Fixture

Unveränderliche Eingabe- und Erwartungsdateien für den bytegenauen
`.hej`-Golden-Integrationstest (W2). Die Fixture wird ausschließlich in eine
frische Temp-Kopie kopiert; Originale und Produktivdaten werden nie
beschrieben.

## Provenienz

- Quelle des Datenstands: `C:\ProgramData\AHNENWIN_Test2` (Testkopie, nicht
  das Produktivverzeichnis `C:\ProgramData\AHNENWIN Test`).
- `Test.hej` stammt aus `C:\ProgramData\Test.hej`.
- Kopiert am 2026-12-06 durch den W2-Aufbau. Die Quelldateien wurden nur
  gelesen; keine produktiven Daten wurden verändert.

## Identität der Golden-Dateien

| Datei | Bytes | SHA-256 |
|---|---|---|
| `Data.hej` | 2370 | `F6EE40FEFCE09073F8056BE4AB8A39A0A49219CB10397F6D5BAF7EAFAA61BF71` |
| `Test.hej` | 2370 | `F6EE40FEFCE09073F8056BE4AB8A39A0A49219CB10397F6D5BAF7EAFAA61BF71` |

`Data.hej` ist die Original-Importdatei, `Test.hej` die erwartete
Original-Ausgabe. Beide Dateien sind nach Nutzerangabe identisch; der Test
verlangt daher eine bytegleiche Round-Trip-Ausgabe.

## Umfang

162 Dateien, 683259 Bytes: alle BDE-Tabellen und -Indizes (`*.DB`, `*.PX`,
`*.XG*`, `*.YG*`, `*.MB`, `*.VAL`), Hilfs-/Konfigurationsdateien
(`par.cfg`, `chnt.xml`, `*.css`, `FOKO.*`), `Data.hej` und `Test.hej`.

**Ausdrücklich ausgeschlossen:** `AHNWIN51.exe`, `AHNWIN51_.exe`,
`Ahnw50.dll`, `midas.dll` (ausführbare/binäre Laufzeitdateien des Originals,
nicht Teil des Datenstands) und die von der BDE erzeugte `PDOXUSRS.NET`.

## Ablehnung der Fixture

Fehlen `Data.hej` oder `Test.hej`, weicht eine der beiden Hashes ab oder
fehlt `AWD.DB`, ist der Golden-Test ein klarer Fehler beziehungsweise ein
ausdrücklich begründeter Skip. Ein stilles Übergehen oder ein „grüner"
Fallback ist nicht zulässig.
