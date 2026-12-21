unit AHNImportExportFormatStrings;

interface

const
  IEOFBOrtsindex = 'ort_';
  IEOFBPersonenindex = 'Pro';
  IEOFBGeburtsmarke = ' * ';
  IEOFBTaufmarke = ' ~ ';
  IEOFBSterbemarke = ' + ';
  IEOFBTaufpaten = ' (TP: ';
  IEOFBMutterUnbekannt = 'Mutter nicht bekannt: ';
  IEOFBVaterUnbekannt = 'Vater nicht bekannt: ';
  IEOFBKinderMutterUnbekannt = 'Kind(er), Mutter nicht bekannt: - ';
  IEOFBKinderVaterUnbekannt = 'Kind(er), Vater nicht bekannt: - ';
  { Die letzten drei Spaltennamen sind aus dem Ausgabeformat abgeleitet. }
  IEAdressenKopf = 'Brf_Anr'#9'Adr_Anr'#9'Vorname'#9'Nachname'#9 +
    'Anschrift1'#9'Anschrift2'#9'PLZ'#9'Ort'#9'Adrzus';
  IEAdressenHerr = 'Herr';
  IEAdressenHerrn = 'Herrn';
  IEAdressenFrau = 'Frau';
  IEAdressenPersonenIndex = 'namgeb';
  IERegisterIndex = 'namort';
  IERegisterTrenner = #15;
  IERegisterZusatzTrenner = ', ';
  IERegisterUnbekannt = 'NN';
  IEAhnenDOSHilfstabelle = 'ahntab';
  IEAhnenDOSArbeitsindex = 'ein';
  IEAhnenDOSIndexfelder = 'name;gebjahr;gebmonat;gebtag';
  IEAhnenDOSDatei = 'ahnen.dbf';
  IEOSBDatei = 'kibu.dbf';
  IEAltImportNummer = 'num';
  IEAltImportQuellenindex = 'qu';
  IEGedcomAndereBeziehung = 'andere Beziehung';
  IEGedcomKopf = '0 HEAD';
  IEGedcomZeichensatzANSI = '1 CHAR ANSI';
  IEGedcomZeichensatzUTF8 = '1 CHAR UTF-8';
  IEGedcomZeichensatzUnicode = '1 CHAR Unicode';
  IEGedcomQuelle = '1 SOUR AHNENWIN';
  IEGedcomProgrammversion = '2 VERS 5.1';
  IEGedcomZiel = '1 DEST OTHER';
  IEGedcomDatum = '1 DATE ';
  IEGedcomDatei = '1 FILE ';
  IEGedcomAbsenderVerweis = '1 SUBM @S0@';
  IEGedcomVersionKopf = '1 GEDC';
  IEGedcomVersion = '2 VERS 5.5.1';
  IEGedcomForm = '2 FORM LINEAGE-LINKED';
  IEGedcomOrtKopf = '1 PLAC';
  IEGedcomOrtForm = '2 FORM place, county, state, country';
  IEGedcomSprache = '1 LANG German';
  IEGedcomAbsender = '0 @S0@ SUBM';
  IEGedcomAbsenderUnbekannt = '1 NAME UNKNOWN';
  IEGedcomAdresse = '1 ADDR';
  IEGedcomAdresse1 = '2 ADR1 ';
  IEGedcomAdresse2 = '2 ADR2 ';
  IEGedcomPostleitzahl = '1 POST ';
  IEGedcomOrt = '1 CITY ';
  IEGedcomTelefon = '1 PHON ';
  IEGedcomEmail = '1 EMAIL ';
  IEGedcomPerson = '0 @I';
  IEGedcomPersonEnde = '@ INDI';
  IEGedcomName = '1 NAME ';
  IEGedcomNameVariante = '2 TYPE variant';
  IEGedcomNameHof = '2 TYPE estate';
  IEGedcomRufname = '2 _RUFNAME ';
  IEGedcomSexF = '1 SEX F';
  IEGedcomSexM = '1 SEX M';
  IEGedcomSexU = '1 SEX U';
  IEGedcomBeruf = '1 OCCU ';
  IEGedcomReligion = '1 RELI ';
  IEGedcomID = '1 IDNO ';
  IEGedcomNotiz = '1 NOTE ';
  IEGedcomNotizFortsetzung = '2 CONT ';
  IEGedcomQuellenNotiz = '2 NOTE ';
  IEGedcomQuellenNotizFortsetzung = '3 CONC ';
  IEGedcomQuelleKennung = '0 @S';
  IEGedcomQuelleKennungEnde = '@ SOUR';
  IEGedcomQuelleTitel = '1 TITL ';
  IEGedcomQuelleAbkuerzung = '1 ABBR ';
  IEGedcomQuelleEreignis = '2 EVEN ';
  IEGedcomQuelleVon = 'FROM ';
  IEGedcomQuelleBis = ' TO ';
  IEGedcomQuelleDatum = '3 DATE ';
  IEGedcomQuelleStandort = '3 PLAC ';
  IEGedcomQuellePublikation = '1 PUBL ';
  IEGedcomQuelleBestand = '2 CALN ';
  IEGedcomQuelleMedium = '3 MEDI ';
  IEGedcomOrtKennung = '0 @P';
  IEGedcomOrtKennungEnde = '@ _LOC';
  IEGedcomOrtName = '1 NAME ';
  IEGedcomOrtAbkuerzung = '1 _ABBR ';
  IEGedcomOrtPLZ = '1 _FPOST ';
  IEGedcomOrtKreis = '1 _FCNTY ';
  IEGedcomOrtBundesland = '1 _FSTAE ';
  IEGedcomOrtLand = '1 _FCTRY ';
  IEGedcomOrtGOV = '1 _GOV ';
  IEGedcomOrtKarte = '1 MAP';
  IEGedcomOrtLaenge = '2 LONG ';
  IEGedcomOrtBreite = '2 LATI ';
  IEGedcomOrtMaidenhead = '1 _MAIDENHEAD ';
  IEGedcomOrtMaidenheadTyp = '2 TYPE MAIDENHEAD';
  IEGedcomSchreibweise = 'Schrw.: ';
  IEGedcomLebt = 'lebt: ';

implementation

end.
