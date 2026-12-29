# Zuordnung der Anwendungs-Units und Formulare

Diese Zuordnung ist die Grundlage für B2, die fachliche Benennung von Pascal- und DFM-Dateien. Die Rollen wurden aus Unit-Kopfkommentaren, Formular-Captions und Einsatzstellen abgeleitet. Eine Caption wie `Form4` ist kein Rollenname. **„Offen“** markiert eine Rolle, die aus den vorhandenen Belegen nicht sicher hervorgeht.

Die Original-Nummer, Original-Klasse und globale Instanz bleiben zunächst als Identitäten erhalten. Ein späterer Datei-/Unit-Rename ändert sie nur mit eigenem, vollständigem Verweis-Rollout. Insbesondere DFM-Objektnamen, Eventhandler, Datenquellen, Formular-Erzeugungsreihenfolge und Originaladressen sind nicht automatisch Rename-Ziele.

| Original | DFM-Datei | Klasse / globale Instanz | Rolle / Lebenszyklus | Fachlicher Dateiname (Vorschlag) |
|---|---|---|---|---|
| Unit1 | `Form1.dfm` → `Hauptfenster.dfm` | `TForm1` / `Form1` | Hauptfenster: Personenstamm, Familienbeziehungen und Navigation; Startformular | `AHNHauptfenster.pas` / `Hauptfenster.dfm` **(B2.5 umgesetzt 2026‑12‑04)** |
| Unit2 | `DataModule2.dfm` → `Datenmodul.dfm` | `TDataModule2` / `DataModule2` | Zentrales BDE-Datenmodul mit Tabellen, Feldern und Datenquellen; vor den Formularen erzeugt | `AHNDatenmodul.pas` / `Datenmodul.dfm` **(B2.5 umgesetzt 2026‑12‑04)** |
| Unit3 | `Form3.dfm` → `ImportExport.dfm` | `TForm3` / `Form3` | GEDCOM-Import/-Export und Ortsfamilienbuch-Verarbeitung; Startformular | `AHNImportExport.pas` / `ImportExport.dfm` **(B2.4 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit4 | `Form4.dfm` → `KindEinfuegen.dfm` | `TForm4` / `Form4` | Auswahl beim Einfügen eines Kindes/einer Verbindung; Caption `Form4` | `AHNKindEinfuegen.pas` / `KindEinfuegen.dfm` **(B2.2 umgesetzt 2026‑12‑03; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit5 | `Form5.dfm` → `old/Forms/Bericht5.dfm` | `TForm5` / `Form5` | Archivierte QuickReport-Ressource; konkrete fachliche Verwendung noch offen | `old/Units/AHNBericht5.pas` / `old/Forms/Bericht5.dfm` **(Platzhalter, Rolle offen; archiviert)** |
| Unit6 | `Form6.dfm` → `GregorianischerKalender.dfm` | `TForm6` / `Form6` | Gregorianischer Kalender; bei Bedarf geöffnet | `AHNGregorianischerKalender.pas` / `GregorianischerKalender.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit7 | `Form7.dfm` → `Revolutionskalender.dfm` | `TForm7` / `Form7` | Französischer Revolutionskalender; bei Bedarf geöffnet | `AHNRevolutionskalender.pas` / `Revolutionskalender.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit8 | `Form8.dfm` → `Splash.dfm` | `TForm8` / `Form8` | Splashscreen; vor der Hauptsequenz erzeugt | `AHNSplash.pas` / `Splash.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit9 | `Form9.dfm` → `Ueber.dfm` | `TForm9` / `Form9` | Laut Unit-Kopfkommentar About-/Startdialog; Startformular | `AHNUeber.pas` / `Ueber.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit10 | `Form10.dfm` → `BrowserOstern.dfm` | `TForm10` / `Form10` | Browser-/Osterfenster (Osterberechnung und HTML-Anzeige); Startformular | `AHNBrowserOstern.pas` / `BrowserOstern.dfm` **(B2.4 umgesetzt 2026‑12‑04; O3-Eventnamen 2026‑12‑08)** |
| Unit11 | `Form11.dfm` → `Familiengrafik.dfm` | `TForm11` / `Form11` | Familiengrafik; Laufzeit-Caption wird gesetzt | `AHNFamiliengrafik.pas` / `Familiengrafik.dfm` **(B2.4 umgesetzt 2026‑12‑04; O3-Eventnamen 2026‑12‑08)** |
| Unit12 | `Form12.dfm` → `Grafikoptionen.dfm` | `TForm12` / `Form12` | Optionen für Ahnen-/Nachfahrengrafik; kein DFM-Caption-Eintrag | `AHNGrafikoptionen.pas` / `Grafikoptionen.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit13 | `Form13.dfm` → `Verwandtschaftsgrafik.dfm` | `TForm13` / `Form13` | Verwandtschafts-/Ahnen-/Nachfahrengrafik; Startformular | `AHNVerwandtschaftsgrafik.pas` / `Verwandtschaftsgrafik.dfm` **(B2.4 umgesetzt 2026‑12‑04; O3-Eventnamen 2026‑12‑08)** |
| Unit14 | `Form14.dfm` → `Ortsliste.dfm` | `TForm14` / `Form14` | Ortsliste/-auswahl | `AHNOrtsliste.pas` / `Ortsliste.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit15 | `Form15.dfm` → `old/Forms/ZentralerBericht.dfm` | `TForm15` / `Form15` | Archivierte QuickReport-Berichtsvorlage; keine aktiven Tests verwenden sie | `old/Units/AHNZentralerBericht.pas` / `old/Forms/ZentralerBericht.dfm` **(archiviert)** |
| Unit16 | `Form16.dfm` → `Druckvorschau.dfm` | `TForm16` / `Form16` | Berichtsvorschau und Export-/Druckbedienung | `AHNDruckvorschau.pas` / `Druckvorschau.dfm` **(B2.4 umgesetzt 2026‑12‑04)** |
| Unit17 | `Form17.dfm` → `FamilienblattParameter.dfm` | `TForm17` / `Form17` | Familienblatt-Optionen und Berichtsvorbereitung | `AHNFamilienblattParameter.pas` / `FamilienblattParameter.dfm` **(B2.4 umgesetzt 2026‑12‑04)** |
| Unit18 | `Form18.dfm` → `GlobaleSuche.dfm` | `TForm18` / `Form18` | Globale Suche und Ergebnisübergabe; bei Bedarf geöffnet | `AHNGlobaleSuche.pas` / `GlobaleSuche.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit19 | `Form19.dfm` → `ListenParameter.dfm` | `TForm19` / `Form19` | Parameter für Nachfahren-/Ahnenlisten; Startformular und zusätzlich dynamisch erzeugte Instanzen | `AHNListenParameter.pas` / `ListenParameter.dfm` **(B2.4 umgesetzt 2026‑12‑04; O3-Eventnamen 2026‑12‑08)** |
| Unit20 | `Form20.dfm` → `FokoErstellen.dfm` | `TForm20` / `Form20` | FOKO-Datei erstellen | `AHNFokoErstellen.pas` / `FokoErstellen.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit21 | `Form21.dfm` → `FokoBearbeiten.dfm` | `TForm21` / `Form21` | FOKO-Datei bearbeiten | `AHNFokoBearbeiten.pas` / `FokoBearbeiten.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit22 | `OKBottomDlg.dfm` → `TinyTafelParameter.dfm` | `TOKBottomDlg` / `Form22` | Tiny-Tafel-Parameter; technische Namensabweichung von Unitnummer | `AHNTinyTafelParameter.pas` / `TinyTafelParameter.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit23 | `Form23.dfm` → `old/Forms/FokoBericht.dfm` | `TForm23` / `Form23` | Archivierte QuickReport-Ressource für FOKO-Druck | `old/Units/AHNFokoBericht.pas` / `old/Forms/FokoBericht.dfm` **(archiviert)** |
| Unit24 | `Form24.dfm` → `OFBParameter.dfm` | `TForm24` / `Form24` | Ortsfamilienbuch-Auswahl/Parameter | `AHNOFBParameter.pas` / `OFBParameter.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit25 | `Form25.dfm` → `old/Forms/Bericht25.dfm` | `TForm25` / `Form25` | Archivierte QuickReport-Vorlage mit zwei Spalten; konkrete Verwendung offen | `old/Units/AHNBericht25.pas` / `old/Forms/Bericht25.dfm` **(Platzhalter, Rolle offen; archiviert)** |
| Unit26 | `Form26.dfm` → `GedcomSchreiben.dfm` | `TForm26` / `Form26` | GEDCOM-Ausgabe auswählen/steuern | `AHNGedcomSchreiben.pas` / `GedcomSchreiben.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit27 | `OKBottomDlg1.dfm` → `GedcomParameter.dfm` | `TOKBottomDlg1` / `Form27` | GEDCOM-Datei-Parameter; technische Namensabweichung von Unitnummer | `AHNGedcomParameter.pas` / `GedcomParameter.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit28 | `Form28.dfm` → `Namensliste.dfm` | `TForm28` / `Form28` | Namensliste/-auswahl | `AHNNamensliste.pas` / `Namensliste.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit29 | `Form29.dfm` → `Quellenliste.dfm` | `TForm29` / `Form29` | Quellenliste/-auswahl | `AHNQuellenliste.pas` / `Quellenliste.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit30 | `Form30.dfm` → `QuelleBearbeiten.dfm` | `TForm30` / `Form30` | Quellen-Datensatz bearbeiten | `AHNQuelleBearbeiten.pas` / `QuelleBearbeiten.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit31 | `Form31.dfm` → `FokoFeldauswahl.dfm` | `TForm31` / `Form31` | Laut Unit-Kopfkommentar Auswahl der FOKO-Listenfelder | `AHNFokoFeldauswahl.pas` / `FokoFeldauswahl.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit32 | `Form32.dfm` → `FamilienblattBilder.dfm` | `TForm32` / `Form32` | Bilder für Familienblatt auswählen/anzeigen | `AHNFamilienblattBilder.pas` / `FamilienblattBilder.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit33 | `Form33.dfm` → `OrtBearbeiten.dfm` | `TForm33` / `Form33` | Orts-Datensatz bearbeiten | `AHNOrtBearbeiten.pas` / `OrtBearbeiten.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit34 | `Form34.dfm` → `NamenUmbenennen.dfm` | `TForm34` / `Form34` | Namen in Listen und Personendaten umbenennen | `AHNNamenUmbenennen.pas` / `NamenUmbenennen.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit35 | `Form35.dfm` → `FokoVergleichParameter.dfm` | `TForm35` / `Form35` | FOKO-Vergleichskriterien | `AHNFokoVergleichParameter.pas` / `FokoVergleichParameter.dfm` **(B2.3 umgesetzt 2026‑12‑04)** |
| Unit36 | `Form36.dfm` → `Berufsliste.dfm` | `TForm36` / `Form36` | Berufsliste/-auswahl | `AHNBerufsliste.pas` / `Berufsliste.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit37 | `Form37.dfm` → `BerufUmbenennen.dfm` | `TForm37` / `Form37` | Beruf in Liste und Personendaten umbenennen | `AHNBerufUmbenennen.pas` / `BerufUmbenennen.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit38 | `Form38.dfm` → `FokoAbkuerzungen.dfm` | `TForm38` / `Form38` | FOKO-Abkürzungen anzeigen | `AHNFokoAbkuerzungen.pas` / `FokoAbkuerzungen.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit39 | `Form39.dfm` → `Hofnamenliste.dfm` | `TForm39` / `Form39` | Hofnamenliste/-auswahl | `AHNHofnamenliste.pas` / `Hofnamenliste.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |
| Unit40 | `Form40.dfm` → `HofnamenUmbenennen.dfm` | `TForm40` / `Form40` | Hofnamen in Liste und Personendaten umbenennen | `AHNHofnamenUmbenennen.pas` / `HofnamenUmbenennen.dfm` **(B2.3 umgesetzt 2026‑12‑04; O3-Komponentennamen 2026‑12‑08; O3-Eventnamen 2026‑12‑08)** |

Die Vorschläge für Unit5 und Unit25 sind nur unterscheidbare Platzhalter, **keine bestätigten fachlichen Namen**. Vor einem tatsächlichen Rename sind alle Vorschläge gegen Quelltext, Aufrufstellen und Berichtskonfiguration zu prüfen. Namen ohne ASCII-Umlaute halten die Delphi-9-Quellen bei vorhandener UTF-8-/ANSI-Einschränkung leichter handhabbar.

## Gekoppelte ViewModels

| View-Unit | ViewModel-Unit | ViewModel-Klasse | Bekannte Rolle |
|---|---|---|---|
| AHNBearbeiten (Frame des Tabs `TabSheet2`, 2026-12-13) | — (offen: W3o) | — | Oberflaeche der Personenanzeige mit lokaler `dscBearbeitenPerson` auf dem bestehenden `Table1`; bestehende Ereignisbehandler bleiben vorerst im Hauptformular. |
| AHNDetails (Frame des Tabs `TabSheet3`, 2026-12-13) | `ViewModels/AHNPersonenEntwurfVM.pas` | `TPersonenEntwurfViewModel` | Normalansicht weiter auf lokaler `dscDetailsPerson`/bestehendem `Table1`; PersonNeuEntwurf auf eigenem fluechtigen `TClientDataSet` via `dscPersonenEntwurf`; Beziehungstypen Vater, Mutter, Partner m/w, Kind, Bruder, Schwester; erzeugt validierten Auftrags-Snapshot, noch kein BDE-Commit. |
| AHNBrowserOstern (formerly Unit10) | `AHNBrowserOsternVM.pas` | `TForm10ViewModel` | Osterdatum, Sonntagsdatum und -namen **(B2.4 umgesetzt 2026‑12‑04)** |
| AHNFamiliengrafik (formerly Unit11) | `AHNFamiliengrafikVM.pas` | `TForm11ViewModel` | Grafik-Koordinaten und Filterlogik **(B2.4 umgesetzt 2026‑12‑04)** |
| AHNVerwandtschaftsgrafik (formerly Unit13) | `AHNVerwandtschaftsgrafikVM.pas` | `TForm13ViewModel` | Index-/Zeilenarithmetik der Verwandtschaftsgrafik **(B2.4 umgesetzt 2026‑12‑04)** |
| AHNListenParameter (formerly Unit19) | `AHNListenParameterVM.pas` | `TForm19ViewModel` | Datums-, Nummern- und Namensformatierung für Listen **(B2.4 umgesetzt 2026‑12‑04)** |
| AHNGeschwister (Frame des Tabs `TabSheet5`, 2026-12-10; Schritt 6 2026-12-11; Folgeumbau 2026-12-13) | `AHNGeschwisterVM.pas` | `TGeschwisterViewModel` | Titel, 6-Ziffern-Ketten, G/H/S-Kennung (Klassenmethode `Kennung`, lokales `kennText`), Grid-Zellen und Geometrie; abonniert Host-Titel/Zeilen/Leerung/Geometrie und meldet View-Aktionen. Doppelklick wird direkt im Frame gefiltert und senderlos ueber `IGeschwisterAktionen` an den Host gemeldet; keine Doppelklick-Eventliste im VM. Frame: `AHNGeschwister.pas`; Signale: `AHNGeschwisterSignale.pas` (acht Listen, `TGeschwisterZeile`, `AnhaengeNummerKette`, `IGeschwisterAktionen`); Verdrahtung: `AHNGeschwisterVerdrahtung.pas` verbindet Host/VM/View und setzt das Interface (TForm1.FormCreate). |
| AHNBilderGalerie (Frame des Tabs `TabSheet9`, 2026-12-06; Schritt 7 2026-12-12) | `AHNBilderGalerieVM.pas` | `TBilderGalerieViewModel` | Ueberschrift mit `UmlautObercase`, historischer Scan `a..y` mit Slot 2..26, Auswahlbeschriftungen, Ja/Nein-Frage und die zwei `SaveToFile`-Aufrufe des Bildtauschs (W3-Zielarchitektur Schritt 7); Frame `AHNBilderGalerie.pas`, Signale `AHNBilderGalerieSignale.pas` (neun neutrale Listen, `TBilderGalerieBild`, `TBilderGalerieAuswahl`, `TBilderGalerieTausch`, Boolean-Frage), Verdrahtung `AHNBilderGalerieVerdrahtung.pas` (einzige Einheit mit Host/VM/View; `TForm1.FormCreate` ruft `VerdrahteBilderGalerieSignale` ueber `VerdrahteBilderGalerieFrame`) |
| AHNText (Frame des Tabs `TabSheet6`) | `ViewModels/AHNTextVM.pas` | `TTextViewModel` | Synchrone Titelregel: Priorität Geburt/Taufe/Tod/Begräbnis, `Trim`-Prüfung mit Rohwert-Ausgabe |
| AHNSuche (Frame des Tabs `TabSheet7`) | `ViewModels/AHNSucheVM.pas` | `TSucheViewModel` | Indexname `namgeb` und die fünf Titelformen der versteckten Personenliste (Verwandtschaft, Verbindung, Kind mit/ohne Partner, Vater, Mutter) |
| AHNAdresse (Frame des Tabs `TabSheet8`) | `ViewModels/AHNAdresseVM.pas` | `TAdresseViewModel` | Synchrone Titelregel mit `UpperCase`-Nachname und Vorname; Trennleerzeichen bleibt bei leerem Vornamen erhalten |
| gemeinsam | `AHNEreignisListe.pas` | `TMulticastEreignis` | Wiederverwendbare Abonnentenliste für weiterhin kaskadierte Frames |
| Suche | `Units/AHNSucheAktionen.pas` | `ISucheAktionen` | Senderloser Fachvertrag `SuchtrefferAuswaehlen`, `TSucheTitelArt` und `SUCHE_INDEX_NAME` |
| Adresse | `Units/AHNAdresseAktionen.pas` | `IAdresseAktionen` | Senderloser Aufruf `AdressortVerlassen` statt Ereigniskette |
| Text | `Units/AHNTextAktionen.pas` | `ITextAktionen` | Senderloser Aufruf `KommentarVerlassen` statt Ereigniskette |
| Geschwister (W3-Zielarchitektur Schritt 6) | `AHNGeschwisterSignale.pas` | 13 typisierte Listen, `TGeschwisterZeile`, `AnhaengeNummerKette` | Neutrale Ereignistypen, Datensatz und Abonnentenlisten ohne Host-/VM-/View-Bezug |
| Geschwister (W3-Zielarchitektur Schritt 6) | `AHNGeschwisterVerdrahtung.pas` | `VerdrahteGeschwisterSignale` | Einzige Stelle, die Host, ViewModel und View kennt und alle 13 Abonnentenlisten verbindet; aufgerufen in `TForm1.FormCreate` via `VerdrahteGeschwisterFrame` (Zeile 5560/5566) |
| Bildergalerie (W3-Zielarchitektur Schritt 7) | `AHNBilderGalerieSignale.pas` | neun typisierte Listen, `TBilderGalerieBild`, `TBilderGalerieAuswahl`, `TBilderGalerieTausch`, `TBilderGalerieFrageEreignis` | Neutrale Ereignistypen, Werttypen und Abonnentenlisten ohne Host-/VM-/View-Bezug; die Frage ist eine Boolean-Funktion (eine Antwort) |
| Bildergalerie (W3-Zielarchitektur Schritt 7) | `AHNBilderGalerieVerdrahtung.pas` | `VerdrahteBilderGalerieSignale` | Einzige Stelle, die Host, ViewModel und View kennt und alle neun Abonnentenlisten verbindet; aufgerufen in `TForm1.FormCreate` via `VerdrahteBilderGalerieFrame` |
| gemeinsam | `AHNViewModel.pas` | Basisklasse(n) | Gemeinsame ViewModel-Basis |
| Hauptformular (O1, Schritt 11, 2026-12-13) | `AHNHelpers.pas` | `DatumPruefMeldung` | Reine Datum-Pruefung (005D859C) ohne Forms/Controls/BDE; `TForm1.datcheck` ist nur noch der Dialog-Wrapper. Kein VM-/View-Bezug; neun Regressionstests in `Tests/TestDatum.pas` |
| Hauptformular (O1, Schritt 13, 2026-12-13) | `AHNHelpers.pas` | `WochentagName` | Reine Wochentags-Berechnung (005D7C50 / `sub_005D7C50`): deutsches Datum `Tag.Monat.Jahr` → `So`..`Sa`, `''` bei nicht lesbarem Datum. Kein Host-/View-Bezug; `var`-Parameter des Originals ist ein Funktionsergebnis. Die sieben wrappers `wt33`..`wt39` (32 Ruferstellen) rufen den Service, behalten aber BDE-Leszugriff und Label-Sichtbarkeit; acht Regressionstests in `Tests/TestWochentag.pas` |
| Hauptformular (O1, Schritt 14, 2026-12-13) | `AHNHelpers.pas` | `Zahl25` | Reine 25-Stellen-Formatierung (005D39D8 / `sub_005D39D8`): `FloatToStr` + links mit Leerzeichen auffuellen, `RightStr` schneidet von links ab. Kein Host-/View-Bezug; der lokale Wrapper `zahl25` bleibt wie `zahl6`/`datumNormalisieren` mit den drei Kek-Ruferstellen erhalten; fuenf Regressionstests in `Tests/TestZahl25.pas` |
| Ehe-Tab (W3 + Fehlerkorrektur, Folgeumbau 2026-12-13) | `AHNEheVM.pas` | `TEheViewModel` | Reine Regeln des 4. Tabs: `Titel` (005E8FC4) und `Zeilen` (005D6C68..005D6D31 — `StringGrid1` Spalten 1..5 → `StringGrid3` Spalten 0..4, der fehlende Block); keine Controls/Forms/BDE. Abonniert nur Host-Titel-/Zeilenlisten und meldet View-Ausgaben; Feld-Exits gehen nicht ueber das VM. Sieben Regressionstests in `Tests/TestEheVM.pas` |
| Ehe-Tab (W3 + Fehlerkorrektur, 2026-12-13) | `AHNEheSignale.pas` | `TEheTitelListe`, `TEheZeilenListe`, `TEheTextListe`, `TEheZeile`, `TEheAktion`, `IEheAktionen` | Neutrale Titel-/Zeilenereignisse und der senderlose Fachvertrag fuer Partnerauswahl und Feld-Exits; keine Feld-Exit-Liste |
| Ehe-Tab (W3 + Fehlerkorrektur, Folgeumbau 2026-12-13) | `AHNEhe.pas` | `TEheFrame` | Frame des 4. Tabs mit 37 Controls (`Forms/Ehe.dfm`), `SetzeTitel`, `SetzeZeilen`, `SetzeVerbindungsEintraege`; Feld-Exits rufen `IEheAktionen` direkt. Besitzt weiter das VM fuer Titel/Zeilen, keine BDE. Acht Frame-Tests in `Tests/TestEheFrame.pas` |
| Ehe-Tab (W3 + Fehlerkorrektur, Folgeumbau 2026-12-13) | `AHNEheVerdrahtung.pas` | `VerdrahteEheSignale` | Verbindet Host-Titel-/Zeilenlisten mit dem VM und VM-Ausgaben mit der View; Exit-Aufrufe laufen direkt ueber `IEheAktionen` statt VM-Aktionsliste. |
| Auswahl (bewusste Abweichung, Folgeumbau 2026-12-13) | `ViewModels/AHNAuswahlVM.pas` | `TAuswahlViewModel` | Reine Regeln des Inline-Filters: `SuchauftragAus` (Zahl > 0 → `FindKey`, sonst `FindNearest` im Index `geba`), `Namensteil` mit `UmlautObercase`, `gIntWert14` nur am ersten EditExit; keine Controls/Forms/BDE/Events. Frame `AHNAuswahl.pas`; Listen- und Verdrahtungsunits entfernt. |
| Auswahl (bewusste Abweichung, Folgeumbau 2026-12-13) | `AHNAuswahlAktionen.pas` | `IAuswahlAktionen`, `TAuswahlSuchauftrag`, `AUSWAHL_INDEX_NAME` | Senderloser Fachvertrag fuer Suche, Trefferuebernahme, Buchstabennavigation und Schliessen; neutrale Werte fuer die pure Suchregel. `Form3` bleibt fuer andere Modal-Aufrufer unveraendert. |

Beim Umbenennen einer View-Unit ist die jeweilige ViewModel-Unit mit zu prüfen, aber nicht automatisch mitzubenennen: Die Datei- und Klassennamen des ViewModels bekommen eigene fachliche Namen und müssen ihre tatsächlichen Verbraucher berücksichtigen. In B2.4 sind die vier ViewModel-Dateien fachlich benannt worden; die ViewModel-Klassen behalten ihre Originalnamen, damit `Tests/TestViewModel.pas` und die querverweisenden Kommentare lesbar bleiben.

## Erzeugungs- und Streamingverträge

**Ehe-Architekturpilot:** `AHNEhe.pas` / `Forms/Ehe.dfm`: `StringGrid3` →
`grdPartner`, `GitterKlick` → `grdPartnerClick`, neue `dscEhe` für alle zwölf
DB-Controls. `AHNEheSignale.pas` definiert `IEheAktionen` fuer Partnerauswahl
und Feld-Exits. Der Host behält den
Alias `StringGrid3` und den Originaleinstieg `StringGrid3Click` (`005E9118`),
implementiert die Auswahl per Partnernummer und übergibt nur `Table5` an den
Frame. `AHNEheVerdrahtung.pas` bleibt für Titel und Zeilen zuständig; die
sechs Feld-Exits laufen jetzt direkt senderlos ueber `EheFeldVerlassen`.
Keine Unit-Pfade wurden in diesem Pilot verschoben.

**Text-Folgeumbau:** `Units/AHNTextVM.pas` → `ViewModels/AHNTextVM.pas`.
`Units/AHNTextSignale.pas` und `Units/AHNTextVerdrahtung.pas` entfallen;
der senderlose Vertrag steht in `Units/AHNTextAktionen.pas`. Im Frame werden
`DBMemo1` → `dbmKommentar`, `Label21` → `lblTextTitel` und `MemoExit` →
`dbmKommentarExit`; `dscKommentar` ist die neue lokale Datenquelle.
Alias und Adress-Wrapper im Host bleiben.

**Adress-Folgeumbau:** `AHNAdresseVM.pas` liegt nun unter `ViewModels/`.
`AHNAdresseSignale.pas` und `AHNAdresseVerdrahtung.pas` entfallen; der
einzige fachliche Vertrag steht in `Units/AHNAdresseAktionen.pas`. Die 30
Alt-/Neu-Bezeichner stehen paarweise in `Tests/TestAdresse.pas`. Im Host
bleiben `DBEdit1` (`//7FC`) und `ComboBox26` (`//8AC`) als Aliase für
`dbeTelefon` bzw. `cmbAdressort` bestehen.

- `AHNWIN51.dpr` enthält die Anwendungs-Units (historisch Unit1 bis Unit40, aktive Dateien `AHN*.pas`). Das Datenmodul wird zuerst erzeugt, dann die Formulare in der dort festgehaltenen Reihenfolge — die 35 `CreateForm`-Aufrufe sind nach B2.5 bytegleich geblieben. DFM-Ressourcen können beim Streamen globale Datenquellen wie `DataModule2.DataSource1` dereferenzieren; der globale Instanzname `DataModule2` bleibt trotz `Datenmodul.dfm` unverändert.
- Unit8 / `Form8` ist der Splashscreen und wird durch `AHNStart.SplashZeigen` **vor** der Formularsequenz erzeugt. Die Hauptform schließt ihn im Create-Pfad.
- Unit6, Unit7 und Unit18 werden nicht als normale DPR-Startup-Formulare erzeugt, sondern bei Bedarf. Unit19 hat neben der Startup-Instanz dynamisch erzeugte Instanzen.
- Drei Zuordnungen weichen historisch von `UnitN`/`FormN` ab: Unit2 → `DataModule2.dfm`/`TDataModule2` (heute `Datenmodul.dfm`), Unit22 → `OKBottomDlg.dfm`/`TOKBottomDlg`/`Form22` (heute `TinyTafelParameter.dfm`), Unit27 → `OKBottomDlg1.dfm`/`TOKBottomDlg1`/`Form27` (heute `GedcomParameter.dfm`). Keine automatische Nummernregel für Datei-, DFM-Wurzel-, Klassen- oder Instanznamen annehmen.
- Die DFM-Eventnamen müssen exakt zu den veröffentlichten Methodensignaturen passen. Eventhandler, Form-Klassen und globale Instanzen sind in der ersten Rename-Etappe ausdrücklich nicht umbenannt.
- `Forms/KindEinfuegen.dfm` (vormals `Form4.dfm`; DFM-Wurzel weiter `object Form4: TForm4`) enthält die bekannte beabsichtigte Abweichung `Panel1.Caption = ''`; sie ist beim B2.2-Rename bytegleich geblieben (SHA‑256 `7A3565E4…10F0BA1`).

## Verbraucher und Werkzeugrisiken

Vor einem Rename mindestens diese Verbraucher durchsuchen und im selben Change-Set aktualisieren:

- `AHNWIN51.dpr`, `DlgTest.dpr` und Test-/Werkzeugprojekte (`Tests/AHNTests.dpr`, `tools/StreamCheck.dpr`, `tools/StartTest.dpr`, `tools/ImgTest.dpr`, `tools/FormTest.dpr`).
- `uses`-Klauseln, Interface-/Implementation-Abhängigkeiten und alle `{$R ...}`-Ressourcendirektiven. DFM-Dateiname und Unit-Bezeichner sind getrennte Referenzen.
- `build.cmd`, `tests.cmd`, Werkzeugskripte, `tools/checkevents.py`, `tools/checkimpl.py`, `tools/crossref.ps1`, Generatoren und alle Skripte, die `Unit$N`/`Form$N` aus einem Parameter zusammensetzen. Die aktuelle Nummer-zu-Name-Zuordnung liegt seit B2.3 zentral in `tools/unit-map.ps1` (`Get-UnitName`, `Get-DfmName`, `Get-SrcDfmName`, `Get-ViewModelName`). Seit B2.5 nutzen auch `crossref.ps1`, `checkempty.py`, `fill_keypress.py` und `patch-dfm.ps1` die aktiven Dateinamen; `get-listing.ps1`, `sig.ps1`, `fixsig.py` und die IDR-Quellen bleiben ausdrücklich historisch.
- DFM-Namen/-Wurzelobjekte, Eventbindungen, `$R`-Pfad, globale Form-Instanzen und Datenquellen nicht aufgrund der Pascal-Datei-Namensänderung implizit umschreiben.
- `docs/CrossReference.md` und IDR-Quellen sind historische Adressreferenzen. Die Zuordnung zu `UnitN` muss erhalten bleiben, auch wenn die aktive Pascaldatei später sprechend heißt.

## Verifikation nach jeder Rename-Gruppe

1. Alle Änderungen auf `UnitN`-Verbraucher und Ressourcen-Direktiven durchsuchen.
2. `tools/checkevents.py` sowie `tools/checkimpl.py` ausführen, sofern ihre Parser mit der neuen Zuordnung umgehen können; andernfalls das Werkzeug im selben Schritt aktualisieren.
3. Frischer vollständiger Build, DUnit-Tests und `tools/streamcheck.cmd`.
4. Betroffene dynamischen Form-Erzeugungen und Datenmodulgebundenen Forms mit passenden Tests prüfen.
5. Datei-Zuordnung und diese Tabelle aktualisieren; offene Rollen nicht stillschweigend als bestätigt markieren.

Quellen der Inventarisierung: `AHNWIN51.dpr`, Unit-Kopfkommentare, DFM-Captions, Aufrufstellen, `tools/StreamCheck.dpr`, `tools/gen-unit.ps1`, `tools/checkevents.py` und `docs/CrossReference.md`. Die ersten Abschnitte entstanden als Rename-Vorbereitung; B2.2–B2.5 sind inzwischen umgesetzt (alle 40 aktiven Pascal-Units fachlich benannt). Die Tabellen dokumentieren den implementierten Dateistand und weiterhin offene Rollenfragen, insbesondere die Platzhalter Unit5/Unit25.

## Umgesetzter Rename-Pilot (B2.2, 2026‑12‑03)

- `Units/Unit4.pas` → `Units/AHNKindEinfuegen.pas`: `unit AHNKindEinfuegen;`, `{$R ..\Forms\KindEinfuegen.DFM}`. Klasse `TForm4` und globale Instanz `Form4` bleiben unverändert; die IDR-Quellpfade in den Kopfkommentaren bleiben historisch `Unit4`/`Form4`.
- `Forms/Form4.dfm` → `Forms/KindEinfuegen.dfm`: bytegleich (SHA‑256 vor und nach dem Rename `7A3565E4E675402A732A9542E78DA3101B90DE4BC8B4A590392DC2B2D10F0BA1`). DFM-Wurzel, `Panel1.Caption = ''`, Radiobuttons `Neu`/`Auswahl`/`zurück` (Top 40/88/136) und alle Event-Bindings unverändert. `Forms/Form4.dfm.bak` bleibt als historisches Artefakt liegen.
- Aktualisierte Verbraucher: `AHNWIN51.dpr`, `DlgTest.dpr`, `tools/StreamCheck.dpr`, `tools/StartTest.dpr`, `tools/ImgTest.dpr`, `Units/Unit1.pas`, `build.cmd` (Schleife + `-unit 4`), `tools/gen-unit.ps1`, `tools/comp.ps1`, `tools/fix-sigs.ps1`, `tools/gen-bodies.ps1`, `tools/checkevents.py` (Klasse jetzt aus DFM-Wurzel statt Dateiname). `tools/get-listing.ps1` und `tools/sig.ps1` lesen historische IDR-Quellen unter `Projects_AhnenWin` und bleiben unverändert.
- Prüfung: `py -3 tools/checkevents.py` → 0 auffällige Bindungen; `py -3 tools/checkimpl.py` → 0 Abweichungen; `build.cmd` → `[build] SUCCESS`; `tests.cmd` → `OK: 42 tests`; `tools/streamcheck.cmd` → 40 Prüfungen, 0 Fehler, inklusive `OK TForm4 (Form4, 4 components)`.
- Historische Beobachtung: ein früher `tools/formtest.cmd`-Lauf mit isolierter Datenkopie brach nach `nach DataModule` ohne `FEHLER:`-Meldung ab; ein späterer A4-Lauf erreichte `nach Free` mit 439 Komponenten und aktiver `AWD.DB`. Früherer Abbruch nicht reproduziert, kein bestätigter Rename-Fehler.

## Umgesetzter Rename B2.3 (2026‑12‑04)

**Umfang:** die 27 kleinen Dialoge und Verwaltungsformulare, die in der Tabelle oben mit `**(B2.3 umgesetzt 2026‑12‑04)**` markiert sind: Unit6–9, 12, 14, 18, 20–24 und 26–40. Die Abgrenzung folgt dem Wartungsplan: die großen Fachformulare mit ViewModels (Unit3, 10/10VM, 11/11VM, 13/13VM, 15, 16, 17, 19/19VM) und die Platzhalter mit offener Rolle (Unit5, Unit25) bleiben B2.4; Hauptformular und Datenmodul (Unit1, Unit2) bleiben B2.5.

- Pascal-Dateien und DFM-Dateien sind umbenannt (`unit AHN…;`, `{$R ..\Forms\…DFM}`); `unit`-Bezeichner in `uses` und Projektdateien zeigen auf die aktiven Namen. Alle 27 DFM-Dateien blieben **bytegleich** zu ihrer Baseline (SHA‑256 vor/nach dem Rename identisch, Beleg `b23_baseline.txt` im temporären Arbeitsverzeichnis).
- Unverändert: Klassen (`TForm6`…`TForm40`, `TOKBottomDlg`, `TOKBottomDlg1`), globale Instanzen (`FormN`, `Form22`, `Form27`), DFM-Wurzelobjekte, Eventhandler, bekannte DFM-Besonderheiten und die historischen IDR-Quellpfade in den Kopfkommentaren. Verbliebene `UnitN`-Erwähnungen in Kommentaren und in `AHNGlobals.pas` („used by UnitN“) sind Originalnummerierungen und ausdrücklich erhalten.
- Aktualisierte Verbraucher: `AHNWIN51.dpr`, `DlgTest.dpr`, `tools/StreamCheck.dpr`, `tools/StartTest.dpr`, `tools/ImgTest.dpr`, `Units/Unit1.pas`, `Units/Unit3.pas`, `Units/Unit13.pas`, `Units/AHNStart.pas` und die `uses`-Klauseln der umbenannten Units selbst.
- Werkzeuge: `tools/unit-map.ps1` ist die zentrale Zuordnung; `comp.ps1`, `fix-sigs.ps1`, `gen-bodies.ps1` und `gen-unit.ps1` nutzen sie. `build.cmd` kennt alle umbenannten Nummern auch im Pfad `build.cmd -unit N`. `checkevents.py` und `fixsig.py` lesen die Klasse aus der DFM-Wurzel statt aus dem Dateinamen; `gen-unit.ps1` trennt IDR-Quellnamen und aktiven DFM-Namen.
- Prüfung: `py -3 tools/checkevents.py` → 0 auffällige Bindungen; `py -3 tools/checkimpl.py` → 0 Abweichungen; `py -3 tools/fixsig.py … --dry` → 0 angeglichene Deklarationen; `build.cmd` → `[build] SUCCESS`; `tests.cmd` → `OK: 42 tests`; `tools/streamcheck.cmd` → 40 Prüfungen, 0 Fehler (alle umbenannten Forms als `OK` mit unveränderten Klassen und Instanznamen); `tools/comp.ps1 2F0 -Unit 22` → `Bevel2 : TBevel`; `gen-unit.ps1 -Num 22` → `AHNTinyTafelParameter (IDR Unit22)`; `build.cmd -unit 22` → erfolgreich.
- `README.md`, `docs/CrossReference.md`, IDR-Quellen unter `Projects_AhnenWin` und historische Kapitel bleiben bei den Originalnamen; die Originaladressen bleiben über die alte Nummer auffindbar.

## Umgesetzter Rename B2.4 (2026‑12‑04)

**Umfang:** die zehn übrigen Fachformulare (Unit3, 5, 10, 11, 13, 15, 16, 17, 19, 25) und die vier zugehörigen ViewModel-Dateien (Unit10VM, Unit11VM, Unit13VM, Unit19VM). Die Namen sind in der Tabelle oben und in der ViewModel-Tabelle mit `**(B2.4 umgesetzt 2026‑12‑04)**` markiert.

- Neue Dateien: `AHNImportExport`, `AHNBericht5`, `AHNBrowserOstern`, `AHNFamiliengrafik`, `AHNVerwandtschaftsgrafik`, `AHNZentralerBericht`, `AHNDruckvorschau`, `AHNFamilienblattParameter`, `AHNListenParameter`, `AHNBericht25` sowie `AHNBrowserOsternVM`, `AHNFamiliengrafikVM`, `AHNVerwandtschaftsgrafikVM`, `AHNListenParameterVM`.
- `AHNBericht5` und `AHNBericht25` bleiben **bewusst Platzhalter**: die Rollen sind weiterhin offen; die Namen beschreiben nur die Ressourcenart, keine bestätigte fachliche Aufgabe.
- unverändert: Klassen (`TForm3` … `TForm25`), ViewModel-Klassen (`TForm10ViewModel`, `TForm11ViewModel`, `TForm13ViewModel`, `TForm19ViewModel`), globale Instanzen, DFM-Wurzelobjekte, Eventhandler und alle historischen `UnitN`-Kommentare (u. a. `AHNGlobals.pas`, `AHNHelpers.pas`, `Compat\`). Die zehn DFM-Dateien blieben bytegleich zur Baseline (`b24_baseline.txt`).
- Aktualisierte Verbraucher: `AHNWIN51.dpr`, `DlgTest.dpr`, `tools/StreamCheck.dpr`, `tools/StartTest.dpr`, `tools/ImgTest.dpr`, `Tests/TestSmoke.pas`, `Tests/TestViewModel.pas`, `Units/Unit1.pas`, `AHNGrafikoptionen.pas`, `AHNTinyTafelParameter.pas`, `AHNGlobaleSuche.pas`, `AHNImportExport.pas`, `AHNDruckvorschau.pas`, `AHNFamilienblattParameter.pas`, `AHNListenParameter.pas`, `AHNBrowserOstern.pas`, `AHNFamiliengrafik.pas`, `AHNVerwandtschaftsgrafik.pas` und `build.cmd`. `tools/unit-map.ps1` enthält jetzt alle Zuordnungen inklusive `Get-ViewModelName`.
- Prüfung: `py -3 tools/checkevents.py` → 0 auffällige Bindungen; `py -3 tools/checkimpl.py` → 0 Abweichungen; `py -3 tools/fixsig.py … --dry` → 0 angeglichene Deklarationen; `build.cmd` → `[build] SUCCESS`; `tests.cmd` → `OK: 42 tests` (neu kompiliert, inklusive ViewModel-Tests); `tools/streamcheck.cmd` → 40 Prüfungen, 0 Fehler; `tools/comp.ps1 2F0 -Unit 13` → `panSteuerung : TPanel`; `gen-unit.ps1 -Num 13` → `AHNVerwandtschaftsgrafik (IDR Unit13)`; `build.cmd -unit 13` → erfolgreich.
- B2.4 abgeschlossen; `Unit1` und `Unit2` waren die letzten nummerierten Dateien und wurden in B2.5 umbenannt. `docs/CrossReference.md` bleibt mit Originalnamen und Adressen nutzbar.

## Umgesetzter Rename B2.5 (2026‑12‑04)

**Umfang:** `Units/Unit1.pas` → `Units/AHNHauptfenster.pas` (`unit AHNHauptfenster;`) und `Forms/Form1.dfm` → `Forms/Hauptfenster.dfm`; `Units/Unit2.pas` → `Units/AHNDatenmodul.pas` (`unit AHNDatenmodul;`) und `Forms/DataModule2.dfm` → `Forms/Datenmodul.dfm`. Damit sind alle 40 aktiven Anwendungs-Units fachlich benannt.

- Beide DFM-Dateien blieben bytegleich zur Baseline (`b25_baseline.txt`). `TForm1`/`Form1`, `TDataModule2`/`DataModule2`, die DFM-Wurzelobjekte `object Form1: TForm1` und `object DataModule2: TDataModule2`, alle Eventhandler und alle 35 `CreateForm`-Aufrufe in `AHNWIN51.dpr` sind unverändert. Auch historische Identifier wie `DatumNormalisiertUnit1`, `NormalisiereDatumUnit1`, `TestDatumUnit1Leer` und `Unit19` wurden nicht angefasst.
- Aktualisierte Verbraucher: `AHNWIN51.dpr`, `DlgTest.dpr`, `tools/FormTest.dpr`, `tools/StreamCheck.dpr`, `tools/StartTest.dpr`, `tools/ImgTest.dpr`, `Tests/TestSmoke.pas`, 24 Units und `build.cmd` (Schleife + `-unit 1/2`).
- Werkzeuge: `tools/unit-map.ps1` enthält jetzt 1 und 2 (inkl. `DataModule2` als historischer IDR-DFM-Name). `tools/crossref.ps1` benutzt `Get-UnitName` statt `Units\UnitN.pas` — ein Probelauf in eine temporäre Datei ergab wieder 659 Methoden (656 `done`, 3 `sub_…`-Lokalfunktionen als `open`; die historische `docs/CrossReference.md` mit 659/659 wurde nicht überschrieben). `tools/checkempty.py`, `tools/fill_keypress.py` und `tools/patch-dfm.ps1` zeigen auf `AHNHauptfenster.pas` bzw. `Hauptfenster.dfm`; `tools/formtest.cmd` und `tools/comp.ps1` wurden kommentarseitig nachgezogen. `tools/get-listing.ps1`, `tools/sig.ps1`, `fixsig.py` und die IDR-Quellen bleiben historisch bei `UnitN`.
- Prüfung: `py -3 tools/checkevents.py` → 0 auffällige Bindungen; `checkimpl.py` → 0 Abweichungen; `fixsig.py --dry` → 0; `checkempty.py` → 18 als leer markiert (wie zuvor); `patch-dfm.ps1` → `already patched`, DFM-Hash unverändert; `build.cmd` → `[build] SUCCESS`; `tests.cmd` → `OK: 42 tests`; `tools/streamcheck.cmd` → 40 Prüfungen, 0 Fehler, u. a. `OK TDataModule2 (700 components, 39 datasets)` und `OK TForm1 (Form1, 439 components)`; `comp.ps1 2F0 -Unit 1` → `MainMenu1 : TMainMenu`; `gen-unit.ps1 -Num 1` → `AHNHauptfenster (IDR Unit1)`; `build.cmd -unit 1` → erfolgreich.
- Historische Beobachtung: ein früher `tools/formtest.cmd`-Lauf mit isolierter Datenkopie brach nach `nach DataModule` ohne `FEHLER:`-Meldung ab; ein späterer Lauf erreichte `nach Free` (439 Komponenten, `AWD.DB` aktiv). Der Abbruch ist nicht reproduziert und kein bestätigter Rename-Fehler.

## O3-Abschluss: Komponentennamen (2026-12-14)

Zusaetzlich zu den 18 bereits umbenannten Formularen wurden alle uebrigen Anwendungsforms mechanisch nach `Architecture.md` benannt: 837 Komponenten in 28 Forms (`Auswahl`, `Bearbeiten`, `BilderGalerie`, `Details`, `Ehe`, `Geschwister`, `Ueber`, 19 Dialoge/Parameter, `Hauptfenster`, `Datenmodul`). Die neun ungenutzten QR/WPPDF/Login/Password-Ressourcen sind ausgenommen. Klassen-, Instanz- und DFM-Wurzelobjekte, Offset-Kommentare, Captions und die Legacy-Aliase im Host bleiben erhalten; Handler-Namen folgen dem Elementnamen. `Tests/TestKomponentenNamen.pas` enthaelt den neuen Gate `TestKeineKryptischenKomponentennamen`; `tests.cmd`: 280 Unit-Tests + 48 Golden, 0 Fehler; Build SUCCESS, StreamCheck 49/49, statische Checks 0/0.

## W3o: Fachliche Namen der 38 BDE-Tabellen (2026-12-14)

Quelle: `Forms/Datenmodul.dfm` (`TableName`, `IndexName`, Felder) und die in den Docs belegten Rollen. Gleiche physische Dateien behalten die Entitaet mit Instanz-Suffix. DataSources sind 1:1 zugeordnet (`dscWertN` → `dsc<Entitaet>`), Feldkomponenten folgen dem Tabellennamen (`Table1Nummer` → `tblPersonenNummer`).

| Nr | TableName | Alter Name | Neuer Name | Rolle/Beleg |
|---|---|---|---|---|
| 1 | AWD.DB | tblWert1 | tblPersonen | AWD.DB - Hauptpersonen (Nummer/Vater/Mutter/Name) |
| 2 | lc.db | tblWert2 | tblOrtAbkuerzungen | lc.db - Ort, Index 'lo' |
| 3 | AWD.DB | tblWert3 | tblPersonen2 | AWD.DB - 2. Personeninstanz |
| 4 | NUMRES.DB | tblWert4 | tblNummernReserve | NUMRES.DB - Feld 'Num' |
| 5 | MRG.DB | tblWert5 | tblEhen | MRG.DB - Ehen, Index 'num' |
| 6 | AWD.DB | tblWert6 | tblPersonen3 | AWD.DB - 3. Personeninstanz |
| 7 | AWD.DB | tblWert7 | tblPersonen4 | AWD.DB - 4. Personeninstanz |
| 8 | AWD.DB | tblWert8 | tblPersonen5 | AWD.DB - 5. Personeninstanz |
| 9 | AWD.DB | tblWert9 | tblPersonen6 | AWD.DB - 6. Personeninstanz (Kinder/Text) |
| 10 | MRG.DB | tblWert10 | tblEhen2 | MRG.DB - 2. Eheninstanz (Eltern) |
| 11 | chnt.db | tblWert11 | tblNamenstage | chnt.db - FELD001..003/Nr |
| 12 | NM.db | tblWert12 | tblNachnamen | NM.db - Feld 'Name' |
| 13 | LOC.db | tblWert13 | tblOrte | LOC.db - Ort/PLZ/Land/RegBez/... |
| 14 | OUTP.db | tblWert14 | tblAusgabeZeilen | OUTP.db - Nr/Zeile/Nm/Nm2/Nm3 |
| 15 | MRG.DB | tblWert15 | tblEhen3 | MRG.DB - 3. Eheninstanz (Bericht) |
| 16 | over.db | tblWert16 | tblWeiterePersonen | over.db - Kinder/weitere Personen |
| 17 | awd.db | tblWert17 | tblPersonen7 | awd.db - 7. Personeninstanz (Listen/Text) |
| 18 | MRG.DB | tblWert18 | tblEhen4 | MRG.DB - 4. Eheninstanz (Ausgabe) |
| 19 | FKMG.db | tblWert19 | tblFokoAbkuerzungen | FKMG.db - TX/ABK |
| 20 | FOKO.DBF | tblWert20 | tblFokoMitglieder | FOKO.DBF - GV/MNR/NAME/... |
| 21 | FKHF.DB | tblWert21 | tblFokoHofdaten | FKHF.DB - Name/Ort/Zeit/N/Bekenn |
| 22 | nol.db | tblWert22 | tblNummernZusaetze | nol.db - No/Zus |
| 23 |  | tblWert23 | tblImportQuelle | dynamisch - dBase-Import kibu.dbf/ahnen.dbf |
| 24 | VORF.DB | tblWert24 | tblVorfahren | VORF.DB - Pp/Lfdn/Nummer/Kek/Gen |
| 25 | gedh.db | tblWert25 | tblGedcomHeader | gedh.db - Z/N/A |
| 26 | repso.db | tblWert26 | tblGedcomRepos | repso.db - Z/Nr/Inh/Inh2/Alt |
| 27 | alfls.db | tblWert27 | tblAlphabetListe | alfls.db - Dsn/Kn/Namvorn/Geb/Sterb/Kmt |
| 28 | ng2h | tblWert28 | tblGedcomNg2h1 | ng2h - N/Nr/Bn/Ep/Elt/... (1) |
| 29 | sour | tblWert29 | tblGedcomQuellen | sour - Feld 'Quelle' |
| 30 | ng2h | tblWert30 | tblGedcomNg2h2 | ng2h - N/Nr/Bn/Ep/Elt/... (2) |
| 31 | adp | tblWert31 | tblAdoptionen | adp - Nummer/Av/Am (separater Adoptionseintrag) |
| 32 | ftab | tblWert32 | tblPaare | ftab - Paar-Tabelle N/Fv/Fm/Fk/Fn/... |
| 33 | gede.db | tblWert33 | tblGedcomEreignisse | gede.db - Typ/Inh |
| 34 | LOC2.db | tblWert34 | tblOrteFoko | LOC2.db - Orte mit FOKO_ID |
| 35 | occ.db | tblWert35 | tblBerufe | occ.db - NN/Occ |
| 36 | lfbh.db | tblWert36 | tblLfbh | lfbh.db - Nr/Nm/Prob/Eh/Ix/Nam/Aus |
| 37 | ndh.db | tblWert37 | tblHofnamen | ndh.db - Feld 'Hofname' |
| 38 | sour2 | tblWert38 | tblGedcomQuellenTitel | sour2 - N/Titel/Abk/Ereig/... (Index 'tit') |

Damit sind `tblWertN`, `dscWertN` und die `TableN…`-Feldkomponenten verschwunden. `TableName`, `IndexName`, `FieldName`, Captions, Hints und Adress-/Offset-Kommentare bleiben unveraendert. Gate: `TestFachlicheTabellennamen` in `Tests/TestKomponentenNamen.pas`.

## W3o-Rest: Entfernte Legacy-Aliase im Host (2026-12-14)

Alle 140 Alias-Felder von `TForm1` sind entfernt. Sie waren keine DFM-Komponenten,
sondern wurden in den `Verdrahte*Frame`-Routinen auf Frame-Controls gesetzt. Jeder
Zugriff (auch `Form1.<Alias>` in weiteren Units/Tests) zeigt jetzt direkt auf das
Frame. Die Offset-Kommentare der ehemaligen Deklarationen stehen als
`//… [Alias X → Frame.Y]` im Host. 1 579 Ersetzungen in 28 Dateien; Gate
`TestKeineLegacyAliase` in `Tests/TestKomponentenNamen.pas`.

### AdresseFrame (2 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `ComboBox26` | `AdresseFrame.cmbAdressort` |
| `DBEdit1` | `AdresseFrame.dbeTelefon` |

### AuswahlFrame (1 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `DBGrid1` | `AuswahlFrame.dbgPersonen` |

### BearbeitenFrame (60 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `Button1` | `BearbeitenFrame.btnWert1` |
| `ComboBox4` | `BearbeitenFrame.cmbWert4` |
| `ComboBox6` | `BearbeitenFrame.cmbWert6` |
| `ComboBox7` | `BearbeitenFrame.cmbWert7` |
| `ComboBox8` | `BearbeitenFrame.cmbWert8` |
| `ComboBox9` | `BearbeitenFrame.cmbWert9` |
| `DBCheckBox1` | `BearbeitenFrame.dbcLebt` |
| `DBComboBox3` | `BearbeitenFrame.dbcKistat` |
| `DBEdit10` | `BearbeitenFrame.dbeGebjahr` |
| `DBEdit12` | `BearbeitenFrame.dbeTauftag` |
| `DBEdit13` | `BearbeitenFrame.dbeTaufmonat` |
| `DBEdit14` | `BearbeitenFrame.dbeTaufjahr` |
| `DBEdit16` | `BearbeitenFrame.dbeSttag` |
| `DBEdit17` | `BearbeitenFrame.dbeStmonat` |
| `DBEdit18` | `BearbeitenFrame.dbeStjahr` |
| `DBEdit2` | `BearbeitenFrame.dbeVornamen` |
| `DBEdit20` | `BearbeitenFrame.dbeBegtag` |
| `DBEdit21` | `BearbeitenFrame.dbeBegmonat` |
| `DBEdit22` | `BearbeitenFrame.dbeBegjahr` |
| `DBEdit3` | `BearbeitenFrame.dbeBeruf` |
| `DBEdit5` | `BearbeitenFrame.dbeIDNR` |
| `DBEdit69` | `BearbeitenFrame.dbeNummer` |
| `DBEdit7` | `BearbeitenFrame.dbeGeschlecht` |
| `DBEdit8` | `BearbeitenFrame.dbeGebtag` |
| `DBEdit9` | `BearbeitenFrame.dbeGebmonat` |
| `DBGrid3` | `BearbeitenFrame.dbgPersonen` |
| `DBNavigator1` | `BearbeitenFrame.dbnPersonen` |
| `DBText1` | `BearbeitenFrame.dbtNummer` |
| `Edit1` | `BearbeitenFrame.edtName` |
| `Edit11` | `BearbeitenFrame.edtWert11` |
| `Edit12` | `BearbeitenFrame.edtWert12` |
| `Edit16` | `BearbeitenFrame.edtWert16` |
| `Edit2` | `BearbeitenFrame.edtVorname` |
| `Edit3` | `BearbeitenFrame.edtWert3` |
| `Edit7` | `BearbeitenFrame.edtWert7` |
| `FileListBox1` | `BearbeitenFrame.FileListBox1` |
| `FileListBox2` | `BearbeitenFrame.FileListBox2` |
| `Image1` | `BearbeitenFrame.imgPersonenbild` |
| `Label10` | `BearbeitenFrame.lblProperty` |
| `Label11` | `BearbeitenFrame.lblVater` |
| `Label12` | `BearbeitenFrame.lblMutter` |
| `Label18` | `BearbeitenFrame.lblWert18` |
| `Label19` | `BearbeitenFrame.lblWert19` |
| `Label20` | `BearbeitenFrame.lblWert20` |
| `Label22` | `BearbeitenFrame.lblWochentagGeburt` |
| `Label23` | `BearbeitenFrame.lblWochentagTaufe` |
| `Label24` | `BearbeitenFrame.lblWochentagTod` |
| `Label25` | `BearbeitenFrame.lblWochentagBeerdigung` |
| `Label3` | `BearbeitenFrame.lblBeruf` |
| `Label5` | `BearbeitenFrame.lblNr` |
| `Label6` | `BearbeitenFrame.lblWert6` |
| `Label7` | `BearbeitenFrame.lblWert7` |
| `Label79` | `BearbeitenFrame.lblWert79` |
| `Label8` | `BearbeitenFrame.lblID` |
| `Label81` | `BearbeitenFrame.lblWert81` |
| `Memo1` | `BearbeitenFrame.memKommentar` |
| `StringGrid1` | `BearbeitenFrame.grdVerbindungen` |
| `StringGrid2` | `BearbeitenFrame.grdKinder` |
| `StringGrid5` | `BearbeitenFrame.grdListe` |
| `UpDown1` | `BearbeitenFrame.updWert1` |

### DetailsFrame (56 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `ComboBox1` | `DetailsFrame.cmbWert1` |
| `ComboBox10` | `DetailsFrame.cmbWert10` |
| `ComboBox11` | `DetailsFrame.cmbWert11` |
| `ComboBox12` | `DetailsFrame.cmbWert12` |
| `ComboBox13` | `DetailsFrame.cmbWert13` |
| `ComboBox14` | `DetailsFrame.cmbWert14` |
| `ComboBox15` | `DetailsFrame.cmbWert15` |
| `ComboBox16` | `DetailsFrame.cmbWert16` |
| `ComboBox17` | `DetailsFrame.cmbWert17` |
| `ComboBox18` | `DetailsFrame.cmbWert18` |
| `ComboBox19` | `DetailsFrame.cmbWert19` |
| `ComboBox2` | `DetailsFrame.cmbWert2` |
| `ComboBox3` | `DetailsFrame.cmbWert3` |
| `ComboBox5` | `DetailsFrame.cmbWert5` |
| `DBComboBox7` | `DetailsFrame.dbcReligion` |
| `DBEdit19` | `DetailsFrame.dbeRufname` |
| `DBEdit32` | `DetailsFrame.dbeBeruf` |
| `DBEdit33` | `DetailsFrame.dbeVornamen` |
| `DBEdit40` | `DetailsFrame.dbeGeschlecht` |
| `DBEdit42` | `DetailsFrame.dbeGebtag` |
| `DBEdit43` | `DetailsFrame.dbeGebmonat` |
| `DBEdit44` | `DetailsFrame.dbeGebjahr` |
| `DBEdit47` | `DetailsFrame.dbeTaufjahr` |
| `DBEdit48` | `DetailsFrame.dbeTaufmonat` |
| `DBEdit49` | `DetailsFrame.dbeTauftag` |
| `DBEdit50` | `DetailsFrame.dbeSttag` |
| `DBEdit51` | `DetailsFrame.dbeStmonat` |
| `DBEdit52` | `DetailsFrame.dbeStjahr` |
| `DBEdit55` | `DetailsFrame.dbeBegjahr` |
| `DBEdit56` | `DetailsFrame.dbeBegmonat` |
| `DBEdit57` | `DetailsFrame.dbeBegtag` |
| `DBText2` | `DetailsFrame.dbtNummer` |
| `Edit10` | `DetailsFrame.edtWert10` |
| `Edit13` | `DetailsFrame.edtWert13` |
| `Edit14` | `DetailsFrame.edtWert14` |
| `Edit15` | `DetailsFrame.edtWert15` |
| `Edit30` | `DetailsFrame.edtWert30` |
| `Edit31` | `DetailsFrame.edtWert31` |
| `Edit4` | `DetailsFrame.edtWert4` |
| `Edit5` | `DetailsFrame.edtWert5` |
| `Edit6` | `DetailsFrame.edtWert6` |
| `Edit8` | `DetailsFrame.edtWert8` |
| `Edit9` | `DetailsFrame.edtWert9` |
| `Label35` | `DetailsFrame.lblKindvon` |
| `Label44` | `DetailsFrame.lblHeirat` |
| `Label45` | `DetailsFrame.lblKirchlich` |
| `Label46` | `DetailsFrame.lblTrauzeugen` |
| `Label47` | `DetailsFrame.lblStandesamt` |
| `Label48` | `DetailsFrame.lblScheidTrenn` |
| `Label49` | `DetailsFrame.lblTrauzeugen2` |
| `Label57` | `DetailsFrame.lblWochentagGeburt` |
| `Label58` | `DetailsFrame.lblWochentagTaufe` |
| `Label59` | `DetailsFrame.lblWochentagTod` |
| `Label60` | `DetailsFrame.lblWochentagBeerdigung` |
| `Label64` | `DetailsFrame.lblArtderVerbindung` |
| `Panel1` | `DetailsFrame.panWert1` |

### EheFrame (23 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `ComboBox20` | `EheFrame.cmbWert20` |
| `ComboBox21` | `EheFrame.cmbWert21` |
| `ComboBox22` | `EheFrame.cmbWert22` |
| `ComboBox23` | `EheFrame.cmbWert23` |
| `ComboBox24` | `EheFrame.cmbWert24` |
| `ComboBox25` | `EheFrame.cmbWert25` |
| `DBComboBox1` | `EheFrame.dbcVerbind` |
| `DBEdit35` | `EheFrame.dbeHtag` |
| `DBEdit36` | `EheFrame.dbeHmonat` |
| `DBEdit37` | `EheFrame.dbeHjahr` |
| `DBEdit38` | `EheFrame.dbeTrauz` |
| `DBEdit39` | `EheFrame.dbeSatag` |
| `DBEdit41` | `EheFrame.dbeSamonat` |
| `DBEdit45` | `EheFrame.dbeSajahr` |
| `DBEdit46` | `EheFrame.dbeSatrauz` |
| `DBEdit61` | `EheFrame.dbeSchtag` |
| `DBEdit62` | `EheFrame.dbeSchmonat` |
| `DBEdit63` | `EheFrame.dbeSchjahr` |
| `Label67` | `EheFrame.lblWert67` |
| `Label69` | `EheFrame.lblWochentagKirchlich` |
| `Label70` | `EheFrame.lblWochentagStandesamt` |
| `Label71` | `EheFrame.lblWochentagTrennung` |
| `StringGrid3` | `EheFrame.grdPartner` |

### SucheFrame (1 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `DBGrid2` | `SucheFrame.grdSuchtreffer` |

### TextFrame (1 Aliase)

| Alias (alt) | Frame-Control (jetziges Ziel) |
|---|---|
| `DBMemo1` | `TextFrame.dbmKommentar` |
