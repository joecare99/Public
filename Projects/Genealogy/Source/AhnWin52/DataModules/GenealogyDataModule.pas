unit GenealogyDataModule;

interface

uses
   SysUtils, Classes, Graphics, GenealogyDataModuleAccess,
  Controls, Forms, Dialogs, StdCtrls, DB, sqldb, IBConnection, cmp_SQLTable,
  DBParadoxConnection, FokoDbfReportDataSet, AHW52PictureGalleryContracts;

type
  EFokoDbfDataSetError = FokoDbfReportDataSet.EFokoDbfDataSetError;

 // TSQLQuery = TQuery;
 // TSQLTable = TTable;

  TConfiguredPersonNumberResult = (cpnFound, cpnNotFound, cpnAmbiguous,
    cpnUnavailable);
  TConfiguredPersonNameResult = (cnsFound, cnsNotFound, cnsInvalid,
    cnsUnavailable);
  TConfiguredParentKind = (cpFather, cpMother);
  TConfiguredParentResult = (cprFound, cprNoPerson, cprFieldMissing,
    cprNotEntered, cprInvalid, cprNotFound, cprAmbiguous, cprUnavailable);
  TConfiguredParentInfo = record
    Status: TConfiguredParentResult;
    Number: LongInt;
    Surname, GivenNames: string;
  end;
  TConfiguredSiblingStatus = (cssAvailable, cssNoPerson, cssInvalidPerson,
    cssAmbiguousPerson, cssUnavailable);
  TConfiguredSibling = record
    Number: LongInt;
    Surname, GivenNames: string;
    SharedFather, SharedMother: Boolean;
  end;
  TConfiguredSiblings = array of TConfiguredSibling;
  TConfiguredChildrenStatus = (ccsAvailable, ccsNoPerson, ccsInvalidPerson,
    ccsAmbiguousPerson, ccsUnavailable);
  TConfiguredChildFieldStatus = (ccfAvailable, ccfMissing, ccfInvalid);
  TConfiguredChild = record
    Number: LongInt;
    Surname, GivenNames: string;
    AsFather, AsMother: Boolean;
  end;
  TConfiguredChildren = array of TConfiguredChild;
  TConfiguredPartnershipStatus = (cpsAvailable, cpsNoPerson, cpsInvalidPerson,
    cpsAmbiguousPerson, cpsInvalidTable, cpsUnavailable);
  TConfiguredPartnership = record
    PartnerNumber: LongInt;
    PartnerStatus: TConfiguredParentResult;
    Surname, GivenNames, Kind, Year: string;
    KindAvailable, YearAvailable: Boolean;
  end;
  TConfiguredPartnerships = array of TConfiguredPartnership;

  { Legacy class name: TDataModule2 }

  TGenealogyDataModule=class(TForm)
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
    Table11: TSQLTable;
    DataSource11: TDataSource;
    Table11FELD001: TStringField;
    Table11FELD002: TStringField;
    Table11FELD003: TStringField;
    Table11Nr: TIntegerField;
    Table12: TSQLTable;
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
    Table12Name: TStringField;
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
    Table35: TSQLTable;
    Table35NN: TAutoIncField;
    Table35Occ: TStringField;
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
    Table37: TSQLTable;
    DataSource37: TDataSource;
    Table37Hofname: TStringField;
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
    FDataAccessGeneration: QWord;
    FPreviewPersonQuery, FPreviewMarriageQuery,
      FPreviewSourceQuery: TSQLQuery;
  public
    destructor Destroy; override;
    class function OpenFokoReportData(const AFileName: string): TDataSet; static;
    class function PrepareConfiguredTenant(AOwner: TComponent;
      const ADataDirectory: string): TGenealogyDataModule; static;
    class function PrepareConfiguredTenantWithSelection(AOwner: TComponent;
      const ADataDirectory: string): TGenealogyDataModule; static;
    class function PrepareConfiguredTenantWithTableCheck(AOwner: TComponent;
      const ADataDirectory: string): TGenealogyDataModule; static;
    procedure InitializeDataAccess; overload;
    procedure InitializeDataAccess(const ADataDirectory: string); overload;
    procedure InitializeReadOnlyPersonSelection(const ADataDirectory: string);
    function OpenConfiguredPersonSelection: TDataSource;
    function IsConfiguredPersonSelection(ASource: TDataSource): Boolean;
    function ReadOnlyPersonSelectionDirectory: string;
    function ReadConfiguredPersonPictures(
      APersonNumber: LongInt): TAHW52PictureImages;
    function SelectConfiguredPersonNumber(ASource: TDataSource;
      ANumber: LongInt): TConfiguredPersonNumberResult;
    function SelectConfiguredPersonName(ASource: TDataSource;
      const ASurname, AGivenNames: string; ANext: Boolean): TConfiguredPersonNameResult;
    function SelectConfiguredParent(ASource: TDataSource;
      AParent: TConfiguredParentKind): TConfiguredParentResult;
    procedure GetConfiguredParentDetails(ASource: TDataSource;
      out AFather, AMother: TConfiguredParentInfo);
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
    procedure CloseDataAccess;
    property PreviewPersonQuery: TSQLQuery read FPreviewPersonQuery;
    property PreviewMarriageQuery: TSQLQuery read FPreviewMarriageQuery;
    property PreviewSourceQuery: TSQLQuery read FPreviewSourceQuery;
  end ;

  TGenealogyTenantSession = class
  private
    FActiveDataModule: TGenealogyDataModule;
  public
    destructor Destroy; override;
    function PrepareReadOnlyTenant(
      const ADataDirectory: string): TGenealogyDataModule;
    procedure ActivatePreparedTenant(var Candidate: TGenealogyDataModule);
    { Borrowed reference: never free it or pass it as an activation candidate. }
    property ActiveDataModule: TGenealogyDataModule read FActiveDataModule;
  end;

var
  DataModule2: TGenealogyDataModule;
  GlobalVar_0061DF0C: LongInt;

function CreateGenealogyDataModuleAdapter(
  ADataModule: TGenealogyDataModule): IGenealogyDataModule;
function CreateTemporaryDataModuleAdapter(
  ADataModule: TGenealogyDataModule): ITemporaryDataModule;
function CreateConfiguredPictureDataModuleAdapter(
  ADataModule: TGenealogyDataModule): IAHW52PictureGalleryRepository;

implementation

uses LazUTF8, Generics.Collections, AHW52PictureGalleryRepository;

class function TGenealogyDataModule.OpenFokoReportData(
  const AFileName: string): TDataSet;
begin
  Result := FokoDbfReportDataSet.CreateFokoDbfReportDataSet(AFileName);
end;

type
  TPersonNumberCounts = specialize TDictionary<LongInt, Integer>;
  TConfiguredPersonMap = specialize TDictionary<LongInt, TConfiguredParentInfo>;

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.DFM}
{$ENDIF}

type
  TGenealogyDataModuleAdapter = class(TInterfacedObject,
    IGenealogyDataModule, ITemporaryDataModule, IAHW52PictureGalleryRepository)
  private
    FDataModule: TGenealogyDataModule;
    FDataModuleObserver: TComponent;
    FPictureDirectory: string;
    FPictureSelection: TDataSource;
    FPictureGeneration: QWord;
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
    function RequireDataModule: TGenealogyDataModule;
    procedure ValidateMarriageSchema(DataSet: TDataSet);
    procedure AppendMarriageRecord(Query: TSQLQuery; const TableName: string;
      const PersonNumber, PartnerNumber: Integer;
      const Details: TMarriageDetails);
    procedure WriteMarriagePair(const PersonNumber, PartnerNumber: Integer;
      const Details: TMarriageDetails);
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
    function GetTable1: TDataSet;
    function GetTable3: TDataSet;
    function GetTable1Nummer: TField;
    function GetTable1Vater: TField;
    function GetTable1Mutter: TField;
    function GetTable1Name: TField;
    function GetTable1Vornamen: TField;
    function GetTable1Religion: TField;
    function GetTable5: TDataSet;
    function GetTable5Numr: TField;
    function GetTable5Epnum: TField;
    function GetTable17: TDataSet;
    function GetTable18: TDataSet;
    function GetTable7: TDataSet;
    function GetTable8: TDataSet;
    function GetTable9: TDataSet;
    function GetTable13: TDataSet;
    function GetTable13Ort: TField;
    procedure SetTable13Index(const IndexName: string);
  public
    constructor Create(ADataModule: TGenealogyDataModule);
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

constructor TGenealogyDataModuleAdapter.Create(
  ADataModule: TGenealogyDataModule);
begin
  inherited Create;
  if ADataModule = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'A genealogy data module is required by the adapter.');
  FDataModule := ADataModule;
  FDataModuleObserver := TGenealogyDataModuleObserver.CreateForAdapter(Self);
  FDataModule.FreeNotification(FDataModuleObserver);
end;

destructor TGenealogyDataModuleAdapter.Destroy;
begin
  if (FDataModule <> nil) and (FDataModuleObserver <> nil) then
    FDataModule.RemoveFreeNotification(FDataModuleObserver);
  FDataModuleObserver.Free;
  inherited Destroy;
end;

function TGenealogyDataModuleAdapter.RequireDataModule: TGenealogyDataModule;
begin
  Result := FDataModule;
  if Result = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module is no longer available.');
end;

function TGenealogyDataModuleAdapter.ReadPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
var
  DataModule: TGenealogyDataModule;
begin
  DataModule := RequireDataModule;
  if (FPictureDirectory = '') or
     (FPictureGeneration <> DataModule.FDataAccessGeneration) or
     not DataModule.IsConfiguredPersonSelection(FPictureSelection) or
     (DataModule.ReadOnlyPersonSelectionDirectory <> FPictureDirectory) then
    raise EDataModuleInterfaceUnavailable.Create(
      'Die Bildquelle des Mandanten ist nicht mehr verfügbar.');
  Result := DataModule.ReadConfiguredPersonPictures(APersonNumber);
end;

function CreateConfiguredPictureDataModuleAdapter(
  ADataModule: TGenealogyDataModule): IAHW52PictureGalleryRepository;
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

procedure TGenealogyDataModuleAdapter.ValidateMarriageSchema(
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

procedure TGenealogyDataModuleAdapter.AppendMarriageRecord(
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

procedure TGenealogyDataModuleAdapter.WriteMarriagePair(
  const PersonNumber, PartnerNumber: Integer; const Details: TMarriageDetails);
var
  DataModule: TGenealogyDataModule;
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

  DataModule := RequireDataModule;
  SourceTable := DataModule.Table5;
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

function TGenealogyDataModuleAdapter.GetTable1: TDataSet;
begin
  Result := RequireDataModule.Table1;
end;

function TGenealogyDataModuleAdapter.GetTable3: TDataSet;
begin
  Result := RequireDataModule.Table3;
end;

function TGenealogyDataModuleAdapter.GetTable1Nummer: TField;
begin
  Result := RequireDataModule.Table1Nummer;
end;

function TGenealogyDataModuleAdapter.GetTable1Vater: TField;
begin
  Result := RequireDataModule.Table1Vater;
end;

function TGenealogyDataModuleAdapter.GetTable1Mutter: TField;
begin
  Result := RequireDataModule.Table1Mutter;
end;

function TGenealogyDataModuleAdapter.GetTable1Name: TField;
begin
  Result := RequireDataModule.Table1Name;
end;

function TGenealogyDataModuleAdapter.GetTable1Vornamen: TField;
begin
  Result := RequireDataModule.Table1Vornamen;
end;

function TGenealogyDataModuleAdapter.GetTable1Religion: TField;
begin
  Result := RequireDataModule.Table1Religion;
end;

function TGenealogyDataModuleAdapter.GetTable5: TDataSet;
begin
  Result := RequireDataModule.Table5;
end;

function TGenealogyDataModuleAdapter.GetTable5Numr: TField;
begin
  Result := RequireDataModule.Table5Numr;
end;

function TGenealogyDataModuleAdapter.GetTable5Epnum: TField;
begin
  Result := RequireDataModule.Table5Epnum;
end;

function TGenealogyDataModuleAdapter.GetTable17: TDataSet;
begin
  Result := RequireDataModule.Table17;
end;

function TGenealogyDataModuleAdapter.GetTable18: TDataSet;
begin
  Result := RequireDataModule.Table18;
end;

function TGenealogyDataModuleAdapter.GetTable7: TDataSet;
begin
  Result := RequireDataModule.Table7;
end;

function TGenealogyDataModuleAdapter.GetTable8: TDataSet;
begin
  Result := RequireDataModule.Table8;
end;

function TGenealogyDataModuleAdapter.GetTable9: TDataSet;
begin
  Result := RequireDataModule.Table9;
end;

function TGenealogyDataModuleAdapter.GetTable13: TDataSet;
begin
  Result := RequireDataModule.Table13;
end;

function TGenealogyDataModuleAdapter.GetTable13Ort: TField;
begin
  Result := RequireDataModule.Table13Ort;
end;

procedure TGenealogyDataModuleAdapter.SetTable13Index(
  const IndexName: string);
var
  DataModule: TGenealogyDataModule;
begin
  DataModule := RequireDataModule;
  if SameText(IndexName, 'ort_') then
  begin
    DataModule.Table13.IndexFieldNames := 'Ort';
    Exit;
  end;

  raise EUnsupportedGenealogyDataIndex.CreateFmt(
    'The genealogy data module does not support Table13 index "%s".',
    [IndexName]);
end;

function CreateGenealogyDataModuleAdapter(
  ADataModule: TGenealogyDataModule): IGenealogyDataModule;
begin
  Result := TGenealogyDataModuleAdapter.Create(ADataModule);
end;

function CreateTemporaryDataModuleAdapter(
  ADataModule: TGenealogyDataModule): ITemporaryDataModule;
begin
  Result := TGenealogyDataModuleAdapter.Create(ADataModule);
end;

procedure TGenealogyDataModule._PROC_00533514(Sender : TObject);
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
    FindClose(Search);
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

class function TGenealogyDataModule.PrepareConfiguredTenant(AOwner: TComponent;
  const ADataDirectory: string): TGenealogyDataModule;
begin
  Result := TGenealogyDataModule.Create(AOwner);
  try
    Result.InitializeDataAccess(ADataDirectory);
  except
    Result.Free;
    raise;
  end;
end;

class function TGenealogyDataModule.PrepareConfiguredTenantWithTableCheck(
  AOwner: TComponent; const ADataDirectory: string): TGenealogyDataModule;
var
  Query: TSQLQuery;
begin
  Result := PrepareConfiguredTenant(AOwner, ADataDirectory);
  try
    Query := TSQLQuery.Create(nil);
    try
      Query.SQLConnection := Result.FParadoxConnection;
      Query.SQLTransaction := Result.FParadoxTransaction;
      Query.ReadOnly := True;
      Query.SQL.Text := 'SELECT * FROM ' + Result.Table17.TableName;
      Query.Open;
      Query.Close;
      Query.SQL.Text := 'SELECT * FROM ' + Result.Table18.TableName;
      Query.Open;
      Query.Close;
    finally
      Query.Free;
    end;
    if Result.FParadoxTransaction.Active then
      Result.FParadoxTransaction.Rollback;
    if Result.FParadoxConnection.Connected then
      Result.FParadoxConnection.Connected := False;
  except
    Result.Free;
    raise;
  end;
end;

class function TGenealogyDataModule.PrepareConfiguredTenantWithSelection(
  AOwner: TComponent; const ADataDirectory: string): TGenealogyDataModule;
begin
  Result := PrepareConfiguredTenantWithTableCheck(AOwner, ADataDirectory);
  try
    Result.OpenConfiguredPersonSelection;
  except
    Result.Free;
    raise;
  end;
end;

procedure TGenealogyDataModule.InitializeDataAccess;
begin
  InitializeDataAccess(GetEnvironmentVariable('AHNWIN52_DATA_DIRECTORY'));
end;

procedure TGenealogyDataModule.InitializeDataAccess(const ADataDirectory: string);
var
  DataDirectory: string;
  Index: Integer;
  Table: TSQLTable;
  Query: TSQLQuery;
  ResolvedNames: array of string;
begin
  if Trim(ADataDirectory) = '' then
    raise EFOpenError.Create(
      'An explicit AhnWin52 tenant data directory is required.');
  DataDirectory := ExpandFileName(ADataDirectory);
  if not DirectoryExists(DataDirectory) then
    raise EFOpenError.CreateFmt(
      'Configured AhnWin52 data directory "%s" does not exist.',
      [DataDirectory]);
  SetLength(ResolvedNames, ComponentCount);
  for Index := 0 to High(ResolvedNames) do
    if Components[Index] is TSQLTable then
    begin
      Table := TSQLTable(Components[Index]);
      ResolvedNames[Index] := ResolveTenantTableName(DataDirectory,
        Table.TableName, (Table = Table17) or (Table = Table18));
    end;

  CloseDataAccess;
  try
    FParadoxConnection := TDBParadoxConnection.Create(Self);
    FParadoxTransaction := TSQLTransaction.Create(Self);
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
  except
    CloseDataAccess;
    raise;
  end;
end;

procedure TGenealogyDataModule.InitializeReadOnlyPersonSelection(
  const ADataDirectory: string);
var
  DataDirectory, PersonTable, MarriageTable, SourceTable: string;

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
    FParadoxConnection := TDBParadoxConnection.Create(Self);
    FParadoxTransaction := TSQLTransaction.Create(Self);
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

function TGenealogyDataModule.OpenConfiguredPersonSelection: TDataSource;
var
  Query: TSQLQuery;
  Source: TDataSource;
  Field: TField;
  FieldName, Value: string;
  Index: Integer;
const
  DisplayTextFields: array[0..6] of string =
    ('Name', 'Vornamen', 'Gebjahr', 'Gebort', 'Taufjahr', 'Taufort', 'Stjahr');
begin
  if not Assigned(FParadoxConnection) or
     not FParadoxConnection.ReadOnlyAccess then
    raise EFOpenError.Create('Lesender Mandantenzugriff ist nicht verfuegbar.');
  if Assigned(FConfiguredSelectionSource) then
    Exit(FConfiguredSelectionSource);
  Query := TSQLQuery.Create(Self);
  Source := nil;
  try
    Query.SQLConnection := FParadoxConnection;
    Query.SQLTransaction := FParadoxTransaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + Table17.TableName;
    Query.Open;
    Field := Query.FieldByName('Nummer');
    if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
      ftLargeint]) then
      raise EDatabaseError.Create('Ungueltiger Typ des Feldes Nummer.');
    Query.FieldByName('Name');
    Query.FieldByName('Vornamen');
    Query.First;
    while not Query.EOF do
    begin
      for FieldName in DisplayTextFields do
      begin
        Field := Query.FindField(FieldName);
        if (Field is TStringField) and not Field.IsNull and
           (TStringField(Field).CodePage <> CP_UTF8) then
        begin
          Value := Field.AsString;
          for Index := 1 to Length(Value) do
            if Ord(Value[Index]) > 127 then
              raise EDatabaseError.CreateFmt(
                'Nicht-ASCII-Daten im Feld %s werden nicht unterstuetzt.',
                [FieldName]);
        end;
      end;
      Query.Next;
    end;
    Query.First;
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

function TGenealogyDataModule.IsConfiguredPersonSelection(
  ASource: TDataSource): Boolean;
begin
  Result := (ASource <> nil) and (ASource = FConfiguredSelectionSource) and
    (FConfiguredSelectionQuery <> nil) and
    (ASource.DataSet = FConfiguredSelectionQuery) and
    FConfiguredSelectionQuery.Active and FConfiguredSelectionQuery.ReadOnly and
    (FConfiguredSelectionQuery.SQLConnection = FParadoxConnection) and
    (FConfiguredSelectionQuery.SQLTransaction = FParadoxTransaction) and
    Assigned(FParadoxConnection) and FParadoxConnection.Connected and
    FParadoxConnection.ReadOnlyAccess and Assigned(FParadoxTransaction) and
    (FParadoxTransaction.Database = FParadoxConnection) and
    FParadoxTransaction.Active and not ASource.AutoEdit and
    not FConfiguredSelectionQuery.CanModify;
end;

function TGenealogyDataModule.ReadOnlyPersonSelectionDirectory: string;
begin
  Result := '';
  if Assigned(FParadoxConnection) and FParadoxConnection.Connected and
     FParadoxConnection.ReadOnlyAccess and
     Assigned(FParadoxTransaction) and FParadoxTransaction.Active and
     (FParadoxTransaction.Database = FParadoxConnection) then
    Result := ExpandFileName(FParadoxConnection.DatabaseName);
end;

function TGenealogyDataModule.ReadConfiguredPersonPictures(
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

function TGenealogyDataModule.SelectConfiguredPersonNumber(ASource: TDataSource;
  ANumber: LongInt): TConfiguredPersonNumberResult;
var
  Query: TSQLQuery;
  OriginalBookmark, MatchBookmark: TBookmark;
  NumberField: TField;
  Count: Integer;
begin
  Result := cpnUnavailable;
  if FConfiguredSelectionSearchActive then Exit;
  FConfiguredSelectionSearchActive := True;
  try
    if (ANumber <= 0) or (ASource = nil) or
       (ASource <> FConfiguredSelectionSource) or
       (FConfiguredSelectionQuery = nil) or
       (ASource.DataSet <> FConfiguredSelectionQuery) or
       not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
       FConfiguredSelectionQuery.CanModify then
      Exit;
    Query := FConfiguredSelectionQuery;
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
      Query.FreeBookmark(MatchBookmark);
      Query.FreeBookmark(OriginalBookmark);
    end;
  finally
    FConfiguredSelectionSearchActive := False;
  end;
end;

function ConfiguredParentReference(Query: TSQLQuery;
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

function TGenealogyDataModule.SelectConfiguredParent(ASource: TDataSource;
  AParent: TConfiguredParentKind): TConfiguredParentResult;
var
  ParentInfo: TConfiguredParentInfo;
  NumberResult: TConfiguredPersonNumberResult;
begin
  Result := cprUnavailable;
  if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
     (FConfiguredSelectionQuery = nil) or
     (ASource.DataSet <> FConfiguredSelectionQuery) or
     not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
     FConfiguredSelectionQuery.CanModify then
    Exit;
  ParentInfo := ConfiguredParentReference(FConfiguredSelectionQuery, AParent);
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

procedure TGenealogyDataModule.GetConfiguredParentDetails(ASource: TDataSource;
  out AFather, AMother: TConfiguredParentInfo);
var
  Father, Mother: TConfiguredParentInfo;
  Lookup: TSQLQuery;
  NumberField, SurnameField, GivenNamesField: TField;
  FatherCount, MotherCount: Integer;
  Number: Int64;

  function SafeText(Field: TField): string;
  var
    I: Integer;
  begin
    if Field.IsNull then Exit('');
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
      ParentInfo.Status := cprFound;
    end
    else
    begin
      ParentInfo.Surname := '';
      ParentInfo.GivenNames := '';
      ParentInfo.Status := cprAmbiguous;
    end;
  end;

begin
  AFather := Default(TConfiguredParentInfo);
  AMother := Default(TConfiguredParentInfo);
  AFather.Status := cprUnavailable;
  AMother.Status := cprUnavailable;
  if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
     (FConfiguredSelectionQuery = nil) or
     (ASource.DataSet <> FConfiguredSelectionQuery) or
     not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
     FConfiguredSelectionQuery.CanModify then
    Exit;
  Father := ConfiguredParentReference(FConfiguredSelectionQuery, cpFather);
  Mother := ConfiguredParentReference(FConfiguredSelectionQuery, cpMother);
  if (Father.Status = cprNotFound) or (Mother.Status = cprNotFound) then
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
      while not Lookup.EOF do
      begin
        if not NumberField.IsNull then
        begin
          Number := NumberField.AsLargeInt;
          if (Father.Number > 0) and (Number = Father.Number) then
            AcceptMatch(Father, FatherCount);
          if (Mother.Number > 0) and (Number = Mother.Number) then
            AcceptMatch(Mother, MotherCount);
        end;
        Lookup.Next;
      end;
    finally
      Lookup.Free;
    end;
  end;
  AFather := Father;
  AMother := Mother;
end;

function TGenealogyDataModule.GetConfiguredSiblings(ASource: TDataSource;
  out AFather, AMother: TConfiguredParentResult;
  out ASiblings: TConfiguredSiblings;
  out AAmbiguousRows: Boolean): TConfiguredSiblingStatus;
var
  Father, Mother: TConfiguredParentInfo;
  Lookup: TSQLQuery;
  Counts: TPersonNumberCounts;
  NumberField, FatherField, MotherField, SurnameField, GivenNamesField: TField;
  CurrentNumber, Number: Int64;
  Candidates, Rows: TConfiguredSiblings;
  CandidateCount, RowCount, Occurrences, I: Integer;
  SharedFather, SharedMother: Boolean;

  function IntegerField(Field: TField): Boolean;
  begin
    Result := (Field <> nil) and
      (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]);
  end;

  function MatchesParent(Field: TField; const ParentInfo: TConfiguredParentInfo;
    PersonNumber: Int64): Boolean;
  var
    Ref: Int64;
  begin
    Result := False;
    if (ParentInfo.Status <> cprNotFound) or not IntegerField(Field) or
       Field.IsNull then Exit;
    Ref := Field.AsLargeInt;
    Result := (Ref = ParentInfo.Number) and (Ref <> PersonNumber);
  end;

  function SafeText(Field: TField): string;
  var
    J: Integer;
  begin
    if Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for J := 1 to Length(Result) do
        if Ord(Result[J]) > 127 then
          raise EDatabaseError.Create('Nicht-ASCII-Geschwistername wird nicht unterstuetzt.');
  end;

  function CountOf(PersonNumber: LongInt): Integer;
  begin
    if not Counts.TryGetValue(PersonNumber, Result) then Result := 0;
  end;

  procedure ResolveParent(var ParentInfo: TConfiguredParentInfo);
  begin
    if ParentInfo.Status <> cprNotFound then Exit;
    case CountOf(ParentInfo.Number) of
      0: ParentInfo.Status := cprNotFound;
      1: ParentInfo.Status := cprFound;
      else ParentInfo.Status := cprAmbiguous;
    end;
  end;

begin
  Result := cssUnavailable;
  AFather := cprUnavailable;
  AMother := cprUnavailable;
  ASiblings := nil;
  AAmbiguousRows := False;
  if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
     (FConfiguredSelectionQuery = nil) or
     (ASource.DataSet <> FConfiguredSelectionQuery) or
     not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
     FConfiguredSelectionQuery.CanModify then Exit;
  if FConfiguredSelectionQuery.IsEmpty then Exit(cssNoPerson);
  NumberField := FConfiguredSelectionQuery.FieldByName('Nummer');
  if NumberField.IsNull then Exit(cssInvalidPerson);
  CurrentNumber := NumberField.AsLargeInt;
  if (CurrentNumber <= 0) or (CurrentNumber > High(LongInt)) then
    Exit(cssInvalidPerson);
  Father := ConfiguredParentReference(FConfiguredSelectionQuery, cpFather);
  Mother := ConfiguredParentReference(FConfiguredSelectionQuery, cpMother);
  Counts := TPersonNumberCounts.Create;
  try
    Lookup := TSQLQuery.Create(Self);
    try
      Lookup.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Lookup.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Lookup.ReadOnly := True;
      Lookup.SQL.Assign(FConfiguredSelectionQuery.SQL);
      Lookup.Open;
      NumberField := Lookup.FieldByName('Nummer');
      FatherField := Lookup.FindField('Vater');
      MotherField := Lookup.FindField('Mutter');
      if (Father.Status = cprNotFound) and not IntegerField(FatherField) then
        if FatherField = nil then Father.Status := cprFieldMissing
        else Father.Status := cprInvalid;
      if (Mother.Status = cprNotFound) and not IntegerField(MotherField) then
        if MotherField = nil then Mother.Status := cprFieldMissing
        else Mother.Status := cprInvalid;
      SurnameField := Lookup.FieldByName('Name');
      GivenNamesField := Lookup.FieldByName('Vornamen');
      CandidateCount := 0;
      while not Lookup.EOF do
      begin
        if not NumberField.IsNull then
        begin
          Number := NumberField.AsLargeInt;
          if (Number > 0) and (Number <= High(LongInt)) then
          begin
            if Counts.TryGetValue(LongInt(Number), Occurrences) then
              Counts.Items[LongInt(Number)] := Occurrences + 1
            else
              Counts.Add(LongInt(Number), 1);
            SharedFather := MatchesParent(FatherField, Father, Number);
            SharedMother := MatchesParent(MotherField, Mother, Number);
            if (Number <> CurrentNumber) and (SharedFather or SharedMother) then
            begin
              if CandidateCount = Length(Candidates) then
                SetLength(Candidates, CandidateCount * 2 + 8);
              Candidates[CandidateCount].Number := LongInt(Number);
              Candidates[CandidateCount].Surname := SafeText(SurnameField);
              Candidates[CandidateCount].GivenNames := SafeText(GivenNamesField);
              Candidates[CandidateCount].SharedFather := SharedFather;
              Candidates[CandidateCount].SharedMother := SharedMother;
              Inc(CandidateCount);
            end;
          end;
        end;
        Lookup.Next;
      end;
    finally
      Lookup.Free;
    end;
    if CountOf(LongInt(CurrentNumber)) <> 1 then
      Exit(cssAmbiguousPerson);
    ResolveParent(Father);
    ResolveParent(Mother);
    RowCount := 0;
    SetLength(Rows, CandidateCount);
    for I := 0 to CandidateCount - 1 do
    begin
      Candidates[I].SharedFather := Candidates[I].SharedFather and
        (Father.Status = cprFound);
      Candidates[I].SharedMother := Candidates[I].SharedMother and
        (Mother.Status = cprFound);
      if not (Candidates[I].SharedFather or Candidates[I].SharedMother) then
        Continue;
      if CountOf(Candidates[I].Number) <> 1 then
      begin
        AAmbiguousRows := True;
        Continue;
      end;
      Rows[RowCount] := Candidates[I];
      Inc(RowCount);
    end;
    SetLength(Rows, RowCount);
    AFather := Father.Status;
    AMother := Mother.Status;
    ASiblings := Rows;
    Result := cssAvailable;
  finally
    Counts.Free;
  end;
end;

function TGenealogyDataModule.GetConfiguredChildren(ASource: TDataSource;
  out AFatherField, AMotherField: TConfiguredChildFieldStatus;
  out AChildren: TConfiguredChildren;
  out AAmbiguousRows: Boolean): TConfiguredChildrenStatus;
var
  Query: TSQLQuery;
  Counts: TPersonNumberCounts;
  NumberField, FatherField, MotherField, SurnameField, GivenField: TField;
  CurrentNumber, Number: Int64;
  Candidates, Rows: TConfiguredChildren;
  CandidateCount, RowCount, Occurrences, I: Integer;
  AsFather, AsMother: Boolean;

  function FieldStatus(Field: TField): TConfiguredChildFieldStatus;
  begin
    if Field = nil then Exit(ccfMissing);
    if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
      ftLargeint]) then Exit(ccfInvalid);
    Result := ccfAvailable;
  end;

  function SafeText(Field: TField): string;
  var
    J: Integer;
  begin
    if Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
      for J := 1 to Length(Result) do
        if Ord(Result[J]) > 127 then
          raise EDatabaseError.Create('Nicht-ASCII-Kindername wird nicht unterstuetzt.');
  end;

  function CountOf(PersonNumber: LongInt): Integer;
  begin
    if not Counts.TryGetValue(PersonNumber, Result) then Result := 0;
  end;

begin
  Result := ccsUnavailable;
  AFatherField := ccfMissing;
  AMotherField := ccfMissing;
  AChildren := nil;
  AAmbiguousRows := False;
  if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
     (FConfiguredSelectionQuery = nil) or
     (ASource.DataSet <> FConfiguredSelectionQuery) or
     not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
     FConfiguredSelectionQuery.CanModify then Exit;
  if FConfiguredSelectionQuery.IsEmpty then Exit(ccsNoPerson);
  NumberField := FConfiguredSelectionQuery.FieldByName('Nummer');
  if NumberField.IsNull then Exit(ccsInvalidPerson);
  CurrentNumber := NumberField.AsLargeInt;
  if (CurrentNumber <= 0) or (CurrentNumber > High(LongInt)) then
    Exit(ccsInvalidPerson);
  Counts := TPersonNumberCounts.Create;
  try
    Query := TSQLQuery.Create(Self);
    try
      Query.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Query.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Query.ReadOnly := True;
      Query.SQL.Assign(FConfiguredSelectionQuery.SQL);
      Query.Open;
      NumberField := Query.FieldByName('Nummer');
      FatherField := Query.FindField('Vater');
      MotherField := Query.FindField('Mutter');
      AFatherField := FieldStatus(FatherField);
      AMotherField := FieldStatus(MotherField);
      SurnameField := Query.FieldByName('Name');
      GivenField := Query.FieldByName('Vornamen');
      CandidateCount := 0;
      while not Query.EOF do
      begin
        if not NumberField.IsNull then
        begin
          Number := NumberField.AsLargeInt;
          if (Number > 0) and (Number <= High(LongInt)) then
          begin
            if Counts.TryGetValue(LongInt(Number), Occurrences) then
              Counts.Items[LongInt(Number)] := Occurrences + 1
            else Counts.Add(LongInt(Number), 1);
            AsFather := (AFatherField = ccfAvailable) and
              not FatherField.IsNull and (FatherField.AsLargeInt = CurrentNumber);
            AsMother := (AMotherField = ccfAvailable) and
              not MotherField.IsNull and (MotherField.AsLargeInt = CurrentNumber);
            if (Number <> CurrentNumber) and (AsFather or AsMother) then
            begin
              if CandidateCount = Length(Candidates) then
                SetLength(Candidates, CandidateCount * 2 + 8);
              Candidates[CandidateCount].Number := LongInt(Number);
              Candidates[CandidateCount].Surname := SafeText(SurnameField);
              Candidates[CandidateCount].GivenNames := SafeText(GivenField);
              Candidates[CandidateCount].AsFather := AsFather;
              Candidates[CandidateCount].AsMother := AsMother;
              Inc(CandidateCount);
            end;
          end;
        end;
        Query.Next;
      end;
    finally
      Query.Free;
    end;
    if CountOf(LongInt(CurrentNumber)) <> 1 then Exit(ccsAmbiguousPerson);
    RowCount := 0;
    SetLength(Rows, CandidateCount);
    for I := 0 to CandidateCount - 1 do
      if CountOf(Candidates[I].Number) <> 1 then
        AAmbiguousRows := True
      else
      begin
        Rows[RowCount] := Candidates[I];
        Inc(RowCount);
      end;
    SetLength(Rows, RowCount);
    AChildren := Rows;
    Result := ccsAvailable;
  finally
    Counts.Free;
  end;
end;

function TGenealogyDataModule.GetConfiguredPartnerships(ASource: TDataSource;
  out APartnerships: TConfiguredPartnerships): TConfiguredPartnershipStatus;
var
  Query: TSQLQuery;
  People: TConfiguredPersonMap;
  Person: TConfiguredParentInfo;
  Rows: TConfiguredPartnerships;
  NumberField, SurnameField, GivenField, OwnerField, PartnerField,
    KindField, YearField: TField;
  CurrentNumber, Number: Int64;
  Count: Integer;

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

begin
  APartnerships := nil;
  Result := cpsUnavailable;
  if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
     (FConfiguredSelectionQuery = nil) or
     (ASource.DataSet <> FConfiguredSelectionQuery) or
     not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
     FConfiguredSelectionQuery.CanModify then Exit;
  if FConfiguredSelectionQuery.IsEmpty then Exit(cpsNoPerson);
  NumberField := FConfiguredSelectionQuery.FieldByName('Nummer');
  if NumberField.IsNull then Exit(cpsInvalidPerson);
  CurrentNumber := NumberField.AsLargeInt;
  if (CurrentNumber <= 0) or (CurrentNumber > High(LongInt)) then
    Exit(cpsInvalidPerson);
  People := TConfiguredPersonMap.Create;
  try
    Query := TSQLQuery.Create(Self);
    try
      Query.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Query.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Query.ReadOnly := True;
      Query.SQL.Assign(FConfiguredSelectionQuery.SQL);
      Query.Open;
      NumberField := Query.FieldByName('Nummer');
      SurnameField := Query.FieldByName('Name');
      GivenField := Query.FieldByName('Vornamen');
      while not Query.EOF do
      begin
        if not NumberField.IsNull then
        begin
          Number := NumberField.AsLargeInt;
          if (Number > 0) and (Number <= High(LongInt)) then
          begin
            if People.TryGetValue(LongInt(Number), Person) then
            begin
              Person.Status := cprAmbiguous;
              Person.Surname := '';
              Person.GivenNames := '';
              People.Items[LongInt(Number)] := Person;
            end
            else
            begin
              Person := Default(TConfiguredParentInfo);
              Person.Status := cprFound;
              Person.Surname := SafeText(SurnameField);
              Person.GivenNames := SafeText(GivenField);
              People.Add(LongInt(Number), Person);
            end;
          end;
        end;
        Query.Next;
      end;
    finally
      Query.Free;
    end;
    if not People.TryGetValue(LongInt(CurrentNumber), Person) or
       (Person.Status <> cprFound) then Exit(cpsAmbiguousPerson);
    Query := TSQLQuery.Create(Self);
    try
      Query.SQLConnection := FConfiguredSelectionQuery.SQLConnection;
      Query.SQLTransaction := FConfiguredSelectionQuery.SQLTransaction;
      Query.ReadOnly := True;
      Query.SQL.Text := 'SELECT * FROM ' + Table5.TableName;
      Query.Open;
      OwnerField := Query.FindField('Nummer');
      if not IntegerField(OwnerField) then Exit(cpsInvalidTable);
      PartnerField := Query.FindField('Epnum');
      KindField := Query.FindField('Verbind');
      YearField := Query.FindField('Hjahr');
      Count := 0;
      Rows := nil;
      while not Query.EOF do
      begin
        if not OwnerField.IsNull and (OwnerField.AsLargeInt = CurrentNumber) then
        begin
          if Count = Length(Rows) then SetLength(Rows, Count * 2 + 8);
          Rows[Count] := Default(TConfiguredPartnership);
          Rows[Count].KindAvailable := KindField <> nil;
          Rows[Count].YearAvailable := YearField <> nil;
          Rows[Count].Kind := SafeText(KindField);
          Rows[Count].Year := SafeText(YearField);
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
              if People.TryGetValue(LongInt(Number), Person) then
              begin
                Rows[Count].PartnerStatus := Person.Status;
                Rows[Count].Surname := Person.Surname;
                Rows[Count].GivenNames := Person.GivenNames;
              end
              else Rows[Count].PartnerStatus := cprNotFound;
            end;
          end;
          Inc(Count);
        end;
        Query.Next;
      end;
      SetLength(Rows, Count);
      APartnerships := Rows;
      Result := cpsAvailable;
    finally
      Query.Free;
    end;
  finally
    People.Free;
  end;
end;

function TGenealogyDataModule.SelectConfiguredPersonName(ASource: TDataSource;
  const ASurname, AGivenNames: string; ANext: Boolean): TConfiguredPersonNameResult;
var
  Query: TSQLQuery;
  OriginalBookmark: TBookmark;
  Surname, GivenNames: string;
  SurnameField, GivenNamesField: TField;

  function Matches: Boolean;
  begin
    Result := ((Surname = '') or
      (Pos(Surname, UTF8LowerCase(SurnameField.AsString)) = 1)) and
      ((GivenNames = '') or
      (Pos(GivenNames, UTF8LowerCase(GivenNamesField.AsString)) = 1));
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
    if (ASource = nil) or (ASource <> FConfiguredSelectionSource) or
       (FConfiguredSelectionQuery = nil) or
       (ASource.DataSet <> FConfiguredSelectionQuery) or
       not FConfiguredSelectionQuery.Active or ASource.AutoEdit or
       FConfiguredSelectionQuery.CanModify then
      Exit;
    Query := FConfiguredSelectionQuery;
    if Query.IsEmpty then Exit(cnsNotFound);
    OriginalBookmark := Query.GetBookmark;
    try
      if not Query.BookmarkValid(OriginalBookmark) then
        raise EDatabaseError.Create('Die aktuelle Person kann nicht gesichert werden.');
      SurnameField := Query.FieldByName('Name');
      GivenNamesField := Query.FieldByName('Vornamen');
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

procedure TGenealogyDataModule.CloseDataAccess;
var
  Index: Integer;
  Table: TSQLTable;
  Query: TSQLQuery;
begin
  Inc(FDataAccessGeneration);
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
  if Assigned(FParadoxTransaction) and FParadoxTransaction.Active then
    FParadoxTransaction.Rollback;
  if FParadoxConnection.Connected then
    FParadoxConnection.Connected := False;
  FreeAndNil(FParadoxTransaction);
  FreeAndNil(FParadoxConnection);
end;

destructor TGenealogyDataModule.Destroy;
begin
  try
    CloseDataAccess;
  finally
    inherited Destroy;
  end;
end;

destructor TGenealogyTenantSession.Destroy;
begin
  FreeAndNil(FActiveDataModule);
  inherited Destroy;
end;

function TGenealogyTenantSession.PrepareReadOnlyTenant(
  const ADataDirectory: string): TGenealogyDataModule;
begin
  Result := TGenealogyDataModule.Create(nil);
  try
    Result.InitializeReadOnlyPersonSelection(ADataDirectory);
  except
    FreeAndNil(Result);
    raise;
  end;
end;

procedure TGenealogyTenantSession.ActivatePreparedTenant(
  var Candidate: TGenealogyDataModule);
var
  Previous: TGenealogyDataModule;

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

end.
