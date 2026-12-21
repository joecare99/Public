unit AHNImportExportFormatStrings;

interface

const
  IEOFBOrtsindex = 'ort_';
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

implementation

end.
