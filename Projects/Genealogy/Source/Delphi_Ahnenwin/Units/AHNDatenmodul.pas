unit AHNDatenmodul;

{-------------------------------------------------------------------------------
  AHNDatenmodul (formerly Unit2) - TDataModule2, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit2.pas and the original resource
  Source\Projects_AhnenWin\DataModule2.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, DB, DBTables, DBCommon, Forms, Controls, Grids, AHNHelpers,
   AHNPersonenlisteVertrag, AHNSpitzbasisVertrag;

type
  TSpitzbasisTabellenZustand = record
    WarAktiv: Boolean;
    IndexName: string;
    Filter: string;
    Gefiltert: Boolean;
    Marke: TBookmark;
    MarkeGueltig: Boolean;
    ControlsDeaktiviert: Boolean;
    Erfasst: Boolean;
  end;

  TDataModule2 = class(TDataModule)
  private
    FPersonenlistenAktuelleNummer: Integer;
    FPersonenlistenTable1ControlsDisabled: Boolean;
    FPersonenlistenTable5ControlsDisabled: Boolean;
    FSpitzbasisScanAktiv: Boolean;
    FSpitzbasisZustandGesichert: Boolean;
    FSpitzbasisTable8Zustand: TSpitzbasisTabellenZustand;
    FSpitzbasisTable9Zustand: TSpitzbasisTabellenZustand;
    FSpitzbasisTable18Zustand: TSpitzbasisTabellenZustand;
    FSpitzbasisTable24Zustand: TSpitzbasisTabellenZustand;
    procedure MerkeSpitzbasisTabellenzustand(ATabelle: TTable;
      var AZustand: TSpitzbasisTabellenZustand);
    procedure StelleSpitzbasisTabellenzustandWiederHer(ATabelle: TTable;
      var AZustand: TSpitzbasisTabellenZustand);
  published
    DataSource1: TDataSource; //58
    Table1: TTable; //5C
    Table2: TTable; //60
    DataSource2: TDataSource; //64
    DataSource3: TDataSource; //68
    Table3: TTable; //6C
    DataSource4: TDataSource; //70
    Table4: TTable; //74
    Table4Num: TIntegerField; //78
    DataSource5: TDataSource; //7C
    Table5: TTable; //80
    DataSource6: TDataSource; //84
    Table6: TTable; //88
    DataSource7: TDataSource; //8C
    Table7: TTable; //90
    DataSource8: TDataSource; //94
    Table8: TTable; //98
    Table9: TTable; //9C
    DataSource9: TDataSource; //A0
    Table10: TTable; //A4
    DataSource10: TDataSource; //A8
    Query1: TQuery; //AC
    Table11: TTable; //B0
    DataSource11: TDataSource; //B4
    Table11FELD001: TStringField; //B8
    Table11FELD002: TStringField; //BC
    Table11FELD003: TStringField; //C0
    Table11Nr: TIntegerField; //C4
    Table12: TTable; //C8
    Table13: TTable; //CC
    DataSource12: TDataSource; //D0
    DataSource13: TDataSource; //D4
    Table2Ort: TStringField; //D8
    DataSource14: TDataSource; //DC
    Table14: TTable; //E0
    DataSource15: TDataSource; //E4
    Table15: TTable; //E8
    Table16: TTable; //EC
    DataSource16: TDataSource; //F0
    Table16Nn: TAutoIncField; //F4
    Table16Nummer: TIntegerField; //F8
    Table16Name: TStringField; //FC
    Table16Gebtag: TStringField; //100
    Table16Gebmonat: TStringField; //104
    Table16Gebjahr: TStringField; //108
    Table16Gebort: TStringField; //10C
    Table16Sttag: TStringField; //110
    Table16Stmonat: TStringField; //114
    Table16Stjahr: TStringField; //118
    Table16Stort: TStringField; //11C
    Table16Htag: TStringField; //120
    Table16Hmonat: TStringField; //124
    Table16Hjahr: TStringField; //128
    Table16Hort: TStringField; //12C
    Table16Hname: TStringField; //130
    Table16Geschlecht: TStringField; //134
    DataSource17: TDataSource; //138
    Table17: TTable; //13C
    Table18: TTable; //140
    DataSource18: TDataSource; //144
    Table19: TTable; //148
    DataSource19: TDataSource; //14C
    Table19TX: TStringField; //150
    Table19ABK: TStringField; //154
    Table20: TTable; //158
    DataSource20: TDataSource; //15C
    Table20GV: TStringField; //160
    Table20MNR: TStringField; //164
    Table20NAME: TStringField; //168
    Table20BEKENN: TStringField; //16C
    Table20STAAT: TStringField; //170
    Table20PLZ_KZ: TStringField; //174
    Table20ORT: TStringField; //178
    Table20TER: TStringField; //17C
    Table20MK: TStringField; //180
    Table20VON: TStringField; //184
    Table20BIS: TStringField; //188
    Table20ZTRL: TStringField; //18C
    Table20KORRDAT: TStringField; //190
    Table20STD: TStringField; //194
    Table21: TTable; //198
    DataSource21: TDataSource; //19C
    Table21Name: TStringField; //1A0
    Table21Ort: TStringField; //1A4
    Table21Zeit: TStringField; //1A8
    Table21N: TAutoIncField; //1AC
    Table21Bekenn: TStringField; //1B0
    Table22: TTable; //1B4
    DataSource22: TDataSource; //1B8
    Table22No: TStringField; //1BC
    Table22Zus: TMemoField; //1C0
    Table23: TTable; //1C4
    DataSource23: TDataSource; //1C8
    DataSource24: TDataSource; //1CC
    Table24: TTable; //1D0
    DataSource25: TDataSource; //1D4
    DataSource26: TDataSource; //1D8
    Table25: TTable; //1DC
    Table26: TTable; //1E0
    Table14Nr: TAutoIncField; //1E4
    Table14Zeile: TMemoField; //1E8
    Table14Nm: TStringField; //1EC
    Table14Nm2: TStringField; //1F0
    Table14Nm3: TStringField; //1F4
    Table27: TTable; //1F8
    DataSource27: TDataSource; //1FC
    Table27Nr: TAutoIncField; //200
    Table27Dsn: TIntegerField; //204
    Table27Kn: TStringField; //208
    Table27Namvorn: TStringField; //20C
    Table27Geb: TStringField; //210
    Table27Sterb: TStringField; //214
    Table27Kmt: TStringField; //218
    Table28: TTable; //21C
    DataSource28: TDataSource; //220
    Table24Pp: TIntegerField; //224
    Table24Lfdn: TIntegerField; //228
    Table24Nummer: TIntegerField; //22C
    Table24Kek: TFloatField; //230
    Table24Gen: TIntegerField; //234
    Table24Kekr: TFloatField; //238
    Table24Geschlecht: TStringField; //23C
    Table24Hd: TStringField; //240
    Table12Name: TStringField; //244
    Table29: TTable; //248
    DataSource29: TDataSource; //24C
    Table28N: TAutoIncField; //250
    Table28Nr: TIntegerField; //254
    Table28Bn: TIntegerField; //258
    Table28Ep: TIntegerField; //25C
    Table28Elt: TIntegerField; //260
    Table28Absz: TIntegerField; //264
    Table28Ord: TIntegerField; //268
    Table28K: TStringField; //26C
    Table28E: TIntegerField; //270
    Table30: TTable; //274
    DataSource30: TDataSource; //278
    Table30N: TAutoIncField; //27C
    Table30Nr: TIntegerField; //280
    Table30Bn: TIntegerField; //284
    Table30Ep: TIntegerField; //288
    Table30Elt: TIntegerField; //28C
    Table30Absz: TIntegerField; //290
    Table30Ord: TIntegerField; //294
    Table30K: TStringField; //298
    Table30E: TIntegerField; //29C
    Table28Lf: TIntegerField; //2A0
    Table31: TTable; //2A4
    DataSource31: TDataSource; //2A8
    Table31Nummer: TIntegerField; //2AC
    Table31Av: TIntegerField; //2B0
    Table31Am: TIntegerField; //2B4
    Table32: TTable; //2B8
    DataSource32: TDataSource; //2BC
    Table32N: TAutoIncField; //2C0
    Table32Fv: TStringField; //2C4
    Table32Fm: TStringField; //2C8
    Table32Fk: TStringField; //2CC
    Table32Fn: TStringField; //2D0
    Table32H: TStringField; //2D4
    Table32Ho: TStringField; //2D8
    Table32S: TStringField; //2DC
    Table32So: TStringField; //2E0
    Table32Sch: TStringField; //2E4
    Table32Scho: TStringField; //2E8
    Table32Vb: TStringField; //2EC
    Table32Indj: TStringField; //2F0
    Table32Indm: TStringField; //2F4
    Table32Hq: TStringField; //2F8
    Table32Sq: TStringField; //2FC
    Table32Schq: TStringField; //300
    Table25Z: TAutoIncField; //304
    Table25N: TIntegerField; //308
    Table25A: TIntegerField; //30C
    Table32Htz: TStringField; //310
    Table32Stz: TStringField; //314
    DataSource33: TDataSource; //318
    Table33: TTable; //31C
    Table33Typ: TStringField; //320
    Table33Inh: TMemoField; //324
    Table26Z: TAutoIncField; //328
    Table26Nr: TIntegerField; //32C
    Table26Inh: TStringField; //330
    Table26Inh2: TMemoField; //334
    Table26Alt: TStringField; //338
    Table34: TTable; //33C
    DataSource34: TDataSource; //340
    Table34Ort: TStringField; //344
    Table34PLZ: TStringField; //348
    Table34Land: TStringField; //34C
    Table34RegBez: TStringField; //350
    Table34FOKO_ID: TStringField; //354
    Table34Bland: TStringField; //358
    Table34Gde: TStringField; //35C
    Table34Pfr: TStringField; //360
    Table34Lkr: TStringField; //364
    Table34Abk: TStringField; //368
    Table34Lg: TStringField; //36C
    Table34Bg: TStringField; //370
    Table34Maid: TStringField; //374
    Table29Quelle: TStringField; //378
    DataSource35: TDataSource; //37C
    Table35: TTable; //380
    Table35NN: TAutoIncField; //384
    Table35Occ: TStringField; //388
    DataSource36: TDataSource; //38C
    Table36: TTable; //390
    Table36Nr: TAutoIncField; //394
    Table36Nm: TIntegerField; //398
    Table36Prob: TStringField; //39C
    Table36Eh: TStringField; //3A0
    Table36Ix: TStringField; //3A4
    Table36Nam: TStringField; //3A8
    Table36Aus: TIntegerField; //3AC
    Table10Numr: TAutoIncField; //3B0
    Table10Nummer: TIntegerField; //3B4
    Table10Epnum: TIntegerField; //3B8
    Table10Htag: TStringField; //3BC
    Table10Hmonat: TStringField; //3C0
    Table10Hjahr: TStringField; //3C4
    Table10Hort: TStringField; //3C8
    Table10Trauz: TStringField; //3CC
    Table10Satag: TStringField; //3D0
    Table10Samonat: TStringField; //3D4
    Table10Sajahr: TStringField; //3D8
    Table10Saort: TStringField; //3DC
    Table10Satrauz: TStringField; //3E0
    Table10Verbind: TStringField; //3E4
    Table10Schtag: TStringField; //3E8
    Table10Schmonat: TStringField; //3EC
    Table10Schjahr: TStringField; //3F0
    Table10Schort: TStringField; //3F4
    Table10Hqu: TStringField; //3F8
    Table10Saqu: TStringField; //3FC
    Table10Schqu: TStringField; //400
    Table10Indj: TStringField; //404
    Table10Indm: TStringField; //408
    Table5Numr: TAutoIncField; //40C
    Table5Nummer: TIntegerField; //410
    Table5Epnum: TIntegerField; //414
    Table5Htag: TStringField; //418
    Table5Hmonat: TStringField; //41C
    Table5Hjahr: TStringField; //420
    Table5Hort: TStringField; //424
    Table5Trauz: TStringField; //428
    Table5Satag: TStringField; //42C
    Table5Samonat: TStringField; //430
    Table5Sajahr: TStringField; //434
    Table5Saort: TStringField; //438
    Table5Satrauz: TStringField; //43C
    Table5Verbind: TStringField; //440
    Table5Schtag: TStringField; //444
    Table5Schmonat: TStringField; //448
    Table5Schjahr: TStringField; //44C
    Table5Schort: TStringField; //450
    Table5Hqu: TStringField; //454
    Table5Saqu: TStringField; //458
    Table5Schqu: TStringField; //45C
    Table5Indj: TStringField; //460
    Table5Indm: TStringField; //464
    Table15Numr: TAutoIncField; //468
    Table15Nummer: TIntegerField; //46C
    Table15Epnum: TIntegerField; //470
    Table15Htag: TStringField; //474
    Table15Hmonat: TStringField; //478
    Table15Hjahr: TStringField; //47C
    Table15Hort: TStringField; //480
    Table15Trauz: TStringField; //484
    Table15Satag: TStringField; //488
    Table15Samonat: TStringField; //48C
    Table15Sajahr: TStringField; //490
    Table15Saort: TStringField; //494
    Table15Satrauz: TStringField; //498
    Table15Verbind: TStringField; //49C
    Table15Schtag: TStringField; //4A0
    Table15Schmonat: TStringField; //4A4
    Table15Schjahr: TStringField; //4A8
    Table15Schort: TStringField; //4AC
    Table15Hqu: TStringField; //4B0
    Table15Saqu: TStringField; //4B4
    Table15Schqu: TStringField; //4B8
    Table15Indj: TStringField; //4BC
    Table15Indm: TStringField; //4C0
    Table18Numr: TAutoIncField; //4C4
    Table18Nummer: TIntegerField; //4C8
    Table18Epnum: TIntegerField; //4CC
    Table18Htag: TStringField; //4D0
    Table18Hmonat: TStringField; //4D4
    Table18Hjahr: TStringField; //4D8
    Table18Hort: TStringField; //4DC
    Table18Trauz: TStringField; //4E0
    Table18Satag: TStringField; //4E4
    Table18Samonat: TStringField; //4E8
    Table18Sajahr: TStringField; //4EC
    Table18Saort: TStringField; //4F0
    Table18Satrauz: TStringField; //4F4
    Table18Verbind: TStringField; //4F8
    Table18Schtag: TStringField; //4FC
    Table18Schmonat: TStringField; //500
    Table18Schjahr: TStringField; //504
    Table18Schort: TStringField; //508
    Table18Hqu: TStringField; //50C
    Table18Saqu: TStringField; //510
    Table18Schqu: TStringField; //514
    Table18Indj: TStringField; //518
    Table18Indm: TStringField; //51C
    Table37: TTable; //520
    DataSource37: TDataSource; //524
    Table37Hofname: TStringField; //528
    DataSource38: TDataSource; //52C
    Table38: TTable; //530
    Table1Nummer: TIntegerField; //534
    Table1Vater: TIntegerField; //538
    Table1Mutter: TIntegerField; //53C
    Table1Name: TStringField; //540
    Table1Vornamen: TStringField; //544
    Table1Geschlecht: TStringField; //548
    Table1Religion: TStringField; //54C
    Table1Beruf: TStringField; //550
    Table1Gebtag: TStringField; //554
    Table1Gebmonat: TStringField; //558
    Table1Gebjahr: TStringField; //55C
    Table1Gebort: TStringField; //560
    Table1Tauftag: TStringField; //564
    Table1Taufmonat: TStringField; //568
    Table1Taufjahr: TStringField; //56C
    Table1Taufort: TStringField; //570
    Table1Taufpat: TStringField; //574
    Table1Lebensort: TStringField; //578
    Table1Sttag: TStringField; //57C
    Table1Stmonat: TStringField; //580
    Table1Stjahr: TStringField; //584
    Table1Stort: TStringField; //588
    Table1Todesurs: TStringField; //58C
    Table1Begtag: TStringField; //590
    Table1Begmonat: TStringField; //594
    Table1Begjahr: TStringField; //598
    Table1Begort: TStringField; //59C
    Table1Quelleg: TStringField; //5A0
    Table1Quellet: TStringField; //5A4
    Table1Quelles: TStringField; //5A8
    Table1Quelleb: TStringField; //5AC
    Table1Kommentar: TMemoField; //5B0
    Table1Lebt: TStringField; //5B4
    Table1Bild: TGraphicField; //5B8
    Table1Namex: TStringField; //5BC
    Table1IDNR: TStringField; //5C0
    Table1Kistat: TStringField; //5C4
    Table1Hausname: TStringField; //5C8
    Table1Adr1: TStringField; //5CC
    Table1Adr2: TStringField; //5D0
    Table1PLZ: TStringField; //5D4
    Table1Ort: TStringField; //5D8
    Table1Adrzus: TStringField; //5DC
    Table1Indj: TStringField; //5E0
    Table1Indm: TStringField; //5E4
    Table1Indt: TStringField; //5E8
    Table1Alter: TStringField; //5EC
    Table1Tel: TStringField; //5F0
    Table1Ema: TStringField; //5F4
    Table1Ur: TStringField; //5F8
    Table1Quelle: TStringField; //5FC
    Table1Rufname: TStringField; //600
    Table3Nummer: TIntegerField; //604
    Table3Vater: TIntegerField; //608
    Table3Mutter: TIntegerField; //60C
    Table3Name: TStringField; //610
    Table3Vornamen: TStringField; //614
    Table3Geschlecht: TStringField; //618
    Table3Religion: TStringField; //61C
    Table3Beruf: TStringField; //620
    Table3Gebtag: TStringField; //624
    Table3Gebmonat: TStringField; //628
    Table3Gebjahr: TStringField; //62C
    Table3Gebort: TStringField; //630
    Table3Tauftag: TStringField; //634
    Table3Taufmonat: TStringField; //638
    Table3Taufjahr: TStringField; //63C
    Table3Taufort: TStringField; //640
    Table3Taufpat: TStringField; //644
    Table3Lebensort: TStringField; //648
    Table3Sttag: TStringField; //64C
    Table3Stmonat: TStringField; //650
    Table3Stjahr: TStringField; //654
    Table3Stort: TStringField; //658
    Table3Todesurs: TStringField; //65C
    Table3Begtag: TStringField; //660
    Table3Begmonat: TStringField; //664
    Table3Begjahr: TStringField; //668
    Table3Begort: TStringField; //66C
    Table3Quelleg: TStringField; //670
    Table3Quellet: TStringField; //674
    Table3Quelles: TStringField; //678
    Table3Quelleb: TStringField; //67C
    Table3Kommentar: TMemoField; //680
    Table3Lebt: TStringField; //684
    Table3Bild: TGraphicField; //688
    Table3Namex: TStringField; //68C
    Table3IDNR: TStringField; //690
    Table3Kistat: TStringField; //694
    Table3Hausname: TStringField; //698
    Table3Adr1: TStringField; //69C
    Table3Adr2: TStringField; //6A0
    Table3PLZ: TStringField; //6A4
    Table3Ort: TStringField; //6A8
    Table3Adrzus: TStringField; //6AC
    Table3Indj: TStringField; //6B0
    Table3Indm: TStringField; //6B4
    Table3Indt: TStringField; //6B8
    Table3Alter: TStringField; //6BC
    Table3Tel: TStringField; //6C0
    Table3Ema: TStringField; //6C4
    Table3Ur: TStringField; //6C8
    Table3Quelle: TStringField; //6CC
    Table3Rufname: TStringField; //6D0
    Table6Nummer: TIntegerField; //6D4
    Table6Vater: TIntegerField; //6D8
    Table6Mutter: TIntegerField; //6DC
    Table6Name: TStringField; //6E0
    Table6Vornamen: TStringField; //6E4
    Table6Geschlecht: TStringField; //6E8
    Table6Religion: TStringField; //6EC
    Table6Beruf: TStringField; //6F0
    Table6Gebtag: TStringField; //6F4
    Table6Gebmonat: TStringField; //6F8
    Table6Gebjahr: TStringField; //6FC
    Table6Gebort: TStringField; //700
    Table6Tauftag: TStringField; //704
    Table6Taufmonat: TStringField; //708
    Table6Taufjahr: TStringField; //70C
    Table6Taufort: TStringField; //710
    Table6Taufpat: TStringField; //714
    Table6Lebensort: TStringField; //718
    Table6Sttag: TStringField; //71C
    Table6Stmonat: TStringField; //720
    Table6Stjahr: TStringField; //724
    Table6Stort: TStringField; //728
    Table6Todesurs: TStringField; //72C
    Table6Begtag: TStringField; //730
    Table6Begmonat: TStringField; //734
    Table6Begjahr: TStringField; //738
    Table6Begort: TStringField; //73C
    Table6Quelleg: TStringField; //740
    Table6Quellet: TStringField; //744
    Table6Quelles: TStringField; //748
    Table6Quelleb: TStringField; //74C
    Table6Kommentar: TMemoField; //750
    Table6Lebt: TStringField; //754
    Table6Bild: TGraphicField; //758
    Table6Namex: TStringField; //75C
    Table6IDNR: TStringField; //760
    Table6Kistat: TStringField; //764
    Table6Hausname: TStringField; //768
    Table6Adr1: TStringField; //76C
    Table6Adr2: TStringField; //770
    Table6PLZ: TStringField; //774
    Table6Ort: TStringField; //778
    Table6Adrzus: TStringField; //77C
    Table6Indj: TStringField; //780
    Table6Indm: TStringField; //784
    Table6Indt: TStringField; //788
    Table6Alter: TStringField; //78C
    Table6Tel: TStringField; //790
    Table6Ema: TStringField; //794
    Table6Ur: TStringField; //798
    Table6Quelle: TStringField; //79C
    Table6Rufname: TStringField; //7A0
    Table8Nummer: TIntegerField; //7A4
    Table8Vater: TIntegerField; //7A8
    Table8Mutter: TIntegerField; //7AC
    Table8Name: TStringField; //7B0
    Table8Vornamen: TStringField; //7B4
    Table8Geschlecht: TStringField; //7B8
    Table8Religion: TStringField; //7BC
    Table8Beruf: TStringField; //7C0
    Table8Gebtag: TStringField; //7C4
    Table8Gebmonat: TStringField; //7C8
    Table8Gebjahr: TStringField; //7CC
    Table8Gebort: TStringField; //7D0
    Table8Tauftag: TStringField; //7D4
    Table8Taufmonat: TStringField; //7D8
    Table8Taufjahr: TStringField; //7DC
    Table8Taufort: TStringField; //7E0
    Table8Taufpat: TStringField; //7E4
    Table8Lebensort: TStringField; //7E8
    Table8Sttag: TStringField; //7EC
    Table8Stmonat: TStringField; //7F0
    Table8Stjahr: TStringField; //7F4
    Table8Stort: TStringField; //7F8
    Table8Todesurs: TStringField; //7FC
    Table8Begtag: TStringField; //800
    Table8Begmonat: TStringField; //804
    Table8Begjahr: TStringField; //808
    Table8Begort: TStringField; //80C
    Table8Quelleg: TStringField; //810
    Table8Quellet: TStringField; //814
    Table8Quelles: TStringField; //818
    Table8Quelleb: TStringField; //81C
    Table8Kommentar: TMemoField; //820
    Table8Lebt: TStringField; //824
    Table8Bild: TGraphicField; //828
    Table8Namex: TStringField; //82C
    Table8IDNR: TStringField; //830
    Table8Kistat: TStringField; //834
    Table8Hausname: TStringField; //838
    Table8Adr1: TStringField; //83C
    Table8Adr2: TStringField; //840
    Table8PLZ: TStringField; //844
    Table8Ort: TStringField; //848
    Table8Adrzus: TStringField; //84C
    Table8Indj: TStringField; //850
    Table8Indm: TStringField; //854
    Table8Indt: TStringField; //858
    Table8Alter: TStringField; //85C
    Table8Tel: TStringField; //860
    Table8Ema: TStringField; //864
    Table8Ur: TStringField; //868
    Table8Quelle: TStringField; //86C
    Table8Rufname: TStringField; //870
    Table9Nummer: TIntegerField; //874
    Table9Vater: TIntegerField; //878
    Table9Mutter: TIntegerField; //87C
    Table9Name: TStringField; //880
    Table9Vornamen: TStringField; //884
    Table9Geschlecht: TStringField; //888
    Table9Religion: TStringField; //88C
    Table9Beruf: TStringField; //890
    Table9Gebtag: TStringField; //894
    Table9Gebmonat: TStringField; //898
    Table9Gebjahr: TStringField; //89C
    Table9Gebort: TStringField; //8A0
    Table9Tauftag: TStringField; //8A4
    Table9Taufmonat: TStringField; //8A8
    Table9Taufjahr: TStringField; //8AC
    Table9Taufort: TStringField; //8B0
    Table9Taufpat: TStringField; //8B4
    Table9Lebensort: TStringField; //8B8
    Table9Sttag: TStringField; //8BC
    Table9Stmonat: TStringField; //8C0
    Table9Stjahr: TStringField; //8C4
    Table9Stort: TStringField; //8C8
    Table9Todesurs: TStringField; //8CC
    Table9Begtag: TStringField; //8D0
    Table9Begmonat: TStringField; //8D4
    Table9Begjahr: TStringField; //8D8
    Table9Begort: TStringField; //8DC
    Table9Quelleg: TStringField; //8E0
    Table9Quellet: TStringField; //8E4
    Table9Quelles: TStringField; //8E8
    Table9Quelleb: TStringField; //8EC
    Table9Kommentar: TMemoField; //8F0
    Table9Lebt: TStringField; //8F4
    Table9Bild: TGraphicField; //8F8
    Table9Namex: TStringField; //8FC
    Table9IDNR: TStringField; //900
    Table9Kistat: TStringField; //904
    Table9Hausname: TStringField; //908
    Table9Adr1: TStringField; //90C
    Table9Adr2: TStringField; //910
    Table9PLZ: TStringField; //914
    Table9Ort: TStringField; //918
    Table9Adrzus: TStringField; //91C
    Table9Indj: TStringField; //920
    Table9Indm: TStringField; //924
    Table9Indt: TStringField; //928
    Table9Alter: TStringField; //92C
    Table9Tel: TStringField; //930
    Table9Ema: TStringField; //934
    Table9Ur: TStringField; //938
    Table9Quelle: TStringField; //93C
    Table9Rufname: TStringField; //940
    Table17Nummer: TIntegerField; //944
    Table17Vater: TIntegerField; //948
    Table17Mutter: TIntegerField; //94C
    Table17Name: TStringField; //950
    Table17Vornamen: TStringField; //954
    Table17Geschlecht: TStringField; //958
    Table17Religion: TStringField; //95C
    Table17Beruf: TStringField; //960
    Table17Gebtag: TStringField; //964
    Table17Gebmonat: TStringField; //968
    Table17Gebjahr: TStringField; //96C
    Table17Gebort: TStringField; //970
    Table17Tauftag: TStringField; //974
    Table17Taufmonat: TStringField; //978
    Table17Taufjahr: TStringField; //97C
    Table17Taufort: TStringField; //980
    Table17Taufpat: TStringField; //984
    Table17Lebensort: TStringField; //988
    Table17Sttag: TStringField; //98C
    Table17Stmonat: TStringField; //990
    Table17Stjahr: TStringField; //994
    Table17Stort: TStringField; //998
    Table17Todesurs: TStringField; //99C
    Table17Begtag: TStringField; //9A0
    Table17Begmonat: TStringField; //9A4
    Table17Begjahr: TStringField; //9A8
    Table17Begort: TStringField; //9AC
    Table17Quelleg: TStringField; //9B0
    Table17Quellet: TStringField; //9B4
    Table17Quelles: TStringField; //9B8
    Table17Quelleb: TStringField; //9BC
    Table17Kommentar: TMemoField; //9C0
    Table17Lebt: TStringField; //9C4
    Table17Bild: TGraphicField; //9C8
    Table17Namex: TStringField; //9CC
    Table17IDNR: TStringField; //9D0
    Table17Kistat: TStringField; //9D4
    Table17Hausname: TStringField; //9D8
    Table17Adr1: TStringField; //9DC
    Table17Adr2: TStringField; //9E0
    Table17PLZ: TStringField; //9E4
    Table17Ort: TStringField; //9E8
    Table17Adrzus: TStringField; //9EC
    Table17Indj: TStringField; //9F0
    Table17Indm: TStringField; //9F4
    Table17Indt: TStringField; //9F8
    Table17Alter: TStringField; //9FC
    Table17Tel: TStringField; //A00
    Table17Ema: TStringField; //A04
    Table17Ur: TStringField; //A08
    Table17Quelle: TStringField; //A0C
    Table17Rufname: TStringField; //A10
    Table38N: TAutoIncField; //A14
    Table38Titel: TStringField; //A18
    Table38Abk: TStringField; //A1C
    Table38Ereig: TStringField; //A20
    Table38Von: TStringField; //A24
    Table38Bis: TStringField; //A28
    Table38Standort: TStringField; //A2C
    Table38Publ: TMemoField; //A30
    Table38Rep: TStringField; //A34
    Table38Bem: TMemoField; //A38
    Table38Bestand: TStringField; //A3C
    Table38Med: TStringField; //A40
    Table13Ort: TStringField; //A44
    Table13PLZ: TStringField; //A48
    Table13Land: TStringField; //A4C
    Table13RegBez: TStringField; //A50
    Table13Gov: TStringField; //A54
    Table13Bland: TStringField; //A58
    Table13Gde: TStringField; //A5C
    Table13Pfr: TStringField; //A60
    Table13Lkr: TStringField; //A64
    Table13Abk: TStringField; //A68
    Table13Lg: TStringField; //A6C
    Table13Bg: TStringField; //A70
    Table13Maid: TStringField; //A74
    Table7Nummer: TIntegerField; //A78
    Table7Vater: TIntegerField; //A7C
    Table7Mutter: TIntegerField; //A80
    Table7Name: TStringField; //A84
    Table7Vornamen: TStringField; //A88
    Table7Geschlecht: TStringField; //A8C
    Table7Religion: TStringField; //A90
    Table7Beruf: TStringField; //A94
    Table7Gebtag: TStringField; //A98
    Table7Gebmonat: TStringField; //A9C
    Table7Gebjahr: TStringField; //AA0
    Table7Gebort: TStringField; //AA4
    Table7Tauftag: TStringField; //AA8
    Table7Taufmonat: TStringField; //AAC
    Table7Taufjahr: TStringField; //AB0
    Table7Taufort: TStringField; //AB4
    Table7Taufpat: TStringField; //AB8
    Table7Lebensort: TStringField; //ABC
    Table7Sttag: TStringField; //AC0
    Table7Stmonat: TStringField; //AC4
    Table7Stjahr: TStringField; //AC8
    Table7Stort: TStringField; //ACC
    Table7Todesurs: TStringField; //AD0
    Table7Begtag: TStringField; //AD4
    Table7Begmonat: TStringField; //AD8
    Table7Begjahr: TStringField; //ADC
    Table7Begort: TStringField; //AE0
    Table7Quelleg: TStringField; //AE4
    Table7Quellet: TStringField; //AE8
    Table7Quelles: TStringField; //AEC
    Table7Quelleb: TStringField; //AF0
    Table7Kommentar: TMemoField; //AF4
    Table7Lebt: TStringField; //AF8
    Table7Bild: TGraphicField; //AFC
    Table7Namex: TStringField; //B00
    Table7IDNR: TStringField; //B04
    Table7Kistat: TStringField; //B08
    Table7Hausname: TStringField; //B0C
    Table7Adr1: TStringField; //B10
    Table7Adr2: TStringField; //B14
    Table7PLZ: TStringField; //B18
    Table7Ort: TStringField; //B1C
    Table7Adrzus: TStringField; //B20
    Table7Indj: TStringField; //B24
    Table7Indm: TStringField; //B28
    Table7Indt: TStringField; //B2C
    Table7Alter: TStringField; //B30
    Table7Tel: TStringField; //B34
    Table7Ema: TStringField; //B38
    Table7Ur: TStringField; //B3C
    Table7Quelle: TStringField; //B40
    Table7Rufname: TStringField; //B44
  public
    function ListenberichtDatenZurBindung: TDataSet;
    procedure OeffneListenberichtDaten;
    function GlobaleSuchergebnisseAnzahl: Integer;
    function GlobaleSuchergebnisseDaten: TDataSet;
    procedure OeffneGlobaleSuchergebnisse;
    function ErzeugeQuellenliste: Boolean;
    function OrtslistenPersonenAnzahl: Integer;
    function FamilienblattPersonenAnzahl: Integer;
    procedure BereiteFamilienblattQuellenVor;
    function SpitzbasisPersonenAnzahl: Integer;
    function SpitzbasisProbandHatEltern: Boolean;
    function GeschachtelteNachfahrenPersonenAnzahl: Integer;
    function GeschachtelteNachfahrenStartNummer: Integer;
    function GeschachtelteNachfahrenStartGeschlecht: string;
    procedure BereiteGeschachtelteNachfahrenJahresfilterVor(AJahr: Integer);
    procedure ErzeugeGeschachtelteNachfahren(AStartNummer: Integer;
      const AGeschlecht: string; out ATitel, AUntertitel: string);
    procedure BereiteSpitzbasisScanVor(AProbandenAhnen: Boolean;
      AJahresfilter: Integer; out AGesamt: Integer);
    procedure ScanneSpitzbasis(AArt: TSpitzbasisArt;
      AGesamt: Integer; const AFortschritt: ISpitzbasisFortschritt);
    procedure StelleSpitzbasisScanIndizesZurueck;
    procedure SchliesseSpitzbasisScan(AScanErfolgreich: Boolean);
    procedure OeffneSpitzbasisBerichtsdaten(AArt: TSpitzbasisArt);
    function SammleOrtsliste(const ANameOderOrt: string;
      AAllePersonen, AOrtsliste: Boolean): TStringList;
    procedure SchreibeOrtsliste(AOrte: TStrings);
    function PersonenlistenAnzahl: Integer;
    function BereitePersonenlistenScanVor: Integer;
    procedure ScannePersonenliste(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      out ARasterZeilen: TPersonenlistenRaster);
    procedure SchliessePersonenlistenScan(APersonenNummer: Integer);
    function BerichtZeilenAnzahl: Integer;
    procedure OeffneBerichtsdaten;
  end;

var
  DataModule2: TDataModule2;

implementation

uses AHNGlobals;

{$R ..\Forms\Datenmodul.DFM}

function TDataModule2.ListenberichtDatenZurBindung: TDataSet;
begin
  Table14.Close;
  Result := Table14;
end;

procedure TDataModule2.OeffneListenberichtDaten;
begin
  Table14.Open;
end;

function TDataModule2.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := Table16.RecordCount;
end;

function TDataModule2.GlobaleSuchergebnisseDaten: TDataSet;
begin
  Result := Table16;
end;

procedure TDataModule2.OeffneGlobaleSuchergebnisse;
begin
  Table16.Open;
end;

function TDataModule2.ErzeugeQuellenliste: Boolean;
begin
  Table38.Open;
  Table38.IndexName := 'tit';
  Table38.First;
  Result := Table38.RecordCount <> 0;
  if not Result then
    Exit;

  Table14.Open;
  Table14.Close;
  Table14.EmptyTable;
  Table14.Open;
  Table14.Append;
  Table14Zeile.AsString := ' ';
  Table14.Post;
  repeat
    Table14.Append;
    Table14Zeile.AsString := Table38Titel.AsString;
    Table14.Post;
    Table38.Next;
  until Table38.Eof;
end;

function TDataModule2.OrtslistenPersonenAnzahl: Integer;
begin
  Result := Table1.RecordCount;
end;

function TDataModule2.FamilienblattPersonenAnzahl: Integer;
begin
  Result := Table1.RecordCount;
end;

function TDataModule2.SpitzbasisPersonenAnzahl: Integer;
begin
  Result := Table1.RecordCount;
end;

function TDataModule2.SpitzbasisProbandHatEltern: Boolean;
begin
  Table12.Open;
  Result := (Table1Vater.AsInteger <> 0) or (Table1Mutter.AsInteger <> 0);
end;

function TDataModule2.GeschachtelteNachfahrenPersonenAnzahl: Integer;
begin
  Result := Table1.RecordCount;
end;

function TDataModule2.GeschachtelteNachfahrenStartNummer: Integer;
begin
  Result := Table1Nummer.AsInteger;
end;

function TDataModule2.GeschachtelteNachfahrenStartGeschlecht: string;
begin
  Result := UpperCase(Table1Geschlecht.AsString);
end;

procedure TDataModule2.BereiteGeschachtelteNachfahrenJahresfilterVor(
  AJahr: Integer);
begin
  Table1.Filter := jahrFilterText(AJahr);
  Table1.Filtered := True;
  Table9.Filter := jahrFilterText(AJahr);
  Table9.Filtered := True;
  Table17.Filter := jahrFilterText(AJahr);
  Table17.Filtered := True;
end;

procedure TDataModule2.ErzeugeGeschachtelteNachfahren(AStartNummer: Integer;
  const AGeschlecht: string; out ATitel, AUntertitel: string);
var
  feldElternteil, feldFehlend: string;
  datumKette, datum, textName, zeilenText, untertitel: string;

  function Partnerliste(ANummer: Integer): string;
  begin
    Result := '';
    Table18.IndexName := 'num';
    Table18.FindKey([ANummer]);
    while not Table18.Eof do
    begin
      if Table18Nummer.AsInteger <> ANummer then
        Break;
      if Table18Epnum.AsInteger > 0 then
      begin
        if (Table18Sajahr.AsString <> '') or (Table18Saort.AsString <> '') then
          Result := Result + AHNHelpers.Zahl6(Table18Epnum.AsInteger) +
            Format('%2s', [Table18Satag.AsString]) + '.' +
            Format('%2s', [Table18Samonat.AsString]) + '.' +
            Format('%4s', [Table18Sajahr.AsString])
        else
          Result := Result + AHNHelpers.Zahl6(Table18Epnum.AsInteger) +
            Format('%2s', [Table18Htag.AsString]) + '.' +
            Format('%2s', [Table18Hmonat.AsString]) + '.' +
            Format('%4s', [Table18Hjahr.AsString]);
        if Pos('Ehes', Table18Verbind.AsString) > 0 then
          Result := Result + 'E'
        else
          Result := Result + ' ';
      end;
      Table18.Next;
    end;
  end;

  function NummerAusPartnerkette(const AKette: string; AIndex: Integer): Integer;
  begin
    Result := StrToInt(Copy(AKette, (AIndex - 1) * 17 + 1, 6));
  end;

  function PartnerMarke(const AKette: string; AIndex: Integer): string;
  begin
    if Copy(AKette, (AIndex - 1) * 17 + 17, 1) = 'E' then
      Result := 'oo'
    else
      Result := 'o-o';
  end;

  function Datumsteil(const AKette: string; AIndex: Integer): string;
  begin
    Result := Copy(AKette, (AIndex - 1) * 17 + 7, 10);
  end;

  function Personendatum: string;
  var
    s, d: string;
  begin
    Table38.Open;
    Table38.IndexName := 'tit';
    Table38.First;
    s := '';
    if (Table17Gebjahr.AsString <> '') or (Table17Gebort.AsString <> '') then
    begin
      d := AHNHelpers.DatumNormalisiertUnit1(Table17Gebtag.AsString + '.' +
        Table17Gebmonat.AsString + '.' + Table17Gebjahr.AsString);
      s := s + ' * ' + d;
    end
    else if (Table17Taufjahr.AsString <> '') or
            (Table17Taufort.AsString <> '') then
    begin
      d := AHNHelpers.DatumNormalisiertUnit1(Table17Tauftag.AsString + '.' +
        Table17Taufmonat.AsString + '.' + Table17Taufjahr.AsString);
      s := s + ' ~ ' + d;
    end;
    if (Table17Stjahr.AsString <> '') or (Table17Stort.AsString <> '') then
    begin
      d := AHNHelpers.DatumNormalisiertUnit1(Table17Sttag.AsString + '.' +
        Table17Stmonat.AsString + '.' + Table17Stjahr.AsString);
      s := s + d;
    end
    else if (Table17Begjahr.AsString <> '') or
            (Table17Begort.AsString <> '') then
    begin
      d := AHNHelpers.DatumNormalisiertUnit1(Table17Begtag.AsString + '.' +
        Table17Begmonat.AsString + '.' + Table17Begjahr.AsString);
      s := s + d;
    end;
    Result := s;
  end;

  procedure SchreibeAktuellePerson(const AEinschub: string);
  begin
    textName := AHNHelpers.UmlautObercase(Table17Name.AsString);
    datum := Personendatum;
    zeilenText := AEinschub + textName + ' ' + Table17Vornamen.AsString +
      ' ' + datum;
    Table14.Append;
    Table14Zeile.AsString := zeilenText;
    Table14.Post;
  end;

  procedure ZeileAktuellePerson(const AEinschub: string);
  begin
    SchreibeAktuellePerson(AEinschub);
  end;

  procedure ZeilePartner(ANummer: Integer; const AKette: string;
    AIndex: Integer; const AEinschub: string);
  var
    eheMarke, datumFeld: string;
  begin
    Table17.IndexName := '';
    if Table17.FindKey([ANummer]) then
    begin
      eheMarke := PartnerMarke(AKette, AIndex);
      datumFeld := Datumsteil(AKette, AIndex);
      textName := AHNHelpers.UmlautObercase(Table17Name.AsString);
      datum := Personendatum;
      if AEinschub = '' then
        zeilenText := eheMarke + datumFeld + ' : ' + textName + ' ' +
          Table17Vornamen.AsString + ' ' + datum
      else
        zeilenText := AEinschub + eheMarke + ' ' + datumFeld + ' : ' +
          textName + ' ' + Table17Vornamen.AsString + ' ' + datum;
      Table14.Append;
      Table14Zeile.AsString := zeilenText;
      Table14.Post;
    end;
  end;

  procedure SetzeTable17KinderIndex(const AGeschlecht: string);
  begin
    feldElternteil := 'Vater';
    feldFehlend := 'Mutter';
    if UpperCase(AGeschlecht) = 'M' then
    begin
      Table17.IndexName := 'vat';
      feldElternteil := 'Vater';
      feldFehlend := 'Mutter';
    end
    else if UpperCase(AGeschlecht) = 'W' then
    begin
      Table17.IndexName := 'mut';
      feldElternteil := 'Mutter';
      feldFehlend := 'Vater';
    end;
    if (UpperCase(AGeschlecht) <> 'M') and
       (UpperCase(AGeschlecht) <> 'W') then
      Table17.IndexName := '';
  end;

  procedure SetzeTable9KinderIndex(const APartnerGeschlecht: string);
  begin
    if UpperCase(APartnerGeschlecht) = 'M' then
    begin
      Table9.IndexName := 'mut';
      feldElternteil := 'Mutter';
      feldFehlend := 'Vater';
    end
    else if UpperCase(APartnerGeschlecht) = 'W' then
    begin
      Table9.IndexName := 'vat';
      feldElternteil := 'Vater';
      feldFehlend := 'Mutter';
    end;
  end;

  function Einrueckung(AEbene: Integer): string;
  begin
    case AEbene of
      1: Result := '- -     ';
      2: Result := '- - -       ';
    else
      Result := '- - - -         ';
    end;
  end;

  function PartnerEinrueckung(AEbene: Integer): string;
  begin
    case AEbene of
      0: Result := '';
      1: Result := '        ';
    else
      Result := '             ';
    end;
  end;

  procedure FuegeEinelternKinderHinzu(ANummer, AEbene: Integer);
  var
    personGeschlecht: string;
  begin
    if not Table17.FindKey([ANummer]) then
      Exit;
    personGeschlecht := UpperCase(Table17Geschlecht.AsString);
    SetzeTable17KinderIndex(personGeschlecht);
    if Table17.FindKey([ANummer]) then
      while Table17.FieldByName(feldElternteil).AsInteger = ANummer do
      begin
        if Table17.FieldByName(feldFehlend).AsInteger = 0 then
          ZeileAktuellePerson(Einrueckung(AEbene));
        Table17.Next;
        if Table17.Eof then
          Break;
      end;
    Table17.IndexName := '';
  end;

  procedure VerarbeitePaar(ANummer, APartnerNummer, AEbene: Integer);
  var
    kinder: TStringList;
    partnerKetteKind: string;
    i, j, kindNummer, partnerNummer, anzahlPartner: Integer;
    partnerGeschlecht: string;
  begin
    if AEbene >= 3 then
      Exit;
    if not Table17.FindKey([APartnerNummer]) then
      Exit;
    partnerGeschlecht := UpperCase(Table17Geschlecht.AsString);
    SetzeTable9KinderIndex(partnerGeschlecht);
    kinder := TStringList.Create;
    try
      if Table9.FindKey([ANummer]) then
        while Table9.FieldByName(feldElternteil).AsInteger = ANummer do
        begin
          if Table9.FieldByName(feldFehlend).AsInteger = APartnerNummer then
            kinder.Add(IntToStr(Table9Nummer.AsInteger));
          Table9.Next;
          if Table9.Eof then
            Break;
        end;

      for i := 0 to kinder.Count - 1 do
      begin
        kindNummer := StrToInt(kinder[i]);
        Table17.IndexName := '';
        if not Table17.FindKey([kindNummer]) then
          Continue;
        ZeileAktuellePerson(Einrueckung(AEbene + 1));
        FuegeEinelternKinderHinzu(kindNummer, AEbene + 2);
        if AEbene >= 2 then
          Continue;

        partnerKetteKind := Partnerliste(kindNummer);
        anzahlPartner := Round(Length(partnerKetteKind) / 17);
        for j := 1 to anzahlPartner do
        begin
          partnerNummer := NummerAusPartnerkette(partnerKetteKind, j);
          ZeilePartner(partnerNummer, partnerKetteKind, j,
            PartnerEinrueckung(AEbene + 1));
          VerarbeitePaar(kindNummer, partnerNummer, AEbene + 1);
        end;
      end;
    finally
      kinder.Free;
    end;
  end;

  procedure VerarbeiteStartpartner(AStartNummer: Integer);
  var
    partnerKetteStart: string;
    i, anzahlPartner, partnerNummer: Integer;
  begin
    partnerKetteStart := Partnerliste(AStartNummer);
    anzahlPartner := Round(Length(partnerKetteStart) / 17);
    for i := 1 to anzahlPartner do
    begin
      partnerNummer := NummerAusPartnerkette(partnerKetteStart, i);
      ZeilePartner(partnerNummer, partnerKetteStart, i, '');
      VerarbeitePaar(AStartNummer, partnerNummer, 0);
    end;
  end;

begin
  Table1.FindKey([AStartNummer]);
  Table14.Open;
  Table14.Close;
  Table14.EmptyTable;
  Table14.Open;
  Table17.Open;
  Table18.Open;

  textName := AHNHelpers.UmlautObercase(Table1Name.AsString);
  untertitel := textName + ' ' + Table1Vornamen.AsString + ', ' +
    Table1Beruf.AsString + '  ' + Table1Religion.AsString;
  datumKette := '';
  if Table1Gebjahr.AsString <> '' then
  begin
    datum := AHNHelpers.DatumNormalisiertUnit1(Table1Gebtag.AsString + '.' +
      Table1Gebmonat.AsString + '.' + Table1Gebjahr.AsString);
    datumKette := ' * ' + Trim(datum);
  end
  else if Table1Taufjahr.AsString <> '' then
  begin
    datum := AHNHelpers.DatumNormalisiertUnit1(Table1Tauftag.AsString + '.' +
      Table1Taufmonat.AsString + '.' + Table1Taufjahr.AsString);
    datumKette := ' ~ ' + Trim(datum);
  end;
  if Table1Stjahr.AsString <> '' then
  begin
    datum := AHNHelpers.DatumNormalisiertUnit1(Table1Sttag.AsString + '.' +
      Table1Stmonat.AsString + '.' + Table1Stjahr.AsString);
    datumKette := datumKette + ' + ' + Trim(datum);
  end;
  Table14.Append;
  Table14Zeile.AsString := untertitel + datumKette;
  Table14.Post;
  if Table1Gebjahr.AsString <> '' then
    untertitel := untertitel + ' (' + Table1Gebjahr.AsString + ' - '
  else
    untertitel := untertitel + ' ( - ';
  if Table1Stjahr.AsString <> '' then
    untertitel := untertitel + Table1Stjahr.AsString + ')'
  else
    untertitel := untertitel + ')';
  ATitel := 'Nachfahren von';
  AUntertitel := untertitel;

  Table18.IndexName := 'num';
  Table17.IndexName := '';
  Table9.IndexName := '';
  SetzeTable17KinderIndex(AGeschlecht);
  if Table17.FindKey([AStartNummer]) then
    while Table17.FieldByName(feldElternteil).AsInteger = AStartNummer do
    begin
      if Table17.FieldByName(feldFehlend).AsInteger = 0 then
        ZeileAktuellePerson(Einrueckung(1));
      Table17.Next;
      if Table17.Eof then
        Break;
    end;
  Table17.IndexName := '';
  VerarbeiteStartpartner(AStartNummer);
end;

procedure TDataModule2.BereiteSpitzbasisScanVor(AProbandenAhnen: Boolean;
  AJahresfilter: Integer; out AGesamt: Integer);
begin
  FSpitzbasisScanAktiv := True;
  try
    FSpitzbasisZustandGesichert := False;
    FSpitzbasisTable8Zustand.Erfasst := False;
    FSpitzbasisTable9Zustand.Erfasst := False;
    FSpitzbasisTable18Zustand.Erfasst := False;
    FSpitzbasisTable24Zustand.Erfasst := False;
    FSpitzbasisTable8Zustand.MarkeGueltig := False;
    FSpitzbasisTable9Zustand.MarkeGueltig := False;
    FSpitzbasisTable18Zustand.MarkeGueltig := False;
    FSpitzbasisTable24Zustand.MarkeGueltig := False;
    FSpitzbasisZustandGesichert := True;
    MerkeSpitzbasisTabellenzustand(Table8, FSpitzbasisTable8Zustand);
    MerkeSpitzbasisTabellenzustand(Table9, FSpitzbasisTable9Zustand);
    MerkeSpitzbasisTabellenzustand(Table18, FSpitzbasisTable18Zustand);
    MerkeSpitzbasisTabellenzustand(Table24, FSpitzbasisTable24Zustand);
    FSpitzbasisZustandGesichert := True;

    Table27.Close;
    Table27.EmptyTable;
    Table27.Open;

    if AProbandenAhnen then
    begin
      Table9.Open;
      Table9.IndexName := '';
      Table24.Open;
      Table24.IndexName := '';
      Table24.First;
      AGesamt := Table24.RecordCount;
    end
    else
    begin
      Table9.Open;
      Table9.IndexName := '';
      Table9.First;
      AGesamt := Table9.RecordCount;
    end;

    Table18.Open;
    Table8.Open;
    Table8.IndexName := '';
    Table18.IndexName := 'num';
    if AJahresfilter > 1 then
    begin
      Table8.Filter := jahrFilterText(AJahresfilter);
      Table8.Filtered := True;
      Table9.Filter := jahrFilterText(AJahresfilter);
      Table9.Filtered := True;
    end;
    if not AProbandenAhnen then
    begin
      AGesamt := Table9.RecordCount;
    end;
  except
    try
      StelleSpitzbasisScanIndizesZurueck;
    finally
      SchliesseSpitzbasisScan(False);
    end;
    raise;
  end;
end;

procedure TDataModule2.ScanneSpitzbasis(AArt: TSpitzbasisArt;
  AGesamt: Integer; const AFortschritt: ISpitzbasisFortschritt);
var
  datensatz: TDataSet;
  counter: Integer;
  trenner, datum, textName: string;
  spitzenAhnen, probandenAhnen: Boolean;

  procedure HaengeSpitzbasisDatenAn;
  begin
    if (Table9Gebjahr.AsString <> '') or (Table9Gebort.AsString <> '') then
    begin
      datum := AHNHelpers.DatumNormalisiertUnit1(Table9Gebtag.AsString + '.' +
        Table9Gebmonat.AsString + '.' + Table9Gebjahr.AsString);
      Table27Namvorn.AsString := Table27Namvorn.AsString + ' * ' + datum + ' ' +
        Table9Gebort.AsString;
    end
    else if (Table9Taufjahr.AsString <> '') or (Table9Taufort.AsString <> '') then
    begin
      datum := AHNHelpers.DatumNormalisiertUnit1(Table9Tauftag.AsString + '.' +
        Table9Taufmonat.AsString + '.' + Table9Taufjahr.AsString);
      Table27Namvorn.AsString := Table27Namvorn.AsString + ' ~ ' + datum + ' ' +
        Table9Taufort.AsString;
    end;

    if (Table9Stjahr.AsString <> '') or (Table9Stort.AsString <> '') then
    begin
      datum := AHNHelpers.DatumNormalisiertUnit1(Table9Sttag.AsString + '.' +
        Table9Stmonat.AsString + '.' + Table9Stjahr.AsString);
      Table27Namvorn.AsString := Table27Namvorn.AsString + ' + ' + datum + ' ' +
        Table9Stort.AsString;
    end
    else if (Table9Begjahr.AsString <> '') or (Table9Begort.AsString <> '') then
    begin
      datum := AHNHelpers.DatumNormalisiertUnit1(Table9Begtag.AsString + '.' +
        Table9Begmonat.AsString + '.' + Table9Begjahr.AsString);
      Table27Namvorn.AsString := Table27Namvorn.AsString + ' # ' + datum + ' ' +
        Table9Begort.AsString;
    end;
  end;

begin
  spitzenAhnen := AArt <> sbaBasisAhnen;
  probandenAhnen := AArt = sbaProbandenSpitzenAhnen;
  if probandenAhnen then
    datensatz := Table24
  else
    datensatz := Table9;

  datensatz.First;
  counter := 0;
  while not datensatz.Eof do
  begin
    if Assigned(AFortschritt) then
      AFortschritt.Fortschritt(counter, AGesamt);

    if probandenAhnen then
      Table9.FindKey([Table24Nummer.AsInteger]);

    if spitzenAhnen then
    begin
      if (Table9Vater.AsInteger = 0) and (Table9Mutter.AsInteger = 0) and
         (Trim(Table9Name.AsString) <> '') and (Table9Name.AsString <> 'NN') then
      begin
        trenner := '';
        if Table18.FindKey([Table9Nummer.AsInteger]) then
          if Pos('Ehes', Table18Verbind.AsString) > 0 then
            trenner := ', oo'
          else
            trenner := ', o-o';

        Table27.Append;
        Table27Kn.AsString := Format('%6s', [IntToStr(Table9Nummer.AsInteger)]);
        if probandenAhnen then
          textName := '[' + FloatToStr(Table24Kek.AsFloat) + '] ' +
            Table9Name.AsString + ' ' + Table9Vornamen.AsString + ' ' + trenner
        else
          textName := Table9Name.AsString + ' ' + Table9Vornamen.AsString + ' ' + trenner;
        Table27Namvorn.AsString := textName;
        Table27Kmt.AsString := Table9Lebensort.AsString;
        HaengeSpitzbasisDatenAn;
        Table27.Post;
      end;
    end
    else if (Table9Gebjahr.AsString <> '') and (Table9Stjahr.AsString <> '') and
      (Table9Name.AsString <> '') then
    begin
      if (StrToInt(Table9Stjahr.AsString) - StrToInt(Table9Gebjahr.AsString) >= 50) and
         (not Table18.FindKey([Table9Nummer.AsInteger])) then
      begin
        trenner := '';
        Table8.IndexName := '';
        if UpperCase(Table9Geschlecht.AsString) = 'M' then
          Table8.IndexName := 'vat'
        else if UpperCase(Table9Geschlecht.AsString) = 'W' then
          Table8.IndexName := 'mut';
        if Table8.FindKey([Table9Nummer.AsInteger]) then
          trenner := '(Nachfahren)';
        Table27.Append;
        Table27Kn.AsString := Format('%6s', [IntToStr(Table9Nummer.AsInteger)]);
        Table27Namvorn.AsString := Table9Name.AsString + ' ' +
          Table9Vornamen.AsString + ' ' + trenner;
        Table27Kmt.AsString := Table9Lebensort.AsString;
        HaengeSpitzbasisDatenAn;
        Table27.Post;
      end;
    end;

    Inc(counter);
    datensatz.Next;
  end;

end;

procedure TDataModule2.StelleSpitzbasisScanIndizesZurueck;
begin
  if not FSpitzbasisScanAktiv then
    Exit;
  if not FSpitzbasisZustandGesichert then
    Exit;
  try
    try
      StelleSpitzbasisTabellenzustandWiederHer(Table8, FSpitzbasisTable8Zustand);
    finally
      try
        StelleSpitzbasisTabellenzustandWiederHer(Table9, FSpitzbasisTable9Zustand);
      finally
        try
          StelleSpitzbasisTabellenzustandWiederHer(Table18, FSpitzbasisTable18Zustand);
        finally
          StelleSpitzbasisTabellenzustandWiederHer(Table24, FSpitzbasisTable24Zustand);
        end;
      end;
    end;
  finally
    FSpitzbasisZustandGesichert := False;
  end;
end;

procedure TDataModule2.SchliesseSpitzbasisScan(AScanErfolgreich: Boolean);
begin
  if not FSpitzbasisScanAktiv then
    Exit;
  try
    if Table27.Active and (Table27.State in [dsEdit, dsInsert]) then
      Table27.Cancel;
    if Table27.Active then
      Table27.Close;
    if not AScanErfolgreich then
    begin
      Table27.Open;
      Table27.EmptyTable;
      Table27.Close;
    end;
  finally
    if FSpitzbasisZustandGesichert then
      StelleSpitzbasisScanIndizesZurueck;
    FSpitzbasisScanAktiv := False;
  end;
end;

procedure TDataModule2.MerkeSpitzbasisTabellenzustand(ATabelle: TTable;
  var AZustand: TSpitzbasisTabellenZustand);
begin
  AZustand.WarAktiv := ATabelle.Active;
  AZustand.IndexName := ATabelle.IndexName;
  AZustand.Filter := ATabelle.Filter;
  AZustand.Gefiltert := ATabelle.Filtered;
  AZustand.MarkeGueltig := False;
  AZustand.ControlsDeaktiviert := ATabelle.ControlsDisabled;
  if AZustand.WarAktiv and not ATabelle.IsEmpty then
  begin
    AZustand.Marke := ATabelle.GetBookmark;
    AZustand.MarkeGueltig := True;
  end;
  AZustand.Erfasst := True;
end;

procedure TDataModule2.StelleSpitzbasisTabellenzustandWiederHer(
  ATabelle: TTable; var AZustand: TSpitzbasisTabellenZustand);
begin
  if not AZustand.Erfasst then
    Exit;
  try
    if ATabelle.Active then
    begin
      ATabelle.Filtered := False;
      ATabelle.IndexName := AZustand.IndexName;
      ATabelle.Filter := AZustand.Filter;
      ATabelle.Filtered := AZustand.Gefiltert;
      if AZustand.MarkeGueltig and ATabelle.BookmarkValid(AZustand.Marke) then
        ATabelle.GotoBookmark(AZustand.Marke);
    end
    else if AZustand.WarAktiv then
    begin
      ATabelle.Open;
      ATabelle.IndexName := AZustand.IndexName;
      ATabelle.Filter := AZustand.Filter;
      ATabelle.Filtered := AZustand.Gefiltert;
      if AZustand.MarkeGueltig and ATabelle.BookmarkValid(AZustand.Marke) then
        ATabelle.GotoBookmark(AZustand.Marke);
    end;
    if not AZustand.WarAktiv and ATabelle.Active then
      ATabelle.Close;
  finally
    if AZustand.ControlsDeaktiviert and ATabelle.Active and
      not ATabelle.ControlsDisabled then
      ATabelle.DisableControls
    else if not AZustand.ControlsDeaktiviert and ATabelle.ControlsDisabled then
      ATabelle.EnableControls;
    if AZustand.MarkeGueltig then
    begin
      ATabelle.FreeBookmark(AZustand.Marke);
      AZustand.MarkeGueltig := False;
    end;
    AZustand.Erfasst := False;
  end;
end;

procedure TDataModule2.OeffneSpitzbasisBerichtsdaten(AArt: TSpitzbasisArt);
begin
  Table27.Open;
  if AArt = sbaProbandenSpitzenAhnen then
    Table27.IndexName := 'ds'
  else
    Table27.IndexName := 'Namvg';
end;

procedure TDataModule2.BereiteFamilienblattQuellenVor;
begin
  Table38.Open;
  Table38.IndexName := 'tit';
  Table38.First;
end;

function TDataModule2.SammleOrtsliste(const ANameOderOrt: string;
  AAllePersonen, AOrtsliste: Boolean): TStringList;
var
  liste: TStringList;
begin
  liste := TStringList.Create;
  liste.Sorted := True;
  liste.Duplicates := dupIgnore;

  Table8.Open;
  Table8.IndexName := 'namgeb';
  Table8.First;
  Table10.Open;
  Table10.IndexName := 'num';

  if AOrtsliste and AAllePersonen then
  begin
    Table13.IndexName := 'ort_';
    Table13.First;
    while not Table13.EOF do
    begin
      liste.Add(Table13Ort.AsString);
      Table13.Next;
    end;
  end
  else if AOrtsliste then
  begin
    Table8.IndexName := 'namgeb';
    Table8.FindKey([ANameOderOrt]);
    while True do
    begin
      if Table8.EOF then
        Break;
      liste.Add(Table8Gebort.AsString);
      liste.Add(Table8Taufort.AsString);
      liste.Add(Table8Stort.AsString);
      liste.Add(Table8Begort.AsString);
      Table10.First;
      while True do
      begin
        if Table10.EOF then
          Break;
        if Table10Nummer.AsInteger = Table8Nummer.AsInteger then
        begin
          liste.Add(Table10Hort.AsString);
          liste.Add(Table10Saort.AsString);
          liste.Add(Table10Schort.AsString);
        end;
        Table10.Next;
      end;
      Table8.Next;
      if Table8.EOF then
        Break;
      if Table8Name.AsString <> ANameOderOrt then
        Break;
    end;
  end;

  if not AOrtsliste then
  begin
    while not Table8.Eof do
    begin
      if AAllePersonen then
      begin
        if Trim(Table8Name.AsString) <> '' then
          liste.Add(Table8Name.AsString);
      end
      else if (Table8Gebort.AsString = ANameOderOrt) or
              (Table8Taufort.AsString = ANameOderOrt) or
              (Table8Stort.AsString = ANameOderOrt) or
              (Table8Begort.AsString = ANameOderOrt) or
              (Pos(Table8Lebensort.AsString, ANameOderOrt) > 0) then
        liste.Add(Table8Name.AsString);

      Table10.First;
      if not AAllePersonen then
        if Table10.FindKey([Table8Nummer.AsInteger]) then
          while (not Table10.Eof) and
                (Table10Nummer.AsInteger = Table8Nummer.AsInteger) do
          begin
            if (Table10Hort.AsString = ANameOderOrt) or
               (Table10Saort.AsString = ANameOderOrt) or
               (Table10Schort.AsString = ANameOderOrt) then
              liste.Add(Table8Name.AsString);
            Table10.Next;
          end;
      Table8.Next;
    end;
  end;

  if (liste.Count > 0) and (Trim(liste.Strings[0]) = '') then
    liste.Delete(0);
  Result := liste;
end;

procedure TDataModule2.SchreibeOrtsliste(AOrte: TStrings);
var
  i: Integer;
begin
  Table14.Open;
  Table14.Close;
  Table14.EmptyTable;
  Table14.Open;
  for i := 0 to AOrte.Count - 1 do
  begin
    Table14.Append;
    Table14Zeile.AsString := AOrte[i];
    Table14.Post;
  end;
end;

function TDataModule2.PersonenlistenAnzahl: Integer;
begin
  Result := Table1.RecordCount;
end;

function TDataModule2.BerichtZeilenAnzahl: Integer;
begin
  Result := Table14.RecordCount;
end;

function TDataModule2.BereitePersonenlistenScanVor: Integer;
begin
  FPersonenlistenAktuelleNummer := Table1Nummer.AsInteger;
  Result := FPersonenlistenAktuelleNummer;
  try
    Table14.Open;
    Table14.Close;
    Table14.EmptyTable;
    Table14.Open;
    Table1.IndexName := 'namgeb';
    Table17.Open;
    Table17.Refresh;
    Table1.DisableControls;
    FPersonenlistenTable1ControlsDisabled := True;
    Table5.DisableControls;
    FPersonenlistenTable5ControlsDisabled := True;
  except
    SchliessePersonenlistenScan(FPersonenlistenAktuelleNummer);
    raise;
  end;
end;

procedure TDataModule2.ScannePersonenliste(
  APersonenlistenArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  out ARasterZeilen: TPersonenlistenRaster);
var
  laufNummer, personenAnzahl: Integer;
  text2, text3, text4, text5, text6: string;
  function OptionenText(const APerson: TDataSet): string;
  begin
    Result := '';
    if ploGeburtsjahr in AOptionen then
      Result := Result + ' * ' + APerson.FieldByName('Gebjahr').AsString;
    if ploGeburtsort in AOptionen then
      Result := Result + ' ' + Trim(APerson.FieldByName('Gebort').AsString);
    if ploTaufjahr in AOptionen then
      Result := Result + ' ~ ' + APerson.FieldByName('Taufjahr').AsString;
    if ploTaufort in AOptionen then
      Result := Result + ' ' + APerson.FieldByName('Taufort').AsString;
    if ploSterbejahr in AOptionen then
      Result := Result + ' + ' + APerson.FieldByName('Stjahr').AsString;
    if ploSterbeort in AOptionen then
      Result := Result + ' ' + APerson.FieldByName('Stort').AsString;
    if ploBestattungsjahr in AOptionen then
      Result := Result + ' # ' + APerson.FieldByName('Begjahr').AsString;
    if ploBestattungsort in AOptionen then
      Result := Result + ' ' + APerson.FieldByName('Begort').AsString;
    if ploBeruf in AOptionen then
      Result := Result + ' ' + APerson.FieldByName('Beruf').AsString;
    if ploIDNR in AOptionen then
      Result := Result + ' ' + APerson.FieldByName('IDNR').AsString;
  end;

  procedure FuegeRasterzeileHinzu(const AName, ANummer: string);
  begin
    SetLength(ARasterZeilen, Length(ARasterZeilen) + 1);
    ARasterZeilen[High(ARasterZeilen)].Name := AName;
    ARasterZeilen[High(ARasterZeilen)].Nummer := ANummer;
  end;

  function DatumUndOrte: string;
  var
    rohDatum, teilDatum: string;
  begin
    Result := '';
    if (Table17Gebjahr.AsString <> '') or (Table17Gebort.AsString <> '') then
    begin
      rohDatum := Table17Gebtag.AsString + '.' + Table17Gebmonat.AsString + '.' +
        Table17Gebjahr.AsString;
      teilDatum := AHNHelpers.DatumNormalisiertUnit1(rohDatum);
      Result := ' * ' + teilDatum + ' ' + Table17Gebort.AsString;
    end
    else if (Table17Taufjahr.AsString <> '') or (Table17Taufort.AsString <> '') then
    begin
      rohDatum := Table17Tauftag.AsString + '.' + Table17Taufmonat.AsString + '.' +
        Table17Taufjahr.AsString;
      teilDatum := AHNHelpers.DatumNormalisiertUnit1(rohDatum);
      Result := ' ~ ' + teilDatum + ' ' + Table17Taufort.AsString;
    end;

    if (Table17Stjahr.AsString <> '') or (Table17Stort.AsString <> '') then
    begin
      rohDatum := Table17Sttag.AsString + '.' + Table17Stmonat.AsString + '.' +
        Table17Stjahr.AsString;
      teilDatum := AHNHelpers.DatumNormalisiertUnit1(rohDatum);
      Result := Result + teilDatum + ' ' + Table17Stort.AsString;
    end
    else if (Table17Begjahr.AsString <> '') or (Table17Begort.AsString <> '') then
    begin
      rohDatum := Table17Begtag.AsString + '.' + Table17Begmonat.AsString + '.' +
        Table17Begjahr.AsString;
      teilDatum := AHNHelpers.DatumNormalisiertUnit1(rohDatum);
      Result := Result + teilDatum + ' ' + Table17Begort.AsString;
    end;
  end;

  procedure FortschrittAktualisieren;
  begin
    if Assigned(AFortschritt) then
      AFortschritt.Fortschritt(laufNummer);
    Inc(laufNummer);
  end;

begin
  SetLength(ARasterZeilen, 0);
  laufNummer := 1;
  text2 := '';
  text3 := '';
  personenAnzahl := 0;
  Table1.First;

  if APersonenlistenArt = plaEinzelpersonen then
  begin
    while not Table1.Eof do
    begin
      FortschrittAktualisieren;
      Table17.IndexName := '';
      if UpperCase(Table1Geschlecht.AsString) = 'M' then
        Table17.IndexName := 'vat'
      else if UpperCase(Table1Geschlecht.AsString) = 'W' then
        Table17.IndexName := 'mut';

      { The historic handler re-enabled controls for the relationship check. }
      Table1.EnableControls;
      Table5.EnableControls;
      try
        if (Table1Vater.AsInteger - 1 < 0) and
           (Table1Mutter.AsInteger - 1 < 0) and
           (not Table17.FindKey([Table1Nummer.AsInteger])) and
           (Table5.RecordCount = 0) then
        begin
          Table17.IndexName := '';
          Table17.FindKey([Table1Nummer.AsInteger]);
          if Trim(Table17Kistat.AsString) = '' then
            FuegeRasterzeileHinzu(AHNHelpers.UmlautObercase(Table17Name.AsString) +
              ' ' + Table17Vornamen.AsString + ', ' + Table17Beruf.AsString +
              ' ' + DatumUndOrte, IntToStr(Table17Nummer.AsInteger));
        end;
      finally
        Table1.DisableControls;
        Table5.DisableControls;
      end;
      Table1.Next;
    end;
  end
  else
  begin
    while not Table1.Eof do
    begin
      FortschrittAktualisieren;
      try
        text4 := OptionenText(Table1);
        if (Trim(Table1Name.AsString) <> '') and
           (Trim(Table1Name.AsString) <> 'NN') and
           (Trim(Table1Name.AsString) <> '?') then
        begin
          text5 := AHNHelpers.UmlautObercase(Table1Name.AsString);
          if text5 + ' ' + Table1Vornamen.AsString + text4 = text2 then
          begin
            if personenAnzahl = 0 then
            begin
              Table14.Append;
              Table14Zeile.AsString := '(' + text3 + ') ' + text2;
              Table14.Post;
            end;
            Table14.Append;
            text6 := AHNHelpers.UmlautObercase(Table1Name.AsString);
            Table14Zeile.AsString := '(' + IntToStr(Table1Nummer.AsInteger) +
              ') ' + text6 + ' ' + Table1Vornamen.AsString + text4;
            Table14.Post;
            personenAnzahl := 1;
          end
          else
            personenAnzahl := 0;
        end;

        text5 := AHNHelpers.UmlautObercase(Table1Name.AsString);
        text2 := text5 + ' ' + Table1Vornamen.AsString + OptionenText(Table1);
        text3 := IntToStr(Table1Nummer.AsInteger);
      except
        { Die Originalschleife ignoriert fehlerhafte Saetze und faehrt fort. }
      end;
      Table1.Next;
    end;
  end;
end;

procedure TDataModule2.SchliessePersonenlistenScan(APersonenNummer: Integer);
begin
  try
    Table1.IndexName := '';
    if APersonenNummer > 0 then
      Table1.FindKey([APersonenNummer]);
  finally
    if FPersonenlistenTable1ControlsDisabled then
    begin
      Table1.EnableControls;
      FPersonenlistenTable1ControlsDisabled := False;
    end;
    if FPersonenlistenTable5ControlsDisabled then
    begin
      Table5.EnableControls;
      FPersonenlistenTable5ControlsDisabled := False;
    end;
  end;
end;


procedure TDataModule2.OeffneBerichtsdaten;
begin
  Table14.Open;
end;

end.
