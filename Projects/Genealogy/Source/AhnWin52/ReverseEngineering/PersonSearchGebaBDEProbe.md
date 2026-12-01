# BDE-Vergleich: Namenssuche über `geba`

`Delphi_Ahnenwin/Units/Unit3.pas` ruft in `Button1Click` für die Namenssuche
`FindNearest` auf. Im IDR-Listing von `AhnWin52/Forms/PersonSearchForm.pas`
werden dagegen die beiden Edit-Texte übergeben und `$004D328C` (als
`FindKey` bezeichnet) aufgerufen. Die Verfahren sind nicht austauschbar.

`PersonSearchGebaBDEProbe.dpr` erzeugt für den Vergleich eine eigene
`AWD.DB` mit fünf synthetischen Sätzen. Mit Delphi 9/Win32 und installierter
BDE bauen und mit einem **noch nicht existierenden, kurzen Verzeichnispfad**
unter einem temporären Ordner starten. Der Treiber des erzeugten Testfalls
war `DBWINUS0`. Beobachtung: Indexfolge `10, 30, 20, 15, 40`.

| Suche | `FindKey` (Treffer / aktuelle Nr.) | `FindNearest` (aktuelle Nr.) |
|---|---|---|
| Alpha / Anna | ja / 10 | 10 |
| Muster / Anna | ja / 30 | 30 |
| Muster als einziger Schlüssel | ja / 30 | 30 |
| Muster mit leerem zweiten Schlüssel | nein / 10 | 30 |
| Nicht vorhandener Nachname | nein / 10 | 40 |
| Vorhandener Nachname, fehlender Vorname | nein / 10 | 40 |
| muster / anna | ja / 30 | 30 |

Vor jeder Operation positioniert die Probe den Cursor auf den ersten Satz.
Beim `FindKey`-Fehlschlag blieb die Position dort. Das belegt den Unterschied
der BDE-Operationen, nicht das UI-Verhalten der Original-EXE und nicht die
Sortierregeln von `intl850`.

5.2 nutzt die explizite Trefferliste: `Muster / Anna` liefert `30, 20`; eine
erfolglose Suche liefert keine Person, statt den vorherigen Satz als Treffer
anzuzeigen. Die Nur-Lese-Vorschau ist nicht mit dem alten Beziehungsworkflow
verbunden.

## Ergänzung: synthetische `intl850`-Tabelle

`PersonSearchGebaBDEProbe <neues-verzeichnis> --intl850` setzt `LANGDRIVER`
beim Erzeugen der Tabelle und prüft anschließend den von BDE gemeldeten
Treiber. Die zehn zusätzlichen Sätze enthalten Umlaute, `ß`, Akzente und
Schreibvarianten. In `AWD.DB` standen für `Müller` die Bytes `4D 81 6C 6C
65 72` und für `Änne` `8E 6E 6E 65`: Das entspricht CP850, nicht Windows-1252.

| Suchtext | Erster BDE-`FindKey`-Treffer | Geordnete 5.2-Treffer |
|---|---:|---|
| müller / ÄNNE | 51 | 51, 50 |
| Müller / Anne | 54 | 54 |
| Muller / Anne | 52 | 52 |
| Mueller / Anne | 53 | 53 |
| Straße / Eva | 55 | 55 |
| Strasse / Eva | 56 | 56 |
| özil / René | 58 | 58, 57 |
| Ozil / Rene | 59 | 59 |

Der BDE-Indexlauf ergab `10, 53, 51, 50, 54, 52, 30, 20, 15, 58, 57, 59,
56, 55, 40`. Ein zweifeldriges BDE-`SetRange` bestätigte auch die vollständigen
Trefferlisten `51, 50` und `58, 57`. 5.2 prüft die Sortierkennung im Tabellenkopf, dekodiert
`intl850`-Namen zu UTF-8 und vergleicht sie ohne Beachtung der Groß-/Kleinschreibung,
aber mit Akzenten. Nur die Reihenfolge **innerhalb** der getesteten gleichen
Namensschlüssel ist hier abgeglichen. Die allgemeine BDE-Kollation, die
Sortierung anderer Sonderzeichen und das Original-UI sind nicht verifiziert.

Die `--intl850`-Variante enthält außerdem die biografischen Felder aus der
5.1-DFM (Geburts-/Taufort, Beruf, Lebensort, Sterbe- und Bestattungsdaten).
Satz 50 prüft CP850-Text sowie ein Ereignis ohne Datum. Die ASCII-Variante
behält das minimale Suchschema, um fehlende optionale Felder abzudecken.

Für die Nur-Lese-Elternanzeige enthält die `--intl850`-Tabelle die Felder
`Vater` und `Mutter` als Paradox-Long. Die Testdaten unterscheiden einen
auflösbaren Verweis, einen fehlenden Zielsatz, einen Selbstverweis, den
expliziten Nullwert `0` und ein nicht gesetztes Feld (Paradox-NULL).
Die Familienprojektion prüft damit auch zwei Kinder zur Nr. 51 sowie eine
gemeinsame Vaterreferenz bei Nr. 50 und 52. Nr. 50 und 53 teilen nur den
ungültigen Mutterverweis 999 und werden deshalb nicht als Geschwister geführt.

Die Probe erzeugt auch `MRG.DB` mit Treiber `intl`. Zwei reziproke Paare
prüfen, dass pro Person nur eigene Zeilen erscheinen, aber verschiedene
Ereignisse für denselben Partner erhalten bleiben. Ein weiterer Satz verweist
auf eine fehlende Person. Die Testwerte `Köln` und `Test ¢` prüfen die
Dekodierung als CP437; `¢` unterscheidet CP437 hier von CP850. Die Vorschau
behält die gelesene Zeilenreihenfolge bei; die historische `num`-Indexsortierung
und die Prüfung auf fehlende Gegenzeilen sind nicht Teil dieses Schritts.
