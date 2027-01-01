# Personenreferenzen für Trauzeugen und Taufpaten

Die Felder `Trauz`, `Satrauz` und `Taufpat` können neben frei eingegebenem
Text Personenreferenzen enthalten. Mehrere Einträge werden durch Semikolon
getrennt; eine Referenz hat die Form `#123` oder `#123 Anzeigetext`. Die
Personennummer ist der eigentliche Verweis. Ein vorhandener Anzeigetext bleibt
als lesbarer Zusatz erhalten.

## Namensfelder und Personenkurzbezeichnung

Im Personendetail sind die Felder für Geburtsname und Familienname mit
`Name G:` und inline `F:` beschriftet. Im Tab `Auswahl` folgt `Name F` als
eigene Spalte auf die Vornamen. Die Suche prüft beide Namenseingaben
gleichberechtigt gegen Geburtsnamen, Vornamen, AKA und Familiennamen. Enter
in einem Suchfeld startet die Suche.

Verwandte und referenzierte Personen verwenden dieselbe Kurzbezeichnung:
`Nachname, Vorname v: Familienname (Geburtsjahr-Sterbejahr)`. Der
Familienname wird nur ergänzt, wenn vorhanden; der Jahresbereich entfällt,
wenn beide Jahre fehlen. Für das Geburtsjahr wird ersatzweise das Taufjahr,
für das Sterbejahr ersatzweise das Begräbnisjahr verwendet. Die
Jahreskomponenten werden separat geliefert, damit Tabellen sie auch in
eigenen Spalten anzeigen können. Beruf und bevorzugter Ort werden zusätzlich
als `Beruf in Ort` ausgegeben. Der Ort wird aus Lebensort, Sterbeort und
Geburtsort in dieser Reihenfolge gewählt. Fehlen beide Jahreszahlen, bleibt
der Beruf-Ort-Zusatz als `Beruf in Ort` ohne leere Jahresklammern stehen.

Im Bearbeitungsmodus zeigt das Feld den gespeicherten Rohtext. Im
Anzeigemodus werden Referenzen ohne eigenen Zusatz nach Möglichkeit als
Kurzbezeichnung mit aufgelösten Lebensdaten angezeigt. Nicht auflösbare Nummern und
gewöhnlicher Freitext bleiben sichtbar.

Das Kontextmenü bietet die Personenauswahl, das Anlegen einer neuen Person,
den Sprung zu einer referenzierten Person und das Entfernen des Eintrags am
Cursor. Eine neu angelegte Person wird ohne Eltern- oder Partnerverknüpfung
erstellt. Schreibaktionen stehen nur für änderbare Felder zur Verfügung.

## Grenzen

Die Referenzen werden derzeit als Text in den vorhandenen Feldern gespeichert;
sie erzeugen keine Familienbeziehung. Berichte und GEDCOM-Ausgabe lösen die
Nummern noch nicht einheitlich auf. Beim Löschen einer Person gibt es noch
keine automatische Bereinigung eingehender Referenzen. Der GEDCOM-Import von
AhnWin52 bleibt bis zum Abschluss der in
[AW52-0014](Tickets/AW52-0014.md) beschriebenen Sicherheits- und
Importregeln deaktiviert.

Die Delphi- und AhnWin52-Oberflächen verwenden dasselbe Format und bieten
Auswahl, Neuanlage, Navigation und Entfernen. Implementierungsdetails und
abweichende plattformspezifische Speicherpfade sind in den jeweiligen
Projekttests festgehalten.
