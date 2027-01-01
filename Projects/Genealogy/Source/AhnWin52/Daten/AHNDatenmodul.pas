unit AHNDatenmodul;

interface

uses
   SysUtils, Classes, Graphics, GenealogyDataModuleAccess,
  Controls, Forms, Dialogs, DB, BufDataset, sqldb, IBConnection, cmp_SQLTable,
  DBParadoxConnection, FokoDbfReportDataSet, AHW52ChangeEvents,
  AHW52DerivedListContracts, AHW52GraphicSnapshot, AHW52PictureGalleryContracts,
  AHNPersonenDaten, AHNFamilienVerknuepfungVertrag, AHNPlausibilitaetsVertrag,
  AHNPersonenlisteVertrag, AHNExcelVertrag, AHNListenFortschrittVertrag,
  AHNGlobaleSucheVertrag, AHNAdressenVertrag, AHNVerwandtschaftsPruefung,
  AHNVerwandtschaftsQuelle, AHNSicherungStream, AHNSicherungVertrag,
  AHNGedcomExportVertrag, AHW52GedcomExportVertrag;

type
  EFokoDbfDataSetError = FokoDbfReportDataSet.EFokoDbfDataSetError;

 // TSQLQuery = TQuery;
 // TSQLTable = TTable;

  TConfiguredPersonNumberResult = (cpnFound, cpnNotFound, cpnAmbiguous,
    cpnUnavailable);
  TConfiguredPersonNameResult = (cnsFound, cnsNotFound, cnsInvalid,
    cnsUnavailable);
  TNameDay = record
    Name, Day, Month: string;
  end;
  TConfiguredParentKind = (cpFather, cpMother);
  TConfiguredParentResult = (cprFound, cprNoPerson, cprFieldMissing,
    cprNotEntered, cprInvalid, cprNotFound, cprAmbiguous, cprUnavailable);
  TConfiguredParentInfo = record
    Status: TConfiguredParentResult;
    Number: LongInt;
    Surname, GivenNames, Familienname, Beruf, Lebensort, Geburtsort,
      Sterbeort: string;
    BirthYear, BaptismYear, DeathYear, BurialYear: string;
    HasDeathEvent, HasBurialEvent: Boolean;
  end;
  TConfiguredSiblingStatus = (cssAvailable, cssNoPerson, cssInvalidPerson,
    cssAmbiguousPerson, cssUnavailable);
  TConfiguredSibling = record
    Number: LongInt;
    Surname, GivenNames, Familienname, Beruf, Lebensort, Geburtsort,
      Sterbeort: string;
    BirthYear, BaptismYear, DeathYear, BurialYear: string;
    SharedFather, SharedMother: Boolean;
  end;
  TConfiguredSiblings = array of TConfiguredSibling;
  TConfiguredChildrenStatus = (ccsAvailable, ccsNoPerson, ccsInvalidPerson,
    ccsAmbiguousPerson, ccsUnavailable);
  TConfiguredChildFieldStatus = (ccfAvailable, ccfMissing, ccfInvalid);
  TConfiguredChild = record
    Number: LongInt;
    Surname, GivenNames, Familienname, Beruf, Lebensort, Geburtsort,
      Sterbeort: string;
    AsFather, AsMother: Boolean;
    IsAdoptive: Boolean;
    PartnerNumber: LongInt;
    BirthYear, BaptismYear, DeathYear, BurialYear: string;
  end;
  TConfiguredChildren = array of TConfiguredChild;
  TConfiguredPartnershipStatus = (cpsAvailable, cpsNoPerson, cpsInvalidPerson,
    cpsAmbiguousPerson, cpsInvalidTable, cpsUnavailable);
  TConfiguredPartnership = record
    RecordNumber: LongInt;
    PartnerNumber: LongInt;
    PartnerStatus: TConfiguredParentResult;
    Surname, GivenNames, Familienname, Beruf, Lebensort, Geburtsort,
      Sterbeort, Kind, Year: string;
    CivilYear, PartnerBirthYear, PartnerBaptismYear: string;
    PartnerDeathYear, PartnerBurialYear: string;
    PartnerHasDeathEvent, PartnerHasBurialEvent: Boolean;
    KindAvailable, YearAvailable: Boolean;
    CivilYearAvailable: Boolean;
  end;
  TConfiguredPartnerships = array of TConfiguredPartnership;
  TConfiguredRelativeRow = record
    Number: LongInt;
    Column0, Column1, Column2, Column3: string;
    IsPerson: Boolean;
  end;
  TConfiguredRelativeRows = array of TConfiguredRelativeRow;
  TConfiguredPersonListRow = record
    Nummer: LongInt;
    Name, Vornamen, Familienname, AKA, Beruf, Lebensort, Stort: string;
    Gebjahr, Gebmonat, Gebtag: string;
    Gebort: string;
    Taufjahr, Taufmonat, Tauftag: string;
    Taufort: string;
    Stjahr, Begjahr: string;
    IDNR: string;
  end;
  TConfiguredPersonListRows = array of TConfiguredPersonListRow;
  TPersonenlistenPersonRow = record
    Nummer, Vater, Mutter: Integer;
    Name, Vornamen, Geschlecht, Beruf: string;
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Tauftag, Taufmonat, Taufjahr, Taufort: string;
    Sttag, Stmonat, Stjahr, Stort: string;
    Begtag, Begmonat, Begjahr, Begort: string;
    Lebensort: string;
    IDNR, Kistat, Indj, Indm, Indt: string;
  end;
  TPersonenlistenPersonRows = array of TPersonenlistenPersonRow;

  { Legacy class name: TDataModule2 }

  TDataModule2=class(TForm)
    DataSource1: TDataSource;
    Table1: TSQLTable;
    Table2: TSQLTable;
    DataSource2: TDataSource;
    DataSource3: TDataSource;
    Table3: TSQLTable;
    DataSource4: TDataSource;
    Table4: TSQLTable;
    Table4Num: TIntegerField;
    DataSource5: TDataSource;
    Table5: TSQLTable;
    DataSource6: TDataSource;
    Table6: TSQLTable;
    DataSource7: TDataSource;
    Table7: TSQLTable;
    DataSource8: TDataSource;
    Table8: TSQLTable;
    Table9: TSQLTable;
    DataSource9: TDataSource;
    Table10: TSQLTable;
    DataSource10: TDataSource;
    Query1: TSQLQuery;
    Table11: TBufDataset;
    DataSource11: TDataSource;
    Table12: TBufDataset;
    Table13: TSQLTable;
    DataSource12: TDataSource;
    DataSource13: TDataSource;
    Table2Ort: TStringField;
    DataSource14: TDataSource;
    Table14: TSQLTable;
    DataSource15: TDataSource;
    Table15: TSQLTable;
    Table16: TSQLTable;
    DataSource16: TDataSource;
    Table16Nn: TAutoIncField;
    Table16Nummer: TIntegerField;
    Table16Name: TStringField;
    Table16Gebtag: TStringField;
    Table16Gebmonat: TStringField;
    Table16Gebjahr: TStringField;
    Table16Gebort: TStringField;
    Table16Sttag: TStringField;
    Table16Stmonat: TStringField;
    Table16Stjahr: TStringField;
    Table16Stort: TStringField;
    Table16Htag: TStringField;
    Table16Hmonat: TStringField;
    Table16Hjahr: TStringField;
    Table16Hort: TStringField;
    Table16Hname: TStringField;
    Table16Geschlecht: TStringField;
    DataSource17: TDataSource;
    Table17: TSQLTable;
    Table18: TSQLTable;
    DataSource18: TDataSource;
    Table19: TSQLTable;
    DataSource19: TDataSource;
    Table19TX: TStringField;
    Table19ABK: TStringField;
    Table20: TSQLTable;
    DataSource20: TDataSource;
    Table20GV: TStringField;
    Table20MNR: TStringField;
    Table20NAME: TStringField;
    Table20BEKENN: TStringField;
    Table20STAAT: TStringField;
    Table20PLZ_KZ: TStringField;
    Table20ORT: TStringField;
    Table20TER: TStringField;
    Table20MK: TStringField;
    Table20VON: TStringField;
    Table20BIS: TStringField;
    Table20ZTRL: TStringField;
    Table20KORRDAT: TStringField;
    Table20STD: TStringField;
    Table21: TSQLTable;
    DataSource21: TDataSource;
    Table21Name: TStringField;
    Table21Ort: TStringField;
    Table21Zeit: TStringField;
    Table21N: TAutoIncField;
    Table21Bekenn: TStringField;
    Table22: TSQLTable;
    DataSource22: TDataSource;
    Table22No: TStringField;
    Table22Zus: TMemoField;
    Table23: TSQLTable;
    DataSource23: TDataSource;
    DataSource24: TDataSource;
    Table24: TSQLTable;
    DataSource25: TDataSource;
    DataSource26: TDataSource;
    Table25: TSQLTable;
    Table26: TSQLTable;
    Table14Nr: TAutoIncField;
    Table14Zeile: TMemoField;
    Table14Nm: TStringField;
    Table14Nm2: TStringField;
    Table14Nm3: TStringField;
    Table27: TSQLTable;
    DataSource27: TDataSource;
    Table27Nr: TAutoIncField;
    Table27Dsn: TIntegerField;
    Table27Kn: TStringField;
    Table27Namvorn: TStringField;
    Table27Geb: TStringField;
    Table27Sterb: TStringField;
    Table27Kmt: TStringField;
    Table28: TSQLTable;
    DataSource28: TDataSource;
    Table24Pp: TIntegerField;
    Table24Lfdn: TIntegerField;
    Table24Nummer: TIntegerField;
    Table24Kek: TFloatField;
    Table24Gen: TIntegerField;
    Table24Kekr: TFloatField;
    Table24Geschlecht: TStringField;
    Table24Hd: TStringField;
    Table29: TSQLTable;
    DataSource29: TDataSource;
    Table28N: TAutoIncField;
    Table28Nr: TIntegerField;
    Table28Bn: TIntegerField;
    Table28Ep: TIntegerField;
    Table28Elt: TIntegerField;
    Table28Absz: TIntegerField;
    Table28Ord: TIntegerField;
    Table28K: TStringField;
    Table28E: TIntegerField;
    Table30: TSQLTable;
    DataSource30: TDataSource;
    Table30N: TAutoIncField;
    Table30Nr: TIntegerField;
    Table30Bn: TIntegerField;
    Table30Ep: TIntegerField;
    Table30Elt: TIntegerField;
    Table30Absz: TIntegerField;
    Table30Ord: TIntegerField;
    Table30K: TStringField;
    Table30E: TIntegerField;
    Table28Lf: TIntegerField;
    Table31: TSQLTable;
    DataSource31: TDataSource;
    Table31Nummer: TIntegerField;
    Table31Av: TIntegerField;
    Table31Am: TIntegerField;
    Table32: TSQLTable;
    DataSource32: TDataSource;
    Table32N: TAutoIncField;
    Table32Fv: TStringField;
    Table32Fm: TStringField;
    Table32Fk: TStringField;
    Table32Fn: TStringField;
    Table32H: TStringField;
    Table32Ho: TStringField;
    Table32S: TStringField;
    Table32So: TStringField;
    Table32Sch: TStringField;
    Table32Scho: TStringField;
    Table32Vb: TStringField;
    Table32Indj: TStringField;
    Table32Indm: TStringField;
    Table32Hq: TStringField;
    Table32Sq: TStringField;
    Table32Schq: TStringField;
    Table25Z: TAutoIncField;
    Table25N: TIntegerField;
    Table25A: TIntegerField;
    Table32Htz: TStringField;
    Table32Stz: TStringField;
    DataSource33: TDataSource;
    Table33: TSQLTable;
    Table33Typ: TStringField;
    Table33Inh: TMemoField;
    Table26Z: TAutoIncField;
    Table26Nr: TIntegerField;
    Table26Inh: TStringField;
    Table26Inh2: TMemoField;
    Table26Alt: TStringField;
    Table34: TSQLTable;
    DataSource34: TDataSource;
    Table34Ort: TStringField;
    Table34PLZ: TStringField;
    Table34Land: TStringField;
    Table34RegBez: TStringField;
    Table34FOKO_ID: TStringField;
    Table34Bland: TStringField;
    Table34Gde: TStringField;
    Table34Pfr: TStringField;
    Table34Lkr: TStringField;
    Table34Abk: TStringField;
    Table34Lg: TStringField;
    Table34Bg: TStringField;
    Table34Maid: TStringField;
    Table29Quelle: TStringField;
    DataSource35: TDataSource;
    Table35: TBufDataset;
    DataSource36: TDataSource;
    Table36: TSQLTable;
    Table36Nr: TAutoIncField;
    Table36Nm: TIntegerField;
    Table36Prob: TStringField;
    Table36Eh: TStringField;
    Table36Ix: TStringField;
    Table36Nam: TStringField;
    Table36Aus: TIntegerField;
    Table10Numr: TAutoIncField;
    Table10Nummer: TIntegerField;
    Table10Epnum: TIntegerField;
    Table10Htag: TStringField;
    Table10Hmonat: TStringField;
    Table10Hjahr: TStringField;
    Table10Hort: TStringField;
    Table10Trauz: TStringField;
    Table10Satag: TStringField;
    Table10Samonat: TStringField;
    Table10Sajahr: TStringField;
    Table10Saort: TStringField;
    Table10Satrauz: TStringField;
    Table10Verbind: TStringField;
    Table10Schtag: TStringField;
    Table10Schmonat: TStringField;
    Table10Schjahr: TStringField;
    Table10Schort: TStringField;
    Table10Hqu: TStringField;
    Table10Saqu: TStringField;
    Table10Schqu: TStringField;
    Table10Indj: TStringField;
    Table10Indm: TStringField;
    Table5Numr: TAutoIncField;
    Table5Nummer: TIntegerField;
    Table5Epnum: TIntegerField;
    Table5Htag: TStringField;
    Table5Hmonat: TStringField;
    Table5Hjahr: TStringField;
    Table5Hort: TStringField;
    Table5Trauz: TStringField;
    Table5Satag: TStringField;
    Table5Samonat: TStringField;
    Table5Sajahr: TStringField;
    Table5Saort: TStringField;
    Table5Satrauz: TStringField;
    Table5Verbind: TStringField;
    Table5Schtag: TStringField;
    Table5Schmonat: TStringField;
    Table5Schjahr: TStringField;
    Table5Schort: TStringField;
    Table5Hqu: TStringField;
    Table5Saqu: TStringField;
    Table5Schqu: TStringField;
    Table5Indj: TStringField;
    Table5Indm: TStringField;
    Table15Numr: TAutoIncField;
    Table15Nummer: TIntegerField;
    Table15Epnum: TIntegerField;
    Table15Htag: TStringField;
    Table15Hmonat: TStringField;
    Table15Hjahr: TStringField;
    Table15Hort: TStringField;
    Table15Trauz: TStringField;
    Table15Satag: TStringField;
    Table15Samonat: TStringField;
    Table15Sajahr: TStringField;
    Table15Saort: TStringField;
    Table15Satrauz: TStringField;
    Table15Verbind: TStringField;
    Table15Schtag: TStringField;
    Table15Schmonat: TStringField;
    Table15Schjahr: TStringField;
    Table15Schort: TStringField;
    Table15Hqu: TStringField;
    Table15Saqu: TStringField;
    Table15Schqu: TStringField;
    Table15Indj: TStringField;
    Table15Indm: TStringField;
    Table18Numr: TAutoIncField;
    Table18Nummer: TIntegerField;
    Table18Epnum: TIntegerField;
    Table18Htag: TStringField;
    Table18Hmonat: TStringField;
    Table18Hjahr: TStringField;
    Table18Hort: TStringField;
    Table18Trauz: TStringField;
    Table18Satag: TStringField;
    Table18Samonat: TStringField;
    Table18Sajahr: TStringField;
    Table18Saort: TStringField;
    Table18Satrauz: TStringField;
    Table18Verbind: TStringField;
    Table18Schtag: TStringField;
    Table18Schmonat: TStringField;
    Table18Schjahr: TStringField;
    Table18Schort: TStringField;
    Table18Hqu: TStringField;
    Table18Saqu: TStringField;
    Table18Schqu: TStringField;
    Table18Indj: TStringField;
    Table18Indm: TStringField;
    Table37: TBufDataset;
    DataSource37: TDataSource;
    DataSource38: TDataSource;
    Table38: TSQLTable;
    Table1Nummer: TIntegerField;
    Table1Vater: TIntegerField;
    Table1Mutter: TIntegerField;
    Table1Name: TStringField;
    Table1Vornamen: TStringField;
    Table1Geschlecht: TStringField;
    Table1Religion: TStringField;
    Table1Beruf: TStringField;
    Table1Gebtag: TStringField;
    Table1Gebmonat: TStringField;
    Table1Gebjahr: TStringField;
    Table1Gebort: TStringField;
    Table1Tauftag: TStringField;
    Table1Taufmonat: TStringField;
    Table1Taufjahr: TStringField;
    Table1Taufort: TStringField;
    Table1Taufpat: TStringField;
    Table1Lebensort: TStringField;
    Table1Sttag: TStringField;
    Table1Stmonat: TStringField;
    Table1Stjahr: TStringField;
    Table1Stort: TStringField;
    Table1Todesurs: TStringField;
    Table1Begtag: TStringField;
    Table1Begmonat: TStringField;
    Table1Begjahr: TStringField;
    Table1Begort: TStringField;
    Table1Quelleg: TStringField;
    Table1Quellet: TStringField;
    Table1Quelles: TStringField;
    Table1Quelleb: TStringField;
    Table1Kommentar: TMemoField;
    Table1Lebt: TStringField;
    Table1Bild: TGraphicField;
    Table1Namex: TStringField;
    Table1IDNR: TStringField;
    Table1Kistat: TStringField;
    Table1Hausname: TStringField;
    Table1Adr1: TStringField;
    Table1Adr2: TStringField;
    Table1PLZ: TStringField;
    Table1Ort: TStringField;
    Table1Adrzus: TStringField;
    Table1Indj: TStringField;
    Table1Indm: TStringField;
    Table1Indt: TStringField;
    Table1Alter: TStringField;
    Table1Tel: TStringField;
    Table1Ema: TStringField;
    Table1Ur: TStringField;
    Table1Quelle: TStringField;
    Table1Rufname: TStringField;
    Table3Nummer: TIntegerField;
    Table3Vater: TIntegerField;
    Table3Mutter: TIntegerField;
    Table3Name: TStringField;
    Table3Vornamen: TStringField;
    Table3Geschlecht: TStringField;
    Table3Religion: TStringField;
    Table3Beruf: TStringField;
    Table3Gebtag: TStringField;
    Table3Gebmonat: TStringField;
    Table3Gebjahr: TStringField;
    Table3Gebort: TStringField;
    Table3Tauftag: TStringField;
    Table3Taufmonat: TStringField;
    Table3Taufjahr: TStringField;
    Table3Taufort: TStringField;
    Table3Taufpat: TStringField;
    Table3Lebensort: TStringField;
    Table3Sttag: TStringField;
    Table3Stmonat: TStringField;
    Table3Stjahr: TStringField;
    Table3Stort: TStringField;
    Table3Todesurs: TStringField;
    Table3Begtag: TStringField;
    Table3Begmonat: TStringField;
    Table3Begjahr: TStringField;
    Table3Begort: TStringField;
    Table3Quelleg: TStringField;
    Table3Quellet: TStringField;
    Table3Quelles: TStringField;
    Table3Quelleb: TStringField;
    Table3Kommentar: TMemoField;
    Table3Lebt: TStringField;
    Table3Bild: TGraphicField;
    Table3Namex: TStringField;
    Table3IDNR: TStringField;
    Table3Kistat: TStringField;
    Table3Hausname: TStringField;
    Table3Adr1: TStringField;
    Table3Adr2: TStringField;
    Table3PLZ: TStringField;
    Table3Ort: TStringField;
    Table3Adrzus: TStringField;
    Table3Indj: TStringField;
    Table3Indm: TStringField;
    Table3Indt: TStringField;
    Table3Alter: TStringField;
    Table3Tel: TStringField;
    Table3Ema: TStringField;
    Table3Ur: TStringField;
    Table3Quelle: TStringField;
    Table3Rufname: TStringField;
    Table6Nummer: TIntegerField;
    Table6Vater: TIntegerField;
    Table6Mutter: TIntegerField;
    Table6Name: TStringField;
    Table6Vornamen: TStringField;
    Table6Geschlecht: TStringField;
    Table6Religion: TStringField;
    Table6Beruf: TStringField;
    Table6Gebtag: TStringField;
    Table6Gebmonat: TStringField;
    Table6Gebjahr: TStringField;
    Table6Gebort: TStringField;
    Table6Tauftag: TStringField;
    Table6Taufmonat: TStringField;
    Table6Taufjahr: TStringField;
    Table6Taufort: TStringField;
    Table6Taufpat: TStringField;
    Table6Lebensort: TStringField;
    Table6Sttag: TStringField;
    Table6Stmonat: TStringField;
    Table6Stjahr: TStringField;
    Table6Stort: TStringField;
    Table6Todesurs: TStringField;
    Table6Begtag: TStringField;
    Table6Begmonat: TStringField;
    Table6Begjahr: TStringField;
    Table6Begort: TStringField;
    Table6Quelleg: TStringField;
    Table6Quellet: TStringField;
    Table6Quelles: TStringField;
    Table6Quelleb: TStringField;
    Table6Kommentar: TMemoField;
    Table6Lebt: TStringField;
    Table6Bild: TGraphicField;
    Table6Namex: TStringField;
    Table6IDNR: TStringField;
    Table6Kistat: TStringField;
    Table6Hausname: TStringField;
    Table6Adr1: TStringField;
    Table6Adr2: TStringField;
    Table6PLZ: TStringField;
    Table6Ort: TStringField;
    Table6Adrzus: TStringField;
    Table6Indj: TStringField;
    Table6Indm: TStringField;
    Table6Indt: TStringField;
    Table6Alter: TStringField;
    Table6Tel: TStringField;
    Table6Ema: TStringField;
    Table6Ur: TStringField;
    Table6Quelle: TStringField;
    Table6Rufname: TStringField;
    Table8Nummer: TIntegerField;
    Table8Vater: TIntegerField;
    Table8Mutter: TIntegerField;
    Table8Name: TStringField;
    Table8Vornamen: TStringField;
    Table8Geschlecht: TStringField;
    Table8Religion: TStringField;
    Table8Beruf: TStringField;
    Table8Gebtag: TStringField;
    Table8Gebmonat: TStringField;
    Table8Gebjahr: TStringField;
    Table8Gebort: TStringField;
    Table8Tauftag: TStringField;
    Table8Taufmonat: TStringField;
    Table8Taufjahr: TStringField;
    Table8Taufort: TStringField;
    Table8Taufpat: TStringField;
    Table8Lebensort: TStringField;
    Table8Sttag: TStringField;
    Table8Stmonat: TStringField;
    Table8Stjahr: TStringField;
    Table8Stort: TStringField;
    Table8Todesurs: TStringField;
    Table8Begtag: TStringField;
    Table8Begmonat: TStringField;
    Table8Begjahr: TStringField;
    Table8Begort: TStringField;
    Table8Quelleg: TStringField;
    Table8Quellet: TStringField;
    Table8Quelles: TStringField;
    Table8Quelleb: TStringField;
    Table8Kommentar: TMemoField;
    Table8Lebt: TStringField;
    Table8Bild: TGraphicField;
    Table8Namex: TStringField;
    Table8IDNR: TStringField;
    Table8Kistat: TStringField;
    Table8Hausname: TStringField;
    Table8Adr1: TStringField;
    Table8Adr2: TStringField;
    Table8PLZ: TStringField;
    Table8Ort: TStringField;
    Table8Adrzus: TStringField;
    Table8Indj: TStringField;
    Table8Indm: TStringField;
    Table8Indt: TStringField;
    Table8Alter: TStringField;
    Table8Tel: TStringField;
    Table8Ema: TStringField;
    Table8Ur: TStringField;
    Table8Quelle: TStringField;
    Table8Rufname: TStringField;
    Table9Nummer: TIntegerField;
    Table9Vater: TIntegerField;
    Table9Mutter: TIntegerField;
    Table9Name: TStringField;
    Table9Vornamen: TStringField;
    Table9Geschlecht: TStringField;
    Table9Religion: TStringField;
    Table9Beruf: TStringField;
    Table9Gebtag: TStringField;
    Table9Gebmonat: TStringField;
    Table9Gebjahr: TStringField;
    Table9Gebort: TStringField;
    Table9Tauftag: TStringField;
    Table9Taufmonat: TStringField;
    Table9Taufjahr: TStringField;
    Table9Taufort: TStringField;
    Table9Taufpat: TStringField;
    Table9Lebensort: TStringField;
    Table9Sttag: TStringField;
    Table9Stmonat: TStringField;
    Table9Stjahr: TStringField;
    Table9Stort: TStringField;
    Table9Todesurs: TStringField;
    Table9Begtag: TStringField;
    Table9Begmonat: TStringField;
    Table9Begjahr: TStringField;
    Table9Begort: TStringField;
    Table9Quelleg: TStringField;
    Table9Quellet: TStringField;
    Table9Quelles: TStringField;
    Table9Quelleb: TStringField;
    Table9Kommentar: TMemoField;
    Table9Lebt: TStringField;
    Table9Bild: TGraphicField;
    Table9Namex: TStringField;
    Table9IDNR: TStringField;
    Table9Kistat: TStringField;
    Table9Hausname: TStringField;
    Table9Adr1: TStringField;
    Table9Adr2: TStringField;
    Table9PLZ: TStringField;
    Table9Ort: TStringField;
    Table9Adrzus: TStringField;
    Table9Indj: TStringField;
    Table9Indm: TStringField;
    Table9Indt: TStringField;
    Table9Alter: TStringField;
    Table9Tel: TStringField;
    Table9Ema: TStringField;
    Table9Ur: TStringField;
    Table9Quelle: TStringField;
    Table9Rufname: TStringField;
    Table17Nummer: TIntegerField;
    Table17Vater: TIntegerField;
    Table17Mutter: TIntegerField;
    Table17Name: TStringField;
    Table17Vornamen: TStringField;
    Table17Geschlecht: TStringField;
    Table17Religion: TStringField;
    Table17Beruf: TStringField;
    Table17Gebtag: TStringField;
    Table17Gebmonat: TStringField;
    Table17Gebjahr: TStringField;
    Table17Gebort: TStringField;
    Table17Tauftag: TStringField;
    Table17Taufmonat: TStringField;
    Table17Taufjahr: TStringField;
    Table17Taufort: TStringField;
    Table17Taufpat: TStringField;
    Table17Lebensort: TStringField;
    Table17Sttag: TStringField;
    Table17Stmonat: TStringField;
    Table17Stjahr: TStringField;
    Table17Stort: TStringField;
    Table17Todesurs: TStringField;
    Table17Begtag: TStringField;
    Table17Begmonat: TStringField;
    Table17Begjahr: TStringField;
    Table17Begort: TStringField;
    Table17Quelleg: TStringField;
    Table17Quellet: TStringField;
    Table17Quelles: TStringField;
    Table17Quelleb: TStringField;
    Table17Kommentar: TMemoField;
    Table17Lebt: TStringField;
    Table17Bild: TGraphicField;
    Table17Namex: TStringField;
    Table17IDNR: TStringField;
    Table17Kistat: TStringField;
    Table17Hausname: TStringField;
    Table17Adr1: TStringField;
    Table17Adr2: TStringField;
    Table17PLZ: TStringField;
    Table17Ort: TStringField;
    Table17Adrzus: TStringField;
    Table17Indj: TStringField;
    Table17Indm: TStringField;
    Table17Indt: TStringField;
    Table17Alter: TStringField;
    Table17Tel: TStringField;
    Table17Ema: TStringField;
    Table17Ur: TStringField;
    Table17Quelle: TStringField;
    Table17Rufname: TStringField;
    Table38N: TAutoIncField;
    Table38Titel: TStringField;
    Table38Abk: TStringField;
    Table38Ereig: TStringField;
    Table38Von: TStringField;
    Table38Bis: TStringField;
    Table38Standort: TStringField;
    Table38Publ: TMemoField;
    Table38Rep: TStringField;
    Table38Bem: TMemoField;
    Table38Bestand: TStringField;
    Table38Med: TStringField;
    Table13Ort: TStringField;
    Table13PLZ: TStringField;
    Table13Land: TStringField;
    Table13RegBez: TStringField;
    Table13Gov: TStringField;
    Table13Bland: TStringField;
    Table13Gde: TStringField;
    Table13Pfr: TStringField;
    Table13Lkr: TStringField;
    Table13Abk: TStringField;
    Table13Lg: TStringField;
    Table13Bg: TStringField;
    Table13Maid: TStringField;
    Table7Nummer: TIntegerField;
    Table7Vater: TIntegerField;
    Table7Mutter: TIntegerField;
    Table7Name: TStringField;
    Table7Vornamen: TStringField;
    Table7Geschlecht: TStringField;
    Table7Religion: TStringField;
    Table7Beruf: TStringField;
    Table7Gebtag: TStringField;
    Table7Gebmonat: TStringField;
    Table7Gebjahr: TStringField;
    Table7Gebort: TStringField;
    Table7Tauftag: TStringField;
    Table7Taufmonat: TStringField;
    Table7Taufjahr: TStringField;
    Table7Taufort: TStringField;
    Table7Taufpat: TStringField;
    Table7Lebensort: TStringField;
    Table7Sttag: TStringField;
    Table7Stmonat: TStringField;
    Table7Stjahr: TStringField;
    Table7Stort: TStringField;
    Table7Todesurs: TStringField;
    Table7Begtag: TStringField;
    Table7Begmonat: TStringField;
    Table7Begjahr: TStringField;
    Table7Begort: TStringField;
    Table7Quelleg: TStringField;
    Table7Quellet: TStringField;
    Table7Quelles: TStringField;
    Table7Quelleb: TStringField;
    Table7Kommentar: TMemoField;
    Table7Lebt: TStringField;
    Table7Bild: TGraphicField;
    Table7Namex: TStringField;
    Table7IDNR: TStringField;
    Table7Kistat: TStringField;
    Table7Hausname: TStringField;
    Table7Adr1: TStringField;
    Table7Adr2: TStringField;
    Table7PLZ: TStringField;
    Table7Ort: TStringField;
    Table7Adrzus: TStringField;
    Table7Indj: TStringField;
    Table7Indm: TStringField;
    Table7Indt: TStringField;
    Table7Alter: TStringField;
    Table7Tel: TStringField;
    Table7Ema: TStringField;
    Table7Ur: TStringField;
    Table7Quelle: TStringField;
    Table7Rufname: TStringField;
    procedure _PROC_00533514(Sender : TObject);
  private
    FParadoxConnection: TDBParadoxConnection;
    FParadoxTransaction: TSQLTransaction;
    FConfiguredSelectionQuery: TSQLQuery;
    FConfiguredSelectionSource: TDataSource;
    FConfiguredSelectionSearchActive: Boolean;
    FConfiguredFilteredDataset: TBufDataset;
    FConfiguredPersonFilterArt: TPersonenFilterArt;
    FConfiguredPersonFilterWert: string;
    FConfiguredListDataset: TBufDataset;
    FConfiguredListSource: TDataSource;
    FConfiguredListSortField: string;
    FConfiguredListSortDescending: Boolean;
    FGlobaleSucheErgebnisse: TGlobaleSucheErgebnisse;
    FGlobaleSucheDataset: TBufDataset;
    FConfiguredTenantWritable: Boolean;
    FPersonenEntwurfVaterNachnameUebernehmen: Boolean;
    FDataAccessGeneration: QWord;
    FDataAccessGenerationExhausted: Boolean;
    FPreviewPersonQuery, FPreviewMarriageQuery,
      FPreviewSourceQuery: TSQLQuery;
    FBerichtsZeilen: TStringList;
    FGedcomOrte: TAHW52GedcomExportOrte;
    FGedcomQuellen: TAHW52GedcomExportQuellen;
    FGedcomOrtSatznummer: Integer;
    FPersonenlistenAktuell: TPersonenlistenPersonRow;
    FSurnameChanges: TAHW52ChangeEvents;
    FProfessionChanges, FHouseNameChanges: TAHW52ChangeEvents;
    FDerivedListsValid: Boolean;
    FChildrenCacheValid: Boolean;
    FChildrenCachePerson: LongInt;
    FChildrenCacheFather, FChildrenCacheMother: TConfiguredChildFieldStatus;
    FChildrenCacheChildren: TConfiguredChildren;
    FChildrenCacheAmbiguous: Boolean;
    FChildrenCacheStatus: TConfiguredChildrenStatus;
    FPartnershipCacheValid: Boolean;
    FPartnershipCachePerson: LongInt;
    FPartnershipCacheRows: TConfiguredPartnerships;
    FPartnershipCacheStatus: TConfiguredPartnershipStatus;
    FParentCacheValid: Boolean;
    FParentCachePerson: LongInt;
    FParentCacheFather, FParentCacheMother: TConfiguredParentInfo;
    FDerivedCacheStampValid: Boolean;
    FDerivedCacheAWDStamp, FDerivedCacheMRGStamp: Int64;
    FDerivedConnection: TSQLConnection;
    FDerivedTransaction: TSQLTransaction;
    FDerivedPersonTable: string;
    FLeerlaufGeschlossen: Boolean;
    FLeerlaufZustaende: TList;
    FLeerlaufFehler: string;
    function EnsureConfiguredConnection: Boolean;
    function SicherungsPersonTable: string;
    function SicherungsMarriageTable: string;
    function SicherungsAdoptionTable: string;
    function SicherungsPlaceTable: string;
    function SicherungsSourceTable: string;
    function SicherungsReserveTable: string;
    function OpenSicherungsQuery(const ATableName, AOrderBy: string): TSQLQuery;
    procedure InvalidateAfterSicherung;
    function GetDataAccessGenerationAvailable: Boolean;
    class procedure CopyTextFieldValues(ADataSet: TDataSet; AValues: TStrings;
      const AFieldName, ADescription: string); static;
    procedure EnsureDerivedLists;
    procedure ApplyListChange(ADataSet: TBufDataset; const AFieldName,
      AOldValue, ANewValue: string);
    function ListChanges(AKind: TAHW52DerivedListKind;
      ACreate: Boolean): TAHW52ChangeEvents;
    procedure RenameConfiguredListValue(AKind: TAHW52DerivedListKind;
      const AOldValue, ANewValue: string);
    procedure ValidateMarriageSchema(DataSet: TDataSet);
    procedure AppendMarriageRecord(Query: TSQLQuery; const TableName: string;
      const PersonNumber, PartnerNumber: Integer;
      const Details: TMarriageDetails);
    function LeseEinzelpersonenWert(AWert: TEinzelpersonenWert): string;
    function ActiveConfiguredBrowseDataSet: TDataSet;
    function ResolveConfiguredSelectionDataSet(ASource: TDataSource;
      out ADataSet: TDataSet): Boolean;
    procedure RebuildConfiguredFilteredDataset;
    procedure ApplyConfiguredPersonFilter(APreserveNumber: LongInt);
    function SucheInAktiverPersonenliste(const AFieldName, AWert: string): Boolean;
    function ConfiguredFilterFieldName(AArt: TPersonenFilterArt): string;
    function ConfiguredPersonRowMatches(ADataSet: TDataSet): Boolean;
    function ConfiguredDerivedCachesCurrent: Boolean;
    procedure AktualisiereGlobaleSucheDataset;
  protected
    procedure NotifySurnamesChanged;
  public
    destructor Destroy; override;
    class function OpenFokoReportData(const AFileName: string): TDataSet; static;
    class function OpenFokoEditorData(const AFileName: string): TDataSet; static;
    class function CanWriteFokoFile(const AFileName: string): Boolean; static;
    class procedure DeleteFokoRow(const AFileName: string;
      ARecordNumber: Integer); static;
    procedure SchreibeSicherung(const AZielDatei: string;
      AFortschritt: TListenFortschritt = nil);
    procedure SchreibeSicherungsPersonen(ASchreiber: TSicherungsSchreiber;
      var ALaufnummer: Integer; AFortschritt: TListenFortschritt;
      AVorbereiten: TSicherungsKommentarVorbereiten;
      AKommentar: TSicherungsKommentarZeilen);
    procedure SchreibeSicherungsNachtabellen(ASchreiber: TSicherungsSchreiber;
      var ALaufnummer: Integer; AFortschritt: TListenFortschritt);
    procedure WiederherstellenAusSicherung(const ADateiname: string;
      AFortschritt: TListenFortschritt = nil;
      AStatus: TSicherungsStatus = nil);
    function SchliesseTabellenLeerlauf: Boolean;
    function OeffneTabellenLeerlauf: Boolean;
    function TabellenLeerlaufGeschlossen: Boolean;
    function LeerlaufFehler: string;
    class procedure CopySourceTitles(ADataSet: TDataSet; AValues: TStrings); static;
    procedure ReadConfiguredSourceTitles(AValues: TStrings);
    procedure ReadConfiguredFokoAssociations(AValues: TStrings);
    class procedure CopySurnames(ADataSet: TDataSet; AValues: TStrings); static;
    procedure ReadConfiguredSurnames(AValues: TStrings);
    procedure ReadConfiguredProfessions(AValues: TStrings);
    procedure ReadConfiguredHouseNames(AValues: TStrings);
    procedure ReadConfiguredPlaces(AValues: TStrings);
    procedure ReadConfiguredPlaceSuggestions(AValues: TStrings);
    procedure LeseOrtsliste(AWerte: TStrings);
    procedure PositioniereListenort(const AOrt: string);
    function LeseOrtDetails(const AOrt: string;
      out ADetails: TAHW52OrtDetails): Boolean;
    function CanEditConfiguredPlaces: Boolean;
    procedure SpeichereOrt(const AAlterName, ANeuerName: string;
      const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
      AAktuellePersonNummer: LongInt);
    procedure RefreshConfiguredDerivedLists;
    function PrepareNameDays: Integer;
    function ReadNameDay(ANumber: Integer): TNameDay;
    function CanRenameConfiguredSurname: Boolean;
    procedure RenameConfiguredSurname(const AOldName, ANewName: string);
    procedure RenameConfiguredProfession(const AOldValue, ANewValue: string);
    procedure RenameConfiguredHouseName(const AOldValue, ANewValue: string);
    procedure SubscribeListChanged(AKind: TAHW52DerivedListKind;
      AHandler: TNotifyEvent);
    procedure UnsubscribeListChanged(AKind: TAHW52DerivedListKind;
      AHandler: TNotifyEvent);
    procedure SubscribeSurnamesChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeSurnamesChanged(AHandler: TNotifyEvent);
    class function PrepareConfiguredTenant(AOwner: TComponent;
      const ADataDirectory: string): TDataModule2; static;
    class function PrepareConfiguredTenantWithSelection(AOwner: TComponent;
      const ADataDirectory: string): TDataModule2; static;
    class function PrepareConfiguredTenantWithTableCheck(AOwner: TComponent;
      const ADataDirectory: string): TDataModule2; static;
    procedure InitializeDataAccess; overload;
    procedure InitializeDataAccess(const ADataDirectory: string); overload;
    procedure InitializeReadOnlyPersonSelection(const ADataDirectory: string);
    function OpenConfiguredPersonSelection: TDataSource;
    function IsConfiguredPersonSelection(ASource: TDataSource): Boolean;
    function OpenConfiguredPersonList: TDataSource;
    function IsConfiguredPersonList(ASource: TDataSource): Boolean;
    procedure RefreshConfiguredPersonList(ASource: TDataSource);
    procedure SortConfiguredPersonList(ASource: TDataSource;
      const AFieldName: string; ADescending: Boolean);
    procedure ReloadConfiguredPersonList;
    procedure InvalidateConfiguredDerivedCaches;
    procedure InvalidateConfiguredChildrenCache;
    procedure InvalidateConfiguredPartnershipCache;
    procedure InvalidateConfiguredParentCache;
    procedure ValidateConfiguredPersonBrowseQuery(AQuery: TDataSet);
    function ResolveConfiguredPersonBrowseQuery(ASource: TDataSource;
      out AQuery: TDataSet): Boolean;
    function IsConfiguredTenantWritable: Boolean;
    function ReadOnlyPersonSelectionDirectory: string;
    function ReadConfiguredPersonPictures(
      APersonNumber: LongInt): TAHW52PictureImages;
    function ReadConfiguredPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
    function AddConfiguredPersonPicture(APersonNumber: LongInt;
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveConfiguredPersonPicture(APersonNumber: LongInt;
      ASlot: Integer): TAHW52PictureWriteResult;
    function HasConfiguredPictures: Boolean;
    function ConvertConfiguredBmpToJpeg(
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveAllConfiguredPictures(
      const AArchiveFolderName: string): TAHW52PictureBatchResult;
    function ImportConfiguredPictures(
      const ASourceDirectory: string): TAHW52PictureBatchResult;
    function CanWriteConfiguredPerson: Boolean;
    function CanWriteConfiguredPartnership: Boolean;
    procedure SaveConfiguredPartnership(ASource: TDataSource;
      AGeneration: QWord; ARecordNumber, APersonNumber, APartnerNumber: LongInt;
      const AExpected, ADetails: TMarriageDetails);
    function CommitConfiguredPersonDraft(ASource: TDataSource;
      AGeneration: QWord; ABezugspersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const ABezugspersonGeschlecht: string;
      AVaterNummer, AMutterNummer, APartnerNummer: Integer;
      const ADaten: TPersonenEntwurfDaten): LongInt;
    { Interne Datenmodul-Operation; die UI kennt nur den Entwurfsvertrag. }
    procedure WriteMarriagePair(const PersonNumber, PartnerNumber: Integer;
      const Details: TMarriageDetails);
    procedure TrenneConfiguredFamilienbeziehung(ASource: TDataSource;
      AGeneration: QWord; ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);
    procedure VerbindeConfiguredFamilienperson(ASource: TDataSource;
      AGeneration: QWord; ABezug, AZiel: LongInt;
      AArt: TFamilienVerknuepfung);
    procedure EntferneConfiguredBiologischeEltern(ASource: TDataSource;
      AGeneration: QWord; ANumber: LongInt);
    procedure LoescheConfiguredPerson(ASource: TDataSource;
      AGeneration: QWord; APersonNumber: LongInt);
    procedure AktualisiereConfiguredIDs(ASource: TDataSource; AGeneration: QWord;
      AAktion: TIDNummernAktion; AFortschritt: TListenFortschritt;
      ARegel: TIDNummernRegel);
    procedure OrdneConfiguredEhenUndKinder(ASource: TDataSource;
      AGeneration: QWord; AFortschritt: TListenFortschritt;
      const ARegeln: TFamiliennummerierungsRegeln);
    function PruefeConfiguredPlausibilitaet(
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln): Integer;
    function PersonenlistenAnzahl: Integer;
    function BereitePersonenlistenScanVor: Integer;
    procedure SchliessePersonenlistenScan(APersonenNummer: Integer);
    procedure ScannePersonenliste(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
      AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
      const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
      out ARasterZeilen: TPersonenlistenRaster);
    function BerichtZeilenAnzahl: Integer;
    procedure LeseBerichtZeilen(AValues: TStrings);
    function OrtslistenPersonenAnzahl: Integer;
    function SammleOrtsliste(const ANameOderOrt: string;
      AAllePersonen, AOrtsliste: Boolean): TStringList;
    procedure SchreibeOrtsliste(AOrte: TStrings);
    procedure SchreibeExcelExport(const ADateiname: string;
      AFortschritt: TListenFortschritt);
    function SuchePersonFuerFilter(AArt: TPersonenFilterArt;
      const AWert: string): Boolean;
    procedure SetzePersonenfilter(AArt: TPersonenFilterArt;
      const AWert: string);
    procedure FilterAus;
    procedure SetzeDatenschutzfilter(AJahr: Integer);
    function AktivePersonenfilterArt: TPersonenFilterArt;
    function AktivePersonenfilterWert: string;
    function SucheHausnamen(const AName: string): Boolean;
    procedure PositionierePerson(ANummer: Integer);
    procedure SetzeHausnamenfilter(const AName: string);
    function BereiteNichtverknuepfteBeziehungenVor: Integer;
    procedure PositionierePersonenFuerBeziehungssuche;
    procedure SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
      APerson: TBeziehungsPersonEmpfaenger);
    procedure StellePersonNachBeziehungssucheWieder(ANummer: Integer);
    function AktuellePersonNummer: LongInt;
    procedure BereitePartnersucheVor;
    procedure DurchlaufePartnersuche(const AName, AVorname: string;
      AEmpfaenger: TPartnersucheEmpfaenger;
      AMannPruefen: TPartnersucheMannPruefen;
      AVornamePruefen: TPartnersucheVornamePruefen);
    procedure SchliessePartnersucheAb(ANummer: Integer);
    function FuehreGlobaleSucheAus(
      const AAuftrag: TGlobaleSucheAuftrag): Integer;
    function GlobaleSuchergebnisseAnzahl: Integer;
    procedure LeseGlobaleSuchergebnisse(
      out AErgebnisse: TGlobaleSucheErgebnisse);
    function GlobaleSuchergebnisseDaten: TDataSet;
    procedure OeffneGlobaleSuchergebnisse;
    procedure SchreibeGlobaleSucheExport(const ADateiname: string);
    function SchreibeAdressenExport(const ADateiname: string; AJahr: Integer;
      AFortschritt: TAdressenExportFortschritt): Integer;
    function BereiteIDAktualisierungVor: Integer;
    procedure AktualisiereIDs(AAktion: TIDNummernAktion;
      AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
    procedure StellePersonNachIDAktualisierungWieder(ANummer: Integer);
    procedure OrdneEhenUndKinder(AFortschritt: TListenFortschritt;
      const ARegeln: TFamiliennummerierungsRegeln);
    procedure ReloadConfiguredPersonSelection(ASource: TDataSource);
    function LeseVerwandtschaftAnzeigePerson(ANummer: Integer;
      out APerson: TVerwandtschaftAnzeigePerson): Boolean;
    function VerwandtschaftspersonenAnzahl: Integer;
    function SindBlutsverwandt(AErste, AZweite: Integer): Boolean;
    function LadeVerwandtschaftsPersonen: TAHW52VerwandtschaftsPersonen;
    function LadeVerwandtschaftsEhen: TAHW52VerwandtschaftsEhen;
    procedure SucheAuswahlNummer(ANummer: Integer);
    procedure SucheAuswahlNamen(const AIndex, AName, AVorname: string);
    property PersonenEntwurfVaterNachnameUebernehmen: Boolean
      read FPersonenEntwurfVaterNachnameUebernehmen
      write FPersonenEntwurfVaterNachnameUebernehmen;
    procedure RefreshConfiguredPersonSelection(ASource: TDataSource;
      ANumber: LongInt);
    function SelectConfiguredPersonNumber(ASource: TDataSource;
      ANumber: LongInt): TConfiguredPersonNumberResult;
    function SelectConfiguredPersonName(ASource: TDataSource;
      const ASurname, AGivenNames: string; ANext: Boolean): TConfiguredPersonNameResult;
    function SelectConfiguredParent(ASource: TDataSource;
      AParent: TConfiguredParentKind): TConfiguredParentResult;
    procedure GetConfiguredParentDetails(ASource: TDataSource;
      out AFather, AMother: TConfiguredParentInfo);
    function GetConfiguredAdoptiveParents(ASource: TDataSource;
      out AFather, AMother: TConfiguredParentInfo): TConfiguredParentResult;
    function GetConfiguredSiblings(ASource: TDataSource;
      out AFather, AMother: TConfiguredParentResult;
      out ASiblings: TConfiguredSiblings;
      out AAmbiguousRows: Boolean): TConfiguredSiblingStatus;
    function GetConfiguredChildren(ASource: TDataSource;
      out AFatherField, AMotherField: TConfiguredChildFieldStatus;
      out AChildren: TConfiguredChildren;
      out AAmbiguousRows: Boolean): TConfiguredChildrenStatus;
    function GetConfiguredPartnerships(ASource: TDataSource;
      out APartnerships: TConfiguredPartnerships): TConfiguredPartnershipStatus;
    function GetConfiguredRelatives(ASource: TDataSource; AMale: Boolean;
      out ARows: TConfiguredRelativeRows): TConfiguredParentResult;
    procedure ReadConfiguredGraphicSnapshot(ASource: TDataSource;
      out APeople: TAHW52GraphicPeople;
      out AMarriages: TAHW52GraphicMarriages);
    function ReadConfiguredGedcomDaten(
      out APersonen: TAHW52GedcomExportPersonen;
      out AEhen: TAHW52GedcomExportEhen;
      out AOrte: TAHW52GedcomExportOrte;
      out AQuellen: TAHW52GedcomExportQuellen;
      out AAdoptionen: TAHW52GedcomExportAdoptionen): Boolean;
    function GedcomQuellenAnzahl: Integer;
    function GedcomNamensHinweis(const AZeichen: string): string;
    function SucheGedcomQuellentitel(const ATitel: AnsiString;
      out ASatznummer: Integer): Boolean;
    function SucheGedcomEreignisOrt(const AOrt: AnsiString): Boolean;
    function LeseGedcomEreignisOrt: TGedcomEreignisOrt;
    function GedcomEreignisOrtSatznummer: Integer;
    function LeseGedcomExportOrt(ASatznummer: Integer): TGedcomExportOrt;
    function LeseGedcomExportQuelle(ASatznummer: Integer): TGedcomExportQuelle;
    procedure CloseDataAccess;
    property DataAccessGeneration: QWord read FDataAccessGeneration;
    property DataAccessGenerationAvailable: Boolean
      read GetDataAccessGenerationAvailable;
    property PreviewPersonQuery: TSQLQuery read FPreviewPersonQuery;
    property PreviewMarriageQuery: TSQLQuery read FPreviewMarriageQuery;
    property PreviewSourceQuery: TSQLQuery read FPreviewSourceQuery;
  end ;

  TGenealogyTenantSession = class
  private
    FActiveDataModule: TDataModule2;
  public
    destructor Destroy; override;
    function PrepareReadOnlyTenant(
      const ADataDirectory: string): TDataModule2;
    procedure ActivatePreparedTenant(var Candidate: TDataModule2);
    { Borrowed reference: never free it or pass it as an activation candidate. }
    property ActiveDataModule: TDataModule2 read FActiveDataModule;
  end;

var
  DataModule2: TDataModule2;
  GlobalVar_0061DF0C: LongInt;

function CreateGenealogyDataModuleAdapter(
  ADataModule: TDataModule2): IGenealogyDataModule;
function CreateTemporaryDataModuleAdapter(
  ADataModule: TDataModule2): ITemporaryDataModule;
function CreateConfiguredPictureDataModuleAdapter(
  ADataModule: TDataModule2): IAHW52PictureGalleryRepository;

implementation

uses LazUTF8, Generics.Collections, Variants, AHW52SurnameRenameSQL, AHW52NameDays,
  AHW52PictureGalleryRepository, AHW52MarriageWriter, AHW52SourceRegistryWriter,
  AHW52PersonDraft, AHW52PersonDraftWriter, AHW52FamilyRelationWriter,
  AHW52PersonIdWriter, AHW52FamilyOrderWriter, AHW52OrtWriter, AHNGlobaleSucheModell,
  AHNAdressenExport, AHNVerwandtschaftsPruefDienst,
  AHNDatenmodulUIStrings, AHNDatenmodulTechnischeStrings,
  AHNExcelExport, AHNSicherungFormat, AHNTabellenLeerlauf,
  AHNVirtuelleFelder, AHNFamilienname, AHNPersonenBezeichnung,
  AHNGedcomExportModell, LConvEncoding,
  DBParadoxComparator, DBParadoxRecordEncoder, DBParadoxTableFileBuilder,
  DBParadoxIntl850Comparator, DBParadoxIntlDriversComparator,
  DBParadoxDBWinUS0Comparator, DBParadoxAsciiComparator
  {$IFDEF MSWINDOWS}, Windows{$ELSE}, BaseUnix{$ENDIF}, AHW52BufDataset,
  AHW52Profil;
function PathSupportsWrite(const APath: string;
  ADirectory: Boolean = False): Boolean; forward;

function OpenConfiguredWriteConnection(const ADirectory: string;
  out ATransaction: TSQLTransaction;
  out AComparators: TDBParadoxComparatorFactory): TDBParadoxConnection;
  forward;

class function TDataModule2.OpenFokoReportData(
  const AFileName: string): TDataSet;
begin
  Result := FokoDbfReportDataSet.CreateFokoDbfReportDataSet(AFileName);
end;

class function TDataModule2.OpenFokoEditorData(
  const AFileName: string): TDataSet;
begin
  Result := FokoDbfReportDataSet.CreateFokoDbfEditorDataSet(AFileName);
end;

class function TDataModule2.CanWriteFokoFile(
  const AFileName: string): Boolean;
begin
  Result := (Trim(AFileName) <> '') and FileExists(AFileName) and
    PathSupportsWrite(AFileName);
end;

class procedure TDataModule2.DeleteFokoRow(const AFileName: string;
  ARecordNumber: Integer);
begin
  FokoDbfReportDataSet.DeleteFokoDbfRow(AFileName, ARecordNumber);
end;

type
  TLeerlaufDataSet = class
  private
    FDataSet: TDataSet;
    FIndexName: string;
    FIndexFieldNames: string;
    FFilter: string;
    FFiltered: Boolean;
    FFilterOptions: TFilterOptions;
    FKeyFields: string;
    FKeyValues: Variant;
    FKeyGueltig: Boolean;
    FWarEdit: Boolean;
    FWarLeer: Boolean;
    FWiederOffen: Boolean;
    function GetName: string;
    procedure Merken;
  public
    constructor Create(ADataSet: TDataSet);
    function KannSchliessen: Boolean;
    procedure Schliessen;
    procedure Oeffnen;
    property Name: string read GetName;
    property DataSet: TDataSet read FDataSet;
  end;

const
  SicherungsPersonSpalten: array[0..50] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Geschlecht', 'Religion',
    'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort', 'Tauftag', 'Taufmonat',
    'Taufjahr', 'Taufort', 'Taufpat', 'Lebensort', 'Sttag', 'Stmonat', 'Stjahr',
    'Stort', 'Todesurs', 'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Kommentar', 'Lebt', 'Namex', 'IDNR',
    'Kistat', 'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Indj',
    'Indm', 'Indt', 'Alter', 'Tel', 'Ema', 'Ur', 'Quelle', 'Rufname');
  SicherungsEhenSpalten: array[0..20] of string = (
    'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz', 'Satag',
    'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag', 'Schmonat',
    'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indm');
  SicherungsAdoptionSpalten: array[0..2] of string =
    ('Nummer', 'Av', 'Am');
  SicherungsOrteSpalten: array[0..12] of string = (
    'Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
    'Abk', 'Lg', 'Bg', 'Maid');
  SicherungsQuellenSpalten: array[0..10] of string = (
    'Titel', 'Abk', 'Ereig', 'Von', 'Bis', 'Standort', 'Publ', 'Rep', 'Bem',
    'Bestand', 'Med');
  SicherungsReserveSpalten: array[0..0] of string = ('Num');

function SicherungsAnsi(const AText: string): AnsiString;
var
  Index: Integer;
begin
  for Index := 1 to Length(AText) do
    if Ord(AText[Index]) >= 128 then
      Exit(AnsiString(UTF8ToCP1252(AText)));
  Result := AnsiString(AText);
end;

type
  TSicherungsFeldCache = class
  private
    FQuery: TDataSet;
    FNames: array of string;
    FFields: array of TField;
    FBuckets: array[0..127] of Integer;
    function HashName(const AName: string): Integer;
  public
    procedure Bauen(ADataSet: TDataSet);
    function Find(const ADataSet: TDataSet; const AName: string): TField;
  end;

var
  SicherungsFeldCache: TSicherungsFeldCache = nil;

function TSicherungsFeldCache.HashName(const AName: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 1 to Length(AName) do
    Result := (Result * 31 + Ord(UpCase(AName[I]))) and 127;
end;

procedure TSicherungsFeldCache.Bauen(ADataSet: TDataSet);
var
  I, H: Integer;
begin
  FQuery := ADataSet;
  SetLength(FNames, 0);
  SetLength(FFields, 0);
  FillChar(FBuckets, SizeOf(FBuckets), 0);
  if ADataSet = nil then Exit;
  SetLength(FNames, ADataSet.FieldCount);
  SetLength(FFields, ADataSet.FieldCount);
  for I := 0 to ADataSet.FieldCount - 1 do
  begin
    FNames[I] := ADataSet.Fields[I].FieldName;
    FFields[I] := ADataSet.Fields[I];
    H := HashName(FNames[I]);
    while FBuckets[H] <> 0 do
      H := (H + 1) and 127;
    FBuckets[H] := I + 1;
  end;
end;

function TSicherungsFeldCache.Find(const ADataSet: TDataSet;
  const AName: string): TField;
var
  H, Steps: Integer;
begin
  if (ADataSet = nil) or (FQuery <> ADataSet) then
    Exit(ADataSet.FindField(AName));
  H := HashName(AName);
  for Steps := 0 to 127 do
  begin
    if FBuckets[H] = 0 then Exit(nil);
    if SameText(FNames[FBuckets[H] - 1], AName) then
      Exit(FFields[FBuckets[H] - 1]);
    H := (H + 1) and 127;
  end;
  Result := nil;
end;

function SicherungsFeldText(ADataSet: TDataSet; const AName: string): string;
var
  Field: TField;
begin
  Result := '';
  if ADataSet = nil then Exit;
  if SicherungsFeldCache = nil then
    Field := ADataSet.FindField(AName)
  else
    Field := SicherungsFeldCache.Find(ADataSet, AName);
  if (Field = nil) or Field.IsNull then Exit;
  if Field is TStringField then
    Result := Field.AsUTF8String
  else if Field is TMemoField then
    Result := UTF8Encode(Field.AsUnicodeString)
  else if Field is TWideStringField then
    Result := UTF8Encode(Field.AsWideString)
  else
    Result := Field.AsString;
end;

function SicherungsFeldInt(ADataSet: TDataSet; const AName: string): Integer;
var
  Field: TField;
begin
  Result := 0;
  if ADataSet = nil then Exit;
  if SicherungsFeldCache = nil then
    Field := ADataSet.FindField(AName)
  else
    Field := SicherungsFeldCache.Find(ADataSet, AName);
  if (Field = nil) or Field.IsNull then Exit;
  Result := Field.AsInteger;
end;

function SicherungsFeldBereinigt(ADataSet: TDataSet;
  const AName: string): string;
begin
  Result := SicherungsFeldText(ADataSet, AName);
  if Trim(Result) = '' then Result := '';
end;

procedure SicherungsKommentarZeilenAusText(const AText: string;
  ALines: TStrings);
var
  I, Start: Integer;
begin
  ALines.Clear;
  Start := 1;
  I := 1;
  while I <= Length(AText) do
  begin
    if AText[I] in [#10, #13] then
    begin
      ALines.Add(Copy(AText, Start, I - Start));
      if (AText[I] = #13) and (I < Length(AText)) and
         (AText[I + 1] = #10) then
        Inc(I);
      Start := I + 1;
    end;
    Inc(I);
  end;
  if Start <= Length(AText) then
    ALines.Add(Copy(AText, Start, Length(AText) - Start + 1));
end;

function SicherungsNaechstesFeld(var AZeile: string): string;
var
  TrennPos: Integer;
begin
  TrennPos := Pos(#$0F, AZeile);
  Result := Copy(AZeile, 1, TrennPos - 1);
  if TrennPos > 0 then
    Delete(AZeile, 1, TrennPos);
end;

function SicherungsAnzahlTrennzeichen(const AText: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 1 to Length(AText) do
    if AText[Index] = #$0F then
      Inc(Result);
end;

function SicherungsEncodingScore(const AUtf8: string): Integer;
var
  Text: UnicodeString;
  Index: Integer;
  Ch: WideChar;
begin
  Result := 0;
  Text := UTF8Decode(AUtf8);
  for Index := 1 to Length(Text) do
  begin
    Ch := Text[Index];
    case Ch of
      #$00E4, #$00F6, #$00FC, #$00C4, #$00D6, #$00DC, #$00DF:
        Inc(Result, 2);
    else
      if (Ch >= #$0080) and (Ch <= #$009F) then
        Dec(Result, 4)
      else if (Ch >= #$2500) and (Ch <= #$259F) then
        Dec(Result, 6)
      else if (Ch >= #$2200) and (Ch <= #$22FF) then
        Dec(Result, 3);
    end;
  end;
end;

function SicherungsZeileIstMarker(const AData: RawByteString;
  AStart, AEnd: Integer; const AMarker: string): Boolean;
var
  S, E: Integer;
begin
  S := AStart;
  E := AEnd;
  while (S <= E) and (AData[S] in [' ', #9]) do Inc(S);
  while (E >= S) and (AData[E] in [' ', #9]) do Dec(E);
  Result := (E - S + 1 = Length(AMarker)) and
    (Copy(AData, S, E - S + 1) = AMarker);
end;

function SicherungsZeilenLaden(const ADateiname: string): TStringList;
type
  TSicherungsBereich = record
    Start: Integer;
    Len: Integer;
    Score850: Int64;
    Score1252: Int64;
  end;
var
  Stream: TFileStream;
  Data, Teil: RawByteString;
  Ergebnis, S: string;
  Bereiche: array[0..4] of TSicherungsBereich;
  ByteScore850, ByteScore437, ByteScore1252: array[0..255] of Integer;
  DataLen, LineStart, Scan, Bereich, MarkerBereich, B, I: Integer;
  LegacyScore: Int64;
begin
  Data := '';
  if not FileExists(ADateiname) then
    raise EFOpenError.CreateFmt('Sicherungsdatei nicht gefunden: "%s".',
      [ADateiname]);
  Stream := TFileStream.Create(ADateiname, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Data, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Data[1], Stream.Size);
  finally
    Stream.Free;
  end;

  { Die Sicherung enthaelt Abschnitte mit unterschiedlichen Quell-Codepages:
    Personen/Ehen/Orte stammen aus BDE-Tabellen (CP850 bzw. CP437), Quellen
    aus einer ANSIINTL-Tabelle (CP1252). Neuere Sicherungen sind durchgehend
    CP1252. Deshalb wird jeder Abschnitt gegen seine Legacy-Codepage und
    CP1252 bewertet und dann passend dekodiert. }
  for B := 128 to 255 do
  begin
    S := '';
    SetLength(S, 1);
    S[1] := AnsiChar(B);
    ByteScore850[B] := SicherungsEncodingScore(CP850ToUTF8(S));
    ByteScore437[B] := SicherungsEncodingScore(CP437ToUTF8(S));
    ByteScore1252[B] := SicherungsEncodingScore(CP1252ToUTF8(S));
  end;
  for I := 0 to 4 do
  begin
    Bereiche[I].Start := 0;
    Bereiche[I].Len := 0;
    Bereiche[I].Score850 := 0;
    Bereiche[I].Score1252 := 0;
  end;
  DataLen := Length(Data);
  Bereich := 0;
  Bereiche[0].Start := 1;
  LineStart := 1;
  while LineStart <= DataLen do
  begin
    Scan := LineStart;
    while (Scan <= DataLen) and (Data[Scan] <> #13) and (Data[Scan] <> #10) do
      Inc(Scan);
    MarkerBereich := -1;
    if SicherungsZeileIstMarker(Data, LineStart, Scan - 1, SicherungEhen) then
      MarkerBereich := 1
    else if SicherungsZeileIstMarker(Data, LineStart, Scan - 1,
      SicherungAdoptionen) then
      MarkerBereich := 2
    else if SicherungsZeileIstMarker(Data, LineStart, Scan - 1,
      SicherungOrte) then
      MarkerBereich := 3
    else if SicherungsZeileIstMarker(Data, LineStart, Scan - 1,
      SicherungQuellen) then
      MarkerBereich := 4;
    if MarkerBereich > Bereich then
    begin
      Bereiche[Bereich].Len := LineStart - Bereiche[Bereich].Start;
      Bereich := MarkerBereich;
      Bereiche[Bereich].Start := LineStart;
    end;
    for B := LineStart to Scan - 1 do
      if Ord(Data[B]) >= 128 then
      begin
        case Bereich of
          0: Inc(Bereiche[Bereich].Score850,
               ByteScore850[Ord(Data[B])]);
          4: Inc(Bereiche[Bereich].Score850,
               ByteScore1252[Ord(Data[B])]);
        else
          Inc(Bereiche[Bereich].Score850,
            ByteScore437[Ord(Data[B])]);
        end;
        Inc(Bereiche[Bereich].Score1252, ByteScore1252[Ord(Data[B])]);
      end;
    if (Scan <= DataLen) and (Data[Scan] = #13) then Inc(Scan);
    if (Scan <= DataLen) and (Data[Scan] = #10) then Inc(Scan);
    LineStart := Scan;
  end;
  if DataLen > 0 then
    Bereiche[Bereich].Len := DataLen + 1 - Bereiche[Bereich].Start;

  Ergebnis := '';
  for I := 0 to 4 do
    if Bereiche[I].Len > 0 then
    begin
      Teil := Copy(Data, Bereiche[I].Start, Bereiche[I].Len);
      LegacyScore := Bereiche[I].Score850;
      if LegacyScore > Bereiche[I].Score1252 then
      begin
        if I = 0 then
          Ergebnis := Ergebnis + CP850ToUTF8(Teil)
        else if I = 4 then
          Ergebnis := Ergebnis + CP1252ToUTF8(Teil)
        else
          Ergebnis := Ergebnis + CP437ToUTF8(Teil);
      end
      else
        Ergebnis := Ergebnis + CP1252ToUTF8(Teil);
    end;

  Result := TStringList.Create;
  try
    Result.Text := Ergebnis;
  except
    Result.Free;
    raise;
  end;
end;

function FeldAlsSchluesselGeeignet(AFeld: TField): Boolean;
begin
  Result := AFeld <> nil;
  if not Result then Exit;
  case AFeld.DataType of
    ftUnknown, ftMemo, ftFmtMemo, ftGraphic, ftBlob, ftTypedBinary,
    ftBytes, ftVarBytes, ftParadoxOle, ftDBaseOle, ftCursor, ftADT,
    ftArray, ftReference, ftDataSet, ftOraBlob, ftOraClob, ftVariant,
    ftInterface, ftIDispatch:
      Result := False;
  end;
end;

constructor TLeerlaufDataSet.Create(ADataSet: TDataSet);
begin
  inherited Create;
  FDataSet := ADataSet;
  FKeyValues := Null;
  FWiederOffen := True;
end;

function TLeerlaufDataSet.GetName: string;
begin
  Result := FDataSet.Name;
end;

function TLeerlaufDataSet.KannSchliessen: Boolean;
begin
  Result := FDataSet.Active and (FDataSet.State in [dsBrowse, dsEdit]) and
    not ((FDataSet.State = dsEdit) and FDataSet.Modified);
end;

procedure TLeerlaufDataSet.Merken;
var
  I, Anzahl: Integer;
  Feld: TField;
  Felder: TStringList;

  procedure UebernehmeFelder;
  var
    J: Integer;
    F: TField;
  begin
    FKeyValues := VarArrayCreate([0, Felder.Count - 1], varVariant);
    for J := 0 to Felder.Count - 1 do
    begin
      F := TField(Felder.Objects[J]);
      if FKeyFields <> '' then FKeyFields := FKeyFields + ';';
      FKeyFields := FKeyFields + F.FieldName;
      VarArrayPut(FKeyValues, F.Value, [J]);
    end;
    FKeyGueltig := True;
  end;

  procedure FuegeFeldHinzu(const AName: string);
  var
    F: TField;
  begin
    F := FDataSet.FindField(AName);
    if FeldAlsSchluesselGeeignet(F) then
      Felder.AddObject(F.FieldName, F);
  end;

begin
  FFilter := FDataSet.Filter;
  FFiltered := FDataSet.Filtered;
  FFilterOptions := FDataSet.FilterOptions;
  FWarEdit := FDataSet.State = dsEdit;
  FWarLeer := FDataSet.IsEmpty;
  if FDataSet is TSQLTable then
  begin
    FIndexName := TSQLTable(FDataSet).IndexName;
    FIndexFieldNames := TSQLTable(FDataSet).IndexFieldNames;
  end;
  FKeyGueltig := False;
  FKeyFields := '';
  if FWarLeer then Exit;

  Felder := TStringList.Create;
  try
    { Bevorzugt eindeutige Schluesselfelder der AhnWin-Tabellen; sonst
      alle einfachen Felder wie in der Referenz. }
    if FDataSet.FindField('Numr') <> nil then
      FuegeFeldHinzu('Numr')
    else if FDataSet.FindField('Nummer') <> nil then
      FuegeFeldHinzu('Nummer')
    else if FDataSet.FindField('N') <> nil then
      FuegeFeldHinzu('N')
    else if FDataSet.FindField('Ort') <> nil then
      FuegeFeldHinzu('Ort')
    else if FDataSet.FindField('Num') <> nil then
      FuegeFeldHinzu('Num');
    if Felder.Count > 0 then
    begin
      UebernehmeFelder;
      Exit;
    end;

    Anzahl := 0;
    for I := 0 to FDataSet.FieldCount - 1 do
      if FeldAlsSchluesselGeeignet(FDataSet.Fields[I]) then
        Inc(Anzahl);
    if Anzahl = 0 then Exit;
    for I := 0 to FDataSet.FieldCount - 1 do
    begin
      Feld := FDataSet.Fields[I];
      if FeldAlsSchluesselGeeignet(Feld) then
        Felder.AddObject(Feld.FieldName, Feld);
    end;
    UebernehmeFelder;
  finally
    Felder.Free;
  end;
end;

procedure TLeerlaufDataSet.Schliessen;
begin
  if not FDataSet.Active then
  begin
    FWiederOffen := True;
    Exit;
  end;
  FDataSet.Close;
  FWiederOffen := False;
end;

procedure TLeerlaufDataSet.Oeffnen;
begin
  if FWiederOffen then Exit;
  if not FDataSet.Active then
  begin
    if FDataSet is TSQLTable then
    begin
      if FIndexName <> '' then
        TSQLTable(FDataSet).IndexName := FIndexName
      else
      begin
        TSQLTable(FDataSet).IndexName := '';
        if FIndexFieldNames <> '' then
          TSQLTable(FDataSet).IndexFieldNames := FIndexFieldNames;
      end;
    end;
    FDataSet.Filter := FFilter;
    FDataSet.FilterOptions := FFilterOptions;
    FDataSet.Filtered := FFiltered;
    FDataSet.Open;
  end;
  if not FWarLeer then
  begin
    if FKeyGueltig then
    begin
      if Pos(';', FKeyFields) = 0 then
      begin
        if not FDataSet.Locate(FKeyFields, VarArrayGet(FKeyValues, [0]), []) then
          FDataSet.First;
      end
      else if not FDataSet.Locate(FKeyFields, FKeyValues, []) then
        FDataSet.First;
    end
    else
      FDataSet.First;
  end;
  if FWarEdit then
    FDataSet.Edit;
  FWiederOffen := True;
end;

function TDataModule2.EnsureConfiguredConnection: Boolean;
begin
  Result := False;
  if not Assigned(FParadoxConnection) or not FParadoxConnection.ReadOnlyAccess or
     not Assigned(FParadoxTransaction) or
     (FParadoxTransaction.Database <> FParadoxConnection) then
    Exit;
  if not FParadoxConnection.Connected then
    FParadoxConnection.Connected := True;
  if not FParadoxTransaction.Active then
    FParadoxTransaction.StartTransaction;
  Result := FParadoxConnection.Connected and FParadoxTransaction.Active;
end;

function TDataModule2.SicherungsPersonTable: string;
begin
  if Table17 <> nil then Result := Table17.TableName else Result := '';
end;

function TDataModule2.SicherungsMarriageTable: string;
begin
  Result := '';
  if Table18 <> nil then Result := Table18.TableName;
  if Result = '' then
    if Table5 <> nil then Result := Table5.TableName;
end;

function TDataModule2.SicherungsAdoptionTable: string;
begin
  if Table31 <> nil then Result := Table31.TableName else Result := '';
end;

function TDataModule2.SicherungsPlaceTable: string;
begin
  if Table13 <> nil then Result := Table13.TableName else Result := '';
end;

function TDataModule2.SicherungsSourceTable: string;
begin
  if Table38 <> nil then Result := Table38.TableName else Result := '';
end;

function TDataModule2.SicherungsReserveTable: string;
begin
  if Table4 <> nil then Result := Table4.TableName else Result := '';
end;

function TDataModule2.OpenSicherungsQuery(const ATableName,
  AOrderBy: string): TSQLQuery;
var
  SQLText: string;
begin
  if Trim(ATableName) = '' then
    raise EDataModuleWriteUnavailable.Create(
      'Die Sicherungstabelle ist nicht verfuegbar.');
  if not EnsureConfiguredConnection then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht verfuegbar.');
  Result := TSQLQuery.Create(nil);
  try
    Result.SQLConnection := FParadoxConnection;
    Result.SQLTransaction := FParadoxTransaction;
    Result.ReadOnly := True;
    SQLText := 'SELECT * FROM ' + ATableName;
    if Trim(AOrderBy) <> '' then
      SQLText := SQLText + ' ORDER BY ' + AOrderBy;
    Result.SQL.Text := SQLText;
    Result.Open;
    if SicherungsFeldCache = nil then
      SicherungsFeldCache := TSicherungsFeldCache.Create;
    SicherungsFeldCache.Bauen(Result);
  except
    Result.Free;
    raise;
  end;
end;

procedure TDataModule2.InvalidateAfterSicherung;
begin
  InvalidateConfiguredDerivedCaches;
  FDerivedListsValid := False;
  FDerivedConnection := nil;
  FDerivedTransaction := nil;
  FDerivedPersonTable := '';
  FDerivedCacheStampValid := False;
end;

procedure TDataModule2.SchreibeSicherungsPersonen(
  ASchreiber: TSicherungsSchreiber; var ALaufnummer: Integer;
  AFortschritt: TListenFortschritt;
  AVorbereiten: TSicherungsKommentarVorbereiten;
  AKommentar: TSicherungsKommentarZeilen);
var
  Query: TSQLQuery;
  Kommentar: string;
  KommentarZeilen: TStrings;
  EigeneZeilen: TStringList;
  I: Integer;
begin
  if ASchreiber = nil then
    raise EArgumentNilException.Create('ASchreiber');
  EigeneZeilen := nil;
  Query := OpenSicherungsQuery(SicherungsPersonTable, 'Nummer');
  try
    Query.First;
    while not Query.EOF do
    begin
      if SicherungsFeldInt(Query, 'Nummer') > 0 then
      begin
        if Assigned(AFortschritt) then AFortschritt(ALaufnummer);
        ASchreiber.Schreibe(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Nummer'))));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Vater'))));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Mutter'))));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Name')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Vornamen')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Geschlecht')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Religion')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Beruf')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Gebtag')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Gebmonat')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Gebjahr')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Gebort')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Tauftag')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Taufmonat')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Taufjahr')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Taufort')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Taufpat')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Lebensort')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Sttag')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Stmonat')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Stjahr')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Stort')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Todesurs')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Begtag')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Begmonat')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Begjahr')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Begort')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Quelleg')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Quellet')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Quelles')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Quelleb')));
        Kommentar := SicherungsFeldText(Query, 'Kommentar');
        if Trim(Kommentar) <> '' then
        begin
          ASchreiber.SchreibeFeld('');
          ASchreiber.SchreibeZeichen(#$10);
          if Assigned(AVorbereiten) then AVorbereiten;
          KommentarZeilen := nil;
          if Assigned(AKommentar) then
            KommentarZeilen := AKommentar();
          if KommentarZeilen <> nil then
          begin
            for I := 0 to KommentarZeilen.Count - 1 do
            begin
              ASchreiber.Schreibe(SicherungsAnsi(KommentarZeilen[I]));
              ASchreiber.SchreibeZeichen(#$10);
            end;
          end
          else
          begin
            if EigeneZeilen = nil then
              EigeneZeilen := TStringList.Create;
            SicherungsKommentarZeilenAusText(Kommentar, EigeneZeilen);
            for I := 0 to EigeneZeilen.Count - 1 do
            begin
              ASchreiber.Schreibe(SicherungsAnsi(EigeneZeilen[I]));
              ASchreiber.SchreibeZeichen(#$10);
            end;
          end;
        end;
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Lebt')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Namex')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'IDNR')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Kistat')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Hausname')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Adr1')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Adr2')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'PLZ')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Ort')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Adrzus')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Indj')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Indm')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Indt')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Alter')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Tel')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Ema')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Ur')));
        ASchreiber.SchreibeFeld(SicherungsAnsi(
          SicherungsFeldText(Query, 'Quelle')));
        ASchreiber.SchreibeFeldZeile(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Rufname')));
      end;
      Query.Next;
      Inc(ALaufnummer);
    end;
  finally
    EigeneZeilen.Free;
    Query.Free;
  end;
end;

procedure TDataModule2.SchreibeSicherungsNachtabellen(
  ASchreiber: TSicherungsSchreiber; var ALaufnummer: Integer;
  AFortschritt: TListenFortschritt);
var
  Query: TSQLQuery;
  Verbind: string;

  procedure SchreibeTrenner;
  begin
    ASchreiber.SchreibeZeichen(#$0F);
  end;

begin
  if ASchreiber = nil then
    raise EArgumentNilException.Create('ASchreiber');

  { Eheschliessungen (mrg) }
  if SicherungsMarriageTable <> '' then
  begin
    Query := OpenSicherungsQuery(SicherungsMarriageTable, 'Nummer');
    try
      ASchreiber.SchreibeZeile(SicherungEhen);
      Query.First;
      while not Query.EOF do
      begin
        if Assigned(AFortschritt) then AFortschritt(ALaufnummer);
        ASchreiber.Schreibe(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Nummer'))));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Epnum'))));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Htag')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Hmonat')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Hjahr')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Hort')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Trauz')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Satag')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Samonat')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Sajahr')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Saort')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Satrauz')));
        SchreibeTrenner;
        Verbind := SicherungsFeldText(Query, 'Verbind');
        if Verbind = 'Eheschließung' then
          Verbind := 'Eheschliessung';
        ASchreiber.Schreibe(SicherungsAnsi(Verbind));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Schtag')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Schmonat')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Schjahr')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Schort')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Hqu')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Saqu')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldBereinigt(Query, 'Schqu')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Indj')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Indm')));
        ASchreiber.SchreibeZeichen(#$0D);
        ASchreiber.SchreibeZeichen(#$0A);
        Query.Next;
        if Query.EOF then Break;
        Inc(ALaufnummer);
      end;
    finally
      Query.Free;
    end;
  end
  else
    ASchreiber.SchreibeZeile(SicherungEhen);

  { Adoptionen (adop) }
  ASchreiber.SchreibeZeile(SicherungAdoptionen);
  if SicherungsAdoptionTable <> '' then
  begin
    Query := OpenSicherungsQuery(SicherungsAdoptionTable, '');
    try
      Query.First;
      while not Query.EOF do
      begin
        if Assigned(AFortschritt) then AFortschritt(ALaufnummer);
        ASchreiber.Schreibe(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Nummer'))));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Av'))));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          IntToStr(SicherungsFeldInt(Query, 'Am'))));
        ASchreiber.SchreibeZeichen(#$0D);
        ASchreiber.SchreibeZeichen(#$0A);
        Query.Next;
        Inc(ALaufnummer);
      end;
    finally
      Query.Free;
    end;
  end;

  { Orte (ortv) }
  ASchreiber.SchreibeZeile(SicherungOrte);
  if SicherungsPlaceTable <> '' then
  begin
    Query := OpenSicherungsQuery(SicherungsPlaceTable, 'Ort');
    try
      Query.First;
      while not Query.EOF do
      begin
        if Assigned(AFortschritt) then AFortschritt(ALaufnummer);
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Ort')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'PLZ')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Land')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'RegBez')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Gov')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Bland')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Gde')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Pfr')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Lkr')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Abk')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Lg')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Bg')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Maid')));
        ASchreiber.SchreibeZeichen(#$0D);
        ASchreiber.SchreibeZeichen(#$0A);
        Query.Next;
        Inc(ALaufnummer);
      end;
    finally
      Query.Free;
    end;
  end;

  { Quellen (quellv) }
  ASchreiber.SchreibeZeile(SicherungQuellen);
  if SicherungsSourceTable <> '' then
  begin
    Query := OpenSicherungsQuery(SicherungsSourceTable, '');
    try
      Query.First;
      while not Query.EOF do
      begin
        if Assigned(AFortschritt) then AFortschritt(ALaufnummer);
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Titel')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Abk')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Ereig')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Von')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Bis')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Standort')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Publ')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Rep')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Bem')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Bestand')));
        SchreibeTrenner;
        ASchreiber.Schreibe(SicherungsAnsi(
          SicherungsFeldText(Query, 'Med')));
        ASchreiber.SchreibeZeichen(#$0D);
        ASchreiber.SchreibeZeichen(#$0A);
        Query.Next;
        Inc(ALaufnummer);
      end;
    finally
      Query.Free;
    end;
  end;
end;

procedure TDataModule2.SchreibeSicherung(const AZielDatei: string;
  AFortschritt: TListenFortschritt);
var
  Schreiber: TSicherungsSchreiber;
  Laufnummer: Integer;
begin
  if Trim(AZielDatei) = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der Dateiname fehlt.');
  Schreiber := TSicherungsSchreiber.CreateDatei(AZielDatei);
  try
    Laufnummer := 0;
    SchreibeSicherungsPersonen(Schreiber, Laufnummer, AFortschritt, nil, nil);
    SchreibeSicherungsNachtabellen(Schreiber, Laufnummer, AFortschritt);
    Schreiber.Schliesse;
  finally
    Schreiber.Free;
  end;
end;

procedure TDataModule2.WiederherstellenAusSicherung(const ADateiname: string;
  AFortschritt: TListenFortschritt; AStatus: TSicherungsStatus);
var
  Zeilen: TStringList;
  PersonRows, EhenRows, AdoptionRows, OrteRows, QuellenRows,
    ReserveRows: TDBParadoxTableRows;
  Gesperrte: TList;
  Directory: string;
  PersonTable, MarriageTable, AdoptionTable, PlaceTable, SourceTable,
    ReserveTable: string;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  FehlerText: string;
  Zeile, PufferText, Text1, Text2: string;
  LineIndex, LaufNummer, I, AlterWert, PositionsIndex, Nummer: Integer;
  VerbindungWarOffen: Boolean;

  procedure FuegeZeileHinzu(var ARows: TDBParadoxTableRows;
    const AWerte: array of UnicodeString);
  var
    Index, K: Integer;
  begin
    Index := Length(ARows);
    SetLength(ARows, Index + 1);
    SetLength(ARows[Index], Length(AWerte));
    for K := 0 to High(AWerte) do
      ARows[Index][K] := AWerte[K];
  end;

  procedure SammleDatasets(AOwner: TComponent);
  var
    K: Integer;
    Komp: TComponent;
    DS: TDataSet;
    Z: TLeerlaufDataSet;
  begin
    if AOwner = nil then Exit;
    for K := 0 to AOwner.ComponentCount - 1 do
    begin
      Komp := AOwner.Components[K];
      if not ((Komp is TSQLTable) or (Komp is TSQLQuery)) then Continue;
      DS := TDataSet(Komp);
      if not DS.Active then Continue;
      if (DS.State in [dsEdit, dsInsert]) and DS.Modified then
        DS.Cancel;
      Z := TLeerlaufDataSet.Create(DS);
      try
        Z.Merken;
      except
        Z.Free;
        raise;
      end;
      Gesperrte.Add(Z);
    end;
  end;

  procedure ErsetzeTabelle(const ATableName: string;
    const ASpalten: array of string; const ARows: TDBParadoxTableRows);
  begin
    if Length(ARows) = 0 then Exit;
    if Trim(ATableName) = '' then
      raise EDataModuleWriteUnavailable.Create(
        'Die Zieltabelle ist nicht verfuegbar.');
    if Assigned(AStatus) then AStatus('Indizes aufbauen');
    Connection.ReplaceTableData(ATableName, ASpalten, ARows);
  end;

  procedure SchreibeFortschritt;
  begin
    if Assigned(AFortschritt) then AFortschritt(LaufNummer);
  end;

  procedure LiesPersonen;
  var
    Werte: TDBParadoxRecordValues;
    Kommentar: string;
    K: Integer;
  begin
    while LineIndex < Zeilen.Count do
    begin
      Inc(LaufNummer);
      SchreibeFortschritt;
      Zeile := Zeilen[LineIndex];
      Inc(LineIndex);
      if Trim(Zeile) = SicherungEhen then Break;
      Werte := nil;
      SetLength(Werte, Length(SicherungsPersonSpalten));
      Nummer := StrToInt(SicherungsNaechstesFeld(Zeile));
      Werte[0] := UTF8Decode(IntToStr(Nummer));
      if Nummer > AlterWert + 1 then
        for K := AlterWert + 1 to Nummer - 1 do
        begin
          PufferText := IntToStr(K);
          FuegeZeileHinzu(ReserveRows, [UTF8Decode(PufferText)]);
        end;
      AlterWert := Nummer;

      PufferText := SicherungsNaechstesFeld(Zeile);
      if Trim(PufferText) <> '' then
        Werte[1] := UTF8Decode(IntToStr(StrToInt(PufferText)));
      PufferText := SicherungsNaechstesFeld(Zeile);
      if Trim(PufferText) <> '' then
        Werte[2] := UTF8Decode(IntToStr(StrToInt(PufferText)));

      for K := 3 to 30 do
        Werte[K] := UTF8Decode(SicherungsNaechstesFeld(Zeile));

      Kommentar := '';
      { Nach den Feldern 0..30 folgen entweder direkt die 19 Felder
        Lebt..Rufname (18 Trennzeichen) oder zusaetzlich das Kommentarfeld
        (19 Trennzeichen). Aeltere Sicherungen enthalten Kommentare auch
        ohne #$10-Zeilenmarker. }
      if SicherungsAnzahlTrennzeichen(Zeile) >= 19 then
      begin
        Text1 := '';
        Text2 := Trim(SicherungsNaechstesFeld(Zeile));
        if (Text2 <> '') and (Text2[1] = #$10) then
          Delete(Text2, 1, 1);
        while Pos(#$10, Text2) > 0 do
        begin
          if Copy(Text2, 1, 1) = #$10 then
            Text1 := Text1 + #13#10
          else
            Text1 := Text1 + Copy(Text2, 1,
              Pos(#$10, Text2) - 1) + #13#10;
          Delete(Text2, 1, Pos(#$10, Text2));
        end;
        Kommentar := NormalisiereVirtuelleFelder(Text1 + Text2);
      end;
      Werte[31] := UTF8Decode(Kommentar);

      for K := 32 to 48 do
        Werte[K] := UTF8Decode(SicherungsNaechstesFeld(Zeile));

      if Pos(#$0F, Zeile) > 0 then
      begin
        Werte[49] := UTF8Decode(SicherungsNaechstesFeld(Zeile));
        Werte[50] := UTF8Decode(Zeile);
      end
      else
      begin
        Werte[49] := UTF8Decode(Zeile);
        Werte[50] := '';
      end;
      FuegeZeileHinzu(PersonRows, Werte);
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');
  end;

  procedure LiesEhen;
  var
    Werte: TDBParadoxRecordValues;
    K: Integer;
  begin
    while LineIndex < Zeilen.Count do
    begin
      Inc(LaufNummer);
      SchreibeFortschritt;
      Zeile := Zeilen[LineIndex];
      Inc(LineIndex);
      if Pos(SicherungAdoptionen, Zeile) > 0 then Break;
      if Pos(SicherungOrte, Zeile) > 0 then Break;
      if Pos(SicherungQuellen, Zeile) > 0 then Break;
      Werte := nil;
      SetLength(Werte, Length(SicherungsEhenSpalten));
      Werte[0] := UTF8Decode(IntToStr(
        StrToInt(SicherungsNaechstesFeld(Zeile))));
      Werte[1] := UTF8Decode(IntToStr(
        StrToInt(SicherungsNaechstesFeld(Zeile))));
      for K := 2 to 19 do
        Werte[K] := UTF8Decode(SicherungsNaechstesFeld(Zeile));
      { Quirk des Originals: Indj wird uebersprungen, Indm uebernimmt
        dessen Token; das letzte Token entfaellt. }
      Werte[20] := UTF8Decode(SicherungsNaechstesFeld(Zeile));
      FuegeZeileHinzu(EhenRows, Werte);
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');
  end;

  procedure LiesAdoptionen;
  var
    Werte: TDBParadoxRecordValues;
  begin
    while LineIndex < Zeilen.Count do
    begin
      Inc(LaufNummer);
      SchreibeFortschritt;
      Zeile := Zeilen[LineIndex];
      Inc(LineIndex);
      if (Trim(Zeile) = SicherungOrte) or
         (Trim(Zeile) = SicherungQuellen) then Break;
      Werte := nil;
      SetLength(Werte, Length(SicherungsAdoptionSpalten));
      Werte[0] := UTF8Decode(IntToStr(
        StrToInt(SicherungsNaechstesFeld(Zeile))));
      Zeile := Trim(Zeile);
      Werte[1] := UTF8Decode(IntToStr(
        StrToInt(SicherungsNaechstesFeld(Zeile))));
      Zeile := Trim(Zeile);
      Werte[2] := UTF8Decode(IntToStr(StrToInt(Zeile)));
      FuegeZeileHinzu(AdoptionRows, Werte);
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');
  end;

  procedure LiesOrte;
  var
    Werte: TDBParadoxRecordValues;
  begin
    while LineIndex < Zeilen.Count do
    begin
      Inc(LaufNummer);
      SchreibeFortschritt;
      Zeile := Zeilen[LineIndex];
      Inc(LineIndex);
      if Trim(Zeile) = SicherungQuellen then Break;
      Werte := nil;
      SetLength(Werte, Length(SicherungsOrteSpalten));
      PositionsIndex := 0;
      while Pos(#$0F, Zeile) > 0 do
      begin
        if PositionsIndex < Length(Werte) then
          Werte[PositionsIndex] :=
            UTF8Decode(SicherungsNaechstesFeld(Zeile))
        else
          SicherungsNaechstesFeld(Zeile);
        Inc(PositionsIndex);
      end;
      if PositionsIndex < Length(Werte) then
        Werte[PositionsIndex] := UTF8Decode(Zeile);
      FuegeZeileHinzu(OrteRows, Werte);
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');
  end;

  procedure LiesQuellen;
  var
    Werte: TDBParadoxRecordValues;
  begin
    while LineIndex < Zeilen.Count do
    begin
      Inc(LaufNummer);
      SchreibeFortschritt;
      Zeile := Zeilen[LineIndex];
      Inc(LineIndex);
      Werte := nil;
      SetLength(Werte, Length(SicherungsQuellenSpalten));
      PositionsIndex := 0;
      while Pos(#$0F, Zeile) > 0 do
      begin
        if PositionsIndex < Length(Werte) then
          Werte[PositionsIndex] :=
            UTF8Decode(SicherungsNaechstesFeld(Zeile))
        else
          SicherungsNaechstesFeld(Zeile);
        Inc(PositionsIndex);
      end;
      if PositionsIndex < Length(Werte) then
        Werte[PositionsIndex] := UTF8Decode(Zeile);
      FuegeZeileHinzu(QuellenRows, Werte);
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');
  end;

begin
  if Trim(ADateiname) = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der Dateiname fehlt.');
  if not EnsureConfiguredConnection then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht verfuegbar.');
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschuetzt.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht verfuegbar.');
  PersonTable := SicherungsPersonTable;
  MarriageTable := SicherungsMarriageTable;
  AdoptionTable := SicherungsAdoptionTable;
  PlaceTable := SicherungsPlaceTable;
  SourceTable := SicherungsSourceTable;
  ReserveTable := SicherungsReserveTable;

  Zeilen := SicherungsZeilenLaden(ADateiname);
  try
    PersonRows := nil;
    EhenRows := nil;
    AdoptionRows := nil;
    OrteRows := nil;
    QuellenRows := nil;
    ReserveRows := nil;
    LineIndex := 0;
    LaufNummer := 0;
    AlterWert := 0;
    Zeile := '';
    LiesPersonen;
    LiesEhen;
    if Trim(Zeile) = SicherungAdoptionen then
      LiesAdoptionen;
    if Trim(Zeile) = SicherungOrte then
      LiesOrte;
    if Trim(Zeile) = SicherungQuellen then
      LiesQuellen;
  finally
    Zeilen.Free;
  end;

  Gesperrte := TList.Create;
  Connection := nil;
  Transaction := nil;
  Comparators := nil;
  FehlerText := '';
  VerbindungWarOffen := Assigned(FParadoxConnection) and
    FParadoxConnection.Connected;
  try
    try
      SammleDatasets(Self);
      if Screen <> nil then
        for I := 0 to Screen.FormCount - 1 do
          SammleDatasets(Screen.Forms[I]);
      for I := Gesperrte.Count - 1 downto 0 do
        TLeerlaufDataSet(Gesperrte[I]).Schliessen;
      if Assigned(FParadoxTransaction) and FParadoxTransaction.Active then
        FParadoxTransaction.Rollback;
      if Assigned(FParadoxConnection) and FParadoxConnection.Connected then
        FParadoxConnection.Connected := False;

      Connection := OpenConfiguredWriteConnection(Directory, Transaction,
        Comparators);
      ErsetzeTabelle(PersonTable, SicherungsPersonSpalten, PersonRows);
      ErsetzeTabelle(MarriageTable, SicherungsEhenSpalten, EhenRows);
      ErsetzeTabelle(AdoptionTable, SicherungsAdoptionSpalten, AdoptionRows);
      ErsetzeTabelle(PlaceTable, SicherungsOrteSpalten, OrteRows);
      ErsetzeTabelle(SourceTable, SicherungsQuellenSpalten, QuellenRows);
      ErsetzeTabelle(ReserveTable, SicherungsReserveSpalten, ReserveRows);
    except
      on E: Exception do
      begin
        FehlerText := E.ClassName + ': ' + E.Message;
        if E is EOutOfMemory then raise;
      end;
    end;
  finally
    if Assigned(Transaction) and Transaction.Active then
      try
        Transaction.Rollback;
      except
      end;
    Connection.Free;
    Transaction.Free;
    Comparators.Free;
    for I := 0 to Gesperrte.Count - 1 do
      try
        TLeerlaufDataSet(Gesperrte[I]).Oeffnen;
      except
        on E: Exception do
          if FehlerText = '' then
            FehlerText := E.ClassName + ': ' + E.Message;
      end;
    for I := 0 to Gesperrte.Count - 1 do
      TLeerlaufDataSet(Gesperrte[I]).Free;
    Gesperrte.Free;
    if FehlerText = '' then
    begin
      try
        EnsureConfiguredConnection;
      except
      end;
      InvalidateAfterSicherung;
    end
    else if VerbindungWarOffen then
    begin
      try
        EnsureConfiguredConnection;
      except
      end;
    end;
  end;
  if FehlerText <> '' then
    raise Exception.Create(FehlerText);
end;

function TDataModule2.SchliesseTabellenLeerlauf: Boolean;
var
  Liste, Geschlossen: TList;
  I: Integer;
  Abbruch: Boolean;
  Zustand: TLeerlaufDataSet;

  procedure Sammle(AOwner: TComponent);
  var
    J: Integer;
    Komponente: TComponent;
  begin
    if (AOwner = nil) or Abbruch then Exit;
    for J := 0 to AOwner.ComponentCount - 1 do
    begin
      Komponente := AOwner.Components[J];
      if not ((Komponente is TSQLTable) or (Komponente is TSQLQuery)) then
        Continue;
      if not TDataSet(Komponente).Active then Continue;
      Zustand := TLeerlaufDataSet.Create(TDataSet(Komponente));
      if not Zustand.KannSchliessen then
      begin
        Zustand.Free;
        Abbruch := True;
        Exit;
      end;
      Liste.Add(Zustand);
    end;
  end;

begin
  Result := False;
  if FLeerlaufGeschlossen or (FLeerlaufZustaende <> nil) then Exit;
  if ProgrammarbeitAktiv or FConfiguredSelectionSearchActive then Exit;
  if (FParadoxConnection = nil) or not FParadoxConnection.ReadOnlyAccess then
    Exit;

  Liste := TList.Create;
  try
    Abbruch := False;
    Sammle(Self);
    if not Abbruch and (Screen <> nil) then
      for I := 0 to Screen.FormCount - 1 do
      begin
        Sammle(Screen.Forms[I]);
        if Abbruch then Break;
      end;
    if Abbruch then Exit;

    for I := 0 to Liste.Count - 1 do
      TLeerlaufDataSet(Liste[I]).Merken;

    Geschlossen := TList.Create;
    try
      try
        for I := Liste.Count - 1 downto 0 do
        begin
          TLeerlaufDataSet(Liste[I]).Schliessen;
          Geschlossen.Add(Liste[I]);
        end;
        if Assigned(FParadoxTransaction) and FParadoxTransaction.Active then
          FParadoxTransaction.Rollback;
        if Assigned(FParadoxConnection) and FParadoxConnection.Connected then
          FParadoxConnection.Connected := False;
      except
        for I := Geschlossen.Count - 1 downto 0 do
          try
            TLeerlaufDataSet(Geschlossen[I]).Oeffnen;
          except
          end;
        Exit;
      end;
      FLeerlaufZustaende := Liste;
      Liste := nil;
      FLeerlaufGeschlossen := True;
      Result := True;
    finally
      Geschlossen.Free;
    end;
  finally
    if Liste <> nil then
    begin
      for I := 0 to Liste.Count - 1 do
        TLeerlaufDataSet(Liste[I]).Free;
      Liste.Free;
    end;
  end;
end;

function TDataModule2.OeffneTabellenLeerlauf: Boolean;
var
  I: Integer;
  FehlerText: string;
begin
  Result := True;
  FLeerlaufFehler := '';
  if not FLeerlaufGeschlossen then Exit;
  FehlerText := '';
  if FLeerlaufZustaende <> nil then
  begin
    for I := 0 to FLeerlaufZustaende.Count - 1 do
      try
        TLeerlaufDataSet(FLeerlaufZustaende[I]).Oeffnen;
      except
        on E: Exception do
          if FehlerText = '' then
            FehlerText := TLeerlaufDataSet(FLeerlaufZustaende[I]).Name + ': ' +
              E.ClassName + ': ' + E.Message;
      end;
  end;
  if FehlerText <> '' then
  begin
    FLeerlaufFehler := FehlerText;
    Result := False;
    Exit;
  end;
  if FLeerlaufZustaende <> nil then
  begin
    for I := 0 to FLeerlaufZustaende.Count - 1 do
      TLeerlaufDataSet(FLeerlaufZustaende[I]).Free;
    FreeAndNil(FLeerlaufZustaende);
  end;
  try
    EnsureConfiguredConnection;
  except
  end;
  FLeerlaufGeschlossen := False;
end;

function TDataModule2.TabellenLeerlaufGeschlossen: Boolean;
begin
  Result := FLeerlaufGeschlossen;
end;

function TDataModule2.LeerlaufFehler: string;
begin
  Result := FLeerlaufFehler;
end;

class procedure TDataModule2.CopySourceTitles(ADataSet: TDataSet;
  AValues: TStrings);
begin
  CopyTextFieldValues(ADataSet, AValues, 'Titel', 'Quellenfeld Titel');
end;

class procedure TDataModule2.CopySurnames(ADataSet: TDataSet;
  AValues: TStrings);
begin
  CopyTextFieldValues(ADataSet, AValues, 'Name', 'Nachnamenfeld Name');
end;

class procedure TDataModule2.CopyTextFieldValues(ADataSet: TDataSet;
  AValues: TStrings; const AFieldName, ADescription: string);
var
  Field: TField;
  Values: TStringList;
  Bookmark: TBookmark;
  WasEOF, WasBOF, HasBookmark: Boolean;
  Value: string;
  I: SizeInt;
begin
  if AValues = nil then raise EArgumentNilException.Create('AValues');
  if (ADataSet = nil) or not ADataSet.Active then
    raise EDatabaseError.Create('Die Tabelle ist nicht verfügbar.');
  Field := ADataSet.FindField(AFieldName);
  if (Field = nil) or not (Field.DataType in
    [ftString, ftFixedChar, ftWideString, ftFixedWideChar]) then
    raise EDatabaseError.CreateFmt('Das %s fehlt oder ist kein Textfeld.', [ADescription]);
  Values := TStringList.Create;
  try
    ADataSet.DisableControls;
    try
      WasEOF := ADataSet.EOF;
      WasBOF := ADataSet.BOF;
      HasBookmark := not ADataSet.IsEmpty and not WasEOF and not WasBOF;
      if HasBookmark then Bookmark := ADataSet.GetBookmark;
      try
        ADataSet.First;
        while not ADataSet.EOF do
        begin
          if Field.IsNull then Value := ''
          else if Field.DataType in [ftWideString, ftFixedWideChar] then
            Value := TrimRight(UTF8Encode(Field.AsWideString))
          else Value := TrimRight(Field.AsString);
          if (Field.DataType in [ftString, ftFixedChar]) and
             (Field is TStringField) and
             (TStringField(Field).CodePage <> CP_UTF8) then
            for I := 1 to Length(Value) do
              if Ord(Value[I]) > 127 then
                raise EDatabaseError.Create(
                  'Die Kodierung von ' + ADescription + ' ist nicht verfügbar.');
          if (Value <> '') and
             (FindInvalidUTF8Codepoint(PChar(Value), Length(Value)) <> -1) then
            raise EDatabaseError.Create('Das ' + ADescription + ' enthält ungültiges UTF-8.');
          Values.Add(Value);
          ADataSet.Next;
        end;
      finally
        if HasBookmark then
        begin
          try
            ADataSet.GotoBookmark(Bookmark);
          finally
            ADataSet.FreeBookmark(Bookmark);
          end;
        end
        else if not ADataSet.IsEmpty then
        begin
          if WasEOF then
          begin
            ADataSet.Last;
            ADataSet.Next;
          end
          else if WasBOF then
          begin
            ADataSet.First;
            ADataSet.Prior;
          end;
        end;
      end;
    finally
      ADataSet.EnableControls;
    end;
    AValues.Assign(Values);
  finally
    Values.Free;
  end;
end;

type
  TConfiguredPersonMap = specialize TDictionary<LongInt, TConfiguredParentInfo>;
  TConfiguredRelativeNode = record
    Number: LongInt;
    Surname, GivenNames, Familienname, Beruf, Lebensort, Geburtsort,
      Sterbeort: string;
    BirthYear, BaptismYear, DeathYear, BurialYear: string;
    Father, Mother: LongInt;
    Gender: Char;
    Ambiguous: Boolean;
  end;
  TConfiguredRelativeNodeMap =
    specialize TDictionary<LongInt, TConfiguredRelativeNode>;
  TConfiguredRelativeNumbers = array of LongInt;

  TPlausibilitaetsPersonRow = record
    Nummer, Vater, Mutter: Integer;
    Name, Vornamen, Gebtag, Gebmonat, Gebjahr, Gebort,
      Tauftag, Taufmonat, Taufjahr, Taufort,
      Sttag, Stmonat, Stjahr, Stort,
      Begtag, Begmonat, Begjahr, Begort,
      Geschlecht, Rufname, Lebt: string;
  end;
  TPlausibilitaetsPersonRows = array of TPlausibilitaetsPersonRow;
  TPlausibilitaetsEheRow = record
    Nummer, Epnum: Integer;
    Hort, Saort, Schort, Hjahr, Sajahr, Schjahr: string;
  end;
  TPlausibilitaetsEheRows = array of TPlausibilitaetsEheRow;

  TPersonenlistenDuplikatDaten = class(TInterfacedObject,
    IPersonenlistenDuplikatDaten)
  private
    FDaten: TDataModule2;
    FPerson: TPersonenlistenPersonRow;
    FOptionen: TPersonenlistenOptionen;
    FFormatieren: TPersonenlistenOptionenFormatieren;
    FAktiveZeile: string;
    FZeileAktiv: Boolean;
  public
    constructor Create(ADaten: TDataModule2;
      const APerson: TPersonenlistenPersonRow;
      AOptionen: TPersonenlistenOptionen;
      AFormatieren: TPersonenlistenOptionenFormatieren);
    function Name: string;
    function Vornamen: string;
    function Nummer: Integer;
    function OptionenText: string;
    procedure BeginneZeile;
    procedure SetzeZeilentext(const AText: string);
    procedure SpeichereZeile;
  end;

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.DFM}
{$ENDIF}
{$WARN 5024 OFF}

type
  TEntwurfSelectionLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
    procedure DataSetChanged; override;
    procedure DataSetScrolled(Distance: Integer); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TGenealogyDataModuleAdapter = class(TInterfacedObject,
    IGenealogyDataModule, ITemporaryDataModule, IAHW52PictureGalleryRepository)
  private
    FDataModule: TDataModule2;
    FDataModuleObserver: TComponent;
    FPictureDirectory: string;
    FPictureSelection: TDataSource;
    FPictureGeneration: QWord;
    FEntwurf: IPersonenEntwurf;
    FEntwurfSelectionLink: TEntwurfSelectionLink;
    FEntwurfSelectionSource: TDataSource;
    FEntwurfGeneration: QWord;
    FEntwurfBezugspersonVater: Integer;
    FEntwurfBezugspersonMutter: Integer;
    FEntwurfBezugspersonGeschlecht: string;
    FEntwurfPartner: Integer;
    procedure DetachEntwurfSelection;
    procedure EntwurfSelectionChanged(Sender: TObject);
    function ResolveDraftPartner(DataModule: TDataModule2;
      Selection: TDataSource; APersonNumber: Integer): Integer;
    function CommitPersonenEntwurf(const AEntwurf: IPersonenEntwurf;
      const ADaten: TPersonenEntwurfDaten): LongInt;
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
    function RequireDataModule: TDataModule2;
    function BeginnePersonenEntwurf(ABezugspersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const ABezugspersonGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
    function ReadMenuContext: TAHW52MenuContext;
    procedure SelectPersonNumber(ANumber: LongInt);
    procedure TrenneFamilienbeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienMenueArt);
    procedure VerbindeFamilienperson(ABezug, AZiel: LongInt;
      AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoeschePerson(ANummer: LongInt);
    function PruefeKonfiguriertePlausibilitaet(
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln): Integer;
    function PersonenlistenAnzahl: Integer;
    function BereitePersonenlistenScanVor: Integer;
    procedure SchliessePersonenlistenScan(APersonenNummer: Integer);
    procedure ScannePersonenliste(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
      AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
      const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
      out ARasterZeilen: TPersonenlistenRaster);
    function BerichtZeilenAnzahl: Integer;
    procedure LeseBerichtZeilen(AValues: TStrings);
    function OrtslistenPersonenAnzahl: Integer;
    function SammleOrtsliste(const ANameOderOrt: string;
      AAllePersonen, AOrtsliste: Boolean): TStringList;
    procedure SchreibeOrtsliste(AOrte: TStrings);
    procedure SchreibeExcelExport(const ADateiname: string;
      AFortschritt: TListenFortschritt);
    procedure SchreibeSicherung(const ADateiname: string;
      AFortschritt: TListenFortschritt);
    procedure WiederherstellenAusSicherung(const ADateiname: string;
      AFortschritt: TListenFortschritt; AStatus: TSicherungsStatus);
    function SchliesseTabellenLeerlauf: Boolean;
    function OeffneTabellenLeerlauf: Boolean;
    function TabellenLeerlaufGeschlossen: Boolean;
    function BereiteIDAktualisierungVor: LongInt;
    procedure AktualisiereIDs(AAktion: TIDNummernAktion;
      AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
    procedure StellePersonNachIDAktualisierungWieder(ANummer: LongInt);
    procedure OrdneEhenUndKinder(AFortschritt: TListenFortschritt;
      const ARegeln: TFamiliennummerierungsRegeln);
    function SuchePersonFuerFilter(AArt: TPersonenFilterArt;
      const AWert: string): Boolean;
    procedure SetzePersonenfilter(AArt: TPersonenFilterArt;
      const AWert: string);
    procedure FilterAus;
    procedure SetzeDatenschutzfilter(AJahr: Integer);
    function AktivePersonenfilterArt: TPersonenFilterArt;
    function AktivePersonenfilterWert: string;
    function SucheHausnamen(const AName: string): Boolean;
    procedure PositionierePerson(ANummer: Integer);
    procedure SetzeHausnamenfilter(const AName: string);
    function BereiteNichtverknuepfteBeziehungenVor: Integer;
    procedure PositionierePersonenFuerBeziehungssuche;
    procedure SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
      APerson: TBeziehungsPersonEmpfaenger);
    procedure StellePersonNachBeziehungssucheWieder(ANummer: Integer);
    function AktuellePersonNummer: LongInt;
    procedure BereitePartnersucheVor;
    procedure DurchlaufePartnersuche(const AName, AVorname: string;
      AEmpfaenger: TPartnersucheEmpfaenger;
      AMannPruefen: TPartnersucheMannPruefen;
      AVornamePruefen: TPartnersucheVornamePruefen);
    procedure SchliessePartnersucheAb(ANummer: Integer);
    function LeseVerwandtschaftAnzeigePerson(ANummer: Integer;
      out APerson: TVerwandtschaftAnzeigePerson): Boolean;
    function VerwandtschaftspersonenAnzahl: Integer;
    function SindBlutsverwandte(AErste, AZweite: Integer): Boolean;
    function FuehreGlobaleSucheAus(
      const AAuftrag: TGlobaleSucheAuftrag): Integer;
    function GlobaleSuchergebnisseAnzahl: Integer;
    procedure LeseGlobaleSuchergebnisse(
      out AErgebnisse: TGlobaleSucheErgebnisse);
    function GlobaleSuchergebnisseDaten: TDataSet;
    procedure OeffneGlobaleSuchergebnisse;
    procedure SchreibeGlobaleSucheExport(const ADateiname: string);
    function SchreibeAdressenExport(const ADateiname: string; AJahr: Integer;
      AFortschritt: TAdressenExportFortschritt): Integer;
    procedure RenameVorname(const OldValue, NewValue: string);
    procedure MergeVorname(const OldValue, NewValue: string);
    procedure RenameNachname(const OldValue, NewValue: string);
    procedure MergeNachname(const OldValue, NewValue: string);
    procedure RenameOrt(const OldValue, NewValue: string);
    procedure MergeOrt(const OldValue, NewValue: string);
    procedure RenameQuelle(const OldValue, NewValue: string);
    procedure MergeQuelle(const OldValue, NewValue: string);
    procedure RenameBeruf(const OldValue, NewValue: string);
    procedure MergeBeruf(const OldValue, NewValue: string);
    procedure ValidateListWriteRequest(const OldValue, NewValue: string;
      AllowSameValue: Boolean);
    procedure RefuseListWrite;
    procedure RefusePlaceWrite;
    procedure ReadConfiguredSurnames(AValues: TStrings);
    procedure ReadConfiguredPlaces(AValues: TStrings);
    procedure ReadConfiguredHouseNames(AValues: TStrings);
    procedure RefreshConfiguredDerivedLists;
    procedure CloseApplicationDataSets;
    function ReadConfiguredPersonPictures(
      APersonNumber: LongInt): TAHW52PictureImages;
    function ReadConfiguredPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
    function AddConfiguredPersonPicture(APersonNumber: LongInt;
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveConfiguredPersonPicture(APersonNumber: LongInt;
      ASlot: Integer): TAHW52PictureWriteResult;
    function HasConfiguredPictures: Boolean;
    function ConvertConfiguredBmpToJpeg(
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveAllConfiguredPictures(
      const AArchiveFolderName: string): TAHW52PictureBatchResult;
    function ImportConfiguredPictures(
      const ASourceDirectory: string): TAHW52PictureBatchResult;
    function GetPersonenTable: TDataSet;
    function GetPersonenNummer: TField;
    function GetPersonenVater: TField;
    function GetPersonenMutter: TField;
    function GetPersonenName: TField;
    function GetPersonenVornamen: TField;
    function GetEheTable: TDataSet;
    function GetEheNumr: TField;
    function GetEheEpnum: TField;
    function GetPersonenPruefTable: TDataSet;
    function GetPersonenAuswahlTable: TDataSet;
    function GetEheAuswahlTable: TDataSet;
    function GetOrteTable: TDataSet;
    function GetOrteOrt: TField;
    procedure SetOrteIndex(const AIndexName: string);
  public
    constructor Create(ADataModule: TDataModule2);
    destructor Destroy; override;
  end;

  TGenealogyDataModuleObserver = class(TComponent)
  private
    FAdapter: TGenealogyDataModuleAdapter;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    constructor CreateForAdapter(AAdapter: TGenealogyDataModuleAdapter);
  end;

constructor TGenealogyDataModuleObserver.CreateForAdapter(
  AAdapter: TGenealogyDataModuleAdapter);
begin
  inherited Create(nil);
  FAdapter := AAdapter;
end;

procedure TGenealogyDataModuleObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FAdapter.FDataModule) then
    FAdapter.FDataModule := nil;
end;

procedure TEntwurfSelectionLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TEntwurfSelectionLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TEntwurfSelectionLink.DataSetChanged;
begin
  inherited DataSetChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TEntwurfSelectionLink.DataSetScrolled(Distance: Integer);
begin
  inherited DataSetScrolled(Distance);
  if Assigned(FOnChange) then FOnChange(Self);
end;

function MenuFieldText(AField: TField): string;
var
  I: SizeInt;
begin
  if AField = nil then Exit('');
  if not (AField.DataType in [ftString, ftFixedChar, ftWideString,
    ftFixedWideChar]) then Exit('');
  if AField.IsNull then Exit('');
  Result := TrimRight(AField.AsString);
  if (AField is TStringField) and
     (TStringField(AField).CodePage <> CP_UTF8) then
    for I := 1 to Length(Result) do
      if Ord(Result[I]) > 127 then
        raise EDatabaseError.Create(
          'Nicht-ASCII-Text im Personenkontext wird nicht unterstützt.');
end;

function SelectionAktuelleNummer(Selection: TDataSource;
  out ANumber: LongInt; out AName: string): Boolean;
var
  DataSet: TDataSet;
  Field: TField;
begin
  Result := False;
  ANumber := 0;
  AName := '';
  if (Selection = nil) or (Selection.DataSet = nil) or
     not Selection.DataSet.Active or Selection.DataSet.IsEmpty then Exit;
  DataSet := Selection.DataSet;
  Field := DataSet.FindField('Nummer');
  if (Field = nil) or Field.IsNull then Exit;
  ANumber := Field.AsLargeInt;
  Field := DataSet.FindField('Name');
  if (Field <> nil) and not Field.IsNull then AName := Field.AsString;
  Result := ANumber > 0;
end;

constructor TGenealogyDataModuleAdapter.Create(
  ADataModule: TDataModule2);
begin
  inherited Create;
  if ADataModule = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'A genealogy data module is required by the adapter.');
  FDataModule := ADataModule;
  FDataModuleObserver := TGenealogyDataModuleObserver.CreateForAdapter(Self);
  FDataModule.FreeNotification(FDataModuleObserver);
  FEntwurfSelectionLink := TEntwurfSelectionLink.Create;
end;

destructor TGenealogyDataModuleAdapter.Destroy;
begin
  DetachEntwurfSelection;
  if FEntwurf <> nil then
  begin
    FEntwurf.Verwerfen;
    FEntwurf := nil;
  end;
  FreeAndNil(FEntwurfSelectionLink);
  if (FDataModule <> nil) and (FDataModuleObserver <> nil) then
    FDataModule.RemoveFreeNotification(FDataModuleObserver);
  FDataModuleObserver.Free;
  inherited Destroy;
end;

function TGenealogyDataModuleAdapter.RequireDataModule: TDataModule2;
begin
  Result := FDataModule;
  if Result = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module is no longer available.');
end;

procedure TGenealogyDataModuleAdapter.DetachEntwurfSelection;
begin
  if FEntwurfSelectionLink <> nil then
  begin
    FEntwurfSelectionLink.OnChange := nil;
    FEntwurfSelectionLink.DataSource := nil;
  end;
  FEntwurfSelectionSource := nil;
  FEntwurfGeneration := 0;
end;

procedure TGenealogyDataModuleAdapter.EntwurfSelectionChanged(Sender: TObject);
var
  Number: LongInt;
  PersonName: string;
  SelectionValid: Boolean;
begin
  if (FEntwurf = nil) or not FEntwurf.Aktiv then
  begin
    DetachEntwurfSelection;
    Exit;
  end;
  SelectionValid := (FDataModule <> nil) and
    FDataModule.IsConfiguredPersonSelection(FEntwurfSelectionSource) and
    SelectionAktuelleNummer(FEntwurfSelectionSource, Number, PersonName) and
    (Number = FEntwurf.BezugspersonNummer) and
    FDataModule.DataAccessGenerationAvailable and
    (FDataModule.DataAccessGeneration = FEntwurfGeneration);
  if not SelectionValid then
  begin
    FEntwurf.Verwerfen;
    DetachEntwurfSelection;
  end;
end;

function TGenealogyDataModuleAdapter.ResolveDraftPartner(
  DataModule: TDataModule2; Selection: TDataSource;
  APersonNumber: Integer): Integer;
var
  Rows: TConfiguredPartnerships;
  Status: TConfiguredPartnershipStatus;
  I: Integer;
  Partner: Integer;
  Found: Boolean;
begin
  Result := 0;
  if (DataModule = nil) or (Selection = nil) then Exit;
  try
    Status := DataModule.GetConfiguredPartnerships(Selection, Rows);
  except
    Exit(0);
  end;
  if Status <> cpsAvailable then Exit;
  Found := False;
  for I := 0 to High(Rows) do
  begin
    Partner := Rows[I].PartnerNumber;
    if (Partner <= 0) or (Partner = APersonNumber) then Continue;
    if not Found then
    begin
      Result := Partner;
      Found := True;
    end
    else if Partner <> Result then
      Exit(0);
  end;
end;

function TGenealogyDataModuleAdapter.CommitPersonenEntwurf(
  const AEntwurf: IPersonenEntwurf;
  const ADaten: TPersonenEntwurfDaten): LongInt;
var
  DataModule: TDataModule2;
  Number: LongInt;
  PersonName: string;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  if (AEntwurf = nil) or (FEntwurf = nil) or (AEntwurf <> FEntwurf) then
    raise EDataModuleWriteState.Create(
      'Der Personenentwurf ist nicht mehr aktiv.');
  if not DataModule.IsConfiguredTenantWritable or
     not DataModule.CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  if not DataModule.IsConfiguredPersonSelection(FEntwurfSelectionSource) then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personenauswahl ist für den Entwurf nicht verfügbar.');
  if AEntwurf.Beziehung <> npbAllgemein then
  begin
    if not SelectionAktuelleNummer(FEntwurfSelectionSource, Number,
      PersonName) or (Number <> AEntwurf.BezugspersonNummer) then
    begin
      FEntwurf.Verwerfen;
      DetachEntwurfSelection;
      raise EDataModuleWriteState.Create(
        'Die Bezugsperson wurde gewechselt; der Personenentwurf wurde verworfen.');
    end;
  end;
  Selection := FEntwurfSelectionSource;
  Result := DataModule.CommitConfiguredPersonDraft(Selection,
    FEntwurfGeneration, AEntwurf.BezugspersonNummer, AEntwurf.Beziehung,
    FEntwurfBezugspersonGeschlecht, FEntwurfBezugspersonVater,
    FEntwurfBezugspersonMutter, FEntwurfPartner, ADaten);
  { Die Auswahl bleibt bei Personenentwuerfen auf der Bezugsperson; ein
    freier Datensatz wird anschliessend selbst ausgewaehlt. }
  DetachEntwurfSelection;
  try
    if AEntwurf.Beziehung = npbAllgemein then
    begin
      DataModule.ReloadConfiguredPersonSelection(Selection);
      DataModule.SelectConfiguredPersonNumber(Selection, Result);
    end
    else
      DataModule.RefreshConfiguredPersonSelection(Selection,
        AEntwurf.BezugspersonNummer);
  except
    { Der Commit ist bereits erfolgreich; ein fehlgeschlagenes Neuladen darf
      nicht als Schreibfehler gemeldet werden. }
  end;
end;

function TGenealogyDataModuleAdapter.BeginnePersonenEntwurf(
  ABezugspersonNummer: Integer; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht: string; AVaterNummer,
  AMutterNummer: Integer): IPersonenEntwurf;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Number: LongInt;
  PersonName, Gender: string;
  Partner: Integer;
  Bezug, Vater, Mutter: Integer;
begin
  DataModule := RequireDataModule;
  if not DataModule.IsConfiguredTenantWritable or
     not DataModule.CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  if (FEntwurf <> nil) and FEntwurf.Aktiv then
    raise EDataModuleWriteState.Create(
      'Es ist bereits ein Personenentwurf aktiv.');
  DetachEntwurfSelection;
  FEntwurf := nil;

  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personenauswahl ist für den Entwurf nicht verfügbar.');
  PersonName := '';
  Bezug := ABezugspersonNummer;
  Vater := AVaterNummer;
  Mutter := AMutterNummer;
  Gender := UpperCase(Trim(ABezugspersonGeschlecht));
  if ABeziehung = npbAllgemein then
  begin
    Bezug := 0;
    Vater := 0;
    Mutter := 0;
    Gender := '';
  end
  else
  begin
    if not SelectionAktuelleNummer(Selection, Number, PersonName) or
       (Number <> ABezugspersonNummer) then
      raise EDataModuleWriteRequestInvalid.Create(
        'Die Bezugsperson ist nicht die aktuell ausgewählte Person.');
    if ABezugspersonNummer <= 0 then
      raise EDataModuleWriteRequestInvalid.Create(
        'Für einen Personenentwurf muss eine aktuelle Person ausgewählt sein.');
  end;

  Partner := 0;
  if ABeziehung = npbKind then
    Partner := ResolveDraftPartner(DataModule, Selection, Bezug);

  FEntwurfBezugspersonVater := Vater;
  FEntwurfBezugspersonMutter := Mutter;
  FEntwurfBezugspersonGeschlecht := Gender;
  FEntwurfPartner := Partner;
  FEntwurfGeneration := DataModule.FDataAccessGeneration;
  FEntwurf := TPersonenEntwurf.Create(Selection.DataSet,
    Bezug, ABeziehung, Gender, PersonName,
    Vater, Mutter, Partner,
    DataModule.PersonenEntwurfVaterNachnameUebernehmen,
    @CommitPersonenEntwurf);
  FEntwurfSelectionSource := Selection;
  if ABeziehung <> npbAllgemein then
  begin
    FEntwurfSelectionLink.OnChange := @EntwurfSelectionChanged;
    FEntwurfSelectionLink.DataSource := Selection;
  end;
  Result := FEntwurf;
end;

function TGenealogyDataModuleAdapter.ReadMenuContext: TAHW52MenuContext;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  DataSet: TDataSet;
  Number: LongInt;
  PersonName: string;
  Father, Mother: TConfiguredParentInfo;
  Rows: TConfiguredPartnerships;
  Children: TConfiguredChildren;
  FatherField, MotherField: TConfiguredChildFieldStatus;
  Ambiguous: Boolean;
  I: Integer;
  Relation: TAHW52MenuRelation;
  Personenname, Geburtsjahr, Sterbejahr: string;

  procedure AddRelation(const ARelation: TAHW52MenuRelation);
  var
    K: Integer;
  begin
    for K := 0 to High(Result.Relationen) do
      if (Result.Relationen[K].ZielNummer = ARelation.ZielNummer) and
         (Result.Relationen[K].Art = ARelation.Art) then Exit;
    SetLength(Result.Relationen, Length(Result.Relationen) + 1);
    Result.Relationen[High(Result.Relationen)] := ARelation;
  end;
begin
  Result := Default(TAHW52MenuContext);
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then Exit;
  Result.MandantOffen := True;
  Result.Schreibbar := DataModule.IsConfiguredTenantWritable and
    DataModule.CanWriteConfiguredPerson and
    DataModule.CanWriteConfiguredPartnership;
  if not SelectionAktuelleNummer(Selection, Number, PersonName) then Exit;
  DataSet := Selection.DataSet;
  Result.PersonAktiv := True;
  Result.PersonNummer := Number;
  Result.Name := PersonName;
  Result.Vornamen := MenuFieldText(DataSet.FindField('Vornamen'));
  Result.Geschlecht := MenuFieldText(DataSet.FindField('Geschlecht'));
  if DataSet.FindField('Vater') <> nil then
    Result.VaterNummer := DataSet.FieldByName('Vater').AsLargeInt;
  if DataSet.FindField('Mutter') <> nil then
    Result.MutterNummer := DataSet.FieldByName('Mutter').AsLargeInt;

  try
    DataModule.GetConfiguredParentDetails(Selection, Father, Mother);
    if Father.Status = cprFound then
    begin
      ErzeugePersonenKursbezeichnung(Father.Surname, Father.GivenNames,
        Father.Familienname, Father.BirthYear, Father.BaptismYear,
        Father.DeathYear, Father.BurialYear, Personenname, Geburtsjahr,
        Sterbejahr);
      Result.VaterName := Personenname +
        PersonenJahresklammern(Geburtsjahr, Sterbejahr);
    end;
    if Mother.Status = cprFound then
    begin
      ErzeugePersonenKursbezeichnung(Mother.Surname, Mother.GivenNames,
        Mother.Familienname, Mother.BirthYear, Mother.BaptismYear,
        Mother.DeathYear, Mother.BurialYear, Personenname, Geburtsjahr,
        Sterbejahr);
      Result.MutterName := Personenname +
        PersonenJahresklammern(Geburtsjahr, Sterbejahr);
    end;
  except
    { Namensaufloesung ist nur fuer die Menuebeschriftung; Fehler duerfen
      die Menueanzeige nicht blockieren. }
  end;

  try
    if DataModule.GetConfiguredPartnerships(Selection, Rows) = cpsAvailable then
      for I := 0 to High(Rows) do
      begin
        if (Rows[I].PartnerNumber <= 0) or
           (Rows[I].PartnerNumber = Number) then Continue;
        Relation := Default(TAHW52MenuRelation);
        Relation.ZielNummer := Rows[I].PartnerNumber;
        Relation.Name := Rows[I].Surname;
        Relation.Vornamen := Rows[I].GivenNames;
        Relation.Art := fmPartner;
        Relation.Verbunden := True;
        AddRelation(Relation);
      end;
  except
    { Partnerschaftsaufloesung ist optional. }
  end;

  try
    if DataModule.GetConfiguredChildren(Selection, FatherField, MotherField,
      Children, Ambiguous) = ccsAvailable then
      for I := 0 to High(Children) do
      begin
        if Children[I].IsAdoptive or (Children[I].Number <= 0) or
           (Children[I].Number = Number) then Continue;
        Relation := Default(TAHW52MenuRelation);
        Relation.ZielNummer := Children[I].Number;
        Relation.Name := Children[I].Surname;
        Relation.Vornamen := Children[I].GivenNames;
        Relation.Art := fmKindBiologisch;
        Relation.Verbunden := True;
        AddRelation(Relation);
      end;
  except
    { Kinderaufloesung ist optional. }
  end;
end;

procedure TGenealogyDataModuleAdapter.SelectPersonNumber(ANumber: LongInt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if ANumber <= 0 then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die Zielpersonennummer ist ungültig.');
  if DataModule.SelectConfiguredPersonNumber(Selection, ANumber) <> cpnFound then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Zielperson ist nicht eindeutig verfügbar.');
end;

procedure TGenealogyDataModuleAdapter.TrenneFamilienbeziehung(
  ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Generation: QWord;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Generation := DataModule.DataAccessGeneration;
  DataModule.TrenneConfiguredFamilienbeziehung(Selection, Generation,
    ABezug, AZiel, AArt);
  try
    DataModule.RefreshConfiguredPersonSelection(Selection, ABezug);
  except
    { Die Aenderung ist bereits gespeichert. }
  end;
end;

procedure TGenealogyDataModuleAdapter.VerbindeFamilienperson(
  ABezug, AZiel: LongInt; AArt: TFamilienVerknuepfung);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Generation: QWord;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Generation := DataModule.DataAccessGeneration;
  DataModule.VerbindeConfiguredFamilienperson(Selection, Generation,
    ABezug, AZiel, AArt);
  try
    DataModule.RefreshConfiguredPersonSelection(Selection, ABezug);
  except
    { Die Änderung ist bereits gespeichert. }
  end;
end;

procedure TGenealogyDataModuleAdapter.EntferneBiologischeEltern(
  ANummer: LongInt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Generation: QWord;
  CurrentNumber: LongInt;
  CurrentName: string;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfǬgbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfǬgbar.');
  SelectionAktuelleNummer(Selection, CurrentNumber, CurrentName);
  Generation := DataModule.DataAccessGeneration;
  DataModule.EntferneConfiguredBiologischeEltern(Selection, Generation,
    ANummer);
  if CurrentNumber > 0 then
  try
    DataModule.RefreshConfiguredPersonSelection(Selection, CurrentNumber);
  except
    { Die Änderung ist bereits gespeichert. }
  end;
end;

procedure TGenealogyDataModuleAdapter.LoeschePerson(ANummer: LongInt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Generation: QWord;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Generation := DataModule.DataAccessGeneration;
  DataModule.LoescheConfiguredPerson(Selection, Generation, ANummer);
  DataModule.ReloadConfiguredPersonSelection(Selection);
end;

function TGenealogyDataModuleAdapter.PruefeKonfiguriertePlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln): Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Result := DataModule.PruefeConfiguredPlausibilitaet(AFortschritt, AZeile,
    ARegeln);
end;

function TGenealogyDataModuleAdapter.PersonenlistenAnzahl: Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.PersonenlistenAnzahl;
end;

function TGenealogyDataModuleAdapter.BereitePersonenlistenScanVor: Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.BereitePersonenlistenScanVor;
end;

procedure TGenealogyDataModuleAdapter.SchliessePersonenlistenScan(
  APersonenNummer: Integer);
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  if not DataModule.DataAccessGenerationAvailable then Exit;
  DataModule.SchliessePersonenlistenScan(APersonenNummer);
end;

procedure TGenealogyDataModuleAdapter.ScannePersonenliste(
  APersonenlistenArt: TPersonenlistenArt; AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
  AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
  const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
  out ARasterZeilen: TPersonenlistenRaster);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  ARasterZeilen := nil;
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.ScannePersonenliste(APersonenlistenArt, AOptionen, AFortschritt,
    AOptionenFormatieren, AEinzelpersonFormatieren, ADuplikate,
    ARasterZeilen);
end;

function TGenealogyDataModuleAdapter.BerichtZeilenAnzahl: Integer;
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  if not DataModule.DataAccessGenerationAvailable then Exit(0);
  Result := DataModule.BerichtZeilenAnzahl;
end;

procedure TGenealogyDataModuleAdapter.LeseBerichtZeilen(AValues: TStrings);
var
  DataModule: TDataModule2;
begin
  if AValues = nil then raise EArgumentNilException.Create('AValues');
  DataModule := RequireDataModule;
  if not DataModule.DataAccessGenerationAvailable then
  begin
    AValues.Clear;
    Exit;
  end;
  DataModule.LeseBerichtZeilen(AValues);
end;

function TGenealogyDataModuleAdapter.OrtslistenPersonenAnzahl: Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.OrtslistenPersonenAnzahl;
end;

function TGenealogyDataModuleAdapter.SammleOrtsliste(
  const ANameOderOrt: string; AAllePersonen,
  AOrtsliste: Boolean): TStringList;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.SammleOrtsliste(ANameOderOrt, AAllePersonen, AOrtsliste);
end;

procedure TGenealogyDataModuleAdapter.SchreibeOrtsliste(AOrte: TStrings);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SchreibeOrtsliste(AOrte);
end;

procedure TGenealogyDataModuleAdapter.SchreibeExcelExport(
  const ADateiname: string; AFortschritt: TListenFortschritt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SchreibeExcelExport(ADateiname, AFortschritt);
end;

procedure TGenealogyDataModuleAdapter.SchreibeSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant ge�ffnet.');
  DataModule.SchreibeSicherung(ADateiname, AFortschritt);
end;

procedure TGenealogyDataModuleAdapter.WiederherstellenAusSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt;
  AStatus: TSicherungsStatus);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant ge�ffnet.');
  if not DataModule.IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgesch�tzt.');
  DataModule.WiederherstellenAusSicherung(ADateiname, AFortschritt, AStatus);
  try
    DataModule.ReloadConfiguredPersonSelection(Selection);
    DataModule.RefreshConfiguredDerivedLists;
  except
    { Die Daten sind bereits wiederhergestellt; die Anzeige wird beim
      naechsten Aktualisieren nachgezogen. }
  end;
end;

function TGenealogyDataModuleAdapter.SchliesseTabellenLeerlauf: Boolean;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  Result := False;
  DataModule := FDataModule;
  if DataModule = nil then Exit;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then Exit;
  Result := DataModule.SchliesseTabellenLeerlauf;
end;

function TGenealogyDataModuleAdapter.OeffneTabellenLeerlauf: Boolean;
var
  DataModule: TDataModule2;
begin
  Result := False;
  DataModule := FDataModule;
  if DataModule = nil then Exit;
  Result := DataModule.OeffneTabellenLeerlauf;
end;

function TGenealogyDataModuleAdapter.TabellenLeerlaufGeschlossen: Boolean;
var
  DataModule: TDataModule2;
begin
  Result := False;
  DataModule := FDataModule;
  if DataModule = nil then Exit;
  Result := DataModule.TabellenLeerlaufGeschlossen;
end;

function TGenealogyDataModuleAdapter.BereiteIDAktualisierungVor: LongInt;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.BereiteIDAktualisierungVor;
end;

procedure TGenealogyDataModuleAdapter.AktualisiereIDs(
  AAktion: TIDNummernAktion; AFortschritt: TListenFortschritt;
  ARegel: TIDNummernRegel);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Generation: QWord;
  CurrentNumber: LongInt;
  CurrentName: string;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  SelectionAktuelleNummer(Selection, CurrentNumber, CurrentName);
  Generation := DataModule.DataAccessGeneration;
  DataModule.AktualisiereConfiguredIDs(Selection, Generation, AAktion,
    AFortschritt, ARegel);
  if CurrentNumber > 0 then
  try
    DataModule.RefreshConfiguredPersonSelection(Selection, CurrentNumber);
  except
    { Die Änderung ist bereits gespeichert. }
  end;
end;

procedure TGenealogyDataModuleAdapter.StellePersonNachIDAktualisierungWieder(
  ANummer: LongInt);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then Exit;
  DataModule.SelectConfiguredPersonNumber(Selection, ANummer);
end;

procedure TGenealogyDataModuleAdapter.OrdneEhenUndKinder(
  AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
  Generation: QWord;
  CurrentNumber: LongInt;
  CurrentName: string;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Personenauswahl ist nicht verfügbar.');
  if not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  SelectionAktuelleNummer(Selection, CurrentNumber, CurrentName);
  Generation := DataModule.DataAccessGeneration;
  DataModule.OrdneConfiguredEhenUndKinder(Selection, Generation, AFortschritt,
    ARegeln);
  if CurrentNumber > 0 then
  try
    DataModule.RefreshConfiguredPersonSelection(Selection, CurrentNumber);
  except
    { Die Änderung ist bereits gespeichert. }
  end;
end;

function TGenealogyDataModuleAdapter.SuchePersonFuerFilter(
  AArt: TPersonenFilterArt; const AWert: string): Boolean;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.SuchePersonFuerFilter(AArt, AWert);
end;

procedure TGenealogyDataModuleAdapter.SetzePersonenfilter(
  AArt: TPersonenFilterArt; const AWert: string);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SetzePersonenfilter(AArt, AWert);
end;

procedure TGenealogyDataModuleAdapter.FilterAus;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.FilterAus;
end;

procedure TGenealogyDataModuleAdapter.SetzeDatenschutzfilter(AJahr: Integer);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SetzeDatenschutzfilter(AJahr);
end;

function TGenealogyDataModuleAdapter.AktivePersonenfilterArt:
  TPersonenFilterArt;
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  if not DataModule.DataAccessGenerationAvailable then Exit(pfaKein);
  Result := DataModule.AktivePersonenfilterArt;
end;

function TGenealogyDataModuleAdapter.AktivePersonenfilterWert: string;
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  if not DataModule.DataAccessGenerationAvailable then Exit('');
  Result := DataModule.AktivePersonenfilterWert;
end;

function TGenealogyDataModuleAdapter.SucheHausnamen(
  const AName: string): Boolean;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.SucheHausnamen(AName);
end;

procedure TGenealogyDataModuleAdapter.PositionierePerson(ANummer: Integer);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.PositionierePerson(ANummer);
end;

procedure TGenealogyDataModuleAdapter.SetzeHausnamenfilter(
  const AName: string);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SetzeHausnamenfilter(AName);
end;

function TGenealogyDataModuleAdapter.BereiteNichtverknuepfteBeziehungenVor:
  Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.BereiteNichtverknuepfteBeziehungenVor;
end;

procedure TGenealogyDataModuleAdapter.PositionierePersonenFuerBeziehungssuche;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.PositionierePersonenFuerBeziehungssuche;
end;

procedure TGenealogyDataModuleAdapter.SucheNichtverknuepfteBeziehungen(
  var ANummer: Integer; APerson: TBeziehungsPersonEmpfaenger);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SucheNichtverknuepfteBeziehungen(ANummer, APerson);
end;

procedure TGenealogyDataModuleAdapter.StellePersonNachBeziehungssucheWieder(
  ANummer: Integer);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.StellePersonNachBeziehungssucheWieder(ANummer);
end;

function TGenealogyDataModuleAdapter.AktuellePersonNummer: LongInt;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.AktuellePersonNummer;
end;

procedure TGenealogyDataModuleAdapter.BereitePartnersucheVor;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.BereitePartnersucheVor;
end;

procedure TGenealogyDataModuleAdapter.DurchlaufePartnersuche(
  const AName, AVorname: string; AEmpfaenger: TPartnersucheEmpfaenger;
  AMannPruefen: TPartnersucheMannPruefen;
  AVornamePruefen: TPartnersucheVornamePruefen);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.DurchlaufePartnersuche(AName, AVorname, AEmpfaenger,
    AMannPruefen, AVornamePruefen);
end;

procedure TGenealogyDataModuleAdapter.SchliessePartnersucheAb(
  ANummer: Integer);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SchliessePartnersucheAb(ANummer);
end;

function TGenealogyDataModuleAdapter.LeseVerwandtschaftAnzeigePerson(
  ANummer: Integer; out APerson: TVerwandtschaftAnzeigePerson): Boolean;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.LeseVerwandtschaftAnzeigePerson(ANummer, APerson);
end;

function TGenealogyDataModuleAdapter.VerwandtschaftspersonenAnzahl: Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.VerwandtschaftspersonenAnzahl;
end;

function TGenealogyDataModuleAdapter.SindBlutsverwandte(
  AErste, AZweite: Integer): Boolean;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.SindBlutsverwandt(AErste, AZweite);
end;

function TGenealogyDataModuleAdapter.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.FuehreGlobaleSucheAus(AAuftrag);
end;

function TGenealogyDataModuleAdapter.GlobaleSuchergebnisseAnzahl: Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.GlobaleSuchergebnisseAnzahl;
end;

procedure TGenealogyDataModuleAdapter.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.LeseGlobaleSuchergebnisse(AErgebnisse);
end;

function TGenealogyDataModuleAdapter.GlobaleSuchergebnisseDaten: TDataSet;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.GlobaleSuchergebnisseDaten;
end;

procedure TGenealogyDataModuleAdapter.OeffneGlobaleSuchergebnisse;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.OeffneGlobaleSuchergebnisse;
end;

procedure TGenealogyDataModuleAdapter.SchreibeGlobaleSucheExport(
  const ADateiname: string);
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataModule.SchreibeGlobaleSucheExport(ADateiname);
end;

function TGenealogyDataModuleAdapter.SchreibeAdressenExport(
  const ADateiname: string; AJahr: Integer;
  AFortschritt: TAdressenExportFortschritt): Integer;
var
  DataModule: TDataModule2;
  Selection: TDataSource;
begin
  DataModule := RequireDataModule;
  Selection := DataModule.FConfiguredSelectionSource;
  if not DataModule.IsConfiguredPersonSelection(Selection) or
     not DataModule.DataAccessGenerationAvailable then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := DataModule.SchreibeAdressenExport(ADateiname, AJahr, AFortschritt);
end;

function TGenealogyDataModuleAdapter.ReadPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  if (FPictureDirectory = '') or
     not DataModule.DataAccessGenerationAvailable or
     (FPictureGeneration <> DataModule.FDataAccessGeneration) or
     not DataModule.IsConfiguredPersonSelection(FPictureSelection) or
     (DataModule.ReadOnlyPersonSelectionDirectory <> FPictureDirectory) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Bildquelle des Mandanten ist nicht mehr verfügbar.');
  Result := DataModule.ReadConfiguredPersonPictures(APersonNumber);
end;

function TGenealogyDataModuleAdapter.ReadConfiguredPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
begin
  Result := RequireDataModule.ReadConfiguredPersonPictures(APersonNumber);
end;

function TGenealogyDataModuleAdapter.ReadConfiguredPersonEditPictures(
  APersonNumber: LongInt): TAHW52EditPictureImages;
begin
  Result := RequireDataModule.ReadConfiguredPersonEditPictures(APersonNumber);
end;

function TGenealogyDataModuleAdapter.AddConfiguredPersonPicture(
  APersonNumber: LongInt;
  const ASourceFileName: string): TAHW52PictureWriteResult;
begin
  Result := RequireDataModule.AddConfiguredPersonPicture(APersonNumber,
    ASourceFileName);
end;

function TGenealogyDataModuleAdapter.RemoveConfiguredPersonPicture(
  APersonNumber: LongInt; ASlot: Integer): TAHW52PictureWriteResult;
begin
  Result := RequireDataModule.RemoveConfiguredPersonPicture(APersonNumber,
    ASlot);
end;

function TGenealogyDataModuleAdapter.HasConfiguredPictures: Boolean;
begin
  Result := RequireDataModule.HasConfiguredPictures;
end;

function TGenealogyDataModuleAdapter.ConvertConfiguredBmpToJpeg(
  const ASourceFileName: string): TAHW52PictureWriteResult;
begin
  Result := RequireDataModule.ConvertConfiguredBmpToJpeg(ASourceFileName);
end;

function TGenealogyDataModuleAdapter.RemoveAllConfiguredPictures(
  const AArchiveFolderName: string): TAHW52PictureBatchResult;
begin
  Result := RequireDataModule.RemoveAllConfiguredPictures(
    AArchiveFolderName);
end;

function TGenealogyDataModuleAdapter.ImportConfiguredPictures(
  const ASourceDirectory: string): TAHW52PictureBatchResult;
begin
  Result := RequireDataModule.ImportConfiguredPictures(ASourceDirectory);
end;

function CreateConfiguredPictureDataModuleAdapter(
  ADataModule: TDataModule2): IAHW52PictureGalleryRepository;
var
  Adapter: TGenealogyDataModuleAdapter;
begin
  Adapter := TGenealogyDataModuleAdapter.Create(ADataModule);
  Result := Adapter;
  Adapter.FPictureSelection := ADataModule.OpenConfiguredPersonSelection;
  Adapter.FPictureDirectory := ADataModule.ReadOnlyPersonSelectionDirectory;
  Adapter.FPictureGeneration := ADataModule.FDataAccessGeneration;
  if not ADataModule.IsConfiguredPersonSelection(Adapter.FPictureSelection) or
     (Adapter.FPictureDirectory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für die Bildquelle ist ein geöffneter Mandant erforderlich.');
end;

procedure TGenealogyDataModuleAdapter.RefuseListWrite;
begin
  RequireDataModule;
  raise EDataModuleWriteUnavailable.Create(
    'Global list changes are not yet available.');
end;

procedure TGenealogyDataModuleAdapter.RefusePlaceWrite;
begin
  RequireDataModule;
  raise EDataModuleWriteUnavailable.Create(
    'Place list changes are unavailable: ort_ key comparison is not yet verified.');
end;

procedure TGenealogyDataModuleAdapter.ValidateListWriteRequest(
  const OldValue, NewValue: string; AllowSameValue: Boolean);
begin
  if Trim(OldValue) = '' then
    raise EDataModuleWriteRequestInvalid.Create(
      'The old list value must not be empty.');
  if Trim(NewValue) = '' then
    raise EDataModuleWriteRequestInvalid.Create(
      'The new list value must not be empty.');
  if not AllowSameValue and (OldValue = NewValue) then
    raise EDataModuleWriteRequestInvalid.Create(
      'A list value cannot be merged into itself.');
end;

procedure TGenealogyDataModuleAdapter.RenameVorname(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, True);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.MergeVorname(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, False);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.RenameNachname(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, True);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.MergeNachname(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, False);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.RenameOrt(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, True);
  RefusePlaceWrite;
end;

procedure TGenealogyDataModuleAdapter.MergeOrt(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, False);
  RefusePlaceWrite;
end;

procedure TGenealogyDataModuleAdapter.RenameQuelle(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, True);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.MergeQuelle(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, False);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.RenameBeruf(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, True);
  RefuseListWrite;
end;

procedure TGenealogyDataModuleAdapter.MergeBeruf(
  const OldValue, NewValue: string);
begin
  ValidateListWriteRequest(OldValue, NewValue, False);
  RefuseListWrite;
end;

procedure TDataModule2.ValidateMarriageSchema(
  DataSet: TDataSet);
var
  Field: TField;

  procedure RequireField(const FieldName: string;
    const ExpectedType: TFieldType);
  begin
    Field := DataSet.FieldByName(FieldName);
    if Field.DataType <> ExpectedType then
      raise EDataModuleWriteUnavailable.CreateFmt(
        'Table5 field "%s" has type %d; expected type %d.',
        [FieldName, Ord(Field.DataType), Ord(ExpectedType)]);
  end;

begin
  if DataSet = nil then
    raise EDataModuleWriteUnavailable.Create(
      'A marriage schema dataset is not available.');
  if not DataSet.Active then
    raise EDataModuleWriteUnavailable.Create(
      'The marriage schema dataset must be active.');

  RequireField('Numr', ftAutoInc);
  RequireField('Nummer', ftInteger);
  RequireField('Epnum', ftInteger);
  RequireField('Htag', ftString);
  RequireField('Hmonat', ftString);
  RequireField('Hjahr', ftString);
  RequireField('Hort', ftString);
  RequireField('Trauz', ftString);
  RequireField('Satag', ftString);
  RequireField('Samonat', ftString);
  RequireField('Sajahr', ftString);
  RequireField('Saort', ftString);
  RequireField('Satrauz', ftString);
  RequireField('Verbind', ftString);
  RequireField('Schtag', ftString);
  RequireField('Schmonat', ftString);
  RequireField('Schjahr', ftString);
  RequireField('Schort', ftString);
  RequireField('Hqu', ftString);
  RequireField('Saqu', ftString);
  RequireField('Schqu', ftString);
end;

procedure TDataModule2.AppendMarriageRecord(
  Query: TSQLQuery; const TableName: string;
  const PersonNumber, PartnerNumber: Integer; const Details: TMarriageDetails);
const
  DetailNames: array[0..17] of string =
    ('Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz', 'Satag', 'Samonat', 'Sajahr',
     'Saort', 'Satrauz', 'Verbind', 'Schtag', 'Schmonat', 'Schjahr', 'Schort',
     'Hqu', 'Saqu', 'Schqu');
var
  DetailValues: array[0..17] of string;
  Columns, Parameters: string;
  I: Integer;
begin
  DetailValues[0] := Details.Htag;
  DetailValues[1] := Details.Hmonat;
  DetailValues[2] := Details.Hjahr;
  DetailValues[3] := Details.Hort;
  DetailValues[4] := Details.Trauz;
  DetailValues[5] := Details.Satag;
  DetailValues[6] := Details.Samonat;
  DetailValues[7] := Details.Sajahr;
  DetailValues[8] := Details.Saort;
  DetailValues[9] := Details.Satrauz;
  DetailValues[10] := Details.Verbind;
  DetailValues[11] := Details.Schtag;
  DetailValues[12] := Details.Schmonat;
  DetailValues[13] := Details.Schjahr;
  DetailValues[14] := Details.Schort;
  DetailValues[15] := Details.Hqu;
  DetailValues[16] := Details.Saqu;
  DetailValues[17] := Details.Schqu;

  Columns := 'Nummer, Epnum';
  Parameters := ':Nummer, :Epnum';
  for I := Low(DetailNames) to High(DetailNames) do
  begin
    Columns := Columns + ', ' + DetailNames[I];
    Parameters := Parameters + ', :' + DetailNames[I];
  end;
  Query.SQL.Text := 'INSERT INTO ' + TableName + ' (' + Columns +
    ') VALUES (' + Parameters + ')';
  Query.Params.ParamByName('Nummer').AsInteger := PersonNumber;
  Query.Params.ParamByName('Epnum').AsInteger := PartnerNumber;
  for I := Low(DetailNames) to High(DetailNames) do
    Query.Params.ParamByName(DetailNames[I]).AsString := DetailValues[I];
  Query.ExecSQL;
end;

procedure TDataModule2.WriteMarriagePair(
  const PersonNumber, PartnerNumber: Integer; const Details: TMarriageDetails);
var
  SourceTable: TSQLTable;
  OperationQuery: TSQLQuery;
  SourceTransaction, OperationTransaction: TSQLTransaction;
  Connection: TSQLConnection;
  OriginalFailure: string;
begin
  if PersonNumber <= 0 then
    raise EDataModuleWriteRequestInvalid.Create(
      'A marriage requires a positive person number.');
  if PartnerNumber <= 0 then
    raise EDataModuleWriteRequestInvalid.Create(
      'A marriage requires a positive partner number.');
  if PersonNumber = PartnerNumber then
    raise EDataModuleWriteRequestInvalid.Create(
      'A person cannot be connected to themselves.');

  SourceTable := Table5;
  if SourceTable = nil then
    raise EDataModuleTransactionUnavailable.Create(
      'Table5 is not available for marriage-pair writes.');
  if SourceTable.ReadOnly or
    ((SourceTable.Database is TDBParadoxConnection) and
    TDBParadoxConnection(SourceTable.Database).ReadOnlyAccess) then
    raise EDataModuleWriteUnavailable.Create(
      'Marriage-pair writes are unavailable for a read-only tenant.');
  if SourceTable.Active and (SourceTable.State <> dsBrowse) then
    raise EDataModuleWriteState.Create(
      'Table5 must be in browse state before a marriage-pair write.');

  if not (SourceTable.Database is TSQLConnection) then
    raise EDataModuleTransactionUnavailable.Create(
      'Table5 has no SQLDB connection for a marriage-pair operation.');
  Connection := TSQLConnection(SourceTable.Database);
  if not (SourceTable.Transaction is TSQLTransaction) then
    raise EDataModuleTransactionUnavailable.Create(
      'Table5 has no SQLDB transaction for a marriage-pair operation.');
  SourceTransaction := TSQLTransaction(SourceTable.Transaction);

  { DBParadox transactions have independent provider handles. Other providers
    must not be asked to overlap transactions on this shared connection. }
  if not (Connection is TDBParadoxConnection) then
  begin
    if SourceTable.Active then
      raise EDataModuleTransactionUnavailable.Create(
        'Table5 must be closed before this provider can own its write ' +
        'transaction.');
    if SourceTransaction.Active then
      raise EDataModuleTransactionUnavailable.Create(
        'Marriage-pair writes cannot adopt the existing Table5 transaction.');
  end;

  OperationTransaction := TSQLTransaction.Create(nil);
  OperationQuery := TSQLQuery.Create(nil);
  try
    try
      OperationTransaction.Options := [stoExplicitStart];
      OperationTransaction.SQLConnection := Connection;
      OperationQuery.SQLConnection := Connection;
      OperationQuery.SQLTransaction := OperationTransaction;
      OperationQuery.ReadOnly := False;

      OperationTransaction.StartTransaction;
      OperationQuery.SQL.Text := 'SELECT * FROM ' + SourceTable.TableName;
      OperationQuery.Open;
      ValidateMarriageSchema(OperationQuery);
      OperationQuery.Close;
      AppendMarriageRecord(OperationQuery, SourceTable.TableName,
        PersonNumber, PartnerNumber, Details);
      AppendMarriageRecord(OperationQuery, SourceTable.TableName,
        PartnerNumber, PersonNumber, Details);
      OperationTransaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if OperationQuery.Active then
            OperationQuery.Close;
          if OperationTransaction.Active then
            OperationTransaction.Rollback;
        except
          on RollbackError: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Marriage-pair write failed (%s); rollback also failed (%s).',
              [OriginalFailure,
               RollbackError.ClassName + ': ' + RollbackError.Message]);
        end;
        raise;
      end;
    end;
  finally
    OperationQuery.Free;
    OperationTransaction.Free;
  end;
end;

function TGenealogyDataModuleAdapter.GetPersonenTable: TDataSet;
begin
  Result := RequireDataModule.Table1;
end;

function TGenealogyDataModuleAdapter.GetPersonenNummer: TField;
begin
  Result := RequireDataModule.Table1Nummer;
end;

function TGenealogyDataModuleAdapter.GetPersonenVater: TField;
begin
  Result := RequireDataModule.Table1Vater;
end;

function TGenealogyDataModuleAdapter.GetPersonenMutter: TField;
begin
  Result := RequireDataModule.Table1Mutter;
end;

function TGenealogyDataModuleAdapter.GetPersonenName: TField;
begin
  Result := RequireDataModule.Table1Name;
end;

function TGenealogyDataModuleAdapter.GetPersonenVornamen: TField;
begin
  Result := RequireDataModule.Table1Vornamen;
end;

function TGenealogyDataModuleAdapter.GetEheTable: TDataSet;
begin
  Result := RequireDataModule.Table5;
end;

function TGenealogyDataModuleAdapter.GetEheNumr: TField;
begin
  Result := RequireDataModule.Table5Numr;
end;

function TGenealogyDataModuleAdapter.GetEheEpnum: TField;
begin
  Result := RequireDataModule.Table5Epnum;
end;

function TGenealogyDataModuleAdapter.GetPersonenPruefTable: TDataSet;
begin
  Result := RequireDataModule.Table3;
end;

function TGenealogyDataModuleAdapter.GetPersonenAuswahlTable: TDataSet;
begin
  Result := RequireDataModule.Table17;
end;

function TGenealogyDataModuleAdapter.GetEheAuswahlTable: TDataSet;
begin
  Result := RequireDataModule.Table18;
end;

function TGenealogyDataModuleAdapter.GetOrteTable: TDataSet;
begin
  Result := RequireDataModule.Table13;
end;

function TGenealogyDataModuleAdapter.GetOrteOrt: TField;
begin
  Result := RequireDataModule.Table13Ort;
end;

procedure TGenealogyDataModuleAdapter.ReadConfiguredSurnames(
  AValues: TStrings);
begin
  RequireDataModule.ReadConfiguredSurnames(AValues);
end;

procedure TGenealogyDataModuleAdapter.ReadConfiguredPlaces(AValues: TStrings);
begin
  RequireDataModule.ReadConfiguredPlaces(AValues);
end;

procedure TGenealogyDataModuleAdapter.ReadConfiguredHouseNames(
  AValues: TStrings);
begin
  RequireDataModule.ReadConfiguredHouseNames(AValues);
end;

procedure TGenealogyDataModuleAdapter.RefreshConfiguredDerivedLists;
begin
  RequireDataModule.RefreshConfiguredDerivedLists;
end;

procedure TGenealogyDataModuleAdapter.CloseApplicationDataSets;
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  DataModule.Table1.Close;
  DataModule.Table4.Close;
  DataModule.Table5.Close;
  DataModule.Table20.Close;
  DataModule.Table35.Close;
end;

procedure TGenealogyDataModuleAdapter.SetOrteIndex(
  const AIndexName: string);
var
  DataModule: TDataModule2;
begin
  DataModule := RequireDataModule;
  if SameText(AIndexName, 'ort_') then
  begin
    DataModule.Table13.IndexFieldNames := 'Ort';
    Exit;
  end;

  raise EUnsupportedGenealogyDataIndex.CreateFmt(
    'The genealogy data module does not support places index "%s".',
    [AIndexName]);
end;

function CreateGenealogyDataModuleAdapter(
  ADataModule: TDataModule2): IGenealogyDataModule;
begin
  Result := TGenealogyDataModuleAdapter.Create(ADataModule);
end;

function CreateTemporaryDataModuleAdapter(
  ADataModule: TDataModule2): ITemporaryDataModule;
begin
  Result := TGenealogyDataModuleAdapter.Create(ADataModule);
end;

procedure TDataModule2._PROC_00533514(Sender : TObject);
begin
  Dec(GlobalVar_0061DF0C);
end;

function ResolveTenantTableName(const ADirectory, ATableName: string;
  ARequired: Boolean): string;
var
  Candidate, Match: string;
  Search: TSearchRec;
  SearchResult: Integer;
begin
  Result := ATableName;
  if ATableName = '' then
    Exit;
  if ExtractFileName(ATableName) <> ATableName then
    raise EFOpenError.CreateFmt(
      'A tenant table name must not contain a path: "%s".', [ATableName]);
  Candidate := ATableName;
  if ExtractFileExt(Candidate) = '' then
    Candidate := Candidate + '.DB';
  if not SameText(ExtractFileExt(Candidate), '.DB') then
    Exit;
  Match := '';
  SearchResult := FindFirst(IncludeTrailingPathDelimiter(ADirectory) + '*',
    faAnyFile, Search);
  if SearchResult = 0 then
  try
    repeat
      if ((Search.Attr and faDirectory) = 0) and
        SameText(Search.Name, Candidate) then
      begin
        if Match <> '' then
          raise EFOpenError.CreateFmt(
            'Ambiguous case-insensitive tenant table name "%s".',
            [Candidate]);
        Match := Search.Name;
      end;
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  if Match <> '' then
    Result := Match
  else if ARequired then
    raise EFOpenError.CreateFmt(
      'Required Paradox table "%s" does not exist.',
      [IncludeTrailingPathDelimiter(ADirectory) + Candidate])
  else
    Result := '';
end;

procedure TDataModule2.ReadConfiguredSourceTitles(AValues: TStrings);
var
  Query: TSQLQuery;
  Directory, SourceTable: string;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then
    raise EDatabaseError.Create('Kein lesender Mandant verfügbar.');
  SourceTable := ResolveTenantTableName(Directory, 'sour2.DB', True);
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + SourceTable;
    Query.Open;
    CopySourceTitles(Query, AValues);
  finally
    Query.Free;
  end;
end;

procedure TDataModule2.ReadConfiguredFokoAssociations(AValues: TStrings);
var
  Query: TSQLQuery;
  Directory, AssociationTable: string;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then
    raise EDatabaseError.Create('Kein lesender Mandant verfügbar.');
  AssociationTable := ResolveTenantTableName(Directory, 'FKMG.DB', True);
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + AssociationTable;
    Query.Open;
    CopyTextFieldValues(Query, AValues, 'TX', 'FOKO-Vereinsfeld TX');
  finally
    Query.Free;
  end;
end;

procedure TDataModule2.EnsureDerivedLists;
var
  Query: TSQLQuery;
  Connection: TSQLConnection;
  Transaction: TSQLTransaction;
  Names, Professions, HouseNames: TStringList;
  NameField, ProfessionField, HouseNameField: TField;
  StartedTransaction: Boolean;

  procedure CollectValue(Field: TField; Values: TStringList;
    const ADescription: string);
  var
    Value: string;
    I: SizeInt;
  begin
    if (Field = nil) or not (Field.DataType in
      [ftString, ftFixedChar, ftWideString, ftFixedWideChar]) then
      raise EDatabaseError.CreateFmt('Das %s fehlt oder ist kein Textfeld.',
        [ADescription]);
    if Field.IsNull then Value := ''
    else if Field.DataType in [ftWideString, ftFixedWideChar] then
      Value := TrimRight(UTF8Encode(Field.AsWideString))
    else Value := TrimRight(Field.AsString);
    if (Field.DataType in [ftString, ftFixedChar]) and
       (Field is TStringField) and
       (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Value) do
        if Ord(Value[I]) > 127 then
          raise EDatabaseError.Create(
            'Die Kodierung von ' + ADescription + ' ist nicht verfügbar.');
    if (Value <> '') and
       (FindInvalidUTF8Codepoint(PChar(Value), Length(Value)) <> -1) then
      raise EDatabaseError.Create('Das ' + ADescription + ' enthält ungültiges UTF-8.');
    Value := Trim(Value);
    if Value <> '' then Values.Add(Value);
  end;

  procedure Populate(DataSet: TBufDataset; const FieldName: string;
    FieldSize: Integer; Values: TStringList);
  var I: Integer;
  begin
    DataSet.Close;
    DataSet.FieldDefs.Clear;
    DataSet.FieldDefs.Add(FieldName, ftString, FieldSize * 4, 0,
      False, False, 1, CP_UTF8);
    DataSet.CreateDataset;
    for I := 0 to Values.Count - 1 do
    begin
      DataSet.Append;
      DataSet.FieldByName(FieldName).AsString := Values[I];
      DataSet.Post;
      if (I and 255) = 255 then DataSet.MergeChangeLog;
    end;
    DataSet.MergeChangeLog;
    DataSet.First;
  end;

  function NewValues: TStringList;
  begin
    Result := TStringList.Create;
    Result.CaseSensitive := True;
    Result.Sorted := True;
    Result.Duplicates := dupIgnore;
  end;

begin
  if (Table17 = nil) or not (Table17.Database is TSQLConnection) or
    not (Table17.Transaction is TSQLTransaction) then
    raise EDatabaseError.Create('Keine Personentabelle verfügbar.');
  Connection := TSQLConnection(Table17.Database);
  Transaction := TSQLTransaction(Table17.Transaction);
  if not Connection.Connected or (Transaction.Database <> Connection) then
    raise EDatabaseError.Create('Keine Personentabelle verfügbar.');
  if FDerivedListsValid and (FDerivedConnection = Connection) and
    (FDerivedTransaction = Transaction) and
    (FDerivedPersonTable = Table17.TableName) and
    Table12.Active and Table35.Active and
    Table37.Active then Exit;
  FDerivedListsValid := False;
  Names := NewValues;
  Professions := NewValues;
  HouseNames := NewValues;
  Query := TSQLQuery.Create(nil);
  try
    StartedTransaction := not Transaction.Active;
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT Name, Beruf, Hausname FROM ' + Table17.TableName;
    try
      Query.Open;
      NameField := Query.FindField('Name');
      ProfessionField := Query.FindField('Beruf');
      HouseNameField := Query.FindField('Hausname');
      while not Query.EOF do
      begin
        CollectValue(NameField, Names, 'Personenfeld Name');
        CollectValue(ProfessionField, Professions, 'Personenfeld Beruf');
        CollectValue(HouseNameField, HouseNames, 'Personenfeld Hausname');
        Query.Next;
      end;
    finally
      Query.Close;
      if StartedTransaction and Transaction.Active then Transaction.Rollback;
    end;
    Populate(Table12, 'Name', 50, Names);
    Populate(Table35, 'Occ', 70, Professions);
    Populate(Table37, 'Hofname', 100, HouseNames);
    FDerivedConnection := Connection;
    FDerivedTransaction := Transaction;
    FDerivedPersonTable := Table17.TableName;
    FDerivedListsValid := True;
  finally
    Query.Free;
    HouseNames.Free;
    Professions.Free;
    Names.Free;
  end;
end;

procedure TDataModule2.ReadConfiguredSurnames(AValues: TStrings);
begin
  EnsureDerivedLists;
  CopySurnames(Table12, AValues);
end;

procedure TDataModule2.ReadConfiguredProfessions(AValues: TStrings);
begin
  EnsureDerivedLists;
  CopyTextFieldValues(Table35, AValues, 'Occ', 'Beruf');
end;

procedure TDataModule2.ReadConfiguredHouseNames(AValues: TStrings);
begin
  EnsureDerivedLists;
  CopyTextFieldValues(Table37, AValues, 'Hofname', 'Hofname');
end;

procedure TDataModule2.ReadConfiguredPlaces(AValues: TStrings);
begin
  LeseOrtsliste(AValues);
end;

procedure TDataModule2.LeseOrtsliste(AWerte: TStrings);
begin
  if AWerte = nil then raise EArgumentNilException.Create('AWerte');
  if Table13.Active then Table13.Close;
  Table13.Open;
  Table13.IndexFieldNames := 'Ort';
  CopyTextFieldValues(Table13, AWerte, 'Ort', 'Ort');
end;

procedure TDataModule2.PositioniereListenort(const AOrt: string);
begin
  if Table13.Active then Table13.Close;
  Table13.Open;
  Table13.IndexFieldNames := 'Ort';
  if Trim(AOrt) <> '' then
    Table13.Locate('Ort', AOrt, []);
end;

function TDataModule2.LeseOrtDetails(const AOrt: string;
  out ADetails: TAHW52OrtDetails): Boolean;

  function Feldwert(const AName: string): string;
  var
    Field: TField;
  begin
    Field := Table13.FindField(AName);
    if (Field = nil) or Field.IsNull then
      Result := ''
    else if Field is TStringField then
      Result := Field.AsUTF8String
    else
      Result := Field.AsString;
  end;

begin
  ADetails := Default(TAHW52OrtDetails);
  Result := False;
  if Trim(AOrt) = '' then Exit;
  PositioniereListenort(AOrt);
  if not Table13.Active then Exit;
  if Table13.IsEmpty then Exit;
  if not SameText(Trim(Feldwert('Ort')), Trim(AOrt)) then Exit;
  ADetails.Ort := Feldwert('Ort');
  ADetails.PLZ := Feldwert('PLZ');
  ADetails.Land := Feldwert('Land');
  ADetails.RegBez := Feldwert('RegBez');
  ADetails.Gov := Feldwert('Gov');
  ADetails.Bland := Feldwert('Bland');
  ADetails.Gde := Feldwert('Gde');
  ADetails.Pfr := Feldwert('Pfr');
  ADetails.Lkr := Feldwert('Lkr');
  ADetails.Abk := Feldwert('Abk');
  ADetails.Lg := Feldwert('Lg');
  ADetails.Bg := Feldwert('Bg');
  ADetails.Maid := Feldwert('Maid');
  Result := True;
end;

procedure TDataModule2.ReadConfiguredPlaceSuggestions(AValues: TStrings);
var
  Query: TSQLQuery;
  Directory, PlaceTable: string;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then
    raise EDatabaseError.Create('Kein lesender Mandant verfügbar.');
  PlaceTable := ResolveTenantTableName(Directory, 'LOC.db', True);
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + PlaceTable;
    Query.Open;
    CopyTextFieldValues(Query, AValues, 'Ort', 'Ort');
  finally
    Query.Free;
  end;
end;

procedure TDataModule2.RefreshConfiguredDerivedLists;
begin
  FDerivedListsValid := False;
  FDerivedConnection := nil;
  FDerivedTransaction := nil;
  FDerivedPersonTable := '';
  EnsureDerivedLists;
  if FSurnameChanges <> nil then FSurnameChanges.Notify(Self);
  if FProfessionChanges <> nil then FProfessionChanges.Notify(Self);
  if FHouseNameChanges <> nil then FHouseNameChanges.Notify(Self);
end;

function TDataModule2.PrepareNameDays: Integer;
begin
  if not Table11.Active then LoadNameDays(Table11);
  Result := Table11.RecordCount;
end;

function TDataModule2.ReadNameDay(ANumber: Integer): TNameDay;
begin
  PrepareNameDays;
  if not Table11.Locate('Nr', ANumber, []) then
    raise EDatabaseError.CreateFmt('Namenstag %d nicht gefunden.', [ANumber]);
  Result.Name := Table11.FieldByName('FELD001').AsString;
  Result.Day := Table11.FieldByName('FELD002').AsString;
  Result.Month := Table11.FieldByName('FELD003').AsString;
end;

procedure TDataModule2.ApplyListChange(ADataSet: TBufDataset;
  const AFieldName, AOldValue, ANewValue: string);
var
  OldValue, NewValue: string;
  FoundNew: Boolean;
  Field: TField;
begin
  if not FDerivedListsValid or (FDerivedConnection <> Table17.Database) or
    (FDerivedTransaction <> Table17.Transaction) or
    (FDerivedPersonTable <> Table17.TableName) or not Table12.Active or
    not Table35.Active or not Table37.Active then
  begin
    FDerivedListsValid := False;
    Exit;
  end;
  OldValue := Trim(AOldValue);
  NewValue := Trim(ANewValue);
  if OldValue = NewValue then Exit;
  Field := ADataSet.FieldByName(AFieldName);
  ADataSet.DisableControls;
  try
    FoundNew := False;
    ADataSet.First;
    while not ADataSet.EOF do
      if Field.AsString = OldValue then
        ADataSet.Delete
      else
      begin
        if Field.AsString = NewValue then FoundNew := True;
        ADataSet.Next;
      end;
    if (NewValue <> '') and not FoundNew then
    begin
      ADataSet.Append;
      Field.AsString := NewValue;
      ADataSet.Post;
    end;
    ADataSet.First;
  finally
    ADataSet.EnableControls;
  end;
end;

function TDataModule2.CanRenameConfiguredSurname: Boolean;
var
  Directory, TableName: string;
begin
  if not Assigned(Table17) or not (Table17.Database is TSQLConnection) or
     not TSQLConnection(Table17.Database).Connected then
    Exit(False);
  if not Table17.ReadOnly and
     ((not (Table17.Database is TDBParadoxConnection)) or
      not TDBParadoxConnection(Table17.Database).ReadOnlyAccess) then
    Exit(True);
  Directory := ReadOnlyPersonSelectionDirectory;
  if (Directory = '') or (Table17.TableName = '') then Exit(False);
  TableName := Table17.TableName;
  if ExtractFileName(TableName) <> TableName then Exit(False);
  if ExtractFileExt(TableName) = '' then TableName := TableName + '.DB';
  Result := PathSupportsWrite(
    IncludeTrailingPathDelimiter(Directory) + TableName);
end;

procedure TDataModule2.RenameConfiguredSurname(
  const AOldName, ANewName: string);
begin
  RenameConfiguredListValue(dlSurname, AOldName, ANewName);
end;

procedure TDataModule2.RenameConfiguredProfession(
  const AOldValue, ANewValue: string);
begin
  RenameConfiguredListValue(dlProfession, AOldValue, ANewValue);
end;

procedure TDataModule2.RenameConfiguredHouseName(
  const AOldValue, ANewValue: string);
begin
  RenameConfiguredListValue(dlHouseName, AOldValue, ANewValue);
end;

function TDataModule2.ListChanges(AKind: TAHW52DerivedListKind;
  ACreate: Boolean): TAHW52ChangeEvents;
begin
  case AKind of
    dlSurname:
      begin
        if ACreate and (FSurnameChanges = nil) then
          FSurnameChanges := TAHW52ChangeEvents.Create;
        Result := FSurnameChanges;
      end;
    dlProfession:
      begin
        if ACreate and (FProfessionChanges = nil) then
          FProfessionChanges := TAHW52ChangeEvents.Create;
        Result := FProfessionChanges;
      end;
    dlHouseName:
      begin
        if ACreate and (FHouseNameChanges = nil) then
          FHouseNameChanges := TAHW52ChangeEvents.Create;
        Result := FHouseNameChanges;
      end;
  end;
end;

procedure TDataModule2.SubscribeListChanged(
  AKind: TAHW52DerivedListKind;
  AHandler: TNotifyEvent);
begin
  ListChanges(AKind, True).Subscribe(AHandler);
end;

procedure TDataModule2.UnsubscribeListChanged(
  AKind: TAHW52DerivedListKind;
  AHandler: TNotifyEvent);
var Events: TAHW52ChangeEvents;
begin
  Events := ListChanges(AKind, False);
  if Events <> nil then Events.Unsubscribe(AHandler);
end;

procedure TDataModule2.RenameConfiguredListValue(
  AKind: TAHW52DerivedListKind;
  const AOldValue, ANewValue: string);
var
  HasChanges: Boolean;
  Failure, PersonField, ListField, ListDescription,
    Directory, TableName: string;
  DataSet: TBufDataset;
  Events: TAHW52ChangeEvents;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
begin
  if not CanRenameConfiguredSurname then
    raise EDataModuleWriteUnavailable.Create('Der Mandant ist schreibgeschützt.');
  if Table17.Active and (Table17.State <> dsBrowse) then
    raise EDataModuleWriteState.Create(
      'Die Personentabelle darf nicht bearbeitet werden.');
  case AKind of
    dlSurname:
      begin PersonField := 'Name'; ListField := 'Name';
        ListDescription := 'Namensliste'; DataSet := Table12; end;
    dlProfession:
      begin PersonField := 'Beruf'; ListField := 'Occ';
        ListDescription := 'Berufsliste'; DataSet := Table35; end;
    dlHouseName:
      begin PersonField := 'Hausname'; ListField := 'Hofname';
        ListDescription := 'Hofnamenliste'; DataSet := Table37; end;
  end;
  Directory := ReadOnlyPersonSelectionDirectory;
  TableName := Table17.TableName;
  HasChanges := False;
  Connection := nil;
  Comparators := nil;
  Transaction := nil;
  try
    if (Table17.Database is TSQLConnection) and
       ((not (Table17.Database is TDBParadoxConnection)) or
        not TDBParadoxConnection(Table17.Database).ReadOnlyAccess) then
      RenamePersonListValues(TSQLConnection(Table17.Database), TableName,
        PersonField, AOldValue, ANewValue, HasChanges)
    else
    begin
      if Directory = '' then
        raise EDataModuleWriteUnavailable.Create(
          'Der Mandant ist nicht mehr verfügbar.');
      Connection := TDBParadoxConnection.Create(nil);
      Comparators := TDBParadoxComparatorFactory.Create;
      Comparators.RegisterComparatorForSortOrder('intl850',
        TDBParadoxIntl850Comparator.Create);
      Comparators.RegisterComparatorForSortOrder('intl',
        TDBParadoxIntlComparator.Create);
      Comparators.RegisterComparatorForSortOrder('ANSIINTL',
        TDBParadoxAnsiIntlComparator.Create);
      Comparators.RegisterComparatorForSortOrder('DBWINUS0',
        TDBParadoxDBWinUS0Comparator.Create);
      Comparators.RegisterComparatorForSortOrder('ascii',
        TDBParadoxAsciiComparator.Create);
      Connection.SetSecondaryComparatorFactory(Comparators);
      Transaction := TSQLTransaction.Create(nil);
      Connection.DatabaseName := Directory;
      Connection.MemoReadCodePage := 850;
      Connection.StrictAlphaCodePageWrites := True;
      Connection.Transaction := Transaction;
      Transaction.Database := Connection;
      Transaction.Options := [stoExplicitStart];
      Connection.Connected := True;
      RenamePersonListValues(Connection, TableName, PersonField, AOldValue,
        ANewValue, HasChanges);
    end;
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
    if HasChanges then
    begin
      try
        ApplyListChange(DataSet, ListField, AOldValue, ANewValue);
      except
        on E: Exception do
        begin
          Failure := E.Message;
          FDerivedListsValid := False;
          Events := ListChanges(AKind, False);
          if Events <> nil then Events.Notify(Self);
          raise EDataModuleWriteUnavailable.CreateFmt(
            'Personen wurden geändert, aber die %s konnte nicht aktualisiert werden: %s',
            [ListDescription, Failure]);
        end;
      end;
      Events := ListChanges(AKind, False);
      if Events <> nil then Events.Notify(Self);
    end;
  end;
end;

procedure TDataModule2.SubscribeSurnamesChanged(AHandler: TNotifyEvent);
begin
  if FSurnameChanges = nil then FSurnameChanges := TAHW52ChangeEvents.Create;
  FSurnameChanges.Subscribe(AHandler);
end;

procedure TDataModule2.UnsubscribeSurnamesChanged(AHandler: TNotifyEvent);
begin
  if FSurnameChanges <> nil then FSurnameChanges.Unsubscribe(AHandler);
end;

procedure TDataModule2.NotifySurnamesChanged;
begin
  FDerivedListsValid := False;
  if FSurnameChanges <> nil then FSurnameChanges.Notify(Self);
end;

class function TDataModule2.PrepareConfiguredTenant(AOwner: TComponent;
  const ADataDirectory: string): TDataModule2;
begin
  Result := TDataModule2.Create(AOwner);
  try
    Result.InitializeDataAccess(ADataDirectory);
  except
    Result.Free;
    raise;
  end;
end;

class function TDataModule2.PrepareConfiguredTenantWithTableCheck(
  AOwner: TComponent; const ADataDirectory: string): TDataModule2;
var
  Query: TSQLQuery;
  T: QWord;
begin
  T := GetTickCount64;
  Result := PrepareConfiguredTenant(AOwner, ADataDirectory);
  AHW52ProfilMark('  TableCheck: PrepareConfiguredTenant', T);
  try
    Query := TSQLQuery.Create(nil);
    try
      Query.SQLConnection := Result.FParadoxConnection;
      Query.SQLTransaction := Result.FParadoxTransaction;
      Query.ReadOnly := True;
      { Die Personentabelle (Table17) wird gleich in
        OpenConfiguredPersonSelection geoeffnet. Ein zusaetzliches
        SELECT * hier wuerde die gesamte AWD.DB ein weiteres Mal lesen. }
      Query.SQL.Text := 'SELECT * FROM ' + Result.Table18.TableName;
      Query.Open;
      Query.Close;
      AHW52ProfilMark('  TableCheck: Table18 Open/Close', T);
    finally
      Query.Free;
    end;
    if Result.FParadoxTransaction.Active then
      Result.FParadoxTransaction.Rollback;
    if Result.FParadoxConnection.Connected then
      Result.FParadoxConnection.Connected := False;
    AHW52ProfilMark('  TableCheck: Rollback/Disconnect', T);
  except
    Result.Free;
    raise;
  end;
end;

class function TDataModule2.PrepareConfiguredTenantWithSelection(
  AOwner: TComponent; const ADataDirectory: string): TDataModule2;
var
  T: QWord;
begin
  T := GetTickCount64;
  AHW52ProfilLog('PrepareWithSelection start');
  Result := PrepareConfiguredTenantWithTableCheck(AOwner, ADataDirectory);
  AHW52ProfilMark('PrepareWithSelection: WithTableCheck', T);
  try
    Result.OpenConfiguredPersonSelection;
    AHW52ProfilMark('PrepareWithSelection: OpenConfiguredPersonSelection', T);
  except
    Result.Free;
    raise;
  end;
end;

procedure TDataModule2.InitializeDataAccess;
begin
  InitializeDataAccess(SysUtils.GetEnvironmentVariable('AHNWIN52_DATA_DIRECTORY'));
end;

function PathSupportsWrite(const APath: string; ADirectory: Boolean = False): Boolean;
var
  Handle: THandle;
  {$IFDEF MSWINDOWS}
  WidePath: UnicodeString;
  Flags: DWORD;
  {$ENDIF}
begin
  Result := False;
  {$IFDEF MSWINDOWS}
  WidePath := UTF8Decode(APath);
  if ADirectory then
    Flags := FILE_FLAG_BACKUP_SEMANTICS
  else
    Flags := FILE_ATTRIBUTE_NORMAL;
  Handle := CreateFileW(PWideChar(WidePath), GENERIC_WRITE,
    FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil,
    OPEN_EXISTING, Flags, 0);
  if Handle = INVALID_HANDLE_VALUE then Exit;
  CloseHandle(Handle);
  Result := True;
  {$ELSE}
  if ADirectory then
    Result := fpAccess(PChar(APath), W_OK) = 0
  else
  begin
    Handle := FileOpen(APath, fmOpenWrite or fmShareDenyNone);
    if Handle = THandle(-1) then Exit;
    FileClose(Handle);
    Result := True;
  end;
  {$ENDIF}
end;

function TenantSupportsWrite(const ADirectory: string;
  const AResolvedNames: array of string): Boolean;
var
  Index: Integer;
  Path: string;
begin
  Result := False;
  if not DirectoryExists(ADirectory) then Exit;
  for Index := 0 to High(AResolvedNames) do
  begin
    if AResolvedNames[Index] = '' then Continue;
    Path := IncludeTrailingPathDelimiter(ADirectory) + AResolvedNames[Index];
    if not FileExists(Path) then Continue;
    if not PathSupportsWrite(Path) then Exit;
  end;
  if not PathSupportsWrite(ADirectory, True) then Exit;
  Result := True;
end;

function CreateConfiguredComparatorFactory: TDBParadoxComparatorFactory;
begin
  Result := TDBParadoxComparatorFactory.Create;
  Result.RegisterComparatorForSortOrder('intl850',
    TDBParadoxIntl850Comparator.Create);
  Result.RegisterComparatorForSortOrder('intl',
    TDBParadoxIntlComparator.Create);
  Result.RegisterComparatorForSortOrder('ANSIINTL',
    TDBParadoxAnsiIntlComparator.Create);
  Result.RegisterComparatorForSortOrder('DBWINUS0',
    TDBParadoxDBWinUS0Comparator.Create);
  Result.RegisterComparatorForSortOrder('ascii',
    TDBParadoxAsciiComparator.Create);
end;

procedure TDataModule2.InitializeDataAccess(const ADataDirectory: string);
var
  DataDirectory: string;
  Index: Integer;
  Table: TSQLTable;
  Query: TSQLQuery;
  ResolvedNames: array of string;
  Writable: Boolean;
  Comparators: TDBParadoxComparatorFactory;
begin
  if Trim(ADataDirectory) = '' then
    raise EFOpenError.Create(
      'An explicit AhnWin52 tenant data directory is required.');
  DataDirectory := ExpandFileName(ADataDirectory);
  if not DirectoryExists(DataDirectory) then
    raise EFOpenError.CreateFmt(
      'Configured AhnWin52 data directory "%s" does not exist.',
      [DataDirectory]);
  ResolvedNames := nil;
  SetLength(ResolvedNames, ComponentCount);
  for Index := 0 to High(ResolvedNames) do
    if Components[Index] is TSQLTable then
    begin
      Table := TSQLTable(Components[Index]);
      ResolvedNames[Index] := ResolveTenantTableName(DataDirectory,
        Table.TableName, (Table = Table17) or (Table = Table18));
    end;

  CloseDataAccess;
  Writable := TenantSupportsWrite(DataDirectory, ResolvedNames);
  try
    FParadoxConnection := TDBParadoxConnection.Create(Self);
    FParadoxTransaction := TSQLTransaction.Create(Self);
    Comparators := CreateConfiguredComparatorFactory;
    try
      FParadoxConnection.SetSecondaryComparatorFactory(Comparators);
    finally
      Comparators.Free;
    end;
    FParadoxConnection.ReadOnlyAccess := True;
    FParadoxConnection.MemoReadCodePage := 850;
    FParadoxConnection.DatabaseName := DataDirectory;
    FParadoxConnection.Transaction := FParadoxTransaction;
    FParadoxTransaction.Database := FParadoxConnection;
    for Index := 0 to High(ResolvedNames) do
      if Components[Index] is TSQLTable then
      begin
        Table := TSQLTable(Components[Index]);
        Table.TableName := ResolvedNames[Index];
        Table.Database := FParadoxConnection;
        Table.Transaction := FParadoxTransaction;
        Table.ReadOnly := True;
      end
      else if Components[Index] is TSQLQuery then
      begin
        Query := TSQLQuery(Components[Index]);
        Query.SQLConnection := FParadoxConnection;
        Query.SQLTransaction := FParadoxTransaction;
        Query.ReadOnly := True;
      end;
    FConfiguredTenantWritable := Writable;
    FPersonenEntwurfVaterNachnameUebernehmen := True;
  except
    CloseDataAccess;
    raise;
  end;
end;

procedure TDataModule2.InitializeReadOnlyPersonSelection(
  const ADataDirectory: string);
var
  DataDirectory, PersonTable, MarriageTable, SourceTable: string;
  Comparators: TDBParadoxComparatorFactory;

  function OpenTableQuery(const TableName: string): TSQLQuery;
  begin
    Result := TSQLQuery.Create(Self);
    try
      Result.SQLConnection := FParadoxConnection;
      Result.SQLTransaction := FParadoxTransaction;
      Result.ReadOnly := True;
      Result.SQL.Text := 'SELECT * FROM ' + TableName;
      Result.Open;
    except
      FreeAndNil(Result);
      raise;
    end;
  end;

begin
  if Trim(ADataDirectory) = '' then
    raise EFOpenError.Create(
      'An explicit AhnWin52 tenant data directory is required.');
  DataDirectory := ExpandFileName(ADataDirectory);
  if not DirectoryExists(DataDirectory) then
    raise EFOpenError.CreateFmt(
      'Configured AhnWin52 data directory "%s" does not exist.',
      [DataDirectory]);
  PersonTable := ResolveTenantTableName(DataDirectory, 'AWD.DB', True);
  MarriageTable := ResolveTenantTableName(DataDirectory, 'MRG.DB', False);
  SourceTable := ResolveTenantTableName(DataDirectory, 'sour2.DB', False);
  CloseDataAccess;
  FreeAndNil(FPreviewPersonQuery);
  FreeAndNil(FPreviewMarriageQuery);
  FreeAndNil(FPreviewSourceQuery);
  try
    FPersonenEntwurfVaterNachnameUebernehmen := True;
    FParadoxConnection := TDBParadoxConnection.Create(Self);
    FParadoxTransaction := TSQLTransaction.Create(Self);
    Comparators := CreateConfiguredComparatorFactory;
    try
      FParadoxConnection.SetSecondaryComparatorFactory(Comparators);
    finally
      Comparators.Free;
    end;
    FParadoxConnection.ReadOnlyAccess := True;
    FParadoxConnection.MemoReadCodePage := 850;
    FParadoxConnection.DatabaseName := DataDirectory;
    FParadoxConnection.Transaction := FParadoxTransaction;
    FParadoxTransaction.Database := FParadoxConnection;
    FPreviewPersonQuery := OpenTableQuery(PersonTable);
    if MarriageTable <> '' then
      FPreviewMarriageQuery := OpenTableQuery(MarriageTable);
    if SourceTable <> '' then
      FPreviewSourceQuery := OpenTableQuery(SourceTable);
  except
    CloseDataAccess;
    raise;
  end;
end;

function ConfiguredFileWriteStamp(const AFileName: string): Int64;
{$IFDEF MSWINDOWS}
var
  FindData: TWin32FindDataW;
  Handle: THandle;
  WideName: UnicodeString;
begin
  Result := -1;
  if AFileName = '' then Exit;
  WideName := UTF8Decode(AFileName);
  Handle := FindFirstFileW(PWideChar(WideName), @FindData);
  if Handle = INVALID_HANDLE_VALUE then Exit;
  Windows.FindClose(Handle);
  Result := (Int64(FindData.ftLastWriteTime.dwHighDateTime) shl 32) or
    Int64(FindData.ftLastWriteTime.dwLowDateTime);
end;
{$ELSE}
begin
  Result := FileAge(AFileName);
end;
{$ENDIF}

procedure TDataModule2.InvalidateConfiguredChildrenCache;
begin
  FChildrenCacheValid := False;
end;

procedure TDataModule2.InvalidateConfiguredPartnershipCache;
begin
  FPartnershipCacheValid := False;
end;

procedure TDataModule2.InvalidateConfiguredParentCache;
begin
  FParentCacheValid := False;
end;

procedure TDataModule2.InvalidateConfiguredDerivedCaches;
begin
  FChildrenCacheValid := False;
  FPartnershipCacheValid := False;
  FParentCacheValid := False;
end;

function TDataModule2.ConfiguredDerivedCachesCurrent: Boolean;
var
  DirectoryName: string;
  AWDStamp, MRGStamp: Int64;
begin
  Result := False;
  if (FParadoxConnection = nil) or (Table17 = nil) then
    Exit;
  DirectoryName := IncludeTrailingPathDelimiter(FParadoxConnection.DatabaseName);
  AWDStamp := ConfiguredFileWriteStamp(ExpandFileName(
    DirectoryName + Table17.TableName));
  MRGStamp := -1;
  if Table5 <> nil then
    MRGStamp := ConfiguredFileWriteStamp(ExpandFileName(
      DirectoryName + Table5.TableName));
  if (not FDerivedCacheStampValid) or
     (AWDStamp <> FDerivedCacheAWDStamp) or
     (MRGStamp <> FDerivedCacheMRGStamp) then
  begin
    InvalidateConfiguredDerivedCaches;
    FDerivedCacheAWDStamp := AWDStamp;
    FDerivedCacheMRGStamp := MRGStamp;
    FDerivedCacheStampValid := True;
    Exit;
  end;
  Result := True;
end;

procedure TDataModule2.ValidateConfiguredPersonBrowseQuery(AQuery: TDataSet);
var
  Field: TField;
  Fields: array[0..6] of TField;
  FieldName, Value: string;
  Index, FieldIndex, QueryRow: Integer;
  NeedsRowScan: Boolean;
const
  DisplayTextFields: array[0..6] of string =
    ('Name', 'Vornamen', 'Gebjahr', 'Gebort', 'Taufjahr', 'Taufort', 'Stjahr');
begin
  if AQuery = nil then
    raise EDatabaseError.Create('Die Personenabfrage ist nicht verfuegbar.');
  Field := AQuery.FieldByName('Nummer');
  if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
    ftLargeint]) then
    raise EDatabaseError.Create('Ungueltiger Typ des Feldes Nummer.');
  AQuery.FieldByName('Name');
  AQuery.FieldByName('Vornamen');
  for FieldIndex := 0 to High(Fields) do
    Fields[FieldIndex] := AQuery.FindField(DisplayTextFields[FieldIndex]);
  NeedsRowScan := False;
  for FieldIndex := 0 to High(Fields) do
  begin
    Field := Fields[FieldIndex];
    if (Field is TStringField) and
       (TStringField(Field).CodePage <> CP_UTF8) then
    begin
      NeedsRowScan := True;
      Break;
    end;
  end;
  if not NeedsRowScan then
  begin
    AHW52ProfilLog('    Validate: keine Zeilenpruefung noetig');
    Exit;
  end;
  AQuery.First;
  QueryRow := 0;
  while not AQuery.EOF do
  begin
    Inc(QueryRow);
    if (QueryRow and 2047) = 0 then
      AHW52Pump;
    for FieldIndex := 0 to High(Fields) do
    begin
      Field := Fields[FieldIndex];
      if (Field is TStringField) and not Field.IsNull and
         (TStringField(Field).CodePage <> CP_UTF8) then
      begin
        Value := Field.AsString;
        for Index := 1 to Length(Value) do
          if Ord(Value[Index]) > 127 then
            raise EDatabaseError.CreateFmt(
              'Nicht-ASCII-Daten im Feld %s werden nicht unterstuetzt.',
              [DisplayTextFields[FieldIndex]]);
      end;
    end;
    AQuery.Next;
  end;
  AQuery.First;
  AHW52ProfilLog('    Validate: fertig');
end;

function TDataModule2.OpenConfiguredPersonSelection: TDataSource;
var
  Query: TSQLQuery;
  Source: TDataSource;
  T: QWord;
begin
  if not Assigned(FParadoxConnection) or
     not FParadoxConnection.ReadOnlyAccess then
    raise EFOpenError.Create('Lesender Mandantenzugriff ist nicht verfuegbar.');
  if Assigned(FConfiguredSelectionSource) then
    Exit(FConfiguredSelectionSource);
  T := GetTickCount64;
  Query := TSQLQuery.Create(Self);
  Source := nil;
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + Table17.TableName;
    Query.Open;
    AHW52ProfilMark('    OpenSelection: Query.Open', T);
    ValidateConfiguredPersonBrowseQuery(Query);
    AHW52ProfilMark('    OpenSelection: Validate', T);
    Source := TDataSource.Create(Self);
    Source.AutoEdit := False;
    Source.DataSet := Query;
    FConfiguredSelectionQuery := Query;
    FConfiguredSelectionSource := Source;
    Result := Source;
  except
    Source.Free;
    Query.Free;
    raise;
  end;
end;

function TDataModule2.ActiveConfiguredBrowseDataSet: TDataSet;
begin
  Result := nil;
  if FConfiguredSelectionSource <> nil then
    Result := FConfiguredSelectionSource.DataSet;
end;

function TDataModule2.ResolveConfiguredSelectionDataSet(ASource: TDataSource;
  out ADataSet: TDataSet): Boolean;
begin
  Result := False;
  ADataSet := nil;
  if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
     (FConfiguredSelectionQuery = nil) or ASource.AutoEdit then Exit;
  if not Assigned(FParadoxConnection) or not FParadoxConnection.Connected or
     not FParadoxConnection.ReadOnlyAccess or
     not Assigned(FParadoxTransaction) or
     (FParadoxTransaction.Database <> FParadoxConnection) or
     not FParadoxTransaction.Active or
     not FConfiguredSelectionQuery.Active or
     not FConfiguredSelectionQuery.ReadOnly or
     FConfiguredSelectionQuery.CanModify or
     (FConfiguredSelectionQuery.SQLConnection <> FParadoxConnection) or
     (FConfiguredSelectionQuery.SQLTransaction <> FParadoxTransaction) then
    Exit;
  if ASource.DataSet = FConfiguredSelectionQuery then
  begin
    ADataSet := FConfiguredSelectionQuery;
    Exit(True);
  end;
  if (FConfiguredFilteredDataset <> nil) and
     (ASource.DataSet = FConfiguredFilteredDataset) and
     FConfiguredFilteredDataset.Active and FConfiguredFilteredDataset.ReadOnly and
     not FConfiguredFilteredDataset.CanModify then
  begin
    ADataSet := FConfiguredFilteredDataset;
    Exit(True);
  end;
end;

function TDataModule2.IsConfiguredPersonSelection(
  ASource: TDataSource): Boolean;
var
  DataSet: TDataSet;
begin
  Result := ResolveConfiguredSelectionDataSet(ASource, DataSet);
end;

function TDataModule2.ConfiguredFilterFieldName(
  AArt: TPersonenFilterArt): string;
begin
  case AArt of
    pfaID: Result := 'IDNR';
    pfaName: Result := 'Name';
    pfaHausname: Result := 'Hausname';
  else
    Result := '';
  end;
end;

function DatenschutzJahrPasst(const AJahr: string; AGrenze: Integer): Boolean;
var
  Text: string;
  Wert: Integer;
begin
  Text := Trim(AJahr);
  if Text = '' then Exit(True);
  if TryStrToInt(Text, Wert) then Exit(Wert <= AGrenze);
  Result := Text <= IntToStr(AGrenze);
end;

function TDataModule2.ConfiguredPersonRowMatches(ADataSet: TDataSet): Boolean;
var
  Field: TField;
  Grenze: Integer;
begin
  if FConfiguredPersonFilterArt = pfaKein then Exit(True);
  if FConfiguredPersonFilterArt = pfaDatenschutz then
  begin
    Grenze := StrToIntDef(Trim(FConfiguredPersonFilterWert), 0);
    Field := ADataSet.FindField('Gebjahr');
    if (Field = nil) or Field.IsNull or
       not DatenschutzJahrPasst(Field.AsString, Grenze) then Exit(False);
    Field := ADataSet.FindField('Taufjahr');
    if (Field = nil) or Field.IsNull or
       not DatenschutzJahrPasst(Field.AsString, Grenze) then Exit(False);
    Exit(True);
  end;
  Field := ADataSet.FindField(
    ConfiguredFilterFieldName(FConfiguredPersonFilterArt));
  Result := (Field <> nil) and not Field.IsNull and
    (Trim(Field.AsString) = Trim(FConfiguredPersonFilterWert));
end;

function TDataModule2.SucheInAktiverPersonenliste(const AFieldName,
  AWert: string): Boolean;
var
  DataSet: TDataSet;
  Field: TField;
begin
  Result := False;
  DataSet := ActiveConfiguredBrowseDataSet;
  if (DataSet = nil) or not DataSet.Active or DataSet.IsEmpty then Exit;
  Field := DataSet.FindField(AFieldName);
  if Field = nil then Exit;
  DataSet.First;
  while not DataSet.EOF do
  begin
    if not Field.IsNull and
       (Trim(Field.AsString) = Trim(AWert)) then
    begin
      Result := True;
      Exit;
    end;
    DataSet.Next;
  end;
end;

procedure TDataModule2.RebuildConfiguredFilteredDataset;
var
  DataSet: TBufDataset;
  Query: TSQLQuery;
  I: Integer;
  SrcField, DstField: TField;
begin
  if FConfiguredSelectionSource = nil then Exit;
  if (FConfiguredSelectionSource.DataSet = FConfiguredFilteredDataset) then
    FConfiguredSelectionSource.DataSet := FConfiguredSelectionQuery;
  FreeAndNil(FConfiguredFilteredDataset);
  if FConfiguredPersonFilterArt = pfaKein then Exit;
  Query := FConfiguredSelectionQuery;
  if (Query = nil) or not Query.Active then Exit;
  DataSet := TAHW52BufDataset.Create(Self);
  try
    for I := 0 to Query.FieldCount - 1 do
    begin
      SrcField := Query.Fields[I];
      if SameText(SrcField.FieldName, 'Bild') then Continue;
      DataSet.FieldDefs.Add(SrcField.FieldName, SrcField.DataType, SrcField.Size);
    end;
    DataSet.CreateDataset;
    DataSet.Open;
    DataSet.ReadOnly := False;
    try
      Query.DisableControls;
      try
        Query.First;
        while not Query.EOF do
        begin
          if ConfiguredPersonRowMatches(Query) then
          begin
            DataSet.Append;
            for I := 0 to Query.FieldCount - 1 do
            begin
              SrcField := Query.Fields[I];
              if SameText(SrcField.FieldName, 'Bild') then Continue;
              DstField := DataSet.FindField(SrcField.FieldName);
              if (DstField = nil) or SrcField.IsNull then Continue;
              if DstField.DataType in [ftString, ftFixedChar, ftWideString,
                ftFixedWideChar, ftMemo, ftWideMemo] then
                DstField.AsString := SrcField.AsString
              else if DstField.DataType in [ftSmallint, ftInteger, ftWord,
                ftAutoInc, ftLargeint] then
                DstField.AsLargeInt := SrcField.AsLargeInt
              else
                DstField.Value := SrcField.Value;
            end;
            DataSet.Post;
          end;
          Query.Next;
        end;
      finally
        Query.EnableControls;
      end;
    finally
      DataSet.ReadOnly := True;
    end;
    FConfiguredFilteredDataset := DataSet;
    FConfiguredSelectionSource.DataSet := DataSet;
    if not DataSet.IsEmpty then DataSet.First;
  except
    DataSet.Free;
    raise;
  end;
end;

procedure TDataModule2.ApplyConfiguredPersonFilter(APreserveNumber: LongInt);
var
  DataSet: TDataSet;
begin
  RebuildConfiguredFilteredDataset;
  if FConfiguredSelectionSource = nil then Exit;
  if (APreserveNumber > 0) and
     (SelectConfiguredPersonNumber(FConfiguredSelectionSource,
       APreserveNumber) = cpnFound) then Exit;
  DataSet := ActiveConfiguredBrowseDataSet;
  if (DataSet <> nil) and DataSet.Active and not DataSet.IsEmpty then
    DataSet.First;
end;

function ConfiguredListTextCompare(const ALeft, ARight: string): Integer;
begin
  Result := CompareStr(UTF8LowerCase(ALeft), UTF8LowerCase(ARight));
end;

function ConfiguredListRowText(const ARow: TConfiguredPersonListRow;
  const AFieldName: string): string;
begin
  if SameText(AFieldName, 'Name') then Result := ARow.Name
  else if SameText(AFieldName, 'Vornamen') then Result := ARow.Vornamen
  else if SameText(AFieldName, 'Familienname') then Result := ARow.Familienname
  else if SameText(AFieldName, 'AKA') then Result := ARow.AKA
  else if SameText(AFieldName, 'Beruf') then Result := ARow.Beruf
  else if SameText(AFieldName, 'Lebensort') then Result := ARow.Lebensort
  else if SameText(AFieldName, 'Gebort') then Result := ARow.Gebort
  else if SameText(AFieldName, 'Stort') then Result := ARow.Stort
  else if SameText(AFieldName, 'Gebjahr') then Result := ARow.Gebjahr
  else if SameText(AFieldName, 'Gebmonat') then Result := ARow.Gebmonat
  else if SameText(AFieldName, 'Gebtag') then Result := ARow.Gebtag
  else if SameText(AFieldName, 'Gebort') then Result := ARow.Gebort
  else if SameText(AFieldName, 'Taufjahr') then Result := ARow.Taufjahr
  else if SameText(AFieldName, 'Taufmonat') then Result := ARow.Taufmonat
  else if SameText(AFieldName, 'Tauftag') then Result := ARow.Tauftag
  else if SameText(AFieldName, 'Taufort') then Result := ARow.Taufort
  else if SameText(AFieldName, 'Stjahr') then Result := ARow.Stjahr
  else if SameText(AFieldName, 'Begjahr') then Result := ARow.Begjahr
  else if SameText(AFieldName, 'IDNR') then Result := ARow.IDNR
  else Result := '';
end;

function CompareConfiguredListRows(const ALeft,
  ARight: TConfiguredPersonListRow; const ASortField: string;
  ASortDescending: Boolean): Integer;
begin
  if SameText(ASortField, 'Nummer') then
  begin
    if ALeft.Nummer < ARight.Nummer then Result := -1
    else if ALeft.Nummer > ARight.Nummer then Result := 1
    else Result := 0;
  end
  else
    Result := ConfiguredListTextCompare(
      ConfiguredListRowText(ALeft, ASortField),
      ConfiguredListRowText(ARight, ASortField));
  if ASortDescending then Result := -Result;
  if Result <> 0 then Exit;

  Result := ConfiguredListTextCompare(ALeft.Name, ARight.Name);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Vornamen, ARight.Vornamen);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Familienname, ARight.Familienname);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.AKA, ARight.AKA);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Gebjahr, ARight.Gebjahr);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Gebmonat, ARight.Gebmonat);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Gebtag, ARight.Gebtag);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Taufjahr, ARight.Taufjahr);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Taufmonat, ARight.Taufmonat);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Tauftag, ARight.Tauftag);
  if Result <> 0 then Exit;
  if ALeft.Nummer < ARight.Nummer then Result := -1
  else if ALeft.Nummer > ARight.Nummer then Result := 1
  else Result := 0;
end;

procedure SortConfiguredListRows(var ARows: TConfiguredPersonListRows;
  const ASortField: string; ASortDescending: Boolean);
  procedure QuickSort(ALeft, ARight: Integer);
  var
    I, J: Integer;
    Pivot, Temp: TConfiguredPersonListRow;
  begin
    I := ALeft;
    J := ARight;
    Pivot := ARows[(ALeft + ARight) div 2];
    repeat
      while CompareConfiguredListRows(ARows[I], Pivot, ASortField,
        ASortDescending) < 0 do Inc(I);
      while CompareConfiguredListRows(ARows[J], Pivot, ASortField,
        ASortDescending) > 0 do Dec(J);
      if I <= J then
      begin
        Temp := ARows[I];
        ARows[I] := ARows[J];
        ARows[J] := Temp;
        Inc(I);
        Dec(J);
      end;
    until I > J;
    if ALeft < J then QuickSort(ALeft, J);
    if I < ARight then QuickSort(I, ARight);
  end;
begin
  if Length(ARows) > 1 then QuickSort(0, High(ARows));
end;

function ConfiguredListFieldText(AQuery: TDataSet;
  const AFieldName: string): string;
var
  Field: TField;
begin
  Field := AQuery.FindField(AFieldName);
  if (Field = nil) or Field.IsNull then Exit('');
  Result := Field.AsString;
end;

function TDataModule2.OpenConfiguredPersonList: TDataSource;
var
  T: QWord;
begin
  if not Assigned(FParadoxConnection) or
     not FParadoxConnection.ReadOnlyAccess then
    raise EFOpenError.Create('Lesender Mandantenzugriff ist nicht verfuegbar.');
  if Assigned(FConfiguredListSource) then
    Exit(FConfiguredListSource);
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EFOpenError.Create('Die Personentabelle ist nicht verfuegbar.');
  T := GetTickCount64;
  FConfiguredListSortField := 'Name';
  FConfiguredListSortDescending := False;
  FConfiguredListDataset := TAHW52BufDataset.Create(Self);
  try
    with FConfiguredListDataset.FieldDefs do
    begin
      Add('Nummer', ftInteger);
      Add('Name', ftString, 512);
      Add('Vornamen', ftString, 512);
      Add('Familienname', ftString, 512);
      Add('AKA', ftString, 512);
      Add('Beruf', ftString, 512);
      Add('Lebensort', ftString, 512);
      Add('Gebjahr', ftString, 32);
      Add('Gebmonat', ftString, 16);
      Add('Gebtag', ftString, 16);
      Add('Gebort', ftString, 512);
      Add('Stort', ftString, 512);
      Add('Stort', ftString, 512);
      Add('Taufjahr', ftString, 32);
      Add('Taufmonat', ftString, 16);
      Add('Tauftag', ftString, 16);
      Add('Taufort', ftString, 512);
      Add('Stjahr', ftString, 32);
      Add('Begjahr', ftString, 32);
      Add('IDNR', ftString, 128);
    end;
    FConfiguredListDataset.CreateDataset;
    FConfiguredListDataset.Open;
    AHW52ProfilMark('    OpenPersonList: CreateDataset', T);
    FConfiguredListSource := TDataSource.Create(Self);
    FConfiguredListSource.AutoEdit := False;
    FConfiguredListSource.DataSet := FConfiguredListDataset;
    ReloadConfiguredPersonList;
    AHW52ProfilMark('    OpenPersonList: ReloadConfiguredPersonList', T);
    Result := FConfiguredListSource;
  except
    FreeAndNil(FConfiguredListSource);
    FreeAndNil(FConfiguredListDataset);
    raise;
  end;
end;

function TDataModule2.IsConfiguredPersonList(ASource: TDataSource): Boolean;
begin
  Result := (ASource <> nil) and (ASource = FConfiguredListSource) and
    (FConfiguredListDataset <> nil) and
    (ASource.DataSet = FConfiguredListDataset) and
    FConfiguredListDataset.Active and FConfiguredListDataset.ReadOnly and
    Assigned(FParadoxConnection) and FParadoxConnection.Connected and
    FParadoxConnection.ReadOnlyAccess and Assigned(FParadoxTransaction) and
    (FParadoxTransaction.Database = FParadoxConnection) and
    FParadoxTransaction.Active and not ASource.AutoEdit and
    not FConfiguredListDataset.CanModify;
end;

procedure TDataModule2.ReloadConfiguredPersonList;
var
  Query: TSQLQuery;
  OwnQuery: Boolean;
  Rows: TConfiguredPersonListRows;
  Row: TConfiguredPersonListRow;
  Count, I: Integer;
  T: QWord;
  SelectedNumber, RestoreNumber: LongInt;
  SelectedName, SelectedGiven, SelectedBirthYear: string;
  Found: Boolean;
  DataSet: TBufDataset;
  SrcNummer, SrcName, SrcVornamen, SrcNamex, SrcBeruf, SrcLebensort,
  SrcStort, SrcGebjahr, SrcGebmonat, SrcGebtag,
  SrcGebort, SrcTaufjahr, SrcTaufmonat, SrcTauftag, SrcTaufort, SrcStjahr,
  SrcBegjahr, SrcIDNR: TField;
  DstNummer, DstName, DstVornamen, DstFamilienname, DstAKA, DstBeruf,
  DstLebensort, DstStort, DstGebjahr,
  DstGebmonat, DstGebtag,
  DstGebort, DstTaufjahr, DstTaufmonat, DstTauftag, DstTaufort, DstStjahr,
  DstBegjahr, DstIDNR: TField;
  NamexTeile: TNamexTeile;

  function Txt(AField: TField): string;
  begin
    if (AField = nil) or AField.IsNull then
      Result := ''
    else
      Result := AField.AsString;
  end;

begin
  T := GetTickCount64;
  AHW52ProfilLog('      ReloadList start');
  DataSet := FConfiguredListDataset;
  if DataSet = nil then Exit;
  InvalidateConfiguredDerivedCaches;
  DstNummer := DataSet.FindField('Nummer');
  DstName := DataSet.FindField('Name');
  DstVornamen := DataSet.FindField('Vornamen');
  DstFamilienname := DataSet.FindField('Familienname');
  DstAKA := DataSet.FindField('AKA');
  DstBeruf := DataSet.FindField('Beruf');
  DstLebensort := DataSet.FindField('Lebensort');
  DstStort := DataSet.FindField('Stort');
  DstGebjahr := DataSet.FindField('Gebjahr');
  DstGebmonat := DataSet.FindField('Gebmonat');
  DstGebtag := DataSet.FindField('Gebtag');
  DstGebort := DataSet.FindField('Gebort');
  DstTaufjahr := DataSet.FindField('Taufjahr');
  DstTaufmonat := DataSet.FindField('Taufmonat');
  DstTauftag := DataSet.FindField('Tauftag');
  DstTaufort := DataSet.FindField('Taufort');
  DstStjahr := DataSet.FindField('Stjahr');
  DstBegjahr := DataSet.FindField('Begjahr');
  DstIDNR := DataSet.FindField('IDNR');

  SelectedNumber := 0;
  SelectedName := '';
  SelectedGiven := '';
  SelectedBirthYear := '';
  if DataSet.Active and not DataSet.IsEmpty then
  begin
    if (DstNummer <> nil) and not DstNummer.IsNull then
      SelectedNumber := DstNummer.AsInteger;
    SelectedName := Txt(DstName);
    SelectedGiven := Txt(DstVornamen);
    SelectedBirthYear := Txt(DstGebjahr);
  end;
  Rows := nil;
  Count := 0;
  Query := FConfiguredSelectionQuery;
  OwnQuery := (Query = nil) or not Query.Active or
    (Query.SQLConnection <> FParadoxConnection) or
    (Query.SQLTransaction <> FParadoxTransaction);
  if OwnQuery then
  begin
    Query := TSQLQuery.Create(Self);
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + Table17.TableName;
  end;
  try
    if OwnQuery then
    begin
      Query.Open;
      AHW52ProfilMark('      ReloadList: Query.Open', T);
      ValidateConfiguredPersonBrowseQuery(Query);
      AHW52ProfilMark('      ReloadList: Validate', T);
    end;
    SrcNummer := Query.FindField('Nummer');
    SrcName := Query.FindField('Name');
    SrcVornamen := Query.FindField('Vornamen');
    SrcNamex := Query.FindField('Namex');
    SrcBeruf := Query.FindField('Beruf');
    SrcLebensort := Query.FindField('Lebensort');
    SrcStort := Query.FindField('Stort');
    SrcGebjahr := Query.FindField('Gebjahr');
    SrcGebmonat := Query.FindField('Gebmonat');
    SrcGebtag := Query.FindField('Gebtag');
    SrcGebort := Query.FindField('Gebort');
    SrcTaufjahr := Query.FindField('Taufjahr');
    SrcTaufmonat := Query.FindField('Taufmonat');
    SrcTauftag := Query.FindField('Tauftag');
    SrcTaufort := Query.FindField('Taufort');
    SrcStjahr := Query.FindField('Stjahr');
    SrcBegjahr := Query.FindField('Begjahr');
    SrcIDNR := Query.FindField('IDNR');

    RestoreNumber := 0;
    if (not OwnQuery) and (SrcNummer <> nil) and not SrcNummer.IsNull then
      RestoreNumber := SrcNummer.AsInteger;

    Query.First;
    while not Query.EOF do
    begin
      if ConfiguredPersonRowMatches(Query) then
      begin
        Row := Default(TConfiguredPersonListRow);
        if (SrcNummer <> nil) and not SrcNummer.IsNull then
          Row.Nummer := SrcNummer.AsInteger;
        Row.Name := Txt(SrcName);
        Row.Vornamen := Txt(SrcVornamen);
        Row.Beruf := Txt(SrcBeruf);
        Row.Lebensort := Txt(SrcLebensort);
        Row.Stort := Txt(SrcStort);
        if SrcNamex <> nil then
        begin
          ZerlegeNamex(Txt(SrcNamex), NamexTeile);
          Row.Familienname := NamexTeile.Familienname;
          Row.AKA := NamexTeile.Alias;
        end;
        Row.Gebjahr := Txt(SrcGebjahr);
        Row.Gebmonat := Txt(SrcGebmonat);
        Row.Gebtag := Txt(SrcGebtag);
        Row.Gebort := Txt(SrcGebort);
        Row.Taufjahr := Txt(SrcTaufjahr);
        Row.Taufmonat := Txt(SrcTaufmonat);
        Row.Tauftag := Txt(SrcTauftag);
        Row.Taufort := Txt(SrcTaufort);
        Row.Stjahr := Txt(SrcStjahr);
        Row.Begjahr := Txt(SrcBegjahr);
        Row.IDNR := Txt(SrcIDNR);
        if Count = Length(Rows) then
        begin
          if Count = 0 then SetLength(Rows, 16)
          else SetLength(Rows, Count * 2);
        end;
        Rows[Count] := Row;
        Inc(Count);
      end;
      Query.Next;
    end;
    if not OwnQuery then
    begin
      if RestoreNumber > 0 then
      begin
        Query.First;
        while not Query.EOF do
        begin
          if (SrcNummer <> nil) and not SrcNummer.IsNull and
             (SrcNummer.AsInteger = RestoreNumber) then
            Break;
          Query.Next;
        end;
      end
      else
        Query.First;
    end;
  finally
    if OwnQuery then
      Query.Free;
  end;
  AHW52ProfilMark(Format('      ReloadList: Zeilen lesen (%d)', [Count]), T);
  SetLength(Rows, Count);
  SortConfiguredListRows(Rows, FConfiguredListSortField,
    FConfiguredListSortDescending);
  AHW52ProfilMark('      ReloadList: Sortieren', T);
  DataSet.DisableControls;
  try
    try
      DataSet.ReadOnly := False;
      DataSet.First;
      while not DataSet.EOF do DataSet.Delete;
      for I := 0 to High(Rows) do
      begin
        DataSet.Append;
        if DstNummer <> nil then DstNummer.AsInteger := Rows[I].Nummer;
        if DstName <> nil then DstName.AsString := Rows[I].Name;
        if DstVornamen <> nil then DstVornamen.AsString := Rows[I].Vornamen;
        if DstFamilienname <> nil then
          DstFamilienname.AsString := Rows[I].Familienname;
        if DstAKA <> nil then DstAKA.AsString := Rows[I].AKA;
        if DstBeruf <> nil then DstBeruf.AsString := Rows[I].Beruf;
        if DstLebensort <> nil then DstLebensort.AsString := Rows[I].Lebensort;
        if DstStort <> nil then DstStort.AsString := Rows[I].Stort;
        if DstGebjahr <> nil then DstGebjahr.AsString := Rows[I].Gebjahr;
        if DstGebmonat <> nil then DstGebmonat.AsString := Rows[I].Gebmonat;
        if DstGebtag <> nil then DstGebtag.AsString := Rows[I].Gebtag;
        if DstGebort <> nil then DstGebort.AsString := Rows[I].Gebort;
        if DstTaufjahr <> nil then DstTaufjahr.AsString := Rows[I].Taufjahr;
        if DstTaufmonat <> nil then DstTaufmonat.AsString := Rows[I].Taufmonat;
        if DstTauftag <> nil then DstTauftag.AsString := Rows[I].Tauftag;
        if DstTaufort <> nil then DstTaufort.AsString := Rows[I].Taufort;
        if DstStjahr <> nil then DstStjahr.AsString := Rows[I].Stjahr;
        if DstBegjahr <> nil then DstBegjahr.AsString := Rows[I].Begjahr;
        if DstIDNR <> nil then DstIDNR.AsString := Rows[I].IDNR;
        DataSet.Post;
        if (I and 255) = 255 then
          DataSet.MergeChangeLog;
        if (I and 4095) = 4095 then
          AHW52Pump;
      end;
      DataSet.MergeChangeLog;
    finally
      DataSet.ReadOnly := True;
    end;
    AHW52ProfilMark('      ReloadList: BufDataset fuellen', T);
    Found := False;
    if (SelectedNumber > 0) or (SelectedName <> '') or
       (SelectedGiven <> '') or (SelectedBirthYear <> '') then
    begin
      { Zuerst den exakten Datensatz suchen; nach einer Namensänderung
        bleibt die Person über Nummer und Vornamen auffindbar. }
      DataSet.First;
      while not DataSet.EOF do
      begin
        if (DstNummer <> nil) and (DstNummer.AsInteger = SelectedNumber) and
           (Txt(DstVornamen) = SelectedGiven) and
           (Txt(DstGebjahr) = SelectedBirthYear) then
        begin
          Found := True;
          Break;
        end;
        DataSet.Next;
      end;
      if not Found and (SelectedNumber > 0) then
      begin
        DataSet.First;
        while not DataSet.EOF do
        begin
          if (DstNummer <> nil) and (DstNummer.AsInteger = SelectedNumber) then
          begin
            Found := True;
            Break;
          end;
          DataSet.Next;
        end;
      end;
    end;
    if not Found and DataSet.Active and not DataSet.IsEmpty then
      DataSet.First;
  finally
    DataSet.EnableControls;
  end;
  AHW52ProfilMark('      ReloadList: Auswahl wiederherstellen', T);
end;


procedure TDataModule2.RefreshConfiguredPersonList(ASource: TDataSource);
begin
  if not IsConfiguredPersonList(ASource) then Exit;
  ReloadConfiguredPersonList;
end;

procedure TDataModule2.SortConfiguredPersonList(ASource: TDataSource;
  const AFieldName: string; ADescending: Boolean);
var
  Field: TField;
begin
  if not IsConfiguredPersonList(ASource) then Exit;
  Field := FConfiguredListDataset.FindField(AFieldName);
  if Field = nil then Exit;
  FConfiguredListSortField := Field.FieldName;
  FConfiguredListSortDescending := ADescending;
  ReloadConfiguredPersonList;
end;

function TDataModule2.ResolveConfiguredPersonBrowseQuery(
  ASource: TDataSource; out AQuery: TDataSet): Boolean;
begin
  Result := False;
  AQuery := nil;
  if ASource = nil then Exit(False);
  { Zuerst nur die Identitaet pruefen: nach CloseDataAccess kann die
    uebergebene Quelle bereits freigegeben sein. }
  if (ASource = FConfiguredSelectionSource) and
     ResolveConfiguredSelectionDataSet(ASource, AQuery) then
    Exit(True);
  if (ASource = FConfiguredListSource) and IsConfiguredPersonList(ASource) then
  begin
    AQuery := FConfiguredListDataset;
    Exit(True);
  end;
end;

function TDataModule2.IsConfiguredTenantWritable: Boolean;
begin
  Result := FConfiguredTenantWritable and Assigned(FParadoxConnection) and
    FParadoxConnection.Connected and Assigned(FParadoxTransaction) and
    FParadoxTransaction.Active and
    (FParadoxTransaction.Database = FParadoxConnection);
end;

function TDataModule2.ReadOnlyPersonSelectionDirectory: string;
begin
  Result := '';
  if Assigned(FParadoxConnection) and FParadoxConnection.Connected and
     FParadoxConnection.ReadOnlyAccess and
     Assigned(FParadoxTransaction) and FParadoxTransaction.Active and
     (FParadoxTransaction.Database = FParadoxConnection) then
    Result := ExpandFileName(FParadoxConnection.DatabaseName);
end;

function TDataModule2.ReadConfiguredPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
var
  Directory: string;
  Repository: IAHW52PictureGalleryRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  Repository := CreateAHW52PictureGalleryRepository(Directory);
  Result := Repository.ReadPersonPictures(APersonNumber);
end;

function TDataModule2.ReadConfiguredPersonEditPictures(
  APersonNumber: LongInt): TAHW52EditPictureImages;
var
  Directory: string;
  Repository: IAHW52EditPictureRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  Repository := CreateAHW52EditPictureRepository(Directory);
  Result := Repository.ReadPersonEditPictures(APersonNumber);
end;

function TDataModule2.AddConfiguredPersonPicture(APersonNumber: LongInt;
  const ASourceFileName: string): TAHW52PictureWriteResult;
var
  Directory: string;
  Repository: IAHW52PictureWriteRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  Repository := CreateAHW52PictureWriteRepository(Directory);
  Result := Repository.AddPersonPicture(APersonNumber, ASourceFileName);
end;

function TDataModule2.RemoveConfiguredPersonPicture(APersonNumber: LongInt;
  ASlot: Integer): TAHW52PictureWriteResult;
var
  Directory: string;
  Repository: IAHW52PictureWriteRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  Repository := CreateAHW52PictureWriteRepository(Directory);
  Result := Repository.RemovePersonPicture(APersonNumber, ASlot);
end;

function TDataModule2.HasConfiguredPictures: Boolean;
var
  Directory: string;
  Repository: IAHW52PictureWriteRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  Repository := CreateAHW52PictureWriteRepository(Directory);
  Result := Repository.HasAnyPictures;
end;

function TDataModule2.ConvertConfiguredBmpToJpeg(
  const ASourceFileName: string): TAHW52PictureWriteResult;
var
  Directory: string;
  Repository: IAHW52PictureWriteRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  Repository := CreateAHW52PictureWriteRepository(Directory);
  Result := Repository.ConvertBmpToJpeg(ASourceFileName);
end;

function TDataModule2.RemoveAllConfiguredPictures(
  const AArchiveFolderName: string): TAHW52PictureBatchResult;
var
  Directory: string;
  Repository: IAHW52PictureWriteRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  Repository := CreateAHW52PictureWriteRepository(Directory);
  Result := Repository.RemoveAllPictures(AArchiveFolderName);
end;

function TDataModule2.ImportConfiguredPictures(
  const ASourceDirectory: string): TAHW52PictureBatchResult;
var
  Directory: string;
  Repository: IAHW52PictureWriteRepository;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) or
     (Directory = '') then
    raise EDataModuleInterfaceUnavailable.Create(
      'Für Bilder ist ein geöffneter Mandant erforderlich.');
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist schreibgeschützt.');
  Repository := CreateAHW52PictureWriteRepository(Directory);
  Result := Repository.ImportPictures(ASourceDirectory);
end;

function TDataModule2.CanWriteConfiguredPerson: Boolean;
var
  Directory, TableName: string;
begin
  Result := False;
  Directory := ReadOnlyPersonSelectionDirectory;
  if (Directory = '') or (Table17 = nil) then Exit;
  TableName := Table17.TableName;
  if (TableName = '') or (ExtractFileName(TableName) <> TableName) then Exit;
  if ExtractFileExt(TableName) = '' then TableName := TableName + '.DB';
  TableName := IncludeTrailingPathDelimiter(Directory) + TableName;
  Result := PathSupportsWrite(TableName);
end;

function TDataModule2.CanWriteConfiguredPartnership: Boolean;
var
  Directory, TableName: string;
begin
  Result := False;
  Directory := ReadOnlyPersonSelectionDirectory;
  if (Directory = '') or (Table5 = nil) then Exit;
  TableName := Table5.TableName;
  if (TableName = '') or (ExtractFileName(TableName) <> TableName) then Exit;
  if ExtractFileExt(TableName) = '' then TableName := TableName + '.DB';
  TableName := IncludeTrailingPathDelimiter(Directory) + TableName;
  Result := PathSupportsWrite(TableName);
end;

function TDataModule2.CanEditConfiguredPlaces: Boolean;
var
  Directory, TableName: string;

  function ExistingTableWritable(ATable: TSQLTable): Boolean;
  begin
    Result := True;
    if (ATable = nil) or (ATable.TableName = '') then Exit;
    TableName := ATable.TableName;
    if (ExtractFileName(TableName) <> TableName) then Exit(False);
    if ExtractFileExt(TableName) = '' then TableName := TableName + '.DB';
    TableName := IncludeTrailingPathDelimiter(Directory) + TableName;
    if not FileExists(TableName) then Exit(True);
    Result := PathSupportsWrite(TableName);
  end;

begin
  Result := False;
  Directory := ReadOnlyPersonSelectionDirectory;
  if (Directory = '') or (Table13 = nil) or (Table13.TableName = '') then Exit;
  TableName := Table13.TableName;
  if ExtractFileName(TableName) <> TableName then Exit;
  if ExtractFileExt(TableName) = '' then TableName := TableName + '.DB';
  TableName := IncludeTrailingPathDelimiter(Directory) + TableName;
  if not FileExists(TableName) then Exit;
  if not PathSupportsWrite(TableName) then Exit;
  if not ExistingTableWritable(Table17) then Exit;
  if not ExistingTableWritable(Table5) then Exit;
  Result := True;
end;

procedure TDataModule2.SaveConfiguredPartnership(ASource: TDataSource;
  AGeneration: QWord; ARecordNumber, APersonNumber, APartnerNumber: LongInt;
  const AExpected, ADetails: TMarriageDetails);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, SourceTable: string;
  RegisteredTitle: Boolean;

  procedure RegisterChangedTitle(const AOldValue, ANewValue: string);
  begin
    if (AOldValue = ANewValue) or (Trim(ANewValue) = '') then Exit;
    if SourceTable = '' then
      SourceTable := ResolveTenantTableName(Directory, 'sour2.DB', True);
    if EnsureSourceTitle(Connection, Directory, SourceTable, ANewValue,
      Comparators) then RegisteredTitle := True;
  end;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create('Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not CanWriteConfiguredPartnership then
    raise EDataModuleWriteUnavailable.Create('Die Beziehungsdaten sind schreibgeschützt.');
  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Comparators := nil;
  SourceTable := '';
  RegisteredTitle := False;
  try
    Comparators := TDBParadoxComparatorFactory.Create;
    Comparators.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Comparators.RegisterComparatorForSortOrder('intl',
      TDBParadoxIntlComparator.Create);
    Comparators.RegisterComparatorForSortOrder('ANSIINTL',
      TDBParadoxAnsiIntlComparator.Create);
    Comparators.RegisterComparatorForSortOrder('DBWINUS0',
      TDBParadoxDBWinUS0Comparator.Create);
    Comparators.RegisterComparatorForSortOrder('ascii',
      TDBParadoxAsciiComparator.Create);
    Connection.SetSecondaryComparatorFactory(Comparators);
    Connection.DatabaseName := Directory;
    Connection.MemoReadCodePage := 850;
    Connection.StrictAlphaCodePageWrites := True;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create('Der Mandant ist nicht mehr verfügbar.');
    try
      RegisterChangedTitle(AExpected.Hqu, ADetails.Hqu);
      RegisterChangedTitle(AExpected.Saqu, ADetails.Saqu);
      RegisterChangedTitle(AExpected.Schqu, ADetails.Schqu);
      SaveMarriageDetails(Connection, Table5.TableName, ARecordNumber,
        APersonNumber, APartnerNumber, AExpected, ADetails);
    except
      on E: Exception do
      begin
        if RegisteredTitle then
          E.Message := E.Message +
            ' Neue Quellentitel wurden bereits in der Quellendatei registriert.';
        raise;
      end;
    end;
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

function TDataModule2.CommitConfiguredPersonDraft(ASource: TDataSource;
  AGeneration: QWord; ABezugspersonNummer: Integer;
  ABeziehung: TNeuePersonBeziehung; const ABezugspersonGeschlecht: string;
  AVaterNummer, AMutterNummer, APartnerNummer: Integer;
  const ADaten: TPersonenEntwurfDaten): LongInt;
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable, MarriageTable, ReservationTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschützt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  PersonTable := Table17.TableName;
  MarriageTable := '';
  if ABeziehung in [npbPartnerMann, npbPartnerFrau, npbPartner] then
  begin
    if (Table5 = nil) or (Table5.TableName = '') then
      raise EDataModuleWriteUnavailable.Create(
        'Die Beziehungstabelle ist nicht verfügbar.');
    MarriageTable := Table5.TableName;
  end;
  ReservationTable := '';
  if (Table4 <> nil) and (Table4.TableName <> '') and
     FileExists(IncludeTrailingPathDelimiter(Directory) + Table4.TableName) then
    ReservationTable := Table4.TableName;

  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Comparators := nil;
  try
    Comparators := TDBParadoxComparatorFactory.Create;
    Comparators.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Comparators.RegisterComparatorForSortOrder('intl',
      TDBParadoxIntlComparator.Create);
    Comparators.RegisterComparatorForSortOrder('ANSIINTL',
      TDBParadoxAnsiIntlComparator.Create);
    Comparators.RegisterComparatorForSortOrder('DBWINUS0',
      TDBParadoxDBWinUS0Comparator.Create);
    Comparators.RegisterComparatorForSortOrder('ascii',
      TDBParadoxAsciiComparator.Create);
    Connection.SetSecondaryComparatorFactory(Comparators);
    Connection.DatabaseName := Directory;
    Connection.MemoReadCodePage := 850;
    Connection.StrictAlphaCodePageWrites := True;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    Result := CommitPersonDraft(Connection, PersonTable, MarriageTable,
      ReservationTable, ABezugspersonNummer, ABeziehung,
      ABezugspersonGeschlecht, AVaterNummer, AMutterNummer, APartnerNummer,
      ADaten);
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

function OpenConfiguredWriteConnection(const ADirectory: string;
  out ATransaction: TSQLTransaction;
  out AComparators: TDBParadoxComparatorFactory): TDBParadoxConnection;
begin
  AComparators := TDBParadoxComparatorFactory.Create;
  AComparators.RegisterComparatorForSortOrder('intl850',
    TDBParadoxIntl850Comparator.Create);
  AComparators.RegisterComparatorForSortOrder('intl',
    TDBParadoxIntlComparator.Create);
  AComparators.RegisterComparatorForSortOrder('ANSIINTL',
    TDBParadoxAnsiIntlComparator.Create);
  AComparators.RegisterComparatorForSortOrder('DBWINUS0',
    TDBParadoxDBWinUS0Comparator.Create);
  AComparators.RegisterComparatorForSortOrder('ascii',
    TDBParadoxAsciiComparator.Create);
  Result := TDBParadoxConnection.Create(nil);
  ATransaction := TSQLTransaction.Create(nil);
  try
    Result.SetSecondaryComparatorFactory(AComparators);
    Result.DatabaseName := ADirectory;
    Result.MemoReadCodePage := 850;
    Result.StrictAlphaCodePageWrites := True;
    Result.Transaction := ATransaction;
    ATransaction.Database := Result;
    Result.Connected := True;
  except
    FreeAndNil(ATransaction);
    FreeAndNil(Result);
    FreeAndNil(AComparators);
    raise;
  end;
end;

procedure TDataModule2.SpeichereOrt(const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
  AAktuellePersonNummer: LongInt);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PlaceTable, PersonTable, MarriageTable: string;
begin
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanEditConfiguredPlaces then
    raise EDataModuleWriteUnavailable.Create(
      'Die Ortsdatei ist schreibgeschützt.');
  if (Directory = '') or (Table13 = nil) or (Table13.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Ortsdatei ist nicht verfügbar.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  PlaceTable := Table13.TableName;
  PersonTable := Table17.TableName;
  MarriageTable := '';
  if (Table5 <> nil) and (Table5.TableName <> '') then
    MarriageTable := Table5.TableName;
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if ReadOnlyPersonSelectionDirectory <> Directory then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    AHW52OrtWriter.SpeichereOrtDetails(Connection, PlaceTable, PersonTable,
      MarriageTable, AAlterName, ANeuerName, ADetails, AAlleVorkommen,
      AAktuellePersonNummer);
    InvalidateConfiguredDerivedCaches;
    FDerivedCacheStampValid := False;
    FDerivedListsValid := False;
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

procedure TDataModule2.TrenneConfiguredFamilienbeziehung(ASource: TDataSource;
  AGeneration: QWord; ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable, MarriageTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschützt.');
  if AArt = fmPartner then
  begin
    if not CanWriteConfiguredPartnership then
      raise EDataModuleWriteUnavailable.Create(
        'Die Beziehungsdaten sind schreibgeschützt.');
    if (Table5 = nil) or (Table5.TableName = '') then
      raise EDataModuleWriteUnavailable.Create(
        'Die Beziehungstabelle ist nicht verfügbar.');
    MarriageTable := Table5.TableName;
  end
  else
  begin
    if not CanWriteConfiguredPerson then
      raise EDataModuleWriteUnavailable.Create(
        'Die Personendaten sind schreibgeschützt.');
    MarriageTable := '';
  end;
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  PersonTable := Table17.TableName;
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    UnlinkFamilyRelation(Connection, PersonTable, MarriageTable,
      ABezug, AZiel, AArt);
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

procedure TDataModule2.VerbindeConfiguredFamilienperson(ASource: TDataSource;
  AGeneration: QWord; ABezug, AZiel: LongInt; AArt: TFamilienVerknuepfung);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable, MarriageTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschützt.');
  if AArt = fvPartner then
  begin
    if not CanWriteConfiguredPartnership then
      raise EDataModuleWriteUnavailable.Create(
        'Die Beziehungsdaten sind schreibgeschützt.');
    if (Table5 = nil) or (Table5.TableName = '') then
      raise EDataModuleWriteUnavailable.Create(
        'Die Beziehungstabelle ist nicht verfügbar.');
    MarriageTable := Table5.TableName;
  end
  else
    MarriageTable := '';
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  PersonTable := Table17.TableName;
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    LinkFamilyRelation(Connection, PersonTable, MarriageTable,
      ABezug, AZiel, AArt);
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

procedure TDataModule2.EntferneConfiguredBiologischeEltern(
  ASource: TDataSource; AGeneration: QWord; ANumber: LongInt);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfǬgbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschǬtzt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfǬgbar.');
  PersonTable := Table17.TableName;
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfǬgbar.');
    ClearBiologicalParents(Connection, PersonTable, ANumber);
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

procedure TDataModule2.LoescheConfiguredPerson(ASource: TDataSource;
  AGeneration: QWord; APersonNumber: LongInt);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable, MarriageTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschützt.');
  if (Table5 <> nil) and (Table5.TableName <> '') and
    not CanWriteConfiguredPartnership then
    raise EDataModuleWriteUnavailable.Create(
      'Die Beziehungsdaten sind schreibgeschützt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  PersonTable := Table17.TableName;
  if (Table5 <> nil) and (Table5.TableName <> '') then
    MarriageTable := Table5.TableName
  else
    MarriageTable := '';
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    DeletePersonWithRelations(Connection, PersonTable, MarriageTable,
      APersonNumber);
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

procedure TDataModule2.AktualisiereConfiguredIDs(ASource: TDataSource;
  AGeneration: QWord; AAktion: TIDNummernAktion;
  AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschützt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  PersonTable := Table17.TableName;
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    AktualisierePersonenIDs(Connection, PersonTable, AAktion, AFortschritt,
      ARegel);
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

function TDataModule2.BereiteIDAktualisierungVor: Integer;
var
  Number: LongInt;
  PersonName: string;
begin
  Result := 0;
  if not DataAccessGenerationAvailable or
    not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if SelectionAktuelleNummer(FConfiguredSelectionSource, Number, PersonName) then
    Result := Number;
end;

procedure TDataModule2.AktualisiereIDs(AAktion: TIDNummernAktion;
  AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
begin
  if not Assigned(ARegel) then
    raise EDataModuleWriteRequestInvalid.Create(DMIDNummernRegelFehlt);
  AktualisiereConfiguredIDs(FConfiguredSelectionSource, DataAccessGeneration,
    AAktion, AFortschritt, ARegel);
end;

procedure TDataModule2.StellePersonNachIDAktualisierungWieder(
  ANummer: Integer);
begin
  if (ANummer > 0) and
    IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    SelectConfiguredPersonNumber(FConfiguredSelectionSource, ANummer);
end;

procedure TDataModule2.OrdneConfiguredEhenUndKinder(ASource: TDataSource;
  AGeneration: QWord; AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Comparators: TDBParadoxComparatorFactory;
  Directory, PersonTable, MarriageTable: string;
begin
  if not DataAccessGenerationAvailable or
    (AGeneration <> DataAccessGeneration) or
    not IsConfiguredPersonSelection(ASource) then
    raise EDataModuleWriteUnavailable.Create(
      'Der Mandant ist nicht mehr verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if not IsConfiguredTenantWritable or not CanWriteConfiguredPerson then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personendaten sind schreibgeschützt.');
  if not CanWriteConfiguredPartnership then
    raise EDataModuleWriteUnavailable.Create(
      'Die Beziehungsdaten sind schreibgeschützt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personentabelle ist nicht verfügbar.');
  if (Table5 = nil) or (Table5.TableName = '') then
    raise EDataModuleWriteUnavailable.Create(
      'Die Beziehungstabelle ist nicht verfügbar.');
  PersonTable := Table17.TableName;
  MarriageTable := Table5.TableName;
  Comparators := nil;
  Connection := OpenConfiguredWriteConnection(Directory, Transaction,
    Comparators);
  try
    if not DataAccessGenerationAvailable or
      (AGeneration <> DataAccessGeneration) or
      not IsConfiguredPersonSelection(ASource) or
      (ReadOnlyPersonSelectionDirectory <> Directory) then
      raise EDataModuleWriteUnavailable.Create(
        'Der Mandant ist nicht mehr verfügbar.');
    AHW52FamilyOrderWriter.OrdneEhenUndKinder(Connection, PersonTable,
      MarriageTable, AFortschritt, ARegeln);
    InvalidateConfiguredDerivedCaches;
    FDerivedCacheStampValid := False;
    FDerivedListsValid := False;
  finally
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

procedure TDataModule2.OrdneEhenUndKinder(AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);
begin
  if not Assigned(ARegeln.Beginne) or not Assigned(ARegeln.NaechsteNummer) or
     not Assigned(ARegeln.Indexjahr) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die Familiennummerierungsregeln fehlen.');
  OrdneConfiguredEhenUndKinder(FConfiguredSelectionSource,
    DataAccessGeneration, AFortschritt, ARegeln);
end;

function PlausFieldText(ADataSet: TDataSet; const AFieldName: string): string;
var
  Field: TField;
begin
  Result := '';
  if ADataSet = nil then Exit;
  Field := ADataSet.FindField(AFieldName);
  if (Field = nil) or Field.IsNull then Exit;
  if Field is TStringField then
    Result := Field.AsUTF8String
  else
    Result := Field.AsString;
end;

function PlausFieldInt(ADataSet: TDataSet; const AFieldName: string): Integer;
var
  Field: TField;
begin
  Result := 0;
  if ADataSet = nil then Exit;
  Field := ADataSet.FindField(AFieldName);
  if (Field = nil) or Field.IsNull then Exit;
  Result := Field.AsInteger;
end;

function FindPlausibilitaetsPerson(const APersons: TPlausibilitaetsPersonRows;
  ANummer: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to High(APersons) do
    if APersons[I].Nummer = ANummer then Exit(I);
  Result := -1;
end;

function PlausibilitaetsGrunddaten(
  const APerson: TPlausibilitaetsPersonRow): TPlausibilitaetsGrunddaten;
begin
  Result := Default(TPlausibilitaetsGrunddaten);
  Result.Name := APerson.Name;
  Result.Vornamen := APerson.Vornamen;
  Result.Geburtsort := APerson.Gebort;
  Result.Taufort := APerson.Taufort;
  Result.Sterbeort := APerson.Stort;
  Result.Bestattungsort := APerson.Begort;
  Result.Geschlecht := APerson.Geschlecht;
  Result.Rufname := APerson.Rufname;
end;

function PlausibilitaetsLebensdaten(
  const APerson: TPlausibilitaetsPersonRow): TPlausibilitaetsLebensdaten;
begin
  Result := Default(TPlausibilitaetsLebensdaten);
  Result.Lebt := APerson.Lebt;
  Result.Geburtsjahr := APerson.Gebjahr;
  Result.Taufjahr := APerson.Taufjahr;
  Result.Sterbejahr := APerson.Stjahr;
  Result.Sterbemonat := APerson.Stmonat;
  Result.Sterbetag := APerson.Sttag;
  Result.Sterbeort := APerson.Stort;
  Result.Bestattungsjahr := APerson.Begjahr;
  Result.Bestattungsmonat := APerson.Begmonat;
  Result.Bestattungstag := APerson.Begtag;
  Result.Bestattungsort := APerson.Begort;
end;

function PlausibilitaetsElternteil(const APersons: TPlausibilitaetsPersonRows;
  AIndex: Integer; AVater: Boolean): TPlausibilitaetsElternteil;
var
  Verweis, ElternIndex: Integer;
begin
  Result := Default(TPlausibilitaetsElternteil);
  if AVater then
    Verweis := APersons[AIndex].Vater
  else
    Verweis := APersons[AIndex].Mutter;
  Result.Verweis := Verweis;
  if Verweis > 0 then
  begin
    ElternIndex := FindPlausibilitaetsPerson(APersons, Verweis);
    if ElternIndex >= 0 then
    begin
      Result.Nummer := APersons[ElternIndex].Nummer;
      Result.Geschlecht := APersons[ElternIndex].Geschlecht;
    end;
  end;
end;

function PlausibilitaetsEhe(const APerson: TPlausibilitaetsPersonRow;
  const AEhe: TPlausibilitaetsEheRow): TPlausibilitaetsEhe;
begin
  Result := Default(TPlausibilitaetsEhe);
  Result.Geburtsjahr := APerson.Gebjahr;
  Result.Taufjahr := APerson.Taufjahr;
  Result.Sterbejahr := APerson.Stjahr;
  Result.Bestattungsjahr := APerson.Begjahr;
  Result.Heiratsort := AEhe.Hort;
  Result.Standesamtsort := AEhe.Saort;
  Result.Scheidungsort := AEhe.Schort;
  Result.Heiratsjahr := AEhe.Hjahr;
  Result.Standesamtsjahr := AEhe.Sajahr;
  Result.Scheidungsjahr := AEhe.Schjahr;
end;

procedure PruefeConfiguredPlausibilitaetsPartner(
  const APersons: TPlausibilitaetsPersonRows;
  const AMarriages: TPlausibilitaetsEheRows; AIndex: Integer;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln);
var
  I, PartnerIndex, Aktuell: Integer;
  Geschlecht, PartnerGeschlecht: string;
begin
  if Length(AMarriages) = 0 then Exit;
  Aktuell := APersons[AIndex].Nummer;
  Geschlecht := APersons[AIndex].Geschlecht;
  for I := 0 to High(AMarriages) do
    if AMarriages[I].Nummer = Aktuell then
    begin
      PartnerIndex := FindPlausibilitaetsPerson(APersons,
        AMarriages[I].Epnum);
      if PartnerIndex >= 0 then
        PartnerGeschlecht := APersons[PartnerIndex].Geschlecht
      else
        PartnerGeschlecht := '';
      ARegeln.Partner(Aktuell, Geschlecht, PartnerGeschlecht, AAnzahl,
        AZeile);
    end;
end;

procedure PruefeConfiguredElternLebenszeit(
  const APersons: TPlausibilitaetsPersonRows; AIndex: Integer;
  AVater: Boolean; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln);
var
  Kind: TPlausibilitaetsPersonRow;
  ElternIndex, Elternnummer, Kindjahr, Elternmonate, Kindmonate,
    Sterbejahr: Integer;
begin
  Kind := APersons[AIndex];
  if AVater then
    Elternnummer := Kind.Vater
  else
    Elternnummer := Kind.Mutter;
  if (Elternnummer <= 0) or (Trim(Kind.Gebjahr) = '') then Exit;
  Kindjahr := StrToInt(Trim(Kind.Gebjahr));
  ElternIndex := FindPlausibilitaetsPerson(APersons, Elternnummer);
  if Trim(Kind.Gebmonat) <> '' then
  begin
    if ElternIndex >= 0 then
      ARegeln.Elterngeburt(Kind.Nummer, Kindjahr, AVater,
        APersons[ElternIndex].Gebjahr, AAnzahl, AZeile);
    if (ElternIndex >= 0) and
       (Trim(APersons[ElternIndex].Stjahr) <> '') then
    begin
      if Trim(APersons[ElternIndex].Stmonat) <> '' then
      begin
        try
          Elternmonate := ARegeln.Monatszahl(APersons[ElternIndex].Stjahr,
            APersons[ElternIndex].Stmonat);
          Kindmonate := ARegeln.Monatszahl(Kind.Gebjahr, Kind.Gebmonat);
          ARegeln.Elternsterbemonat(Kind.Nummer, Kindmonate, Elternmonate,
            AVater, AAnzahl, AZeile);
        except
        end;
      end
      else
      begin
        if ElternIndex >= 0 then
          ARegeln.Elterngeburt(Kind.Nummer, Kindjahr, AVater,
            APersons[ElternIndex].Gebjahr, AAnzahl, AZeile);
        if (ElternIndex >= 0) and
           (Trim(APersons[ElternIndex].Stjahr) <> '') then
          try
            Sterbejahr := StrToInt(Trim(APersons[ElternIndex].Stjahr));
            ARegeln.Elternsterbejahr(Kind.Nummer, Sterbejahr, AVater,
              Kind.Gebjahr, AAnzahl, AZeile);
          except
          end;
      end;
    end;
  end
  else
  begin
    if ElternIndex >= 0 then
      ARegeln.Elterngeburt(Kind.Nummer, Kindjahr, AVater,
        APersons[ElternIndex].Gebjahr, AAnzahl, AZeile);
    if (ElternIndex >= 0) and
       (Trim(APersons[ElternIndex].Stjahr) <> '') then
      try
        Sterbejahr := StrToInt(Trim(APersons[ElternIndex].Stjahr));
        ARegeln.Elternsterbejahr(Kind.Nummer, Sterbejahr, AVater,
          Kind.Gebjahr, AAnzahl, AZeile);
      except
      end;
  end;
end;

function TDataModule2.PruefeConfiguredPlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln): Integer;
var
  PersonQuery, MarriageQuery: TSQLQuery;
  Persons: TPlausibilitaetsPersonRows;
  Marriages: TPlausibilitaetsEheRows;
  Person: TPlausibilitaetsPersonRow;
  Marriage: TPlausibilitaetsEheRow;
  I, J, Processed, Total, Anzahl, Aktuell: Integer;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  Persons := nil;
  Marriages := nil;
  PersonQuery := TSQLQuery.Create(nil);
  MarriageQuery := TSQLQuery.Create(nil);
  try
    PersonQuery.SQLConnection := FParadoxConnection;
    PersonQuery.SQLTransaction := FParadoxTransaction;
    PersonQuery.ReadOnly := True;
    PersonQuery.SQL.Text := 'SELECT * FROM ' + Table17.TableName;
    PersonQuery.Open;
    if (PersonQuery.FindField('Nummer') = nil) or
       (PersonQuery.FindField('Vater') = nil) or
       (PersonQuery.FindField('Mutter') = nil) then
      raise EDatabaseError.Create(
        'Die Personentabelle enthält nicht die erwarteten Felder.');
    while not PersonQuery.EOF do
    begin
      Person := Default(TPlausibilitaetsPersonRow);
      Person.Nummer := PlausFieldInt(PersonQuery, 'Nummer');
      Person.Vater := PlausFieldInt(PersonQuery, 'Vater');
      Person.Mutter := PlausFieldInt(PersonQuery, 'Mutter');
      Person.Name := PlausFieldText(PersonQuery, 'Name');
      Person.Vornamen := PlausFieldText(PersonQuery, 'Vornamen');
      Person.Gebtag := PlausFieldText(PersonQuery, 'Gebtag');
      Person.Gebmonat := PlausFieldText(PersonQuery, 'Gebmonat');
      Person.Gebjahr := PlausFieldText(PersonQuery, 'Gebjahr');
      Person.Gebort := PlausFieldText(PersonQuery, 'Gebort');
      Person.Tauftag := PlausFieldText(PersonQuery, 'Tauftag');
      Person.Taufmonat := PlausFieldText(PersonQuery, 'Taufmonat');
      Person.Taufjahr := PlausFieldText(PersonQuery, 'Taufjahr');
      Person.Taufort := PlausFieldText(PersonQuery, 'Taufort');
      Person.Sttag := PlausFieldText(PersonQuery, 'Sttag');
      Person.Stmonat := PlausFieldText(PersonQuery, 'Stmonat');
      Person.Stjahr := PlausFieldText(PersonQuery, 'Stjahr');
      Person.Stort := PlausFieldText(PersonQuery, 'Stort');
      Person.Begtag := PlausFieldText(PersonQuery, 'Begtag');
      Person.Begmonat := PlausFieldText(PersonQuery, 'Begmonat');
      Person.Begjahr := PlausFieldText(PersonQuery, 'Begjahr');
      Person.Begort := PlausFieldText(PersonQuery, 'Begort');
      Person.Geschlecht := PlausFieldText(PersonQuery, 'Geschlecht');
      Person.Rufname := PlausFieldText(PersonQuery, 'Rufname');
      Person.Lebt := PlausFieldText(PersonQuery, 'Lebt');
      SetLength(Persons, Length(Persons) + 1);
      Persons[High(Persons)] := Person;
      PersonQuery.Next;
    end;
    PersonQuery.Close;
    if (Table5 <> nil) and (Table5.TableName <> '') then
    begin
      MarriageQuery.SQLConnection := FParadoxConnection;
      MarriageQuery.SQLTransaction := FParadoxTransaction;
      MarriageQuery.ReadOnly := True;
      MarriageQuery.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
      MarriageQuery.Open;
      if (MarriageQuery.FindField('Nummer') = nil) or
         (MarriageQuery.FindField('Epnum') = nil) then
        raise EDatabaseError.Create(
          'Die Beziehungstabelle enthält nicht die erwarteten Felder.');
      while not MarriageQuery.EOF do
      begin
        Marriage := Default(TPlausibilitaetsEheRow);
        Marriage.Nummer := PlausFieldInt(MarriageQuery, 'Nummer');
        Marriage.Epnum := PlausFieldInt(MarriageQuery, 'Epnum');
        Marriage.Hort := PlausFieldText(MarriageQuery, 'Hort');
        Marriage.Saort := PlausFieldText(MarriageQuery, 'Saort');
        Marriage.Schort := PlausFieldText(MarriageQuery, 'Schort');
        Marriage.Hjahr := PlausFieldText(MarriageQuery, 'Hjahr');
        Marriage.Sajahr := PlausFieldText(MarriageQuery, 'Sajahr');
        Marriage.Schjahr := PlausFieldText(MarriageQuery, 'Schjahr');
        SetLength(Marriages, Length(Marriages) + 1);
        Marriages[High(Marriages)] := Marriage;
        MarriageQuery.Next;
      end;
      MarriageQuery.Close;
    end;
  finally
    MarriageQuery.Free;
    PersonQuery.Free;
  end;

  Anzahl := 0;
  Total := Length(Persons);
  Processed := 0;
  for I := 0 to High(Persons) do
  begin
    Aktuell := Persons[I].Nummer;
    try
      Inc(Processed);
      if Assigned(AFortschritt) then AFortschritt(Processed, Total);
      ARegeln.Grunddaten(Aktuell, PlausibilitaetsGrunddaten(Persons[I]),
        Anzahl, AZeile);
      ARegeln.Elternteil(Aktuell, True,
        PlausibilitaetsElternteil(Persons, I, True), Anzahl, AZeile);
      ARegeln.Elternteil(Aktuell, False,
        PlausibilitaetsElternteil(Persons, I, False), Anzahl, AZeile);
      PruefeConfiguredPlausibilitaetsPartner(Persons, Marriages, I, Anzahl,
        AZeile, ARegeln);
      ARegeln.Lebensdaten(Aktuell, PlausibilitaetsLebensdaten(Persons[I]),
        Anzahl, AZeile);
      PruefeConfiguredElternLebenszeit(Persons, I, True, Anzahl, AZeile,
        ARegeln);
      PruefeConfiguredElternLebenszeit(Persons, I, False, Anzahl, AZeile,
        ARegeln);
      for J := 0 to High(Marriages) do
        if Marriages[J].Nummer = Aktuell then
          ARegeln.Ehe(Aktuell, PlausibilitaetsEhe(Persons[I], Marriages[J]),
            Anzahl, AZeile);
    except
      on E: Exception do
        if Assigned(AZeile) then
          Anzahl := AZeile(Aktuell, DMPlausibilitaetDatumsfehler);
    end;
  end;
  Result := Anzahl;
end;

function PersonenlistenTextVergleich(const ALeft, ARight: string): Integer;
begin
  Result := ConfiguredListTextCompare(ALeft, ARight);
end;

function ComparePersonenlistenRows(const ALeft,
  ARight: TPersonenlistenPersonRow): Integer;
begin
  Result := PersonenlistenTextVergleich(ALeft.Name, ARight.Name);
  if Result <> 0 then Exit;
  Result := PersonenlistenTextVergleich(ALeft.Vornamen, ARight.Vornamen);
  if Result <> 0 then Exit;
  Result := PersonenlistenTextVergleich(ALeft.Gebjahr, ARight.Gebjahr);
  if Result <> 0 then Exit;
  Result := PersonenlistenTextVergleich(ALeft.Indj, ARight.Indj);
  if Result <> 0 then Exit;
  Result := PersonenlistenTextVergleich(ALeft.Indm, ARight.Indm);
  if Result <> 0 then Exit;
  Result := PersonenlistenTextVergleich(ALeft.Indt, ARight.Indt);
  if Result <> 0 then Exit;
  if ALeft.Nummer < ARight.Nummer then Result := -1
  else if ALeft.Nummer > ARight.Nummer then Result := 1
  else Result := 0;
end;

procedure SortPersonenlistenRows(var ARows: TPersonenlistenPersonRows;
  ALeft, ARight: Integer);
var
  I, J: Integer;
  Pivot, Temp: TPersonenlistenPersonRow;
begin
  if ALeft >= ARight then Exit;
  I := ALeft;
  J := ARight;
  Pivot := ARows[(ALeft + ARight) div 2];
  repeat
    while ComparePersonenlistenRows(ARows[I], Pivot) < 0 do Inc(I);
    while ComparePersonenlistenRows(ARows[J], Pivot) > 0 do Dec(J);
    if I <= J then
    begin
      Temp := ARows[I];
      ARows[I] := ARows[J];
      ARows[J] := Temp;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if ALeft < J then SortPersonenlistenRows(ARows, ALeft, J);
  if I < ARight then SortPersonenlistenRows(ARows, I, ARight);
end;

function CountTableRows(AConnection: TSQLConnection;
  ATransaction: TSQLTransaction; const ATableName: string): Integer;
var
  Query: TSQLQuery;
begin
  Result := 0;
  if Trim(ATableName) = '' then Exit;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := ATransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + ATableName;
    Query.Open;
    while not Query.EOF do
    begin
      Inc(Result);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
end;

function LoadPersonenlistenRows(AConnection: TSQLConnection;
  ATransaction: TSQLTransaction;
  const ATableName: string): TPersonenlistenPersonRows;
var
  Query: TSQLQuery;
  Row: TPersonenlistenPersonRow;
  Count: Integer;
begin
  Result := nil;
  Count := 0;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := ATransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + ATableName;
    Query.Open;
    while not Query.EOF do
    begin
      Row := Default(TPersonenlistenPersonRow);
      Row.Nummer := PlausFieldInt(Query, 'Nummer');
      Row.Vater := PlausFieldInt(Query, 'Vater');
      Row.Mutter := PlausFieldInt(Query, 'Mutter');
      Row.Name := PlausFieldText(Query, 'Name');
      Row.Vornamen := PlausFieldText(Query, 'Vornamen');
      Row.Geschlecht := PlausFieldText(Query, 'Geschlecht');
      Row.Beruf := PlausFieldText(Query, 'Beruf');
      Row.Gebtag := PlausFieldText(Query, 'Gebtag');
      Row.Gebmonat := PlausFieldText(Query, 'Gebmonat');
      Row.Gebjahr := PlausFieldText(Query, 'Gebjahr');
      Row.Gebort := PlausFieldText(Query, 'Gebort');
      Row.Tauftag := PlausFieldText(Query, 'Tauftag');
      Row.Taufmonat := PlausFieldText(Query, 'Taufmonat');
      Row.Taufjahr := PlausFieldText(Query, 'Taufjahr');
      Row.Taufort := PlausFieldText(Query, 'Taufort');
      Row.Sttag := PlausFieldText(Query, 'Sttag');
      Row.Stmonat := PlausFieldText(Query, 'Stmonat');
      Row.Stjahr := PlausFieldText(Query, 'Stjahr');
      Row.Stort := PlausFieldText(Query, 'Stort');
      Row.Begtag := PlausFieldText(Query, 'Begtag');
      Row.Begmonat := PlausFieldText(Query, 'Begmonat');
      Row.Begjahr := PlausFieldText(Query, 'Begjahr');
      Row.Begort := PlausFieldText(Query, 'Begort');
      Row.Lebensort := PlausFieldText(Query, 'Lebensort');
      Row.IDNR := PlausFieldText(Query, 'IDNR');
      Row.Kistat := PlausFieldText(Query, 'Kistat');
      Row.Indj := PlausFieldText(Query, 'Indj');
      Row.Indm := PlausFieldText(Query, 'Indm');
      Row.Indt := PlausFieldText(Query, 'Indt');
      if Count = Length(Result) then
      begin
        if Count = 0 then SetLength(Result, 16)
        else SetLength(Result, Count * 2);
      end;
      Result[Count] := Row;
      Inc(Count);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
  SetLength(Result, Count);
  if Count > 1 then
    SortPersonenlistenRows(Result, 0, Count - 1);
end;

constructor TPersonenlistenDuplikatDaten.Create(ADaten: TDataModule2;
  const APerson: TPersonenlistenPersonRow;
  AOptionen: TPersonenlistenOptionen;
  AFormatieren: TPersonenlistenOptionenFormatieren);
begin
  inherited Create;
  FDaten := ADaten;
  FPerson := APerson;
  FOptionen := AOptionen;
  FFormatieren := AFormatieren;
  FAktiveZeile := '';
  FZeileAktiv := False;
end;

function TPersonenlistenDuplikatDaten.Name: string;
begin
  Result := FPerson.Name;
end;

function TPersonenlistenDuplikatDaten.Vornamen: string;
begin
  Result := FPerson.Vornamen;
end;

function TPersonenlistenDuplikatDaten.Nummer: Integer;
begin
  Result := FPerson.Nummer;
end;

function TPersonenlistenDuplikatDaten.OptionenText: string;
var
  Werte: TPersonenlistenOptionswerte;
begin
  Werte := Default(TPersonenlistenOptionswerte);
  if ploGeburtsjahr in FOptionen then
    Werte[ploGeburtsjahr] := FPerson.Gebjahr;
  if ploGeburtsort in FOptionen then
    Werte[ploGeburtsort] := FPerson.Gebort;
  if ploTaufjahr in FOptionen then
    Werte[ploTaufjahr] := FPerson.Taufjahr;
  if ploTaufort in FOptionen then
    Werte[ploTaufort] := FPerson.Taufort;
  if ploSterbejahr in FOptionen then
    Werte[ploSterbejahr] := FPerson.Stjahr;
  if ploSterbeort in FOptionen then
    Werte[ploSterbeort] := FPerson.Stort;
  if ploBestattungsjahr in FOptionen then
    Werte[ploBestattungsjahr] := FPerson.Begjahr;
  if ploBestattungsort in FOptionen then
    Werte[ploBestattungsort] := FPerson.Begort;
  if ploBeruf in FOptionen then
    Werte[ploBeruf] := FPerson.Beruf;
  if ploIDNR in FOptionen then
    Werte[ploIDNR] := FPerson.IDNR;
  Result := FFormatieren(Werte, FOptionen);
end;

procedure TPersonenlistenDuplikatDaten.BeginneZeile;
begin
  FAktiveZeile := '';
  FZeileAktiv := True;
end;

procedure TPersonenlistenDuplikatDaten.SetzeZeilentext(const AText: string);
begin
  FAktiveZeile := AText;
end;

procedure TPersonenlistenDuplikatDaten.SpeichereZeile;
begin
  if not FZeileAktiv then Exit;
  if FDaten.FBerichtsZeilen = nil then
    FDaten.FBerichtsZeilen := TStringList.Create;
  FDaten.FBerichtsZeilen.Add(FAktiveZeile);
  FZeileAktiv := False;
end;

function TDataModule2.LeseEinzelpersonenWert(AWert: TEinzelpersonenWert): string;
begin
  case AWert of
    epName: Result := FPersonenlistenAktuell.Name;
    epVornamen: Result := FPersonenlistenAktuell.Vornamen;
    epBeruf: Result := FPersonenlistenAktuell.Beruf;
    epGeburtsjahr: Result := FPersonenlistenAktuell.Gebjahr;
    epGeburtsort: Result := FPersonenlistenAktuell.Gebort;
    epGeburtstag: Result := FPersonenlistenAktuell.Gebtag;
    epGeburtsmonat: Result := FPersonenlistenAktuell.Gebmonat;
    epTaufjahr: Result := FPersonenlistenAktuell.Taufjahr;
    epTaufort: Result := FPersonenlistenAktuell.Taufort;
    epTauftag: Result := FPersonenlistenAktuell.Tauftag;
    epTaufmonat: Result := FPersonenlistenAktuell.Taufmonat;
    epSterbejahr: Result := FPersonenlistenAktuell.Stjahr;
    epSterbeort: Result := FPersonenlistenAktuell.Stort;
    epSterbetag: Result := FPersonenlistenAktuell.Sttag;
    epSterbemonat: Result := FPersonenlistenAktuell.Stmonat;
    epBestattungsjahr: Result := FPersonenlistenAktuell.Begjahr;
    epBestattungsort: Result := FPersonenlistenAktuell.Begort;
    epBestattungstag: Result := FPersonenlistenAktuell.Begtag;
    epBestattungsmonat: Result := FPersonenlistenAktuell.Begmonat;
  else
    Result := '';
  end;
end;

function TDataModule2.PersonenlistenAnzahl: Integer;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  Result := CountTableRows(FParadoxConnection, FParadoxTransaction,
    Table17.TableName);
end;

function TDataModule2.BereitePersonenlistenScanVor: Integer;
var
  AktuelleNummer: LongInt;
  AktuellerName: string;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if FBerichtsZeilen = nil then FBerichtsZeilen := TStringList.Create;
  FBerichtsZeilen.Clear;
  Result := 0;
  if SelectionAktuelleNummer(FConfiguredSelectionSource, AktuelleNummer,
    AktuellerName) then
    Result := AktuelleNummer;
end;

procedure TDataModule2.SchliessePersonenlistenScan(APersonenNummer: Integer);
begin
  if (APersonenNummer > 0) and
     IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    try
      SelectConfiguredPersonNumber(FConfiguredSelectionSource, APersonenNummer);
    except
    end;
end;

procedure TDataModule2.ScannePersonenliste(
  APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
  AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
  const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
  out ARasterZeilen: TPersonenlistenRaster);
var
  Persons: TPersonenlistenPersonRows;
  DuplikatObjekt: TPersonenlistenDuplikatDaten;
  DuplikatDaten: IPersonenlistenDuplikatDaten;
  Row: TPersonenlistenPersonRow;
  MarriageCount, LaufNummer, I, J: Integer;
  Gender: string;
  HasChild: Boolean;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  if (APersonenlistenArt = plaMehrfachEintraege) and
     not Assigned(AOptionenFormatieren) then
    raise Exception.Create(DMPersonenlistenFormatierungFehlt);
  if (APersonenlistenArt = plaMehrfachEintraege) and (ADuplikate = nil) then
    raise Exception.Create(DMMehrfacheintraegeVerarbeitungFehlt);
  if (APersonenlistenArt = plaEinzelpersonen) and
     not Assigned(AEinzelpersonFormatieren) then
    raise Exception.Create(DMEinzelpersonenFormatierungFehlt);
  ARasterZeilen := nil;
  if FBerichtsZeilen = nil then FBerichtsZeilen := TStringList.Create;
  FBerichtsZeilen.Clear;
  Persons := LoadPersonenlistenRows(FParadoxConnection, FParadoxTransaction,
    Table17.TableName);
  DuplikatObjekt := nil;
  DuplikatDaten := nil;
  if APersonenlistenArt = plaMehrfachEintraege then
  begin
    ADuplikate.Zuruecksetzen;
    DuplikatObjekt := TPersonenlistenDuplikatDaten.Create(Self,
      Default(TPersonenlistenPersonRow), AOptionen, AOptionenFormatieren);
    DuplikatDaten := DuplikatObjekt;
  end;
  LaufNummer := 1;
  if APersonenlistenArt = plaEinzelpersonen then
  begin
    MarriageCount := 0;
    if (Table5 <> nil) and (Table5.TableName <> '') then
      MarriageCount := CountTableRows(FParadoxConnection, FParadoxTransaction,
        Table5.TableName);
    for I := 0 to High(Persons) do
    begin
      if Assigned(AFortschritt) then AFortschritt.Fortschritt(LaufNummer);
      Inc(LaufNummer);
      try
        Row := Persons[I];
        Gender := UpperCase(Row.Geschlecht);
        if (Gender <> 'M') and (Gender <> 'W') then Continue;
        HasChild := False;
        if Gender = 'M' then
        begin
          for J := 0 to High(Persons) do
            if (J <> I) and (Persons[J].Vater = Row.Nummer) then
            begin
              HasChild := True;
              Break;
            end;
        end
        else
        begin
          for J := 0 to High(Persons) do
            if (J <> I) and (Persons[J].Mutter = Row.Nummer) then
            begin
              HasChild := True;
              Break;
            end;
        end;
        if (Row.Vater > 0) or (Row.Mutter > 0) or HasChild or
           (MarriageCount <> 0) then Continue;
        if Trim(Row.Kistat) <> '' then Continue;
        FPersonenlistenAktuell := Row;
        SetLength(ARasterZeilen, Length(ARasterZeilen) + 1);
        ARasterZeilen[High(ARasterZeilen)].Name :=
          AEinzelpersonFormatieren(@LeseEinzelpersonenWert);
        ARasterZeilen[High(ARasterZeilen)].Nummer := Row.Nummer;
      except
      end;
    end;
  end
  else
  begin
    for I := 0 to High(Persons) do
    begin
      if Assigned(AFortschritt) then AFortschritt.Fortschritt(LaufNummer);
      Inc(LaufNummer);
      try
        DuplikatObjekt.FPerson := Persons[I];
        ADuplikate.Verarbeite(DuplikatDaten);
      except
      end;
    end;
  end;
end;

function TDataModule2.BerichtZeilenAnzahl: Integer;
begin
  if FBerichtsZeilen = nil then Result := 0
  else Result := FBerichtsZeilen.Count;
end;

procedure TDataModule2.LeseBerichtZeilen(AValues: TStrings);
begin
  if AValues = nil then raise EArgumentNilException.Create('AValues');
  AValues.Clear;
  if FBerichtsZeilen <> nil then AValues.Assign(FBerichtsZeilen);
end;

function TDataModule2.OrtslistenPersonenAnzahl: Integer;
var
  DataSet: TDataSet;
  Bookmark: TBookmark;
begin
  Result := 0;
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataSet := ActiveConfiguredBrowseDataSet;
  if (DataSet = nil) or not DataSet.Active or DataSet.IsEmpty then Exit;
  DataSet.DisableControls;
  Bookmark := DataSet.GetBookmark;
  try
    try
      DataSet.First;
      while not DataSet.EOF do
      begin
        Inc(Result);
        DataSet.Next;
      end;
    finally
      if (Bookmark <> nil) and DataSet.BookmarkValid(Bookmark) then
        DataSet.GotoBookmark(Bookmark);
      if Bookmark <> nil then DataSet.FreeBookmark(Bookmark);
    end;
  finally
    DataSet.EnableControls;
  end;
end;

function TDataModule2.SammleOrtsliste(const ANameOderOrt: string;
  AAllePersonen, AOrtsliste: Boolean): TStringList;
type
  TOrtslisteEhe = record
    Nummer, Epnum: Integer;
    Hort, Saort, Schort: string;
  end;
var
  Liste, PlaceList: TStringList;
  Persons: TPersonenlistenPersonRows;
  Ehen: array of TOrtslisteEhe;
  Query: TSQLQuery;
  I, J, EheCount: Integer;
  Treffer: Boolean;
begin
  Liste := TStringList.Create;
  try
    Liste.Sorted := True;
    Liste.Duplicates := dupIgnore;
    if (Table17 = nil) or (Table17.TableName = '') then
      raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
    Persons := LoadPersonenlistenRows(FParadoxConnection, FParadoxTransaction,
      Table17.TableName);
    Ehen := nil;
    EheCount := 0;
    if (Table5 <> nil) and (Table5.TableName <> '') then
    begin
      Query := TSQLQuery.Create(Self);
      try
        Query.SQLConnection := FParadoxConnection;
        Query.SQLTransaction := FParadoxTransaction;
        Query.ReadOnly := True;
        Query.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
        Query.Open;
        while not Query.EOF do
        begin
          if EheCount = Length(Ehen) then
            SetLength(Ehen, EheCount * 2 + 16);
          Ehen[EheCount] := Default(TOrtslisteEhe);
          Ehen[EheCount].Nummer := PlausFieldInt(Query, 'Nummer');
          Ehen[EheCount].Epnum := PlausFieldInt(Query, 'Epnum');
          Ehen[EheCount].Hort := PlausFieldText(Query, 'Hort');
          Ehen[EheCount].Saort := PlausFieldText(Query, 'Saort');
          Ehen[EheCount].Schort := PlausFieldText(Query, 'Schort');
          Inc(EheCount);
          Query.Next;
        end;
        Query.Close;
      finally
        Query.Free;
      end;
    end;

    if AOrtsliste and AAllePersonen then
    begin
      PlaceList := TStringList.Create;
      try
        ReadConfiguredPlaces(PlaceList);
        for I := 0 to PlaceList.Count - 1 do
          Liste.Add(PlaceList[I]);
      finally
        PlaceList.Free;
      end;
    end
    else if AOrtsliste then
    begin
      for I := 0 to High(Persons) do
        if Persons[I].Name = ANameOderOrt then
        begin
          Liste.Add(Persons[I].Gebort);
          Liste.Add(Persons[I].Taufort);
          Liste.Add(Persons[I].Stort);
          Liste.Add(Persons[I].Begort);
          for J := 0 to EheCount - 1 do
            if Ehen[J].Nummer = Persons[I].Nummer then
            begin
              Liste.Add(Ehen[J].Hort);
              Liste.Add(Ehen[J].Saort);
              Liste.Add(Ehen[J].Schort);
            end;
        end;
    end
    else
    begin
      for I := 0 to High(Persons) do
      begin
        if AAllePersonen then
        begin
          if Trim(Persons[I].Name) <> '' then
            Liste.Add(Persons[I].Name);
        end
        else
        begin
          Treffer := (Persons[I].Gebort = ANameOderOrt) or
            (Persons[I].Taufort = ANameOderOrt) or
            (Persons[I].Stort = ANameOderOrt) or
            (Persons[I].Begort = ANameOderOrt) or
            ((Trim(ANameOderOrt) <> '') and
             (Pos(ANameOderOrt, Persons[I].Lebensort) > 0));
          for J := 0 to EheCount - 1 do
            if (Ehen[J].Nummer = Persons[I].Nummer) and
               ((Ehen[J].Hort = ANameOderOrt) or
                (Ehen[J].Saort = ANameOderOrt) or
                (Ehen[J].Schort = ANameOderOrt)) then
              Treffer := True;
          if Treffer then
            Liste.Add(Persons[I].Name);
        end;
      end;
    end;
    if (Liste.Count > 0) and (Trim(Liste.Strings[0]) = '') then
      Liste.Delete(0);
    Result := Liste;
  except
    Liste.Free;
    raise;
  end;
end;

procedure TDataModule2.SchreibeOrtsliste(AOrte: TStrings);
begin
  if FBerichtsZeilen = nil then FBerichtsZeilen := TStringList.Create;
  FBerichtsZeilen.Clear;
  if AOrte <> nil then FBerichtsZeilen.Assign(AOrte);
end;

type
  TExcelPersonSnapshot = record
    Nummer: Integer;
    Werte: array[TExcelPersonenfeld] of string;
  end;
  TExcelMarriageSnapshot = record
    Numr, Nummer, Epnum: Integer;
    Werte: array[TExcelEhefeld] of string;
  end;

const
  ExcelPersonFieldNames: array[TExcelPersonenfeld] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Rufname',
    'Geschlecht', 'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr',
    'Gebort', 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat',
    'Lebensort', 'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelle', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Alter');
  ExcelMarriageFieldNames: array[TExcelEhefeld] of string = (
    'Verbind', '', '', '', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz',
    'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Schtag',
    'Schmonat', 'Schjahr', 'Schort');

type
  TConfiguredExcelSnapshot = class
  private
    FPersons: array of TExcelPersonSnapshot;
    FAllPersons: array of TExcelPersonSnapshot;
    FMarriages: array of TExcelMarriageSnapshot;
    FPersonIndex, FMarriageIndex: Integer;
    function CurrentPersonIndex: Integer;
    function CurrentMarriageIndex: Integer;
    function FindPersonIndex(ANumber: Integer): Integer;
  public
    procedure AddPerson(const APerson: TExcelPersonSnapshot;
      AVisible: Boolean);
    procedure AddMarriage(const AMarriage: TExcelMarriageSnapshot);
    procedure SortMarriages;
    procedure Reset;
    function Datenzugriff: TExcelDatenzugriff;
    function PersonAmEnde: Boolean;
    function PersonHatNummer: Boolean;
    procedure NaechstePerson;
    function LesePersonenfeld(AFeld: TExcelPersonenfeld): string;
    function ErsteEhe: Boolean;
    function EheHatNummer: Boolean;
    function NaechsteEhe: Boolean;
    function LeseEhefeld(AFeld: TExcelEhefeld): string;
    function PartnerVorhanden: Boolean;
  end;

function TConfiguredExcelSnapshot.CurrentPersonIndex: Integer;
begin
  if (FPersonIndex >= 0) and (FPersonIndex < Length(FPersons)) then
    Result := FPersonIndex
  else
    Result := -1;
end;

function TConfiguredExcelSnapshot.CurrentMarriageIndex: Integer;
begin
  if (FMarriageIndex >= 0) and (FMarriageIndex < Length(FMarriages)) then
    Result := FMarriageIndex
  else
    Result := -1;
end;

function TConfiguredExcelSnapshot.FindPersonIndex(ANumber: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FAllPersons) do
    if FAllPersons[I].Nummer = ANumber then
      Exit(I);
  Result := -1;
end;

procedure TConfiguredExcelSnapshot.AddPerson(
  const APerson: TExcelPersonSnapshot; AVisible: Boolean);
var
  I: Integer;
begin
  I := Length(FAllPersons);
  SetLength(FAllPersons, I + 1);
  FAllPersons[I] := APerson;
  if AVisible then
  begin
    I := Length(FPersons);
    SetLength(FPersons, I + 1);
    FPersons[I] := APerson;
  end;
end;

procedure TConfiguredExcelSnapshot.AddMarriage(
  const AMarriage: TExcelMarriageSnapshot);
var
  I: Integer;
begin
  I := Length(FMarriages);
  SetLength(FMarriages, I + 1);
  FMarriages[I] := AMarriage;
end;

procedure TConfiguredExcelSnapshot.SortMarriages;
var
  I, J: Integer;
  Temp: TExcelMarriageSnapshot;
begin
  for I := 1 to High(FMarriages) do
  begin
    Temp := FMarriages[I];
    J := I - 1;
    while (J >= 0) and
      ((FMarriages[J].Nummer > Temp.Nummer) or
       ((FMarriages[J].Nummer = Temp.Nummer) and
        (FMarriages[J].Numr > Temp.Numr))) do
    begin
      FMarriages[J + 1] := FMarriages[J];
      Dec(J);
    end;
    FMarriages[J + 1] := Temp;
  end;
end;

procedure TConfiguredExcelSnapshot.Reset;
begin
  FPersonIndex := 0;
  FMarriageIndex := -1;
end;

function TConfiguredExcelSnapshot.Datenzugriff: TExcelDatenzugriff;
begin
  Result.PersonAmEnde := @PersonAmEnde;
  Result.PersonHatNummer := @PersonHatNummer;
  Result.NaechstePerson := @NaechstePerson;
  Result.PersonenfeldLesen := @LesePersonenfeld;
  Result.ErsteEhe := @ErsteEhe;
  Result.EheHatNummer := @EheHatNummer;
  Result.NaechsteEhe := @NaechsteEhe;
  Result.EhefeldLesen := @LeseEhefeld;
  Result.PartnerVorhanden := @PartnerVorhanden;
end;

function TConfiguredExcelSnapshot.PersonAmEnde: Boolean;
begin
  Result := FPersonIndex >= Length(FPersons);
end;

function TConfiguredExcelSnapshot.PersonHatNummer: Boolean;
var
  Index: Integer;
begin
  Index := CurrentPersonIndex;
  Result := (Index >= 0) and (FPersons[Index].Nummer > 0);
end;

procedure TConfiguredExcelSnapshot.NaechstePerson;
begin
  Inc(FPersonIndex);
  FMarriageIndex := -1;
end;

function TConfiguredExcelSnapshot.LesePersonenfeld(
  AFeld: TExcelPersonenfeld): string;
var
  Index: Integer;
begin
  Index := CurrentPersonIndex;
  if Index < 0 then Exit('');
  Result := FPersons[Index].Werte[AFeld];
end;

function TConfiguredExcelSnapshot.ErsteEhe: Boolean;
var
  I, Index: Integer;
begin
  FMarriageIndex := -1;
  Index := CurrentPersonIndex;
  if Index < 0 then Exit(False);
  for I := 0 to High(FMarriages) do
    if FMarriages[I].Nummer = FPersons[Index].Nummer then
    begin
      FMarriageIndex := I;
      Exit(True);
    end;
  Result := False;
end;

function TConfiguredExcelSnapshot.EheHatNummer: Boolean;
var
  Index: Integer;
begin
  Index := CurrentMarriageIndex;
  Result := (Index >= 0) and (FMarriages[Index].Nummer > 0);
end;

function TConfiguredExcelSnapshot.NaechsteEhe: Boolean;
var
  I, PersonIdx: Integer;
begin
  Result := False;
  if FMarriageIndex < 0 then Exit;
  PersonIdx := CurrentPersonIndex;
  if PersonIdx < 0 then Exit;
  I := FMarriageIndex + 1;
  if (I < Length(FMarriages)) and
     (FMarriages[I].Nummer = FPersons[PersonIdx].Nummer) then
  begin
    FMarriageIndex := I;
    Result := True;
  end;
end;

function TConfiguredExcelSnapshot.LeseEhefeld(
  AFeld: TExcelEhefeld): string;
var
  Index, PartnerIndex: Integer;
begin
  Index := CurrentMarriageIndex;
  if Index < 0 then Exit('');
  case AFeld of
    exePartnerName:
      begin
        PartnerIndex := FindPersonIndex(FMarriages[Index].Epnum);
        if PartnerIndex >= 0 then
          Result := FAllPersons[PartnerIndex].Werte[expName]
        else
          Result := '';
      end;
    exePartnerVornamen:
      begin
        PartnerIndex := FindPersonIndex(FMarriages[Index].Epnum);
        if PartnerIndex >= 0 then
          Result := FAllPersons[PartnerIndex].Werte[expVornamen]
        else
          Result := '';
      end;
    exePartnerNummer:
      Result := IntToStr(FMarriages[Index].Epnum);
  else
    Result := FMarriages[Index].Werte[AFeld];
  end;
end;

function TConfiguredExcelSnapshot.PartnerVorhanden: Boolean;
var
  Index: Integer;
begin
  Index := CurrentMarriageIndex;
  Result := (Index >= 0) and (FMarriages[Index].Epnum > 0);
end;

procedure FillExcelPersonSnapshot(ADataSet: TDataSet;
  out ARow: TExcelPersonSnapshot);
var
  Feld: TExcelPersonenfeld;
begin
  ARow := Default(TExcelPersonSnapshot);
  ARow.Nummer := PlausFieldInt(ADataSet, 'Nummer');
  for Feld := Low(TExcelPersonenfeld) to High(TExcelPersonenfeld) do
    case Feld of
      expNummer: ARow.Werte[Feld] := IntToStr(ARow.Nummer);
      expVater: ARow.Werte[Feld] :=
        IntToStr(PlausFieldInt(ADataSet, ExcelPersonFieldNames[Feld]));
      expMutter: ARow.Werte[Feld] :=
        IntToStr(PlausFieldInt(ADataSet, ExcelPersonFieldNames[Feld]));
    else
      ARow.Werte[Feld] := PlausFieldText(ADataSet,
        ExcelPersonFieldNames[Feld]);
    end;
end;

procedure FillExcelMarriageSnapshot(ADataSet: TDataSet;
  out ARow: TExcelMarriageSnapshot);
var
  Feld: TExcelEhefeld;
begin
  ARow := Default(TExcelMarriageSnapshot);
  ARow.Numr := PlausFieldInt(ADataSet, 'Numr');
  ARow.Nummer := PlausFieldInt(ADataSet, 'Nummer');
  ARow.Epnum := PlausFieldInt(ADataSet, 'Epnum');
  for Feld := Low(TExcelEhefeld) to High(TExcelEhefeld) do
    if ExcelMarriageFieldNames[Feld] <> '' then
      ARow.Werte[Feld] := PlausFieldText(ADataSet,
        ExcelMarriageFieldNames[Feld]);
end;

procedure TDataModule2.SchreibeExcelExport(const ADateiname: string;
  AFortschritt: TListenFortschritt);
var
  Snapshot: TConfiguredExcelSnapshot;
  Query: TSQLQuery;
  Data: TExcelDatenzugriff;
  Datei: TextFile;
  Bookmark: TBookmark;
  Row: TExcelPersonSnapshot;
  MarriageRow: TExcelMarriageSnapshot;
  PersonQuery: TDataSet;
  Directory: string;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if Trim(ADateiname) = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der Dateiname fehlt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');

  Snapshot := TConfiguredExcelSnapshot.Create;
  try
    PersonQuery := FConfiguredSelectionQuery;
    if (PersonQuery = nil) or not PersonQuery.Active then
      raise EDataModuleInterfaceUnavailable.Create(
        'Die Personenauswahl ist nicht verfügbar.');
    PersonQuery.DisableControls;
    try
      Bookmark := nil;
      if not PersonQuery.IsEmpty then Bookmark := PersonQuery.GetBookmark;
      try
        PersonQuery.First;
        while not PersonQuery.EOF do
        begin
          FillExcelPersonSnapshot(PersonQuery, Row);
          Snapshot.AddPerson(Row, ConfiguredPersonRowMatches(PersonQuery));
          PersonQuery.Next;
        end;
      finally
        if Bookmark <> nil then
        begin
          if PersonQuery.BookmarkValid(Bookmark) then
            PersonQuery.GotoBookmark(Bookmark);
          PersonQuery.FreeBookmark(Bookmark);
        end;
      end;
    finally
      PersonQuery.EnableControls;
    end;

    if (Table5 <> nil) and (Table5.TableName <> '') then
    begin
      Query := TSQLQuery.Create(Self);
      try
        Query.SQLConnection := FParadoxConnection;
        Query.SQLTransaction := FParadoxTransaction;
        Query.ReadOnly := True;
        Query.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
        Query.Open;
        while not Query.EOF do
        begin
          FillExcelMarriageSnapshot(Query, MarriageRow);
          Snapshot.AddMarriage(MarriageRow);
          Query.Next;
        end;
        Query.Close;
      finally
        Query.Free;
      end;
    end;

    Snapshot.SortMarriages;
    Snapshot.Reset;

    AssignFile(Datei, ADateiname);
    Rewrite(Datei);
    if IOResult <> 0 then
      raise EFOpenError.CreateFmt(
        'Die Excel-Exportdatei "%s" konnte nicht geschrieben werden.',
        [ADateiname]);
    try
      SchreibeExcelKopf(Datei);
      Data := Snapshot.Datenzugriff;
      SchreibeExcelPersonen(Datei, Data, AFortschritt);
    finally
      CloseFile(Datei);
    end;
  finally
    Snapshot.Free;
  end;
end;

function TDataModule2.SuchePersonFuerFilter(AArt: TPersonenFilterArt;
  const AWert: string): Boolean;
var
  CurrentNumber: LongInt;
  PersonName, FieldName: string;
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FieldName := ConfiguredFilterFieldName(AArt);
  if FieldName = '' then Exit(False);
  CurrentNumber := 0;
  SelectionAktuelleNummer(FConfiguredSelectionSource, CurrentNumber,
    PersonName);
  Result := SucheInAktiverPersonenliste(FieldName, AWert);
  if CurrentNumber > 0 then
    PositionierePerson(CurrentNumber);
end;

procedure TDataModule2.SetzePersonenfilter(AArt: TPersonenFilterArt;
  const AWert: string);
var
  CurrentNumber: LongInt;
  PersonName: string;
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  CurrentNumber := 0;
  SelectionAktuelleNummer(FConfiguredSelectionSource, CurrentNumber,
    PersonName);
  FConfiguredPersonFilterArt := AArt;
  if AArt = pfaKein then
    FConfiguredPersonFilterWert := ''
  else
    FConfiguredPersonFilterWert := AWert;
  ApplyConfiguredPersonFilter(CurrentNumber);
  if Assigned(FConfiguredListSource) then ReloadConfiguredPersonList;
end;

procedure TDataModule2.FilterAus;
begin
  SetzePersonenfilter(pfaKein, '');
end;

procedure TDataModule2.SetzeDatenschutzfilter(AJahr: Integer);
begin
  if AJahr <= 0 then
  begin
    SetzePersonenfilter(pfaKein, '');
    Exit;
  end;
  SetzePersonenfilter(pfaDatenschutz, IntToStr(AJahr));
end;

function TDataModule2.AktivePersonenfilterArt: TPersonenFilterArt;
begin
  Result := FConfiguredPersonFilterArt;
end;

function TDataModule2.AktivePersonenfilterWert: string;
begin
  Result := FConfiguredPersonFilterWert;
end;

function TDataModule2.SucheHausnamen(const AName: string): Boolean;
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := SucheInAktiverPersonenliste('Hausname', AName);
end;

procedure TDataModule2.PositionierePerson(ANummer: Integer);
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then Exit;
  if ANummer > 0 then
    SelectConfiguredPersonNumber(FConfiguredSelectionSource, ANummer);
end;

procedure TDataModule2.SetzeHausnamenfilter(const AName: string);
begin
  SetzePersonenfilter(pfaHausname, AName);
end;

function TDataModule2.BereiteNichtverknuepfteBeziehungenVor: Integer;
var
  Number: LongInt;
  PersonName: string;
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Number := 0;
  SelectionAktuelleNummer(FConfiguredSelectionSource, Number, PersonName);
  if FBerichtsZeilen = nil then FBerichtsZeilen := TStringList.Create;
  FBerichtsZeilen.Clear;
  Result := Integer(Number);
end;

procedure TDataModule2.PositionierePersonenFuerBeziehungssuche;
var
  DataSet: TDataSet;
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then Exit;
  DataSet := ActiveConfiguredBrowseDataSet;
  if (DataSet <> nil) and DataSet.Active and not DataSet.IsEmpty then
    DataSet.First;
end;

procedure TDataModule2.SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
  APerson: TBeziehungsPersonEmpfaenger);
type
  TBeziehungsSuchPerson = record
    Nummer, Vater, Mutter: Int64;
    Name, Vornamen: string;
  end;
var
  DataSet: TDataSet;
  Query: TSQLQuery;
  Persons: array of TBeziehungsSuchPerson;
  MarriageOwners, MarriagePartners: array of Int64;
  NumberField, FatherField, MotherField, NameField, GivenField: TField;
  OwnerField, PartnerField: TField;
  I, J, PersonCount, MarriageCount, FatherIndex, MotherIndex: Integer;
  Verknuepft: Boolean;
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  DataSet := ActiveConfiguredBrowseDataSet;
  if (DataSet = nil) or not DataSet.Active then Exit;
  Persons := nil;
  PersonCount := 0;
  NumberField := DataSet.FindField('Nummer');
  FatherField := DataSet.FindField('Vater');
  MotherField := DataSet.FindField('Mutter');
  NameField := DataSet.FindField('Name');
  GivenField := DataSet.FindField('Vornamen');
  if NumberField = nil then Exit;
  DataSet.DisableControls;
  try
    DataSet.First;
    while not DataSet.EOF do
    begin
      if not NumberField.IsNull then
      begin
        if PersonCount = Length(Persons) then
          SetLength(Persons, PersonCount * 2 + 16);
        Persons[PersonCount] := Default(TBeziehungsSuchPerson);
        Persons[PersonCount].Nummer := NumberField.AsLargeInt;
        if (FatherField <> nil) and not FatherField.IsNull then
          Persons[PersonCount].Vater := FatherField.AsLargeInt;
        if (MotherField <> nil) and not MotherField.IsNull then
          Persons[PersonCount].Mutter := MotherField.AsLargeInt;
        if (NameField <> nil) and not NameField.IsNull then
          Persons[PersonCount].Name := NameField.AsString;
        if (GivenField <> nil) and not GivenField.IsNull then
          Persons[PersonCount].Vornamen := GivenField.AsString;
        Inc(PersonCount);
      end;
      DataSet.Next;
    end;
  finally
    DataSet.EnableControls;
  end;
  SetLength(Persons, PersonCount);

  MarriageOwners := nil;
  MarriagePartners := nil;
  MarriageCount := 0;
  if (Table5 <> nil) and (Trim(Table5.TableName) <> '') then
  begin
    Query := TSQLQuery.Create(Self);
    try
      Query.SQLConnection := FParadoxConnection;
      Query.SQLTransaction := FParadoxTransaction;
      Query.ReadOnly := True;
      Query.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
      Query.Open;
      OwnerField := Query.FindField('Nummer');
      PartnerField := Query.FindField('Epnum');
      if (OwnerField <> nil) and (PartnerField <> nil) then
        while not Query.EOF do
        begin
          if not OwnerField.IsNull and not PartnerField.IsNull then
          begin
            if MarriageCount = Length(MarriageOwners) then
            begin
              SetLength(MarriageOwners, MarriageCount * 2 + 16);
              SetLength(MarriagePartners, MarriageCount * 2 + 16);
            end;
            MarriageOwners[MarriageCount] := OwnerField.AsLargeInt;
            MarriagePartners[MarriageCount] := PartnerField.AsLargeInt;
            Inc(MarriageCount);
          end;
          Query.Next;
        end;
      Query.Close;
    finally
      Query.Free;
    end;
  end;

  for I := 0 to PersonCount - 1 do
  begin
    if (Persons[I].Vater > 0) and (Persons[I].Mutter > 0) then
    begin
      Verknuepft := False;
      for J := 0 to MarriageCount - 1 do
        if (MarriageOwners[J] = Persons[I].Vater) and
           (MarriagePartners[J] = Persons[I].Mutter) then
        begin
          Verknuepft := True;
          Break;
        end;
      if not Verknuepft then
      begin
        if (Persons[I].Nummer > 0) and
           (Persons[I].Nummer <= High(Integer)) then
          ANummer := Integer(Persons[I].Nummer);
        FatherIndex := -1;
        MotherIndex := -1;
        for J := 0 to PersonCount - 1 do
        begin
          if Persons[J].Nummer = Persons[I].Vater then FatherIndex := J;
          if Persons[J].Nummer = Persons[I].Mutter then MotherIndex := J;
        end;
        if Assigned(APerson) then
        begin
          if FatherIndex >= 0 then
            APerson(Integer(Persons[FatherIndex].Nummer),
              Persons[FatherIndex].Name, Persons[FatherIndex].Vornamen);
          if MotherIndex >= 0 then
            APerson(Integer(Persons[MotherIndex].Nummer),
              Persons[MotherIndex].Name, Persons[MotherIndex].Vornamen);
        end;
      end;
    end;
  end;
end;

procedure TDataModule2.StellePersonNachBeziehungssucheWieder(ANummer: Integer);
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then Exit;
  if ANummer > 0 then
    SelectConfiguredPersonNumber(FConfiguredSelectionSource, ANummer);
end;

function TDataModule2.AktuellePersonNummer: LongInt;
var
  Number: LongInt;
  PersonName: string;
begin
  Result := 0;
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if SelectionAktuelleNummer(FConfiguredSelectionSource, Number, PersonName) then
    Result := Number;
end;

procedure TDataModule2.BereitePartnersucheVor;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
end;

procedure TDataModule2.DurchlaufePartnersuche(const AName, AVorname: string;
  AEmpfaenger: TPartnersucheEmpfaenger;
  AMannPruefen: TPartnersucheMannPruefen;
  AVornamePruefen: TPartnersucheVornamePruefen);
type
  TPartnersuchePerson = record
    Nummer: Integer;
    Name, Vornamen, Familienname, Beruf, Lebensort, Gebort, Stort,
      Geschlecht, Gebjahr, Taufjahr, Stjahr, Begjahr: string;
  end;
  TPartnersuchePersonen = array of TPartnersuchePerson;
  TPartnersucheEhe = record
    Nummer, Epnum: Integer;
    Sajahr, Verbind, Hjahr: string;
  end;
  TPartnersucheEhen = array of TPartnersucheEhe;
var
  PersonQuery, MarriageQuery: TSQLQuery;
  Persons: TPartnersuchePersonen;
  Marriages: TPartnersucheEhen;
  Person: TPartnersuchePerson;
  Marriage: TPartnersucheEhe;
  Daten: TPartnersucheDaten;
  I, J, PartnerIndex: Integer;
  HasMarriage: Boolean;
  NamexTeile: TNamexTeile;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if not Assigned(AMannPruefen) or not Assigned(AVornamePruefen) then
    raise EArgumentNilException.Create('Die Suchregel fehlt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  Persons := nil;
  Marriages := nil;
  PersonQuery := TSQLQuery.Create(nil);
  MarriageQuery := TSQLQuery.Create(nil);
  try
    PersonQuery.SQLConnection := FParadoxConnection;
    PersonQuery.SQLTransaction := FParadoxTransaction;
    PersonQuery.ReadOnly := True;
    PersonQuery.SQL.Text := 'SELECT Nummer, Name, Vornamen, Namex, Beruf, ' +
      'Lebensort, Gebort, Stort, Geschlecht, Gebjahr, Taufjahr, Stjahr, Begjahr ' +
      'FROM ' + Table17.TableName;
    PersonQuery.Open;
    while not PersonQuery.EOF do
    begin
      Person := Default(TPartnersuchePerson);
      Person.Nummer := PlausFieldInt(PersonQuery, 'Nummer');
      Person.Name := PlausFieldText(PersonQuery, 'Name');
      Person.Vornamen := PlausFieldText(PersonQuery, 'Vornamen');
      ZerlegeNamex(PlausFieldText(PersonQuery, 'Namex'), NamexTeile);
      Person.Familienname := NamexTeile.Familienname;
      Person.Beruf := PlausFieldText(PersonQuery, 'Beruf');
      Person.Lebensort := PlausFieldText(PersonQuery, 'Lebensort');
      Person.Gebort := PlausFieldText(PersonQuery, 'Gebort');
      Person.Stort := PlausFieldText(PersonQuery, 'Stort');
      Person.Geschlecht := PlausFieldText(PersonQuery, 'Geschlecht');
      Person.Gebjahr := PlausFieldText(PersonQuery, 'Gebjahr');
      Person.Taufjahr := PlausFieldText(PersonQuery, 'Taufjahr');
      Person.Stjahr := PlausFieldText(PersonQuery, 'Stjahr');
      Person.Begjahr := PlausFieldText(PersonQuery, 'Begjahr');
      SetLength(Persons, Length(Persons) + 1);
      Persons[High(Persons)] := Person;
      PersonQuery.Next;
    end;
    PersonQuery.Close;

    if (Table5 <> nil) and (Table5.TableName <> '') then
    begin
      MarriageQuery.SQLConnection := FParadoxConnection;
      MarriageQuery.SQLTransaction := FParadoxTransaction;
      MarriageQuery.ReadOnly := True;
      MarriageQuery.SQL.Text := 'SELECT Nummer, Epnum, Sajahr, Verbind, ' +
        'Hjahr FROM ' + Table5.TableName;
      MarriageQuery.Open;
      while not MarriageQuery.EOF do
      begin
        Marriage := Default(TPartnersucheEhe);
        Marriage.Nummer := PlausFieldInt(MarriageQuery, 'Nummer');
        Marriage.Epnum := PlausFieldInt(MarriageQuery, 'Epnum');
        Marriage.Sajahr := PlausFieldText(MarriageQuery, 'Sajahr');
        Marriage.Verbind := PlausFieldText(MarriageQuery, 'Verbind');
        Marriage.Hjahr := PlausFieldText(MarriageQuery, 'Hjahr');
        SetLength(Marriages, Length(Marriages) + 1);
        Marriages[High(Marriages)] := Marriage;
        MarriageQuery.Next;
      end;
      MarriageQuery.Close;
    end;
  finally
    MarriageQuery.Free;
    PersonQuery.Free;
  end;

  for I := 0 to High(Persons) do
  begin
    if not AMannPruefen(AName, Persons[I].Name, Persons[I].Geschlecht) then
      Continue;
    HasMarriage := False;
    for J := 0 to High(Marriages) do
      if Marriages[J].Nummer = Persons[I].Nummer then
      begin
        HasMarriage := True;
        Break;
      end;
    if not HasMarriage then Continue;
    for J := 0 to High(Marriages) do
    begin
      if Marriages[J].Nummer <> Persons[I].Nummer then Continue;
      for PartnerIndex := 0 to High(Persons) do
        if Persons[PartnerIndex].Nummer = Marriages[J].Epnum then
        begin
          if AVornamePruefen(AVorname, Persons[PartnerIndex].Vornamen) then
          begin
            Daten := Default(TPartnersucheDaten);
            Daten.Nummer := Persons[PartnerIndex].Nummer;
            Daten.Name := Persons[PartnerIndex].Name;
            Daten.Vornamen := Persons[PartnerIndex].Vornamen;
            Daten.Familienname := Persons[PartnerIndex].Familienname;
            Daten.Beruf := Persons[PartnerIndex].Beruf;
            Daten.Lebensort := Persons[PartnerIndex].Lebensort;
            Daten.Gebort := Persons[PartnerIndex].Gebort;
            Daten.Stort := Persons[PartnerIndex].Stort;
            Daten.Gebjahr := Persons[PartnerIndex].Gebjahr;
            Daten.Taufjahr := Persons[PartnerIndex].Taufjahr;
            Daten.Stjahr := Persons[PartnerIndex].Stjahr;
            Daten.Begjahr := Persons[PartnerIndex].Begjahr;
            Daten.SaJahr := Marriages[J].Sajahr;
            Daten.Verbindung := Marriages[J].Verbind;
            Daten.HJahr := Marriages[J].Hjahr;
            if Assigned(AEmpfaenger) then AEmpfaenger(Daten);
          end;
          Break;
        end;
    end;
  end;
end;

procedure TDataModule2.SchliessePartnersucheAb(ANummer: Integer);
begin
  if not IsConfiguredPersonSelection(FConfiguredSelectionSource) then Exit;
  if ANummer > 0 then
    SelectConfiguredPersonNumber(FConfiguredSelectionSource, ANummer);
end;

function TDataModule2.LeseVerwandtschaftAnzeigePerson(ANummer: Integer;
  out APerson: TVerwandtschaftAnzeigePerson): Boolean;
var
  Query: TSQLQuery;
begin
  Result := False;
  APerson := Default(TVerwandtschaftAnzeigePerson);
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (ANummer <= 0) or (Table17 = nil) or (Table17.TableName = '') then Exit;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + Table17.TableName;
    Query.Open;
    while not Query.EOF do
    begin
      if PlausFieldInt(Query, 'Nummer') = ANummer then
      begin
        APerson.Nummer := ANummer;
        APerson.Name := PlausFieldText(Query, 'Name');
        APerson.Vornamen := PlausFieldText(Query, 'Vornamen');
        APerson.Geburtsjahr := PlausFieldText(Query, 'Gebjahr');
        APerson.Taufjahr := PlausFieldText(Query, 'Taufjahr');
        Result := True;
        Break;
      end;
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
end;

function TDataModule2.VerwandtschaftspersonenAnzahl: Integer;
var
  Query: TSQLQuery;
begin
  Result := 0;
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (Table17 = nil) or (Table17.TableName = '') then Exit;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT Nummer FROM ' + Table17.TableName;
    Query.Open;
    while not Query.EOF do
    begin
      Inc(Result);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
end;

function TDataModule2.SindBlutsverwandt(AErste, AZweite: Integer): Boolean;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := AHNVerwandtschaftsPruefDienst.SindBlutsverwandt(
    Self, AErste, AZweite);
end;

function TDataModule2.LadeVerwandtschaftsPersonen:
  TAHW52VerwandtschaftsPersonen;
var
  Query: TSQLQuery;
  Person: TAHW52VerwandtschaftsPerson;
  Count: Integer;
begin
  Result := nil;
  Count := 0;
  if not DataAccessGenerationAvailable then Exit;
  if (Table17 = nil) or (Table17.TableName = '') then Exit;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT Nummer, Vater, Mutter FROM ' + Table17.TableName;
    Query.Open;
    while not Query.EOF do
    begin
      Person := Default(TAHW52VerwandtschaftsPerson);
      Person.Nummer := PlausFieldInt(Query, 'Nummer');
      Person.Vater := PlausFieldInt(Query, 'Vater');
      Person.Mutter := PlausFieldInt(Query, 'Mutter');
      if Count = Length(Result) then
      begin
        if Count = 0 then SetLength(Result, 16)
        else SetLength(Result, Count * 2);
      end;
      Result[Count] := Person;
      Inc(Count);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
  SetLength(Result, Count);
end;

function TDataModule2.LadeVerwandtschaftsEhen: TAHW52VerwandtschaftsEhen;
var
  Query: TSQLQuery;
  Ehe: TAHW52VerwandtschaftsEhe;
  Count: Integer;
begin
  Result := nil;
  Count := 0;
  if not DataAccessGenerationAvailable then Exit;
  if (Table5 = nil) or (Table5.TableName = '') then Exit;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT Nummer, Epnum FROM ' + Table5.TableName;
    Query.Open;
    while not Query.EOF do
    begin
      Ehe := Default(TAHW52VerwandtschaftsEhe);
      Ehe.Nummer := PlausFieldInt(Query, 'Nummer');
      Ehe.Epnum := PlausFieldInt(Query, 'Epnum');
      if Count = Length(Result) then
      begin
        if Count = 0 then SetLength(Result, 16)
        else SetLength(Result, Count * 2);
      end;
      Result[Count] := Ehe;
      Inc(Count);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
  SetLength(Result, Count);
end;

procedure TDataModule2.SucheAuswahlNummer(ANummer: Integer);
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonList(FConfiguredListSource) then Exit;
  SelectConfiguredPersonNumber(FConfiguredListSource, ANummer);
end;

procedure TDataModule2.SucheAuswahlNamen(const AIndex, AName,
  AVorname: string);
begin
  if AIndex = '' then Exit;
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonList(FConfiguredListSource) then Exit;
  SelectConfiguredPersonName(FConfiguredListSource, AName, AVorname, False);
end;

function LadeGlobaleSuchePersonen(AConnection: TSQLConnection;
  ATransaction: TSQLTransaction;
  const ATableName: string): TGlobaleSuchePersonen;
var
  Query: TSQLQuery;
  Person: TGlobaleSuchePerson;
  Count: Integer;
begin
  Result := nil;
  Count := 0;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := ATransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + ATableName;
    Query.Open;
    while not Query.EOF do
    begin
      Person := Default(TGlobaleSuchePerson);
      Person.Nummer := PlausFieldInt(Query, 'Nummer');
      Person.Name := PlausFieldText(Query, 'Name');
      Person.Vornamen := PlausFieldText(Query, 'Vornamen');
      Person.Rufname := PlausFieldText(Query, 'Rufname');
      Person.Geschlecht := PlausFieldText(Query, 'Geschlecht');
      Person.Religion := PlausFieldText(Query, 'Religion');
      Person.Beruf := PlausFieldText(Query, 'Beruf');
      Person.Hausname := PlausFieldText(Query, 'Hausname');
      Person.IDNR := PlausFieldText(Query, 'IDNR');
      Person.Namex := PlausFieldText(Query, 'Namex');
      Person.Lebt := PlausFieldText(Query, 'Lebt');
      Person.Kommentar := PlausFieldText(Query, 'Kommentar');
      Person.Gebtag := PlausFieldText(Query, 'Gebtag');
      Person.Gebmonat := PlausFieldText(Query, 'Gebmonat');
      Person.Gebjahr := PlausFieldText(Query, 'Gebjahr');
      Person.Gebort := PlausFieldText(Query, 'Gebort');
      Person.Tauftag := PlausFieldText(Query, 'Tauftag');
      Person.Taufmonat := PlausFieldText(Query, 'Taufmonat');
      Person.Taufjahr := PlausFieldText(Query, 'Taufjahr');
      Person.Taufort := PlausFieldText(Query, 'Taufort');
      Person.Taufpat := PlausFieldText(Query, 'Taufpat');
      Person.Lebensort := PlausFieldText(Query, 'Lebensort');
      Person.Sttag := PlausFieldText(Query, 'Sttag');
      Person.Stmonat := PlausFieldText(Query, 'Stmonat');
      Person.Stjahr := PlausFieldText(Query, 'Stjahr');
      Person.Stort := PlausFieldText(Query, 'Stort');
      Person.Todesurs := PlausFieldText(Query, 'Todesurs');
      Person.Begtag := PlausFieldText(Query, 'Begtag');
      Person.Begmonat := PlausFieldText(Query, 'Begmonat');
      Person.Begjahr := PlausFieldText(Query, 'Begjahr');
      Person.Begort := PlausFieldText(Query, 'Begort');
      if Count = Length(Result) then
      begin
        if Count = 0 then SetLength(Result, 16)
        else SetLength(Result, Count * 2);
      end;
      Result[Count] := Person;
      Inc(Count);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
  SetLength(Result, Count);
end;

function LadeGlobaleSucheEhen(AConnection: TSQLConnection;
  ATransaction: TSQLTransaction;
  const ATableName: string): TGlobaleSucheEhen;
var
  Query: TSQLQuery;
  Ehe: TGlobaleSucheEhe;
  Count: Integer;
begin
  Result := nil;
  Count := 0;
  if Trim(ATableName) = '' then Exit;
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := ATransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + ATableName;
    Query.Open;
    while not Query.EOF do
    begin
      Ehe := Default(TGlobaleSucheEhe);
      Ehe.Nummer := PlausFieldInt(Query, 'Nummer');
      Ehe.Epnum := PlausFieldInt(Query, 'Epnum');
      Ehe.Htag := PlausFieldText(Query, 'Htag');
      Ehe.Hmonat := PlausFieldText(Query, 'Hmonat');
      Ehe.Hjahr := PlausFieldText(Query, 'Hjahr');
      Ehe.Hort := PlausFieldText(Query, 'Hort');
      Ehe.Trauz := PlausFieldText(Query, 'Trauz');
      Ehe.Satag := PlausFieldText(Query, 'Satag');
      Ehe.Samonat := PlausFieldText(Query, 'Samonat');
      Ehe.Sajahr := PlausFieldText(Query, 'Sajahr');
      Ehe.Saort := PlausFieldText(Query, 'Saort');
      Ehe.Satrauz := PlausFieldText(Query, 'Satrauz');
      Ehe.Verbind := PlausFieldText(Query, 'Verbind');
      Ehe.Schtag := PlausFieldText(Query, 'Schtag');
      Ehe.Schmonat := PlausFieldText(Query, 'Schmonat');
      Ehe.Schjahr := PlausFieldText(Query, 'Schjahr');
      Ehe.Schort := PlausFieldText(Query, 'Schort');
      if Count = Length(Result) then
      begin
        if Count = 0 then SetLength(Result, 16)
        else SetLength(Result, Count * 2);
      end;
      Result[Count] := Ehe;
      Inc(Count);
      Query.Next;
    end;
    Query.Close;
  finally
    Query.Free;
  end;
  SetLength(Result, Count);
end;

function VergleicheGlobaleSuchePersonen(const ALeft,
  ARight: TGlobaleSuchePerson): Integer;
begin
  Result := ConfiguredListTextCompare(ALeft.Name, ARight.Name);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Vornamen, ARight.Vornamen);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Gebjahr, ARight.Gebjahr);
  if Result <> 0 then Exit;
  Result := ConfiguredListTextCompare(ALeft.Taufjahr, ARight.Taufjahr);
  if Result <> 0 then Exit;
  if ALeft.Nummer < ARight.Nummer then Result := -1
  else if ALeft.Nummer > ARight.Nummer then Result := 1
  else Result := 0;
end;

procedure SortiereGlobaleSuchePersonen(var APersonen: TGlobaleSuchePersonen);
var
  I, J: Integer;
  Pivot, Temp: TGlobaleSuchePerson;
  procedure QuickSort(ALeft, ARight: Integer);
  begin
    if ALeft >= ARight then Exit;
    I := ALeft;
    J := ARight;
    Pivot := APersonen[(ALeft + ARight) div 2];
    repeat
      while VergleicheGlobaleSuchePersonen(APersonen[I], Pivot) < 0 do Inc(I);
      while VergleicheGlobaleSuchePersonen(APersonen[J], Pivot) > 0 do Dec(J);
      if I <= J then
      begin
        Temp := APersonen[I];
        APersonen[I] := APersonen[J];
        APersonen[J] := Temp;
        Inc(I);
        Dec(J);
      end;
    until I > J;
    if ALeft < J then QuickSort(ALeft, J);
    if I < ARight then QuickSort(I, ARight);
  end;
begin
  if Length(APersonen) > 1 then QuickSort(0, High(APersonen));
end;

procedure TDataModule2.AktualisiereGlobaleSucheDataset;
var
  I: Integer;
begin
  if FGlobaleSucheDataset = nil then
  begin
    FGlobaleSucheDataset := TAHW52BufDataset.Create(Self);
    with FGlobaleSucheDataset.FieldDefs do
    begin
      Add('nummer', ftInteger);
      Add('geschlecht', ftString, 1);
      Add('name', ftString, 512);
      Add('gebtag', ftString, 16);
      Add('gebmonat', ftString, 16);
      Add('gebjahr', ftString, 32);
      Add('gebort', ftString, 512);
      Add('sttag', ftString, 16);
      Add('stmonat', ftString, 16);
      Add('stjahr', ftString, 32);
      Add('stort', ftString, 512);
      Add('htag', ftString, 16);
      Add('hmonat', ftString, 16);
      Add('hjahr', ftString, 32);
      Add('hort', ftString, 512);
      Add('hname', ftString, 512);
    end;
    FGlobaleSucheDataset.CreateDataset;
    FGlobaleSucheDataset.Open;
  end;
  FGlobaleSucheDataset.DisableControls;
  try
    FGlobaleSucheDataset.ReadOnly := False;
    FGlobaleSucheDataset.First;
    while not FGlobaleSucheDataset.EOF do
      FGlobaleSucheDataset.Delete;
    for I := 0 to High(FGlobaleSucheErgebnisse) do
    begin
      FGlobaleSucheDataset.Append;
      FGlobaleSucheDataset.FieldByName('nummer').AsInteger :=
        FGlobaleSucheErgebnisse[I].Nummer;
      FGlobaleSucheDataset.FieldByName('geschlecht').AsString :=
        FGlobaleSucheErgebnisse[I].Geschlecht;
      FGlobaleSucheDataset.FieldByName('name').AsString :=
        FGlobaleSucheErgebnisse[I].Name;
      FGlobaleSucheDataset.FieldByName('gebtag').AsString :=
        FGlobaleSucheErgebnisse[I].Gebtag;
      FGlobaleSucheDataset.FieldByName('gebmonat').AsString :=
        FGlobaleSucheErgebnisse[I].Gebmonat;
      FGlobaleSucheDataset.FieldByName('gebjahr').AsString :=
        FGlobaleSucheErgebnisse[I].Gebjahr;
      FGlobaleSucheDataset.FieldByName('gebort').AsString :=
        FGlobaleSucheErgebnisse[I].Gebort;
      FGlobaleSucheDataset.FieldByName('sttag').AsString :=
        FGlobaleSucheErgebnisse[I].Sttag;
      FGlobaleSucheDataset.FieldByName('stmonat').AsString :=
        FGlobaleSucheErgebnisse[I].Stmonat;
      FGlobaleSucheDataset.FieldByName('stjahr').AsString :=
        FGlobaleSucheErgebnisse[I].Stjahr;
      FGlobaleSucheDataset.FieldByName('stort').AsString :=
        FGlobaleSucheErgebnisse[I].Stort;
      FGlobaleSucheDataset.FieldByName('htag').AsString :=
        FGlobaleSucheErgebnisse[I].Htag;
      FGlobaleSucheDataset.FieldByName('hmonat').AsString :=
        FGlobaleSucheErgebnisse[I].Hmonat;
      FGlobaleSucheDataset.FieldByName('hjahr').AsString :=
        FGlobaleSucheErgebnisse[I].Hjahr;
      FGlobaleSucheDataset.FieldByName('hort').AsString :=
        FGlobaleSucheErgebnisse[I].Hort;
      FGlobaleSucheDataset.FieldByName('hname').AsString :=
        FGlobaleSucheErgebnisse[I].Hname;
      FGlobaleSucheDataset.Post;
    end;
    FGlobaleSucheDataset.First;
  finally
    FGlobaleSucheDataset.ReadOnly := True;
    FGlobaleSucheDataset.EnableControls;
  end;
end;

function TDataModule2.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
var
  Persons: TGlobaleSuchePersonen;
  Marriages: TGlobaleSucheEhen;
  Results: TGlobaleSucheErgebnisse;
  Person: TGlobaleSuchePerson;
  Ehe: TGlobaleSucheEhe;
  Ergebnis: TGlobaleSucheErgebnis;
  NumberIndex: specialize TDictionary<LongInt, Integer>;
  I, J, Count, PartnerIndex, FirstMarriage: Integer;
  BrauchtEhe, Passt, HatEhe, HatPartner: Boolean;
  Partner: TGlobaleSuchePerson;
  Verbindung, Kennung: string;
begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  Persons := LadeGlobaleSuchePersonen(FParadoxConnection, FParadoxTransaction,
    Table17.TableName);
  Marriages := nil;
  if (Table5 <> nil) and (Table5.TableName <> '') then
    Marriages := LadeGlobaleSucheEhen(FParadoxConnection, FParadoxTransaction,
      Table5.TableName);
  SortiereGlobaleSuchePersonen(Persons);
  NumberIndex := specialize TDictionary<LongInt, Integer>.Create;
  try
    for I := 0 to High(Persons) do
      if not NumberIndex.ContainsKey(Persons[I].Nummer) then
        NumberIndex.Add(Persons[I].Nummer, I);
    BrauchtEhe := GlobaleSucheBrauchtEhe(AAuftrag);
    Results := nil;
    Count := 0;
    for I := 0 to High(Persons) do
    begin
      Person := Persons[I];
      HatEhe := False;
      FirstMarriage := -1;
      for J := 0 to High(Marriages) do
        if Marriages[J].Nummer = Person.Nummer then
        begin
          if FirstMarriage < 0 then FirstMarriage := J;
          HatEhe := True;
        end;
      if BrauchtEhe and not HatEhe then Continue;
      Passt := False;
      if HatEhe then
      begin
        for J := 0 to High(Marriages) do
          if Marriages[J].Nummer = Person.Nummer then
          begin
            if GlobaleSucheAuftragPasst(Person, Marriages[J], AAuftrag) then
            begin
              Passt := True;
              Break;
            end;
          end;
      end
      else
      begin
        Ehe := Default(TGlobaleSucheEhe);
        Ehe.Nummer := Person.Nummer;
        Passt := GlobaleSucheAuftragPasst(Person, Ehe, AAuftrag);
      end;
      if not Passt then Continue;

      HatPartner := Trim(AAuftrag.PartnerName) <> '';
      if HatPartner then
      begin
        if FirstMarriage < 0 then Continue;
        if not NumberIndex.TryGetValue(Marriages[FirstMarriage].Epnum,
          PartnerIndex) then
          Continue;
        Partner := Persons[PartnerIndex];
        if not GlobaleSuchePartnerPasst(AAuftrag.PartnerName,
          AAuftrag.PartnerBedingung, Partner.Name) then
          Continue;
      end;

      Ergebnis := Default(TGlobaleSucheErgebnis);
      Ergebnis.Nummer := Person.Nummer;
      Ergebnis.Geschlecht := Person.Geschlecht;
      Ergebnis.Name := Person.Name + ' ' + Person.Vornamen;
      if (Trim(Person.Gebjahr) <> '') or (Trim(Person.Gebort) <> '') then
      begin
        Ergebnis.Gebtag := '*' + Person.Gebtag;
        Ergebnis.Gebmonat := Person.Gebmonat;
        Ergebnis.Gebjahr := Person.Gebjahr;
        Ergebnis.Gebort := Person.Gebort;
      end
      else if (Trim(Person.Taufjahr) <> '') or (Trim(Person.Taufort) <> '') then
      begin
        Ergebnis.Gebtag := '~' + Person.Tauftag;
        Ergebnis.Gebmonat := Person.Taufmonat;
        Ergebnis.Gebjahr := Person.Taufjahr;
        Ergebnis.Gebort := Person.Taufort;
      end;
      if (Trim(Person.Stjahr) <> '') or (Trim(Person.Stort) <> '') then
      begin
        Ergebnis.Sttag := '+' + Person.Sttag;
        Ergebnis.Stmonat := Person.Stmonat;
        Ergebnis.Stjahr := Person.Stjahr;
        Ergebnis.Stort := Person.Stort;
      end
      else if (Trim(Person.Begjahr) <> '') or (Trim(Person.Begort) <> '') then
      begin
        Ergebnis.Sttag := '#' + Person.Begtag;
        Ergebnis.Stmonat := Person.Begmonat;
        Ergebnis.Stjahr := Person.Begjahr;
        Ergebnis.Stort := Person.Begort;
      end;

      FirstMarriage := -1;
      for J := 0 to High(Marriages) do
        if (Marriages[J].Nummer = Person.Nummer) and
           (Marriages[J].Epnum > 0) then
        begin
          FirstMarriage := J;
          Break;
        end;
      if FirstMarriage >= 0 then
      begin
        Ehe := Marriages[FirstMarriage];
        Verbindung := Ehe.Verbind;
        if Pos('Ehes', Verbindung) > 0 then
          Kennung := 'oo'
        else
          Kennung := 'o-o';
        if (Trim(Ehe.Hort) <> '') or (Trim(Ehe.Hjahr) <> '') then
        begin
          Ergebnis.Htag := Copy(Kennung + 'K', 1, 3) + ' ' + Ehe.Htag;
          Ergebnis.Hmonat := Ehe.Hmonat;
          Ergebnis.Hjahr := Ehe.Hjahr;
          Ergebnis.Hort := Ehe.Hort;
          if NumberIndex.TryGetValue(Ehe.Epnum, PartnerIndex) then
            Ergebnis.Hname := Persons[PartnerIndex].Name + ' ' +
              Persons[PartnerIndex].Vornamen;
        end
        else if (Trim(Ehe.Saort) <> '') or (Trim(Ehe.Sajahr) <> '') then
        begin
          Ergebnis.Htag := Copy(Kennung + 'S', 1, 3) + ' ' + Ehe.Satag;
          Ergebnis.Hmonat := Ehe.Samonat;
          Ergebnis.Hjahr := Ehe.Sajahr;
          Ergebnis.Hort := Ehe.Saort;
          if NumberIndex.TryGetValue(Ehe.Epnum, PartnerIndex) then
            Ergebnis.Hname := Persons[PartnerIndex].Name + ' ' +
              Persons[PartnerIndex].Vornamen;
        end
        else if NumberIndex.TryGetValue(Ehe.Epnum, PartnerIndex) and
          ((Trim(Persons[PartnerIndex].Vornamen) <> '') or
           (Trim(Persons[PartnerIndex].Name) <> '')) then
        begin
          Ergebnis.Htag := 'oo';
          Ergebnis.Hname := Persons[PartnerIndex].Name + ' ' +
            Persons[PartnerIndex].Vornamen;
        end;
      end;

      if Count = Length(Results) then
      begin
        if Count = 0 then SetLength(Results, 16)
        else SetLength(Results, Count * 2);
      end;
      Results[Count] := Ergebnis;
      Inc(Count);
      if (Count and 255) = 0 then AHW52Pump;
    end;
    SetLength(Results, Count);
    FGlobaleSucheErgebnisse := Results;
    AktualisiereGlobaleSucheDataset;
    Result := Count;
  finally
    NumberIndex.Free;
  end;
end;

function TDataModule2.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := Length(FGlobaleSucheErgebnisse);
end;

procedure TDataModule2.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
begin
  AErgebnisse := FGlobaleSucheErgebnisse;
end;

function TDataModule2.GlobaleSuchergebnisseDaten: TDataSet;
begin
  if FGlobaleSucheDataset = nil then
    AktualisiereGlobaleSucheDataset;
  Result := FGlobaleSucheDataset;
end;

procedure TDataModule2.OeffneGlobaleSuchergebnisse;
begin
  if FGlobaleSucheDataset = nil then
    AktualisiereGlobaleSucheDataset
  else if not FGlobaleSucheDataset.Active then
    FGlobaleSucheDataset.Open;
end;

function TDataModule2.SchreibeAdressenExport(const ADateiname: string;
  AJahr: Integer; AFortschritt: TAdressenExportFortschritt): Integer;
type
  TAdressenPerson = record
    Nummer: Integer;
    Name, Vornamen, Geschlecht, Lebt, Adr1, Adr2, PLZ, OrtKey, Adrzus,
      Gebjahr, Taufjahr, Indj, Indm, Indt: string;
  end;
  TAdressenPersonen = array of TAdressenPerson;
var
  Persons: TAdressenPersonen;
  Person: TAdressenPerson;
  PersonQuery, PlaceQuery: TSQLQuery;
  Places: TStringList;
  Directory, PlaceTable: string;
  Count, I, Satz, Index: Integer;
  PersonDaten: TAdressenExportPerson;
  Datei: TextFile;
  Schreiber: TAdressenExportSchreiber;
  Anzahl: Integer;

  function ComparePersons(const ALeft, ARight: TAdressenPerson): Integer;
  begin
    Result := ConfiguredListTextCompare(ALeft.Name, ARight.Name);
    if Result <> 0 then Exit;
    Result := ConfiguredListTextCompare(ALeft.Vornamen, ARight.Vornamen);
    if Result <> 0 then Exit;
    Result := ConfiguredListTextCompare(ALeft.Gebjahr, ARight.Gebjahr);
    if Result <> 0 then Exit;
    Result := ConfiguredListTextCompare(ALeft.Indj, ARight.Indj);
    if Result <> 0 then Exit;
    Result := ConfiguredListTextCompare(ALeft.Indm, ARight.Indm);
    if Result <> 0 then Exit;
    Result := ConfiguredListTextCompare(ALeft.Indt, ARight.Indt);
    if Result <> 0 then Exit;
    if ALeft.Nummer < ARight.Nummer then Result := -1
    else if ALeft.Nummer > ARight.Nummer then Result := 1
    else Result := 0;
  end;

  procedure SortPersons(ALeft, ARight: Integer);
  var
    L, R: Integer;
    Pivot, Temp: TAdressenPerson;
  begin
    if ALeft >= ARight then Exit;
    L := ALeft;
    R := ARight;
    Pivot := Persons[(ALeft + ARight) div 2];
    repeat
      while ComparePersons(Persons[L], Pivot) < 0 do Inc(L);
      while ComparePersons(Persons[R], Pivot) > 0 do Dec(R);
      if L <= R then
      begin
        Temp := Persons[L];
        Persons[L] := Persons[R];
        Persons[R] := Temp;
        Inc(L);
        Dec(R);
      end;
    until L > R;
    if ALeft < R then SortPersons(ALeft, R);
    if L < ARight then SortPersons(L, ARight);
  end;

begin
  if not DataAccessGenerationAvailable or
     not IsConfiguredPersonSelection(FConfiguredSelectionSource) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if Trim(ADateiname) = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der Dateiname fehlt.');
  if (Table17 = nil) or (Table17.TableName = '') then
    raise EDatabaseError.Create('Die Personentabelle ist nicht verfügbar.');
  Directory := ReadOnlyPersonSelectionDirectory;

  Persons := nil;
  Count := 0;
  PersonQuery := TSQLQuery.Create(nil);
  try
    PersonQuery.SQLConnection := FParadoxConnection;
    PersonQuery.SQLTransaction := FParadoxTransaction;
    PersonQuery.ReadOnly := True;
    PersonQuery.SQL.Text := 'SELECT * FROM ' + Table17.TableName;
    PersonQuery.Open;
    while not PersonQuery.EOF do
    begin
      Person := Default(TAdressenPerson);
      Person.Nummer := PlausFieldInt(PersonQuery, 'Nummer');
      Person.Name := PlausFieldText(PersonQuery, 'Name');
      Person.Vornamen := PlausFieldText(PersonQuery, 'Vornamen');
      Person.Geschlecht := PlausFieldText(PersonQuery, 'Geschlecht');
      Person.Lebt := PlausFieldText(PersonQuery, 'Lebt');
      Person.Adr1 := PlausFieldText(PersonQuery, 'Adr1');
      Person.Adr2 := PlausFieldText(PersonQuery, 'Adr2');
      Person.PLZ := PlausFieldText(PersonQuery, 'PLZ');
      Person.OrtKey := PlausFieldText(PersonQuery, 'Ort');
      Person.Adrzus := PlausFieldText(PersonQuery, 'Adrzus');
      Person.Gebjahr := PlausFieldText(PersonQuery, 'Gebjahr');
      Person.Taufjahr := PlausFieldText(PersonQuery, 'Taufjahr');
      Person.Indj := PlausFieldText(PersonQuery, 'Indj');
      Person.Indm := PlausFieldText(PersonQuery, 'Indm');
      Person.Indt := PlausFieldText(PersonQuery, 'Indt');
      if (AJahr > 1) and
         (not DatenschutzJahrPasst(Person.Gebjahr, AJahr) or
          not DatenschutzJahrPasst(Person.Taufjahr, AJahr)) then
      begin
        PersonQuery.Next;
        Continue;
      end;
      if Count = Length(Persons) then
      begin
        if Count = 0 then SetLength(Persons, 16)
        else SetLength(Persons, Count * 2);
      end;
      Persons[Count] := Person;
      Inc(Count);
      PersonQuery.Next;
    end;
    PersonQuery.Close;
  finally
    PersonQuery.Free;
  end;
  SetLength(Persons, Count);
  if Length(Persons) > 1 then
    SortPersons(0, High(Persons));

  Places := TStringList.Create;
  try
    Places.Sorted := True;
    Places.CaseSensitive := False;
    Places.Duplicates := dupIgnore;
    if Directory <> '' then
    begin
      PlaceTable := ResolveTenantTableName(Directory, 'LOC.db', False);
      if PlaceTable <> '' then
      begin
        PlaceQuery := TSQLQuery.Create(nil);
        try
          PlaceQuery.SQLConnection := FParadoxConnection;
          PlaceQuery.SQLTransaction := FParadoxTransaction;
          PlaceQuery.ReadOnly := True;
          PlaceQuery.SQL.Text := 'SELECT * FROM ' + PlaceTable;
          PlaceQuery.Open;
          while not PlaceQuery.EOF do
          begin
            if TrimRight(PlausFieldText(PlaceQuery, 'Ort')) <> '' then
              Places.Add(TrimRight(PlausFieldText(PlaceQuery, 'Ort')));
            PlaceQuery.Next;
          end;
          PlaceQuery.Close;
        finally
          PlaceQuery.Free;
        end;
      end;
    end;

    AssignFile(Datei, ADateiname);
    Rewrite(Datei);
    Anzahl := 0;
    try
      Schreiber := TAdressenExportSchreiber.Create(Datei);
      try
        Satz := 1;
        for I := 0 to High(Persons) do
        begin
          if Assigned(AFortschritt) then AFortschritt(Satz);
          Person := Persons[I];
          if TrimRight(Person.Lebt) = 'j' then
          begin
            PersonDaten := Default(TAdressenExportPerson);
            PersonDaten.Ort := '';
            if TrimRight(Person.OrtKey) <> '' then
            begin
              Index := Places.IndexOf(TrimRight(Person.OrtKey));
              if Index >= 0 then PersonDaten.Ort := Places[Index];
            end;
            PersonDaten.Adresse1 := Person.Adr1;
            PersonDaten.Adresse2 := Person.Adr2;
            PersonDaten.PLZ := Person.PLZ;
            PersonDaten.Zusatz := Person.Adrzus;
            if PersonDaten.Adresse1 + PersonDaten.Adresse2 + PersonDaten.PLZ +
               PersonDaten.Ort + PersonDaten.Zusatz <> '' then
            begin
              PersonDaten.Geschlecht := Person.Geschlecht;
              PersonDaten.Vornamen := Person.Vornamen;
              PersonDaten.Name := Person.Name;
              Schreiber.Schreibe(PersonDaten);
            end;
          end;
          Inc(Satz);
        end;
        Anzahl := Schreiber.Anzahl;
      finally
        Schreiber.Free;
      end;
    finally
      CloseFile(Datei);
    end;
    Result := Anzahl;
  finally
    Places.Free;
  end;
end;

procedure TDataModule2.SchreibeGlobaleSucheExport(const ADateiname: string);
var
  Datei: TextFile;
  I: Integer;
  Zeile, NummerText, Datum: string;
begin
  if Trim(ADateiname) = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der Dateiname fehlt.');
  AssignFile(Datei, ADateiname);
  Rewrite(Datei);
  try
    Writeln(Datei, 'Nr.'#9'Name'#9'geb.am'#9'in'#9'gest.am'#9'in'#9'geh.am'#9'in'#9'den/...');
    Writeln(Datei, ' ');
    for I := 0 to High(FGlobaleSucheErgebnisse) do
    begin
      if FGlobaleSucheErgebnisse[I].Nummer = 0 then
        NummerText := Format('%5s', [''])
      else
        NummerText := Format('%5s', [IntToStr(FGlobaleSucheErgebnisse[I].Nummer)]);
      Zeile := NummerText + #9 + FGlobaleSucheErgebnisse[I].Name + #9 +
        FGlobaleSucheErgebnisse[I].Gebtag + '.' +
        FGlobaleSucheErgebnisse[I].Gebmonat + '.' +
        FGlobaleSucheErgebnisse[I].Gebjahr + #9 +
        FGlobaleSucheErgebnisse[I].Gebort + #9;
      Datum := FGlobaleSucheErgebnisse[I].Sttag + '.' +
        FGlobaleSucheErgebnisse[I].Stmonat + '.' +
        FGlobaleSucheErgebnisse[I].Stjahr;
      Zeile := Zeile + GlobaleSucheExportDatum(Datum) + #9 +
        FGlobaleSucheErgebnisse[I].Stort + #9 +
        FGlobaleSucheErgebnisse[I].Htag + '.' +
        FGlobaleSucheErgebnisse[I].Hmonat + '.' +
        FGlobaleSucheErgebnisse[I].Hjahr + #9 +
        FGlobaleSucheErgebnisse[I].Hort + #9 +
        FGlobaleSucheErgebnisse[I].Hname;
      Writeln(Datei, Zeile);
    end;
  finally
    CloseFile(Datei);
  end;
end;

procedure TDataModule2.ReloadConfiguredPersonSelection(ASource: TDataSource);
begin
  if not IsConfiguredPersonSelection(ASource) or
    FConfiguredSelectionSearchActive then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personenauswahl kann nicht aktualisiert werden.');
  FConfiguredSelectionQuery.DisableControls;
  try
    FConfiguredSelectionQuery.Close;
    FConfiguredSelectionQuery.UnPrepare;
    FConfiguredSelectionQuery.Open;
    if FConfiguredPersonFilterArt <> pfaKein then
      RebuildConfiguredFilteredDataset
    else if (FConfiguredSelectionSource <> nil) and
      (FConfiguredSelectionSource.DataSet <> FConfiguredSelectionQuery) then
      FConfiguredSelectionSource.DataSet := FConfiguredSelectionQuery;
    if not FConfiguredSelectionQuery.IsEmpty and
       (FConfiguredPersonFilterArt = pfaKein) then
      FConfiguredSelectionQuery.First;
    if (ActiveConfiguredBrowseDataSet <> nil) and
       ActiveConfiguredBrowseDataSet.Active and
       not ActiveConfiguredBrowseDataSet.IsEmpty then
      ActiveConfiguredBrowseDataSet.First;
  finally
    FConfiguredSelectionQuery.EnableControls;
  end;
  if Assigned(FConfiguredListSource) then ReloadConfiguredPersonList;
  NotifySurnamesChanged;
end;

procedure TDataModule2.RefreshConfiguredPersonSelection(
  ASource: TDataSource; ANumber: LongInt);
begin
  if not IsConfiguredPersonSelection(ASource) or
    FConfiguredSelectionSearchActive then
    raise EDataModuleWriteUnavailable.Create(
      'Die Personenauswahl kann nicht aktualisiert werden.');
  FConfiguredSelectionQuery.DisableControls;
  try
    FConfiguredSelectionQuery.Close;
    FConfiguredSelectionQuery.UnPrepare;
    FConfiguredSelectionQuery.Open;
    if FConfiguredPersonFilterArt <> pfaKein then
      RebuildConfiguredFilteredDataset
    else if (FConfiguredSelectionSource <> nil) and
      (FConfiguredSelectionSource.DataSet <> FConfiguredSelectionQuery) then
      FConfiguredSelectionSource.DataSet := FConfiguredSelectionQuery;
    if SelectConfiguredPersonNumber(ASource, ANumber) <> cpnFound then
    begin
      if (FConfiguredPersonFilterArt <> pfaKein) and
         (ASource.DataSet <> nil) and ASource.DataSet.Active and
         not ASource.DataSet.IsEmpty then
        ASource.DataSet.First
      else
        raise EDataModuleWriteUnavailable.Create(
          'Die aktualisierte Person ist nicht mehr eindeutig verfuegbar.');
    end;
  finally
    FConfiguredSelectionQuery.EnableControls;
  end;
  if Assigned(FConfiguredListSource) then ReloadConfiguredPersonList;
  NotifySurnamesChanged;
end;

function TDataModule2.SelectConfiguredPersonNumber(ASource: TDataSource;
  ANumber: LongInt): TConfiguredPersonNumberResult;
var
  Query: TDataSet;
  OriginalBookmark, MatchBookmark: TBookmark;
  NumberField: TField;
  Count: Integer;
begin
  Result := cpnUnavailable;
  if FConfiguredSelectionSearchActive then Exit;
  FConfiguredSelectionSearchActive := True;
  try
    if (ANumber <= 0) or
       not ResolveConfiguredPersonBrowseQuery(ASource, Query) then
      Exit;
    if Query.IsEmpty then Exit(cpnNotFound);
    OriginalBookmark := Query.GetBookmark;
    MatchBookmark := nil;
    try
      if not Query.BookmarkValid(OriginalBookmark) then
        raise EDatabaseError.Create('Die aktuelle Person kann nicht gesichert werden.');
      NumberField := Query.FieldByName('Nummer');
      Query.DisableControls;
      try
        try
          Count := 0;
          Query.First;
          while not Query.EOF do
          begin
            if not NumberField.IsNull and (NumberField.AsLargeInt = ANumber) then
            begin
              Inc(Count);
              if Count = 1 then MatchBookmark := Query.GetBookmark
              else Break;
            end;
            Query.Next;
          end;
          if Count = 1 then
          begin
            if not Query.BookmarkValid(MatchBookmark) then
              raise EDatabaseError.Create('Der gefundene Datensatz ist nicht mehr verfuegbar.');
            Query.GotoBookmark(MatchBookmark);
            Result := cpnFound;
          end
          else
          begin
            Query.GotoBookmark(OriginalBookmark);
            if Count = 0 then Result := cpnNotFound
            else Result := cpnAmbiguous;
          end;
        except
          if Query.Active and Query.BookmarkValid(OriginalBookmark) then
            Query.GotoBookmark(OriginalBookmark);
          raise;
        end;
      finally
        Query.EnableControls;
      end;
    finally
      if MatchBookmark <> nil then Query.FreeBookmark(MatchBookmark);
      Query.FreeBookmark(OriginalBookmark);
    end;
  finally
    FConfiguredSelectionSearchActive := False;
  end;
end;

function ConfiguredParentReference(Query: TDataSet;
  AParent: TConfiguredParentKind): TConfiguredParentInfo;
var
  ParentField, NumberField: TField;
  ParentNumber: Int64;
begin
  Result := Default(TConfiguredParentInfo);
  Result.Status := cprNoPerson;
  if Query.IsEmpty then Exit;
  if AParent = cpFather then ParentField := Query.FindField('Vater')
  else ParentField := Query.FindField('Mutter');
  if ParentField = nil then
  begin
    Result.Status := cprFieldMissing;
    Exit;
  end;
  Result.Status := cprInvalid;
  if not (ParentField.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
    ftLargeint]) then Exit;
  if ParentField.IsNull then
  begin
    Result.Status := cprNotEntered;
    Exit;
  end;
  ParentNumber := ParentField.AsLargeInt;
  if ParentNumber = 0 then
  begin
    Result.Status := cprNotEntered;
    Exit;
  end;
  if (ParentNumber < 0) or (ParentNumber > High(LongInt)) then Exit;
  NumberField := Query.FieldByName('Nummer');
  if not NumberField.IsNull and (NumberField.AsLargeInt = ParentNumber) then
    Exit;
  Result.Number := LongInt(ParentNumber);
  Result.Status := cprNotFound;
end;

function TDataModule2.SelectConfiguredParent(ASource: TDataSource;
  AParent: TConfiguredParentKind): TConfiguredParentResult;
var
  ParentInfo: TConfiguredParentInfo;
  NumberResult: TConfiguredPersonNumberResult;
  DataSet: TDataSet;
begin
  Result := cprUnavailable;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then
    Exit;
  ParentInfo := ConfiguredParentReference(DataSet, AParent);
  Result := ParentInfo.Status;
  if Result <> cprNotFound then Exit;
  NumberResult := SelectConfiguredPersonNumber(ASource, ParentInfo.Number);
  case NumberResult of
    cpnFound: Result := cprFound;
    cpnNotFound: Result := cprNotFound;
    cpnAmbiguous: Result := cprAmbiguous;
    cpnUnavailable: Result := cprUnavailable;
  end;
end;

procedure TDataModule2.GetConfiguredParentDetails(ASource: TDataSource;
  out AFather, AMother: TConfiguredParentInfo);
var
  Father, Mother: TConfiguredParentInfo;
  Lookup: TSQLQuery;
  NumberField, SurnameField, GivenNamesField, NamexField, BerufField,
    ResidenceField, BirthPlaceField, DeathPlaceField: TField;
  BirthYearField, BaptismYearField, DeathYearField, BurialYearField: TField;
  FatherCount, MotherCount, ParentIndex: Integer;
  Number, CurrentNumber: Int64;
  DataSet: TDataSet;
  T: QWord;
  FieldList: string;
  NamexTeile: TNamexTeile;

  function SafeText(Field: TField): string;
  var
    I: Integer;
  begin
    if (Field = nil) or Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          raise EDatabaseError.Create('Nicht-ASCII-Elternname wird nicht unterstuetzt.');
  end;

  procedure AcceptMatch(var ParentInfo: TConfiguredParentInfo; var Count: Integer);
  begin
    Inc(Count);
    if Count = 1 then
    begin
      ParentInfo.Surname := SafeText(SurnameField);
      ParentInfo.GivenNames := SafeText(GivenNamesField);
      if NamexField <> nil then
      begin
        ZerlegeNamex(SafeText(NamexField), NamexTeile);
        ParentInfo.Familienname := NamexTeile.Familienname;
      end;
      ParentInfo.BirthYear := SafeText(BirthYearField);
      ParentInfo.BaptismYear := SafeText(BaptismYearField);
      ParentInfo.DeathYear := SafeText(DeathYearField);
      ParentInfo.BurialYear := SafeText(BurialYearField);
      ParentInfo.Beruf := SafeText(BerufField);
      ParentInfo.Lebensort := SafeText(ResidenceField);
      ParentInfo.Geburtsort := SafeText(BirthPlaceField);
      ParentInfo.Sterbeort := SafeText(DeathPlaceField);
      ParentInfo.HasDeathEvent := ParentInfo.DeathYear <> '';
      ParentInfo.HasBurialEvent := ParentInfo.BurialYear <> '';
      ParentInfo.Status := cprFound;
    end
    else
    begin
      ParentInfo.Surname := '';
      ParentInfo.GivenNames := '';
      ParentInfo.Familienname := '';
      ParentInfo.BirthYear := '';
      ParentInfo.BaptismYear := '';
      ParentInfo.DeathYear := '';
      ParentInfo.BurialYear := '';
      ParentInfo.Beruf := '';
      ParentInfo.Lebensort := '';
      ParentInfo.Geburtsort := '';
      ParentInfo.Sterbeort := '';
      ParentInfo.HasDeathEvent := False;
      ParentInfo.HasBurialEvent := False;
      ParentInfo.Status := cprAmbiguous;
    end;
  end;

begin
  AFather := Default(TConfiguredParentInfo);
  AMother := Default(TConfiguredParentInfo);
  AFather.Status := cprUnavailable;
  AMother.Status := cprUnavailable;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then
    Exit;
  if DataSet.IsEmpty then
    Exit;
  NumberField := DataSet.FieldByName('Nummer');
  if NumberField.IsNull then
    Exit;
  CurrentNumber := NumberField.AsLargeInt;
  if ConfiguredDerivedCachesCurrent and FParentCacheValid and
     (FParentCachePerson = LongInt(CurrentNumber)) then
  begin
    AFather := FParentCacheFather;
    AMother := FParentCacheMother;
    Exit;
  end;
  Father := ConfiguredParentReference(DataSet, cpFather);
  Mother := ConfiguredParentReference(DataSet, cpMother);
  if (Father.Status = cprNotFound) or (Mother.Status = cprNotFound) then
  begin
    FatherCount := 0;
    MotherCount := 0;
    for ParentIndex := 0 to 1 do
    begin
      if ParentIndex = 0 then
      begin
        if Father.Status <> cprNotFound then Continue;
        Number := Father.Number;
      end
      else
      begin
        if Mother.Status <> cprNotFound then Continue;
        Number := Mother.Number;
      end;
      if Number <= 0 then Continue;
      Lookup := TSQLQuery.Create(Self);
      try
        Lookup.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
        Lookup.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
        Lookup.ReadOnly := True;
        FieldList := 'Nummer, Name, Vornamen';
        if FConfiguredSelectionQuery.FindField('Namex') <> nil then
          FieldList := FieldList + ', Namex';
        if FConfiguredSelectionQuery.FindField('Gebjahr') <> nil then
          FieldList := FieldList + ', Gebjahr';
        if FConfiguredSelectionQuery.FindField('Taufjahr') <> nil then
          FieldList := FieldList + ', Taufjahr';
        if FConfiguredSelectionQuery.FindField('Stjahr') <> nil then
          FieldList := FieldList + ', Stjahr';
        if FConfiguredSelectionQuery.FindField('Begjahr') <> nil then
          FieldList := FieldList + ', Begjahr';
        if FConfiguredSelectionQuery.FindField('Beruf') <> nil then
          FieldList := FieldList + ', Beruf';
        if FConfiguredSelectionQuery.FindField('Lebensort') <> nil then
          FieldList := FieldList + ', Lebensort';
        if FConfiguredSelectionQuery.FindField('Gebort') <> nil then
          FieldList := FieldList + ', Gebort';
        if FConfiguredSelectionQuery.FindField('Stort') <> nil then
          FieldList := FieldList + ', Stort';
        Lookup.SQL.Text := 'SELECT ' + FieldList + ' FROM ' +
          Table17.TableName + ' WHERE Nummer = :nr';
        Lookup.ParamByName('nr').AsLargeInt := Number;
        Lookup.Open;
        NumberField := Lookup.FieldByName('Nummer');
        SurnameField := Lookup.FieldByName('Name');
        GivenNamesField := Lookup.FieldByName('Vornamen');
        NamexField := Lookup.FindField('Namex');
        BirthYearField := Lookup.FindField('Gebjahr');
        BaptismYearField := Lookup.FindField('Taufjahr');
        DeathYearField := Lookup.FindField('Stjahr');
        BurialYearField := Lookup.FindField('Begjahr');
        BerufField := Lookup.FindField('Beruf');
        ResidenceField := Lookup.FindField('Lebensort');
        BirthPlaceField := Lookup.FindField('Gebort');
        DeathPlaceField := Lookup.FindField('Stort');
        while not Lookup.EOF do
        begin
          if not NumberField.IsNull and (NumberField.AsLargeInt = Number) then
          begin
            if ParentIndex = 0 then AcceptMatch(Father, FatherCount)
            else AcceptMatch(Mother, MotherCount);
          end;
          Lookup.Next;
        end;
      finally
        Lookup.Free;
      end;
    end;
  end;
  AFather := Father;
  AMother := Mother;
  if (CurrentNumber > 0) and (CurrentNumber <= High(LongInt)) then
  begin
    FParentCachePerson := LongInt(CurrentNumber);
    FParentCacheFather := AFather;
    FParentCacheMother := AMother;
    FParentCacheValid := True;
  end;
end;

function TDataModule2.GetConfiguredAdoptiveParents(ASource: TDataSource;
  out AFather, AMother: TConfiguredParentInfo): TConfiguredParentResult;
var
  AdoptionQuery, Lookup: TSQLQuery;
  AdoptionTable, Directory: string;
  NumberField, FatherField, MotherField, SurnameField, GivenNamesField,
    NamexField, BirthYearField, BaptismYearField, DeathYearField,
    BurialYearField, BerufField, ResidenceField, BirthPlaceField,
    DeathPlaceField: TField;
  CurrentNumber, Number, FatherNumber, MotherNumber: Int64;
  FatherCount, MotherCount: Integer;
  FoundRecord: Boolean;
  DataSet: TDataSet;
  NamexTeile: TNamexTeile;

  function IntegerField(Field: TField): Boolean;
  begin
    Result := (Field <> nil) and
      (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]);
  end;

  procedure SetLookupNumber(var AInfo: TConfiguredParentInfo; ANumber: Int64);
  begin
    if ANumber <= 0 then
    begin
      AInfo.Status := cprNotEntered;
      AInfo.Number := 0;
    end
    else if ANumber > High(LongInt) then
    begin
      AInfo.Status := cprInvalid;
      AInfo.Number := 0;
    end
    else
    begin
      AInfo.Number := LongInt(ANumber);
      AInfo.Status := cprNotFound;
    end;
  end;

  function SafeText(Field: TField): string;
  var
    I: Integer;
  begin
    if (Field = nil) or Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          raise EDatabaseError.Create(
            'Nicht-ASCII-Adoptivelternname wird nicht unterstuetzt.');
  end;

  procedure AcceptMatch(var AInfo: TConfiguredParentInfo; var Count: Integer);
  begin
    Inc(Count);
    if Count = 1 then
    begin
      AInfo.Surname := SafeText(SurnameField);
      AInfo.GivenNames := SafeText(GivenNamesField);
      if NamexField <> nil then
      begin
        ZerlegeNamex(SafeText(NamexField), NamexTeile);
        AInfo.Familienname := NamexTeile.Familienname;
      end;
      AInfo.BirthYear := SafeText(BirthYearField);
      AInfo.BaptismYear := SafeText(BaptismYearField);
      AInfo.DeathYear := SafeText(DeathYearField);
      AInfo.BurialYear := SafeText(BurialYearField);
      AInfo.Beruf := SafeText(BerufField);
      AInfo.Lebensort := SafeText(ResidenceField);
      AInfo.Geburtsort := SafeText(BirthPlaceField);
      AInfo.Sterbeort := SafeText(DeathPlaceField);
      AInfo.HasDeathEvent := AInfo.DeathYear <> '';
      AInfo.HasBurialEvent := AInfo.BurialYear <> '';
      AInfo.Status := cprFound;
    end
    else
    begin
      AInfo.Surname := '';
      AInfo.GivenNames := '';
      AInfo.Familienname := '';
      AInfo.BirthYear := '';
      AInfo.BaptismYear := '';
      AInfo.DeathYear := '';
      AInfo.BurialYear := '';
      AInfo.Beruf := '';
      AInfo.Lebensort := '';
      AInfo.Geburtsort := '';
      AInfo.Sterbeort := '';
      AInfo.HasDeathEvent := False;
      AInfo.HasBurialEvent := False;
      AInfo.Status := cprAmbiguous;
    end;
  end;

begin
  AFather := Default(TConfiguredParentInfo);
  AMother := Default(TConfiguredParentInfo);
  AFather.Status := cprUnavailable;
  AMother.Status := cprUnavailable;
  Result := cprUnavailable;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then Exit;
  if DataSet.IsEmpty then Exit(cprNoPerson);
  NumberField := DataSet.FieldByName('Nummer');
  if NumberField.IsNull or (NumberField.AsLargeInt <= 0) or
     (NumberField.AsLargeInt > High(LongInt)) then Exit(cprInvalid);
  CurrentNumber := NumberField.AsLargeInt;
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then Exit(cprUnavailable);
  AdoptionTable := ResolveTenantTableName(Directory, 'adp.DB', False);
  if AdoptionTable = '' then Exit(cprFieldMissing);
  FoundRecord := False;
  FatherNumber := 0;
  MotherNumber := 0;
  AdoptionQuery := TSQLQuery.Create(Self);
  try
    AdoptionQuery.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
    AdoptionQuery.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
    AdoptionQuery.ReadOnly := True;
    AdoptionQuery.SQL.Text := 'SELECT * FROM ' + AdoptionTable;
    AdoptionQuery.Open;
    NumberField := AdoptionQuery.FindField('Nummer');
    FatherField := AdoptionQuery.FindField('Av');
    MotherField := AdoptionQuery.FindField('Am');
    if (NumberField = nil) or not IntegerField(NumberField) or
       not IntegerField(FatherField) or not IntegerField(MotherField) then
      Exit(cprInvalid);
    while not AdoptionQuery.EOF do
    begin
      if not NumberField.IsNull and (NumberField.AsLargeInt = CurrentNumber) then
      begin
        FoundRecord := True;
        if not FatherField.IsNull then FatherNumber := FatherField.AsLargeInt;
        if not MotherField.IsNull then MotherNumber := MotherField.AsLargeInt;
        Break;
      end;
      AdoptionQuery.Next;
    end;
  finally
    AdoptionQuery.Free;
  end;
  if not FoundRecord then Exit(cprNotEntered);
  SetLookupNumber(AFather, FatherNumber);
  SetLookupNumber(AMother, MotherNumber);
  if (AFather.Status = cprNotFound) or (AMother.Status = cprNotFound) then
  begin
    FatherCount := 0;
    MotherCount := 0;
    Lookup := TSQLQuery.Create(Self);
    try
      Lookup.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Lookup.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Lookup.ReadOnly := True;
      Lookup.SQL.Assign(FConfiguredSelectionQuery.SQL);
      Lookup.Open;
      NumberField := Lookup.FieldByName('Nummer');
      SurnameField := Lookup.FieldByName('Name');
      GivenNamesField := Lookup.FieldByName('Vornamen');
      NamexField := Lookup.FindField('Namex');
      BirthYearField := Lookup.FindField('Gebjahr');
      BaptismYearField := Lookup.FindField('Taufjahr');
      DeathYearField := Lookup.FindField('Stjahr');
      BurialYearField := Lookup.FindField('Begjahr');
      BerufField := Lookup.FindField('Beruf');
      ResidenceField := Lookup.FindField('Lebensort');
      BirthPlaceField := Lookup.FindField('Gebort');
      DeathPlaceField := Lookup.FindField('Stort');
      while not Lookup.EOF do
      begin
        if not NumberField.IsNull then
        begin
          Number := NumberField.AsLargeInt;
          if (AFather.Number > 0) and (Number = AFather.Number) then
            AcceptMatch(AFather, FatherCount);
          if (AMother.Number > 0) and (Number = AMother.Number) then
            AcceptMatch(AMother, MotherCount);
        end;
        Lookup.Next;
      end;
    finally
      Lookup.Free;
    end;
  end;
  Result := cprFound;
end;

function TDataModule2.GetConfiguredSiblings(ASource: TDataSource;
  out AFather, AMother: TConfiguredParentResult;
  out ASiblings: TConfiguredSiblings;
  out AAmbiguousRows: Boolean): TConfiguredSiblingStatus;
var
  Father, Mother: TConfiguredParentInfo;
  NumberField, FatherField, MotherField: TField;
  CurrentNumber, Number: Int64;
  Candidates, Rows: TConfiguredSiblings;
  CandidateCount, RowCount, Occurrences, I: Integer;
  SharedFather, SharedMother: Boolean;
  DataSet: TDataSet;

  function IntegerField(Field: TField): Boolean;
  begin
    Result := (Field <> nil) and
      (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]);
  end;

  function SafeText(Field: TField): string;
  var
    J: Integer;
  begin
    if (Field = nil) or Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for J := 1 to Length(Result) do
        if Ord(Result[J]) > 127 then
          raise EDatabaseError.Create('Nicht-ASCII-Geschwistername wird nicht unterstuetzt.');
  end;

  function CountNumber(ANumber: Int64): Integer;
  var
    Q: TSQLQuery;
    F: TField;
  begin
    Result := 0;
    if ANumber <= 0 then Exit;
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      Q.SQL.Text := 'SELECT Nummer FROM ' + Table17.TableName +
        ' WHERE Nummer = :nr';
      Q.ParamByName('nr').AsLargeInt := ANumber;
      Q.Open;
      F := Q.FieldByName('Nummer');
      while not Q.EOF do
      begin
        if not F.IsNull and (F.AsLargeInt = ANumber) then Inc(Result);
        Q.Next;
      end;
    finally
      Q.Free;
    end;
  end;

  procedure ResolveParent(var ParentInfo: TConfiguredParentInfo);
  begin
    if ParentInfo.Status <> cprNotFound then Exit;
    case CountNumber(ParentInfo.Number) of
      0: ParentInfo.Status := cprNotFound;
      1: ParentInfo.Status := cprFound;
      else ParentInfo.Status := cprAmbiguous;
    end;
  end;

  procedure SortCandidates(ALeft, ARight: Integer);
  var
    L, R: Integer;
    Pivot: TConfiguredSibling;
    SwapItem: TConfiguredSibling;
  begin
    L := ALeft;
    R := ARight;
    Pivot := Candidates[(ALeft + ARight) div 2];
    repeat
      while Candidates[L].Number < Pivot.Number do Inc(L);
      while Candidates[R].Number > Pivot.Number do Dec(R);
      if L <= R then
      begin
        SwapItem := Candidates[L];
        Candidates[L] := Candidates[R];
        Candidates[R] := SwapItem;
        Inc(L);
        Dec(R);
      end;
    until L > R;
    if ALeft < R then SortCandidates(ALeft, R);
    if L < ARight then SortCandidates(L, ARight);
  end;

  procedure ScanParent(AParentIsFather: Boolean);
  var
    Q: TSQLQuery;
    FldNummer, FldVater, FldMutter, FldName, FldVornamen, FldNamex: TField;
    FldGebjahr, FldTaufjahr, FldStjahr, FldBegjahr: TField;
    FldBeruf, FldLebensort, FldGebort, FldStort: TField;
    FieldList: string;
    RefNumber, OtherRef: Int64;
    IsFather, IsMother: Boolean;
    NamexTeile: TNamexTeile;
  begin
    if AParentIsFather then
    begin
      if (Father.Status <> cprNotFound) or not IntegerField(FatherField) then Exit;
    end
    else
    begin
      if (Mother.Status <> cprNotFound) or not IntegerField(MotherField) then Exit;
    end;
    FieldList := 'Nummer, Name, Vornamen';
    if FConfiguredSelectionQuery.FindField('Namex') <> nil then
      FieldList := FieldList + ', Namex';
    if FConfiguredSelectionQuery.FindField('Gebjahr') <> nil then
      FieldList := FieldList + ', Gebjahr';
    if FConfiguredSelectionQuery.FindField('Taufjahr') <> nil then
      FieldList := FieldList + ', Taufjahr';
    if FConfiguredSelectionQuery.FindField('Stjahr') <> nil then
      FieldList := FieldList + ', Stjahr';
    if FConfiguredSelectionQuery.FindField('Begjahr') <> nil then
      FieldList := FieldList + ', Begjahr';
    if FConfiguredSelectionQuery.FindField('Beruf') <> nil then
      FieldList := FieldList + ', Beruf';
    if FConfiguredSelectionQuery.FindField('Lebensort') <> nil then
      FieldList := FieldList + ', Lebensort';
    if FConfiguredSelectionQuery.FindField('Gebort') <> nil then
      FieldList := FieldList + ', Gebort';
    if FConfiguredSelectionQuery.FindField('Stort') <> nil then
      FieldList := FieldList + ', Stort';
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      if IntegerField(FatherField) then FieldList := FieldList + ', Vater';
      if IntegerField(MotherField) then FieldList := FieldList + ', Mutter';
      if AParentIsFather then
        Q.SQL.Text := 'SELECT ' + FieldList + ' FROM ' +
          Table17.TableName + ' WHERE Vater = :nr'
      else
        Q.SQL.Text := 'SELECT ' + FieldList + ' FROM ' +
          Table17.TableName + ' WHERE Mutter = :nr';
      if AParentIsFather then
        Q.ParamByName('nr').AsLargeInt := Father.Number
      else
        Q.ParamByName('nr').AsLargeInt := Mother.Number;
      Q.Open;
      FldNummer := Q.FieldByName('Nummer');
      FldVater := Q.FindField('Vater');
      FldMutter := Q.FindField('Mutter');
      FldName := Q.FieldByName('Name');
      FldVornamen := Q.FieldByName('Vornamen');
      FldNamex := Q.FindField('Namex');
      FldGebjahr := Q.FindField('Gebjahr');
      FldTaufjahr := Q.FindField('Taufjahr');
      FldStjahr := Q.FindField('Stjahr');
      FldBegjahr := Q.FindField('Begjahr');
      FldBeruf := Q.FindField('Beruf');
      FldLebensort := Q.FindField('Lebensort');
      FldGebort := Q.FindField('Gebort');
      FldStort := Q.FindField('Stort');
      while not Q.EOF do
      begin
        if not FldNummer.IsNull then
        begin
          Number := FldNummer.AsLargeInt;
          if (Number > 0) and (Number <= High(LongInt)) then
          begin
            IsFather := False;
            IsMother := False;
            if (FldVater <> nil) and not FldVater.IsNull then
            begin
              RefNumber := FldVater.AsLargeInt;
              IsFather := (Father.Status = cprNotFound) and
                (RefNumber = Father.Number) and (RefNumber <> Number);
            end;
            if (FldMutter <> nil) and not FldMutter.IsNull then
            begin
              OtherRef := FldMutter.AsLargeInt;
              IsMother := (Mother.Status = cprNotFound) and
                (OtherRef = Mother.Number) and (OtherRef <> Number);
            end;
            if (not AParentIsFather) and IsFather then
            begin
              Q.Next;
              Continue;
            end;
            if (Number <> CurrentNumber) and (IsFather or IsMother) then
            begin
              if CandidateCount = Length(Candidates) then
                SetLength(Candidates, CandidateCount * 2 + 8);
              Candidates[CandidateCount].Number := LongInt(Number);
              Candidates[CandidateCount].Surname := SafeText(FldName);
              Candidates[CandidateCount].GivenNames := SafeText(FldVornamen);
              if FldNamex <> nil then
              begin
                ZerlegeNamex(SafeText(FldNamex), NamexTeile);
                Candidates[CandidateCount].Familienname :=
                  NamexTeile.Familienname;
              end;
              Candidates[CandidateCount].BirthYear := SafeText(FldGebjahr);
              Candidates[CandidateCount].BaptismYear := SafeText(FldTaufjahr);
              Candidates[CandidateCount].DeathYear := SafeText(FldStjahr);
              Candidates[CandidateCount].BurialYear := SafeText(FldBegjahr);
              Candidates[CandidateCount].Beruf := SafeText(FldBeruf);
              Candidates[CandidateCount].Lebensort := SafeText(FldLebensort);
              Candidates[CandidateCount].Geburtsort := SafeText(FldGebort);
              Candidates[CandidateCount].Sterbeort := SafeText(FldStort);
              Candidates[CandidateCount].SharedFather := IsFather;
              Candidates[CandidateCount].SharedMother := IsMother;
              Inc(CandidateCount);
            end;
          end;
        end;
        Q.Next;
      end;
    finally
      Q.Free;
    end;
  end;

begin
  Candidates := nil;
  Rows := nil;
  Result := cssUnavailable;
  AFather := cprUnavailable;
  AMother := cprUnavailable;
  ASiblings := nil;
  AAmbiguousRows := False;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then Exit;
  if DataSet.IsEmpty then Exit(cssNoPerson);
  NumberField := DataSet.FieldByName('Nummer');
  if NumberField.IsNull then Exit(cssInvalidPerson);
  CurrentNumber := NumberField.AsLargeInt;
  if (CurrentNumber <= 0) or (CurrentNumber > High(LongInt)) then
    Exit(cssInvalidPerson);
  Father := ConfiguredParentReference(DataSet, cpFather);
  Mother := ConfiguredParentReference(DataSet, cpMother);
  FatherField := FConfiguredSelectionQuery.FindField('Vater');
  MotherField := FConfiguredSelectionQuery.FindField('Mutter');
  if (Father.Status = cprNotFound) and not IntegerField(FatherField) then
    if FatherField = nil then Father.Status := cprFieldMissing
    else Father.Status := cprInvalid;
  if (Mother.Status = cprNotFound) and not IntegerField(MotherField) then
    if MotherField = nil then Mother.Status := cprFieldMissing
    else Mother.Status := cprInvalid;
  CandidateCount := 0;
  ScanParent(True);
  ScanParent(False);
  if CandidateCount > 1 then SortCandidates(0, CandidateCount - 1);
  if CountNumber(CurrentNumber) <> 1 then
    Exit(cssAmbiguousPerson);
  ResolveParent(Father);
  ResolveParent(Mother);
  RowCount := 0;
  SetLength(Rows, CandidateCount);
  for I := 0 to CandidateCount - 1 do
  begin
    SharedFather := Candidates[I].SharedFather and (Father.Status = cprFound);
    SharedMother := Candidates[I].SharedMother and (Mother.Status = cprFound);
    if not (SharedFather or SharedMother) then
      Continue;
    if CountNumber(Candidates[I].Number) <> 1 then
    begin
      AAmbiguousRows := True;
      Continue;
    end;
    Rows[RowCount] := Candidates[I];
    Rows[RowCount].SharedFather := SharedFather;
    Rows[RowCount].SharedMother := SharedMother;
    Inc(RowCount);
  end;
  SetLength(Rows, RowCount);
  AFather := Father.Status;
  AMother := Mother.Status;
  ASiblings := Rows;
  Result := cssAvailable;
end;

function TDataModule2.GetConfiguredChildren(ASource: TDataSource;
  out AFatherField, AMotherField: TConfiguredChildFieldStatus;
  out AChildren: TConfiguredChildren;
  out AAmbiguousRows: Boolean): TConfiguredChildrenStatus;
var
  Query, AdoptionQuery: TSQLQuery;
  NumberField, FatherField, MotherField, SurnameField, GivenField: TField;
  BirthYearField, BaptismYearField, DeathYearField, BurialYearField: TField;
  AdoptionNumberField, AdoptionFatherField, AdoptionMotherField: TField;
  CurrentNumber, Number, AdoptionFatherNumber, AdoptionMotherNumber: Int64;
  Candidates, Rows: TConfiguredChildren;
  CandidateCount, RowCount, I, ExistingIndex: Integer;
  AsFather, AsMother: Boolean;
  Directory, AdoptionTable: string;
  DataSet: TDataSet;
  T: QWord;

  function FieldStatus(Field: TField): TConfiguredChildFieldStatus;
  begin
    if Field = nil then Exit(ccfMissing);
    if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
      ftLargeint]) then Exit(ccfInvalid);
    Result := ccfAvailable;
  end;

  function IntegerField(Field: TField): Boolean;
  begin
    Result := (Field <> nil) and
      (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]);
  end;

  function SafeText(Field: TField): string;
  var
    J: Integer;
  begin
    if (Field = nil) or Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for J := 1 to Length(Result) do
        if Ord(Result[J]) > 127 then
          raise EDatabaseError.Create('Nicht-ASCII-Kindername wird nicht unterstuetzt.');
  end;

  function CountNumber(ANumber: Int64): Integer;
  var
    Q: TSQLQuery;
    F: TField;
  begin
    Result := 0;
    if ANumber <= 0 then Exit;
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      Q.SQL.Text := 'SELECT Nummer FROM ' + Table17.TableName +
        ' WHERE Nummer = :nr';
      Q.ParamByName('nr').AsLargeInt := ANumber;
      Q.Open;
      F := Q.FieldByName('Nummer');
      while not Q.EOF do
      begin
        if not F.IsNull and (F.AsLargeInt = ANumber) then Inc(Result);
        Q.Next;
      end;
    finally
      Q.Free;
    end;
  end;

  function PersonFieldList: string;
  begin
    Result := 'Nummer, Name, Vornamen';
    if FConfiguredSelectionQuery.FindField('Namex') <> nil then
      Result := Result + ', Namex';
    if FConfiguredSelectionQuery.FindField('Gebjahr') <> nil then
      Result := Result + ', Gebjahr';
    if FConfiguredSelectionQuery.FindField('Taufjahr') <> nil then
      Result := Result + ', Taufjahr';
    if FConfiguredSelectionQuery.FindField('Stjahr') <> nil then
      Result := Result + ', Stjahr';
    if FConfiguredSelectionQuery.FindField('Begjahr') <> nil then
      Result := Result + ', Begjahr';
    if FConfiguredSelectionQuery.FindField('Beruf') <> nil then
      Result := Result + ', Beruf';
    if FConfiguredSelectionQuery.FindField('Lebensort') <> nil then
      Result := Result + ', Lebensort';
    if FConfiguredSelectionQuery.FindField('Gebort') <> nil then
      Result := Result + ', Gebort';
    if FConfiguredSelectionQuery.FindField('Stort') <> nil then
      Result := Result + ', Stort';
    if AFatherField = ccfAvailable then Result := Result + ', Vater';
    if AMotherField = ccfAvailable then Result := Result + ', Mutter';
  end;

  procedure SortCandidates(ALeft, ARight: Integer);
  var
    L, R: Integer;
    Pivot: TConfiguredChild;
    SwapItem: TConfiguredChild;
  begin
    L := ALeft;
    R := ARight;
    Pivot := Candidates[(ALeft + ARight) div 2];
    repeat
      while Candidates[L].Number < Pivot.Number do Inc(L);
      while Candidates[R].Number > Pivot.Number do Dec(R);
      if L <= R then
      begin
        SwapItem := Candidates[L];
        Candidates[L] := Candidates[R];
        Candidates[R] := SwapItem;
        Inc(L);
        Dec(R);
      end;
    until L > R;
    if ALeft < R then SortCandidates(ALeft, R);
    if L < ARight then SortCandidates(L, ARight);
  end;

  procedure ScanChildren(AParentIsFather: Boolean);
  var
    Q: TSQLQuery;
    FldNummer, FldVater, FldMutter, FldName, FldVornamen, FldNamex: TField;
    FldGebjahr, FldTaufjahr, FldStjahr, FldBegjahr, FldBeruf,
      FldLebensort, FldGebort, FldStort: TField;
    RefFather, RefMother: Int64;
    HasFather, HasMother: Boolean;
    FieldList: string;
    NamexTeile: TNamexTeile;
  begin
    if AParentIsFather then
    begin
      if AFatherField <> ccfAvailable then Exit;
    end
    else
    begin
      if AMotherField <> ccfAvailable then Exit;
    end;
    FieldList := PersonFieldList;
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      if AParentIsFather then
        Q.SQL.Text := 'SELECT ' + FieldList + ' FROM ' + Table17.TableName +
          ' WHERE Vater = :nr'
      else
        Q.SQL.Text := 'SELECT ' + FieldList + ' FROM ' + Table17.TableName +
          ' WHERE Mutter = :nr';
      Q.ParamByName('nr').AsLargeInt := CurrentNumber;
      Q.Open;
      FldNummer := Q.FieldByName('Nummer');
      FldVater := Q.FindField('Vater');
      FldMutter := Q.FindField('Mutter');
      FldName := Q.FieldByName('Name');
      FldVornamen := Q.FieldByName('Vornamen');
      FldNamex := Q.FindField('Namex');
      FldGebjahr := Q.FindField('Gebjahr');
      FldTaufjahr := Q.FindField('Taufjahr');
      FldStjahr := Q.FindField('Stjahr');
      FldBegjahr := Q.FindField('Begjahr');
      FldBeruf := Q.FindField('Beruf');
      FldLebensort := Q.FindField('Lebensort');
      FldGebort := Q.FindField('Gebort');
      FldStort := Q.FindField('Stort');
      while not Q.EOF do
      begin
        if not FldNummer.IsNull then
        begin
          Number := FldNummer.AsLargeInt;
          if (Number > 0) and (Number <= High(LongInt)) then
          begin
            HasFather := (AFatherField = ccfAvailable) and (FldVater <> nil) and
              not FldVater.IsNull;
            HasMother := (AMotherField = ccfAvailable) and (FldMutter <> nil) and
              not FldMutter.IsNull;
            if HasFather then RefFather := FldVater.AsLargeInt else RefFather := 0;
            if HasMother then RefMother := FldMutter.AsLargeInt else RefMother := 0;
            AsFather := HasFather and (RefFather = CurrentNumber);
            AsMother := HasMother and (RefMother = CurrentNumber);
            if (not AParentIsFather) and AsFather then
            begin
              Q.Next;
              Continue;
            end;
            if (Number <> CurrentNumber) and (AsFather or AsMother) then
            begin
              if CandidateCount = Length(Candidates) then
                SetLength(Candidates, CandidateCount * 2 + 8);
              Candidates[CandidateCount].Number := LongInt(Number);
              Candidates[CandidateCount].Surname := SafeText(FldName);
              Candidates[CandidateCount].GivenNames := SafeText(FldVornamen);
              if FldNamex <> nil then
              begin
                ZerlegeNamex(SafeText(FldNamex), NamexTeile);
                Candidates[CandidateCount].Familienname :=
                  NamexTeile.Familienname;
              end;
              Candidates[CandidateCount].AsFather := AsFather;
              Candidates[CandidateCount].AsMother := AsMother;
              Candidates[CandidateCount].IsAdoptive := False;
              Candidates[CandidateCount].BirthYear := SafeText(FldGebjahr);
              Candidates[CandidateCount].BaptismYear := SafeText(FldTaufjahr);
              Candidates[CandidateCount].DeathYear := SafeText(FldStjahr);
              Candidates[CandidateCount].BurialYear := SafeText(FldBegjahr);
              Candidates[CandidateCount].Beruf := SafeText(FldBeruf);
              Candidates[CandidateCount].Lebensort := SafeText(FldLebensort);
              Candidates[CandidateCount].Geburtsort := SafeText(FldGebort);
              Candidates[CandidateCount].Sterbeort := SafeText(FldStort);
              Candidates[CandidateCount].PartnerNumber := 0;
              if AsFather and (RefMother <> CurrentNumber) then
                Candidates[CandidateCount].PartnerNumber := RefMother
              else if AsMother and (RefFather <> CurrentNumber) then
                Candidates[CandidateCount].PartnerNumber := RefFather;
              Inc(CandidateCount);
            end;
          end;
        end;
        Q.Next;
      end;
    finally
      Q.Free;
    end;
  end;

  procedure AppendAdoptive(ANumber, APartnerNumber: Int64);
  var
    Q: TSQLQuery;
    FldNummer, FldName, FldVornamen, FldNamex: TField;
    FldGebjahr, FldTaufjahr, FldStjahr, FldBegjahr, FldBeruf,
      FldLebensort, FldGebort, FldStort: TField;
    FieldList: string;
    Count, J: Integer;
    Row: TConfiguredChild;
    NamexTeile: TNamexTeile;
  begin
    FieldList := PersonFieldList;
    if AFatherField = ccfAvailable then
      FieldList := StringReplace(FieldList, ', Vater', '', []);
    if AMotherField = ccfAvailable then
      FieldList := StringReplace(FieldList, ', Mutter', '', []);
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      Q.SQL.Text := 'SELECT ' + FieldList + ' FROM ' + Table17.TableName +
        ' WHERE Nummer = :nr';
      Q.ParamByName('nr').AsLargeInt := ANumber;
      Q.Open;
      FldNummer := Q.FieldByName('Nummer');
      FldName := Q.FieldByName('Name');
      FldVornamen := Q.FieldByName('Vornamen');
      FldNamex := Q.FindField('Namex');
      FldGebjahr := Q.FindField('Gebjahr');
      FldTaufjahr := Q.FindField('Taufjahr');
      FldStjahr := Q.FindField('Stjahr');
      FldBegjahr := Q.FindField('Begjahr');
      FldBeruf := Q.FindField('Beruf');
      FldLebensort := Q.FindField('Lebensort');
      FldGebort := Q.FindField('Gebort');
      FldStort := Q.FindField('Stort');
      Count := 0;
      Row := Default(TConfiguredChild);
      while not Q.EOF do
      begin
        if not FldNummer.IsNull and (FldNummer.AsLargeInt = ANumber) then
        begin
          Inc(Count);
          if Count = 1 then
          begin
            Row.Number := LongInt(ANumber);
            Row.Surname := SafeText(FldName);
            Row.GivenNames := SafeText(FldVornamen);
            if FldNamex <> nil then
            begin
              ZerlegeNamex(SafeText(FldNamex), NamexTeile);
              Row.Familienname := NamexTeile.Familienname;
            end;
            Row.BirthYear := SafeText(FldGebjahr);
            Row.BaptismYear := SafeText(FldTaufjahr);
            Row.DeathYear := SafeText(FldStjahr);
            Row.BurialYear := SafeText(FldBegjahr);
            Row.Beruf := SafeText(FldBeruf);
            Row.Lebensort := SafeText(FldLebensort);
            Row.Geburtsort := SafeText(FldGebort);
            Row.Sterbeort := SafeText(FldStort);
          end;
        end;
        Q.Next;
      end;
    finally
      Q.Free;
    end;
    if Count <> 1 then Exit;
    ExistingIndex := -1;
    for J := 0 to RowCount - 1 do
      if Rows[J].Number = LongInt(ANumber) then
      begin
        ExistingIndex := J;
        Break;
      end;
    if ExistingIndex >= 0 then
      Rows[ExistingIndex].IsAdoptive := True
    else
    begin
      SetLength(Rows, RowCount + 1);
      Row.PartnerNumber := APartnerNumber;
      if Row.PartnerNumber = CurrentNumber then Row.PartnerNumber := 0;
      Row.IsAdoptive := True;
      Rows[RowCount] := Row;
      Inc(RowCount);
    end;
  end;

begin
  Candidates := nil;
  Rows := nil;
  Result := ccsUnavailable;
  AFatherField := ccfMissing;
  AMotherField := ccfMissing;
  AChildren := nil;
  AAmbiguousRows := False;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then Exit;
  if DataSet.IsEmpty then Exit(ccsNoPerson);
  NumberField := DataSet.FieldByName('Nummer');
  if NumberField.IsNull then Exit(ccsInvalidPerson);
  CurrentNumber := NumberField.AsLargeInt;
  if (CurrentNumber <= 0) or (CurrentNumber > High(LongInt)) then
    Exit(ccsInvalidPerson);
  if ConfiguredDerivedCachesCurrent and FChildrenCacheValid and
     (FChildrenCachePerson = LongInt(CurrentNumber)) then
  begin
    AFatherField := FChildrenCacheFather;
    AMotherField := FChildrenCacheMother;
    AChildren := FChildrenCacheChildren;
    AAmbiguousRows := FChildrenCacheAmbiguous;
    Exit(FChildrenCacheStatus);
  end;
  T := GetTickCount64;
  AHW52ProfilLog('        Children: start');
  FatherField := FConfiguredSelectionQuery.FindField('Vater');
  MotherField := FConfiguredSelectionQuery.FindField('Mutter');
  AFatherField := FieldStatus(FatherField);
  AMotherField := FieldStatus(MotherField);
  CandidateCount := 0;
  ScanChildren(True);
  ScanChildren(False);
  if CandidateCount > 1 then SortCandidates(0, CandidateCount - 1);
  AHW52ProfilMark('        Children: WHERE-Scan', T);
  if CountNumber(CurrentNumber) <> 1 then Exit(ccsAmbiguousPerson);
  RowCount := 0;
  SetLength(Rows, CandidateCount);
  for I := 0 to CandidateCount - 1 do
    if CountNumber(Candidates[I].Number) <> 1 then
      AAmbiguousRows := True
    else
    begin
      Rows[RowCount] := Candidates[I];
      Inc(RowCount);
    end;

  Directory := ReadOnlyPersonSelectionDirectory;
  AdoptionTable := '';
  if Directory <> '' then
    AdoptionTable := ResolveTenantTableName(Directory, 'adp.DB', False);
  if AdoptionTable <> '' then
  begin
    AdoptionQuery := TSQLQuery.Create(Self);
    try
      AdoptionQuery.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      AdoptionQuery.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      AdoptionQuery.ReadOnly := True;
      AdoptionQuery.SQL.Text := 'SELECT * FROM ' + AdoptionTable;
      AdoptionQuery.Open;
      AdoptionNumberField := AdoptionQuery.FindField('Nummer');
      AdoptionFatherField := AdoptionQuery.FindField('Av');
      AdoptionMotherField := AdoptionQuery.FindField('Am');
      if IntegerField(AdoptionNumberField) and
         IntegerField(AdoptionFatherField) and
         IntegerField(AdoptionMotherField) then
      begin
        while not AdoptionQuery.EOF do
        begin
          if not AdoptionNumberField.IsNull then
          begin
            Number := AdoptionNumberField.AsLargeInt;
            AdoptionFatherNumber := 0;
            AdoptionMotherNumber := 0;
            if not AdoptionFatherField.IsNull then
              AdoptionFatherNumber := AdoptionFatherField.AsLargeInt;
            if not AdoptionMotherField.IsNull then
              AdoptionMotherNumber := AdoptionMotherField.AsLargeInt;
            if (Number > 0) and (Number <= High(LongInt)) and
               (Number <> CurrentNumber) and
               ((AdoptionFatherNumber = CurrentNumber) or
                (AdoptionMotherNumber = CurrentNumber)) then
            begin
              if AdoptionFatherNumber = CurrentNumber then
                AppendAdoptive(Number, AdoptionMotherNumber)
              else
                AppendAdoptive(Number, AdoptionFatherNumber);
            end;
          end;
          AdoptionQuery.Next;
        end;
      end;
    finally
      AdoptionQuery.Free;
    end;
  end;

  SetLength(Rows, RowCount);
  AChildren := Rows;
  Result := ccsAvailable;
  FChildrenCachePerson := LongInt(CurrentNumber);
  FChildrenCacheFather := AFatherField;
  FChildrenCacheMother := AMotherField;
  FChildrenCacheChildren := AChildren;
  FChildrenCacheAmbiguous := AAmbiguousRows;
  FChildrenCacheStatus := Result;
  FChildrenCacheValid := True;
end;

function TDataModule2.GetConfiguredPartnerships(ASource: TDataSource;
  out APartnerships: TConfiguredPartnerships): TConfiguredPartnershipStatus;
var
  Query: TSQLQuery;
  People: TConfiguredPersonMap;
  Person: TConfiguredParentInfo;
  Rows: TConfiguredPartnerships;
  NumberField, SurnameField, GivenField, OwnerField, RecordNumberField,
    PartnerField,
    KindField, YearField, CivilYearField, BirthYearField,
    BaptismYearField, DeathDayField, DeathMonthField, DeathYearField,
    BurialDayField, BurialMonthField, BurialYearField: TField;
  CurrentNumber, Number, RecordNumber: Int64;
  Count, QueryRow: Integer;
  DataSet: TDataSet;
  T: QWord;

  function IntegerField(Field: TField): Boolean;
  begin
    Result := (Field <> nil) and
      (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]);
  end;

  function SafeText(Field: TField): string;
  var
    I: Integer;
  begin
    if Field = nil then Exit('');
    if not (Field.DataType in [ftString, ftFixedChar, ftWideString,
      ftFixedWideChar]) then
      raise EDatabaseError.Create('Nicht unterstuetztes Textfeld in Partnerschaft.');
    if Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          raise EDatabaseError.Create('Nicht-ASCII-Text in Partnerschaft wird nicht unterstuetzt.');
  end;

  function PartnerFieldList: string;
  begin
    Result := 'Nummer, Name, Vornamen';
    if FConfiguredSelectionQuery.FindField('Namex') <> nil then
      Result := Result + ', Namex';
    if FConfiguredSelectionQuery.FindField('Beruf') <> nil then
      Result := Result + ', Beruf';
    if FConfiguredSelectionQuery.FindField('Lebensort') <> nil then
      Result := Result + ', Lebensort';
    if FConfiguredSelectionQuery.FindField('Gebort') <> nil then
      Result := Result + ', Gebort';
    if FConfiguredSelectionQuery.FindField('Stort') <> nil then
      Result := Result + ', Stort';
    if FConfiguredSelectionQuery.FindField('Gebjahr') <> nil then
      Result := Result + ', Gebjahr';
    if FConfiguredSelectionQuery.FindField('Taufjahr') <> nil then
      Result := Result + ', Taufjahr';
    if FConfiguredSelectionQuery.FindField('Sttag') <> nil then
      Result := Result + ', Sttag';
    if FConfiguredSelectionQuery.FindField('Stmonat') <> nil then
      Result := Result + ', Stmonat';
    if FConfiguredSelectionQuery.FindField('Stjahr') <> nil then
      Result := Result + ', Stjahr';
    if FConfiguredSelectionQuery.FindField('Begtag') <> nil then
      Result := Result + ', Begtag';
    if FConfiguredSelectionQuery.FindField('Begmonat') <> nil then
      Result := Result + ', Begmonat';
    if FConfiguredSelectionQuery.FindField('Begjahr') <> nil then
      Result := Result + ', Begjahr';
  end;

  function CurrentPersonIsUnique: Boolean;
  var
    Q: TSQLQuery;
    F: TField;
    Hits: Integer;
  begin
    Result := False;
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      Q.SQL.Text := 'SELECT Nummer FROM ' + Table17.TableName +
        ' WHERE Nummer = :nr';
      Q.ParamByName('nr').AsLargeInt := CurrentNumber;
      Q.Open;
      F := Q.FieldByName('Nummer');
      Hits := 0;
      while not Q.EOF do
      begin
        if not F.IsNull and (F.AsLargeInt = CurrentNumber) then Inc(Hits);
        Q.Next;
      end;
      Result := Hits = 1;
    finally
      Q.Free;
    end;
  end;

  procedure ResolvePartner(APartnerNumber: Int64);
  var
    Q: TSQLQuery;
    FldNummer, FldName, FldVornamen, FldNamex, FldBeruf, FldLebensort,
      FldGebort, FldStort: TField;
    FldBirthYear, FldBaptismYear, FldDeathDay, FldDeathMonth,
      FldDeathYear, FldBurialDay, FldBurialMonth, FldBurialYear: TField;
    Hits: Integer;
      NamexTeile: TNamexTeile;
  begin
    if People.ContainsKey(LongInt(APartnerNumber)) then Exit;
    Q := TSQLQuery.Create(Self);
    try
      Q.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Q.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Q.ReadOnly := True;
      Q.SQL.Text := 'SELECT ' + PartnerFieldList + ' FROM ' + Table17.TableName +
        ' WHERE Nummer = :nr';
      Q.ParamByName('nr').AsLargeInt := APartnerNumber;
      Q.Open;
      FldNummer := Q.FieldByName('Nummer');
      FldName := Q.FieldByName('Name');
      FldVornamen := Q.FieldByName('Vornamen');
      FldNamex := Q.FindField('Namex');
      FldBeruf := Q.FindField('Beruf');
      FldLebensort := Q.FindField('Lebensort');
      FldGebort := Q.FindField('Gebort');
      FldStort := Q.FindField('Stort');
      FldBirthYear := Q.FindField('Gebjahr');
      FldBaptismYear := Q.FindField('Taufjahr');
      FldDeathDay := Q.FindField('Sttag');
      FldDeathMonth := Q.FindField('Stmonat');
      FldDeathYear := Q.FindField('Stjahr');
      FldBurialDay := Q.FindField('Begtag');
      FldBurialMonth := Q.FindField('Begmonat');
      FldBurialYear := Q.FindField('Begjahr');
      Hits := 0;
      Person := Default(TConfiguredParentInfo);
      while not Q.EOF do
      begin
        if not FldNummer.IsNull and (FldNummer.AsLargeInt = APartnerNumber) then
        begin
          Inc(Hits);
          if Hits = 1 then
          begin
            Person.Status := cprFound;
            Person.Surname := SafeText(FldName);
            Person.GivenNames := SafeText(FldVornamen);
            if FldNamex <> nil then
            begin
              ZerlegeNamex(SafeText(FldNamex), NamexTeile);
              Person.Familienname := NamexTeile.Familienname;
            end;
            Person.Beruf := SafeText(FldBeruf);
            Person.Lebensort := SafeText(FldLebensort);
            Person.Geburtsort := SafeText(FldGebort);
            Person.Sterbeort := SafeText(FldStort);
            Person.BirthYear := SafeText(FldBirthYear);
            Person.BaptismYear := SafeText(FldBaptismYear);
            Person.DeathYear := SafeText(FldDeathYear);
            Person.BurialYear := SafeText(FldBurialYear);
            Person.HasDeathEvent := (SafeText(FldDeathDay) <> '') or
              (SafeText(FldDeathMonth) <> '') or (Person.DeathYear <> '');
            Person.HasBurialEvent := (SafeText(FldBurialDay) <> '') or
              (SafeText(FldBurialMonth) <> '') or (Person.BurialYear <> '');
          end;
        end;
        Q.Next;
      end;
      if Hits = 0 then
      begin
        Person := Default(TConfiguredParentInfo);
        Person.Status := cprNotFound;
      end
      else if Hits > 1 then
      begin
        Person := Default(TConfiguredParentInfo);
        Person.Status := cprAmbiguous;
      end;
    finally
      Q.Free;
    end;
    People.Add(LongInt(APartnerNumber), Person);
  end;

begin
  APartnerships := nil;
  Result := cpsUnavailable;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then Exit;
  if DataSet.IsEmpty then Exit(cpsNoPerson);
  NumberField := DataSet.FieldByName('Nummer');
  if NumberField.IsNull then Exit(cpsInvalidPerson);
  CurrentNumber := NumberField.AsLargeInt;
  if (CurrentNumber <= 0) or (CurrentNumber > High(LongInt)) then
    Exit(cpsInvalidPerson);
  if ConfiguredDerivedCachesCurrent and FPartnershipCacheValid and
     (FPartnershipCachePerson = LongInt(CurrentNumber)) then
  begin
    APartnerships := FPartnershipCacheRows;
    Exit(FPartnershipCacheStatus);
  end;
  People := TConfiguredPersonMap.Create;
  try
    if not CurrentPersonIsUnique then Exit(cpsAmbiguousPerson);
    Query := TSQLQuery.Create(Self);
    try
      Query.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Query.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Query.ReadOnly := True;
      Query.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
      T := GetTickCount64;
      Query.Open;
      OwnerField := Query.FindField('Nummer');
      if not IntegerField(OwnerField) then Exit(cpsInvalidTable);
      RecordNumberField := Query.FindField('Numr');
      if not IntegerField(RecordNumberField) then Exit(cpsInvalidTable);
      PartnerField := Query.FindField('Epnum');
      KindField := Query.FindField('Verbind');
      YearField := Query.FindField('Hjahr');
      CivilYearField := Query.FindField('Sajahr');
      Count := 0;
      QueryRow := 0;
      Rows := nil;
      while not Query.EOF do
      begin
        Inc(QueryRow);
        if (QueryRow and 2047) = 0 then
          AHW52Pump;
        if not OwnerField.IsNull and (OwnerField.AsLargeInt = CurrentNumber) then
        begin
          if RecordNumberField.IsNull then Exit(cpsInvalidTable);
          RecordNumber := RecordNumberField.AsLargeInt;
          if (RecordNumber <= 0) or (RecordNumber > High(LongInt)) then
            Exit(cpsInvalidTable);
          if Count = Length(Rows) then SetLength(Rows, Count * 2 + 8);
          Rows[Count] := Default(TConfiguredPartnership);
          Rows[Count].RecordNumber := LongInt(RecordNumber);
          Rows[Count].KindAvailable := KindField <> nil;
          Rows[Count].YearAvailable := YearField <> nil;
          Rows[Count].CivilYearAvailable := CivilYearField <> nil;
          Rows[Count].Kind := SafeText(KindField);
          Rows[Count].Year := SafeText(YearField);
          Rows[Count].CivilYear := SafeText(CivilYearField);
          if PartnerField = nil then
            Rows[Count].PartnerStatus := cprFieldMissing
          else if not IntegerField(PartnerField) then
            Rows[Count].PartnerStatus := cprInvalid
          else if PartnerField.IsNull or (PartnerField.AsLargeInt = 0) then
            Rows[Count].PartnerStatus := cprNotEntered
          else
          begin
            Number := PartnerField.AsLargeInt;
            if (Number < 0) or (Number > High(LongInt)) or
               (Number = CurrentNumber) then
              Rows[Count].PartnerStatus := cprInvalid
            else
            begin
              Rows[Count].PartnerNumber := LongInt(Number);
              Rows[Count].PartnerStatus := cprNotFound;
            end;
          end;
          Inc(Count);
        end;
        Query.Next;
      end;
      AHW52ProfilMark('        Partnerships: MRG rows loop', T);
      SetLength(Rows, Count);
    finally
      Query.Free;
    end;
    for QueryRow := 0 to High(Rows) do
      if (Rows[QueryRow].PartnerNumber > 0) and
         (Rows[QueryRow].PartnerStatus = cprNotFound) then
        ResolvePartner(Rows[QueryRow].PartnerNumber);
    for QueryRow := 0 to High(Rows) do
      if (Rows[QueryRow].PartnerNumber > 0) and
         People.TryGetValue(Rows[QueryRow].PartnerNumber, Person) then
      begin
        Rows[QueryRow].PartnerStatus := Person.Status;
        Rows[QueryRow].Surname := Person.Surname;
        Rows[QueryRow].GivenNames := Person.GivenNames;
        Rows[QueryRow].Familienname := Person.Familienname;
        Rows[QueryRow].Beruf := Person.Beruf;
        Rows[QueryRow].Lebensort := Person.Lebensort;
        Rows[QueryRow].Geburtsort := Person.Geburtsort;
        Rows[QueryRow].Sterbeort := Person.Sterbeort;
        Rows[QueryRow].PartnerBirthYear := Person.BirthYear;
        Rows[QueryRow].PartnerBaptismYear := Person.BaptismYear;
        Rows[QueryRow].PartnerDeathYear := Person.DeathYear;
        Rows[QueryRow].PartnerBurialYear := Person.BurialYear;
        Rows[QueryRow].PartnerHasDeathEvent := Person.HasDeathEvent;
        Rows[QueryRow].PartnerHasBurialEvent := Person.HasBurialEvent;
      end;
    APartnerships := Rows;
    Result := cpsAvailable;
    FPartnershipCachePerson := LongInt(CurrentNumber);
    FPartnershipCacheRows := Rows;
    FPartnershipCacheStatus := Result;
    FPartnershipCacheValid := True;
  finally
    People.Free;
  end;
end;

function TDataModule2.GetConfiguredRelatives(ASource: TDataSource;
  AMale: Boolean; out ARows: TConfiguredRelativeRows): TConfiguredParentResult;
var
  Query: TSQLQuery;
  Nodes: TConfiguredRelativeNodeMap;
  Node, Current, ParentNode: TConfiguredRelativeNode;
  NumberField, SurnameField, GivenField, NamexField, FatherField, MotherField,
    BirthYearField, BaptismYearField, DeathYearField, BurialYearField,
    ProfessionField, ResidenceField, BirthPlaceField, DeathPlaceField,
    GenderField: TField;
  CurrentNumber: LongInt;
  RowCount: Integer;
  DataSet: TDataSet;
  NamexTeile: TNamexTeile;

  function RelativeText(Field: TField): string;
  var
    I: Integer;
  begin
    Result := '';
    if (Field = nil) or Field.IsNull then Exit;
    if not (Field.DataType in [ftString, ftFixedChar, ftWideString,
      ftFixedWideChar]) then Exit;
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then Exit('');
  end;

  function RelativeNumber(Field: TField): LongInt;
  var
    Value: Int64;
  begin
    Result := 0;
    if (Field = nil) or Field.IsNull then Exit;
    if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
      ftLargeint]) then Exit;
    Value := Field.AsLargeInt;
    if (Value > 0) and (Value <= High(LongInt)) then Result := LongInt(Value);
  end;

  function RelativeGender(Field: TField): Char;
  var
    S: string;
  begin
    Result := #0;
    if (Field = nil) or Field.IsNull then Exit;
    if not (Field.DataType in [ftString, ftFixedChar, ftWideString,
      ftFixedWideChar]) then Exit;
    S := LowerCase(Trim(Field.AsString));
    if S = '' then Exit;
    case S[1] of
      'm': Result := 'M';
      'w', 'f': Result := 'W';
    end;
  end;

  function YearColumn(const ANode: TConfiguredRelativeNode): string;
  var
    Name, BirthYear, DeathYear, Profession, Place: string;
  begin
    ErzeugePersonenKursbezeichnung(ANode.Surname, ANode.GivenNames,
      ANode.Familienname, ANode.BirthYear, ANode.BaptismYear,
      ANode.DeathYear, ANode.BurialYear, ANode.Beruf, ANode.Lebensort,
      ANode.Sterbeort, ANode.Geburtsort, Name, BirthYear, DeathYear,
      Profession, Place);
    Result := BirthYear;
  end;

  function DeathColumn(const ANode: TConfiguredRelativeNode): string;
  var
    Name, BirthYear, DeathYear, Profession, Place: string;
  begin
    ErzeugePersonenKursbezeichnung(ANode.Surname, ANode.GivenNames,
      ANode.Familienname, ANode.BirthYear, ANode.BaptismYear,
      ANode.DeathYear, ANode.BurialYear, ANode.Beruf, ANode.Lebensort,
      ANode.Sterbeort, ANode.Geburtsort, Name, BirthYear, DeathYear,
      Profession, Place);
    Result := DeathYear;
  end;

  function FullName(const ANode: TConfiguredRelativeNode): string;
  var
    BirthYear, DeathYear, Profession, Place, BerufOrt: string;
  begin
    ErzeugePersonenKursbezeichnung(ANode.Surname, ANode.GivenNames,
      ANode.Familienname, ANode.BirthYear, ANode.BaptismYear,
      ANode.DeathYear, ANode.BurialYear, ANode.Beruf, ANode.Lebensort,
      ANode.Sterbeort, ANode.Geburtsort, Result, BirthYear, DeathYear,
      Profession, Place);
    BerufOrt := PersonenBerufOrt(Profession, Place);
    if BerufOrt <> '' then Result := Result + ' ' + BerufOrt;
  end;

  function MatchesGender(const ANode: TConfiguredRelativeNode): Boolean;
  begin
    if ANode.Gender = #0 then Exit(True);
    if AMale then Result := ANode.Gender = 'M'
    else Result := ANode.Gender = 'W';
  end;

  procedure AddNumber(var AList: TConfiguredRelativeNumbers;
    var ASeen: specialize TDictionary<LongInt, Boolean>; ANumber: LongInt);
  begin
    if (ANumber <= 0) or ASeen.ContainsKey(ANumber) then Exit;
    ASeen.Add(ANumber, True);
    SetLength(AList, Length(AList) + 1);
    AList[High(AList)] := ANumber;
  end;

  procedure SortNumbers(var AList: TConfiguredRelativeNumbers);
  var
    I, J: Integer;
    V: LongInt;
  begin
    for I := 1 to High(AList) do
    begin
      V := AList[I];
      J := I - 1;
      while (J >= 0) and (AList[J] > V) do
      begin
        AList[J + 1] := AList[J];
        Dec(J);
      end;
      AList[J + 1] := V;
    end;
  end;

  procedure AppendPerson(const ANode: TConfiguredRelativeNode);
  begin
    SetLength(ARows, RowCount + 1);
    ARows[RowCount].Number := ANode.Number;
    ARows[RowCount].Column0 := IntToStr(ANode.Number);
    ARows[RowCount].Column1 := FullName(ANode);
    ARows[RowCount].Column2 := YearColumn(ANode);
    ARows[RowCount].Column3 := DeathColumn(ANode);
    ARows[RowCount].IsPerson := True;
    Inc(RowCount);
  end;

  procedure AppendSection(const ATitle: string);
  begin
    SetLength(ARows, RowCount + 1);
    ARows[RowCount].Number := 0;
    ARows[RowCount].Column0 := '';
    ARows[RowCount].Column1 := ATitle;
    ARows[RowCount].Column2 := '';
    ARows[RowCount].Column3 := '';
    ARows[RowCount].IsPerson := False;
    Inc(RowCount);
  end;

  function SharedParent(const A, B: TConfiguredRelativeNode): Boolean;
  begin
    Result := ((A.Father > 0) and (A.Father = B.Father)) or
      ((A.Mother > 0) and (A.Mother = B.Mother));
  end;

var
  Siblings, ParentSiblings, Nephews, Cousins: TConfiguredRelativeNumbers;
  Seen: specialize TDictionary<LongInt, Boolean>;
  ParentNumbers: array[0..1] of LongInt;
  I: Integer;
  Candidate: TConfiguredRelativeNode;
  Sibling, ParentSib: LongInt;
begin
  ARows := nil;
  Result := cprUnavailable;
  if not ResolveConfiguredSelectionDataSet(ASource, DataSet) then Exit;
  if DataSet.IsEmpty then Exit(cprNoPerson);
  NumberField := DataSet.FieldByName('Nummer');
  if NumberField.IsNull or (NumberField.AsLargeInt <= 0) or
     (NumberField.AsLargeInt > High(LongInt)) then Exit(cprInvalid);
  CurrentNumber := LongInt(NumberField.AsLargeInt);
  Nodes := TConfiguredRelativeNodeMap.Create;
  try
    Query := TSQLQuery.Create(Self);
    try
      Query.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Query.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Query.ReadOnly := True;
      Query.SQL.Assign(FConfiguredSelectionQuery.SQL);
      Query.Open;
      NumberField := Query.FindField('Nummer');
      SurnameField := Query.FindField('Name');
      GivenField := Query.FindField('Vornamen');
      NamexField := Query.FindField('Namex');
      ProfessionField := Query.FindField('Beruf');
      ResidenceField := Query.FindField('Lebensort');
      BirthPlaceField := Query.FindField('Gebort');
      DeathPlaceField := Query.FindField('Stort');
      FatherField := Query.FindField('Vater');
      MotherField := Query.FindField('Mutter');
      BirthYearField := Query.FindField('Gebjahr');
      BaptismYearField := Query.FindField('Taufjahr');
      DeathYearField := Query.FindField('Stjahr');
      BurialYearField := Query.FindField('Begjahr');
      GenderField := Query.FindField('Geschlecht');
      if NumberField = nil then Exit(cprInvalid);
      while not Query.EOF do
      begin
        Node := Default(TConfiguredRelativeNode);
        Node.Number := RelativeNumber(NumberField);
        if Node.Number > 0 then
        begin
          if Nodes.TryGetValue(Node.Number, Current) then
          begin
            Current.Ambiguous := True;
            Current.Surname := '';
            Current.GivenNames := '';
            Current.Familienname := '';
            Current.Beruf := '';
            Current.Lebensort := '';
            Current.Geburtsort := '';
            Current.Sterbeort := '';
            Current.BirthYear := '';
            Current.BaptismYear := '';
            Current.DeathYear := '';
            Current.BurialYear := '';
            Nodes.Items[Node.Number] := Current;
          end
          else
          begin
            Node.Surname := RelativeText(SurnameField);
            Node.GivenNames := RelativeText(GivenField);
            if NamexField <> nil then
            begin
              ZerlegeNamex(RelativeText(NamexField), NamexTeile);
              Node.Familienname := NamexTeile.Familienname;
            end;
            Node.Beruf := RelativeText(ProfessionField);
            Node.Lebensort := RelativeText(ResidenceField);
            Node.Geburtsort := RelativeText(BirthPlaceField);
            Node.Sterbeort := RelativeText(DeathPlaceField);
            Node.BirthYear := RelativeText(BirthYearField);
            Node.BaptismYear := RelativeText(BaptismYearField);
            Node.DeathYear := RelativeText(DeathYearField);
            Node.BurialYear := RelativeText(BurialYearField);
            Node.Father := RelativeNumber(FatherField);
            Node.Mother := RelativeNumber(MotherField);
            Node.Gender := RelativeGender(GenderField);
            Nodes.Add(Node.Number, Node);
          end;
        end;
        Query.Next;
      end;
    finally
      Query.Free;
    end;
    if not Nodes.TryGetValue(CurrentNumber, Current) then Exit(cprNotFound);
    if Current.Ambiguous then Exit(cprAmbiguous);
    if Current.Father = CurrentNumber then Current.Father := 0;
    if Current.Mother = CurrentNumber then Current.Mother := 0;

    Siblings := nil;
    ParentSiblings := nil;
    Nephews := nil;
    Cousins := nil;
    Seen := specialize TDictionary<LongInt, Boolean>.Create;
    try
      for Candidate in Nodes.Values do
      begin
        if (Candidate.Number = CurrentNumber) or Candidate.Ambiguous then Continue;
        if SharedParent(Current, Candidate) then
          AddNumber(Siblings, Seen, Candidate.Number);
      end;
      SortNumbers(Siblings);

      Seen.Clear;
      ParentNumbers[0] := Current.Father;
      ParentNumbers[1] := Current.Mother;
      for I := 0 to 1 do
      begin
        if (ParentNumbers[I] <= 0) or (ParentNumbers[I] = CurrentNumber) then Continue;
        if not Nodes.TryGetValue(ParentNumbers[I], ParentNode) then Continue;
        if ParentNode.Ambiguous then Continue;
        if ParentNode.Father = ParentNode.Number then ParentNode.Father := 0;
        if ParentNode.Mother = ParentNode.Number then ParentNode.Mother := 0;
        for Candidate in Nodes.Values do
        begin
          if (Candidate.Number = CurrentNumber) or
             (Candidate.Number = Current.Father) or
             (Candidate.Number = Current.Mother) or
             Candidate.Ambiguous then Continue;
          if SharedParent(ParentNode, Candidate) and MatchesGender(Candidate) then
            AddNumber(ParentSiblings, Seen, Candidate.Number);
        end;
      end;
      SortNumbers(ParentSiblings);

      Seen.Clear;
      for I := 0 to High(Siblings) do
      begin
        Sibling := Siblings[I];
        for Candidate in Nodes.Values do
        begin
          if (Candidate.Number = CurrentNumber) or Candidate.Ambiguous then Continue;
          if ((Candidate.Father = Sibling) or (Candidate.Mother = Sibling)) and
             MatchesGender(Candidate) then
            AddNumber(Nephews, Seen, Candidate.Number);
        end;
      end;
      SortNumbers(Nephews);

      Seen.Clear;
      for I := 0 to High(ParentSiblings) do
      begin
        ParentSib := ParentSiblings[I];
        for Candidate in Nodes.Values do
        begin
          if (Candidate.Number = CurrentNumber) or Candidate.Ambiguous then Continue;
          if ((Candidate.Father = ParentSib) or (Candidate.Mother = ParentSib)) and
             MatchesGender(Candidate) then
            AddNumber(Cousins, Seen, Candidate.Number);
        end;
      end;
      SortNumbers(Cousins);
    finally
      Seen.Free;
    end;

    RowCount := 0;
    SetLength(ARows, 1);
    ARows[0].Number := Current.Number;
    ARows[0].Column0 := IntToStr(Current.Number);
    if AMale then
      ARows[0].Column1 := 'Vetter(n) von ' + FullName(Current)
    else
      ARows[0].Column1 := 'Base(n) von ' + FullName(Current);
    ARows[0].Column2 := YearColumn(Current);
    ARows[0].Column3 := DeathColumn(Current);
    ARows[0].IsPerson := True;
    RowCount := 1;

    if AMale then AppendSection('Onkel:') else AppendSection('Tante(n):');
    for I := 0 to High(ParentSiblings) do
      if Nodes.TryGetValue(ParentSiblings[I], Node) then AppendPerson(Node);
    if Length(Nephews) > 0 then
    begin
      if AMale then AppendSection('Neffe(n):') else AppendSection('Nichte(n):');
      for I := 0 to High(Nephews) do
        if Nodes.TryGetValue(Nephews[I], Node) then AppendPerson(Node);
    end;
    if Length(Cousins) > 0 then
    begin
      if AMale then AppendSection('Cousin(s):') else AppendSection('Cousine(n):');
      for I := 0 to High(Cousins) do
        if Nodes.TryGetValue(Cousins[I], Node) then AppendPerson(Node);
    end;
    Result := cprFound;
  finally
    Nodes.Free;
  end;
end;

procedure TDataModule2.ReadConfiguredGraphicSnapshot(
  ASource: TDataSource; out APeople: TAHW52GraphicPeople;
  out AMarriages: TAHW52GraphicMarriages);
var
  PeopleQuery, MarriageQuery: TSQLQuery;
  NumberField, OwnerField, PartnerField: TField;
  Seen: specialize TDictionary<LongInt, Boolean>;
  Person: TAHW52GraphicPerson;
  Marriage: TAHW52GraphicMarriage;
  Number, Father, Mother, OwnerNumberValue, Partner: Int64;
  PersonCount, MarriageCount, PersonCapacity, MarriageCapacity: SizeInt;

  function IntegerValue(AQuery: TDataSet; const AFieldName: string;
    ARequired: Boolean): Int64;
  var
    Field: TField;
  begin
    Field := AQuery.FindField(AFieldName);
    if Field = nil then
    begin
      if ARequired then
        raise EDatabaseError.CreateFmt(
          'Das Grafikdatenfeld "%s" fehlt im Mandanten.', [AFieldName]);
      Exit(0);
    end;
    if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
      ftLargeint]) then
      raise EDatabaseError.CreateFmt(
        'Das Grafikdatenfeld "%s" hat keinen Ganzzahltyp.', [AFieldName]);
    if Field.IsNull then Exit(0);
    Result := Field.AsLargeInt;
  end;

  function TextValue(AQuery: TDataSet; const AFieldName: string): string;
  var
    Field: TField;
    I: Integer;
  begin
    Field := AQuery.FindField(AFieldName);
    if (Field = nil) or Field.IsNull then Exit('');
    if not (Field.DataType in [ftString, ftFixedChar, ftWideString,
      ftFixedWideChar, ftMemo, ftWideMemo]) then
      raise EDatabaseError.CreateFmt(
        'Das Grafikdatenfeld "%s" hat keinen Texttyp.', [AFieldName]);
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and
       (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          raise EDatabaseError.CreateFmt(
            'Nicht-UTF-8-Text im Grafikdatenfeld "%s" wird nicht unterstützt.',
            [AFieldName]);
  end;

  procedure ReadEvent(AQuery: TDataSet; const ATag, AMonth, AYear, APlace: string;
    out AEvent: TAHW52GraphicEvent);
  begin
    AEvent.Day := TextValue(AQuery, ATag);
    AEvent.Month := TextValue(AQuery, AMonth);
    AEvent.Year := TextValue(AQuery, AYear);
    AEvent.Place := TextValue(AQuery, APlace);
  end;

begin
  APeople := nil;
  AMarriages := nil;
  if not IsConfiguredPersonSelection(ASource) then
    raise EDatabaseError.Create(
      'Grafikdaten sind nur für die aktive, schreibgeschützte Mandantenauswahl verfügbar.');
  if (ActiveConfiguredBrowseDataSet = nil) or
     ActiveConfiguredBrowseDataSet.IsEmpty then
    raise EDatabaseError.Create('Es ist keine Person für die Grafik ausgewählt.');

  PeopleQuery := TSQLQuery.Create(Self);
  MarriageQuery := TSQLQuery.Create(Self);
  Seen := specialize TDictionary<LongInt, Boolean>.Create;
  try
    PeopleQuery.SQLConnection := FParadoxConnection;
    PeopleQuery.SQLTransaction := FParadoxTransaction;
    PeopleQuery.ReadOnly := True;
    PeopleQuery.SQL.Assign(FConfiguredSelectionQuery.SQL);
    PeopleQuery.Open;
    NumberField := PeopleQuery.FindField('Nummer');
    if NumberField = nil then
      raise EDatabaseError.Create('Das Grafikdatenfeld "Nummer" fehlt.');
    PersonCapacity := 0;
    PersonCount := 0;
    while not PeopleQuery.EOF do
    begin
      Number := IntegerValue(PeopleQuery, 'Nummer', True);
      if (Number <= 0) or (Number > High(LongInt)) then
        raise EDatabaseError.Create('Ungültige Personennummer in Grafikdaten.');
      if Seen.ContainsKey(LongInt(Number)) then
        raise EDatabaseError.CreateFmt(
          'Die Personennummer %d ist im Mandanten nicht eindeutig.', [Number]);
      Seen.Add(LongInt(Number), True);
      Father := IntegerValue(PeopleQuery, 'Vater', False);
      Mother := IntegerValue(PeopleQuery, 'Mutter', False);
      if (Father < 0) or (Father > High(LongInt)) or
         (Mother < 0) or (Mother > High(LongInt)) then
        raise EDatabaseError.CreateFmt(
          'Ungültige Elternreferenz bei Person %d.', [Number]);
      Person := Default(TAHW52GraphicPerson);
      Person.Number := Number;
      Person.Father := Father;
      Person.Mother := Mother;
      Person.Surname := TextValue(PeopleQuery, 'Name');
      Person.GivenNames := TextValue(PeopleQuery, 'Vornamen');
      Person.Gender := TextValue(PeopleQuery, 'Geschlecht');
      Person.ID := TextValue(PeopleQuery, 'IDNR');
      Person.Religion := TextValue(PeopleQuery, 'Religion');
      Person.Profession := TextValue(PeopleQuery, 'Beruf');
      Person.HouseName := TextValue(PeopleQuery, 'Hausname');
      ReadEvent(PeopleQuery, 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
        Person.Birth);
      ReadEvent(PeopleQuery, 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort',
        Person.Baptism);
      ReadEvent(PeopleQuery, 'Sttag', 'Stmonat', 'Stjahr', 'Stort',
        Person.Death);
      ReadEvent(PeopleQuery, 'Begtag', 'Begmonat', 'Begjahr', 'Begort',
        Person.Burial);
      if PersonCount = PersonCapacity then
      begin
        PersonCapacity := PersonCapacity * 2 + 128;
        SetLength(APeople, PersonCapacity);
      end;
      APeople[PersonCount] := Person;
      Inc(PersonCount);
      PeopleQuery.Next;
    end;
    SetLength(APeople, PersonCount);
    if PersonCount = 0 then
      raise EDatabaseError.Create('Der Mandant enthält keine Personendaten.');
    for Number := 0 to PersonCount - 1 do
    begin
      Person := APeople[Number];
      if (Person.Father = Person.Number) or
         (Person.Mother = Person.Number) then
        raise EDatabaseError.CreateFmt(
          'Person %d ist als eigener Elternteil eingetragen.', [Person.Number]);
      if (Person.Father > 0) and not Seen.ContainsKey(Person.Father) then
        raise EDatabaseError.CreateFmt(
          'Der Vater %d von Person %d fehlt im Mandanten.',
          [Person.Father, Person.Number]);
      if (Person.Mother > 0) and not Seen.ContainsKey(Person.Mother) then
        raise EDatabaseError.CreateFmt(
          'Die Mutter %d von Person %d fehlt im Mandanten.',
          [Person.Mother, Person.Number]);
    end;

    if (Table5 = nil) or (Trim(Table5.TableName) = '') then
      raise EDatabaseError.Create('Die Partnerschaftstabelle ist nicht konfiguriert.');
    MarriageQuery.SQLConnection := FParadoxConnection;
    MarriageQuery.SQLTransaction := FParadoxTransaction;
    MarriageQuery.ReadOnly := True;
    MarriageQuery.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
    MarriageQuery.Open;
    OwnerField := MarriageQuery.FindField('Nummer');
    PartnerField := MarriageQuery.FindField('Epnum');
    if OwnerField = nil then
      raise EDatabaseError.Create('Das Partnerschaftsfeld "Nummer" fehlt.');
    if PartnerField = nil then
      raise EDatabaseError.Create('Das Partnerschaftsfeld "Epnum" fehlt.');
    MarriageCapacity := 0;
    MarriageCount := 0;
    while not MarriageQuery.EOF do
    begin
      OwnerNumberValue := IntegerValue(MarriageQuery, 'Nummer', True);
      Partner := IntegerValue(MarriageQuery, 'Epnum', True);
      if (OwnerNumberValue < 0) or (OwnerNumberValue > High(LongInt)) or
         (Partner < 0) or (Partner > High(LongInt)) then
        raise EDatabaseError.Create('Ungültige Partnerschaftsreferenz.');
      if (OwnerNumberValue > 0) and (Partner > 0) then
      begin
        if OwnerNumberValue = Partner then
          raise EDatabaseError.CreateFmt(
            'Person %d ist als eigene Partnerschaft eingetragen.',
            [OwnerNumberValue]);
        if not Seen.ContainsKey(LongInt(OwnerNumberValue)) or
           not Seen.ContainsKey(LongInt(Partner)) then
          raise EDatabaseError.CreateFmt(
            'Partnerschaft %d-%d verweist auf eine fehlende Person.',
            [OwnerNumberValue, Partner]);
        Marriage := Default(TAHW52GraphicMarriage);
        Marriage.OwnerNumber := OwnerNumberValue;
        Marriage.PartnerNumber := Partner;
        Marriage.Kind := TextValue(MarriageQuery, 'Verbind');
        ReadEvent(MarriageQuery, 'Satag', 'Samonat', 'Sajahr', 'Saort',
          Marriage.Civil);
        ReadEvent(MarriageQuery, 'Htag', 'Hmonat', 'Hjahr', 'Hort',
          Marriage.Church);
        if MarriageCount = MarriageCapacity then
        begin
          MarriageCapacity := MarriageCapacity * 2 + 64;
          SetLength(AMarriages, MarriageCapacity);
        end;
        AMarriages[MarriageCount] := Marriage;
        Inc(MarriageCount);
      end;
      MarriageQuery.Next;
    end;
    SetLength(AMarriages, MarriageCount);
  finally
    Seen.Free;
    MarriageQuery.Free;
    PeopleQuery.Free;
  end;
end;

function TDataModule2.ReadConfiguredGedcomDaten(
  out APersonen: TAHW52GedcomExportPersonen;
  out AEhen: TAHW52GedcomExportEhen;
  out AOrte: TAHW52GedcomExportOrte;
  out AQuellen: TAHW52GedcomExportQuellen;
  out AAdoptionen: TAHW52GedcomExportAdoptionen): Boolean;
var
  Directory, AwdTable, MarriageTable, PlaceTable, SourceTable,
    AdoptionTable: string;
  PeopleQuery, MarriageQuery, PlaceQuery, SourceQuery,
    AdoptionQuery: TSQLQuery;
  Person: TAHW52GedcomExportPerson;
  Marriage: TAHW52GedcomExportEhe;
  Place: TGedcomExportOrt;
  Source: TGedcomExportQuelle;
  Adoption: TAHW52GedcomExportAdoption;
  PersonCount, MarriageCount, PlaceCount, SourceCount,
    AdoptionCount: SizeInt;

  function IntegerValue(AQuery: TDataSet; const AFieldName: string;
    ARequired: Boolean): Int64;
  var
    Field: TField;
  begin
    Field := AQuery.FindField(AFieldName);
    if Field = nil then
    begin
      if ARequired then
        raise EDatabaseError.CreateFmt(
          'Das GEDCOM-Datenfeld "%s" fehlt im Mandanten.', [AFieldName]);
      Exit(0);
    end;
    if Field.IsNull then Exit(0);
    Result := Field.AsLargeInt;
  end;

  function TextValue(AQuery: TDataSet; const AFieldName: string): string;
  var
    Field: TField;
  begin
    Field := AQuery.FindField(AFieldName);
    if (Field = nil) or Field.IsNull then Exit('');
    if Field is TMemoField then
      Result := UTF8Encode(Field.AsUnicodeString)
    else if Field is TWideStringField then
      Result := UTF8Encode(Field.AsWideString)
    else
      Result := Field.AsString;
    Result := TrimRight(Result);
  end;

  procedure ReadEvent(AQuery: TDataSet; AArt: TGedcomPersonEreignisArt;
    const ATag, AMonat, AYear, APlace: string;
    out AEvent: TGedcomPersonEreignis);
  begin
    AEvent.Art := AArt;
    AEvent.Tag := TextValue(AQuery, ATag);
    AEvent.Monat := TextValue(AQuery, AMonat);
    AEvent.Jahr := TextValue(AQuery, AYear);
    AEvent.Ort := TextValue(AQuery, APlace);
  end;

  function OpenQuery(const ATableName: string): TSQLQuery;
  begin
    Result := TSQLQuery.Create(nil);
    try
      Result.SQLConnection := FParadoxConnection;
      Result.SQLTransaction := FParadoxTransaction;
      Result.ReadOnly := True;
      Result.SQL.Text := 'SELECT * FROM ' + ATableName;
      Result.Open;
    except
      Result.Free;
      raise;
    end;
  end;

begin
  APersonen := nil;
  AEhen := nil;
  AOrte := nil;
  AQuellen := nil;
  AAdoptionen := nil;
  FGedcomOrte := nil;
  FGedcomQuellen := nil;
  FGedcomOrtSatznummer := 0;
  Result := False;
  if not EnsureConfiguredConnection then Exit;
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then Exit;
  AwdTable := ResolveTenantTableName(Directory, 'AWD.DB', True);
  MarriageTable := ResolveTenantTableName(Directory, 'MRG.DB', False);
  PlaceTable := ResolveTenantTableName(Directory, 'LOC.db', False);
  SourceTable := ResolveTenantTableName(Directory, 'sour2.DB', False);
  AdoptionTable := ResolveTenantTableName(Directory, 'adp.DB', False);

  PeopleQuery := OpenQuery(AwdTable);
  try
    PersonCount := 0;
    while not PeopleQuery.EOF do
    begin
      Person := Default(TAHW52GedcomExportPerson);
      Person.Person.Nummer := IntegerValue(PeopleQuery, 'Nummer', True);
      Person.Vater := IntegerValue(PeopleQuery, 'Vater', False);
      Person.Mutter := IntegerValue(PeopleQuery, 'Mutter', False);
      Person.Person.Vornamen := TextValue(PeopleQuery, 'Vornamen');
      Person.Person.Name := TextValue(PeopleQuery, 'Name');
      Person.Person.Namex := TextValue(PeopleQuery, 'Namex');
      Person.Person.Rufname := TextValue(PeopleQuery, 'Rufname');
      Person.Person.Hausname := TextValue(PeopleQuery, 'Hausname');
      Person.Person.Geschlecht := TextValue(PeopleQuery, 'Geschlecht');
      Person.Person.Beruf := TextValue(PeopleQuery, 'Beruf');
      Person.Person.Religion := TextValue(PeopleQuery, 'Religion');
      Person.Person.ID := TextValue(PeopleQuery, 'IDNR');
      Person.Person.Lebt := TextValue(PeopleQuery, 'Lebt');
      Person.Person.Taufpaten := TextValue(PeopleQuery, 'Taufpat');
      Person.Person.Todesursache := TextValue(PeopleQuery, 'Todesurs');
      Person.Person.Quelle := TextValue(PeopleQuery, 'Quelle');
      Person.Person.Geburtsquelle := TextValue(PeopleQuery, 'Quelleg');
      Person.Person.Taufquelle := TextValue(PeopleQuery, 'Quellet');
      Person.Person.Sterbequelle := TextValue(PeopleQuery, 'Quelles');
      Person.Person.Bestattungsquelle := TextValue(PeopleQuery, 'Quelleb');
      Person.Person.Lebensort := TextValue(PeopleQuery, 'Lebensort');
      Person.Person.Adresse1 := TextValue(PeopleQuery, 'Adr1');
      Person.Person.Adresse2 := TextValue(PeopleQuery, 'Adr2');
      Person.Person.Adresszusatz := TextValue(PeopleQuery, 'Adrzus');
      Person.Person.PLZ := TextValue(PeopleQuery, 'PLZ');
      Person.Person.Ort := TextValue(PeopleQuery, 'Ort');
      Person.Person.Telefon := TextValue(PeopleQuery, 'Tel');
      Person.Person.Email := TextValue(PeopleQuery, 'Ema');
      Person.Person.Webseite := TextValue(PeopleQuery, 'Ur');
      ReadEvent(PeopleQuery, gpeGeburt, 'Gebtag', 'Gebmonat', 'Gebjahr',
        'Gebort', Person.Geburt);
      ReadEvent(PeopleQuery, gpeTaufe, 'Tauftag', 'Taufmonat', 'Taufjahr',
        'Taufort', Person.Taufe);
      ReadEvent(PeopleQuery, gpeTod, 'Sttag', 'Stmonat', 'Stjahr', 'Stort',
        Person.Tod);
      ReadEvent(PeopleQuery, gpeBestattung, 'Begtag', 'Begmonat', 'Begjahr',
        'Begort', Person.Bestattung);
      Person.Kommentar := TextValue(PeopleQuery, 'Kommentar');
      if PersonCount = 0 then
        SetLength(APersonen, 128)
      else if PersonCount = Length(APersonen) then
        SetLength(APersonen, PersonCount * 2);
      APersonen[PersonCount] := Person;
      Inc(PersonCount);
      PeopleQuery.Next;
    end;
    SetLength(APersonen, PersonCount);
  finally
    PeopleQuery.Free;
  end;

  if FileExists(IncludeTrailingPathDelimiter(Directory) + MarriageTable) then
  begin
    MarriageQuery := OpenQuery(MarriageTable);
    try
      MarriageCount := 0;
      while not MarriageQuery.EOF do
      begin
        Marriage := Default(TAHW52GedcomExportEhe);
        Marriage.Nummer := IntegerValue(MarriageQuery, 'Nummer', True);
        Marriage.Epnum := IntegerValue(MarriageQuery, 'Epnum', False);
        Marriage.Ehe.Verbindung := TextValue(MarriageQuery, 'Verbind');
        Marriage.Ehe.Kirche.Tag := TextValue(MarriageQuery, 'Htag');
        Marriage.Ehe.Kirche.Monat := TextValue(MarriageQuery, 'Hmonat');
        Marriage.Ehe.Kirche.Jahr := TextValue(MarriageQuery, 'Hjahr');
        Marriage.Ehe.Kirche.Ort := TextValue(MarriageQuery, 'Hort');
        Marriage.Ehe.Kirche.Zeugen := TextValue(MarriageQuery, 'Trauz');
        Marriage.Ehe.Standesamt.Tag := TextValue(MarriageQuery, 'Satag');
        Marriage.Ehe.Standesamt.Monat := TextValue(MarriageQuery, 'Samonat');
        Marriage.Ehe.Standesamt.Jahr := TextValue(MarriageQuery, 'Sajahr');
        Marriage.Ehe.Standesamt.Ort := TextValue(MarriageQuery, 'Saort');
        Marriage.Ehe.Standesamt.Zeugen := TextValue(MarriageQuery, 'Satrauz');
        Marriage.Ehe.Scheidung.Tag := TextValue(MarriageQuery, 'Schtag');
        Marriage.Ehe.Scheidung.Monat := TextValue(MarriageQuery, 'Schmonat');
        Marriage.Ehe.Scheidung.Jahr := TextValue(MarriageQuery, 'Schjahr');
        Marriage.Ehe.Scheidung.Ort := TextValue(MarriageQuery, 'Schort');
        Marriage.Ehe.Scheidung.Zeugen := '';
        Marriage.Ehe.Quellen.Kirche := TextValue(MarriageQuery, 'Hqu');
        Marriage.Ehe.Quellen.Standesamt := TextValue(MarriageQuery, 'Saqu');
        Marriage.Ehe.Quellen.Scheidung := TextValue(MarriageQuery, 'Schqu');
        if MarriageCount = 0 then
          SetLength(AEhen, 64)
        else if MarriageCount = Length(AEhen) then
          SetLength(AEhen, MarriageCount * 2);
        AEhen[MarriageCount] := Marriage;
        Inc(MarriageCount);
        MarriageQuery.Next;
      end;
      SetLength(AEhen, MarriageCount);
    finally
      MarriageQuery.Free;
    end;

  end;

  if FileExists(IncludeTrailingPathDelimiter(Directory) + PlaceTable) then
  begin
    PlaceQuery := OpenQuery(PlaceTable);
    try
      PlaceCount := 0;
      while not PlaceQuery.EOF do
      begin
        Place := Default(TGedcomExportOrt);
        Place.Name := TextValue(PlaceQuery, 'Ort');
        Place.Abkuerzung := TextValue(PlaceQuery, 'Abk');
        Place.PLZ := TextValue(PlaceQuery, 'PLZ');
        Place.Kreis := TextValue(PlaceQuery, 'Lkr');
        Place.Bundesland := TextValue(PlaceQuery, 'Bland');
        Place.Land := TextValue(PlaceQuery, 'Land');
        Place.GOV := TextValue(PlaceQuery, 'Gov');
        Place.Maidenhead := TextValue(PlaceQuery, 'Maid');
        Place.Breite := TextValue(PlaceQuery, 'Bg');
        Place.Laenge := TextValue(PlaceQuery, 'Lg');
        if PlaceCount = 0 then
          SetLength(AOrte, 64)
        else if PlaceCount = Length(AOrte) then
          SetLength(AOrte, PlaceCount * 2);
        AOrte[PlaceCount] := Place;
        Inc(PlaceCount);
        PlaceQuery.Next;
      end;
      SetLength(AOrte, PlaceCount);
    finally
      PlaceQuery.Free;
    end;

  end;

  if FileExists(IncludeTrailingPathDelimiter(Directory) + SourceTable) then
  begin
    SourceQuery := OpenQuery(SourceTable);
    try
      SourceCount := 0;
      while not SourceQuery.EOF do
      begin
        Source := Default(TGedcomExportQuelle);
        Source.Satznummer := SourceCount + 1;
        Source.Nummer := IntegerValue(SourceQuery, 'N', False);
        if Source.Nummer <= 0 then
          Source.Nummer := Source.Satznummer;
        Source.Titel := TextValue(SourceQuery, 'Titel');
        Source.Abkuerzung := TextValue(SourceQuery, 'Abk');
        Source.Ereignis := TextValue(SourceQuery, 'Ereig');
        Source.Von := TextValue(SourceQuery, 'Von');
        Source.Bis := TextValue(SourceQuery, 'Bis');
        Source.Standort := TextValue(SourceQuery, 'Standort');
        Source.Publikation := TextValue(SourceQuery, 'Publ');
        Source.Bestand := TextValue(SourceQuery, 'Bestand');
        Source.Bemerkung := TextValue(SourceQuery, 'Bem');
        Source.Medium := TextValue(SourceQuery, 'Med');
        if SourceCount = 0 then
          SetLength(AQuellen, 64)
        else if SourceCount = Length(AQuellen) then
          SetLength(AQuellen, SourceCount * 2);
        AQuellen[SourceCount] := Source;
        Inc(SourceCount);
        SourceQuery.Next;
      end;
      SetLength(AQuellen, SourceCount);
    finally
      SourceQuery.Free;
    end;

  end;

  if FileExists(IncludeTrailingPathDelimiter(Directory) + AdoptionTable) then
  begin
    AdoptionQuery := OpenQuery(AdoptionTable);
    try
      AdoptionCount := 0;
      while not AdoptionQuery.EOF do
      begin
        Adoption := Default(TAHW52GedcomExportAdoption);
        Adoption.Nummer := IntegerValue(AdoptionQuery, 'Nummer', False);
        Adoption.Av := IntegerValue(AdoptionQuery, 'Av', False);
        Adoption.Am := IntegerValue(AdoptionQuery, 'Am', False);
        if Adoption.Nummer > 0 then
        begin
          if AdoptionCount = 0 then
            SetLength(AAdoptionen, 16)
          else if AdoptionCount = Length(AAdoptionen) then
            SetLength(AAdoptionen, AdoptionCount * 2);
          AAdoptionen[AdoptionCount] := Adoption;
          Inc(AdoptionCount);
        end;
        AdoptionQuery.Next;
      end;
      SetLength(AAdoptionen, AdoptionCount);
    finally
      AdoptionQuery.Free;
    end;
  end;

  FGedcomOrte := AOrte;
  FGedcomQuellen := AQuellen;
  Result := True;
end;

function TDataModule2.GedcomQuellenAnzahl: Integer;
begin
  Result := Length(FGedcomQuellen);
end;

function TDataModule2.GedcomNamensHinweis(const AZeichen: string): string;
var
  Query: TSQLQuery;
  Directory, AwdTable, PersonName, Vorname, Feld: string;
  Nummer, ZeichenPos: Integer;
  Zeichen: Char;
begin
  Result := '';
  if Trim(AZeichen) = '' then Exit;
  if not EnsureConfiguredConnection then Exit;
  Directory := ReadOnlyPersonSelectionDirectory;
  if Directory = '' then Exit;
  AwdTable := ResolveTenantTableName(Directory, 'AWD.DB', True);
  Query := TSQLQuery.Create(nil);
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT Nummer, Name, Vornamen FROM ' + AwdTable;
    Query.Open;
    while not Query.EOF do
    begin
      Nummer := 0;
      if (Query.FindField('Nummer') <> nil) and
         not Query.FindField('Nummer').IsNull then
        Nummer := Query.FindField('Nummer').AsInteger;
      PersonName := '';
      if (Query.FindField('Name') <> nil) and
         not Query.FindField('Name').IsNull then
        PersonName := TrimRight(Query.FindField('Name').AsString);
      Vorname := '';
      if (Query.FindField('Vornamen') <> nil) and
         not Query.FindField('Vornamen').IsNull then
        Vorname := TrimRight(Query.FindField('Vornamen').AsString);
      if GedcomNamensSonderzeichen(PersonName, Vorname, AZeichen, Feld, Zeichen,
        ZeichenPos) then
      begin
        Result := 'Hinweis: In Person ' + IntToStr(Nummer) + ' (' +
          Trim(PersonName) + ', ' + Trim(Vorname) + ') enth' + #$C3#$A4 + 'lt ' +
          Feld + ' ein "' + Zeichen + '" an Position ' +
          IntToStr(ZeichenPos) + '.' + LineEnding +
          'Das Zeichen wird beim GEDCOM-Export durch ein Leerzeichen ersetzt.';
        Exit;
      end;
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

function TDataModule2.SucheGedcomQuellentitel(const ATitel: AnsiString;
  out ASatznummer: Integer): Boolean;
var
  Index: Integer;
  Titel: string;
begin
  Result := False;
  ASatznummer := 0;
  Titel := Trim(string(ATitel));
  if Titel = '' then Exit;
  for Index := 0 to High(FGedcomQuellen) do
    if SameText(Trim(FGedcomQuellen[Index].Titel), Titel) then
    begin
      ASatznummer := FGedcomQuellen[Index].Satznummer;
      Result := True;
      Exit;
    end;
end;

function TDataModule2.SucheGedcomEreignisOrt(const AOrt: AnsiString): Boolean;
var
  Index: Integer;
  Ort: string;
begin
  Result := False;
  FGedcomOrtSatznummer := 0;
  Ort := Trim(string(AOrt));
  if Ort = '' then Exit;
  for Index := 0 to High(FGedcomOrte) do
    if SameText(Trim(FGedcomOrte[Index].Name), Ort) then
    begin
      FGedcomOrtSatznummer := Index + 1;
      Result := True;
      Exit;
    end;
end;

function TDataModule2.LeseGedcomEreignisOrt: TGedcomEreignisOrt;
var
  Ort: TGedcomExportOrt;
begin
  Result := Default(TGedcomEreignisOrt);
  if (FGedcomOrtSatznummer <= 0) or
     (FGedcomOrtSatznummer > Length(FGedcomOrte)) then Exit;
  Ort := FGedcomOrte[FGedcomOrtSatznummer - 1];
  Result.Kreis := Ort.Kreis;
  Result.Bundesland := Ort.Bundesland;
  Result.Land := Ort.Land;
end;

function TDataModule2.GedcomEreignisOrtSatznummer: Integer;
begin
  Result := FGedcomOrtSatznummer;
end;

function TDataModule2.LeseGedcomExportOrt(ASatznummer: Integer): TGedcomExportOrt;
begin
  Result := Default(TGedcomExportOrt);
  if (ASatznummer <= 0) or (ASatznummer > Length(FGedcomOrte)) then Exit;
  Result := FGedcomOrte[ASatznummer - 1];
end;

function TDataModule2.LeseGedcomExportQuelle(
  ASatznummer: Integer): TGedcomExportQuelle;
begin
  Result := Default(TGedcomExportQuelle);
  if (ASatznummer <= 0) or (ASatznummer > Length(FGedcomQuellen)) then Exit;
  Result := FGedcomQuellen[ASatznummer - 1];
end;

function TDataModule2.SelectConfiguredPersonName(ASource: TDataSource;
  const ASurname, AGivenNames: string; ANext: Boolean): TConfiguredPersonNameResult;
var
  Query: TDataSet;
  OriginalBookmark: TBookmark;
  Surname, GivenNames: string;
  SurnameField, GivenNamesField, NamexField, FamilyNameField, AliasField: TField;
  NamexParts: TNamexTeile;

  function FieldText(AField: TField): string;
  begin
    if (AField = nil) or AField.IsNull then Result := ''
    else Result := AField.AsString;
  end;

  function Matches: Boolean;
  var
    Familienname, Alias: string;
  begin
    Familienname := FieldText(FamilyNameField);
    Alias := FieldText(AliasField);
    if NamexField <> nil then
    begin
      ZerlegeNamex(NamexField.AsString, NamexParts);
      if Familienname = '' then Familienname := NamexParts.Familienname;
      if Alias = '' then Alias := NamexParts.Alias;
    end;
    Result := PersonenNameSuchePasst(SurnameField.AsString,
      GivenNamesField.AsString, Familienname, Alias, Surname, GivenNames);
  end;

begin
  Result := cnsUnavailable;
  if FConfiguredSelectionSearchActive then Exit;
  FConfiguredSelectionSearchActive := True;
  try
    Surname := Trim(ASurname);
    GivenNames := Trim(AGivenNames);
    Result := cnsInvalid;
    if ((Surname = '') and (GivenNames = '')) or
       (Pos(#0, Surname) > 0) or (Pos(#0, GivenNames) > 0) or
       (FindInvalidUTF8Codepoint(PChar(Surname), Length(Surname)) <> -1) or
       (FindInvalidUTF8Codepoint(PChar(GivenNames), Length(GivenNames)) <> -1) then
      Exit;
    Surname := UTF8LowerCase(Surname);
    GivenNames := UTF8LowerCase(GivenNames);
    Result := cnsUnavailable;
    if not ResolveConfiguredPersonBrowseQuery(ASource, Query) then
      Exit;
    if Query.IsEmpty then Exit(cnsNotFound);
    OriginalBookmark := Query.GetBookmark;
    try
      if not Query.BookmarkValid(OriginalBookmark) then
        raise EDatabaseError.Create('Die aktuelle Person kann nicht gesichert werden.');
      SurnameField := Query.FieldByName('Name');
      GivenNamesField := Query.FieldByName('Vornamen');
      NamexField := Query.FindField('Namex');
      FamilyNameField := Query.FindField('Familienname');
      AliasField := Query.FindField('AKA');
      Query.DisableControls;
      try
        try
          if ANext then Query.Next else Query.First;
          while not Query.EOF and not Matches do Query.Next;
          if Query.EOF and ANext then
          begin
            Query.First;
            while not Query.EOF and not Matches do Query.Next;
          end;
          if Query.EOF then
          begin
            Query.GotoBookmark(OriginalBookmark);
            Result := cnsNotFound;
          end
          else
            Result := cnsFound;
        except
          if Query.Active and Query.BookmarkValid(OriginalBookmark) then
            Query.GotoBookmark(OriginalBookmark);
          raise;
        end
      finally
        Query.EnableControls;
      end;
    finally
      Query.FreeBookmark(OriginalBookmark);
    end;
  finally
    FConfiguredSelectionSearchActive := False;
  end;
end;

function TDataModule2.GetDataAccessGenerationAvailable: Boolean;
begin
  Result := not FDataAccessGenerationExhausted;
end;

procedure TDataModule2.CloseDataAccess;
var
  Index: Integer;
  Table: TSQLTable;
  Query: TSQLQuery;
begin
  AHW52ProfilLog('CloseDataAccess start');
  if FLeerlaufZustaende <> nil then
  begin
    for Index := 0 to FLeerlaufZustaende.Count - 1 do
      TLeerlaufDataSet(FLeerlaufZustaende[Index]).Free;
    FreeAndNil(FLeerlaufZustaende);
  end;
  FLeerlaufGeschlossen := False;
  FLeerlaufFehler := '';
  if FDataAccessGeneration = High(QWord) then
    FDataAccessGenerationExhausted := True
  else
    Inc(FDataAccessGeneration);
  FConfiguredTenantWritable := False;
  InvalidateConfiguredDerivedCaches;
  FDerivedCacheStampValid := False;
  FDerivedListsValid := False;
  FDerivedConnection := nil;
  FDerivedTransaction := nil;
  FDerivedPersonTable := '';
  FreeAndNil(FBerichtsZeilen);
  FreeAndNil(FConfiguredListSource);
  FreeAndNil(FConfiguredListDataset);
  FGlobaleSucheErgebnisse := nil;
  FreeAndNil(FGlobaleSucheDataset);
  FConfiguredListSortField := '';
  FConfiguredListSortDescending := False;
  if FConfiguredSelectionSource <> nil then
    FConfiguredSelectionSource.DataSet := nil;
  FreeAndNil(FConfiguredFilteredDataset);
  FConfiguredPersonFilterArt := pfaKein;
  FConfiguredPersonFilterWert := '';
  if Assigned(Table12) then Table12.Close;
  if Assigned(Table35) then Table35.Close;
  if Assigned(Table37) then Table37.Close;
  if not Assigned(FParadoxConnection) then
    Exit;
  FreeAndNil(FConfiguredSelectionSource);
  FreeAndNil(FConfiguredSelectionQuery);
  for Index := 0 to ComponentCount - 1 do
    if Components[Index] is TSQLTable then
    begin
      Table := TSQLTable(Components[Index]);
      if Table.Database = FParadoxConnection then
      begin
        Table.Close;
        Table.Transaction := nil;
        Table.Database := nil;
      end;
    end
    else if Components[Index] is TSQLQuery then
    begin
      Query := TSQLQuery(Components[Index]);
      if Query.SQLConnection = FParadoxConnection then
      begin
        Query.Close;
        Query.SQLTransaction := nil;
        Query.SQLConnection := nil;
      end;
    end;
  AHW52ProfilLog('CloseDataAccess before rollback/disconnect');
  if Assigned(FParadoxTransaction) and FParadoxTransaction.Active then
    FParadoxTransaction.Rollback;
  AHW52ProfilLog('CloseDataAccess before Connected:=False');
  if FParadoxConnection.Connected then
    FParadoxConnection.Connected := False;
  AHW52ProfilLog('CloseDataAccess before FreeAndNil transaction');
  FreeAndNil(FParadoxTransaction);
  AHW52ProfilLog('CloseDataAccess before FreeAndNil connection');
  FreeAndNil(FParadoxConnection);
  AHW52ProfilLog('CloseDataAccess done');
end;

destructor TDataModule2.Destroy;
begin
  AHW52ProfilLog('DataModule.Destroy start');
  if DataModule2 = Self then
    DataModule2 := nil;
  try
    CloseDataAccess;
  finally
    AHW52ProfilLog('DataModule.Destroy before inherited');
    FreeAndNil(FSurnameChanges);
    FreeAndNil(FProfessionChanges);
    FreeAndNil(FHouseNameChanges);
    inherited Destroy;
    AHW52ProfilLog('DataModule.Destroy done');
  end;
end;

destructor TGenealogyTenantSession.Destroy;
begin
  FreeAndNil(FActiveDataModule);
  inherited Destroy;
end;

function TGenealogyTenantSession.PrepareReadOnlyTenant(
  const ADataDirectory: string): TDataModule2;
begin
  Result := TDataModule2.Create(nil);
  try
    Result.InitializeReadOnlyPersonSelection(ADataDirectory);
  except
    FreeAndNil(Result);
    raise;
  end;
end;

procedure TGenealogyTenantSession.ActivatePreparedTenant(
  var Candidate: TDataModule2);
var
  Previous: TDataModule2;

  function IsPreparedReadOnlyQuery(Query: TSQLQuery;
    Required: Boolean): Boolean;
  begin
    if Query = nil then
      Exit(not Required);
    Result := Query.Active and Query.ReadOnly and
      (Query.SQLConnection = Candidate.FParadoxConnection) and
      (Query.SQLTransaction = Candidate.FParadoxTransaction);
  end;

begin
  if (Candidate <> nil) and (Candidate = FActiveDataModule) then
    raise EArgumentException.Create(
      'The active tenant cannot be activated as a new candidate.');
  if (Candidate = nil) or (Candidate.PreviewPersonQuery = nil) or
     not Candidate.PreviewPersonQuery.Active then
    raise EFOpenError.Create(
      'A prepared tenant must have an active person data query.');
  if (Candidate.FParadoxConnection = nil) or
     not Candidate.FParadoxConnection.ReadOnlyAccess or
     (Candidate.FParadoxTransaction = nil) or
     (Candidate.FParadoxTransaction.Database <>
       Candidate.FParadoxConnection) or
     not IsPreparedReadOnlyQuery(Candidate.FPreviewPersonQuery, True) or
     not IsPreparedReadOnlyQuery(Candidate.FPreviewMarriageQuery, False) or
     not IsPreparedReadOnlyQuery(Candidate.FPreviewSourceQuery, False) then
    raise EFOpenError.Create(
      'A prepared tenant must retain its read-only connection and queries.');
  Previous := FActiveDataModule;
  FActiveDataModule := Candidate;
  Candidate := nil;
  FreeAndNil(Previous);
end;

finalization
  SicherungsFeldCache.Free;
end.
