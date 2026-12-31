unit AHNImportExportFormatStrings;

{$mode objfpc}{$H+}
{$codepage utf8}

interface


const
  IEOFBOrtsabkuerzungen = 'Orts-Abk'#195#188'rzungen: ';
  IEOFBOrtsabkuerzungTrenner = ': ';
  IEOFBGeburtsmarke = ' * ';
  IEOFBTaufmarke = ' ~ ';
  IEOFBSterbemarke = ' + ';
  IEOFBTaufpaten = ' (TP: ';
  IEOFBHeimatmarke = #$92'N';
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
  IERegisterTrenner = #15;
  IERegisterZusatzTrenner = ', ';
  IERegisterUnbekannt = 'NN';
  IEAhnenDOSHilfstabelle = 'ahntab';
  IEAhnenDOSArbeitsindex = 'ein';
  IEAhnenDOSIndexfelder = 'name;gebjahr;gebmonat;gebtag';
  IEAhnenDOSDatei = 'ahnen.dbf';
  IEOSBDatei = 'kibu.dbf';
  IEAltImportNummer = 'num';

implementation

end.
