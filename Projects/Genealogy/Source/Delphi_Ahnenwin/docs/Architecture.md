# AHNENWIN 5.1 - Namens- und Architekturkonvention (ab 2026-11-30)

Die Texte des Splash- und Ueber-Dialogs stehen in
`Ressourcen\AHNProgrammUIStrings.pas` als Delphi-`resourcestring`s und
werden vor der Anzeige gesetzt. E-Mail und Copyright sind auf beiden
Oberflaechen vereinheitlicht; die Copyright-Zeile zeigt das Zeichen statt
des zuvor im Ueber-Dialog angezeigten Texts `#169`.
Dieselbe Programmbezeichnung wird beim Start und in Berichten verwendet;
HTML-Ausgaben uebernehmen die eingestellten Ressourcenwerte. Ein gespeicherter
Fenstertitel wird beim Start uebernommen. Auch die Info-Menuezeile
und die `F`-Zeile des Tiny-Tafel-Exports verwenden den Programmnamen.
Die technische GEDCOM-Quellkennung bleibt unveraendert. Fuer Labels und
dynamische Menuebestandteile wird `&` als `&&` maskiert; in Exporten und
Fenstertiteln bleiben die Ressourcenwerte unveraendert.
Die Controls der beiden Dialoge sind nach ihrer Rolle statt ihrem aktuellen
Text benannt, etwa `lblAutor` und `lblProgrammname`.

## Mandantenkonfiguration

`par.cfg` enthaelt laut Angabe des Anwenders den Mandantennamen als Pascal-String
mit 51 Bytes (`0x33`): ein Laengenbyte und bis zu 50 ANSI-Bytes. Die Rekonstruktion
verwendet ihn als Fenstertitel. Zu kurze Dateien oder ungueltige Laengen
bleiben unveraendert und liefern den Standardtitel. Die Rekonstruktion
speichert einen geaenderten Fenstertitel mit bis zu 50 ANSI-Bytes bei
bestaetigtem Beenden in `par.cfg` im jeweiligen Mandanten. Dazu wird zuerst
eine vollstaendige temporaere Datei im selben Ordner geschrieben und
anschliessend die Zieldatei ersetzt. Ohne Titelaenderung wird grundsaetzlich
nichts geschrieben.
Eine vorhandene `AHNWIN51.rekonstruktion.cfg` hat beim ersten Start Vorrang:
Ihr Titel wird beim bestaetigten Beenden nach `par.cfg` uebernommen, auch
ohne Aenderung. Danach wird die alte Datei als `.bak` archiviert; vorhandene
Sicherungen werden nicht ueberschrieben. Vorherige Versionen der eigenen
Datei mit 33 oder 51 Bytes werden gelesen. Das alte 33-Byte-Format wird fuer
`par.cfg` nicht akzeptiert,
auch wenn fruehere Rekonstruktionsversionen es dort geschrieben haben.
Eine bereits durch fruehere Versionen ueberschriebene `par.cfg` laesst sich
nicht automatisch rekonstruieren und muss bei Bedarf aus einer passenden
Sicherung wiederhergestellt werden.

Der Anwender hat eine von der Rekonstruktion geschriebene Titeldatei in
`par.cfg` umbenannt und mit dem Original geprueft: Sie wurde erkannt und der
Name angezeigt. Dieser manuelle Originaltest bestaetigt den konkreten Fall,
nicht alle moeglichen Inhalte oder die vollstaendige Originalkompatibilitaet.

Die frueheren Konfigurationstests prueften unter anderem die Bytegleichheit
von `par.cfg`, fehlende und schreibgeschuetzte Dateien sowie den getrennt
gespeicherten Fenstertitel. Nach einem zwischenzeitlichen BDE-Fehler `$2109`
bestanden damals der erneute Gesamttestlauf mit 624 Unit-, 200 Golden- und zehn
GEDCOM-Tests. Ein separater GUI-Prozess auf einer Fixturekopie pruefte ausserdem
Start und regulaeres Beenden mit und ohne programmatisch geaenderten Titel:
`par.cfg` blieb bytegleich, und der geaenderte Titel war nach Neustart erhalten.
Fuer die Korrektur des 51-Byte-Formats bestanden der Build, 626 Unit- und
Smoke-Tests sowie 200 Golden- und zehn GEDCOM-Tests. Der GUI-Test mit einer
Fixturekopie pruefte die 50-Zeichen-Vorgabe im Titeldialog, dessen Abbruch und
die Persistenz eines programmatisch geaenderten 50-Zeichen-Titels.
Nach der Umstellung auf das Schreiben in `par.cfg` bestanden der Build,
629 Unit- und Smoke-, 200 Golden- und zehn GEDCOM-Tests auf isolierten
Datenkopien. Ein GUI-Test pruefte Migration, regulaeres Beenden und Neustart
mit programmatisch geaendertem Titel.

## Vorfahren-Faecherdiagramm

Unter `Vorfahren > Faecherdiagramm` steht neben den bisherigen Grafiken ein
Faecher im Querformat zur Verfuegung. Vorgabe sind sechs Generationen
einschliesslich Proband, waehlbar sind eine bis acht. Der Faecher umfasst
224 Grad; Vater und Mutter liegen in dieser Reihenfolge links und rechts.
Fehlende Personen behalten leere Felder, mehrfach vorkommende Ahnen werden
an jeder genealogischen Position dargestellt. Der Proband und alle inneren
Ringe zeigen Name und vorhandene Geburts- und Sterbejahre; im aeussersten
Ring steht nur der Name. Sehr lange Namen und viele Generationen erfordern
entsprechend kleinere Schrift.

`AHNFaecherModell` berechnet die Positionen formular- und datenbankfrei
ueber `AHNFaecherQuelle`. Die Zunahme des quadrierten Radius verdoppelt sich
je Ring, sodass alle Ahnenfelder bei gleichem Segmentwinkel dieselbe Flaeche
haben. `AHNFaecherDaten` liest die Personen aus dem vorhandenen separaten
Grafik-Dataset und erkennt fehlende Verweise. `AHNFaecherZeichnen` zeichnet
Felder und eingepasste, gedrehte Beschriftungen. Bei Eltern und Grosseltern
folgen die einzelnen Zeichen dem Kreisbogen der jeweiligen Ringmitte; die
Winkelberechnung liegt im Modell. Die Bogenbeschriftung wird nie gewendet
(`Umgekehrt := False`), damit auch FF/MM stetig zu den Nachbarsektoren
entlang des Bogens lesen. Die Ansicht verwaltet nur Parameter, Vorschau und
Ausgabe. In den aeusseren Ringen (ab Generation 3) wird die gerade
Feldschrift tangential oder radial gesetzt, je nachdem ob die Bogenbreite
groesser als die Ringdicke ist. Anschliessend waehlt `FaecherTextWinkel` von
den beiden um 180 Grad versetzten Leserichtungen diejenige, deren
Text-Unterseite dem Vektor vom Textmittelpunkt zum unteren, horizontal
zentrierten Seitenrandpunkt am naechsten kommt; der Differenzwinkel wird
ueber das Kreuz- und Skalarprodukt (atan2) bestimmt und bei mehr als 90
Grad um 180 Grad gedreht. Der Winkel wird dabei nur kanonisch auf (-180,
180] gebracht und nicht auf [-90, 90] gefaltet, sodass die Radialtexte der
linken und rechten Aussensektoren lesbar bleiben und nicht auf dem Kopf
stehen. Namen in UTF-8-Kodierung werden im Modell zeichenclusterweise
(Basiszeichen mit Kombinationszeichen) in die ANSI-Codepage ueberfuehrt
(`FaecherTextCluster`, `FaecherAnzeigeText`), sodass mehrbyteige Zeichen am
Bogen nicht zerfallen; ungueltiges UTF-8 faellt auf die Rohbytes zurueck.
Beim Messen wird die Canvas-Schrift nach jedem `RestoreDC` ausdruecklich
erneut gewaehlt, damit `TextWidth`/`TextHeight` nicht mit einer fremden
DC-Schrift messen (sonst kleckert die Bogenbeschriftung in Exportgroesse).

JPG und Druck-/PDF-Vorschau verwenden eine Ausgabe von 2400 x 1700 Pixeln.
Die Faecher-Metadatei wird mit dieser Groesse erzeugt
(`ErzeugeGrafikMetadateiMitGroesse`), statt mit der 32760-Vorgabe der
uebrigen Grafiken; dadurch bleibt das Zielrechteck der Vorschau-, Druck-
und PDF-Ausgabe im Seitenbereich, statt nur die linke obere Ecke zu zeigen.
Fuer die bestehende PDF-Engine wird der Faecher als DIB-Bild in die
Metadatei eingebettet, da diese Engine die benoetigten gedrehten und
beschnittenen Vektoroperationen nicht vollstaendig unterstuetzt. Die
Druckausgabe ist daher ebenfalls rasterbasiert. `WPPDFR2.AddMetafilePage`
schliesst den aeusseren `cm`-Operator mit CRLF ab; ohne den Zeilenumbruch
verschmilzt er mit dem folgenden `q` zu einem ungueltigen Operator, die
Seitenskalierung entfaellt und die 2400 x 1700 grosse Seite laeuft ueber
das Papier hinaus. Die Auswahl der bisherigen Grafikoptionen bleibt nach
einem Faecheraufruf erhalten.
Der Build und 621 Unit-, 200 Golden- sowie 10 GEDCOM-Integrationstests
bestanden; die DFM-Ereignispruefung meldet keine Abweichungen. Die Tests
pruefen Flaechengleichheit, Ahnenzuordnung, Beschriftung, identische
Rasterausgabe sowie Menue, Abbruch, JPG und PDF anhand isolierter Daten.

## Namenstage als Programmressource

Die Namenstage sind mandantenunabhaengig. `Ressourcen\Namenstage.tsv`
enthaelt den aus der bisherigen `chnt.db` uebernommenen Bestand als UTF-8
ohne BOM: je Zeile Nummer, Name, Tag und Monat, getrennt durch Tabulatoren.
Die Nummern beginnen bei 1 und muessen fortlaufend sein; Tag und Monat
bleiben zweistellige Zeichenfolgen. Die Datei wird ueber
`AHNNamenstage.rc` als RCDATA in das Programm eingebettet, nicht separat
ausgeliefert. Nach Aenderungen erzeugt `ressourcen.cmd` die versionierte
`AHNNamenstage.res` mit BRCC32 neu; Build-, Test- und Formularpruefskripte
rufen diesen Schritt automatisch auf.

`AHNNamenstageDaten` befuellt beim Erzeugen des Datenmoduls
`cdsNamenstage` und indexiert nach Nummer. Ein spaeter geschlossenes Dataset
wird bei der naechsten Vorbereitung erneut aus der Ressource geladen.
Die Datenquelle und HTML-Ausgabe bleiben erhalten, benoetigen aber keine
`chnt.db` im Mandanten mehr. `MidasLib` ist statisch eingebunden; die uebrige
Anwendung benoetigt weiterhin ihre bestehende BDE-Installation. Wie andere
ANSI-Ausgaben des Delphi-9-Programms haengt die Darstellung von der Windows-
Codepage ab. Der Smoketest prueft das Laden ohne Mandantendatei und nach
erneutem Oeffnen, der Golden-Test vergleicht alle Eintraege mit einer
isolierten Kopie der bisherigen Tabelle.
Build und Testsuiten bestanden mit 615 Unit-, 199 Golden- und 10 GEDCOM-
Tests; die statischen Bindungspruefungen melden keine Abweichungen. Der
StreamCheck prueft das initialisierte Dataset erfolgreich, meldet jedoch
drei bestehende, hiervon unabhaengige Abweichungen bei `TEheFrame`,
`TBearbeitenFrame` und `TDetailsFrame` (veraltete Kontrollannahmen).

## Schrittweise Trennung von Oberfläche, Modell und Datenbank

GEDCOM-Tags fuer das Importmodell und die vorhandenen Exportformate stehen
gemeinsam als feste `const`-Werte in `Ressourcen\AHNGedcomTags.pas`;
herstellerspezifische Erweiterungen sind dort mit `GedTagExt` gekennzeichnet.
Die Ausgabezeilen kombinieren Tags mit ihren unveraenderten Ebenen,
Trennzeichen und Werten. Modellinterne Zielfeld- und Ortsformatkennungen
liegen in `AHNGedcomModellStrings.pas`; der Namensfakt-Praefix wird auch
vom Datenadapter verwendet. Diese Protokoll- und Vergleichswerte sind
bewusst keine uebersetzbaren `resourcestring`s.
Die 107 bisherigen GEDCOM-Ausgabeformatwerte wurden gegen den vorherigen
Stand verglichen. Build, 617 Unit- und 199 Golden-Tests sowie 10 GEDCOM-
Integrationstests und der separate Import der Musterdatei bestanden.

Die Familienanordnung der Verwandtschaftsgrafik liegt in
`Models\AHNVerwandtschaftsLayout.pas`. Das Modell arbeitet auf einem
uebergebenen Raster und hat keine Formular-, Datenbank- oder globalen
Zugriffe; die bisherigen Rastertypen bleiben ueber `AHNGlobals` verfuegbar.
Auch die historischen horizontalen und vertikalen Vorfahren-Normalisierer
arbeiten dort mit einem explizit uebergebenen Raster. Ihre historische
flache Indexarithmetik bleibt aus Kompatibilitaetsgruenden erhalten.
Verschiebe-, Abstands- und Symmetrieberechnungen erhalten Raster und
Darstellungsmasse explizit; sie lesen keine Formulare oder globalen Werte.
Das Formular vermittelt weiterhin den historischen Grafikzustand aus
`AHNGlobals` an diese Schichten und verwaltet Vorschau, Dialoge und Export.
Die oeffentlichen Altmethoden bleiben als Delegationen erhalten.
Die historischen Nummern-, Grossschreibungs- und Datumsformatierungen
liegen separat in `Formatierung\AHNVerwandtschaftsFormat.pas`; ihre
Darstellung und ANSI-Zeichenbehandlung bleiben unveraendert.
Auch die Kennungen der Vorfahrengrafik (einschliesslich historischer
Kuerzung einer alleinstehenden ID) werden dort formatiert.
Auch die Namensmarker werden dort formatiert; der Canvas-Zeichner fuer
Personennamen liegt in `Dienste\AHNGrafikTextZeichner.pas`.
Beim Textumbruch bleiben die Schriftmarker fuer das Bekenntnis je Teilzeile
erhalten; auch Folgezeilen der Nachfahrengrafik werden markerbewusst
gezeichnet. Das Bekenntnis bleibt dadurch normal, waehrend der Namensstil
erhalten bleibt. Die Grafiktests vergleichen die Zeichenpixel fuer Vor- und
Nachfahren mit und ohne Umbruch.
Die Text-, Rahmen- und Bildausgabe von Vor- und Nachfahren erfolgt im
formularunabhaengigen Canvas-Adapter `AHNVerwandtschaftsPersonZeichner`.
Die gesamte Nachfahren-Zeichnung koordiniert `AHNNachfahrenZeichnen` mit
expliziten Optionen und einer abstrakten Personenquelle; die BDE-Quelle
ist davon getrennt. Das Formular uebernimmt Vorschau und Scrollbalken.
Die Vorfahren-Zeichenkoordination beider Ausrichtungen verwendet dieselbe
Personenquellen-Abstraktion und explizite Optionen; Vorschau und Export
behalten ihre unterschiedlichen Linien- und Scrollbehandlungen.
Die vorbereitenden Kasten- und Abstandsmasse liegen im Modell
`AHNGrafikVorbereitungModell`, einschliesslich der Startmasse und der
Breitenanpassung fuer Bilder. Der Ermittlungsdienst gibt die
Nachfahren-Startmasse auch bei leerem Ergebnis an die Ansicht zurueck.
Der zugehoerige Canvas-Dienst setzt die
Schrift- und Stiftmasse fuer Vorschau, Export und Druck; die unterschiedlichen
historischen Skalierungsfaktoren bleiben erhalten. Die Formularmethoden
uebergeben Optionen und kuemmern sich weiterhin um Scrollbalken und Cursor.
Grafik-Personentexte werden aus Records in
`Models\AHNVerwandtschaftsTextModell.pas` aufbereitet. Die BDE-Abbildung
steht in `Daten\AHNVerwandtschaftsTextDaten.pas`, die Verbindung beider
Schritte in `Dienste\AHNVerwandtschaftsTextDienst.pas`.
Der Zeilenumbruch ist als Modellfunktion mit injizierter Textmessung
ausgefuehrt; ein Canvas-Adapter misst fuer die jeweilige Ausgabe. Zu
schmale Breiten laufen nicht mehr endlos, und nur vorhandene Textslots
werden beschrieben.
Die Nachfahren-Verbindungslinien berechnet
`Models\AHNVerwandtschaftsLinien.pas` ohne Zeichenflaeche; ein Canvas-Adapter
in `Dienste` setzt die Linien auf der jeweiligen Ausgabe um. Auch die
Vorfahren-Verbindungen beider Ausrichtungen werden dort berechnet;
die historischen Vorschau- und Exportabweichungen bleiben erhalten.
`AHNGrafikErmittlungDienst` koordiniert Initialisierung, injizierte Quellen,
Ermittlung und Abschluss der Vor- und Nachfahrenraster; Formularmeldungen
und das Anfordern der Benutzerparameter bleiben in der Ansicht.
`AHNGrafikLayoutVorbereitung` verbindet Textaufbereitung und Modelllayout
fuer alle vier Grafikmodi mit expliziten Datenquellen, Rastern und Optionen.
Die vier bisherigen Formularmethoden delegieren an diesen Dienst.
Vorschau, Metadatei und JPEG verwenden denselben formularseitigen
Zeichen-Dispatcher; die Vorfahrenrichtungen teilen einen Canvas-Adapter.
`AHNGrafikZeichnenSitzung` verbindet die vier Zeichnungsvarianten mit einer
injizierten Personenquelle und einem expliziten Zustandsrecord. Die sichtbare
Kompatibilitaetsgrenze `AHNGrafikAltzustand` bildet dazu die historischen
globalen Werte und Raster ab und schreibt die Zeichenergebnisse zurueck;
der Sitzungsdienst selbst verwendet weder globale Werte noch ein Formular.
Die Rueckgabe aktualisiert nur die Werte des jeweiligen Vor- oder
Nachfahrenpfads, damit unveraenderte Altwerte nicht ueberschrieben werden.
`TGrafikDatenQuelle` kapselt Datenvorbereitung, Personensuche,
Verwandtschaftspruefung und Erzeugung der spezialisierten Quellen.
`AHNGrafikQuellenDaten` implementiert diesen Vertrag mit dem explizit
uebergebenen Datenmodul. `AHNGrafikKomposition` bindet fuer die
Standardquelle das vorhandene globale Datenmodul ein; das Formular kennt
weder dessen Typ noch die BDE-Implementierung. `SetzeGrafikDaten` erlaubt
den Austausch und uebertraegt dem Formular die Verantwortung fuer dessen
Freigabe. Ein `nil` setzt die
Standardquelle fuer den naechsten Zugriff zurueck.
Die Layoutvorbereitung selbst arbeitet ueber `AHNGrafikLayoutSitzung` mit
explizitem Zustand, Canvas und injizierter Textquelle. Auch deren historische
Zustandsabbildung ist in `AHNGrafikAltzustand` gekapselt; das Formular setzt
nur Cursor und Scrollbalken.
`AHNGrafikErmittlungSitzung` uebernimmt auch die Vor- und
Nachfahrenermittlung mit explizitem Zustand und injizierten Quellen; die
Altzustandsabbildung kapselt die Uebertragung der Ergebnisse. Die Ansicht
liest die Dialogparameter und zeigt die Ergebnis- beziehungsweise
Fehlermeldung an.
Die Kopie und Skalierung einzelner Nachfahren-Rasterzeilen erfolgt mit
expliziten Massen in `Models\AHNVerwandtschaftsRaster.pas`; dort werden auch
Vorfahren-Rasterzeilen fuer beide Ausrichtungen vorbereitet.
Verschiebung und Grenzen der Vorfahren-Vorschau werden ebenfalls dort
mit expliziten Massen berechnet; die historischen Achsenunterschiede bleiben.
Die Uebertragung der Vorfahrenkoordinaten endet an der tatsaechlichen
Rastergrenze; der fruehere 10000. Zugriff schrieb hinter das 10000-zeilige
Raster, dessen Index 0 unbenutzt ist.
Die Nachkorrektur der ermittelten Vorfahrenkoordinaten arbeitet ebenfalls
auf explizit uebergebenen Rastern und beruecksichtigt beide Ansichtsmodi.
Die Vorfahren-Ermittlung verwendet eine abstrakte Personen- und Bildquelle;
der BDE- und Dateizugriff liegt im Datenadapter. Das Modell liefert Anzahl
und Generationen zurueck, das Formular zeigt die Meldung an.
Auch der separat erhaltene historische Vorfahrenspiegel `Vorf_erm1` verwendet
ein formularfreies Modell und eine injizierte Personen- und Verbindungsquelle;
der BDE-Zugriff liegt in `Daten\AHNVorfahrenSpiegelDaten.pas`. Die oeffentliche
Formularmethode delegiert und steuert nur Mauszeiger und Symmetrieschaltflaeche.
Das Modell begrenzt Rasterzugriffe und stellt die Ausgangsperson auch bei
Fehlern wieder her; es vermeidet den frueheren Schreibzugriff vor Rasterbeginn.
Der historische Nachfahrenspiegel `nachf_neu` ist ebenfalls in ein Modell und
einen BDE-Adapter getrennt. Das Modell erhaelt Knoten und Generationstexte
explizit, bewahrt die historischen Partner- und Kindreferenzen und liefert
die Statistik zur Anzeige. Die Quelle stellt den Personencursor und die
Dataset-Benachrichtigungen auch bei Fehlern wieder her. Eine Abschlusszeile
bleibt frei; Generationen und Knotenzahl werden vor Ueberschreitungen begrenzt.
`AHNGrafikSpiegelSitzung` uebergibt die Spiegelraster und Parameter explizit
an diese Modelle; die historische Raster- und Parameterbindung liegt in
`AHNGrafikAltzustand`. Grafikstartwerte werden im Vorbereitungsmodell
berechnet und an dieser Kompatibilitaetsgrenze gesetzt.
Das Oeffnen der Grafik-Datasets und die Auswahl der angezeigten Startperson
liegen in `Daten\AHNGrafikSitzungDaten.pas`; das Formular uebergibt nur die
angezeigte Person und greift nicht mehr selbst auf Tabellenfelder zu.
Die JPEG-Bitmapmasse werden aus dem uebergebenen Raster im Modell berechnet.
`AHNGrafikExportDienst` erzeugt Metadatei und JPEG mit einer injizierten
Zeichenfunktion und verwaltet deren Zwischenobjekte. Das Formular steuert
die Dialoge und stellt den bisherigen Canvas nach dem Zeichnen auch bei
Fehlern wieder her.
Auch die Grenzen der Vorschau-Scrollbalken werden im Rastermodell aus
expliziten Massen und Grafikausdehnungen berechnet.
Auch die Nachfahren-Ermittlung verarbeitet Personen, Partner und Kinder
ueber eine abstrakte Quelle; BDE-Indizes, Jahresfilter und Bilddateien
liegen im Datenadapter. Das Raster haelt eine Abschlusszeile frei und
meldet eine Ueberschreitung statt hinter das Raster zu schreiben.
Auch die Zuordnung von Eltern- und Partnernummern zu Rasterzeilen liegt
dort; historische Verarbeitungsmarker verhindern erneute Zuordnungen.
Die separate Aufloesung von Elternzeilen beruecksichtigt eindeutige Paare
und laesst mehrdeutige Zuordnungen offen.
Die historische horizontale und vertikale Nachfahren-Anordnung arbeiten
ebenfalls auf uebergebenen Rastern und liefern ihre Ausdehnung explizit
zurueck.
Die Verwandtschaftspruefung arbeitet auf einer abstrakten Personen- und
Verbindungsquelle; die BDE-Implementierung liegt in `Daten`, ihre
Zusammensetzung im `AHNVerwandtschaftsPruefDienst`. Die Personenauswahl und
Feldzugriffe fuer den Vergleich liegen im Datenadapter, die Beschriftung
der beiden Personen im Modell; Dialoge und Ergebnisanzeige bleiben im Formular.
Die Suche direkter Kinder liegt in `Daten\AHNVerwandtschaftsKinderDaten`;
der Dienst ergaenzt daraus die historischen Nummernketten und stellt die
bisherige Positionierung des Personen-Datasets sicher.
Bei der Textaufbereitung dienen lokale Listen statt des versteckten
Formular-Memos als Puffer; eingebettete Zeilenumbrueche werden wie zuvor
als getrennte Zeilen behandelt.
Die Vorfahren-Textvorbereitung fuer beide Ausrichtungen verwendet eine
injizierte Textquelle; BDE-Zugriff und Textaufbereitung bleiben getrennt.
Die bisherigen Grenzen von 13 beziehungsweise 19 Folgezeilen bleiben erhalten.
Auch die Nachfahren-Textvorbereitung verwendet diese Quelle; Markierungen
und Hinweise auf doppelte Personen bleiben beim vertikalen Layout erhalten.
Ein historischer Vorlauf der Nachfahrenermittlung wurde entfernt: Seine
Nummernketten und Marker wurden anschliessend vollstaendig neu initialisiert.
Initialisierung und Abschluss der Nachfahrenraster liegen im Rastermodell;
auch hier werden keine Daten hinter dem Raster mehr ueberschrieben.

Beim Verlassen des Ehe-Tabs wird das Dataset der Frame-DataSource gespeichert;
Post-Fehler werden nicht unterdrueckt. Bei regulaerer BDE-Bindung werden
Speicherung und Rueckrichtung fuer Verbindungsart, Eheort und Ehequelle sowie
vor Partnerwechsel und Tab-Exit gemeinsam in einer Transaktion geschrieben.
Ein fehlender Rueckdatensatz wird angelegt; mehrfach vorhandene Beziehungen
eines Paares werden wegen fehlender eindeutiger Zuordnung nicht veraendert.
Nach einem Fehler werden die Eingabewerte fuer einen erneuten Versuch erhalten.
Andere Datasets werden nur selbst gespeichert; es gibt keinen globalen
AfterPost-Hook und andere Schreibwege bleiben unveraendert.

Die Verbindungslisten ergaenzen gespeicherte Beziehungen um weitere Eltern
gemeinsamer biologischer Kinder. Beide Elternrollen werden unabhaengig vom
Geschlecht durchsucht; mehrere Kinder und bereits gespeicherte Partner erzeugen
keine zusaetzliche Zeile. Fehlende Personen und Selbstbezuege werden ignoriert.
Die Anzeige legt keine Ehe-Datensaetze an. Bei einer nur abgeleiteten Zeile
bleiben die Ehefelder und Quellen gesperrt; sie ist navigierbar, aber nicht
als gespeicherte Verbindung entfernbar.

Bei einer Person ohne gespeicherte Verbindung wird beim Anzeigen kein leerer
Ehe-Datensatz begonnen; die Ehe- und Quellenfelder bleiben gesperrt. Nach
Auswahl einer vorhandenen Verbindung sind sie wieder bearbeitbar. Ein
BDE-Hosttest prueft alle drei Quellen-Exits, unveraenderte Ehedaten und den
Wechsel zurueck zu einer Person mit Verbindung.

Die Quellen-Exits des Ehe-Tabs speichern auf dem Dataset der Frame-DataSource,
nicht auf einem parallel positionierten globalen Ehe-Dataset.
Auch die Partnerauswahl positioniert dieses Dataset und speichert dessen
offene Bearbeitung vor dem Wechsel. Die Wochentage werden aus den gebundenen
Datumsfeldern des Frames statt aus dem globalen Ehe-Dataset gelesen.

Die fuenf Personenquellen im Details-Tab lesen und schreiben das aktuell
gebundene Personen-Dataset. Im Personenentwurf bleiben die Werte im offenen
Entwurf und werden beim Verwerfen nicht auf die Bezugsperson uebertragen.
Die Quellenanzeige folgt dem Wechsel zwischen Entwurf und Personen-Dataset.
Neue Quellentitel aus dem Personenentwurf werden erst bei dessen Bestaetigung
zusammen mit Person und Beziehungen transaktional registriert. Verwerfen oder
Rollback hinterlaesst weder Titel noch Eintraege in den Auswahllisten;
mehrfach verwendete Titel werden nur einmal angelegt.
Beim Verlassen des Bearbeiten-Tabs werden Personennummer und Quellen aus
dessen DataSource verarbeitet; Postfehler bleiben sichtbar und ein leeres
Dataset erzeugt keinen neuen Datensatz.

Bereits gespeicherte Personen ohne Vor- und Nachnamen werden beim Verlassen
von Details und beim Speichern ueber den Navigator nicht mehr geloescht.
Eine noch ungespeicherte Neuanlage ohne Namen wird weiterhin verworfen.

GEDCOM-`ENGA` erzeugt bei zwei aufloesbaren Partnern beidseitig die
Verbindungsart `Verlobung`; ein `MARR` hat immer Vorrang. Das Verlobungsdatum
bleibt im geschuetzten Kommentar erhalten, nicht in einem Heiratsdatumsfeld.

Der GEDCOM-BDE-Import schreibt Personen, Verbindungen, Adoptionen, Quellen
und Orte in einer lokalen Transaktion derselben BDE-Datenbank und Sitzung.
Offene BDE-Bearbeitungen im Datenmodul, unterschiedliche Datenbanken und
bereits laufende Transaktionen verhindern den Import. Bei Schreibfehlern
werden offene Importdatensaetze verworfen und ein Rollback versucht; danach
wird die Personenansicht vor der Wiederaktivierung aktualisiert. Der Test
vergleicht Tabelleninhalte nach Fehlern an mehreren Post-Stellen und prueft
einen anschliessenden Import. Ein Fehler beim Rollback wird gemeldet; bei
Prozessabsturz, BDE-/Speicherfehlern oder externen Zugriffen besteht keine
pauschal nachgewiesene Wiederherstellungsgarantie. Sicherungen bleiben noetig.
Ausserhalb des Datenmoduls geoeffnete Bearbeitungen werden nicht ermittelt.

Die Verbindungsart im Ehe-Frame wird durch `TEheViewModel` normalisiert;
das Datenmodul speichert ueber das tatsaechlich ans Control gebundene Feld
und dessen Dataset. Dasselbe gilt fuer die drei Eheorts-Exits; nur passende
Eheort-Feldnamen werden angenommen. Die vier
historischen Verbindungswerte stehen gemeinsam im Vertrag `AHNEheDaten`,
da sie auch persistent und beim Import verwendet werden. Die beiden
Teilstringregeln bleiben gross-/kleinschreibungsabhaengig und werden weiterhin
nacheinander auf dem jeweils aktuellen Feldwert ausgefuehrt. Ein Treffer
loest auch bei bereits kanonischem Wert `Edit` und `Post` aus, ein Nichttreffer
beendet keinen offenen Edit.

Der Vorfahren-Doppelverweis wird im Anzeige-ViewModel formatiert; sein
Textpraefix liegt in `AHNVorfahrenUIStrings`. Das Datenmodul schreibt nur
noch den uebergebenen Text in die zwei Ausgabefelder.
Die Entscheidung zur Ehequellensuche liegt ebenfalls im Anzeige-ViewModel;
das Datenmodul stellt Suche und Titellesen bereit. Auch das historische Lesen
der bereits positionierten Quelle bei Scheidung ohne Suchlauf bleibt erhalten.
Der Spitzvorfahrenlauf uebergibt fuer Standesamtsbeschreibungen einen
feldweisen Lesezugriff an das Anzeige-ViewModel; Tabellenposition, Schreiben
und Post bleiben im Datenmodul. Bedingte und wiederholte Feldlesungen werden
beibehalten.

Fuer den Mehrfacheintraege-Scan liest das Datenmodul nur ausgewaehlte
Personenfelder in einen Optionswerte-Vertrag und ruft die uebergebene
Formatierung auf. Das Personenlisten-ViewModel formatiert die Werte; die
Kennzeichen stehen getrennt als UI-Ressourcen. Duplikatvergleich und weitere
Mehrfacheintrags-Darstellung liegen im Personenlisten-ViewModel; das
Datenmodul stellt dazu die aktuellen Felder und die einzelnen
Append-/Schreib-/Post-Operationen bereit. Der Verarbeitungsschritt wird
wie zuvor fuer jeden fehlerhaften Datensatz isoliert.
Auch die Einzelpersonen-Zeile formatiert das ViewModel; ein lesender Callback
liefert die Felder bei Bedarf und bewahrt so die bisherige bedingte Lesefolge.

Die Wochentagsanzeige berechnet `AHNDatumsAnzeigeVM` aus rohen Datumsbestandteilen.
Das Datenmodul liefert fuer Personen- und Ehedaten ausschliesslich die
angeforderten Felder; die Frames erhalten das ViewModel als Anzeige-Abfrage.
Auch die Altersberechnung liegt dort: Das Datenmodul beginnt weiterhin den
Editier- und Ladevorgang, liest dann die Datumswerte und speichert das vom
ViewModel berechnete Ergebnis mit dem bisherigen Post-/Finally-Ablauf.
Das Lebensstatus-Exit bleibt im Bearbeiten-Frame und beauftragt dort eine
senderfreie Datenaktualisierung; das Refresh selbst bleibt unveraendert.

Die Lebensdatenzeilen des Spitz-/Basisahnen-Scans entstehen im
`AHNSpitzbasisDruckVM`. Der Datenzugriff bleibt feldweise und die zwei
Ausgabeschritte lesen das BDE-Feld erneut, damit dessen Leerzeichen- und
Ereignisverhalten erhalten bleibt. Gemeinsame Anzeigezeichen stehen in
`AHNLebensdatenUIStrings`.
Auch Nummer, Name, Probanden-Kek und Verbindungs-/Nachfahrenhinweise werden im
ViewModel formatiert. Der Scan sucht Beziehungen und Nachfahren weiterhin im
Datenmodul; Nummer und Name werden erst nach dem bisherigen Append und
Nummern-Schreibschritt aus den aktuellen Feldern gelesen.
Die Auswahlregeln fuer elternlose Spitzenahnen und das Mindestalter der
Basisahnen liegen in `AHNSpitzbasisAuswahl`. Ein lesender Vertrag bewahrt
Kurzschlussauswertung und wiederholte Feldzugriffe; die Ehe- und
Nachfahrensuche verbleibt beim Datenzugriff.
Die nicht mehr benoetigten direkten `Controls`- und `Grids`-Abhaengigkeiten
des Datenmoduls sind entfernt; ebenso die direkte `Forms`-Abhaengigkeit.
Der Ortsscan verwendet weiterhin `TTimer`.
Feldnamen fuer dynamische Tabellen und Datensaetze sind im technischen
Schema `AHNDatenSchema` zentralisiert. Die dynamischen Feldzugriffe bleiben
erhalten: Arbeitskopien und zur Laufzeit erzeugte Datensaetze besitzen eigene
Feldinstanzen und duerfen nicht auf persistente Felder einer anderen Tabelle
umgebogen werden.
Technische Fehlermeldungen fuer fehlende Scan-Formatierer und Auswahlregeln
stehen getrennt von Anzeigezeichen in `AHNDatenmodulTechnischeStrings`.
Die historische Taufort-Korrekturregel liegt in `AHNOrtskorrektur`; der
Datenzugriff uebernimmt weiterhin Tabellenlauf, Edit und Post. Der lesende
Vertrag bewahrt den zweiten Feldzugriff bei fehlendem erstem Treffer.
Die Vornamen-Exitaktionen gehen ueber `AHNPersonenNummernVM`: Dort werden
Entwurf und leere Eingabe behandelt; das Datenmodul fuehrt ausschliesslich
die jeweilige Nummern- und Reservierungsaktion aus. Die historisch
unterschiedlichen Reserve-Fallbacks beider Frames bleiben unveraendert.
Die Unterscheidung zwischen keiner Vergabe, Reserve und neuer Nummer liegt in
`AHNPersonenNummern`; die Reserve wird nach `Edit` weiterhin erneut gelesen,
bevor sie geschrieben und geloescht wird.
Der Excel-Personenblock wird in `AHNExcelExport` geschrieben; das Datenmodul
stellt die Felder ueber `AHNExcelVertrag` einzeln bereit. Feldreihenfolge und
Flush nach jedem Feld bleiben unveraendert, auch bei wiederholten Ehezeilen.
Auch die Ehefelder und der Partnertext werden dort formatiert; die bedingte
Partnersuche sowie die Cursorbewegung bleiben im Datenmodul.
Den Excel-Ausgabelauf steuert `AHNExcelExport` ueber den lesenden
`TExcelDatenzugriff`; das Datenmodul positioniert nur die Tabellen.
Die ID-Ersetzen-/Ergaenzen-Regeln liegen in `AHNPersonenNummern`. Der
feldweise Vertrag bewahrt die bedingten und wiederholten Feldlesungen nach
`Edit`; Tabellenlauf und `Post` bleiben im Datenmodul.
Die Auswahl der zu schreibenden Adoptiveltern liegt im Adoptionsmodell; das
Datenmodul positioniert, schreibt die angeforderten Felder und postet.

Die bisher unter `Units` gesammelten aktiven Pascal-Units liegen nach ihrer
heutigen Hauptverantwortung in `Views`, `ViewModels`, `Vertraege`, `Models`,
`Daten`, `Dienste`, `Formatierung`, `Ressourcen`, `Infrastruktur` und `Helfer`.
Die Zuordnung ist eine organisatorische Einordnung und behauptet keine bereits
vollstaendig getrennten Abhaengigkeiten. Die DFM-Dateien bleiben in `Forms`;
alle Quellordner liegen weiterhin eine Ebene darunter. `quellpfade.cmd` liefert
die gemeinsamen Compiler-Suchpfade fuer Build, Tests und Hilfsprogramme.
Beim Umzug bestanden der Anwendungsbuild und die DUnit-/Golden-/BDE-Tests.
Der Streamcheck meldete drei bereits im unveraenderten Ausgangsstand
reproduzierte Abweichungen fuer Ehe-, Bearbeiten- und Details-Frame.
Nicht versionierte alte Hilfsskripte mit `Units`-Pfaden wurden nicht geaendert
und muessen vor ihrer weiteren Verwendung gesondert angepasst werden.

Die Optionsfelder des Mehrfacheintraege-Scans und der GEDCOM-Personenkommentar
werden ueber die vorhandenen persistenten Felder derselben Personentabelle
gelesen; die Auswahl zwischen zwei identischen Kommentarzugriffen ist entfallen.
Der Geschwisterscan erhaelt das zur Vater- oder Mutterrolle gehoerende
persistente Feld der benutzten Tabelle statt eines dynamischen Feldnamens.
Der geschachtelte Nachfahrenscan waehlt die Vater- und Mutterfelder ebenfalls
typisiert und getrennt fuer die beiden verwendeten Tabelleninstanzen aus.
Biologische Kinder liest das Datenmodul ueber die vorhandenen Felder von
`tblPersonen4`; fuer unabhaengige temporaere Tabellen wird der generische
Leser weiterhin getrennt verwendet.
Adressdaten und Rueckrufe stehen im unabhaengigen `AHNAdressenVertrag`;
Datenmodul und Exportformatierer verwenden diesen Vertrag jeweils direkt.
Auch die OFB-Lebenslinien uebergeben Personendaten und Rueckrufe ueber
`AHNOFBLebensvertrag` statt einer Abhaengigkeit vom Formatierer.
Die OFB-Filterentscheidung liegt in `AHNOFBFilterDienst`; das Datenmodul
stellt Personendaten und die positionierte Ehefolge bereit und erhaelt fuer
seine Arbeitstabellenscans eine Filterfunktion.
Der Registerdienst wertet Eingabezeilen und Trennzeichen aus; das Datenmodul
stellt nur noch die Schreibschritte fuer die Registertabelle bereit.
Berufs-, Hofnamen- und Namensverwaltung lesen Listen und Suchtreffer ueber
das Datenmodul; der gemeinsame Listenfilter bewahrt die historische
Suchrichtung und exakte Grossschreibung. Die Trefferansicht im Bearbeiten-Frame
erhaelt Personendaten statt direkter Feldzugriffe. Der Scan stellt Position und
Control-Sperre auch bei Fehlern wieder her. Das Ergaenzen eines leeren
Nachnamens bleibt mit den bisherigen Tabellenoperationen im Datenmodul.
Orts- und Quellenlisten erhalten ihre Werte ebenfalls vom Datenmodul; das
Positionieren eines ausgewaehlten Ortes bleibt bei dessen bisherigem Index.
Auch die OFB-Auswahl erhaelt Namen, Orte und Hofnamen aus dem Datenmodul,
ohne die vorhandenen Tabellenindizes umzuschalten.
Die OFB-Arbeitsdatenscans erhalten Sortier- und Heimatkennungsregeln ueber
`AHNOFBArbeitsvertrag`; das Fachmodell wird im Import-/Exportablauf gebunden,
nicht mehr vom Datenmodul referenziert.
Quellenbearbeitung und transaktionale Umbenennung samt Personen- und
Eheverweisen liegen im Datenmodul. Das Dialogformular aktualisiert nach
erfolgreichem Speichern nur die Auswahlfelder der Oberflaeche.
Die FOKO-Bearbeitung uebergibt Sortierung, Loeschung und die Pruefung
fehlender Postleitzahlen an das Datenmodul; Indexnamen bleiben Schemawerte.
Fuer den FOKO-Textexport liefert das Datenmodul typisierte Zeilen;
`AHNFokoText` bewahrt die bisherige Tabulator- und Feldverkettung. Der Scan
setzt Position und Controls auch bei einem Schreibfehler zurueck.
Auch die Umbenennung von Berufen und Hofnamen verwendet das Datenmodul:
Listenindex, vorhandene Zielwerte, leere Werte und die Aktualisierung der
Personentabellen bleiben erhalten; bei Scanfehlern werden Controls wieder
freigegeben und eine unveraenderte Datensatzposition wiederhergestellt.
Die Nachnamenumbenennung liegt ebenfalls im Datenmodul. Sie sammelt die
Treffer des BDE-Namensindex vor dem Schreiben anhand ihrer Personennummern,
damit unveraenderte Namen oder reine Gross-/Kleinschreibungswechsel nicht
erneut denselben Indexeintrag bearbeiten.
Die Auswahl und Paar-Deduplizierung beim GEDCOM-Vorfahrenexport werden
dem Datenmodul als Funktionen uebergeben; es benoetigt das spezialisierte
Familienmodell nicht mehr unmittelbar.
Die GEDCOM-Exportprojektionen stehen in `AHNGedcomExportVertrag`;
das Datenmodul haengt nicht mehr vom Vornamen-Formatierungsmodell ab.
Beim Gesamtexport werden gemeinsame biologische Eltern ohne gespeicherte
Partnerschaft nur in der Export-Paartabelle zusammengefuehrt; der Export
legt keine Ehe- oder Partnerdatensaetze mehr an. Gefilterte Eltern werden
bei diesen abgeleiteten Familien nicht referenziert. Familienverweise werden
unabhaengig von einer Geschlechtsangabe und ohne doppelte `FAMC` ausgegeben.
Personen-, Ehe- und Ereignisprojektionen des Familienblatts liegen in
`AHNFamilienblattVertrag`; das Datenmodul braucht den HTML-Schreiber nicht.
Der Namenstag-Datenvertrag ist ebenfalls vom HTML-Schreiber getrennt.
Meldungen der Datenmodul-Exceptions sind nach Benutzerhinweisen und
technischen Diagnosen in getrennten String-Units zusammengefasst.
Die zentrale OFB-Ortsverzeichnis-Ueberschrift bewahrt die bisher im
Ausgabefeld verwendete UTF-8-Bytefolge. Ueberschrift und Zeilenformatierung
werden dem Datenmodul uebergeben, das nicht mehr vom Ortsformatierer abhaengt.
Haeufige BDE-Indexnamen werden als technische Schemawerte in
`AHNDatenSchema` gesammelt, statt im Exportformat oder mehrfach im
Datenmodul zu stehen; alle nichtleeren direkten `IndexName`-Zuweisungen
verwenden dort diese Werte. Ihre Gross- und Kleinschreibung bleibt unveraendert.
Der gespeicherte Verbindungswert `Eheschliessung` ist als Datenwert
ebenfalls zentralisiert; gleichlautende Oberflaechen- und Ausgabetexte bleiben
davon getrennt. Das gilt auch fuer den gespeicherten Wert `andere Beziehung`,
fuer den das Datenmodul keine Import-/Export-Formatstrings mehr benoetigt.
Die historisch byteorientierte Grossschreibung `UCaseOSB` liegt in der
unabhaengigen `AHNZeichenHelfer`-Unit. Das Datenmodul und andere Ausgaben
muessen dafuer nicht den OSB-Import einbinden.
Die bisher globalen Personennummern-Zaehler und die Ruecksprungnummer liegen
in der unabhaengigen Basis-Unit `AHNPersonenNummern`. Das Datenmodul benoetigt
dadurch `AHNGlobals` nicht mehr; der gemeinsame Zustand bleibt vorerst bestehen.
Der reine Jahresfilter-Helfer liegt in `AHNHelpers` und ist nicht mehr an
`AHNGlobals` gebunden.
Die Alters- und Wochentagsberechnungen liegen ebenfalls in den allgemeinen
Helfern; `AHNWinModel` delegiert dorthin statt umgekehrt. Bestehende
Modellaufrufe bleiben kompatibel.

### Offene Datenmodul-Inventur

Im Datenmodul verbleiben 37 `FieldByName`-Aufrufe, ein `FindField` und
fuenf indizierte `Fields`-Zugriffe. Ein grosser Teil betrifft unabhaengig
erzeugte Personen-, Ehe- oder Adoptionstabellen beziehungsweise generische
Datensatzleser; persistente Felder einer anderen Tabelleninstanz duerfen
diese nicht ersetzen. Die Familienverknuepfung, das Trennen von Beziehungen,
das Entfernen biologischer Eltern und die Leseoperationen fuer weitere und
adoptierte Kinder verwenden solche unabhaengigen temporaeren Tabellen.
Die rekursive Elternabfrage und der Scan weiterer Kinder loesen haeufig
benoetigte Felder an ihrer jeweils eigenen temporaeren Tabelleninstanz auf;
die Referenzen leben nur, solange diese Instanz offen ist.
Das gilt auch fuer den Scan der Adoptionstabelle.
Auch die Familienverknuepfung und das Trennen von Beziehungen binden ihre
Eltern- und Ehefelder an die jeweils geoeffnete temporaere Tabelle.
Bei der Quellenumbenennung werden Feldnamen auf unabhaengigen Arbeitskopien
verwendet; die Referenzen werden einmalig an die jeweilige Arbeitskopie
gebunden und nicht fuer andere Tabelleninstanzen wiederverwendet.
`LeseKindAusDatensatz` liest die jeweils uebergebene Instanz. Der einmalige
Zugriff auf die Adoptionsauswahl bleibt dynamisch: ihr ClientDataSet wird beim
Neuladen geschlossen und seine Felddefinitionen werden neu erstellt; eine
zwischengespeicherte Feldreferenz waere deshalb nicht stabil.
Die Feldindex-Ausdruecke fuer Eltern und Kinder, der Hofnamenfilter sowie
die Abfragen der Adoptionsauswahl stehen unveraendert in `AHNDatenSchema`.
Die Fehlermeldung des Plausibilitaetslaufs liegt in
`AHNDatenmodulUIStrings`; die bisherige Zeichenfolge bleibt erhalten.
Technische Fehlertexte des asynchronen Ortsscans und der Ortsvorschlaege liegen
getrennt davon in `AHNOrtTechnischeStrings`.
Die Abschnittsmarken des Sicherungsformats sind in `AHNSicherungFormat`
zentralisiert; Lese- und Schreibseite verwenden dieselben Werte.
Die vom Datenmodul fuer die Plausibilitaetspruefung gelesenen Daten und
Rueckrufe stehen modellunabhaengig in `AHNPlausibilitaetsVertrag`; der Host
uebergibt dem Datenlauf die konkreten Pruefregeln aus dem Fachmodell.
Die Datensaetze und Format-Callbacks der Vorfahrenausgabe liegen in
`AHNVorfahrenVertrag` statt im allgemeinen Anwendungsmodell.
Die Adoptionsauswahl trennt Dataset-Lesen und -Schreiben
(`AHNAdoptionDatenzugriff`) von der Kandidatenbewertung
(`AHNAdoptionKandidaten`). Der Hauptfenster-Host uebergibt die reine
Bewertungsfunktion ueber `AHNAdoptionVertrag`; Feldreferenzen gelten nur fuer
den jeweiligen Ladevorgang, da das Ziel-ClientDataSet neu erstellt wird.
Der Scan uebergibt nur Beziehungen bekannter Elternteile an das Modell, um
nicht die gesamte Ehetabelle im Speicher vorzuhalten. Der Host uebergibt die
Aufbereitung der Kandidatenanzeige aus `AHNAdoptionAnzeige`; ihre Texte
stehen in `AHNAdoptionUIStrings`, die der Datenzugriff nicht mehr benoetigt.

Der `FindField`-Zugriff ermittelt das Kommentarfeld; einer der fuenf
indizierten Zugriffe gehoert zur generischen Snapshot-Feldschleife. Die vier
anderen schreiben beim Import feldpositionsabhaengig in Orts- und
Quellentabellen. Diese vier Zugriffe bewahren vorerst die vorhandene
Datei-/Feldreihenfolge und muessen bei der Auslagerung des Importablaufs
gesondert geprueft werden. Die uebrigen Feldnamen-Zugriffe wurden gegen die
persistent deklarierten Felder im DFM geprueft: Sie betreffen unabhaengige
temporaere Tabellen, ein generisches `TDataSet`, das beim `BeforePost`-Ereignis
mehrerer Personentabellen uebergeben wird, oder das dynamisch aufgebaute
ClientDataSet. Die Feldreferenzen muessen daher an der jeweiligen Instanz
aufgeloest werden; eine Ersetzung durch Komponentenfelder einer anderen
Instanz waere nicht gleichwertig. Die dynamische Elternrolle waehlt zudem
zwischen `Vater`, `Mutter` und einem regelbestimmten Feld. Der verbleibende
`FindField`-Zugriff erhaelt die ausdrueckliche Fehlermeldung, falls das
Kommentarfeld im uebergebenen Dataset fehlt. Fuer die aktuelle DFM-Struktur
bleibt keine einfache, semantisch gleichwertige Ersetzung der verbliebenen
Zugriffe durch vorhandene persistente Feldkomponenten.

Der Personenentwurf wird durch das ViewModel aus der vorhandenen Stringliste
in `TPersonenEntwurfDaten` ueberfuehrt und typisiert an das Datenmodul
uebergeben. Auch der Ergebnis-Record und Callback der Partnersuche liegen in
`AHNPersonenDaten` statt im Anwendungsmodell; ihre Suchregeln werden dem
Datenlauf vom Host uebergeben. Dasselbe gilt fuer die vom
Datenmodul gelesenen Eltern-, Kinder- und Verbindungsdatensaetze; deren
Aufbereitung bleibt im Modell beziehungsweise ViewModel. Fuer die konkreten
Ehequellen und Spiegelwerte nutzen Datenmodul und Aufrufer die unabhaengige
Vertragsunit `AHNEheDaten`. Die Datumsauswahl fuer Personen und Ehen liegt
ebenfalls in den jeweiligen Datenvertraegen. Bezugsdaten und
Beziehungsaenderungen des Personenentwurfs stehen in `AHNPersonenDaten`;
der ViewModel-Plan und die transaktionale Datenmodulabbildung bleiben getrennt.
Auch die Elternzuordnung eines Suchtreffers wird vom Host als Modellregel
uebergeben; das Datenmodul aktualisiert nur die betroffenen Felder.
Dasselbe gilt fuer die Namenskomma-Umwandlung beim Excel-Export.
Der Elterngeschwisterscan meldet Rohdaten ueber einen Callback, statt ein
konkretes Sammlungsmodell vorauszusetzen.
Die Vorfahrenausgabe uebergibt auch die Duplikatpruefung als Modellregel;
das Datenmodul verwaltet weiterhin Index und Position bei der Suche.
Die Regel fuer Generationsgrenzen und Ueberschriften wird ebenfalls injiziert;
das historische Schreiben der Leerzeile vor der Grenzpruefung bleibt erhalten.
Auch die Erkennung alphabetischer Namensgruppen kommt aus dem Modell;
das Datenmodul fuegt weiterhin die Gruppenzeilen im bestehenden Index ein.
Die Familienverknuepfung erhaelt ihre Auswahl-, Elternfeld- und Kreisregeln
ebenfalls ueber einen eigenen Basisvertrag; Tabellenzugriff und Transaktion
bleiben im Datenmodul.
Auch der Vorfahrenlauf injiziert seine fachlichen Grenz-, Generationen- und
Personenzahlregeln. Das Datenmodul behaelt den BDE-Scan und das Schreiben der
Laufzeilen; der Hauptfenster-Host besitzt die Modellinstanz.
Der Spitzvorfahrenlauf uebergibt ebenfalls nur typisierte Zustands- und
Regelcallbacks; das Datenmodul referenziert dabei kein konkretes Laufmodell.
Die Verwandtschaftssuche liefert Ketteneintraege ebenfalls ueber einen
Personendaten-Callback statt eine konkrete Sammlung zu erwarten.
Fuer den geschachtelten Nachfahrenbericht liefert das Datenmodul die Daten
der Startperson und der weiteren Personen an Format-Callbacks; die Start-,
Personen- und Partnerzeilen sowie Berichtstitel entstehen in
`AHNGeschachtelteNachfahrenFormat`. Die Datensaetze und Callbacks liegen im
ansichtsunabhaengigen `AHNGeschachtelteNachfahrenDaten`; die Erzeugung und
Auswertung der historischen Partnerkette wird als Regel uebergeben. Auch
die Sechsstellenregel und das Verhalten bei ueberlangen Feldern bleiben
erhalten. Die Einrueckung der Generationen wird ebenfalls formatiert statt
im Datenmodul festgelegt. `AHNGeschachtelteNachfahrenScan` fuehrt den Scan
an den vorhandenen Tabellen und persistenten Feldern des Datenmoduls durch;
das Datenmodul haengt nicht vom Scan oder der Formatierung ab.
Die Fortschrittsrueckmeldung und Vorfahrenlaufregeln liegen in Basisvertraegen;
auch die verbleibenden Listen-, Familien-, Sicherungs- und Verwandtschaftstypen
liegen nun in ihren jeweiligen Basisvertraegen.
Zahlreiche Index- und Formatliterale, weitere Abhaengigkeiten sowie direkte
Tabellenzugriffe ausserhalb des Datenmoduls bestehen weiterhin. Die
Abhaengigkeits- und Stringinventur und deren Umstellung sind daher noch nicht
abgeschlossen.

`AHNHauptfenster` soll Oberflächenereignisse und Anzeige koordinieren.
Fachlogik wandert schrittweise in `TAHNWinModel`, Datenbankzugriffe in
`TDataModule2`. Als erster Schritt liegt die bisherige Altersberechnung im
Modell; das Datenmodul liest und aktualisiert das Personenfeld beim Anzeigen
und nach den zugehörigen Datumsfeld-Ereignissen. Ebenso liest das Datenmodul
die Personen- und Ehedaten für die Wochentagsanzeige und übergibt die
Berechnung an das Modell. Es liefert auch den Personenkopf als Anzeigedaten
und merkt den aktuellen Datensatz sowie die höchste Personennummer; das
Hauptfenster aktualisiert nur noch Controls und hält seine Auswahl.
Bereits begonnene Bearbeitungen werden vor dem Lademodus gespeichert;
die interne Aktualisierung verändert den Änderungszeitpunkt nicht.
`AHNHelpers.AltersText` bleibt als kompatibler Aufruf erhalten.
Die Datums-Exits des Bearbeiten-, Details- und Ehe-Tabs liegen in ihren
Frames. Wochentagsabfragen laufen ueber injizierte Datenmodul-Methoden;
Datumsmeldungen zeigt der jeweilige Frame. Beide Personen-Frames und der
Ehe-Frame aktualisieren ihre Wochentagsanzeigen selbst; die Legacy-Wrapper
`wt33..wt39` sind aus dem Hauptfenster entfernt. Im Details-Frame aktualisieren die
semantisch benannten Labels den Wochentag der Personendaten. Die temporaeren
Ehe-Datumsfelder pruefen nur ihre Eingabe, statt beim Verlassen den Wochentag
des aktuellen Ehe-Datensatzes zu aktualisieren. Die Geschlechtspruefung liegt
in beiden Personenframes lokal. Die Verbindungsart im Details-Frame behaelt
Fokuswechsel und Normalisierung lokal im Frame; die Ereignisse tragen
sprechende Namen. Beide Personenframes
delegieren die Berufsregistrierung ueber einen Callback an das Datenmodul.
Auch die Vergabe einer reservierten oder neuen Personennummer nach Eingabe
der Vornamen liegt fuer Bearbeiten- und Details-Frame im Datenmodul. Das
Bearbeiten-Frame aktualisiert ueber einen Host-Callback die Menuezustaende.
Auch die Hofnamenregistrierung beim Verlassen des Hausnamenfelds liegt im
Datenmodul; das Bearbeiten-Frame besitzt den Event und liefert den Feldwert.
Das Verlassen der Lebensstatus-Checkbox bleibt ein Frame-Event und delegiert
das anschliessende Aktualisieren der Personentabelle an das Datenmodul.
Auch der Exit des Adoptiveltern-Panels ist dem Bearbeiten-Frame zugeordnet;
die laufende Auswahlsitzung wird bei Bedarf ueber einen Host-Callback beendet.
Die Normalisierung der Verbindungsart im Ehe-Tab wird vom Ehe-Frame aus
direkt an das Datenmodul delegiert; der bisherige Hauptfenster-Handler ist
entfallen. Die Speicherung und der Edit-Zustand bleiben unveraendert.
Die Rasterinitialisierung und Spaltenbreiten der Bearbeiten- und Ehe-Gitter
liegen in den jeweiligen Frames; das Hauptfenster koordiniert nur die
Initialisierung.
Ergebniszeilen fuer nicht verknuepfte Beziehungen und Plausibilitaetspruefung
werden im `TErgebnislistenModel` gesammelt und im
`TErgebnislisteViewModel` fuer das Gitter aufbereitet. Der Bearbeiten-Frame
zeigt sie an und verwaltet die Sprungbindung; `gitterZeile` ist entfallen.
Der Personenanzeigekopf wird im Datenmodul gelesen; Bearbeiten- und
Details-Frame setzen jeweils ihre eigenen Namens- und Quellenfelder.
Elternbeziehungen werden im Datenmodul aus den Datensaetzen gelesen, vom
Anzeige-ViewModel in Zeilen und Rollen vorbereitet und im Bearbeiten-Frame
einschliesslich Positionierung, Sichtbarkeit und Sprungbindung dargestellt.
Das Elternmodel haelt den Neutralstatus fuer Anzeige und Familienmenues;
der Frame verwendet ihn nur fuer die Darstellung.
Die Verbindungsdaten werden im Datenmodul gelesen und im Anzeige-ViewModel
aufbereitet; das Bearbeiten-Frame setzt Zeilen, Anzahl und Sprungbindungen.
Auch die Kinderlistenanzeige und ihre Sprung-/Beziehungsbindungen liegen im
Bearbeiten-Frame. Biologische, zusaetzliche und adoptierte Kinder werden im
Datenmodul gelesen und ihre Rasterzeilen im Anzeige-ViewModel aufbereitet;
das `TKindSammlung`-Model fuehrt Beziehungen zusammen und markiert Adoptionen.
Das Hauptfenster koordiniert Datenabruf, Model, ViewModel und Frame.
Das Speichern geaenderter Kinder- und Verbindungsreihenfolgen liegt im
Datenmodul; der Frame und das Hauptfenster behandeln die Rasterinteraktion.
Das Datenmodul speichert oder entfernt auch den aktuellen Personensatz;
die Meldung eines doppelten Index bleibt im Hauptfenster.
Beim Bestaetigen eines Personenentwurfs schreibt das Datenmodul die
Entwurfsfelder und den Beziehungsplan und verwaltet die Nummernreserve;
die Transaktion wird dort ebenfalls koordiniert. Die Aktualisierung der
Ansicht erfolgt an der bisherigen Stelle ueber einen Rueckruf.
Der gemeinsame Kinderbeziehungszustand mit Sprungnummern und Zusatzkindern
wird vom Hauptfenster gehalten und dem Frame zur Darstellung bereitgestellt;
Grafik und Familienblatt greifen nicht ueber den Frame darauf zu.
Die historische roemische Nummerierung liegt in `AHNHelpers`; Grafik und
Listen verwenden sie ohne Zugriff auf das Hauptfenster.
Auch Grossschreibung und Tiny-Tafel-Soundex liegen in `AHNHelpers`;
Listen und Berichtspfade verwenden die reinen Funktionen direkt.
Die Aktualisierung der Namens-, Orts-, Berufs-, Hof- und Quellentabellen
liegt im Datenmodul; das Hauptfenster aktualisiert die sichtbaren Listen.
Auch die Registrierung der drei Eheorte beim Verlassen des Details-Tabs
erfolgt im Datenmodul; die historische Suche mit zehn Zeichen bleibt erhalten.
Das Indexdatum beim Verlassen des Details-Tabs wird dort aus Geburts- oder,
bei fehlendem Geburtsjahr, Taufdatum geschrieben.
Die Ehewerte liest der Details-Frame; Quellen kommen aus dem Ehe-Frame.
Das Datenmodul schreibt Eheverbindungen in beide Richtungen. Beim Verlassen
des Details-Tabs verwenden Elternzuordnung, Indexdatum, Verwerfen einer
namenlosen Neuanlage und Rueckpositionierung das gebundene Personen-Dataset.
Der Frame bestimmt die Elternrolle aus der Beschriftung; ein fehlendes oder
ausgefiltertes Kind sowie Speicherfehler werden gemeldet. Eine Eheanlage aus
einer unabhängigen BDE-Personentabelle verwendet eine eigene Ehetabelle
derselben Datenbank und Sitzung. Andere Tabellen oder Dataset-Typen werden
hier ausdruecklich abgelehnt, statt globale Daten zu veraendern. Die
globale Personenanzeige wird beim Verlassen eines unabhaengigen Datasets
nicht neu aufgebaut. Das Indexdatum wird vor der Eheanlage gespeichert;
ein Fehler dabei verhindert die Anlage. Eheorte und Indexdatum sind nicht
Teil der Ehetransaktion und koennen bei einem spaeteren Fehler bestehen bleiben.
Beim Betreten des Details-Tabs kommen Name und Quellen dagegen aus dem
gebundenen Dataset beziehungsweise dem aktiven Personenentwurf; eine leere
Datenquelle zeigt keine Werte der global positionierten Person an.
Auch die Tabellen-Vorbereitung vor dem Einfuegen eines Elternteils liegt dort.
Auch die Massenbearbeitung von Personen-IDs erfolgt im Datenmodul; Dialoge
und Fortschrittsanzeige bleiben im Hauptfenster.
Das Datenmodul laedt die Kandidatendaten fuer die Adoptionsauswahl;
Filterbedienung und Darstellung verbleiben in der Oberflaeche.
Die Starttabellen und ihre Indizes werden im Datenmodul geoeffnet;
die Fehlermeldung bei fehlender Personentabelle bleibt im Hauptfenster.
Namens- und Quellenauswahllisten werden beim Start datenmodulseitig gelesen;
die Controls werden durch Rueckrufe im Hauptfenster befuellt.
Die Suche nach nicht verknuepften Beziehungen liest Datensaetze im Datenmodul;
das Model bewahrt die historische Deduplizierung, das ViewModel vermittelt
die Ergebniszeilen an die Ansicht.
Die Geschwistersuche liest und positioniert ihre Tabellen im Datenmodul;
das bestehende Geschwister-ViewModel bereitet die gemeldeten Rohzeilen auf.
Fuer Vettern- und Basenlisten liest das Datenmodul die Geschwister der Eltern;
das Model sammelt deren Nummern mit der historischen Deduplizierungsregel.
Die BDE-Sitzung und Alias-Konfiguration liegen im Datenmodul; der Startdienst
bereitet den Bilderordner vor und liest Dateidaten fuer die Versionsanzeige.
Beim Ordnen von Ehen und Kindern schreibt das Datenmodul die Tabellen und
meldet Fortschritt; das Model bestimmt Nummerierung und Indexjahr.
Die beiden Namens-Exitpfade vergeben fehlende Personennummern ueber das
Datenmodul, einschliesslich der Wiederverwendung reservierter Nummern.
Adoptionsdatensaetze werden im Datenmodul angelegt, geaendert oder entfernt;
der fachliche Auswahlzustand und seine Regeln liegen im Model. UI-Ereignis-
sperren und Rueckmeldung verbleiben in der Oberflaeche.
Die Plausibilitaetspruefung der Personen-Grund- und Lebensdaten verwendet
neutrale Werte aus dem Datenmodul und Fachregeln im Model. Dasselbe gilt
fuer Selbstverweis und Geschlecht von Eltern, den Geschlechtsvergleich der
Partner, die Lebenszeitvergleiche zwischen Eltern und Kind sowie die Orts-
und Jahresregeln pro Ehe. Der Datenzugriff behaelt dabei die historischen
Cursorbewegungen und Fehlergrenzen bei und durchlaeuft die Personen; das
Hauptfenster zeigt Fortschritt und Ergebniszeilen an.
Das Leeren von Personen- und Ehe-Listenfeldern beim Leerzeichen erfolgt
ebenfalls im Datenmodul; die Tastenerkennung bleibt im Hauptfenster.
Quelleneingaben werden dort gespeichert und auf neue Titel geprueft;
das Formular ergaenzt die Auswahllisten vor dem Eintrag in die Titeltabelle.
Das Datenmodul speichert Personenorte samt historischer Nummernvergabe und
Ortsregistrierung; das Formular ermittelt nur das verlassene Eingabefeld.
Das Leeren von Geburts-, Tauf-, Sterbe- und Bestattungsort bei Leerzeichen
nutzt ebenfalls die Feldzuordnung und den Edit/Post-Ablauf des Datenmoduls.
Lokale Weiterleitungen fuer Datumsnormalisierung und Zahlenformatierung wurden
entfernt; die verbliebenen Aufrufer nutzen die Funktionen aus `AHNHelpers`.
Die bestehende Taufort-Massenkorrektur laeuft im Datenmodul; das Hauptfenster
schaltet den Wartecursor zum bisherigen Zeitpunkt ueber einen Callback ein.
Die Kinderanzeige laesst biologische, zusaetzliche und adoptierte Kinder im
Fachmodel zusammenfuehren; das Anzeige-ViewModel liefert Rasterzeilen und
Beziehungsmerkmale, das Hauptfenster aktualisiert die Controls.
Der Textdatei-Export von Namen-, Orts-, Berufs-, Quellen- und Hofnamenlisten
liegt in `AHNListenText`; Auswahl und Speicherdialog bleiben im Hauptfenster.
Auch die Ausgabe der tabulatorgetrennten Suchergebniszeilen nutzt den Dienst;
das Formular liest weiterhin die sichtbaren Rasterzellen.
Die 44 Personenfelder des Excel-Exports werden im Datenmodul geschrieben und
bei mehreren Ehen mit derselben Feldreihenfolge erneut ausgegeben.
Auch die Ehesuche, die Partner-Cursor und das Schreiben der Ehefelder liegen dort.
Der Exportkopf steht im Dienst `AHNExcelExport`; das Datenmodul fuehrt den
Personenlauf und meldet den Fortschritt an das Hauptfenster.
Auch die Korrektur von Namenskommas durchlaeuft Personen im Datenmodul;
das Modell ersetzt jeweils nur das erste Komma pro Feld.
Die Nachnamensdirekteingabe und die Positionierung der Ortsdatei verwenden
ebenfalls Datenmodulmethoden; Dialoge und Fokus bleiben im Hauptfenster.
Die direkte Quelleneingabe registriert Titel und speichert Personen- oder
Ehefelder im Datenmodul; ihr historischer Zaehler fuer neue Titel bleibt erhalten.
Die direkte Ortseingabe registriert Orte und schreibt das ausgewaehlte
Personen-, Ehe- oder Adressfeld ebenfalls im Datenmodul.
Beim Verlassen des Bearbeiten-Tabs merkt das Datenmodul die Person und
normalisiert leere Quellenfelder vor dem Speichern.
Das Datenmodul prueft und erzeugt die beidseitige Partnerverbindung aus
einem Suchtreffer; vorhandene Verbindungen meldet das Hauptfenster. Der
Suchlauf stoppt am Tabellenende, statt dort endlos weiterzulaufen.
Die Zuordnung von Suchtreffern zu Kindern und Eltern verwendet die bisherigen
Geschlechtsregeln im Modell; Tabellenpositionierung und Schreibzugriffe liegen
im Datenmodul.
Die Auswahl einer Verbindung positioniert den Ehedatensatz und liefert dessen
Quellen aus dem Datenmodul; der Ehe-Frame aktualisiert weiterhin die Anzeige.
Die Personennummer stammt aus dem aktuellen Satz der gebundenen Ehequelle,
nicht aus einer parallel positionierten Personentabelle. Eine erfolglose
Suche stellt die bisherige Position wieder her. Beim Tab-Eintritt wird nur
die globale, personenabhaengige Ehetabelle automatisch auf den ersten Satz
gesetzt; unabhaengige Quellen behalten ihre bisherige Personenzuordnung.
Beim Speichern einer gebundenen BDE-Ehetabelle schreibt das Datenmodul den
aktuellen Satz und die gemeinsamen Felder des Ruecksatzes in einer Transaktion.
Auch eine unabhaengige `TTable` verwendet dabei ihre eigene Datenbank und
Session; eine andere positionierte globale Ehetabelle wird nicht verwendet.
Ein fehlender Ruecksatz wird angelegt, mehrdeutige Paare werden abgewiesen.
Andere Dataset-Typen werden wie bisher nur gepostet und nicht gespiegelt.
Auch die Partneranlage aus dem Details-Tab liest die Eingabewerte einmal und
nutzt diese Spiegeltransaktion statt zwei unabhaengiger Schreibvorgaenge.
Das Entfernen einer Partnerverbindung loescht alle Datensaetze dieses Paars
in beiden Richtungen transaktional, ohne die Person zu wechseln; andere Paare
bleiben erhalten. Die Bestaetigung bleibt im Hauptfenster.
Index, Filter, Aktualisierung und Cursorpositionierung der Auswahl- und
Suchtabellen laufen im Datenmodul; das Formular steuert weiterhin die Ansicht.
Die Cursor- und Nummernvorbereitung nach DOS- und OS-Import erfolgt ebenfalls
im Datenmodul; die importartspezifische Reihenfolge bleibt erhalten.
Der Hofnamenfilter sucht und setzt beide BDE-Filter im Datenmodul; das
Hauptfenster verwaltet weiterhin Dialog, Cursorwiederherstellung und Anzeige.
Die Partnersuche durchlaeuft Personen und Ehen im Datenmodul, verwendet
Suchregeln im Modell und bereitet Trefferzeilen im Anzeige-ViewModel auf.
Das Loeschen einer Person, ihrer Eheverweise und Elternbezuege sowie die
Nummernreserve liegen im Datenmodul; die Bestaetigung bleibt im Formular.
Beim Starten des Bearbeitungsmodus und beim Programmende verantwortet das
Datenmodul die BDE-Edit-, Post- und Close-Operationen.
Personen-, Eltern-, Familien- und Geschwisterspruenge positioniert das
Datenmodul; Seitenauswahl und Aktualisierung bleiben im Formular.
Bei der Kindersuche liest das Datenmodul den aktuellen Namen und den
ausgewaehlten Partner; der Suchdialog bleibt im Formular.
Ehezeilen des HTML-Familienblatts erhalten Rohdaten aus dem Datenmodul und
werden im Dienst `AHNFamilienblattHTML` ohne UI-Abhaengigkeit geschrieben.
Der nicht aufgerufene fruehere Ehezeilen-Helfer wurde entfernt.
Die gesondert formatierte Ehe der Eltern wird ebenfalls datenmodulseitig
gelesen und im HTML-Dienst ausgegeben; die historische Auswahl der ersten
Ehezeile des Vaters bleibt erhalten.
Adoptiveltern werden fuer das Familienblatt im Datenmodul gelesen und
anschliessend durch den HTML-Dienst formatiert.
Der Familienblatt-Personenkopf wird dort ebenfalls unabhaengig von Controls
formatiert; die Optionen stammen weiterhin aus dem Berichtsdialog.
Lebensdaten, Taufpaten und Lebensort der Startperson werden ebenso getrennt
gelesen und unter Beibehaltung der Ausgabeoptionen als HTML geschrieben.
Quellen, Schreibweisen und Kommentare werden ebenfalls getrennt gelesen und
ausgegeben; die Aufbereitung virtueller Felder ist gemeinsam nutzbar.
Auch die anders formatierte Kopfzeile von Verwandten wird aus Rohdaten der
Personentabelle im HTML-Dienst erzeugt.
Die Lebensdaten der Verwandten werden dort mit ihren eigenen historischen
Leerwertregeln geschrieben; Ortspositionierungen erfolgen weiterhin an den
bisherigen Stellen ueber das Datenmodul.
Den Ehezeilen-Praefix fuer Verwandte bereitet der HTML-Dienst aus
datenmodulseitig gelesenen Ehefeldern auf.
Partner, deren Eltern und Lebensdaten dieser Ehezeilen werden ebenfalls im
Datenmodul gelesen und im HTML-Dienst formatiert.
Der Ehezeilenlauf der Verwandten wird vom HTML-Dienst koordiniert; das
Datenmodul verwaltet Tabellenpositionen und liefert die jeweilige Zeile.
Adoptiveltern und adoptierte Kinder von Verwandten werden im Datenmodul
ermittelt und getrennt als HTML ausgegeben; Zeilenzaehlung bleibt am Aufruf.
Auch der Verwandtenkommentar wird im Datenmodul gelesen und im HTML-Dienst
ausgegeben; das Memo bleibt fuer den bisherigen Zeilenumbruch erhalten.
Das Datenmodul positioniert ausserdem Vater und Mutter der Startperson fuer
deren anschliessende Darstellung.
Der HTML-Dienst schreibt zudem den Dokumentrahmen; Dateilebenszyklus und
Oeffnen der Vorschau verbleiben im Hauptfenster.
Auch das Entfernen biologischer Elternverweise nutzt dort einen eigenen
Tabellencursor; die Bestaetigung und Adoptionspruefung bleiben im Formular.
Auch die Personen-Namenseingabe, Nummernreserve und Namensregistrierung
laufen im Datenmodul; Auswahl und Synchronisierung der Comboboxen bleiben UI.
Der Vorfahrenlisten-Lauf ermittelt und speichert Vorfahren im Datenmodul;
das Model fuehrt die historischen Kekule-Grenzen, Zaehler und Personenzahlen.
Die Auswahl und Ergebnismeldung verbleiben im Hauptfenster.
Vettern- und Basenlisten beziehen ihre Cousin-Ketten aus dem Datenmodul;
das Model bewahrt dabei Nummernformat, Reihenfolge und Deduplizierung.
Gleiches gilt fuer Neffen und Nichten, einschliesslich der historischen
Vaterfeld-Bedingung bei der Suche ueber den Mutterindex.
Die dafuer benoetigten Verwandtenketten werden ebenfalls im Datenmodul
ermittelt; Unterschiede zwischen Vettern- und Basensuche bleiben erhalten.
Tanten, Onkel und deren Partner liest das Datenmodul; das Anzeige-ViewModel
formatiert die Personenzeilen fuer das Raster.
Die Ausgabe der Nichten, Neffen und Cousins verwendet dieselbe Aufbereitung;
Filter und Datensatzsuche erfolgen im Datenmodul.
Die beiden Menuebefehle teilen sich die UI-Koordination ihrer Rasteransicht.
Der Vorfahren-Untertitel wird im Anzeige-ViewModel aus den vom Datenmodul
gelesenen Lebensdaten und den UI-Eingaben aufgebaut; die historische
Zeichensetzung bleibt erhalten.
Der separate Spitzenahnenlauf verwendet fuer Generationsgrenze,
Nummernreservierung und Deduplizierung `TSpitzVorfahrenlaufModel`.
Fehlende Personensaetze reservieren wie bisher eine Laufnummer; die
historische Sechsstellenkollision bleibt bestehen.
Die BDE-Arbeit dieses Laufs liegt im Datenmodul; der Fortschritt wird
ueber Callbacks an das Hauptfenster gemeldet.
Bei der Vorfahrenlistenausgabe fuehrt `TVorfahrenDuplikateModel` die
Ahnenschwund-Erkennung; die zugehoerige Indexsuche und Wiederherstellung
der aktuellen Tabellenzeile liegen im Datenmodul.
Alphabetische Vorfahrenzeilen werden aus Datenrecords im Anzeige-ViewModel
formatiert; das Datenmodul liest und schreibt die zugehoerigen Tabellen.
Die Generationsgrenzen der chronologischen Ausgabe liegen im Model; das
Datenmodul schreibt die daraus folgenden Leer- und Ueberschriftszeilen.
Auch das Anhaengen der alphabetischen Zusatzliste erfolgt im Datenmodul;
das Formular entscheidet anhand der Dialogoption, ob sie gewuenscht ist.
Die Vorschauzeilen werden ueber das Datenmodul gelesen und im Anzeige-ViewModel
mit der Nummer kombiniert; das Formular zeigt die Vorschau oder die Leermeldung.
Die Namenserkennung fuer alphabetische Gruppenkopfe liegt im Model, deren
Tabellensortierung und Einfuegen der Zeilen im Datenmodul.
Ehezeilen der chronologischen Vorfahrenliste werden aus Datenrecords im
Anzeige-ViewModel zusammengesetzt; Tabellen- und Quellencursor bleiben im
Datenmodul, einschliesslich der historischen Quellenauswahl bei Scheidungen.
Personenkopf, Sortierschluessel und Untertitel der Vorfahrenausgabe bereitet
das Anzeige-ViewModel aus einem Datenrecord und den gewaehlten Optionen auf.
`TVorfahrenAusgabeViewModel` koordiniert diese Ausgabeschritte und haelt deren
Laufpuffer; das Datenmodul fuehrt die Tabelleniteration und Quellencursor.
Auch die Startperson und die Cursorvorbereitung fuer die Vorschau werden ueber
das Datenmodul bezogen, ohne direkten Tabellenzugriff des Vorfahren-Dialogs.
Lebensereignisse und ihre Quellenzusatze werden ebenfalls im Anzeige-ViewModel
formatiert; das Datenmodul liest die Felder und speichert die fertige Zeile.
Die historischen Datums- und Quellenpuffer sowie die Quellenoption bleiben erhalten.
Das Datenmodul uebernimmt auch die Quellen-Cursorsuche fuer den Personenkopf
und den Zwischenstand der Ausgabezeile; das Formular steuert die Anzeigeoption.
Die bestehende Partnerpruefung nutzt weiterhin die an Personen gebundene
Ehetabelle; beim deaktivierten Master kann deren Bereich veraltet sein.
Dieses bisherige Verhalten wurde bei der Auslagerung nicht geaendert.
Die .hej-Personen und Nachtabellen werden vom Datenmodul geschrieben; das
Hauptfenster meldet den Fortschritt und liefert die umbrochenen Kommentarzeilen.
Auch das Einlesen der .hej-Datensaetze und ihrer Nachtabellen liegt im
Datenmodul; Dateiauswahl und Fortschrittsanzeige bleiben im Hauptfenster.
Die Namenstags-HTML-Ausgabe formatiert ein eigener Dienst anhand neutraler
Datensaetze; deren Ermittlung liegt im Datenmodul.
Den Bezug fuer Personenentwuerfe liest das Datenmodul; die Validierung des
Bestaetigungsauftrags liegt beim Entwurfs-ViewModel.
Die Bildsuche und Auswahl laufen ueber Bildservice und Anzeige-ViewModel;
der Bearbeiten-Frame leert, laedt und skaliert das Bild fuer seine Controls.
Die Uebernahme eines Bildverzeichnisses einschliesslich BMP-Konvertierung
und JPEG-Kopien erledigt der Bildservice; die Dateiauswahl bleibt im Formular.
Auch die Einzel-BMP-Konvertierung liegt dort und behaelt den historischen
Zieldateinamen unveraendert bei.
Die Aktivierungsregeln der Familienmenues liegen in `TFamilienMenueModel`,
ihre rollengerechten Beschriftungen im `TFamilienMenueViewModel`; das
Hauptfenster liest Eingabedaten und uebertraegt die Ergebnisse auf Menues.
Dynamische Familienaktionen werden dedupliziert im
`TFamilienAktionenModel` gesammelt und im ViewModel fuer die Menueanzeige
aufbereitet; das Hauptfenster erzeugt daraus die nativen Menueeintraege.
Das Verknuepfen und transaktionale Trennen von Familienbeziehungen liegt
derzeit im Datenmodul. Das Model prueft Auswahl, freie Elternstellen und
Beziehungszyklen ueber eine vom Datenmodul bereitgestellte Elternabfrage.
Die laufende Auswahl von Beziehungstyp und Bezugsperson gehoert zum
`TFamilienAuswahlModel`.
das Hauptfenster behandelt weiterhin Bestaetigung und Anzeigeaktualisierung.
Der Ehe-Frame behandelt die Orts-Exits; das Datenmodul speichert Eheorte und
registriert gemeinsame Ortsvorschlaege und Orte. Der gemeinsame Eingabezustand
liegt im VCL-freien `TOrtEingabeModel`, die Control- und Timersteuerung in
`TOrtEingabe`; das Hauptfenster verdrahtet diese mit Frames und Datenmodul.
Andere Handler und Querzugriffe im Hauptfenster sind noch nicht umgestellt.

## Mandantenaufgaben und Ortsvorschläge

Das Datenmodul soll Mandantenöffnung und zugehörige Aufgaben koordinieren;
Mandantenwechsel und Neuanlage bleiben getrennte spätere Funktionen. Für die
Ortsvorschläge wird kein Hintergrundthread vorgesehen: Ein Timer im
Oberflächenthread verarbeitet begrenzte Portionen und gibt dazwischen die
Nachrichtenschleife frei. Ein einzelner langsamer Datenbankzugriff lässt sich
dabei nicht durch das Zeitbudget unterbrechen.

Beim Öffnen der Ortsauswahl wird ein Snapshot des aktuellen Zwischenstands
verwendet, während die Berechnung weiterläuft. Ihre Fortschritte ändern die
offene Liste nicht von selbst; Eingabe kann eine neue gefilterte Anfrage
auslösen. Beim Verlassen wird die Vorschlagsliste geleert, nicht der
eingegebene Wert. Die Berechnung pausiert auf Tab 1 und läuft danach weiter.
Auswahlzeiger und Zeiger der ausgewählten Person bleiben unverändert.

Der Scan und seine Snapshot-Datenstruktur liegen im Delphi-Datenmodul. Beim
Öffnen startet das Hauptformular den Scan; auf Tab 1 pausiert er. Personen-,
Adress-, Ehe- und Quellen-Ortsfelder verwenden Momentaufnahmen beim
Aufklappen und nach verzögerter Eingabe. Eigene Lese-Cursor bewahren Auswahl
und ausgewählte Person. Der Scan beginnt mit höchstens 100 Datensätzen und
passt die Portionsgröße an ein Zeitbudget von 75 ms an; die Pausen zielen
zusammen mit der Bearbeitungszeit auf etwa zehn Portionen je Sekunde.

`TForm1.FuelleAuswahllisten` lädt nicht mehr alle Orte in die Controls.
Die separaten Quellenlisten enthalten Quellentitel statt Ortsnamen.
Häufigkeiten entsprechen dem Scanstand; später gespeicherte neue Orte werden
ergänzt, aber ihre Häufigkeiten nicht laufend neu berechnet. Die Aufgaben und
Grenzen für Lazarus stehen in `AhnWin52\Docs\Tickets\AW52-0044.md`.

### Delphi: sichtbare, datenbankgebundene Ortsfelder

Alle genannten Ortsfelder sind aufklappbare `TDBComboBox`-Felder. Personen-,
Ehe- und Quellenfelder sind an den jeweiligen Datensatz gebunden; die drei
bedingt sichtbaren Ehefelder in Details verwenden einen eigenen flüchtigen
Entwurf, nicht die aktuell ausgewählte Ehe. Beim Personenentwurf wechselt die
Bindung der Personenfelder auf dessen getrennte Datenquelle.

Unit- und BDE-Integrationstests prüfen unter anderem Cursorerhalt, stabile
Momentaufnahmen, Filterung, freie Eingaben und die Trennung des Eheentwurfs.
Ein synthetischer Test mit 100.000 unterschiedlichen Ortsnamen benötigte auf
diesem System 47 ms für eine ungefilterte und 62 ms für eine gefilterte
Momentaufnahme. Das ist keine Latenzgarantie: Sowohl ein einzelner langsamer
Datenbankzugriff als auch eine Momentaufnahme über sehr viele unterschiedliche
Orte können das Zeitbudget überschreiten. Mandantenwechsel und -neuanlage sind
weiterhin spätere Funktionen.

## AHNEN-DOS record copy

The DBF-to-`ahntab` copy in `TForm3.ahndosein` now reads one
`TAhnenDOSDatensatz`, converts its 19 OEM text fields and writes the record
as a block. The other 22 text fields and the integer number retain their
original mapping. The caller still advances the source and controls the
surrounding tables and progress. Only one record is buffered; this is
synchronous Delphi/Windows code, not an asynchronous pipeline or a
Lazarus/DBParadox implementation.

The original loop was extracted unchanged into a private comparison build,
apart from replacing its dataset references with parameters. Its 325 DUnit
tests included all 42 fields, null/whitespace, a `BeforePost` failure and a
synthetic DBF-to-Paradox copy with reopen. The final implementation passed
326 DUnit and 59 golden tests and a Delphi 9 `build.cmd` rebuild in an
isolated source and fixture copy. The additional test exercises the three
phases without an open source. The BDE test uses synthetic tables; it is not
a live AHNEN-DOS import. Expected OEM text is calculated using the same
Windows conversion API, not an independent codepage oracle. All 163 fixture
files and their worktree counterparts retained their SHA-256 hashes. The
declaration and event checks each reported zero discrepancies.

The failure state is intentionally not identical in all cases. With the
input field `tx` missing, the old loop has already appended the target and
set its number, leaving it in `dsInsert`; the new read phase fails before
`Append`, leaving the target in `dsBrowse`. The `BeforePost` test leaves
both versions in `dsInsert` with the checked fields populated. Reading,
conversion and assignments now occur in separate blocks, so other failures
and reentrant dataset callbacks can observe different order or intermediate
state. The conversion makes its input string unique before calling the
in-place Windows API; mutation of another reference to that string is not
preserved. Full error/callback equivalence, threads and live import behavior
have not been established.

The following AHNEN-DOS marriage loop likewise reads, transforms and writes
one `TAhnenDOSEhe` at a time. The three slots, number offset, empty slot,
field mapping and swallowed `Post` exception retain their tested results.
The output uses the target dataset's named fields instead of direct references
to the data module's persistent fields. A private extraction of the old
loop passed 329 DUnit tests, including the synthetic DBF-to-Paradox-to-marriage
chain with reopen; the final version passed 330 DUnit and 59 golden tests and
the Delphi 9 build. The additional test executes the phases after closing the
source. This is not a full live import.

An invalid partner number is a documented difference: the old loop has
already appended and set `Nummer` when conversion fails, whereas the new
version fails before appending. Reading all marriage fields before conversion
and writing also changes other possible failure and callback ordering.
Neither loop's exception-state behavior should be treated as generally
equivalent or as a transaction guarantee.

The AHNEN-DOS person transfer from the temporary source table to
`tblPersonen` now also uses per-record EVA: `KopiereAhnenDOSPerson` reads
one source person, derives parent references, date/index fields and cleaned
comment lines in a `TAhnenDOSPerson`, then writes that person. The existing
comment popup still displays the cleaned memo before the appended
`Bemerk.:` and `Qu.:` text. Only the current person and its comment are held;
the tenant is not buffered. The field-by-field implementation was retained
in the tests as the comparison oracle. Synthetic tests compare mapped target
fields and popup text, and cover parent-number conversion, `Post` failure and
the phase behavior without an open source. `tests.cmd` passed 347 DUnit and
59 golden tests; `build.cmd` rebuilt the Delphi 9 application. No live
AHNEN-DOS import was performed.

The invalid-parent conversion deliberately still happens after `Append` and
number assignment, and the `Post` exception remains swallowed, matching the
observed prior target state. Reading and processing all source values before
the target write can nevertheless change other exception and callback
ordering; this is not full error-state equivalence, transactionality or
support for asynchronous pipelining.

The OSB (`kibu.dbf`) marriage copy in `TForm3.osbein` now uses the same
per-marriage EVA shape for its four six-character partner slots. The helper
reads the selected slot and marriage fields, applies the person-number offset,
then writes the marriage fields and index-year/month values. Empty slots,
the existing after-marriage date fallback and swallowed `Post` exceptions
remain covered. The separate OSB person-field and comment transfer in the
same procedure now uses a per-person EVA helper.

A test-only copy of the original field-by-field marriage mapping is compared
against the new helper using synthetic datasets and DBF-to-Paradox tables;
the tests cover all four slots, one empty slot, index fallback, invalid
partner numbers and `Post` failure. The short-path isolated Windows run passed
336 DUnit and 59 golden tests and the Delphi 9 application build. The prior
full golden attempt at a longer temporary path failed because BDE rejected
`NUMRES.DB` as too long; rerunning the test project under `C:\T` passed. No
live OSB import was performed. Invalid partner conversion now fails before
`Append` instead of leaving an inserted target row with its number set, as
the original did. Other source-read and callback failure ordering is not
claimed equivalent.

The `kibu.dbf` person loop now reads the source fields into one
`TOSBPersonQuelle`, processes offset, gender, date components, index date and
comment-line cleanup into one `TOSBPersonDatensatz`, then writes that person
and reuses the memo display's `Lines` list. The offset is not a tenant-sized
buffer: only the current person and their comment are held. `TForm3.ucase`
and the helper share the same German-umlaut-aware uppercase routine.

The test-only original field mapping and the new helper are compared across
all mapped fields using in-memory datasets and a synthetic DBF-to-Paradox
family. Cases cover multiple persons, parent offsets and zero references,
female gender conversion, German umlaut uppercase, baptism-date fallback,
comment `#$EC` trimming and source/bemerkung text, invalid parent conversion,
and swallowed `Post`
failure. The invalid parent still leaves an appended target with its number,
matching the original; other failures while reading all input fields now
occur before `Append`, so arbitrary exception/callback ordering is not claimed
equivalent. On this run `tests.cmd` passed 342 DUnit and 59 golden tests, and
`build.cmd` built the Delphi 9 application. No live OSB import was performed.

The GEDCOM Phase-III marriage-family flush in `sub_005BC604` now transfers one
`TAhnenGedcomEhe` record per family. It captures the family numbers, relation
and event/source text, processes date components, places, witnesses and
source references, then writes both reciprocal `tblEhen` rows. Conditional
event fields remain untouched when their GEDCOM values are absent; source
fields are still written only to the first reciprocal row, with the existing
duplicate-source check. The previous field-by-field implementation remains
in the tests as an oracle. Synthetic Paradox tests compare every mapped field
and cover a complete reciprocal pair, missing fields and duplicate sources.

The first `tests.cmd` run exposed that the runner compiles test units from an
explicit list; adding the GEDCOM unit to that list fixed the missing-DCU
failure. The final Windows run passed 349 DUnit and 59 golden tests, and
`build.cmd` rebuilt the Delphi 9 application. No live GEDCOM import was run.
Processing and parsing now finish before the first target append/edit, unlike
the old interleaved parse-and-write sequence. Parse, source-resolution and
other callback failures can therefore leave a different dataset state or
occur in a different order; complete exception-state equivalence,
transactionality and asynchronous pipelining are not established.

The later GEDCOM Phase-III family close in `gedein` also now packages one
family's accumulated snapshots into `TAhnenGedcomPhase3Familie` before
writing. Both the next-level-0 boundary and the `TRLR` tail call the same
writer, which emits the reciprocal `tblEhen` rows, appends the family
comment to each spouse when present, and derives `Indj`/`Indm` from the
church or civil year as before. Empty event values continue to overwrite
their destination fields. The test-only field-by-field oracle and the new
writer are compared across all 22 marriage fields and both spouse comments;
coverage includes reciprocal keys, civil-date index fallback and an
incomplete family.

The Phase-III writer retains the old swallowed person-`Post` exception and
the marriage-table post behavior. The parser currently initializes
`famkom` to empty and does not populate it, so its comment append remains
inactive in the existing flow. Packing the family before any target writes
changes possible dataset-event and failure ordering; this is not full
callback/error-state equivalence or a transaction. The synthetic test run
passed 351 DUnit and 59 golden tests, and `build.cmd` rebuilt the Delphi 9
application. No live GEDCOM import was performed.

The Phase-I GEDCOM `@REPO` and `@NOTE` branches in `gedein` now collect one
`TAhnenGedcomTextDatensatz` before appending it through the shared writer.
Repository identifiers retain the legacy closing `@`; repository
continuations retain their trimmed, 100-character slice and CRLF prefix.
Notes retain the inline text in both fields and append continuation slices
only to `Inh2`, without adding separators. UTF conversion and `rdflag` remain
at the original reads. Synthetic Paradox tests compare the old field mapping
with the record writer for multiline repository data and note continuations.

The initial Windows run passed 353 DUnit and 59 golden tests, and
`build.cmd` rebuilt the Delphi 9 application. No live GEDCOM import was run.
Unlike the former interleaved sequence, target `Append` now occurs after the
continuation loop, so read/conversion failure and dataset-event timing can
leave different state; full exception-state equivalence and transactionality
are not claimed.

The `0 @ INDI` start in `gedein` now packages the external GEDCOM number,
internal person number and initial person defaults into one
`TAhnenGedcomPersonStart`. Its writer emits the `tblGedcomHeader` mapping and
prepares the initial `tblPersonen` row as one per-person transfer. The legacy
`StrToInt` still runs after header `Append`, and the person `Post` remains in
the caller's swallowed-exception block. Synthetic old/new Paradox tests
compare all mapped fields and check invalid-number insert state and a failed
person `Post`. `tests.cmd` passed 356 DUnit and 59 golden tests;
`build.cmd` rebuilt the Delphi 9 application. No live GEDCOM import was run.
Record assembly precedes the first target mutation; only failures during that
assembly (for example allocation failure) can occur earlier than before.

The Phase-I extended-location branch (`0 @ _LOC`) now reads each place into
one `TAhnenGedcomErweiterterOrt`, including presence flags for the six
optional fields. The original tag checks and positional slices remain; absent
tags leave existing values unchanged, while found records still update and
missing records are appended. UTF conversion and `rdflag` remain at their
existing reads. Synthetic old/new Paradox tests cover all fields on insert
and a partial update that preserves unspecified values.

The target `FindKey`/`Edit`/`Append` now follows the bounded continuation
read, rather than preceding it. A read or conversion failure therefore no
longer leaves a target row in edit/insert state; callback and failure-state
ordering is not fully equivalent. `tests.cmd` passed 358 DUnit and 59 golden
tests, and `build.cmd` rebuilt the Delphi 9 application. No live GEDCOM import
was run.

The Phase-I `0 @S` source-title transfer in `gedein_5` now buffers one
`TAhnenGedcomQuellentitelDatensatz` and publishes it at the next level-0
boundary or the Phase-I tail. The legacy `tit` index, title lookup, exact tag
matching and slices, date-range handling, and `NOTE`/`CONC`/`CONT`/`AUTH`
memo concatenation remain unchanged. Missing tags preserve existing fields;
an existing title with no recognized child tags is not posted, while a new
title is still created. Synthetic old/new Paradox tests cover every mapped
field, a new title with no extra tags, partial updates, and single-post/no-post
behavior. `tests.cmd` passed 362 DUnit and 59 golden tests; `build.cmd`
rebuilt the Delphi 9 application. No live GEDCOM import was run.

The previous code could append or post the title table once per recognized
line; publication now occurs once after the complete source record. A read,
conversion or later dataset callback failure can therefore leave different
intermediate state or ordering. This does not claim complete exception-state
equivalence, transactionality, live-import safety or asynchronous pipelining.

The Phase-I `0 @P` transfer in `gedein_5` now buffers one
`TAhnenGedcomReferenzortDatensatz` and writes it at the next level-0 boundary
or Phase-I tail. The existing `Repso2` place-name resolution and `ort_` lookup
remain in the parser; exact tag matching and slices for abbreviation,
coordinates, administrative fields, postal-code variants, Maidenhead and
government fields are retained. Missing child tags preserve existing values,
and a new place is still created even when no recognized optional tags occur.
Synthetic old/new Paradox tests cover all mapped fields, postal-tag precedence,
partial updates and an empty-detail new place, including exactly one post for
an updated/created place and no post for an unchanged existing place.
`tests.cmd` passed 373 DUnit and 59 golden tests; `build.cmd` rebuilt the
Delphi 9 application. No live GEDCOM import was run.

The old path could post once for each recognized child tag; it now publishes
once per place record. The active-record guard also prevents the global `PL`
mode from applying place tags outside the current `0 @P` block. Mapping-table
updates still occur before the place write, so read, callback and error
ordering is not fully equivalent. This is not a transaction, live-import
safety or asynchronous-pipelining guarantee.

The Phase-I `0 @N` note-object path now buffers one note's identifier,
number, old identifier and contiguous `1 CONT` text, then publishes at the
next level-0 boundary or Phase-I tail. New notes are still created without
continuations; existing notes without continuations are not posted. The exact
legacy CRLF prefix and `Copy` offset are preserved. Synthetic old/new
`TClientDataSet` tests cover new and existing notes, multiple continuations,
field retention, and one-post/no-post behavior. `tests.cmd` passed 373 DUnit
and 59 golden tests; `build.cmd` rebuilt the Delphi 9 application. No live
GEDCOM import was run.

The separate `1 NOTE @N` and `2 NOTE @N` reference registrations remain
unchanged. A pending note is flushed before note, source or place-reference
lookups that use the shared `Repso2` index. A later `1 CONT` after such a
flush still follows the legacy cursor-based write path, as does the existing
global `0note` mode outside a pending note buffer. Writes now occur later than
the original per-line posts, so intermediate callback/error state is not
equivalent; this is not transactionality, live-import safety or asynchronous
pipelining.

The active Phase-II `0 @ INDI` start in `gedein_5` now packages the initial
person number, zeroed parent numbers and `Lebt='n'` in one
`TAhnenGedcomPhase2PersonStart`. Its writer retains the legacy singleton
`Edit` versus `Append` choice and intentionally leaves the dataset in its
original edit/insert state for subsequent GEDCOM tags. Synthetic Paradox tests
compare new-row, singleton-edit and append-after-existing states and values.
`tests.cmd` passed 373 DUnit and 59 golden tests; `build.cmd` rebuilt the
Delphi 9 application. No live GEDCOM import was run.

This only moves the initial values into a per-person record object. Later
Phase-II tags still assign fields directly to the active dataset row; this is
not full person-record buffering or error/callback equivalence.

The active Phase-II person accumulates its email, telephone and web address
in one `TAhnenGedcomPersonKontakt`. The legacy `2 EMAIL`, `1 EMAIL`,
`1 EMA`, `1/2 PHON`, `1 URL` and `1 WWW` slices and last-value-wins behavior
are retained. Presence flags make this a partial update: omitted fields remain
unchanged, including when the singleton first person is edited. The contact
record is written before the next `0 @ INDI` initialization or Phase-III
transition; its buffer is reset for each person. Synthetic Paradox tests
compare the previous line-by-line mapping and cover tag precedence, telephone
truncation, omitted values and per-person isolation.

Writing is delayed until the person boundary, so field errors and dataset
callbacks can occur later and in a different order than before. The helper
does not post the person row, buffer the whole person or tenant, and does not
provide transactionality, live-import safety or asynchronous processing.
No live GEDCOM import was run.

The same active person now accumulates postal fields in
`TAhnenGedcomPersonAdresse`. The existing `ADR1`, `ADR2`, `ADR3`, `ADR4`,
`ADR5`, `CITY` and `POST` recognition order and mappings remain, including
the current `AHNENWIN 4` condition: `ADR3` maps to `PLZ` for that format and
to `Adrzus` otherwise; `ADR4`/`ADR5` only map to `Ort` for that format.
`CITY` and `POST` override earlier `Ort` and `PLZ` values, respectively.
Presence flags preserve omitted target fields. Synthetic Paradox tests compare
the old line-by-line mapping for both format branches, precedence, partial
updates and per-person isolation.

The address buffer shares the contact record's person-boundary flush and is
reset for each `0 @ INDI`. The existing `1 ADDR` global marker remains
unchanged. Writes are delayed until the boundary; dataset callback/error
ordering is therefore not equivalent, and no transactionality or live-import
safety is claimed. No live GEDCOM import was run.

The active Phase-II `1 SOUR @...@` branch still resolves the reference through
`Repso2` index `ih` at the original point in parsing, then accumulates the
resolved text in one `TAhnenGedcomPersonQuelle`. Existing substring-based
duplicate detection, empty-lookup behavior, trimming and `"; "` separator are
preserved, including the initial value for an edited singleton person. Only
the person `Quelle` assignment is deferred to the same person boundary;
`2 SOUR @...@` event-source handling remains in `sour`. Synthetic Paradox
tests compare the aggregation against the former field-by-field code for
duplicates, substring matches, empty values, initial values and person
isolation. They do not independently validate source-reference resolution.
`tests.cmd` passed 386 DUnit and 59 golden tests; `build.cmd` rebuilt the
Delphi 9 application.

Deferring this field write changes dataset callback/error timing and does not
provide a transaction or live-import guarantee. No live GEDCOM import was run.

For active Phase-II `2 SOUR @...@` references, the source lookup still happens
through `Repso2` index `ih` at the parser's original point. The resolved text
is accumulated separately in the person's birth, baptism, death or burial
source field, according to the existing `BIRT`/`BAPT`/`DEAT`/`BURI` state.
Substring duplicate detection, empty-lookup behavior and `"; "` appending are
preserved. Changed fields are written with the other person buffers at the
next-person or Phase-III boundary. Synthetic Paradox tests compare the old
field-by-field behavior, verify all four target mappings, per-event isolation,
duplicates, substring matches, empty values and per-person reset.
`tests.cmd` passed 390 DUnit and 59 golden tests; `build.cmd` rebuilt the
Delphi 9 application.

This only covers `2 SOUR` references handled by `sour`; plain-text source
values and other event/source paths are unchanged. Deferred field writes change
dataset callback/error timing and do not provide transactionality or
live-import safety. Source lookup itself is not independently validated; no
live GEDCOM import was run.

## Report ownership refactoring

The preview's overview-font handler delegates report font and band changes to
`TForm15.SetzeUebersichtsschrift`. The FOKO print handler delegates its report
label setup to `TForm23.SetzeFokoSpaltenbeschriftungen`. Both retain the
existing assignment order and behavior; the QuickReport preview remains
unimplemented. `TestListenvorschau` checks the resulting font and band state
and invokes the FOKO print handler against streamed forms. Further cross-form
and data-module field clusters remain; this is not a complete
application-wide refactoring.

The OFB setup cluster in `TForm3.ofb2` now delegates the pre-prompt memo hide,
report-header setup, and dataset binding to `TForm15.VersteckeOFBBerichtsmemo`,
`TForm15.BereiteOFBBerichtskopfVor`, and
`TForm15.BindeOFBBerichtsdaten`. The output dataset is still opened between
header setup and binding, preserving the original ordering. Focused coverage
verifies the header, visibility, column layout, dataset and field bindings.

The corresponding `TForm3.ofb3` cluster uses the same report-owned methods.
The pre-dialog memo change, ignored dialog result, fixed `OFB` caption, and
dataset-open ordering remain unchanged. `ofb3` disables `AutoSize`, whereas
`ofb2` disables `AutoStretch`; the explicit text-sizing mode preserves this
distinction. `TestListenvorschau` checks both modes with synthetic datasets.
The Golden integration now drives the actual OFB menu handler, parameter
selection, title prompt and shared preview on the disposable BDE fixture; it
also checks cancellation and restores the fixture manifest. The test exposed
an inverted menu-result check (`butt1` means print, `butt8` means cancel),
which is corrected. Dialog automation is not physical-user input, and OFB
export dialogs, printing and visual comparison remain untested.

The Spitzen-/Basisahnen composition port now delegates report control setup
and final font sizing to `TForm15.BereiteSpitzbasisBerichtVor` and
`TForm15.FinalisiereSpitzbasisBericht`. The service still prepares the report
before opening its data and finalizes it afterwards. An empty subtitle leaves
the previous caption intact, while whitespace is applied. The arguments are
evaluated before the form method runs, rather than reading global values at
each former assignment; reentrant changes and exceptional cases are not
covered by this refactoring.

`TestSpitzbasisDruck` checks both heading variants, bindings, layout, subtitle
handling and final font sizes on a streamed form with a synthetic dataset.
`tests.cmd` passed 298 DUnit and 49 golden tests, and `build.cmd` succeeded
with Delphi 9. The full live Spitzen-/Basisahnen report and printing workflow
were not tested; QuickReport preview remains unimplemented.

The name and place register paths (`TForm3.NList` and `OList`) now share
`TForm15.BindeRegisterdaten` and `RichteRegisterberichtEin`. The dataset is
still bound before it is opened; the layout is applied afterwards. Their
different column widths and the case-sensitive `fahren von` heading rule
remain distinct. The two-column setting now precedes the preview-control
visibility changes; reentrant callbacks and intermediate failure states were
not tested.

`TestListenvorschau` checks the bindings and both register layouts on a
streamed form with an inactive synthetic dataset, including heading-rule
and reuse cases. `tests.cmd` passed 300 DUnit and 49 golden tests, and
`build.cmd` succeeded with Delphi 9. The full register workflows and printing
were not tested; QuickReport preview remains unimplemented. Static declaration
and event checks reported zero discrepancies. `streamcheck.cmd` reported
48 of 49 checks successful: the unchanged `TBearbeitenFrame` has 73 components
but its check expects 75. Earlier commit `b2acddc9` removed two file-list
controls without updating that expectation; the report form streamed.

StreamCheck now uses an explicitly empty isolated directory, runs as a
console application and streams forms without their production create/destroy
events. It checks the main form's data-module binding and that datasets remain
closed at the checks; this is not a production startup test. The actual
wrapper passed 49 checks in an isolated source copy; an intentionally wrong
frame count returned exit code 1, and a missing argument returned 2.

The descendant-list setup in `TForm19.nachf` delegates memo preparation and
report layout to `TForm15.BereiteNachfahrenlistenMemoVor` and
`RichteNachfahrenlisteEin`. Dataset opening, positioning, report-dataset
assignment, `QRDefault`, the later open, preview controls and page columns
remain at their original call sites. Both memo clears are retained. Empty or
whitespace-only subtitles preserve the existing caption; a nonempty subtitle
is assigned without trimming. Arguments are evaluated before each extracted
method runs instead of at the former individual assignments; reentrant changes
and exceptional intermediate states were not tested.

`TestListenvorschau` checks memo preparation, layout, bindings and subtitle
handling on streamed forms with an inactive synthetic dataset. In an isolated
source and fixture copy, `tests.cmd` passed 302 DUnit and 49 golden tests, and
`build.cmd` succeeded with Delphi 9. The golden tenant used a private temporary
directory, with a calculated maximum path length of 72 characters. Declaration
and event checks found no discrepancies. The complete live descendant-list
and printing workflow was not tested; QuickReport preview remains unimplemented.

The name-register, place-register and descendant-list paths now delegate
their identical preview-control setup to
`TForm16.ZeigeListenschriftUndWerkzeuge`. It shows the font label and button,
then reuses `ZeigeListenwerkzeuge` for the two speed buttons in the original
order. Other controls, including the paper-size button, are left unchanged.
The global form is now read once per call rather than once per assignment;
reentrant form replacement and exceptional intermediate states were not tested.

`TestListenvorschau` checks visibility, unchanged enabled states and reuse
on a streamed preview form. In an isolated source and fixture copy,
`tests.cmd` passed 303 DUnit and 49 golden tests, and `build.cmd` succeeded
with Delphi 9. The golden tenant used a private temporary directory with a
calculated maximum path length of 72 characters. Declaration and event
checks found no discrepancies. The complete live register and descendant-list
workflows and printing were not tested; QuickReport preview remains unimplemented.

The duplicate-entry report setup in
`TPersonenlistenAnsichtPort.BereiteBerichtVor` now delegates to
`TForm15.RichteMehrfacheintraegeBerichtEin`. It retains the common list setup
followed by the single-column layout, font and field adjustments, including
the unconditional subtitle assignment and repeated dataset unbinding.
Preview controls and the later dataset open remain in their prior positions.
The global report form is now read once rather than for each assignment;
reentrant form replacement and exceptional intermediate states were not tested.

`TestListenvorschau` checks the resulting bindings and layout on a streamed
form with an inactive synthetic dataset, including empty-subtitle reuse.
In an isolated source and fixture copy, `tests.cmd` passed 304 DUnit and 49
golden tests, and `build.cmd` succeeded with Delphi 9. The golden tenant used
a private temporary directory with a calculated maximum path length of 72
characters. Declaration and event checks found no discrepancies. The complete
live duplicate-entry report and printing workflow was not tested; QuickReport
preview remains unimplemented.

The person-list composition now delegates grid preparation and individual
person rows to `TBearbeitenFrame.BereitePersonenlistenRasterVor` and
`ZeigeEinzelpersonen`. Preparation still applies to both list modes, while
individual rows retain their name and number columns and become visible even
when empty. The scan and progress sequence is unchanged. The frame is now
resolved once per method call rather than for each grid assignment; reentrant
replacement and exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks the streamed frame's header, populated and empty
rows, and visibility, restoring the prior grid state afterwards. In an
isolated source and fixture copy, `tests.cmd` passed 304 DUnit and 50 golden
tests, and `build.cmd` succeeded with Delphi 9. The private golden tenant
directory was at most 72 characters; its longest fixture file path was at
most 83 characters. The complete live person-list workflow was not tested.

The progress-label cluster now belongs to `TBearbeitenFrame`: `ZeigeFortschritt`
retains the original show, zero, refresh and description-label order;
`SetzeFortschrittswert` sets and refreshes the value; and
`VerbergeFortschritt` hides the two labels in their original order.
`TForm1.lab18ein` remains the existing entry point. The person-list and
Spitzen-/Basisahnen ports use the frame methods without changing their value
formatting or scan lifecycle. The frame is resolved once per grouped call and
value arguments are evaluated before the method body; reentrant replacement
and exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks the existing entry point, value and description,
visibility, enabled states and reuse on the streamed frame, restoring its
previous label state. In an isolated source and fixture copy, `tests.cmd`
passed 304 DUnit and 51 golden tests, and `build.cmd` succeeded with Delphi 9.
The private golden tenant directory was at most 72 characters and its longest
fixture file path at most 83 characters. Declaration and event checks found no
discrepancies. Live scan workflows and on-screen repaint timing were not tested.

The Tiny-Tafel report setup in `TOKBottomDlg.sbtFertigClick` now delegates to
`TForm15.BereiteTinyTafelBerichtVor`. The existing assignment order, low-level
byte write, unmodified second data-field name and non-trimmed subtitle rule
remain intact. Dataset opening, column count and preview-control changes stay
at their original call sites. Form, dataset and title arguments are now
resolved before the extracted method runs; reentrant changes and exceptional
intermediate states were not tested. The meaning of the existing byte write
was not independently verified.

`TestListenvorschau` checks bindings and layout with an inactive synthetic
dataset, including empty and whitespace-only subtitles and unchanged later
preview settings. In an isolated source and fixture copy, `tests.cmd` passed
305 DUnit and 51 golden tests, and `build.cmd` succeeded with Delphi 9. The
private golden tenant directory was at most 72 characters and its longest
fixture file path at most 83 characters. Declaration and event checks found no
discrepancies. The full Tiny-Tafel workflow and printing were not tested;
QuickReport preview remains unimplemented.

The Familienblatt text-report layout in `TForm17.bbtFertigClick` now delegates
to `TForm15.RichteFamilienblattTextberichtEin`. The report dataset is cleared,
band heights and visibility are set, and both title labels are shown in the
original order. An empty or whitespace-only subtitle preserves the previous
caption; a nonempty subtitle is assigned without trimming. At that stage, memo
preparation and copying, output-dataset operations, preview controls and page
columns remained at their original call sites. Form and title arguments are
resolved before the extracted method runs rather than at each former
assignment; reentrant changes and exceptional intermediate states were not
tested.

`TestListenvorschau` checks layout and subtitle reuse on a streamed form with
an inactive synthetic dataset, including untouched memo content, column count,
text bindings and enabled states. In an isolated source and fixture copy,
`tests.cmd` passed 306 DUnit and 51 golden tests, and `build.cmd` succeeded
with Delphi 9. The private golden tenant directory was at most 72 characters
and its longest fixture file path at most 83 characters. Declaration and event
checks found no discrepancies. The complete live Familienblatt text-report
workflow and printing were not tested; QuickReport preview remains unimplemented.

The preceding Familienblatt text-memo preparation now delegates to
`TForm15.BereiteFamilienblattTextmemoVor`. It shows the memo, sets its left
position, width and font size, and clears its lines in the original order.
Unlike descendant-list preparation, it leaves `Enabled` unchanged. The
`QRDefault` call, dataset opening and row-copy loop remain in place. The
global form is resolved once, and width and font-size arguments are evaluated
before the method begins; reentrant changes and exceptional intermediate
states were not tested.

`TestListenvorschau` checks memo preparation and reuse on a streamed form,
including unchanged enabled state, report binding, band height and page
columns. In an isolated source and fixture copy, `tests.cmd` passed 307 DUnit
and 51 golden tests, and `build.cmd` succeeded with Delphi 9. The private
golden tenant directory was at most 72 characters and its longest fixture
file path at most 83 characters. Declaration and event checks found no
discrepancies. The complete live Familienblatt text-report workflow and
printing were not tested; QuickReport preview remains unimplemented.

The Familienblatt text-report path now reuses the existing
`TForm16.BereiteFamilienblattVorschauVor` for its five preview-control
visibility changes, in their original order. Output-dataset opening still
precedes them; the report column assignment and preview-form `Show` still
follow. The global preview form is now resolved once for the grouped call;
reentrant form replacement and exceptional intermediate states were not tested.

`TestListenvorschau` checks the existing method on a streamed preview form,
including visibility, unchanged enabled states and reuse. In an isolated
source and fixture copy, `tests.cmd` passed 308 DUnit and 51 golden tests,
and `build.cmd` succeeded with Delphi 9. The private golden tenant directory
was at most 72 characters and its longest fixture file path at most 83
characters. Declaration and event checks found no discrepancies. The test
does not execute the full live Familienblatt text-report path or printing;
QuickReport preview remains unimplemented.

The report-layout cluster in `TForm1.Vorlist` now delegates to
`TForm15.RichteVorfahrenlisteEin`. It retains the original label and band
heights, visibility and stretching settings, and title assignment order.
The intermediate heading from the details frame is still assigned and later
replaced with `Vorfahren` at the original call site. Empty or whitespace-only
subtitles preserve the previous caption; nonempty subtitles remain untrimmed.
Dataset binding, `QRDefault`, reopening, preview controls and final report
settings remain in place. Form and title arguments are resolved before the
extracted method runs; reentrant changes and exceptional intermediate states
were not tested.

`TestListenvorschau` checks layout and subtitle reuse on a streamed form with
an inactive synthetic dataset, including untouched memo content, column
count, bindings and enabled states. In an isolated source and fixture copy,
`tests.cmd` passed 309 DUnit and 51 golden tests, and `build.cmd` succeeded
with Delphi 9. The private golden tenant directory was at most 72 characters
and its longest fixture file path at most 83 characters. Declaration and event
checks found no discrepancies. The complete live ancestor-list workflow and
printing were not tested; QuickReport preview remains unimplemented.

The ancestor-list parameter setup in `TForm1.Listen` and `TForm1.Vorlist`
now uses `TForm19.ZeigeKekNummernEingabe` for the shared control visibility
and positions. `BereiteVorfahrenlistenLayoutVor` applies the three
`Vorlist`-specific panel assignments first; the different panel dimensions in
`Listen` remain at their original call site. Assignment order is unchanged.
The global dialog is resolved once per grouped call; reentrant replacement
and exceptional intermediate states were not tested.

`TestSmoke` checks the streamed dialog's controls, preserved text and enabled
states, unrelated controls, distinct panel dimensions and reuse. In an
isolated source and fixture copy, `tests.cmd` passed 310 DUnit and 51 golden
tests, and `build.cmd` succeeded with Delphi 9. The private golden tenant path
was bounded at 71 characters and its longest fixture path at 83 characters.
Declaration and event checks found no discrepancies. The test does not show
the modal dialog or execute the complete live list workflow.

The shared ancestor-list caption, choices and non-marital-option visibility
now belong to `TForm19.BereiteVorfahrenlistenAuswahlVor`.
`RichteVorfahrenlistenFuerListenEin` adds the original `Listen`-specific
visibility and panel layout before reusing the Kekule controls setup.
`Vorlist` applies only the shared selection setup in its original conditional
branch and retains its separate layout. The global dialog is resolved once
per grouped call; reentrant replacement and exceptional intermediate states
were not tested.

`TestSmoke` checks both setups on a streamed form, including choice order,
repeated preparation, distinct panel settings, checkbox state and unchanged
input text. In an isolated source and fixture copy, `tests.cmd` passed 312
DUnit and 51 golden tests, and `build.cmd` succeeded with Delphi 9. The private
golden tenant path was bounded at 71 characters and its longest fixture path
at 83 characters. Declaration and event checks found no discrepancies. The
modal dialog and complete live list workflows were not exercised.

The descendant-list setup in `TForm1.Listen` now delegates to
`TForm19.RichteNachfahrenlistenFuerListenEin`, preserving the caption,
choices, checkbox visibility, panel dimensions and Kekule-control hiding in
their original order. The initial options-panel hide and the surrounding
mode selection and modal-dialog handling remain at the call site. The global
dialog is resolved once for the grouped call; reentrant replacement and
exceptional intermediate states were not tested.

`TestSmoke` checks the streamed dialog after switching from the ancestor
setup, including repeat preparation, preserved text, checked and enabled
states, and unrelated controls. In an isolated source and fixture copy,
`tests.cmd` passed 313 DUnit and 51 golden tests, and `build.cmd` succeeded
with Delphi 9. The private golden tenant path, including its trailing
separator, was bounded at 72 characters and its longest fixture path at 83
characters. Declaration and event checks found no discrepancies. The modal
dialog and complete live descendant-list workflow were not exercised.

The browser-control setup for the Christian name-day and HTML family-sheet
paths now belongs to `TForm10.BereiteNamenstageVor` and
`TForm10.BereiteFamilienblattHTMLVor`. The methods retain their differing
visibility values and assignment orders; the family-sheet method leaves the
caption unchanged. File generation and browser navigation remain in the
original callers. The global form is resolved once per grouped call;
reentrant replacement and exceptional intermediate states were not tested.

`TestSmoke` checks the streamed browser form's two states and reuse, including
preserved text, enabled states, caption and dimensions. In an isolated source
and fixture copy, `tests.cmd` passed 314 DUnit and 51 golden tests, and
`build.cmd` succeeded with Delphi 9. The private golden tenant path, including
its trailing separator, was bounded at 72 characters and its longest fixture
path at 83 characters. Declaration and event checks found no discrepancies.
The test does not navigate the browser or execute the live output workflows.

The ancestor-list preview controls now belong to
`TForm16.BereiteVorfahrenlistenVorschauVor`. It reuses the existing preview
standard for the first two visibility assignments and retains the following
two assignments in their original order. Dataset opening still precedes the
call; the report column and title assignments still follow it. The global
preview form is resolved once for the grouped call; reentrant replacement
and exceptional intermediate states were not tested.

`TestListenvorschau` checks the streamed preview form's visibility, unchanged
enabled states, unrelated controls and reuse. In an isolated source and
fixture copy, `tests.cmd` passed 315 DUnit and 51 golden tests, and `build.cmd`
succeeded with Delphi 9. The private golden tenant path, including its
trailing separator, was bounded at 72 characters and its longest fixture
path at 83 characters. Declaration and event checks found no discrepancies.
The live ancestor-list workflow and printing were not tested; QuickReport
preview remains unimplemented.

The Tiny-Tafel preview-control changes now belong to
`TForm16.VerbergeTinyTafelVorschauwerkzeuge` and
`TForm16.ZeigeTinyTafelVorschauwerkzeuge`. They retain their original order
around the report changes: the latter shows only two of the three controls,
leaving `sbtWert1` hidden. It does not restore prior visibility or introduce
exception cleanup. The global preview form is resolved once per grouped
call; reentrant replacement and exceptional intermediate states were not
tested.

`TestListenvorschau` checks both phases on the streamed form, including the
hidden control, unchanged enabled states, unrelated controls and reuse. In an
isolated source and fixture copy, `tests.cmd` passed 316 DUnit and 51 golden
tests, and `build.cmd` succeeded with Delphi 9. The private golden tenant path,
including its trailing separator, was bounded at 72 characters and its longest
fixture path at 83 characters. Declaration and event checks found no
discrepancies. The live Tiny-Tafel workflow and printing were not tested;
QuickReport preview remains unimplemented.

The two GEDCOM-writing progress initializations now belong to
`TBearbeitenFrame.ZeigeGedcomSchreibfortschritt`. The callers retain their
distinct initial values (`0 %` and one space), the surrounding dialog and
dataset operations, and the original visibility, caption and refresh order.
The global form and frame are resolved once per grouped call; reentrant
replacement and exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks both values, unchanged enabled states and an
unrelated caption, and repeated use of the streamed frame. In an isolated
source and fixture copy, `tests.cmd` passed 316 DUnit and 52 golden tests, and
`build.cmd` succeeded with Delphi 9. The private golden tenant path, including
its trailing separator, was bounded at 72 characters and its longest fixture
path at 83 characters. Declaration and event checks found no discrepancies.
Live GEDCOM workflows and repaint timing were not tested.

The four matching GEDCOM-reading progress initializations now delegate to
`TBearbeitenFrame.ZeigeGedcomLesefortschritt`. The frame shares the ordered
visibility, caption and refresh operations with the existing writing setup;
the reading description retains its two trailing spaces. Surrounding file,
dialog and dataset operations remain in place. The global form and frame are
resolved once per grouped call; reentrant replacement and exceptional
intermediate states were not tested.

`TestPersonenTabsHost` checks the streamed frame's reading state, unchanged
enabled states and an unrelated caption, repeated use, and switching between
reading and writing. In an isolated source and fixture copy, `tests.cmd`
passed 316 DUnit and 53 golden tests, and `build.cmd` succeeded with Delphi 9.
The private golden tenant path, including its trailing separator, was bounded
at 72 characters and its longest fixture path at 83 characters. Declaration
and event checks found no discrepancies. Live GEDCOM workflows and repaint
timing were not tested.

Three GEDCOM preparation paths and one checking path now delegate their
description-label setup to `TBearbeitenFrame.ZeigeFortschrittsbeschreibung`.
The original captions, including the checking caption's trailing space, and
the visibility, caption and refresh order remain unchanged. The existing
GEDCOM reading and writing setup reuses the same method. The global form and
frame are resolved once per grouped call; reentrant replacement and
exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks both descriptions, an empty description, reuse,
and preservation of the progress value's caption, visibility and enabled
state, as well as an unrelated caption. In an isolated source and fixture copy,
`tests.cmd` passed 316 DUnit and 54 golden tests, and `build.cmd` succeeded
with Delphi 9. The private golden tenant path, including its trailing separator,
was bounded at 72 characters and its longest fixture path at 83 characters.
Declaration and event checks found no discrepancies. Live GEDCOM workflows
and repaint timing were not tested.

The two OFB report paths now delegate their creation-status setup to
`TBearbeitenFrame.ZeigeOFBErstellung`. Unlike the GEDCOM description setup,
it assigns the caption before showing the label, then refreshes it. The
callers still refresh the main form afterward. The global form and frame are
resolved once per grouped call; reentrant replacement and exceptional
intermediate states were not tested.

`TestPersonenTabsHost` checks the streamed frame with the label initially
hidden and already visible, repeated use, and preservation of the progress
value, enabled states and an unrelated caption. In an isolated source and
fixture copy, `tests.cmd` passed 316 DUnit and 55 golden tests, and `build.cmd`
succeeded with Delphi 9. The private golden tenant path, including its
trailing separator, was bounded at 72 characters and its longest fixture path
at 83 characters. Declaration and event checks found no discrepancies.
Live OFB workflows, printing and repaint timing were not tested.

The FOKO creation handler now delegates its initial progress captions to
`TBearbeitenFrame.SetzeFOKOStartanzeige` and its loop updates to the existing
`SetzeFortschrittswert`. The initial description retains seven trailing
spaces and neither method changes visibility. `Form1.lab18ein`, the progress
calculation and the later hide operations remain in place. The global form
and frame are resolved once per grouped call; reentrant replacement and
exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks the streamed frame while hidden and after
`lab18ein`, a progress update, repeated setup, unchanged enabled states and
an unrelated caption. In an isolated source and fixture copy, `tests.cmd`
passed 316 DUnit and 56 golden tests, and `build.cmd` succeeded with Delphi 9.
The private golden tenant path, including its trailing separator, was bounded
at 72 characters and its longest fixture path at 83 characters. Declaration
and event checks found no discrepancies. The live FOKO creation workflow and
repaint timing were not tested.

Tiny-Tafel progress now delegates its setup to
`TBearbeitenFrame.ZeigeTinyTafelFortschritt`, sets the description before
reusing `ZeigeFortschritt` (previously reached through `Form1.lab18ein`), and
uses the existing frame methods for updates and hiding. The `div 2`
calculation and dataset operations remain in the handler; hiding has not been
moved into exception cleanup. The global form and frame are resolved once per
grouped call; reentrant replacement and exceptional intermediate states were
not tested.

`TestPersonenTabsHost` checks setup, a progress update, hiding and reuse on
the streamed frame, including unchanged enabled states and an unrelated
caption. In an isolated source and fixture copy, `tests.cmd` passed 316 DUnit
and 57 golden tests, and `build.cmd` succeeded with Delphi 9. The private
golden tenant path, including its trailing separator, was bounded at 72
characters and its longest fixture path at 83 characters. Declaration and
event checks found no discrepancies. The live Tiny-Tafel workflow, printing
and repaint timing were not tested.

The OSB import's progress setup now delegates to
`TBearbeitenFrame.ZeigeOSBLeseFortschritt`, reusing the ordered frame setup
and retaining the description's ten trailing spaces. Loop updates use
`SetzeFortschrittswert`; the percentage calculation and later `Hide` calls
remain in the handler, without new error cleanup or a zero-denominator guard.
The global form and frame are resolved once per grouped call; reentrant
replacement and exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks setup, a progress update and reuse on the
streamed frame, including unchanged enabled states and an unrelated caption.
In an isolated source and fixture copy, `tests.cmd` passed 316 DUnit and 58
golden tests, and `build.cmd` succeeded with Delphi 9. The private golden
tenant path, including its trailing separator, was bounded at 72 characters
and its longest fixture path at 83 characters. Declaration and event checks
found no discrepancies. Live OSB import and repaint timing were not tested.

The AHNEN-DOS import now delegates its initial progress captions to
`TBearbeitenFrame.SetzeAhnenDOSStartanzeige` and loop updates to
`SetzeFortschrittswert`. The setup retains both refreshes of the description,
including the one before its caption changes, and its nine trailing spaces.
It does not change visibility. The subsequent `Form1.lab18ein` still changes
the initial `0 %` to `0`; the calculation and later hide calls remain in the
handler. No zero-denominator guard or exception cleanup was added. The global
form and frame are resolved once per grouped call; reentrant replacement and
exceptional intermediate states were not tested.

`TestPersonenTabsHost` checks the streamed frame while hidden, the subsequent
`lab18ein` reset, a progress update and repeated setup, including unchanged
enabled states and an unrelated caption. In an isolated source and fixture
copy, `tests.cmd` passed 316 DUnit and 59 golden tests, and `build.cmd`
succeeded with Delphi 9. The private golden tenant path, including its
trailing separator, was bounded at 72 characters and its longest fixture
path at 83 characters. Declaration and event checks found no discrepancies.
Live AHNEN-DOS import and repaint timing were not tested.

The Familienblatt text-report transfer now reads the complete output dataset
into a temporary list before the report form appends the lines. There is no
text transformation. Existing text, empty and null values, whitespace,
embedded line breaks, row order and the read-error prefix were checked
against the extracted original loop with synthetic datasets. A separate
output-error comparison preserved the exception and displayed prefix, but
exposed an intentional timing difference: the old source cursor remained on
the second row, while the buffered version had already reached EOF. Reentrant
callbacks can therefore observe different cursor and memo states; global form
and field references are captured once, and the complete text also consumes
additional memory. No general callback or exceptional-state equivalence is
claimed.

The original-loop comparison passed 319 DUnit tests; after the change,
`tests.cmd` passed 320 DUnit and 59 golden tests. `build.cmd` succeeded with
Delphi 9, and declaration and event checks found no discrepancies. The
comparison uses synthetic `TClientDataSet` rows and the streamed report form;
it does not execute the full live Familienblatt workflow or printing.

## MVVM-Fortschritt: Berichtspfade im Hauptfenster

**Berichtsschnitt 1 – Listenvorschau:** `TForm1.druck` und `QRDefault` sind
Einstiegspunkte ohne Ablaufsteuerung. `AHNListenvorschauKomposition` verdrahtet
den ViewModel-/Dienstaufruf mit den vorhandenen globalen Instanzen; die
Schrittfolge liegt in `AHNListenvorschauDienst`, `Table14`-Operationen in
`TDataModule2` und die jeweiligen Controls in `TForm15`/`TForm16`. Das
ViewModel selbst hat keine globalen Formular- oder Datenmodulreferenzen.

**Berichtsschnitt 2 – Druck der globalen Suche:** `TForm1.drucken1Click`
stößt `GlobaleSucheDruckbefehlAusfuehren` an. `TGlobaleSucheDruckDienst`
besitzt den Ablauf samt Treffer-/Abbruchzweigen; sein Port wird in
`AHNGlobaleSucheDruckKomposition` mit VCL-Dialogen, vorhandener `Table16`,
`TForm15` und `TForm16` verdrahtet. `TGlobaleSucheDruckViewModel` nimmt den
View-Befehl an. Layout/Kopfzeile bleiben Methoden von `TForm15`,
Vorschausteuerung von `TForm16`, Tabellenzugriffe von `TDataModule2`. Es wird
kein Dataset dupliziert. `Tests/TestGlobaleSucheDruck.pas` prüft Erfolgsfolge,
Trefferlosigkeit und Titelabbruch. Build, 252 DUnit-Tests, 49 StreamChecks und
statische Prüfungen (0 Befunde) sind gelaufen. Ein Golden-Lauf meldete zuvor den
in `MVVM-Uebergabe.md` dokumentierten Table5-Index-Testfehler; die Erwartung
wurde danach testseitig auf den Zustand am Beginn des Commitversuchs korrigiert.
Der anschließende Golden-Prozess wurde vom Benutzer manuell abgebrochen; der
korrigierte Stand ist daher nicht mit Golden verifiziert. Visueller
Reportvergleich bleibt offen.

**Berichtsschnitt 3 – Quellenliste:** `TForm1.Quellenliste1Click` ist ein
reiner Einstieg zu `QuellenlisteDruckbefehlAusfuehren`. `TQuellenlisteDruckDienst`
steuert den Anwendungsfall, während `AHNQuellenlisteDruckKomposition` den Port
mit BDE, Dialogmeldung und vorhandenem Bericht/Vorschaudienst verbindet.
`TDataModule2.ErzeugeQuellenliste` verwendet die bestehenden `Table38` und
`Table14`, behält deren Reihenfolge sowie die führende Leerzeile. Die
Einspalteneinstellung liegt auf `TForm15`. Zwei DUnit-Fälle sichern Erfolg und
fehlende Quellen. Nach diesem Schnitt: Build erfolgreich, 254 DUnit-Tests,
49 StreamChecks und statische Prüfungen ohne Befund. Golden wurde nicht erneut
gestartet; der vorherige Golden-Prozess wurde manuell abgebrochen und der
korrigierte Rollback-Test bleibt daher unbestätigt.

**Berichtsschnitt 4 – Orts-/Namenslisten:** Die vier Menüpunkte für
Ortslisten (markierter Name/alle Personen) und Namenslisten (Ort/alle Personen)
delegieren an `TOrtslistenDruckDienst`; ihre BDE-Listenbildung liegt in
`TDataModule2.SammleOrtsliste` und das Schreiben weiterhin in `Table14`.
Vorhandene `Table8`/`Table10`/`Table13` sowie deren Index- und Iterationsfolge
bleiben erhalten. Der Kompositionsport bildet die alten Auswahl-, Speicher-,
Modus- und Cursorpfade nach. Der Dienst verwendet `TOrtslistenModus`; nur die
Kompositionsgrenze übersetzt die Enumeration in Legacy-`gModus`-Strings.
`TestOrtslisteDruck` prüft Datenweitergabe, Modus, Abbruch und Leer-Treffer. Im
vollständigen Lauf: Build erfolgreich, 259 DUnit- und 48 Golden-Tests bestanden,
StreamCheck 49/49, `checkimpl.py`/`checkevents.py` ohne Befund. Der frühere
Golden-Rollbackfehler ist nun mit der Testkorrektur verifiziert; visueller
Reportvergleich bleibt offen.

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
| `dbm` | TDBMemo | `dbmKommentar` |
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
| `lkc` | TDBLookupComboBox | `lkcVerein` |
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
- Der Semantikteil beschreibt Aufgabe und Bedeutung des Controls, nicht den
  konkreten, uebersetzbaren oder veraenderlichen Inhalt. Beispielsweise heisst
  das Autorenlabel `lblAutor`, nicht nach der aktuell angezeigten Person.
  Vorhandene Namen werden bei passenden Arbeiten schrittweise angepasst.
- Nummerierte Namen ohne Caption behalten ihre Ordnungszahl nur als letztes
  Segment (`edtWert1`, `edtWert2`), nie als alleinigen Namen (`edt1`).
- Tabellenfelder folgen `fld<Entitaet><Feld>`, z.B. `fldPersonNummer` statt
  `Table1Nummer`. Die Entitaet wird ueber die Tabelle bestimmt (Table1=Person,
  Table5=Ehe, Table9=Kind, Table10=Ehe, Table14=Liste, Table17=Person_alt,
  Table18=Ehe_alt, Table24=Ahnen, Table38=Quelle, ...).
- **Komponentenbezogene Eventnamen folgen dem Elementnamen** (seit 2026-12-08):
  `lstOrteClick`, `btnSuchenClick`, `radNeuClick`, `edtNameOderNummerKeyPress`.
  Formularbezogene Events (`FormActivate`, `FormCreate`, `FormShow`,
  `FormClose`, `FormKeyDown`) behalten ihre Namen.
- Die Offset-Kommentare (`//2F0`, `//944`, ...) bleiben unveraendert: sie sind
  die Originaladressen und jederzeit mit dem Disassembly vergleichbar.

**Umgesetzte Renames (O3):** Unit19 (36 Properties), Unit11 (7), Unit13 (28),
Unit10 (14) und als Pilot 2026-12-08 Unit14/`Ortsliste` (6: `bbtFertig`,
`shpTrennlinie`, `btnSuchen`, `chkGenau`, `lstOrte`, `btnSpeichern`). Bei
Unit14 wurden DFM inklusive `ActiveControl`, die Unit-Deklaration und alle
qualifizierten `Form14.ListBox1`-Zugriffe anderer Units mitgezogen; Eventhandler,
Offsets, Captions und DFM-Bindungen blieben unveraendert. Der benannte Gate
`Tests/TestKomponentenNamen.pas` streamt das echte DFM und verifiziert neue
Namen, Fehlen der alten Namen und die unveraenderten Bindungen.
Am 2026-12-08 folgten die vier benachbarten Listenformulare demselben Muster:

- `Unit28`/`Namensliste`: `lstNamen`, `Unit36`/`Berufsliste`: `lstBerufe`,
  `Unit39`/`Hofnamenliste`: `lstHofnamen`, `Unit29`/`Quellenliste`: `lstQuellen`; zusaetzlich
  `shpTrennlinie`, `bbtFertig`, `btnSuchen`, `chkGenau`, `btnSpeichern` (jeweils nach
  DFM-Caption). `Unit29` weicht ab: `Fertig` ist ein `TSpeedButton` => `sbtFertig`,
  und `Button2`/`Button1` sind vertauscht (`btnSuchen`/`btnSpeichern`).
- Die vier `FormXX.ListBox1`-Zugriffe in `AHNHauptfenster.pas` und
  `AHNImportExport.pas` wurden mitgezogen; die historischen Offset-Kommentare
  `{FormXX.ListBox1 //...}` blieben bewusst unveraendert.
- `Tests/TestKomponentenNamen.pas` deckt nun sieben Faelle ab (ein eigener Fall
  pro Formular bei den vier Listen); der Gate streamt das echte DFM und prueft
  neue Namen, Klassen, Captions, `ActiveControl`, fehlende Altnamen und die
  unveraenderten Eventbindungen.

Am 2026-12-08 folgten die drei Umbenennen-Dialoge Unit34/NamenUmbenennen,
Unit37/BerufUmbenennen und Unit40/HofnamenUmbenennen (je acht
Properties): lblNeuerName/lblNeuerBeruf/lblNeuerHofname, lblHinweis,
lblAktuellerName/lblAktuellerBeruf/lblAktuellerHofname,
edtNeuerName/edtNeuerBeruf/edtNeuerHofname, btAbbruch, btFertig und
die beiden unbeschrifteten Trennlinien shpTrennlinieOben/shpTrennlinieUnten (nach
der DFM-Position benannt, nicht nach der Nummer). Die drei aufrufenden
Listenformulare wurden bei FormXX.Label3/FormXX.Edit1 mitgezogen; Eventhandler
und historische Methodenadress-Kommentare blieben unveraendert.

**Falle beim DFM-Rename:** Ein Wortgrenzen-Ersatz von Label3 traf auch das
Caption-Literal Caption = 'Label3' in BerufUmbenennen.dfm und
HofnamenUmbenennen.dfm. Der Gate TestKomponentenNamen hat die geaenderten
Captions sofort gemeldet; sie wurden wiederhergestellt. Bei spaeteren DFM-Renames
mussen Caption-Literale ausdruecklich ausgenommen oder danach geprueft werden.
Zum Abschluss folgten am 2026-12-08 die sechs kleinen Dialoge:

- `Unit4`/`KindEinfuegen`: `panAuswahl`, `radNeu`, `radAuswahl`, `radZurueck`.
- `Unit26`/`GedcomSchreiben`: `grpUmfang`, `radVorfahren`, `radNachfahren`,
  `radAllePersonen`, `sbtNichtsDergleichen`.
- `Unit20`/`FokoErstellen`: `panDaten`, `lblVerein`, `lblMitgliedsnummer`,
  `lkcVerein` (neues Praefix `lkc` fuer `TDBLookupComboBox`),
  `edtMitgliedsnummer`, `bbtFertig`, `bbtAbbruch`.
- `Unit21`/`FokoBearbeiten`: `lblSortierhinweis`, `sbtFertig`, `sbtDrucken`,
  `dbgFoko`, `btnTextdateiSpeichern`, `mnuZeile`, `mnuZeileLoeschen`,
  `dlgTextdatei`; die `PopupMenu`-Bindungen von Grid und Label folgen.
- `Unit38`/`FokoAbkuerzungen`: `memAbkuerzungen`.
- `Unit3`/`ImportExport`: `lblNameOder`, `lblDatensatzNr`, `lblVornamen`,
  `edtNameOderNummer`, `edtVornamen`, `bbtSchonGefunden`, `btnSuchen`,
  `qryAuswahl`, `dlgOeffnen`, `dlgSpeichern`.
- Fremdqualifizierte Zugriffe in `AHNHauptfenster.pas` und
  `AHNImportExport.pas` wurden mitgezogen; `Form27.Edit1`,
  `Form1.SaveDialog1` und sonst die historischen Offset-/Adresskommentare
  blieben unveraendert. Der Rename-Ersatz arbeitet zeilenweise ausserhalb
  von Kommentaren und String-Literalen, damit Captions und alte
  Kommentarreferenzen erhalten bleiben.
- `Tests/TestKomponentenNamen.pas` deckt nun sechzehn Faelle ab.

Am 2026-12-08 wurden zusaetzlich alle komponentenbezogenen Eventnamen der 18 O3-Formulare nach dem Elementnamen umbenannt: DFM-Bindungen, published-Deklarationen, Implementationen und der direkte Aufruf Form20.BitBtn1Click -> Form20.bbtFertigClick in AHNHauptfenster.pas. Historische Adress-/Offset-Kommentare mit den Altnamen bleiben bewusst erhalten. Der neue Gate-Fall TestEventnamenFolgenElementnamen prueft alle 18 DFMs zeilenweise; checkevents.py bleibt 0/0.

**O3-Abschluss (2026-12-14):** Alle uebrigen Anwendungsforms tragen sprechende Namen (837 Komponenten in 28 Forms). Die Regeln gelten unveraendert: Typpraefix + Caption/DataField, bei fehlender Semantik `WertN`, komponentenbezogene Handler = Elementname + EventSuffix. Die neun ungenutzten QR/WPPDF/Login/Password-Ressourcen sind ausgenommen. Fremdqualifizierte Zugriffe wurden instanz- und klassenbezogen mitgezogen (`Form9.`, `TForm9.`, `Form27.`, `DataModule2.`), `FindComponent`-Strings angepasst und die Legacy-Aliase des Hosts sind am selben Tag im W3o-Rest vollstaendig entfernt. Zwei Stellen leiten die Slotnummer weiter aus dem Control-Namen ab (`TBilderGalerieFrame.BildAngeklickt`, Test-Helper `BildSlot`) und wurden auf `imgGalerie`/`imgWertN` umgestellt. Der Gate `TestKeineKryptischenKomponentennamen` prueft alle Anwendungs-DFMs; `TestEventnamenFolgenElementnamen` bleibt auf die 18 Pilotformulare begrenzt, weil mehrere Controls legitimately denselben Handler teilen. `tests.cmd`: 280 Unit-Tests + 48 Golden, 0 Fehler; StreamCheck 49/49; statische Checks 0/0.

**W3o (2026-12-14):** Die 38 BDE-Tabellen und ihre 38 DataSources im Datenmodul tragen fachliche Entitaetsnamen (`tblPersonen`, `tblEhen`, `tblOrte`, `tblVorfahren`, `tblAdoptionen`, `tblPaare`, `tblGedcomQuellen`, `tblBerufe`, `tblHofnamen`, …). Gleiche physische Dateien behalten die Entitaet und unterscheiden sich durch ein Instanz-Suffix (`tblPersonen2`..`tblPersonen7`, `tblEhen2`..`tblEhen4`). Die 623 Feldkomponenten folgen dem Tabellennamen (`Table1Nummer` → `tblPersonenNummer`). `TableName`, `IndexName` und `FieldName` sind Datenmodell und bleiben unveraendert; nur die Delphi-Bezeichner wurden mechanisch ersetzt. Der Gate `TestFachlicheTabellennamen` in `Tests/TestKomponentenNamen.pas` schreibt dies fest.

**W3o-Rest (2026-12-14):** Danach sind auch die 140 Legacy-Control-Aliase im
Host entfernt. Die Alias-Felder waren keine DFM-Komponenten, sondern wurden in
den `Verdrahte*Frame`-Routinen auf Frame-Controls gesetzt; alle Verwendungen
(inklusive `Form1.<Alias>` in zwölf weiteren Units und sechs Tests) zeigen jetzt
direkt auf das Frame, z. B. `Form1.StringGrid5` → `Form1.BearbeitenFrame.grdListe`,
`Form1.DBEdit1` → `Form1.AdresseFrame.dbeTelefon`, `Form1.StringGrid3` →
`Form1.EheFrame.grdPartner`. Die Offset-Kommentare der ehemaligen Deklarationen
bleiben als `//… [Alias X → Frame.Y]` im Host. Handler-Namen (`DBEdit1Exit`,
`StringGrid3Click` …) und historische Kommentarzitate bleiben unveraendert.
Der Gate `TestKeineLegacyAliase` in `Tests/TestKomponentenNamen.pas` verlangt,
dass weder Deklarationen/Zuweisungen noch `Form1.<Alias>`-Zugriffe im Code
auftauchen; `tests.cmd`: **282 Unit-Tests + 48 Golden, 0 Fehler**.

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
`Image1` und `UpDown1`. Nicht gleichartige Bildbloecke (`bild_entf`,
`bmpjpg1Click`) bleiben bewusst in der View; `TabSheet9Show` der Bildgalerie
laeuft seit Schritt 7 ueber die Ereigniskette.
Vor dem W3-Pilot umfasste die DUnit-Suite 109 Unit-Tests plus 3 Golden-Integrationstests (2026-12-06). Nach dem W3-Frame-Pilot und dem Host-Gate: 120 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler). Mit dem O3-Namenspilot (Unit14) am 2026-12-08: 123 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler). Nach den vier benachbarten Listenformularen am selben Tag: 127 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler). Nach den drei Umbenennen-Dialogen: 130 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler). Nach den sechs kleinen Dialogen: 136 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler). Nach der Eventnamen-Korrektur: 137 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler). Nach dem E1-Paarlauf und der Korrektur der Skalierung beider Kalender am 2026-12-09: 141 Unit-Tests plus 8 Golden-Integrationstests (0 Fehler); neuer Gate `Tests/TestKalender.pas` mit vier Faellen. Nach dem W3-Folgeschritt am 2026-12-10 (Frame/ViewModel des Geschwister-Tabs): 150 Unit-Tests plus 10 Golden-Integrationstests (0 Fehler), StreamCheck 42/42. Nach dem Text-Tab am selben Tag: 155 Unit-Tests plus 13 Golden-Integrationstests (0 Fehler), StreamCheck 43/43. Nach den Tabs 7/8 (versteckte Suche und Adresse) am selben Tag: 166 Unit-Tests plus 19 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach dem ersten Schritt der W3-Zielarchitektur (SetFocus der Suche per Ereigniskette): 168 Unit-Tests plus 19 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach Schritt 2 (Abonnentenlisten statt 1:1-Events, Abbestellung bei Deaktivierung): 169 Unit-Tests plus 19 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach Schritt 3 (Titel, DataSource und Doppelklick der Suche auf derselben Kette): 173 Unit-Tests plus 19 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach Schritt 4 (Adresse: Titel und Ort-Exit auf derselben Kette): 176 Unit-Tests plus 19 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach Schritt 5 (Text: Titel und Memo-Exit auf derselben Kette): 179 Unit-Tests plus 20 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach Schritt 6 (Geschwister, 2026-12-11): 185 Unit-Tests plus 23 Golden-Integrationstests (0 Fehler), StreamCheck 45/45. Nach Schritt 7 (Bildergalerie, 2026-12-12): 191 Unit-Tests plus 23 Golden-Integrationstests (0 Fehler), StreamCheck 45/45.

**Testbarkeitsgrenze (W1, W2 und W3 abgenommen 2026-12-06):** Neue und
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
Einbettung in der Form1-DFM. Das End-to-End-DUnit-Gate des echten Form1-
TabShow-/Klickdatenflusses ist mit `Tests/TestGalerieHost.pas` nachgeholt:
vier Faelle im Golden-Rumpf mit echtem `TForm1`, echtem `TabSheet9Show`,
`Image2Click`, injiziertem W1-Dialogdienst-Mock und selbst erzeugten JPEGs
unter `%TEMP%`. Ja vertauscht beide Dateien und laedt die zweite in `Image1`;
Nein und Abbrechen aendern weder Dateien noch `Image1`. Das Mock-Protokoll
sichert die Host-Dialogparameter `Bild 1 und Bild 2 vertauschen ?`,
`mtConfirmation`, `[mbYes, mbNo]`, Default 0.
Der bestaetigte Originalablauf fragt ueber `IAHNDialogDienst` mit den Originalparametern
`mtCustom`, `[mbYes, mbNo]`, Default 0; danach laesst der Host `Image1` aktualisieren. Das
Legacy-Verhalten `Image26` nicht verbergen/nicht leeren und das doppelte
Verbergen von `Image22` bleiben absichtlich erhalten. Visueller Vergleich
gegen das Original bleibt offen.

**W3 Folgeschritt (2026-12-10):** `TabSheet5` („Geschwister") hostet
`TGeschwisterFrame` (`Units/AHNGeschwister.pas`, `Forms/Geschwister.dfm`).
Der Frame besitzt `Label26` und `StringGrid4` samt Titelzentrierung,
Leeren/Schreiben der Grid-Zellen und den Doppelklick; die Auswahl geht
senderlos ueber `IGeschwisterAktionen`. Der Host reicht den Kontext explizit
und behält die BDE-Lesezugriffe sowie den
`FindKey`/`anzeigen`-Pfad (`GeschwisterPersonOeffnen`). Die reine
Aufbereitung (Titel, 6-Ziffern-Ketten, G/H-Kennung, fünf Spaltenwerte)
liegt im neuen `Units/AHNGeschwisterVM.pas`; der Nummernzellentest liegt
beim Frame. Die
ursprünglichen Form1-Felder und Adresskommentare `//474`, `//478` sind in
den Frame gewandert; `TForm1.StringGrid4DblClick` und `TabSheet5Enter`
bleiben als adress-/DFM-kompatible Wrapper. `Tests/TestGeschwister.pas`
(acht BDE-freie Faelle) und `Tests/TestGeschwisterHost.pas` (zwei Faelle im
Golden-Rumpf mit echter DFM und echten Daten) sichern Einbau und Pfad.
Kein visueller Originalvergleich dieses Tabs; E1 bleibt getrennt.

**W3 Folgeschritt 2 (2026-12-10):** `TabSheet6` („Text") hostet
`TTextFrame` (`Units/AHNText.pas`, `Forms/Text.dfm`) mit `Label21` und
`DBMemo1`. Der Frame hat nur View-Arbeit: Titel setzen und den Memo-Exit
weitergeben; er greift nicht auf globales `Form1` zu und kennt kein
`DataModule2`. Die Titelregel aus `TForm1.TabSheet6Enter` (005E28CC) liegt im
neuen `Units/AHNTextVM.pas`: „Text zu:  " plus Name/Vorname, dann das erste
nicht leere Jahr aus Geburt/Taufe/Tod/Begräbnis (`Trim` für die Prüfung,
Rohwert für die Ausgabe). Der Host injiziert `DataSource1` und `DataField
= 'Kommentar'` ausdrücklich, behält den alten Speicherpfad `speich1` hinter
`OnMemoExit` und führt `DBMemo1` als adresskompatiblen Alias (//408) sowie
`TForm1.DBMemo1Exit` als Wrapper (006180D0) weiter. Deshalb bleiben alle
querverweisenden `Form1.DBMemo1`-Zugriffe in `AHNFamilienblattParameter`,
`AHNListenParameter`, `AHNImportExport` und `AHNHauptfenster` unverändert.
`Tests/TestText.pas` (fünf BDE-freie Fälle) und `Tests/TestTextHost.pas`
(drei Golden-Fälle) sichern DFM, Datenbindung, Titel und Wrapper-Kette.
Kein visueller Originalvergleich dieses Tabs; E1 bleibt getrennt.

**W3 Folgeschritt 3 (2026-12-10; Such-Bindung/Titel/Doppelklick unten aktualisiert):** `TabSheet7` (versteckte Suche) hostet
`TSucheFrame` (`Units/AHNSuche.pas`, `Forms/Suche.dfm`) mit nun fachlich
benanntem `lblSuchTitel` und `grdSuchtreffer`; `TabSheet8` („Adresse") hostet `TAdresseFrame`
(`Units/AHNAdresse.pas`, `Forms/Adresse.dfm`) mit `Label78`, `Panel2` und
dessen 28 Untercontrols. Beide Frames sind reine Views ohne `Form1`-Zugriff
und ohne `DataModule2`. Die reinen Regeln liegen in `ViewModels/AHNSucheVM.pas`
(Indexname `namgeb` und die fünf Titelformen „Ist … blutsverwandt mit:",
„Verbindung von …", „Kind von … u. …", „Vater von …", „Mutter von …") und
`Units/AHNAdresseVM.pas` („Adresse von: " plus UpperCase-Name und Vorname,
mit dem Leerzeichen auch bei leerem Vornamen). Der Host bindet die vorhandene
`Table9` einmal an `dscSuche` und injiziert `DataSource1` bzw. alle sieben
`DataField`-Werte in `VerdrahteAdresseFrame`; die BDE-Pfade
`TabSheet7Enter`, `DBGrid2DblClick` und `ComboBox4Exit` bleiben als
adresskompatible Wrapper. `DBGrid2` (//488), `DBEdit1` (//7FC) und
`ComboBox26` (//8AC) waren bis zum W3o-Rest Aliase im Host; die Zugriffe aus
weiteren Units und Host-Handlern laufen jetzt direkt über `SucheFrame.grdSuchtreffer`,
`AdresseFrame.dbeTelefon` und `AdresseFrame.cmbAdressort`. `Tests/TestSuche.pas` (fünf),
`Tests/TestAdresse.pas` (sechs), `Tests/TestSucheHost.pas` (drei) und
`Tests/TestAdresseHost.pas` (drei) sichern DFM, Datenbindung, Titelregeln
und Wrapper-Verdrahtung. Der echte `TabSheet7Enter` wird im Golden-Rumpf
nicht aufgerufen: er ruft `DBGrid2.SetFocus` auf einem unsichtbaren Tab und
würfe dort `EInvalidOperation`; stattdessen wird die DFM-Verdrahtung geprüft.
Kein visueller Originalvergleich; E1 bleibt getrennt.

**W3-Zielarchitektur (2026-12-10, schrittweise; nicht auf alle Tabs gleich anzuwenden):** Das bisherige Zielbild war
streng ereignisgetrennt: der **Host ändert nur seinen eigenen Zustand** und
meldet Änderungen über ein Ereignis; er kennt kein ViewModel. Das
**ViewModel abonniert diese Ereignisse**, berechnet die Folge Zustände und
meldet View-Aktionen über ein eigenes Ereignis; es kennt den View nicht.
Der **View abonniert die Aktionen seines ViewModels** und führt sie selbst
aus (`SetFocus`, Datenbindung, Titel). Eine dritte, neutrale Verdrahtungsunit
kennt alle drei Seiten und verbindet sie; fachliche Klassen sprechen nie
die Felder einer anderen Klasse an, sondern ausschließlich über Methoden
bzw. Ereignisse. Die Migration läuft tabweise und dokumentiert jeden
Schritt; die noch direkten Zugriffe sind Ablaufschuld.

**Schritt 1 (Suche, `SetFocus`; historisch, ersetzt im Such-Folgeumbau):** Neu `Units/AHNSucheSignale.pas` mit den
neutralen Typen `TSucheZustand`/`TSucheZustandEreignis` und
`TSucheAktion`/`TSucheAktionEreignis`. `TForm1` hat nur noch
`OnSucheZustand` und `MeldeSucheZustand`; die drei `DBGrid2.SetFocus`-Stellen
(Tab-Eintritt, Verbindungsauswahl, Personenanzeige) melden `szGridFokus`. `TSucheViewModel` empfängt das Ereignis in
`ZustandGeaendert` und meldet `saGridFokusieren`; `TSucheFrame` führt es in
`ViewAktionAusfuehren` aus und besitzt das ViewModel (`VerbindeViewModel`).
`Units/AHNSucheVerdrahtung.pas` ist die einzige Stelle, die Host, VM und
View kennt; der Host ruft nur `VerdrahteSucheSignale`. Die übrigen
Suche-Pfade (Titel, `DataSource`, Doppelklick) blieben zunächst bei den
bisherigen Host-Wrappern und wurden in Schritt 3 abgelöst.
`Tests/TestSuche.pas` (zwei neue Fälle) und `Tests/TestSucheHost.pas`
(prüft die Ereigniskette per `TMethod`) sichern den Übergang.

**Schritt 2 (Abonnentenlisten; historisch, entfernt im Such-Folgeumbau):** Delphi-Methoden-Events sind 1:1; für
mehrere Abonnenten und eine saubere Deaktivierung reicht ein `TMethod`
nicht aus. Neu `Units/AHNEreignisListe.pas` mit `TMulticastEreignis` als
wiederverwendbarer Liste (`Abonnieren`, `Abbestellen`, `Enthaelt`, `Anzahl`,
`Leeren`); Benachrichtigungen laufen über eine Kopie der Liste, damit sich
ein Handler während der Zustellung selbst abbestellen kann. In
`AHNSucheSignale.pas` gibt es die typisierten Ableitungen
`TSucheZustandListe` und `TSucheAktionListe`. Der Host besitzt jetzt
`FSucheZustand` (kein Single-Event mehr), das ViewModel `FAktion`, und
beide Seiten tragen sich in `Destroy` aus der jeweils fremden Liste aus,
bevor sie sich deaktivieren: `TForm1.Destroy` gibt die Komponenten (damit
den Such-Frame) frei und erst danach die Liste; `TSucheFrame.Destroy`
bestellt sich von `FVM.AktionEreignisse` ab, bevor es das VM freigibt;
`TSucheViewModel.AbonniereZustand`/`Destroy` halten die Host-Liste. Die
Liste ist ein einfaches `TObject`, daher bleibt `TForm1` bei 377
streamenden Komponenten. Ein neuer Fall in `Tests/TestSuche.pas` prüft
Abonnement, Abbestellung und Benachrichtigung; das Golden-Gate
prüft beide Listen per `TMethod`-Vergleich.

**Schritt 3 (Suche, Titel/DataSource/Doppelklick; historisch, entfernt im Such-Folgeumbau):** Die verbleibenden
direkten Host-Zugriffe auf den Such-View sind entfernt. `AHNSucheSignale.pas`
enthält jetzt die neutrale Indexkonstante `SUCHE_INDEX_NAME = 'namgeb'`
(Host und VM nutzen sie, ohne sich zu kennen), `TSucheTitelArt` mit den
fünf Titelformen, `TSucheTextListe`, `TSucheQuellenListe` und
`TSucheDoppelklickListe`. Der Host besitzt `FSucheTitel` und
`FSucheQuelle` und meldet `MeldeSucheTitel` / `MeldeSucheQuelle`; er
verwendet nicht einmal mehr `TSucheViewModel.IndexName` oder eine der
`Titel*`-Funktionen. Das ViewModel abonniert die drei Listen
(`AbonniereTitel`, `AbonniereQuelle`, zusätzlich zu `AbonniereZustand`),
baut den Titel in `TitelAus` aus den Rohdaten und meldet ihn über
`AktionTexte`; die Datenquelle wandert als neutrales `Pointer`-Payload
über `AktionQuellen`. Der View abonniert beide Aktionslisten und führt
`Label27.Caption` und `DBGrid2.DataSource` selbst aus. Der Doppelklick
läuft in Gegenrichtung: `TSucheFrame` meldet ihn auf
`DoppelklickEreignisse`, das ViewModel abonniert die Liste und gibt den
ursprünglichen `Sender` (das Grid) über `AktionDoppelklicks` an den
Host-Handler `DBGrid2DblClick` weiter. Nur `AHNSucheVerdrahtung.pas`
kennt alle drei Seiten. `TForm1.Destroy` gibt die drei Host-Listen erst
nach `inherited Destroy` frei; `TSucheFrame.Destroy` bestellt sich von
allen drei Aktionslisten ab, bevor es das VM freigibt, und das VM
bestellt sich in `Destroy` von allen vier fremden Listen ab. Vier neue
Fälle in `Tests/TestSuche.pas` und das erweiterte Golden-Gate
(`Tests/TestSucheHost.pas`) prüfen die komplette Kette per `TMethod`.

**Such-Frame-Folgeumbau:** Die Titel-/Quellen-/Fokus-/Klick-Ereignisketten
sind entfernt. `Forms/Suche.dfm` bindet `grdSuchtreffer` an die lokale
`dscSuche`; der Host bindet das bestehende `Table9` genau einmal. Die
Titelregeln liegen in `ViewModels/AHNSucheVM.pas`, der Host setzt den Titel
über einen schmalen Frame-Aufruf; Fokus ist ebenfalls ein lokaler Frame-Aufruf.
Der Grid-Doppelklick ruft senderlos `ISucheAktionen.SuchtrefferAuswaehlen`;
der Host passt das auf den vorhandenen BDE-Handler an. Der Offset-Alias
`DBGrid2` bleibt erhalten. `AHNSucheSignale` und `AHNSucheVerdrahtung` sind
entfernt. Der aktualisierte Testnachweis steht in
`Referenz-Testmatrix.md#folgeumbau-such-frame`. Coverage verwendet den
Vereinigungslauf aus DUnit und Golden; `Table9`-Binding und Index-/Fokuspfad
liegen im Host-Gate.

**Schritt 4 (Adresse, Titel/Ort-Exit; historisch, siehe Folgeumbau unten):** Das letzte direkte Event des Hosts
auf einem Frame (`AdresseFrame.OnOrtExit := ComboBox4Exit`) und der
`SetzeTitel`-Aufruf in `TabSheet8Enter` sind entfernt. Neu ist
`Units/AHNAdresseSignale.pas` mit `TAdresseTitelListe` (Rohdaten Name und
Vorname), `TAdresseTextListe` (fertiger Satz) und
`TAdresseOrtExitListe` (nur Sender). Der Host besitzt `FAdresseTitel` und
meldet über `MeldeAdresseTitel`; er kennt das ViewModel nicht mehr. Das
ViewModel abonniert die Host- und die View-Liste, baut den unveränderten
Titel `Adresse von: <UPPERCASE-Name> <Vorname>` und meldet ihn über
`AktionTexte`; der View setzt `Label78.Caption` selbst. Der Ort-Exit läuft
zurück über `TAdresseFrame.OrtExitEreignisse` →
`TAdresseViewModel.AktionOrtExits` → `Form1.ComboBox4Exit`, mit der
Ort-Kombo als Sender. Die DataSource1/DataField-Injektion bleibt wie
bisher ausdrücklich beim Host; die querverweisenden Aliase `DBEdit1` und
`ComboBox26` sind im W3o-Rest durch direkte `AdresseFrame`-Zugriffe ersetzt.
Nur `AHNAdresseVerdrahtung.pas` kennt alle drei Seiten.
`TAdresseFrame.Destroy` bestellt sich von der Titel-Aktionsliste ab,
das ViewModel von beiden fremden Listen; `TForm1.Destroy` gibt
`FAdresseTitel` nach `inherited Destroy` frei. Drei neue Fälle in
`Tests/TestAdresse.pas` und das erweiterte Golden-Gate
(`Tests/TestAdresseHost.pas`) prüfen die Kette per `TMethod`.

**Schritt 5 (Text, Titel/Memo-Exit; historisch, siehe Folgeumbau unten):** Auch im Text-Tab verbanden zwei
direkte Member-Zugriffe Host und View: der `SetzeTitel`-Aufruf in
`TabSheet6Enter` und die Zuweisung
`TextFrame.OnMemoExit := TextMemoVerlassen` in `VerdrahteTextFrame`.
Neu ist `Units/AHNTextSignale.pas` mit `TTextTitelListe` (die sechs
Rohdaten Name, Vorname, Geburts-, Tauf-, Sterbe-, Begräbnisjahr),
`TTextTextListe` (fertiger Satz) und `TTextMemoExitListe` (nur Sender,
das Memo). Der Host besitzt `FTextTitel` und meldet über
`MeldeTextTitel`; er kennt das ViewModel nicht mehr (weder den
statischen Titelaufruf noch den direkten Host-Handler auf den View).
Das ViewModel abonniert die Host- und die View-Liste, baut den
unveränderten Satz `Text zu:  <Name> <Vorname>[ * <Geb>| ~ <Tauf>|
+ <St>| # <Beg>]` (mit Trim-Prüfung, aber Rohwert-Ausgabe) und meldet
ihn über `AktionTexte`; der View setzt `Label21.Caption` selbst. Den
Memo-Exit reicht das VM über `AktionMemoExits` an
`Form1.TextMemoVerlassen` (006180D0 mit `speich1`), mit dem Memo als
Sender; `TextMemoVerlassen` wurde deshalb in den `published`-Bereich
des Hosts verlegt, damit die neutrale Verdrahtung darauf zugreifen
kann. Die DBMemo1-DataSource/DataField-Injektion und der DBMemo1-Alias
(//408) bleiben ausdrücklich beim Host. Nur `AHNTextVerdrahtung.pas`
kennt alle drei Seiten. `TTextFrame.Destroy` bestellt sich von der
Titel-Aktionsliste ab; das ViewModel von beiden fremden Listen;
`TForm1.Destroy` gibt `FTextTitel` nach `inherited Destroy` frei.
Auch die Reihenfolge in `FormCreate` wurde angepasst: `FTextTitel` wird jetzt
vor `VerdrahteTextFrame` erschaffen (der Verdrahtung fehlt sonst die Liste).
Drei neue Fälle in `Tests/TestText.pas` (
`TestMemoExitMeldung` statt `TestMemoExitCallback`,
`TestTitelRohdatenWerdenZurAktion`, `TestTitelAktionErreichtView`,
`TestMemoExitKette`) und das erweiterte Golden-Gate
(`Tests/TestTextHost.pas`, nun vier Fälle) prüfen die Kette per
`TMethod` sowie mit einer Live-Probe (Memo-Exit ⇒ Speicherver).

**Schritt 6 (Geschwister, Titel/Zeilen/Leerung/Geometrie; Doppelklick-Folgeumbau):**
Titel, Zeilen, Leerung und Geometrie laufen ueber die Kette Host -> Ereignis ->
ViewModel -> Aktion -> View. `Units/AHNGeschwisterSignale.pas` enthaelt acht
neutrale, typisierte Abonnentenlisten, den Datensatz `TGeschwisterZeile`
und die kettenneutrale
`AnhaengeNummerKette`; keine dieser Typen kennt Host, VM oder View. Der Host
besitzt die sechs Listen und meldet in `FormCreate`/`TabSheet5Enter` nur
Rohdaten (`MeldeGeschwisterTitel`, `MeldeGeschwisterZeilen`, Leerung,
`MeldeGeschwisterSpaltenbreiten`, `MeldeGeschwisterZeilenhoehe`). Das
ViewModel baut den Titel, die sechsstelligen Nummernketten und die G/H/S-
Kennung (als Klassenmethode; das lokale `kennText` vermeidet eine
Namensueberschattung) und reicht Aktionen an den View weiter. Der
Doppelklick prueft im Frame die Originalregel `Zelle > ' '` und ruft dann
senderlos `IGeschwisterAktionen.GeschwisterAuswaehlen` auf. Der Host erledigt
weiterhin `FindKey`/Tabwechsel/`anzeigen`; `GeschwisterPersonOeffnen(Sender, ..)`
bleibt als Kompatibilitaetseinstieg erhalten.
`TForm1.VerdrahteGeschwisterFrame` (in `FormCreate`) ruft
`VerdrahteGeschwisterSignale`; `AHNGeschwisterVerdrahtung.pas` ist die
einzige Einheit, die Host, ViewModel und View kennt. `FormCreate` replays die
originale Spaltenbreiten-Ableitung aus der Grid-Breite (Faktoren
1.3/4.5/1.2/1.2/1.5), deshalb prueft das Host-Gate die Live-Werte und das
reine Frame-Gate die im DFM abgelegten Werte (54/245/64/64/33). Die
abonnierten Listen gehoeren dem ViewModel (`TMethod(...).Data = frame.VM`),
nicht dem Host; Frame und VM bestellen sich vor der Deaktivierung ab. Das
Frame-Gate (`Tests/TestGeschwister.pas`, 13 Faelle) und das Host-Gate
(`Tests/TestGeschwisterHost.pas`, sechs Faelle) sichern Titelkette, Zeilen,
Leerung, Geometrie-Replay und Zeilenhoehe. Der Folgeumbau testet den senderlosen
Doppelklick-Filter im Frame-Mock und den echten Hostpfad im Golden-Test.
Wie in allen W3-Schritten wird `TabSheet7Enter` im Golden-Rumpf nicht
aufgerufen (`EInvalidOperation` durch `DBGrid2.SetFocus` auf dem
versteckten Tab). Aktueller Folgeumbau-Gate-Stand (2026-12-13):
**234 DUnit + 38 Golden**, Build SUCCESS, StreamCheck 47/47,
`checkimpl.py` 0; `checkevents.py` meldet nur den bekannten
`UpDown1Click`-Befund.

**Schritt 7 (Bildergalerie, 2026-12-12):** Mit der Bildergalerie ist der
letzte der nachgezogenen Tabs auf die Ereigniskette umgestellt. Neu sind
`Units/AHNBilderGalerieSignale.pas` (neun neutrale Abonnentenlisten, die
Werttypen `TBilderGalerieBild`/`TBilderGalerieAuswahl`/`TBilderGalerieTausch`
und die Boolean-Funktion `TBilderGalerieFrageEreignis` fuer die Ja/Nein-
Rueckfrage), `Units/AHNBilderGalerieVM.pas` und
`Units/AHNBilderGalerieVerdrahtung.pas`. Der Host besitzt
`FGalerieKontext`/`FGalerieVerlassen` und meldet in `TabSheet9Show`/
`TabSheet9Exit` nur Rohdaten; er setzt keine 1:1-Callbacks mehr auf den View
und ruft `ZeigeBilder`/`BeimVerlassen` nicht mehr direkt auf. Das ViewModel
baut den Ueberschriftentext mit `UmlautObercase`, den historischen Scan
`a..y` mit `Slot = Ord(Zeichen) - Ord('a') + 2`, die Auswahlbeschriftungen,
die Frage `Bild N und Bild M vertauschen ?` und die Reihenfolge der beiden
`SaveToFile`-Aufrufe. Der Klick geht zurueck View -> VM -> Host: die
`TBilderGalerieFrame`-Klickliste meldet Slot und Hint, das VM meldet die
Frage an `Form1.GalerieTauschBestaetigen` (publiziert, originale Dialog-
parameter unveraendert) und nach Ja den Refresh an
`Form1.GalerieTauschAbgeschlossen` (`Image1`). Die Beschriftungsfelder
werden ueber eine Feldermenge geschrieben, damit das Originalverhalten
erhalten bleibt: beim Eintritt nur Label94/Label98 leeren, nach einem Klick
alle fuenf. Verdrahtet wird nur in `FormCreate` ueber
`VerdrahteBilderGalerieFrame`. `Image22` wird weiter zweimal versteckt,
`Image26` beim Eintritt nicht angefasst und beim Verlassen nicht geleert;
`bild_entf` und `bmpjpg1Click` bleiben bewusst in der View. Sechs neue
Faelle in `Tests/TestBilderGalerieVM.pas` und das umgestellte
`Tests/TestBilderGalerie.pas`/`Tests/TestGalerieHost.pas` sichern Regeln und
Kette per `TMethod` und Live-Probe. `Tests/TestBilderGalerie.pas` hat unver-
aendert 11 Faelle, das Host-Gate weiter vier. Kein visueller Original-
vergleich; E1 bleibt getrennt.

**E1-Teilpaarlauf 2026-12-13:** Auf frischen getrennten Wegwerfkopien
(`%TEMP%\e1g\{o,r}`) mit identischen Test-JPEGs wurde die Rekonstruktions-
sicht der Galerie visuell geprueft: Titel `CARE JOE`, drei Bilder in den
Slots 2/3/4, leere Auswahl-Labels — wie von der Schritt-7-Kette erwartet.
Die Original-EXE startete ebenfalls, liess sich aber in dieser Session
nicht auf `TabSheet9` navigieren (synthetische Mausklicks und `Ctrl+Tab`
wurden vom VCL-Tab-Control bzw. `DBGrid`/`TMemo` nicht verarbeitet).
Ein Original-Screenshot und damit der Paarvergleich bleiben offen; es wird
keine E1-Gleichheit behauptet. Naeheres in `Restplan.md`.

**O1, Schritt 11 (2026-12-13):** Erster umgesetzter Fall des optionalen
Backlogs O1. `TForm1.datcheck` (005D859C, 14 Aufrufe in `Edit*Exit`-
Handlern) ist von einem duennen Dialog-Wrapper auf den puren Service
`AHNHelpers.DatumPruefMeldung` umgestellt: der Helper prueft mit Trim je
Teil und `StrToDate` ueber die punktkonkatenierten Rohwerte und liefert
`''` oder den originalen Meldetext; der Host besitzt nur noch
`ShowMessage`. Damit bleibt die Aufgabentrennung erhalten: kein VM-/View-
Bezug im Service, keine Fachregel im Code-Behind. Der Regressionstest
`Tests/TestDatum.pas` (neun Faelle) stand vor der Implementierung und
scheiterte zunaechst mit `E2003 DatumPruefMeldung`. `tests.cmd`:
**200 Unit-Tests + 23 Golden-Tests, 0 Fehler**; Build SUCCESS;
StreamCheck 45/45; statische Checks 0/0 (nur `UpDown1Click`).

**Bewusste Abweichung vom Original, Auswahl-Filter (2026-12-13; vereinfacht 2026-12-13):** Der
skalierte Modal-Dialog `Form3` beim Wechsel auf den 1. Tab `Auswahl`
(`TabSheet1Show` @0060EAF0, `TabSheet1MouseDown` @005E62D4) wird im Tab-Pfad
durch ein dauerhaftes 40 px hohes `panFilter` im neuen `TAuswahlFrame`
ersetzt; das `DBGrid1` wandert mit in den Frame. Der Host besitzt weiter die
BDE-Schritte, aber die Auswahl-spezifischen Ereignislisten und Verdrahtungs-Unit
sind entfernt: Aktivierung leert Felder, setzt den Fokus und refresht das Grid
direkt im Frame; Suche, Trefferuebernahme, Buchstabennavigation und Escape
laufen senderlos ueber `IAuswahlAktionen`. Die unveraenderten Suchregeln
(`SuchauftragAus`, `FindKey`/`FindNearest`, `gIntWert14` nur am ersten EditExit)
liegen als pure Funktionen in `ViewModels/AHNAuswahlVM.pas`. `dscAuswahl` ist
lokal im Frame-DFM und bindet genau einmal an das vorhandene `Table9`; es wird
kein zweiter BDE-Cursor angelegt. `Form3` bleibt fuer die acht uebrigen
`ShowModal`-Aufrufer (u. a. `Verwandtschaft1Click`, Vater/Mutter) erhalten;
die Abweichung betrifft ausschliesslich den Tab-Pfad. Sie ist bewusst und
ohne E1-Gleichheitsbehauptung dokumentiert (`Restplan.md`, `Recon-Notizen.md`).
`tests.cmd`: **236 Unit-Tests + 36 Golden-Tests, 0 Fehler**; Build SUCCESS;
StreamCheck 47/47; `checkimpl.py` 0; `checkevents.py` nur der bekannte
`UpDown1Click`-Befund. Kein visueller Originalvergleich; E1 bleibt getrennt.

**O1, Schritt 13 (2026-12-13):** Zweiter Fall des optionalen Backlogs O1.
Die lokale Funktion `sub_005D7C50` des Originals (`Wochentag`) ist als pure
Service-Funktion `AHNHelpers.WochentagName(const ADatum: AnsiString):
AnsiString` in die Model-/Service-Schicht ueberfuehrt: sie bildet ein
deutsches Datum `Tag.Monat.Jahr` ueber `StrToDate`/`DayOfWeek` auf
`So`..`Sa` ab und liefert bei nicht lesbarem Datum `''`. Nur der
`var`-Parameter wurde in ein Funktionsergebnis ueberfuehrt (gleiches Muster
wie `DatumPruefMeldung`); die Originalabbildung selbst ist unveraendert.
Die sieben Wrapper `wt33`..`wt39` bleiben fuer bestehende Aufrufe erhalten.
Die Datums-Exits des Bearbeiten-Tabs liegen im Frame; Wochentagsabfrage,
Altersaktualisierung und ID-Uebernahme werden als Datenmodul-Methoden
injiziert. Die Datumsmeldung wird im Frame angezeigt. Die Datums-Exits der
anderen Tabs verbleiben vorerst im Host. Die Wochentagslabels werden durch Methoden der jeweiligen
Frames gesetzt und tragen nun semantische Namen (`lblWochentagGeburt`,
`lblWochentagKirchlich` usw.). So greift das Hauptfenster nicht mehr auf
Caption oder Sichtbarkeit frameeigener Controls zu. Kein Host-/View-Bezug im
Service. Der
Regressionstest `Tests/TestWochentag.pas` (acht Faelle, deutsches Datumsformat
in `SetUp`/`TearDown`) stand vor der Implementierung und scheiterte
zunaechst mit `E2003 WochentagName`. `tests.cmd`: **228 Unit-Tests +
28 Golden-Tests, 0 Fehler**; Build SUCCESS; StreamCheck 46/46; statische
Checks 0/0 (nur `UpDown1Click`).

**O1, Schritt 14 (2026-12-13):** Dritter Fall des optionalen Backlogs O1.
Die reine Formatierung `sub_005D39D8` (`zahl25`: `FloatToStr` des Rohwerts,
links mit Leerzeichen auf 25 Zeichen auffuellen, `RightStr` schneidet
laengere Strings von links ab) ist als `AHNHelpers.Zahl25(wert: Extended):
string` in die Service-Schicht ueberfuehrt. Der Ausdruck ist 1:1 erhalten,
einschliesslich der bewussten Abhaengigkeit vom globalen Dezimaltrenner.
Anders als bei den beiden vorigen Faellen bleibt der lokale Wrapper `zahl25`
erhalten — genau wie die Nachbarn `zahl6` und `datumNormalisieren` —, damit
die drei historischen Ruferstellen in der Kek-Ausgabe unberuehrt bleiben.
Kein Host-/View-Bezug im Service, keine Fachregel im Code-Behind. Der
Regressionstest `Tests/TestZahl25.pas` (fuenf Faelle, `DecimalSeparator` in
`SetUp`/`TearDown` auf `','` gesetzt) stand vor der Implementierung und
scheiterte zunaechst mit `E2003 Zahl25`. `tests.cmd`: **233 Unit-Tests +
28 Golden-Tests, 0 Fehler**; Build SUCCESS; StreamCheck 46/46; statische
Checks 0/0 (nur `UpDown1Click`).

**W3 + Fehlerkorrektur, Ehe-Tab (2026-12-13; Exit-Vertrag vereinfacht):** Der 4. Tab `Ehen u.a.`
ist als `TEheFrame` (`Forms/Ehe.dfm`, `Units/AHNEhe.pas`, 37 Controls
plus lokale DataSource)
ausgelagert. Titel und Zeilen laufen ueber die Host-/VM-Kette: der Host meldet Titel-Rohdaten
und die Verbindungszeilen auf eigenen Listen, das ViewModel baut den Satz
`Verbindung(en) von : <Name> <Vorname>` und die Zielzeilen, der View setzt
`Label67` und das Partner-Gitter selbst; Grid-Klick geht ueber `IEheAktionen`.
Die drei Datums-Exits fuer Heirat, Standesamt und Trennung aktualisieren
Wochentag und Datumspruefung jetzt im Frame; nur die Datenabfrage ist
injiziert.
`AHNEheVerdrahtung.pas` verbindet weiterhin Host, VM und View fuer Titel und
Partnerzeilen. Die uebrigen Feld-Exits gehen direkt und senderlos ueber
`IEheAktionen.EheFeldVerlassen`; die Ort-/Quellenfelder tragen ihren fachlichen
Typ statt den bisherigen VCL-Sender weiter. Das ViewModel leitet keine Exit-
Aktionen mehr weiter. Der Frame besitzt weiter sein VM und bestellt dessen
View-Aktionen vor der Deaktivierung ab; das Interface wird durch die VCL-
Lebensdauer des Hosts nicht referenzgezaehlt.

Gleichzeitig ist der beobachtete Fehler behoben: Das Original `ehenanz`
(005D6604) kopiert am Ende (005D6C68..005D6D6D) `StringGrid1` Spalten 1..5
in `StringGrid3` Spalten 0..4; dieser Block fehlte in der Rekonstruktion,
weshalb Partner, Orte und Quellen leer blieben. Die Regel liegt jetzt als
reine Klassenmethode `TEheViewModel.Zeilen` im Service, der Host sammelt
die Rohzeilen, und der View schreibt die Zielzellen. Keine Produktivdaten,
kein visueller E1-Vergleich. Urspruenglicher Lauf: **249 Unit-Tests + 33
Golden-Tests**; nach dem Exit-Folgeumbau **235 Unit-Tests + 37 Golden-Tests**;
Build SUCCESS; StreamCheck 47/47; `checkimpl.py` 0, bekannter `UpDown1Click`-
Befund unveraendert.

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

### Architekturpilot: Ehe-Frame mit lokaler DataSource und Interface

- `Forms/Ehe.dfm` bindet alle elf `TDBEdit` und die `TDBComboBox` an die
  frameeigene `dscEhe`. `DataField` steht nur noch im DFM. Der Host ruft
  `BindeDaten(DataModule2.Table5)` einmal auf; der Frame besitzt die DataSource,
  nicht das Dataset. `Table5` (`MRG.DB`) behält den Master-Bezug zur Person.
  Kein zweiter Cursor, kein ClientDataSet und keine neue Speicherlogik.
- `grdPartner` (zuvor `StringGrid3` im Frame) meldet nur die Partnernummer
  an `IEheAktionen.VerbindungAuswaehlen`, ohne Sender, Controls oder VM im
  Aufruf. Eine leere Zeile löst nichts aus. `TForm1` implementiert das Interface
  über die vorhandene BDE-Suche. Der VCL-eigene Frame hält die nicht
  referenzgezählte Host-Schnittstelle nur während seiner eigenen Lebensdauer.
  Host-Alias `StringGrid3` und Originaleinstieg `StringGrid3Click` (`005E9118`)
  bleiben für Altcode erhalten.
- Titel und Partnerzeilen werden weiterhin im ViewModel aufbereitet. Die sechs
  Feld-Exits und ihre Legacy-Handler bleiben unverändert verdrahtet. Das ist
  bewusst ein Pilot, kein Umbau aller Frames. Interfaces sollen fachliche
  Aufrufe ausdrücken, keine Ereignislisten oder VCL-Typen spiegeln.
- Abnahme und Reproduktion: [Referenz-Testmatrix](Referenz-Testmatrix.md#architekturpilot-ehe).

### Folgeumbau: Text-Frame ohne Ereigniskette

- `TextFrame` besitzt `dscKommentar`. `dbmKommentar` ist im DFM an diese
  Quelle und an `Kommentar` gebunden. Der Host übergibt `Table1` einmal an
  `BindeDaten`; der Frame besitzt weder die Tabelle noch eine Kopie davon.
- `dbmKommentarExit` ruft `ITextAktionen.KommentarVerlassen` ohne VCL-Sender
  auf; `TForm1` behält den bisherigen `speich1`-Pfad. Der Legacy-Alias
  `Form1.DBMemo1` bleibt für Berichte und Export, der Einstieg `DBMemo1Exit`
  (`006180D0`) bleibt für die Rückverfolgbarkeit erhalten.
- `TabSheet6Enter` übergibt die sechs Werte an `TextFrame.ZeigeTitel`.
  Der Frame setzt `lblTextTitel` über die reine Titelfunktion in
  `ViewModels/AHNTextVM.pas`. Der Text-Tab hat keine Abonnentenlisten,
  kein ViewModel-Objekt und keine separate Verdrahtungs-Unit mehr.
- Nachweis: [Text-Frame](Referenz-Testmatrix.md#folgeumbau-text-frame).

### Folgeumbau: Adress-Frame

- Alle sieben `TDBEdit` binden im DFM an die lokale `dscAdresse`. Der Host
  übergibt einmal `DataModule2.Table1`; es gibt keinen zusätzlichen Cursor.
  `panAdresse`, `lblAdresseTitel`, `dbeTelefon`, `cmbAdressort` und die
  übrigen Komponenten tragen fachliche Namen. Captions und Tab-Reihenfolge
  bleiben erhalten.
- Der Frame berechnet den Titel synchron mit `ViewModels/AHNAdresseVM.pas`.
  `cmbAdressortExit` ruft `IAdresseAktionen.AdressortVerlassen` ohne Sender
  auf. Erst der Host setzt für den unveränderten Mehrfeld-Handler
  `ComboBox4Exit` den Legacy-Sender `ComboBox26` ein. `DBEdit1` bleibt
  ebenfalls als Alias am originalen Offset. Keine Signal- oder
  Verdrahtungs-Unit mehr für diesen Tab.
- Nachweis: [Adress-Frame](Referenz-Testmatrix.md#folgeumbau-adress-frame).

### Bearbeiten und Details als eigene Frames

Die letzten beiden direkt im Hauptformular aufgebauten Tabs sind ausgelagert:
`TabSheet2` hostet `TBearbeitenFrame` (`Units/AHNBearbeiten.pas`,
`Forms/Bearbeiten.dfm`), `TabSheet3` hostet `TDetailsFrame`
(`Units/AHNDetails.pas`, `Forms/Details.dfm`). Damit haben alle neun Tabs
einen eigenen Frame. Positionen, Tabreihenfolge und Feldnamen der 156
verschobenen Controls bleiben erhalten.

Jeder Frame besitzt eine lokale `TDataSource`, die auf das bestehende
`DataModule2.Table1` zeigt. So teilen die Controls nicht länger dasselbe
`TDataSource`-Objekt und es wird kein BDE-Dataset dupliziert. Die temporäre
Adoptiveltern-Abfrage bleibt davon getrennt. Der Host behält derzeit noch
Tabwechsel, Popupmenüs und die vorhandene Bearbeitungs- und Speicherlogik.
`VerdrahtePersonenFrames` bindet die bestehenden VCL-Handler direkt, ohne
neue Ereigniskette. Für Legacy-Aufrufer benötigte Control-Felder (z. B.
`Image1` für die Galerie) zeigen auf die Controls der Frames. Die Inline-Auswahl
und `Form3` sind davon nicht betroffen.

Das Host-Gate prüft zusätzlich die Tab-Ereignisse, Originalmaße 792×500,
Tab-Order, Popupmenüs, beide unabhängigen lokalen DataSources und die
`DBEdit69.OnChange`-Rücksetzung; StreamCheck streamt die beiden
Frame-Ressourcen separat. Ein eigenes ViewModel ist Folgearbeit; die Legacy-Control-Aliase sind im
W3o-Rest entfernt. Die erkannte Ansichtsaufteilung ist
Normalansicht mit Bild, Sprung-/Ergebnisliste und Adoptiveltern-Auswahl
(`Query1`/`DBGrid3`); die Query-DataSource ist nicht die Personen-DataSource.

Auch `TDetailsFrame` ist nicht statisch: mindestens `Normal` und
`PersonNeuEntwurf` sind belegt. Fachliche Vorgabe für den neuen Ablauf:
Jede neue Person wird zuerst als flüchtiger Entwurf mit expliziter Beziehung
zur aktuellen Person erfasst: Vater, Mutter, Partner (m/w), Kind, Bruder oder
Schwester. Der Entwurf soll in einem separaten In-Memory-DataSet (z. B.
`TClientDataSet`) liegen. Eine zweite `TTable` auf `AWD.DB` wäre keine
isolierte Eingabe. Der Frame besitzt dafür jetzt ein flüchtiges
`TPersonenEntwurfViewModel` und `dscPersonenEntwurf`; die Detail-DB-Controls
wechseln bei Entwurf auf dieses Dataset und bei Verwerfen zurück auf
`dscDetailsPerson`. **Abbrechen** verwirft den Entwurf ohne BDE-Schreibzugriff;
**Bestätigen** validiert und überträgt Person und Beziehung auf die bereits
vorhandenen BDE-Datasets. `TabSheet3Exit` darf dafür nicht länger implizit
Person/Beziehungen speichern.

Der erste vertikale Schritt ist absichtlich auf Entwurf, Datenbindung,
Abbruch und Erzeugen eines validierten `TNeuePersonAuftrag` beschränkt. Es
gibt noch keinen BDE-Commit und die alten `neu1`-/Eltern-/Partner-/Kind-
Menüpfade erzeugen diesen Entwurf noch nicht. Der Auftrag kann jetzt einen
reinen `TPersonenAenderungen`-Plan für Elternverweise oder wechselseitige
Partnerverbindungen erzeugen; auch dieser Plan führt keine BDE-Schreibzugriffe
aus. Dabei ist `Table31` ausdrücklich der separate Adoptionseintrag (`Av`/
`Am`): Die angefragten Beziehungen Vater/Mutter schreiben den biologischen
Verweis in `Table1.Vater`/`Table1.Mutter`, nicht in `Table31`. Adoption bleibt
ein eigener, noch nicht implementierter Beziehungstyp. Das verhindert, dass
eine teilweise Umleitung den bisherigen Speicherpfad stillschweigend verändert.

Die Beziehungskontexte sind nicht nur Sichtbarkeitsmodi: Vater/Mutter setzt
einen Elternverweis der aktuellen Person; Kind setzt einen Elternverweis am
neuen Datensatz; Partner verwendet die erwarteten wechselseitigen `Table5`-
Verweise; Bruder/Schwester übernimmt die bekannten Elternverweise. Die
Zuordnung und Eingabe von Geschlecht sowie Pflichtfeldern muss vor dem ersten
persistenten Schreibschritt geklärt werden. Bestehende Einstiegspfade
`neu1Click`, `Verbindungeinfgen1Click`, `Vatereinfgen1Click`,
`Muttereinfgen1Click` und `Kindereinfgen1Click` liefern die aktuellen
Verhaltensbelege; `TabSheet3Enter` und `TabSheet3Exit` belegen die
Synchronisierung und den derzeit impliziten Speicherpfad.

Abnahmekern für die spätere Implementierung: Abbruch hinterlässt weder einen
Personensatz noch einen Beziehungseintrag; Bestätigung erzeugt die korrekte
Person und genau die fachlich nötigen Beziehungen. Die BDE-Tabellen bleiben
die einzige persistente Datenhaltung.
Kein visueller Originalvergleich.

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

## Delphi fpPDF export: text and vector graphics (2026-12-15)

- **Decision and source:** The Delphi 9-compatible fpPDF port remains the PDF backend; SynPDF and a custom minimal writer are not used. Its source and redistribution terms are documented in `Compat\fpPDF\LIZENZ-HINWEIS.txt`. Font embedding/subsetting and the font-cache paths remain stubs.
- **Rendering pipeline:** `Compat\WPPDF\WPPDFR2.pas` records each page into an Enhanced Metafile instead of rasterizing the entire page. `Compat\WPPDF\WPPDFVectorRenderer.pas` translates supported EMF records into PDF text and vector drawing operations. Text remains PDF text; lines, rectangles, rounded rectangles and ellipses remain vector graphics. `StretchBlt` and `StretchDIBits` records are extracted as individual JPEG images and embedded separately. The renderer rejects transformed source bitmaps it cannot represent, rather than silently treating them as correctly placed images.
- **Scope:** This change covers the `TWPPDFPrinter` graphics export used by `TForm13`. It does not claim that every EMF record, font, clipping mode, or raster operation is supported. Text is restricted to the renderer's WinAnsi-compatible path; font embedding is not provided. The separate `TForm16` preview PDF placeholder is not implemented by this change.
- **Tests:** `Tests\TestFpPdf.pas` verifies PDF output with text, a line, rectangle, ellipse, multiple pages and separately embedded image data. The initial `tests.cmd` run passed **293 DUnit tests and 49 golden tests**; `build.cmd` succeeded.
- **Visual verification:** The earlier visual audit applied to the previous renderer and does not validate this Enhanced-Metafile pipeline. Re-render and inspect representative output before making visual-fidelity claims. No byte-for-byte or visual parity with the licensed WPPDF original is claimed; its DLL is unavailable.
- **Existing fpPDF license notice:** `Compat\fpPDF\LIZENZ-HINWEIS.txt` records the FPC 3.2.2 `fcl-pdf` source and LGPL terms. Keep that notice and the ported source together when distributing the application.

### Import/Export: ersetzter GEDCOM-Import

Die im Projekt nicht aufgerufenen historischen GEDCOM-Importablaeufe
`gedein_5_legacy`, `gedein`, `gedein_neu` und `gedein2` wurden entfernt.
Der angebotene Einstieg `gedein_5` verwendet weiterhin den zweistufigen
GEDCOM-Import. Die ausschliesslich von den entfernten Importen verwendeten
Formularmethoden, Ehe- und Datums-Hilfsketten sind ebenfalls entfernt;
weiterhin genutzte Formatierungshelfer bleiben erhalten.
Die nicht aufgerufene zweite OFB-Implementierung `ofb3` und weitere
ungenutzte Hilfsmethoden sind entfernt; das angebotene OFB nutzt `ofb2`.
Die Oberflaechentexte des zweistufigen GEDCOM-Imports und der GEDCOM-
Dateifilter liegen in `AHNImportExportUIStrings`; die DFM-Texte bleiben
eine separate Ressource. Texte und Dialogreihenfolge bleiben unveraendert.
Der OFB-Ueberschriftendialog verwendet ebenfalls UI-Konstanten; die Texte
fuer unbekannte Eltern im OFB-Bericht und ihre Suchmarker liegen getrennt
in `AHNImportExportFormatStrings`.
Die Nummern- und Namenssuche des Import-/Export-Auswahldialogs nutzt die
vorhandenen Suchoperationen des Datenmoduls statt direkter Tabellenzugriffe.
Die Aufbereitung der Namensbestandteile erfolgt im bestehenden Auswahl-VM.
`AHNGedcomImportAblauf` besitzt Dokument und Modell und koordiniert das
Einlesen und den BDE-Import; der Dialog behaelt die Entscheidung bei
Zeichenverlust und die Anzeige des Protokolls.
Die bisher lokale OFB-Datumsnormalisierung liegt als reine Hilfsroutine in
`AHNHelpers`; ihre vom Unit1-Format abweichenden Regeln bleiben erhalten.
`AHNOFBVorschauDaten` sammelt die Druckzeilen und stellt das Lesezeichen
wieder her; Vorschaufenster und Darstellungsoptionen bleiben in der UI.
OFB-Ortsabkuerzungen werden im Datenmodul gelesen und in `AHNOFBOrte`
formatiert; der verwendete Tabellenindex steht getrennt von UI-Texten in
`AHNImportExportFormatStrings`.
Beim Adressenexport liest das Datenmodul die Adresse lebender Personen;
`AHNAdressenExport` formatiert die tabgetrennten Zeilen. Dialog und
Fortschritt bleiben im Formular.
Der optionale Jahresfilter und der Personenindex fuer den Adressenexport
werden ebenfalls im Datenmodul vorbereitet.
Den Personenlauf und den Fortschrittscallback steuert das Datenmodul;
`TAdressenExportSchreiber` schreibt Kopf und Zeilen in die vom Formular
geoeffnete Datei und zaehlt erfolgreich geschriebene Adressen.
Namens- und Ortsregister werden im Datenmodul aufgebaut und fuer die
Vorschau ausgelesen. `AHNRegisterModell` entscheidet ueber das Gruppieren
und die unterschiedliche Behandlung leerer Namenszusaetze und von `NN`.
Das Formular steuert weiterhin die Vorschau.
OFB-Grossschreibung und GEDCOM-Datumsformatierung verwenden direkt die
vorhandenen Formathelfer statt formularlokaler Weiterleitungen.
Auch die sechsstelligen OFB-/GEDCOM-Referenzen nutzen zentrale, separat
getestete Formathelfer fuer Nullen bzw. rechtsbuendige Leerzeichen.
Der OFB-Lebenslinienverweis wird im Datenmodul ueber den bisherigen
Personenindex nachgeschlagen; dessen vorheriger Index wird wieder gesetzt.
Die Bildung von OFB-Namensregistereintraegen liegt in `AHNOFBRegister`;
die Kombination von Vornamen- und Jahresoption bleibt unveraendert.
`AHNOFBLebenslinien` verarbeitet Lebenslinien mit expliziten Optionen,
Listen und Daten-Callbacks; das Datenmodul liefert Personensnapshots und
Verweise.
`AHNOFBLebenslinienVM` uebertraegt vorerst die vorhandenen globalen Optionen
und bindet die Daten-Callbacks; das Formular ruft den Ablauf direkt auf.
Der Vorfahren-Familienaufbau fuer den GEDCOM-Export durchlaeuft Personen,
Ehen und Kinder im Datenmodul; Auswahl und Ergebnislisten werden explizit
uebergeben. `AHNGedcomFamilienModell` enthaelt die historischen Regeln fuer
Auswahl und Paar-Dubletten, waehrend Reihenfolge, Indexwechsel und
Rueckpositionierung unveraendert bleiben. BDE-Tests charakterisieren
alleinerziehende Eltern und nicht ausgewaehlte Kinder; Paarbeziehungen sind
durch Modelltests abgedeckt.
Auch die Ergaenzung fehlender Elternbeziehungen beim Export wird im
Datenmodul ausgefuehrt; der Fortschritt bleibt im Formular. Vorhandene
Hinverbindungen werden unveraendert nicht nachtraeglich gespiegelt.
Der optionale GEDCOM-Jahresfilter wird fuer beide Personentabellen im
Datenmodul gesetzt; die gelbe Kennzeichnung bleibt in der Oberflaeche.
Kopf- und Absenderausgabe beider GEDCOM-Exportvarianten liegen im gemeinsamen
`AHNGedcomExportSchreiber`. Das Formular liest die Eingabefelder;
Format-Tags und die getrennten ANSI-/UTF-8-Ausgaben bleiben unveraendert.
Personenstammdaten liest das Datenmodul als `TGedcomExportPerson`;
`AHNGedcomExportModell` und der Schreiber bereiten Namen und Personenfelder
fuer beide Exportvarianten auf. Unterschiedliche historische Rufzeichen-
Positionen und nicht nach UTF-8 konvertierte Felder bleiben erhalten.
Der Schreiber uebernimmt auch Schreibweisen- und Lebendstatus-Notizen;
die unterschiedlichen historischen Regeln fuer Notizmarker bleiben bestehen.
Kommentarzeilen liest das Datenmodul weiterhin in das bisher verwendete
Memo; der Schreiber gibt sie aus. Auch die unterschiedlichen Notizmarker
und der historische Zeilenzaehler des Gesamtexports bleiben erhalten.
Quellenbemerkungen schreibt ebenfalls der GEDCOM-Schreiber: Die bisherige
245-Zeichen-Aufteilung mit gerundeter Fortsetzungszahl bleibt bytegleich;
im Vorfahrenexport bleibt auch die Wiederverwendung des Zaehler-Slots erhalten.
Das Datenmodul liefert die Quellenfelder als Snapshot; der Schreiber formatiert
den Quellenblock. Satznummer und Quellen-ID sowie die historisch abweichende
Leerzeichenbehandlung im Zeitraum bleiben je Exportvariante getrennt.
Auch Ortsfelder werden als Snapshot an den GEDCOM-Schreiber uebergeben;
die unterschiedlichen MAP-/GOV-Zeilen und nicht konvertierten Felder bleiben
erhalten. Die bisherige, nicht implementierte Ortspositionierung innerhalb
der Referenzliste wird dabei bewusst nicht veraendert.
Der Wohnsitzblock verwendet denselben Personensnapshot; unterschiedliche
Leerzeichen und die abweichende Behandlung einzelner Kontaktfelder ohne
Wohnort oder erste Adresszeile bleiben je Exportvariante bestehen.
Partner- und Kinderverweise des Vorfahrenexports formatiert der Schreiber
aus den vorhandenen Paar- und Kinderlisten; deren Reihenfolge und Mehrfach-
eintraege werden beibehalten.
Die Familienkoepfe werden ebenfalls dort geschrieben; der Gesamtexport
uebernimmt die Paarfelder aus einem Datenmodul-Snapshot, waehrend der
Vorfahrenexport seine kodierten Paarlisten weiter unveraendert verwendet.
Die Paarindizes fuer Partner- und Elternverweise des Gesamtexports durchlaeuft
das Datenmodul; ein Schreiber-Callback gibt jeden Treffer unmittelbar aus.
Reihenfolge und doppelte FAMC-Zeilen bei zwei bekannten Eltern bleiben erhalten.
Geburts-, Tauf-, Sterbe- und Bestattungskopf lesen ihre Datums- und Ortsfelder
ueber das Datenmodul; der Schreiber entscheidet ueber Kopf und Datumszeile.
Die darauf folgenden, variantenabhaengigen Orts- und Quellenabfragen bleiben
in ihrer bisherigen Reihenfolge.
Ortsangaben der vier Personenereignisse koordiniert ein Exportdienst:
Die zwei historischen Suchvorgaenge bleiben erhalten, ebenso Ausgabe und
Deduplizierung der Ortsverweise. Derselbe Dienst verarbeitet im
Vorfahrenexport auch die Orte der drei Familienereignisse; Zeugen und
Quellen bleiben wie bisher an ihre jeweiligen Bedingungen gebunden.
Im Gesamtexport werden bei den Heiratsorten Ortszeile und Verweis nur bei
erfolgreicher Suche geschrieben; beim Scheidungsort erfolgt die Ortsausgabe
wie zuvor auch nach erfolgloser Suche. Beide Suchvarianten liegen im Dienst.
Personenquellen liest der Personensnapshot; Suche und Referenzausgabe sind
zwischen Datenmodul und GEDCOM-Dienst aufgeteilt. Die Vorfahrenvariante
sammelt Satznummern weiterhin auch mehrfach und sucht Ereignisquellen auch
mit leerem Titel; im Gesamtexport bleibt die jeweilige Leerpruefung erhalten.
Auch die Quellen der drei Familienereignisse werden aus Ehe- bzw. Paar-Snapshot
und dem gemeinsamen Suchdienst ausgegeben; die bisherigen unterschiedlichen
Leerpruefungen und Ortsabhaengigkeiten bleiben bestehen.
Die Positionierung auf die zum Vorfahrenpaar gehoerende Ehe erfolgt im
Datenmodul; der historische Sonderfall einer einzelnen Ehe sowie die
mitverwendete Anzahl und die Tabellenpositionen bleiben unveraendert.
Familienereignisse des Vorfahrenexports liest ein Ehe-Snapshot; ein
GEDCOM-Dienst koordiniert Status, Ereigniskoepfe, Orte, Zeugen, Quellen
und den Hinweis auf nicht verheiratete Partner. Insbesondere bleiben Zeugen
und Heiratsquellen an einen Ortswert gebunden, die Scheidungsquelle nicht.
Auch die Paarereignisse des Gesamtexports werden aus einem Daten-Snapshot im
GEDCOM-Dienst ausgegeben; dessen abweichende Orts- und Quellenbedingungen
sowie die besondere Behandlung des Datumsplatzhalters bleiben erhalten.
Fuer das OFB liegen Filterlisten und Trefferregeln im Filtermodell. Das
Datenmodul bewertet die aktuelle Person und durchlaeuft bei Bedarf ihre Ehen;
die historische Ueberschreibung des Ortstreffers bei mehreren Ehen bleibt
ebenso erhalten wie die vorrangige Hofnamenfilterung.
Das Anlegen der OFB-Arbeitszeilen liegt im Datenmodul; das Arbeitsmodell
berechnet die Sortierschluessel einschliesslich Taufdatum-Rueckfall und
des abweichenden Vornamensschluessels fuer Frauen ohne Ehe.
Auch die erste Ehe-Sortierung und die Kennung aus dem sichtbaren Kommentar
werden im Arbeitsmodell bestimmt; die unterschiedlichen Rueckfaelle fuer
Maenner und Frauen sowie das bedingte Leeren der Kennung bleiben bestehen.
Die geschlechtsspezifischen Durchlaeufe zum Aufbau der OFB-Arbeitstabelle
liegen im Datenmodul und verwenden explizite Filter- und Sortieroptionen.
Das Datenmodul markiert, nummeriert und bereinigt anschliessend die
OFB-Arbeitssaetze und uebertraegt ihre Elternverweise; der bisherige
Index- und Bookmark-Ablauf bleibt dabei erhalten.
Die Namensregistereintraege fuer Erwachsene und Kinder entstehen im
OFB-Registermodell; ihre unterschiedlichen historischen Pruefungen des
Geburtsjahres bleiben erhalten.
Das OFB-Ortsverzeichnis wird durch das Datenmodul aus den verwendeten
Ortsverweisen aufgebaut; die Zeilenformatierung liegt im Ortsmodell.
Taufpaten und Todesursache liest das Datenmodul im Personensnapshot; der
GEDCOM-Schreiber gibt nichtleere Werte mit der gewaehlten Kodierung aus.
Die bisher unterschiedliche Einbettung der Todesursache bleibt erhalten:
Beim Gesamtexport steht sie nur innerhalb eines Sterbeereignisses, beim
Vorfahrenexport auch ohne dessen Kopf.
Die Auswahlkette der Vorfahren fuer diesen Export liest das Datenmodul
in der jeweils aktiven Indexreihenfolge.
Auch die Paar-Arbeitstabelle des allgemeinen GEDCOM-Exports wird im
Datenmodul aufgebaut; Adoptionsverweise werden explizit zurueckgegeben und
die Fortschrittsanzeige per Callback aktualisiert. Ein BDE-Test auf einer
separaten Fixture-Kopie deckt Ehen, Alleinerziehende und Adoptionen ab.
Der OSB-Kopierablauf verarbeitet Personen und bis zu vier Ehen in
`AHNOSBKopie`; die Fortschrittsanzeige wird per Callback vom Formular
aktualisiert. Quelldatei und abschliessende Anzeige bleiben unveraendert.
Auch die zwei Kopierphasen des AHNEN-DOS-Imports liegen im Kopierdienst;
Fortschritt und Kommentarmeldungen werden als Callbacks an die UI gegeben.
`AHNAhnenDOSDaten` erstellt die Paradox-Hilfstabelle unveraendert im
explizit uebergebenen Datenverzeichnis mit dem bestehenden Arbeitsindex.
`AHNAltImportDaten` oeffnet die OSB- und AHNEN-DOS-Quelldateien und setzt
deren Tabellenzeiger wie bisher; der OSB-Fortschritt nutzt die Nummer des
letzten Datensatzes.
Quellenindex, vorhandener Personenoffset und abschliessende Positionierung
der Personentabelle liegen bei beiden Altimporten im Datenmodul. Bei einer
leeren Personentabelle bleibt der bisherige Offset unveraendert.
Kommagetrennte GEDCOM-Vornamen werden durch `GedcomVornamenNormalisieren` in
`AHNHelpers` an Kommas getrennt, je Teil getrimmt und ohne leere Teile mit
Leerzeichen verbunden; Werte ohne Komma bleiben unveraendert. Der
GEDCOM-Modellimport nutzt dies fuer `GIVN` und den Rueckfall aus `NAME` vor
dem Schraegstrich. `GedcomExportVornamen` normalisiert den Exportwert nach
der bisherigen `!`-Behandlung, sodass deren historisches Verhalten erhalten
bleibt. Modell-, BDE-Import- und Helper-/Exporttests decken beide Richtungen
ab.

## Entkopplung von BDE-Tabellen und Datenquellen (2026-12-31)

`Daten\AHNDatenmodul.pas` ist die einzige Produktionsdatei mit BDE-Typen und
-units. Nach aussen exportiert das Datenmodul nur noch `TDataSet`-Accessoren
(z. B. `PersonenDataSet`, `Personen7DataSet`, `EhenDataSet`, `OrteDataSet`);
die internen `TTable`-/`TQuery`-/`TDataSource`-Felder bleiben ausschliesslich
fuer DFM-Streaming, Master-Detail-Verknuepfungen und die Datenmodul-Logik
erhalten.

Formulare, Frames und Datenhelfer arbeiten mit injizierten `TDataSet`s und
lokalen `TDataSource`-Komponenten. Die Hosts uebergeben die DataSets ueber
`BindeDaten`; Methoden mit direktem Aufrufpfad (z. B. aus Tests oder
Menue-Handlern) sichern die Bindung ueber `SicherstellenDaten` ab. Kein
Produktionscode ausserhalb des Datenmoduls greift mehr direkt auf
`DataModule2.tbl...`, `DataModule2.dsc...` oder `DataModule2.qry...` zu.
Sortieren und Suchen erfolgen ueber die Gateway-Methoden `Sortiere`,
`Suche`, `SucheMitSortierung`, `LeereTabelle` und `SetzeTabellenName`; weder
`IndexName` noch `FindKey` werden ausserhalb des Datenmoduls verwendet.

`Tests\TestArchitektur.pas` sichert dies dauerhaft ab:

- `TestNurDatenmodulKenntBde` (BDE-Typen/Units nur im Datenmodul)
- `TestKeineIndexZugriffeAusserhalbDatenmodul`
- `TestKeineNeuenDirektenTabellenzugriffe` (keine `.tbl`-Zugriffe mehr)
- `TestKeineDatenquellenDesDatenmodulsAusserhalb` (keine `DataModule2.dsc`,
  `.tbl` oder `.qry` in Produktions-`.pas` und `Forms/*.dfm`)

Der oeffentliche Methoden-Interface des Datenmoduls enthaelt keine
`TTable`-/`TQuery`-Parameter mehr; die drei ehemaligen Tabellenhelfer
(`ErstelleAhnenDOSHilfstabelleTabelle`, `OeffneOSBImportQuelleTabelle`,
`OeffneAhnenDOSImportQuelleTabelle`) nehmen `TDataSet` entgegen und casten
intern auf `TTable`. Die verbleibenden `published`-Felder des Datenmoduls
sind fuer das DFM-Streaming erforderlich und werden von Produktionscode nicht
mehr direkt referenziert.

## Nachfahrenlayout, Ereignisdaten und Familiennamen

Die vertikalen und horizontalen Nachfahrengrafiken verwenden jetzt die
konfigurierbaren zentrierten bzw. linksbuendigen Layouts mit Spaltenreduktion
0/1/2. Die Ereigniszeilen fuer Geburt, Taufe, Tod, Bestattung und Hochzeit
werden zentral aus Kennung, optionalem Modifier und Datum formatiert; fehlende
Datumswerte behalten den Legacy-Textpfad, damit bestehende Beziehungstexte
unveraendert bleiben. Eine visuelle Abnahme der Linien und Familiengruppen
steht noch aus.

Der Familienname ist ein virtueller, editierbarer Anteil des vorhandenen
`Namex`-Feldes. `verh.` und `marr.` trennen AKA- und Familiennamen; ohne
Geburtsnamen kann der Familienname geklammert gespeichert werden. Die
Editoren in Bearbeiten, Details und Ehe synchronisieren sich ueber dasselbe
Dataset. Ueberlaengen werden markiert und beim Speichern zugunsten des
Familiennamens gekuerzt. Im GEDCOM-Modell werden `NAME TYPE birth/maiden` und
`NAME TYPE married` getrennt ausgewertet; Exporte beider Projekte schreiben
Familiennamen als typisierte `NAME`-Varianten statt den internen Namex-Marker
als Freitext auszugeben. Es wird kein nichtstandardisiertes `FAM.NAME`
erfunden.

**Frische Windows-Pruefung dieses Arbeitsstands:** `Delphi_Ahnenwin\tests.cmd`
SUCCESS (674 DUnit-, 205 Golden- und 12 Wiederherstellungstests). `AhnWin52`
Produktbuild erfolgreich; die gesamte FPCUnit-Suite bestand mit 892 Tests,
0 Fehlern und 0 Fehlschlaegen. Die Musterdatei wurde nicht in einen
produktiven Mandanten importiert; der AhnWin52-GEDCOM-Import und die
Trauzeugen-/Paten-Auswahl, Spruenge und virtuellen Rueckverweise sind weiterhin
offen.
