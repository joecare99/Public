unit AHNDatenmodul;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
{$IFnDEF FPC}
  DBTables,
{$ELSE}
  sqldb,
{$ENDIF}
  Windows, SysUtils, Classes, DB, DBCommon, DBClient,
  ExtCtrls, AHNOrtVorschlaege, AHNOrtScan,
  AHNPersonenlisteVertrag, AHNSpitzbasisVertrag, AHNNamenstageVertrag,
  AHNFamilienblattVertrag, AHNAdressenVertrag, AHNOFBLebensvertrag,
  AHNGedcomExportVertrag, AHNDatumsDaten, AHNPersonenDaten, AHNEheDaten, AHNFokoDaten,
  AHNOFBArbeitsvertrag, AHNAdoptionVertrag, AHNPlausibilitaetsVertrag,
  AHNVorfahrenVertrag, AHNFamilienVerknuepfungVertrag,
  AHNListenFortschrittVertrag, AHNSicherungVertrag, AHNExcelVertrag,
  AHNSicherungStream, AHNFilterDaten, AHNGedcomModell;

type
  TSortierung = (
    soStandard, soNummer, soNameGeburt, soVater, soMutter, soOrt, soTitel,
    soQuelle, soOFBHeirat, soOFBPro, soOFBName, soEheName, soAdoptionVater,
    soAdoptionMutter, soDatensatz, soLaufnummer, soLFN, soNamOrt, soRegister,
    soBeruf, soFokoName, soFokoOrt, soAusgabeAlphabetisch,
    soAlphabetListeName, soAlphabetListeNameGross, soAlphabetListeDatensatz,
    soEhepartner, soEheMh, soVato, soMuto, soNachname, soPaarVater,
    soPaarMutter, soGeba);
  TQuellenEingabefeld = (qefKeines, qefPerson, qefGeburt, qefTaufe,
    qefTod, qefBestattung, qefHeirat, qefStandesamt, qefScheidung);
  TOrtsEingabefeld = (oefKeines, oefGeburt, oefTaufe, oefTod,
    oefBestattung, oefHeirat, oefStandesamt, oefScheidung, oefAdresse);
  TListenEingabefeld = (lefBestattungsquelle, lefHeiratsquelle,
    lefTaufquelle, lefSterbequelle, lefQuelle, lefStandesamtsquelle,
    lefScheidungsquelle, lefGeburtsquelle, lefScheidungsort, lefHeiratsort,
    lefStandesamtsort, lefNachname, lefGeburtsort, lefTaufort, lefSterbeort,
    lefBestattungsort);
  TOrtPauseAbfrage = function: Boolean of object;
  TOFBPersonPruefung = function: Boolean of object;
  TVorfahrenZeileVerarbeiten = function: Boolean of object;
  TGedcomVorbereitungFortschritt = procedure(ANummer: Integer) of object;
  TGedcomPaarFortschritt = procedure(ANummer, AGesamt: Integer) of object;
  TSicherungsStatus = procedure(const AText: string) of object;
  TOFBOrtszeilenFormatierer = function(const AAbkuerzung,
    AOrt: AnsiString): AnsiString;
  TPersonenAnzeigeKopf = record
    Name: string;
    Quelle: string;
    QuelleGeburt: string;
    QuelleTaufe: string;
    QuelleSterben: string;
    QuelleBeerdigung: string;
  end;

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
    FOrtIndex: TOrtVorschlaege;
    FOrtScan: TOrtScan;
    FOrtTimer: TTimer;
    FOrtTabellen: array[0..3] of TTable;
    FAhnenDOSHilfstabelle: TTable;
    FGedcomImportDatenbank: TDatabase;
    FGedcomImportAlteIsolation: TTransIsolation;
    FGedcomImportIsolationGesetzt: Boolean;
    FGedcomImportAlterEhenIndex: string;
    FGedcomImportAlterPersonenIndex: string;
    FGedcomImportAltePersonenIndexfelder: string;
    FGedcomImportAlterEhenMaster: TDataSource;
    FGedcomImportQuellKopie: TTable;
    FGedcomImportOrtKopie: TTable;
    FGedcomImportPersonenControlsDisabled: Boolean;
    FGedcomImportEhenControlsDisabled: Boolean;
    FOrtPausiert: Boolean;
    FOrtPauseBesitzer: TComponent;
    FOrtPauseAbfrage: TOrtPauseAbfrage;
    FOrtAktiv: Boolean;
    FOrtFertig: Boolean;
    FOrtFehler: string;
    FOrtMenge: Cardinal;
    FPersonenlistenTable1ControlsDisabled: Boolean;
    FPersonenlistenTable5ControlsDisabled: Boolean;
    FPersonenLadevorgangTiefe: Integer;
    FSicherungsWiederherstellungTiefe: Integer;
    FPersonenBearbeitungSnapshot: string;
    FPersonen6BearbeitungSnapshot: string;
    FPersonen7BearbeitungSnapshot: string;
    FSpitzbasisScanAktiv: Boolean;
    FSpitzbasisZustandGesichert: Boolean;
    FSpitzbasisTable8Zustand: TSpitzbasisTabellenZustand;
    FSpitzbasisTable9Zustand: TSpitzbasisTabellenZustand;
    FSpitzbasisTable18Zustand: TSpitzbasisTabellenZustand;
    FSpitzbasisTable24Zustand: TSpitzbasisTabellenZustand;
    FLeerlaufGeschlossen: Boolean;
    FLeerlaufZustaende: TList;
    FLeerlaufFehler: string;
    { Eigener, von DataSources/MasterSource entkoppelter Tabellensatz fuer
      den GEDCOM-Export. Er verhindert ds-Wechsel- und Detail-Events des
      Hauptformulars waehrend des Durchlaufs. }
    FGedcomExportAktiv: Boolean;
    FGedcomExportPersonen: TTable;
    FGedcomExportEhen: TTable;
    FGedcomExportEhen2: TTable;
    FGedcomExportPersonen4: TTable;
    FGedcomExportPersonen7: TTable;
    FGedcomExportPaare: TTable;
    FGedcomExportOrte: TTable;
    FGedcomExportQuellenTitel: TTable;
    FGedcomExportQuellen: TTable;
    FGedcomExportVorfahren: TTable;
    FGedcomExportAdoptionen: TTable;
    function KopieTabelleTabelle(AOriginal: TTable;
      const AIndex: string): TTable;
    class function FilterKnotenSQL(AKnoten: TFilterKnoten): string; static;
    class function FilterBaumTextzone(AKnoten: TFilterKnoten): Boolean; static;
    procedure BenennungErsetzen(const AAlt, ANeu, AListenindex: string;
      AListe: TTable; AListenfeld, APersonenfeld: TField);
    procedure LeseGeschwisterFuerElternteil(ANummer, AAndererElternteil,
      AElternteil: Integer; const AArt: string; AElternfeld: TField;
      var AZeile: Integer;
      AEmpfaenger: TGeschwisterRohzeileEmpfaenger);
    procedure OrtTimerTick(Sender: TObject);
    procedure SchliesseOrtScan;
    procedure MerkeSpitzbasisTabellenzustand(ATabelle: TTable;
      var AZustand: TSpitzbasisTabellenZustand);
    procedure StelleSpitzbasisTabellenzustandWiederHer(ATabelle: TTable;
      var AZustand: TSpitzbasisTabellenZustand);
    function PersonenSnapshot(DataSet: TDataSet): string;
    function LeseFamilienblattPerson7: TFamilienblattAdoptivPerson;
    function LeseEinzelpersonenWert(AWert: TEinzelpersonenWert): string;
    function LeseSpitzbasisWert(AWert: TSpitzbasisWert): string;
    function LeseSpitzbasisNummer: Integer;
    function LeseSpitzbasisVater: Integer;
    function LeseSpitzbasisMutter: Integer;
    function LeseSpitzbasisKek: Double;
    function LeseSpitzbasisText: string;
    procedure SchreibeSpitzbasisNummer(const AText: string);
    procedure SchreibeSpitzbasisText(const AText: string);
    procedure SucheVorfahrenEhequelle(const ATitel: string);
    function LeseVorfahrenEhequelle: string;
    function LeseSpitzVorfahrenEheWert(
      AWert: TSpitzVorfahrenEheWert): AnsiString;
    function LeseTaufortFuerKorrektur: string;
    procedure ErgaenzeGedcomElternfamilie(APersonen: TTable;
      AGefiltertePaare: TStrings);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  published
    qryAdoptiveltern: TQuery;
    dscAdoptiveltern: TDataSource;
    cdsAdoptiveltern: TClientDataSet;
    tblOFBArbeit: TClientDataSet;
    tblOFBArbeitNr: TAutoIncField;
    tblOFBArbeitNm: TIntegerField;
    tblOFBArbeitProb: TStringField;
    tblOFBArbeitEh: TStringField;
    tblOFBArbeitIx: TStringField;
    tblOFBArbeitNam: TStringField;
    tblOFBArbeitAus: TIntegerField;
    tblOFBArbeitHei: TStringField;
    tblGedcomReferenzen: TClientDataSet;
    tblGedcomReferenzenz: TAutoIncField;
    tblGedcomReferenzennr: TIntegerField;
    tblGedcomReferenzeninh: TStringField;
    tblGedcomReferenzeninh2: TMemoField;
    tblGedcomReferenzenalt: TStringField;
    dscPersonen: TDataSource; //58
    tblPersonen: TTable; //5C
    tblOrtAbkuerzungen: TTable; //60
    dscOrtAbkuerzungen: TDataSource; //64
    dscPersonen2: TDataSource; //68
    tblPersonen2: TTable; //6C
    dscNummernReserve: TDataSource; //70
    tblNummernReserve: TTable; //74
    tblNummernReserveNum: TIntegerField; //78
    dscEhen: TDataSource; //7C
    tblEhen: TTable; //80
    dscPersonen3: TDataSource; //84
    tblPersonen3: TTable; //88
    dscPersonen4: TDataSource; //8C
    tblPersonen4: TTable; //90
    dscPersonen5: TDataSource; //94
    tblPersonen5: TTable; //98
    tblPersonen6: TTable; //9C
    dscPersonen6: TDataSource; //A0
    tblEhen2: TTable; //A4
    dscEhen2: TDataSource; //A8
    qryWert1: TQuery; //AC
    cdsNamenstage: TClientDataSet; //B0
    dscNamenstage: TDataSource; //B4
    cdsNamenstageName: TStringField; //B8
    cdsNamenstageTag: TStringField; //BC
    cdsNamenstageMonat: TStringField; //C0
    cdsNamenstageNr: TIntegerField; //C4
    tblNachnamen: TTable; //C8
    tblOrte: TTable; //CC
    dscNachnamen: TDataSource; //D0
    dscOrte: TDataSource; //D4
    tblOrtAbkuerzungenOrt: TStringField; //D8
    dscAusgabeZeilen: TDataSource; //DC
    tblAusgabeZeilen: TTable; //E0
    dscEhen3: TDataSource; //E4
    tblEhen3: TTable; //E8
    tblWeiterePersonen: TTable; //EC
    dscWeiterePersonen: TDataSource; //F0
    tblWeiterePersonenNn: TAutoIncField; //F4
    tblWeiterePersonenNummer: TIntegerField; //F8
    tblWeiterePersonenName: TStringField; //FC
    tblWeiterePersonenGebtag: TStringField; //100
    tblWeiterePersonenGebmonat: TStringField; //104
    tblWeiterePersonenGebjahr: TStringField; //108
    tblWeiterePersonenGebort: TStringField; //10C
    tblWeiterePersonenSttag: TStringField; //110
    tblWeiterePersonenStmonat: TStringField; //114
    tblWeiterePersonenStjahr: TStringField; //118
    tblWeiterePersonenStort: TStringField; //11C
    tblWeiterePersonenHtag: TStringField; //120
    tblWeiterePersonenHmonat: TStringField; //124
    tblWeiterePersonenHjahr: TStringField; //128
    tblWeiterePersonenHort: TStringField; //12C
    tblWeiterePersonenHname: TStringField; //130
    tblWeiterePersonenGeschlecht: TStringField; //134
    dscPersonen7: TDataSource; //138
    tblPersonen7: TTable; //13C
    tblEhen4: TTable; //140
    dscEhen4: TDataSource; //144
    tblFokoAbkuerzungen: TTable; //148
    dscFokoAbkuerzungen: TDataSource; //14C
    tblFokoAbkuerzungenTX: TStringField; //150
    tblFokoAbkuerzungenABK: TStringField; //154
    tblFokoMitglieder: TTable; //158
    dscFokoMitglieder: TDataSource; //15C
    tblFokoMitgliederGV: TStringField; //160
    tblFokoMitgliederMNR: TStringField; //164
    tblFokoMitgliederNAME: TStringField; //168
    tblFokoMitgliederBEKENN: TStringField; //16C
    tblFokoMitgliederSTAAT: TStringField; //170
    tblFokoMitgliederPLZ_KZ: TStringField; //174
    tblFokoMitgliederORT: TStringField; //178
    tblFokoMitgliederTER: TStringField; //17C
    tblFokoMitgliederMK: TStringField; //180
    tblFokoMitgliederVON: TStringField; //184
    tblFokoMitgliederBIS: TStringField; //188
    tblFokoMitgliederZTRL: TStringField; //18C
    tblFokoMitgliederKORRDAT: TStringField; //190
    tblFokoMitgliederSTD: TStringField; //194
    tblFokoHofdaten: TTable; //198
    dscFokoHofdaten: TDataSource; //19C
    tblFokoHofdatenName: TStringField; //1A0
    tblFokoHofdatenOrt: TStringField; //1A4
    tblFokoHofdatenZeit: TStringField; //1A8
    tblFokoHofdatenN: TAutoIncField; //1AC
    tblFokoHofdatenBekenn: TStringField; //1B0
    tblNummernZusaetze: TTable; //1B4
    dscNummernZusaetze: TDataSource; //1B8
    tblNummernZusaetzeNo: TStringField; //1BC
    tblNummernZusaetzeZus: TMemoField; //1C0
    tblImportQuelle: TTable; //1C4
    dscImportQuelle: TDataSource; //1C8
    dscVorfahren: TDataSource; //1CC
    tblVorfahren: TTable; //1D0
    dscGedcomHeader: TDataSource; //1D4
    dscGedcomRepos: TDataSource; //1D8
    tblGedcomHeader: TTable; //1DC
    tblGedcomRepos: TTable; //1E0
    tblAusgabeZeilenNr: TAutoIncField; //1E4
    tblAusgabeZeilenZeile: TMemoField; //1E8
    tblAusgabeZeilenNm: TStringField; //1EC
    tblAusgabeZeilenNm2: TStringField; //1F0
    tblAusgabeZeilenNm3: TStringField; //1F4
    tblAlphabetListe: TTable; //1F8
    dscAlphabetListe: TDataSource; //1FC
    tblAlphabetListeNr: TAutoIncField; //200
    tblAlphabetListeDsn: TIntegerField; //204
    tblAlphabetListeKn: TStringField; //208
    tblAlphabetListeNamvorn: TStringField; //20C
    tblAlphabetListeGeb: TStringField; //210
    tblAlphabetListeSterb: TStringField; //214
    tblAlphabetListeKmt: TStringField; //218
    tblGedcomNg2h1: TTable; //21C
    dscGedcomNg2h1: TDataSource; //220
    tblVorfahrenPp: TIntegerField; //224
    tblVorfahrenLfdn: TIntegerField; //228
    tblVorfahrenNummer: TIntegerField; //22C
    tblVorfahrenKek: TFloatField; //230
    tblVorfahrenGen: TIntegerField; //234
    tblVorfahrenKekr: TFloatField; //238
    tblVorfahrenGeschlecht: TStringField; //23C
    tblVorfahrenHd: TStringField; //240
    tblNachnamenName: TStringField; //244
    tblGedcomQuellen: TTable; //248
    dscGedcomQuellen: TDataSource; //24C
    tblGedcomNg2h1N: TAutoIncField; //250
    tblGedcomNg2h1Nr: TIntegerField; //254
    tblGedcomNg2h1Bn: TIntegerField; //258
    tblGedcomNg2h1Ep: TIntegerField; //25C
    tblGedcomNg2h1Elt: TIntegerField; //260
    tblGedcomNg2h1Absz: TIntegerField; //264
    tblGedcomNg2h1Ord: TIntegerField; //268
    tblGedcomNg2h1K: TStringField; //26C
    tblGedcomNg2h1E: TIntegerField; //270
    tblGedcomNg2h2: TTable; //274
    dscGedcomNg2h2: TDataSource; //278
    tblGedcomNg2h2N: TAutoIncField; //27C
    tblGedcomNg2h2Nr: TIntegerField; //280
    tblGedcomNg2h2Bn: TIntegerField; //284
    tblGedcomNg2h2Ep: TIntegerField; //288
    tblGedcomNg2h2Elt: TIntegerField; //28C
    tblGedcomNg2h2Absz: TIntegerField; //290
    tblGedcomNg2h2Ord: TIntegerField; //294
    tblGedcomNg2h2K: TStringField; //298
    tblGedcomNg2h2E: TIntegerField; //29C
    tblGedcomNg2h1Lf: TIntegerField; //2A0
    tblAdoptionen: TTable; //2A4
    dscAdoptionen: TDataSource; //2A8
    tblAdoptionenNummer: TIntegerField; //2AC
    tblAdoptionenAv: TIntegerField; //2B0
    tblAdoptionenAm: TIntegerField; //2B4
    tblPaare: TTable; //2B8
    dscPaare: TDataSource; //2BC
    tblPaareN: TAutoIncField; //2C0
    tblPaareFv: TStringField; //2C4
    tblPaareFm: TStringField; //2C8
    tblPaareFk: TStringField; //2CC
    tblPaareFn: TStringField; //2D0
    tblPaareH: TStringField; //2D4
    tblPaareHo: TStringField; //2D8
    tblPaareS: TStringField; //2DC
    tblPaareSo: TStringField; //2E0
    tblPaareSch: TStringField; //2E4
    tblPaareScho: TStringField; //2E8
    tblPaareVb: TStringField; //2EC
    tblPaareIndj: TStringField; //2F0
    tblPaareIndm: TStringField; //2F4
    tblPaareHq: TStringField; //2F8
    tblPaareSq: TStringField; //2FC
    tblPaareSchq: TStringField; //300
    tblGedcomHeaderZ: TAutoIncField; //304
    tblGedcomHeaderN: TIntegerField; //308
    tblGedcomHeaderA: TIntegerField; //30C
    tblPaareHtz: TStringField; //310
    tblPaareStz: TStringField; //314
    dscGedcomEreignisse: TDataSource; //318
    tblGedcomEreignisse: TTable; //31C
    tblGedcomEreignisseTyp: TStringField; //320
    tblGedcomEreignisseInh: TMemoField; //324
    tblGedcomReposZ: TAutoIncField; //328
    tblGedcomReposNr: TIntegerField; //32C
    tblGedcomReposInh: TStringField; //330
    tblGedcomReposInh2: TMemoField; //334
    tblGedcomReposAlt: TStringField; //338
    tblOrteFoko: TTable; //33C
    dscOrteFoko: TDataSource; //340
    tblOrteFokoOrt: TStringField; //344
    tblOrteFokoPLZ: TStringField; //348
    tblOrteFokoLand: TStringField; //34C
    tblOrteFokoRegBez: TStringField; //350
    tblOrteFokoFOKO_ID: TStringField; //354
    tblOrteFokoBland: TStringField; //358
    tblOrteFokoGde: TStringField; //35C
    tblOrteFokoPfr: TStringField; //360
    tblOrteFokoLkr: TStringField; //364
    tblOrteFokoAbk: TStringField; //368
    tblOrteFokoLg: TStringField; //36C
    tblOrteFokoBg: TStringField; //370
    tblOrteFokoMaid: TStringField; //374
    tblGedcomQuellenQuelle: TStringField; //378
    dscBerufe: TDataSource; //37C
    tblBerufe: TTable; //380
    tblBerufeNN: TAutoIncField; //384
    tblBerufeOcc: TStringField; //388
    dscLfbh: TDataSource; //38C
    tblLfbh: TTable; //390
    tblLfbhNr: TAutoIncField; //394
    tblLfbhNm: TIntegerField; //398
    tblLfbhProb: TStringField; //39C
    tblLfbhEh: TStringField; //3A0
    tblLfbhIx: TStringField; //3A4
    tblLfbhNam: TStringField; //3A8
    tblLfbhAus: TIntegerField; //3AC
    tblEhen2Numr: TAutoIncField; //3B0
    tblEhen2Nummer: TIntegerField; //3B4
    tblEhen2Epnum: TIntegerField; //3B8
    tblEhen2Htag: TStringField; //3BC
    tblEhen2Hmonat: TStringField; //3C0
    tblEhen2Hjahr: TStringField; //3C4
    tblEhen2Hort: TStringField; //3C8
    tblEhen2Trauz: TStringField; //3CC
    tblEhen2Satag: TStringField; //3D0
    tblEhen2Samonat: TStringField; //3D4
    tblEhen2Sajahr: TStringField; //3D8
    tblEhen2Saort: TStringField; //3DC
    tblEhen2Satrauz: TStringField; //3E0
    tblEhen2Verbind: TStringField; //3E4
    tblEhen2Schtag: TStringField; //3E8
    tblEhen2Schmonat: TStringField; //3EC
    tblEhen2Schjahr: TStringField; //3F0
    tblEhen2Schort: TStringField; //3F4
    tblEhen2Hqu: TStringField; //3F8
    tblEhen2Saqu: TStringField; //3FC
    tblEhen2Schqu: TStringField; //400
    tblEhen2Indj: TStringField; //404
    tblEhen2Indm: TStringField; //408
    tblEhenNumr: TAutoIncField; //40C
    tblEhenNummer: TIntegerField; //410
    tblEhenEpnum: TIntegerField; //414
    tblEhenHtag: TStringField; //418
    tblEhenHmonat: TStringField; //41C
    tblEhenHjahr: TStringField; //420
    tblEhenHort: TStringField; //424
    tblEhenTrauz: TStringField; //428
    tblEhenSatag: TStringField; //42C
    tblEhenSamonat: TStringField; //430
    tblEhenSajahr: TStringField; //434
    tblEhenSaort: TStringField; //438
    tblEhenSatrauz: TStringField; //43C
    tblEhenVerbind: TStringField; //440
    tblEhenSchtag: TStringField; //444
    tblEhenSchmonat: TStringField; //448
    tblEhenSchjahr: TStringField; //44C
    tblEhenSchort: TStringField; //450
    tblEhenHqu: TStringField; //454
    tblEhenSaqu: TStringField; //458
    tblEhenSchqu: TStringField; //45C
    tblEhenIndj: TStringField; //460
    tblEhenIndm: TStringField; //464
    tblEhen3Numr: TAutoIncField; //468
    tblEhen3Nummer: TIntegerField; //46C
    tblEhen3Epnum: TIntegerField; //470
    tblEhen3Htag: TStringField; //474
    tblEhen3Hmonat: TStringField; //478
    tblEhen3Hjahr: TStringField; //47C
    tblEhen3Hort: TStringField; //480
    tblEhen3Trauz: TStringField; //484
    tblEhen3Satag: TStringField; //488
    tblEhen3Samonat: TStringField; //48C
    tblEhen3Sajahr: TStringField; //490
    tblEhen3Saort: TStringField; //494
    tblEhen3Satrauz: TStringField; //498
    tblEhen3Verbind: TStringField; //49C
    tblEhen3Schtag: TStringField; //4A0
    tblEhen3Schmonat: TStringField; //4A4
    tblEhen3Schjahr: TStringField; //4A8
    tblEhen3Schort: TStringField; //4AC
    tblEhen3Hqu: TStringField; //4B0
    tblEhen3Saqu: TStringField; //4B4
    tblEhen3Schqu: TStringField; //4B8
    tblEhen3Indj: TStringField; //4BC
    tblEhen3Indm: TStringField; //4C0
    tblEhen4Numr: TAutoIncField; //4C4
    tblEhen4Nummer: TIntegerField; //4C8
    tblEhen4Epnum: TIntegerField; //4CC
    tblEhen4Htag: TStringField; //4D0
    tblEhen4Hmonat: TStringField; //4D4
    tblEhen4Hjahr: TStringField; //4D8
    tblEhen4Hort: TStringField; //4DC
    tblEhen4Trauz: TStringField; //4E0
    tblEhen4Satag: TStringField; //4E4
    tblEhen4Samonat: TStringField; //4E8
    tblEhen4Sajahr: TStringField; //4EC
    tblEhen4Saort: TStringField; //4F0
    tblEhen4Satrauz: TStringField; //4F4
    tblEhen4Verbind: TStringField; //4F8
    tblEhen4Schtag: TStringField; //4FC
    tblEhen4Schmonat: TStringField; //500
    tblEhen4Schjahr: TStringField; //504
    tblEhen4Schort: TStringField; //508
    tblEhen4Hqu: TStringField; //50C
    tblEhen4Saqu: TStringField; //510
    tblEhen4Schqu: TStringField; //514
    tblEhen4Indj: TStringField; //518
    tblEhen4Indm: TStringField; //51C
    tblHofnamen: TTable; //520
    dscHofnamen: TDataSource; //524
    tblHofnamenHofname: TStringField; //528
    dscGedcomQuellenTitel: TDataSource; //52C
    tblGedcomQuellenTitel: TTable; //530
    tblPersonenNummer: TIntegerField; //534
    tblPersonenVater: TIntegerField; //538
    tblPersonenMutter: TIntegerField; //53C
    tblPersonenName: TStringField; //540
    tblPersonenVornamen: TStringField; //544
    tblPersonenGeschlecht: TStringField; //548
    tblPersonenReligion: TStringField; //54C
    tblPersonenBeruf: TStringField; //550
    tblPersonenGebtag: TStringField; //554
    tblPersonenGebmonat: TStringField; //558
    tblPersonenGebjahr: TStringField; //55C
    tblPersonenGebort: TStringField; //560
    tblPersonenTauftag: TStringField; //564
    tblPersonenTaufmonat: TStringField; //568
    tblPersonenTaufjahr: TStringField; //56C
    tblPersonenTaufort: TStringField; //570
    tblPersonenTaufpat: TStringField; //574
    tblPersonenLebensort: TStringField; //578
    tblPersonenSttag: TStringField; //57C
    tblPersonenStmonat: TStringField; //580
    tblPersonenStjahr: TStringField; //584
    tblPersonenStort: TStringField; //588
    tblPersonenTodesurs: TStringField; //58C
    tblPersonenBegtag: TStringField; //590
    tblPersonenBegmonat: TStringField; //594
    tblPersonenBegjahr: TStringField; //598
    tblPersonenBegort: TStringField; //59C
    tblPersonenQuelleg: TStringField; //5A0
    tblPersonenQuellet: TStringField; //5A4
    tblPersonenQuelles: TStringField; //5A8
    tblPersonenQuelleb: TStringField; //5AC
    tblPersonenKommentar: TMemoField; //5B0
    tblPersonenLebt: TStringField; //5B4
    tblPersonenBild: TGraphicField; //5B8
    tblPersonenNamex: TStringField; //5BC
    tblPersonenIDNR: TStringField; //5C0
    tblPersonenKistat: TStringField; //5C4
    tblPersonenHausname: TStringField; //5C8
    tblPersonenAdr1: TStringField; //5CC
    tblPersonenAdr2: TStringField; //5D0
    tblPersonenPLZ: TStringField; //5D4
    tblPersonenOrt: TStringField; //5D8
    tblPersonenAdrzus: TStringField; //5DC
    tblPersonenIndj: TStringField; //5E0
    tblPersonenIndm: TStringField; //5E4
    tblPersonenIndt: TStringField; //5E8
    tblPersonenAlter: TStringField; //5EC
    tblPersonenTel: TStringField; //5F0
    tblPersonenEma: TStringField; //5F4
    tblPersonenUr: TStringField; //5F8
    tblPersonenQuelle: TStringField; //5FC
    tblPersonenRufname: TStringField; //600
    tblPersonen2Nummer: TIntegerField; //604
    tblPersonen2Vater: TIntegerField; //608
    tblPersonen2Mutter: TIntegerField; //60C
    tblPersonen2Name: TStringField; //610
    tblPersonen2Vornamen: TStringField; //614
    tblPersonen2Geschlecht: TStringField; //618
    tblPersonen2Religion: TStringField; //61C
    tblPersonen2Beruf: TStringField; //620
    tblPersonen2Gebtag: TStringField; //624
    tblPersonen2Gebmonat: TStringField; //628
    tblPersonen2Gebjahr: TStringField; //62C
    tblPersonen2Gebort: TStringField; //630
    tblPersonen2Tauftag: TStringField; //634
    tblPersonen2Taufmonat: TStringField; //638
    tblPersonen2Taufjahr: TStringField; //63C
    tblPersonen2Taufort: TStringField; //640
    tblPersonen2Taufpat: TStringField; //644
    tblPersonen2Lebensort: TStringField; //648
    tblPersonen2Sttag: TStringField; //64C
    tblPersonen2Stmonat: TStringField; //650
    tblPersonen2Stjahr: TStringField; //654
    tblPersonen2Stort: TStringField; //658
    tblPersonen2Todesurs: TStringField; //65C
    tblPersonen2Begtag: TStringField; //660
    tblPersonen2Begmonat: TStringField; //664
    tblPersonen2Begjahr: TStringField; //668
    tblPersonen2Begort: TStringField; //66C
    tblPersonen2Quelleg: TStringField; //670
    tblPersonen2Quellet: TStringField; //674
    tblPersonen2Quelles: TStringField; //678
    tblPersonen2Quelleb: TStringField; //67C
    tblPersonen2Kommentar: TMemoField; //680
    tblPersonen2Lebt: TStringField; //684
    tblPersonen2Bild: TGraphicField; //688
    tblPersonen2Namex: TStringField; //68C
    tblPersonen2IDNR: TStringField; //690
    tblPersonen2Kistat: TStringField; //694
    tblPersonen2Hausname: TStringField; //698
    tblPersonen2Adr1: TStringField; //69C
    tblPersonen2Adr2: TStringField; //6A0
    tblPersonen2PLZ: TStringField; //6A4
    tblPersonen2Ort: TStringField; //6A8
    tblPersonen2Adrzus: TStringField; //6AC
    tblPersonen2Indj: TStringField; //6B0
    tblPersonen2Indm: TStringField; //6B4
    tblPersonen2Indt: TStringField; //6B8
    tblPersonen2Alter: TStringField; //6BC
    tblPersonen2Tel: TStringField; //6C0
    tblPersonen2Ema: TStringField; //6C4
    tblPersonen2Ur: TStringField; //6C8
    tblPersonen2Quelle: TStringField; //6CC
    tblPersonen2Rufname: TStringField; //6D0
    tblPersonen3Nummer: TIntegerField; //6D4
    tblPersonen3Vater: TIntegerField; //6D8
    tblPersonen3Mutter: TIntegerField; //6DC
    tblPersonen3Name: TStringField; //6E0
    tblPersonen3Vornamen: TStringField; //6E4
    tblPersonen3Geschlecht: TStringField; //6E8
    tblPersonen3Religion: TStringField; //6EC
    tblPersonen3Beruf: TStringField; //6F0
    tblPersonen3Gebtag: TStringField; //6F4
    tblPersonen3Gebmonat: TStringField; //6F8
    tblPersonen3Gebjahr: TStringField; //6FC
    tblPersonen3Gebort: TStringField; //700
    tblPersonen3Tauftag: TStringField; //704
    tblPersonen3Taufmonat: TStringField; //708
    tblPersonen3Taufjahr: TStringField; //70C
    tblPersonen3Taufort: TStringField; //710
    tblPersonen3Taufpat: TStringField; //714
    tblPersonen3Lebensort: TStringField; //718
    tblPersonen3Sttag: TStringField; //71C
    tblPersonen3Stmonat: TStringField; //720
    tblPersonen3Stjahr: TStringField; //724
    tblPersonen3Stort: TStringField; //728
    tblPersonen3Todesurs: TStringField; //72C
    tblPersonen3Begtag: TStringField; //730
    tblPersonen3Begmonat: TStringField; //734
    tblPersonen3Begjahr: TStringField; //738
    tblPersonen3Begort: TStringField; //73C
    tblPersonen3Quelleg: TStringField; //740
    tblPersonen3Quellet: TStringField; //744
    tblPersonen3Quelles: TStringField; //748
    tblPersonen3Quelleb: TStringField; //74C
    tblPersonen3Kommentar: TMemoField; //750
    tblPersonen3Lebt: TStringField; //754
    tblPersonen3Bild: TGraphicField; //758
    tblPersonen3Namex: TStringField; //75C
    tblPersonen3IDNR: TStringField; //760
    tblPersonen3Kistat: TStringField; //764
    tblPersonen3Hausname: TStringField; //768
    tblPersonen3Adr1: TStringField; //76C
    tblPersonen3Adr2: TStringField; //770
    tblPersonen3PLZ: TStringField; //774
    tblPersonen3Ort: TStringField; //778
    tblPersonen3Adrzus: TStringField; //77C
    tblPersonen3Indj: TStringField; //780
    tblPersonen3Indm: TStringField; //784
    tblPersonen3Indt: TStringField; //788
    tblPersonen3Alter: TStringField; //78C
    tblPersonen3Tel: TStringField; //790
    tblPersonen3Ema: TStringField; //794
    tblPersonen3Ur: TStringField; //798
    tblPersonen3Quelle: TStringField; //79C
    tblPersonen3Rufname: TStringField; //7A0
    tblPersonen5Nummer: TIntegerField; //7A4
    tblPersonen5Vater: TIntegerField; //7A8
    tblPersonen5Mutter: TIntegerField; //7AC
    tblPersonen5Name: TStringField; //7B0
    tblPersonen5Vornamen: TStringField; //7B4
    tblPersonen5Geschlecht: TStringField; //7B8
    tblPersonen5Religion: TStringField; //7BC
    tblPersonen5Beruf: TStringField; //7C0
    tblPersonen5Gebtag: TStringField; //7C4
    tblPersonen5Gebmonat: TStringField; //7C8
    tblPersonen5Gebjahr: TStringField; //7CC
    tblPersonen5Gebort: TStringField; //7D0
    tblPersonen5Tauftag: TStringField; //7D4
    tblPersonen5Taufmonat: TStringField; //7D8
    tblPersonen5Taufjahr: TStringField; //7DC
    tblPersonen5Taufort: TStringField; //7E0
    tblPersonen5Taufpat: TStringField; //7E4
    tblPersonen5Lebensort: TStringField; //7E8
    tblPersonen5Sttag: TStringField; //7EC
    tblPersonen5Stmonat: TStringField; //7F0
    tblPersonen5Stjahr: TStringField; //7F4
    tblPersonen5Stort: TStringField; //7F8
    tblPersonen5Todesurs: TStringField; //7FC
    tblPersonen5Begtag: TStringField; //800
    tblPersonen5Begmonat: TStringField; //804
    tblPersonen5Begjahr: TStringField; //808
    tblPersonen5Begort: TStringField; //80C
    tblPersonen5Quelleg: TStringField; //810
    tblPersonen5Quellet: TStringField; //814
    tblPersonen5Quelles: TStringField; //818
    tblPersonen5Quelleb: TStringField; //81C
    tblPersonen5Kommentar: TMemoField; //820
    tblPersonen5Lebt: TStringField; //824
    tblPersonen5Bild: TGraphicField; //828
    tblPersonen5Namex: TStringField; //82C
    tblPersonen5IDNR: TStringField; //830
    tblPersonen5Kistat: TStringField; //834
    tblPersonen5Hausname: TStringField; //838
    tblPersonen5Adr1: TStringField; //83C
    tblPersonen5Adr2: TStringField; //840
    tblPersonen5PLZ: TStringField; //844
    tblPersonen5Ort: TStringField; //848
    tblPersonen5Adrzus: TStringField; //84C
    tblPersonen5Indj: TStringField; //850
    tblPersonen5Indm: TStringField; //854
    tblPersonen5Indt: TStringField; //858
    tblPersonen5Alter: TStringField; //85C
    tblPersonen5Tel: TStringField; //860
    tblPersonen5Ema: TStringField; //864
    tblPersonen5Ur: TStringField; //868
    tblPersonen5Quelle: TStringField; //86C
    tblPersonen5Rufname: TStringField; //870
    tblPersonen6Nummer: TIntegerField; //874
    tblPersonen6Vater: TIntegerField; //878
    tblPersonen6Mutter: TIntegerField; //87C
    tblPersonen6Name: TStringField; //880
    tblPersonen6Vornamen: TStringField; //884
    tblPersonen6Geschlecht: TStringField; //888
    tblPersonen6Religion: TStringField; //88C
    tblPersonen6Beruf: TStringField; //890
    tblPersonen6Gebtag: TStringField; //894
    tblPersonen6Gebmonat: TStringField; //898
    tblPersonen6Gebjahr: TStringField; //89C
    tblPersonen6Gebort: TStringField; //8A0
    tblPersonen6Tauftag: TStringField; //8A4
    tblPersonen6Taufmonat: TStringField; //8A8
    tblPersonen6Taufjahr: TStringField; //8AC
    tblPersonen6Taufort: TStringField; //8B0
    tblPersonen6Taufpat: TStringField; //8B4
    tblPersonen6Lebensort: TStringField; //8B8
    tblPersonen6Sttag: TStringField; //8BC
    tblPersonen6Stmonat: TStringField; //8C0
    tblPersonen6Stjahr: TStringField; //8C4
    tblPersonen6Stort: TStringField; //8C8
    tblPersonen6Todesurs: TStringField; //8CC
    tblPersonen6Begtag: TStringField; //8D0
    tblPersonen6Begmonat: TStringField; //8D4
    tblPersonen6Begjahr: TStringField; //8D8
    tblPersonen6Begort: TStringField; //8DC
    tblPersonen6Quelleg: TStringField; //8E0
    tblPersonen6Quellet: TStringField; //8E4
    tblPersonen6Quelles: TStringField; //8E8
    tblPersonen6Quelleb: TStringField; //8EC
    tblPersonen6Kommentar: TMemoField; //8F0
    tblPersonen6Lebt: TStringField; //8F4
    tblPersonen6Bild: TGraphicField; //8F8
    tblPersonen6Namex: TStringField; //8FC
    tblPersonen6IDNR: TStringField; //900
    tblPersonen6Kistat: TStringField; //904
    tblPersonen6Hausname: TStringField; //908
    tblPersonen6Adr1: TStringField; //90C
    tblPersonen6Adr2: TStringField; //910
    tblPersonen6PLZ: TStringField; //914
    tblPersonen6Ort: TStringField; //918
    tblPersonen6Adrzus: TStringField; //91C
    tblPersonen6Indj: TStringField; //920
    tblPersonen6Indm: TStringField; //924
    tblPersonen6Indt: TStringField; //928
    tblPersonen6Alter: TStringField; //92C
    tblPersonen6Tel: TStringField; //930
    tblPersonen6Ema: TStringField; //934
    tblPersonen6Ur: TStringField; //938
    tblPersonen6Quelle: TStringField; //93C
    tblPersonen6Rufname: TStringField; //940
    tblPersonen7Nummer: TIntegerField; //944
    tblPersonen7Vater: TIntegerField; //948
    tblPersonen7Mutter: TIntegerField; //94C
    tblPersonen7Name: TStringField; //950
    tblPersonen7Vornamen: TStringField; //954
    tblPersonen7Geschlecht: TStringField; //958
    tblPersonen7Religion: TStringField; //95C
    tblPersonen7Beruf: TStringField; //960
    tblPersonen7Gebtag: TStringField; //964
    tblPersonen7Gebmonat: TStringField; //968
    tblPersonen7Gebjahr: TStringField; //96C
    tblPersonen7Gebort: TStringField; //970
    tblPersonen7Tauftag: TStringField; //974
    tblPersonen7Taufmonat: TStringField; //978
    tblPersonen7Taufjahr: TStringField; //97C
    tblPersonen7Taufort: TStringField; //980
    tblPersonen7Taufpat: TStringField; //984
    tblPersonen7Lebensort: TStringField; //988
    tblPersonen7Sttag: TStringField; //98C
    tblPersonen7Stmonat: TStringField; //990
    tblPersonen7Stjahr: TStringField; //994
    tblPersonen7Stort: TStringField; //998
    tblPersonen7Todesurs: TStringField; //99C
    tblPersonen7Begtag: TStringField; //9A0
    tblPersonen7Begmonat: TStringField; //9A4
    tblPersonen7Begjahr: TStringField; //9A8
    tblPersonen7Begort: TStringField; //9AC
    tblPersonen7Quelleg: TStringField; //9B0
    tblPersonen7Quellet: TStringField; //9B4
    tblPersonen7Quelles: TStringField; //9B8
    tblPersonen7Quelleb: TStringField; //9BC
    tblPersonen7Kommentar: TMemoField; //9C0
    tblPersonen7Lebt: TStringField; //9C4
    tblPersonen7Bild: TGraphicField; //9C8
    tblPersonen7Namex: TStringField; //9CC
    tblPersonen7IDNR: TStringField; //9D0
    tblPersonen7Kistat: TStringField; //9D4
    tblPersonen7Hausname: TStringField; //9D8
    tblPersonen7Adr1: TStringField; //9DC
    tblPersonen7Adr2: TStringField; //9E0
    tblPersonen7PLZ: TStringField; //9E4
    tblPersonen7Ort: TStringField; //9E8
    tblPersonen7Adrzus: TStringField; //9EC
    tblPersonen7Indj: TStringField; //9F0
    tblPersonen7Indm: TStringField; //9F4
    tblPersonen7Indt: TStringField; //9F8
    tblPersonen7Alter: TStringField; //9FC
    tblPersonen7Tel: TStringField; //A00
    tblPersonen7Ema: TStringField; //A04
    tblPersonen7Ur: TStringField; //A08
    tblPersonen7Quelle: TStringField; //A0C
    tblPersonen7Rufname: TStringField; //A10
    tblGedcomQuellenTitelN: TAutoIncField; //A14
    tblGedcomQuellenTitelTitel: TStringField; //A18
    tblGedcomQuellenTitelAbk: TStringField; //A1C
    tblGedcomQuellenTitelEreig: TStringField; //A20
    tblGedcomQuellenTitelVon: TStringField; //A24
    tblGedcomQuellenTitelBis: TStringField; //A28
    tblGedcomQuellenTitelStandort: TStringField; //A2C
    tblGedcomQuellenTitelPubl: TMemoField; //A30
    tblGedcomQuellenTitelRep: TStringField; //A34
    tblGedcomQuellenTitelBem: TMemoField; //A38
    tblGedcomQuellenTitelBestand: TStringField; //A3C
    tblGedcomQuellenTitelMed: TStringField; //A40
    tblOrteOrt: TStringField; //A44
    tblOrtePLZ: TStringField; //A48
    tblOrteLand: TStringField; //A4C
    tblOrteRegBez: TStringField; //A50
    tblOrteGov: TStringField; //A54
    tblOrteBland: TStringField; //A58
    tblOrteGde: TStringField; //A5C
    tblOrtePfr: TStringField; //A60
    tblOrteLkr: TStringField; //A64
    tblOrteAbk: TStringField; //A68
    tblOrteLg: TStringField; //A6C
    tblOrteBg: TStringField; //A70
    tblOrteMaid: TStringField; //A74
    tblPersonen4Nummer: TIntegerField; //A78
    tblPersonen4Vater: TIntegerField; //A7C
    tblPersonen4Mutter: TIntegerField; //A80
    tblPersonen4Name: TStringField; //A84
    tblPersonen4Vornamen: TStringField; //A88
    tblPersonen4Geschlecht: TStringField; //A8C
    tblPersonen4Religion: TStringField; //A90
    tblPersonen4Beruf: TStringField; //A94
    tblPersonen4Gebtag: TStringField; //A98
    tblPersonen4Gebmonat: TStringField; //A9C
    tblPersonen4Gebjahr: TStringField; //AA0
    tblPersonen4Gebort: TStringField; //AA4
    tblPersonen4Tauftag: TStringField; //AA8
    tblPersonen4Taufmonat: TStringField; //AAC
    tblPersonen4Taufjahr: TStringField; //AB0
    tblPersonen4Taufort: TStringField; //AB4
    tblPersonen4Taufpat: TStringField; //AB8
    tblPersonen4Lebensort: TStringField; //ABC
    tblPersonen4Sttag: TStringField; //AC0
    tblPersonen4Stmonat: TStringField; //AC4
    tblPersonen4Stjahr: TStringField; //AC8
    tblPersonen4Stort: TStringField; //ACC
    tblPersonen4Todesurs: TStringField; //AD0
    tblPersonen4Begtag: TStringField; //AD4
    tblPersonen4Begmonat: TStringField; //AD8
    tblPersonen4Begjahr: TStringField; //ADC
    tblPersonen4Begort: TStringField; //AE0
    tblPersonen4Quelleg: TStringField; //AE4
    tblPersonen4Quellet: TStringField; //AE8
    tblPersonen4Quelles: TStringField; //AEC
    tblPersonen4Quelleb: TStringField; //AF0
    tblPersonen4Kommentar: TMemoField; //AF4
    tblPersonen4Lebt: TStringField; //AF8
    tblPersonen4Bild: TGraphicField; //AFC
    tblPersonen4Namex: TStringField; //B00
    tblPersonen4IDNR: TStringField; //B04
    tblPersonen4Kistat: TStringField; //B08
    tblPersonen4Hausname: TStringField; //B0C
    tblPersonen4Adr1: TStringField; //B10
    tblPersonen4Adr2: TStringField; //B14
    tblPersonen4PLZ: TStringField; //B18
    tblPersonen4Ort: TStringField; //B1C
    tblPersonen4Adrzus: TStringField; //B20
    tblPersonen4Indj: TStringField; //B24
    tblPersonen4Indm: TStringField; //B28
    tblPersonen4Indt: TStringField; //B2C
    tblPersonen4Alter: TStringField; //B30
    tblPersonen4Tel: TStringField; //B34
    tblPersonen4Ema: TStringField; //B38
    tblPersonen4Ur: TStringField; //B3C
    tblPersonen4Quelle: TStringField; //B40
    tblPersonen4Rufname: TStringField; //B44
    procedure PersonenBeforeEdit(DataSet: TDataSet);
    procedure PersonenBeforePost(DataSet: TDataSet);
  public
    destructor Destroy; override;
    procedure StarteOrtsvorschlaege;
    procedure StoppeOrtsvorschlaege;
    procedure PausiereOrtsvorschlaege(APausieren: Boolean);
    procedure SetzeOrtPauseAbfrage(ABesitzer: TComponent;
      AAbfrage: TOrtPauseAbfrage);
    procedure VerarbeiteOrtsvorschlaege;
    procedure OrtsvorschlagSnapshot(const AFilter: string;
      AVerwendeteOrte, AErgebnis: TStrings);
    procedure MerkeOrtsvorschlag(const AOrt: string);
    procedure RegistriereOrt(const AOrt: string);
    procedure RegistriereDetailsEheorte(const AHeirat, AStandesamt,
      AScheidung: string);
    procedure AktualisiereDetailsIndexdatum(APersonen: TDataSet);
    procedure PruefeDetailsEhePersonenquelle(APersonen: TDataSet);
    procedure SpeichereDetailsEhe(APersonen: TDataSet; APartner: Integer;
      ALesen: TEheSpiegelwerteLesen);
    procedure UebernehmeDetailsElternteil(APersonen: TDataSet;
      AKind, AElternteil: Integer; ARolle: TFamilienVerknuepfung);
    procedure PositioniereNachDetails(APersonen: TDataSet; ANummer: Integer);
    function EntferneNamenlosenDetailsDatensatz(APersonen: TDataSet): Boolean;
    procedure BereiteElternEinfuegenVor;
    function PositioniereOrtsdatei(const AOrt: string): Boolean;
    procedure BereiteNamenseingabeVor;
    procedure SpeichereEingegebenenNachnamen(const AName: string);
    procedure BereiteDirekteQuelleneingabeVor(AEhenOeffnen: Boolean);
    procedure SpeichereDirekteQuelle(AFeld: TQuellenEingabefeld;
      const ATitel: string);
    procedure BereiteDirekteOrtseingabeVor;
    procedure SpeichereDirektenOrt(AFeld: TOrtsEingabefeld; const AOrt: string);
    procedure SchliesseBearbeitungMitQuellenAb(ADaten: TDataSet;
      var AGemerktePerson: Integer);
    function FuegeSuchtrefferAlsPartnerEin(APerson, APartner: Integer): Boolean;
    procedure SetzeSuchtrefferAlsKind(APerson, APartner, ABezug,
      AKind: Integer; AZuordnung: TSuchtrefferKindEltern);
    procedure BeginneSuchtrefferAlsEltern(AElternfeld: TSuchtrefferElternfeld);
    procedure EntferneBiologischeEltern(AKind: Integer);
    function PositioniereEheFuerPartner(ADaten: TDataSet; APartner: Integer;
      out AQuellen: TEheQuellen): Boolean;
    procedure SpeichereEheFallsNoetig(ADaten: TDataSet);
    procedure EntfernePartnerverbindung(APartner: Integer);
    procedure BereiteSuchtrefferVor(const AIndex: string);
    procedure SetzeAuswahlJahresfilter(AJahr: Integer);
    procedure BereiteAuswahllisteVor(const AIndex: string);
    procedure SucheAuswahlNummer(ANummer: Integer);
    procedure SucheAuswahlNamen(const AIndex, AName, AVorname: string);
    procedure SucheAuswahlBuchstaben(const ABuchstabe: string);
    function PositioniereAuswahlperson(ANummer: Integer): Boolean;
    procedure PositionierePersonenNachImport(var AHoechsteNummer: Integer);
    procedure OeffneNachDOSImport;
    procedure OeffneEhenNachOSImport;
    function SucheHausnamen(const AName: string): Boolean;
    procedure PositionierePerson(ANummer: Integer);
    function FindePerson(ANummer: Integer; ANummernindex: Boolean): Boolean;
    procedure BereiteKindPartnerSucheVor;
    function LeseKindPartnerNamen(ANummer: Integer;
      out AName, AVorname: string): Boolean;
    procedure LeseAktuellenPersonennamen(out AName, AVorname: string);
    function LeseFamilienblattEhe: TFamilienblattEheDaten;
    function LeseFamilienblattElternEhe(out ADaten: TFamilienblattEheDaten): Boolean;
    function PositioniereFamilienblattStartElternteil(AVater: Boolean): Boolean;
    function LeseFamilienblattAdoption(ANummer: Integer;
      out ADaten: TFamilienblattAdoptivEltern): Boolean;
    function LeseFamilienblattPersonKopf: TFamilienblattPersonKopf;
    function LeseFamilienblattLebensdaten: TFamilienblattLebensdaten;
    function LeseFamilienblattPersonZusatz: TFamilienblattPersonZusatz;
    function LeseFamilienblattKommentar: string;
    function LeseFamilienblattVerwandtenKopf: TFamilienblattVerwandtenKopf;
    function LeseFamilienblattVerwandtenLeben: TFamilienblattLebensdaten;
    function LeseFamilienblattVerwandtenKommentar: string;
    procedure BereiteFamilienblattOrtVor(AArt: TFamilienblattOrtAktion;
      const AOrt: string);
    function LeseFamilienblattVerwandtenEhe: TFamilienblattEheDaten;
    function LeseFamilienblattVerwandtenEhepartner: TFamilienblattEhepartner;
    function BeginneFamilienblattVerwandtenEhen: Boolean;
    function LeseFamilienblattVerwandtenEhezeile(out AEhe: TFamilienblattEheDaten;
      out APartner: TFamilienblattEhepartner): Boolean;
    procedure NaechsteFamilienblattVerwandtenEhe;
    function LeseFamilienblattVerwandtenAdoptiveltern(
      out ADaten: TFamilienblattAdoptivEltern): Boolean;
    function LeseFamilienblattAdoptivkinder: TFamilienblattAdoptivPersonen;
    procedure SetzeHausnamenfilter(const AName: string);
    procedure BereitePartnersucheVor;
    procedure DurchlaufePartnersuche(const AName, AVorname: string;
      AEmpfaenger: TPartnersucheEmpfaenger;
      AMannPruefen: TPartnersucheMannPruefen;
      AVornamePruefen: TPartnersucheVornamePruefen);
    procedure SchliessePartnersucheAb(ANummer: Integer);
    procedure LoeschePersonMitBeziehungen(ANummer: Integer;
      const AGeschlecht: string);
    procedure AktualisierePersonenNachLoeschung;
    procedure BeginneBearbeitungsmodus;
    function SpeichereVorProgrammende: Boolean;
    procedure SchliesseTabellenBeiProgrammende;
    procedure SpeichereEheort(AFeld: TField; const AOrt: string;
      AUnveraendert: Boolean);
    function OrtsvorschlaegeFertig: Boolean;
    function ListenberichtDatenZurBindung: TDataSet;
    procedure OeffneListenberichtDaten;
    function PersonenDataSet: TDataSet;
    function Personen2DataSet: TDataSet;
    function Personen3DataSet: TDataSet;
    function Personen4DataSet: TDataSet;
    function Personen5DataSet: TDataSet;
    function Personen6DataSet: TDataSet;
    function Personen7DataSet: TDataSet;
    function EhenDataSet: TDataSet;
    function Ehen2DataSet: TDataSet;
    function Ehen3DataSet: TDataSet;
    function Ehen4DataSet: TDataSet;
    function AusgabeZeilenDataSet: TDataSet;
    function WeiterePersonenDataSet: TDataSet;
    function GedcomQuellenTitelDataSet: TDataSet;
    function GedcomQuellenDataSet: TDataSet;
    function AdoptionenDataSet: TDataSet;
    function OFBArbeitDataSet: TDataSet;
    function ImportQuelleDataSet: TDataSet;
    function PaareDataSet: TDataSet;
    function OrteDataSet: TDataSet;
    function FokoHofdatenDataSet: TDataSet;
    function FokoMitgliederDataSet: TDataSet;
    function VorfahrenDataSet: TDataSet;
    function FokoAbkuerzungenDataSet: TDataSet;
    function AdoptivelternDataSet: TDataSet;
    function NachnamenDataSet: TDataSet;
    function NummernReserveDataSet: TDataSet;
    function BerufeDataSet: TDataSet;
    function GedcomHeaderDataSet: TDataSet;
    function GedcomReposDataSet: TDataSet;
    function OrtAbkuerzungenDataSet: TDataSet;
    function HofnamenDataSet: TDataSet;
    function NummernZusaetzeDataSet: TDataSet;
    function AlphabetListeDataSet: TDataSet;
    class function SortierungIndex(ASortierung: TSortierung): string; static;
    class function SortierungAusIndex(const AIndex: string): TSortierung; static;
    procedure Sortiere(ADataSet: TDataSet; ASortierung: TSortierung);
    function AktuelleSortierung(ADataSet: TDataSet): TSortierung;
    function IstSortiert(ADataSet: TDataSet; ASortierung: TSortierung): Boolean;
    function Suche(ADataSet: TDataSet; const ASchluessel: array of const): Boolean;
    function SucheMitSortierung(ADataSet: TDataSet;
      ASortierung: TSortierung;
      const ASchluessel: array of const): Boolean;
    procedure LeereTabelle(ADataSet: TDataSet);
    procedure SetzeTabellenName(ADataSet: TDataSet; const AName: string);
    procedure AktualisiereIndexDefs(ADataSet: TDataSet);
    function GlobaleSuchergebnisseAnzahl: Integer;
    function GlobaleSuchergebnisseDaten: TDataSet;
    procedure OeffneGlobaleSuchergebnisse;
    class function FilterFeldInfo(AFeld: TFilterFeld): TFilterFeldInfo; static;
    class function GlobaleSucheSQL(AFilter: TFilterKnoten): string; static;
    function OeffneGlobaleSuche(AFilter: TFilterKnoten): TDataSet;
    procedure SchliesseGlobaleSuche;
    function ErzeugeQuellenliste: Boolean;
    function OrtslistenPersonenAnzahl: Integer;
    function FamilienblattPersonenAnzahl: Integer;
    procedure BereiteFamilienblattQuellenVor;
    procedure LeseOFBFilterPerson(out AName, AHof, AGeburt, ATaufe, ATod,
      ABestattung: AnsiString);
    function PositioniereOFBFilterEhen: Boolean;
    function LeseOFBFilterEhe(out AStandesamt, AKirche,
      AScheidung: AnsiString): Boolean;
    function NaechsteOFBFilterEhe: Boolean;
    procedure ErstelleOFBMaenner(APersonPruefen: TOFBPersonPruefung; AMitLedigen,
      ANachVornamen, ANachGeburt, ANachHeirat: Boolean;
      const ARegeln: TOFBArbeitsregeln);
    procedure ErstelleOFBFrauen(APersonPruefen: TOFBPersonPruefung; AMitLedigen,
      ANachVornamen, ANachGeburt, ANachHeirat: Boolean;
      const ARegeln: TOFBArbeitsregeln);
    procedure BereiteOFBArbeitsdatenVor(ANurHofnamen, AMitLedigen: Boolean);
    procedure ErgaenzeOFBOrtsverzeichnis(const AOrtsverweise,
      AUeberschrift: AnsiString; AFormatieren: TOFBOrtszeilenFormatierer);
    procedure BeginneOFBArbeitsEintrag(ANachVornamen, ANachGeburt,
      ANurVornamen: Boolean; APersonSortieren: TOFBPersonSortieren);
    procedure SetzeOFBEheSortierwert(AWeiblich: Boolean;
      AEheSortieren: TOFBEheSortieren);
    procedure SetzeOFBHeimatkennung(AImmerLeeren: Boolean;
      AHeimatLesen: TOFBHeimatLesen);
    function LeseOFBOrt(const AOrt: AnsiString; out AAbkuerzung: AnsiString;
      out ADatensatz: Integer): Boolean;
    function LeseOFBVerweis(ANummer: Integer; var AAlterIndex: AnsiString;
      out AVerweis: Integer): Boolean;
    procedure BereiteOFBLebensPersonenVor;
    procedure LeseOFBLebensPerson(ANummer: Integer;
      out APerson: TOFBLebensPerson);
    function LeseAdressenExportPerson(out APerson: TAdressenExportPerson): Boolean;
    procedure SetzeAdressenExportJahresfilter(AJahr: Integer);
    procedure OeffneAdressenExportPersonen;
    procedure BeginneGedcomExport;
    procedure BeendeGedcomExport;
    function GedcomExportPersonenDataSet: TDataSet;
    function GedcomExportPaareDataSet: TDataSet;
    function GedcomExportOrteDataSet: TDataSet;
    function GedcomExportQuellenTitelDataSet: TDataSet;
    function GedcomExportQuellenDataSet: TDataSet;
    function GedcomExportVorfahrenDataSet: TDataSet;
    procedure BereiteGedcomElternBeziehungenVor(
      AFortschritt: TGedcomVorbereitungFortschritt);
    procedure SetzeGedcomExportJahresfilter(AJahr: Integer);
    function LeseGedcomVorfahrenAuswahl: AnsiString;
    procedure ErstelleGedcomPaare(var AAdoptionsVerweise: AnsiString;
      AFortschritt: TGedcomPaarFortschritt);
    function LeseGedcomExportPerson: TGedcomExportPerson;
    function LeseGedcomExportQuelle: TGedcomExportQuelle;
    function LeseGedcomExportOrt: TGedcomExportOrt;
    function LeseGedcomVorfahrenLaufnummer: Integer;
    function LeseGedcomExportPaar: TGedcomExportPaar;
    function LeseGedcomEheQuellen: TGedcomFamilienQuellen;
    function LeseGedcomExportEhe: TGedcomExportEhe;
    procedure PositioniereGedcomVorfahrenEhe(const AEintrag: AnsiString;
      var AAnzahl: Integer);
    procedure DurchlaufeGedcomFamilienverweise(
      AEmpfaenger: TGedcomFamilienverweisEmpfaenger);
    function LeseGedcomPersonEreignis(
      AArt: TGedcomPersonEreignisArt): TGedcomPersonEreignis;
    function SucheGedcomEreignisOrt(const AOrt: AnsiString): Boolean;
    function LeseGedcomEreignisOrt: TGedcomEreignisOrt;
    function GedcomEreignisOrtSatznummer: Integer;
    procedure PositioniereGedcomEreignisOrt(ANummer: Integer);
    function SucheGedcomQuellentitel(const ATitel: AnsiString;
      out ASatznummer: Integer): Boolean;
    function HatGedcomPersonKommentar: Boolean;
    procedure LeseGedcomPersonKommentar(AZeilen: TStrings);
    procedure ErstelleGedcomVorfahrenFamilien(const AAuswahl: AnsiString;
      APaare, AKinder: TStrings; APersonGewaehlt: TGedcomPersonAuswahl;
      APaarNeu: TGedcomPaarAufnahme);
    procedure PositioniereAdressenExport;
    procedure DurchlaufeAdressenExport(AEmpfaenger: TAdressenExportEmpfaenger;
      AFortschritt: TAdressenExportFortschritt);
    procedure BeginneRegisteraufbau;
    procedure HaengeRegisterZusatzAn(const ATrenner, AZusatz: AnsiString);
    procedure FuegeRegistereintragHinzu(const AName, AZusatz: AnsiString);
    procedure BeendeRegisteraufbau;
    procedure LeseRegisterVorschauZeilen(AZeilen: TStrings);
    procedure OeffneAltImportQuellen;
    procedure ErmittleAltImportOffset(var AOffset: Integer);
    procedure PositioniereNachAltImport(var AHoechsteNummer: Integer);
    class function DataSetFindKey(ADataSet: TDataSet;
      const AValues: array of const): Boolean; static;
    class procedure ErstelleAhnenDOSHilfstabelleTabelle(ATabelle: TDataSet;
      const APfad: string); static;
    class function OeffneOSBImportQuelleTabelle(ATabelle: TDataSet;
      const ADatei: string): Integer; static;
    class procedure OeffneAhnenDOSImportQuelleTabelle(ATabelle: TDataSet;
      const ADatei: string); static;
    function ErstelleAhnenDOSHilfstabelle(const APfad: string): TDataSet;
    function OeffneOSBImportQuelle(const ADatei: string): Integer;
    procedure OeffneAhnenDOSImportQuelle(const ADatei: string);
    procedure SchliesseAhnenDOSHilfstabelle;
    function SpitzbasisPersonenAnzahl: Integer;
    function SpitzbasisProbandHatEltern: Boolean;
    function GeschachtelteNachfahrenPersonenAnzahl: Integer;
    function GeschachtelteNachfahrenStartNummer: Integer;
    function GeschachtelteNachfahrenStartGeschlecht: string;
    procedure BereiteGeschachtelteNachfahrenJahresfilterVor(AJahr: Integer);
    procedure BereiteSpitzbasisScanVor(AProbandenAhnen: Boolean;
      AJahresfilter: Integer; out AGesamt: Integer);
    procedure ScanneSpitzbasis(AArt: TSpitzbasisArt;
      AGesamt: Integer; const AFortschritt: ISpitzbasisFortschritt;
      const AFormatierung: TSpitzbasisFormatierung;
      const ARegeln: TSpitzbasisAuswahlRegeln);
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
      AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
      AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
      const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
      out ARasterZeilen: TPersonenlistenRaster);
    procedure SchliessePersonenlistenScan(APersonenNummer: Integer);
    function BerichtZeilenAnzahl: Integer;
    procedure OeffneBerichtsdaten;
    procedure SpeicherePersonenalter(ABerechnen: TPersonenalterBerechnen);
    procedure AktualisierePersonenLebensstatus;
    procedure SpeichereEheVerbindungsart(AFeld: TField; const AWert: string);
    procedure UebernehmePersonenID(const AID: string);
    procedure RegistriereBeruf(const ABeruf: string);
    procedure RegistriereHofname(const AHofname: string);
    procedure AktualisiereEintragPersonennummer(AHatVornamen: Boolean;
      ARegel: TPersonennummerVergaberegel);
    procedure AktualisiereDetailsPersonennummer(AHatVornamen: Boolean;
      ARegel: TPersonennummerVergaberegel);
    procedure LesePersonenDatum(ADatum: TAHNPersonenDatum;
      out ATeile: TAHNDatumsTeile);
    procedure LeseEheDatum(ADatum: TAHNEheDatum;
      out ATeile: TAHNDatumsTeile);
    function MerkePersonenAnzeige(out AHoesteNummer: Integer): Integer;
    procedure LesePersonenAnzeigeKopf(out AKopf: TPersonenAnzeigeKopf);
    procedure LesePersonenEltern(out AEltern: TPersonenElternDaten);
    procedure LesePersonenVerbindungen(out AVerbindungen: TPersonenVerbindungen);
    procedure LeseWeitereKinder(out AKinder: TPersonenKinder; out APerson: Integer);
    procedure LeseAdoptivkinder(out AKinder: TPersonenKinder);
    procedure LeseBiologischeKinder(AJahresfilter: Integer;
      out AKinder: TPersonenKinder; out APartner: TPersonenPartnerNummern;
      out AGeschlecht: string; out AAnzahl: Integer;
      out AFilterAngewendet: Boolean);
    procedure SpeichereKinderreihenfolge(
      ASprungdaten: TPersonenSprungdaten; AZeilen: Integer);
    procedure SpeichereVerbindungsreihenfolge(
      ASprungdaten: TPersonenSprungdaten; AZeilen: Integer);
    function SpeicherePersonensatz(out AIndexfehler: Integer): Boolean;
    procedure SchreibePersonenEntwurf(ANummer: Integer;
      const AWerte: TPersonenEntwurfDaten);
    procedure SchreibePersonenBeziehungsplan(ANeueNummer: Integer;
      const APlan: TPersonenAenderungen);
    function ErmittleFreiePersonennummer(ANaechste, AHoechste: Integer): Integer;
    procedure EntferneReserviertePersonennummer(ANummer: Integer);
    function BestaetigePersonenEntwurf(AktuellePersonNummer: Integer;
      const AWerte: TPersonenEntwurfDaten; AErzeugePlan: TPersonenPlanErzeugen;
      AWiederhergestellt: TPersonenWiederhergestellt): Integer;
    procedure BereiteListenaktualisierungVor;
    procedure LeereListenEingabefeld(AFeld: TListenEingabefeld);
    procedure KorrigiereTauforte(AStart: TNotifyEvent;
      ARegel: TTaufortKorrektur);
    function LeseExcelPersonenfeld(AFeld: TExcelPersonenfeld): string;
    function LeseExcelEhefeld(AFeld: TExcelEhefeld): string;
    function ExcelPartnerVorhanden: Boolean;
    function ExcelPersonAmEnde: Boolean;
    function ExcelPersonHatNummer: Boolean;
    procedure NaechsteExcelPerson;
    function ErsteExcelEhe: Boolean;
    function ExcelEheHatNummer: Boolean;
    function NaechsteExcelEhe: Boolean;
    function ExcelDatenzugriff: TExcelDatenzugriff;
    procedure BereiteExcelTabellenVor;
    function ErsetzeNamenskommas(AUmwandeln: TPersonennameUmwandeln): Integer;
    procedure StellePersonNachExcelWieder(ANummer: Integer);
    function BereitePersonenQuellenEingabeVor(ADaten: TDataSet;
      AFeld: TQuellenEingabefeld; const AWert: string;
      ASpeichern: Boolean): Boolean;
    function BereiteEheQuellenEingabeVor(ADaten: TDataSet;
      AFeld: TQuellenEingabefeld; const AWert: string): Boolean;
    procedure RegistriereQuellenEingabe(const AWert: string);
    procedure BeginneEhequelle(ADaten: TDataSet);
    procedure SpeichereEhequelle(ADaten: TDataSet; AFeld: TQuellenEingabefeld;
      const AWert: string);
    procedure AktualisiereListenTabellen(ANamen, AQuellentitel: TListenwertEmpfaenger;
      AFortschritt: TListenFortschritt = nil);
    function BereiteIDAktualisierungVor: Integer;
    function LeseIDNummernfeld(AFeld: TIDNummernFeld): string;
    procedure AktualisiereIDs(Aktion: TIDNummernAktion;
      AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
    procedure StellePersonNachIDAktualisierungWieder(ANummer: Integer);
    procedure LadeAdoptiveltern(APerson: Integer;
      AZeitfilter, AAuswahlBehalten: Boolean;
      ABerechnen: TAdoptionKandidatenBerechnen;
      AFormatieren: TAdoptionKandidatFormatieren);
    procedure BereitePersonentabelleVor;
    procedure OeffnePersonentabelle;
    procedure InitialisierePersonentabelle(var ANaechsteNummer: Integer);
    procedure OeffneWeitereStarttabellen;
    procedure OeffneStartNamensliste;
    procedure LeseStartNamensliste(AName: TListenwertEmpfaenger);
    procedure Namensvorschlaege(const AFilter: string; AErgebnis: TStrings;
      AGrenze: Integer = 20);
    procedure QuellenVorschlaege(const AFilter: string; AErgebnis: TStrings;
      AGrenze: Integer = 20);
    procedure LeseNachnamenliste(AWerte: TStrings);
    procedure ErgaenzeLeerenNachnamen;
    procedure LeseBerufsliste(AWerte: TStrings);
    procedure LeseHofnamenliste(AWerte: TStrings);
    procedure LeseOrtsliste(AWerte: TStrings);
    procedure LeseQuellenliste(AWerte: TStrings);
    procedure LeseOFBAuswahllisten(ANamen, AOrte, AHofnamen: TStrings);
    procedure PositioniereListenort(const AOrt: string);
    function ZaehleFokoOhnePLZ: Integer;
    procedure SortiereFokoListe(ASortierung: TFokoSortierung);
    procedure LoescheFokoZeile;
    procedure ScanneFokoExport(AEmpfaenger: TFokoExportempfaenger);
    function OeffneQuellenbearbeitung(const ATitel: string): Boolean;
    procedure VerwerfeQuellenbearbeitung;
    function LeseQuellenbearbeitungTitel: string;
    function LeseQuellenbearbeitungStandort: string;
    procedure SpeichereQuellenbearbeitung;
    procedure BenenneQuelleUm(const AAlt, ANeu: string);
    procedure BerufUmbenennen(const AAlt, ANeu: string);
    procedure HofnameUmbenennen(const AAlt, ANeu: string);
    procedure NachnameUmbenennen(const AAlt, ANeu: string);
    procedure ScannePersonensuchfeld(AFeld: TPersonenSuchfeld;
      AFilter: TPersonenfeldPruefen;
      AEmpfaenger: TPersonenSuchtrefferEmpfaenger);
    procedure OeffneStartOrteUndQuellen;
    procedure LeseStartQuellenliste(AQuelle: TListenwertEmpfaenger);
    procedure OeffneStartHofnamen;
    function BereiteNichtverknuepfteBeziehungenVor: Integer;
    procedure PositionierePersonenFuerBeziehungssuche;
    procedure SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
      APerson: TBeziehungsPersonEmpfaenger);
    procedure StellePersonNachBeziehungssucheWieder(ANummer: Integer);
    procedure LeseGeschwister(APerson, AVater, AMutter: Integer;
      AEmpfaenger: TGeschwisterRohzeileEmpfaenger);
    procedure StellePersonNachGeschwistersucheWieder(ANummer: Integer);
    function LesePlausibilitaetsGrunddaten: TPlausibilitaetsGrunddaten;
    function LesePlausibilitaetsLebensdaten: TPlausibilitaetsLebensdaten;
    function LesePlausibilitaetsElternteil(AVater: Boolean):
      TPlausibilitaetsElternteil;
    function LesePlausibilitaetsEhe: TPlausibilitaetsEhe;
    procedure PruefePlausibilitaetsPartner(ANummer: Integer;
      var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln);
    procedure PruefeElternLebenszeit(ANummer: Integer; AVater: Boolean;
      var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln);
    procedure BereitePlausibilitaetslaufVor;
    procedure PruefeAllePersonen(AGesamt: Integer; var AAnzahl: Integer;
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln);
    procedure LeseElterngeschwister(AVater, AMutter: Integer;
      AEmpfaenger: TElterngeschwisterEmpfaenger);
    function LeseVerwandtenPerson: TVerwandtenPerson;
    procedure PositioniereVerwandtenPerson(ANummer: Integer);
    procedure LeseTantenUndOnkel(const AMaenner, AFrauen: string;
      AMaennlicheListe: Boolean; AEmpfaenger: TVerwandtenEmpfaenger);
    procedure LeseVerwandteAusKette(const AKette: string; AStartnummer: Integer;
      AFilter: TVerwandtenFilter; AEmpfaenger: TVerwandtenEmpfaenger);
    procedure LeseCousinen(const AVaterKette, AMutterKette, AGeschlecht: string;
      AEmpfaenger: TVerwandtschaftsKetteEmpfaenger);
    procedure LeseNichtenNeffen(const AVerwandte: string; AStartnummer: Integer;
      ANurMaennlich: Boolean; AEmpfaenger: TVerwandtschaftsKetteEmpfaenger);
    procedure LeseVerwandteFuerNichtenNeffen(AStartnummer, AVater, AMutter: Integer;
      AMaennlicheListe: Boolean; AEmpfaenger: TVerwandtschaftsKetteEmpfaenger);
    procedure OrdneEhenUndKinder(AFortschritt: TListenFortschritt;
      const ARegeln: TFamiliennummerierungsRegeln);
    procedure VergibFehlendePersonennummer(var AHoechsteNummer: Integer);
    procedure SpeicherePersonenort(AFeld: TField; const AOrt: string;
      AUnveraendert: Boolean; var AHoechsteNummer: Integer);
    function BereitePersonennameVor(const AName: string): Boolean;
    procedure RegistrierePersonenname(const AName: string);
    function PersonennameVollstaendig: Boolean;
    function AktuellerPersonenname: string;
    procedure BeginnePersonennameSpeichern(var AHoechsteNummer: Integer);
    procedure SpeicherePersonenname(ANameGewaehlt: Boolean; const AName: string);
    procedure SchliessePersonennameAb(const AName: string);
    function ErzeugeVorfahrenlauf(AStartnummer, ABasis: Integer;
      out AGenerationen, APersonen: Integer;
      const ARegeln: TVorfahrenlaufRegeln): Boolean;
    function ErzeugeSpitzVorfahren(ANummer: Integer; const AText, AKekStart: string;
      const ARegeln: TSpitzVorfahrenlaufRegeln;
      AMitQuellen, AMitTrauzeugen: Boolean;
      AEheFormatieren: TSpitzVorfahrenEheFormatieren;
      AStart: TNotifyEvent; AFortschritt: TListenFortschritt): Boolean;
    function BereiteVorfahrenzeileVor(AMitAhnenschwund: Boolean;
      AIstDuplikat: TVorfahrenDuplikatPruefung): Integer;
    procedure SchreibeVorfahrenAlphabetzeile(AFormat: TVorfahrenAlphabetFormat;
      var ANummerText, ADatumText: string);
    function BereiteChronologischeVorfahrenzeileVor(ABasis, AGrenze: Integer;
      var AGeneration: Integer; var AText: string; out ANummer: Integer;
      ARegel: TVorfahrenGenerationsRegel): Boolean;
    procedure HaengeAlphabetischeVorfahrenlisteAn(const AUeberschrift: string);
    function LeseVorfahrenVorschau(AZeilen: TStrings;
      AFormat: TVorfahrenVorschauFormat): Boolean;
    procedure BereiteVorfahrenvorschauVor;
    procedure OrdneVorfahrenausgabe(AAlphabetisch: Boolean;
      AFormat: TVorfahrenGruppenFormat; ARegel: TVorfahrenGruppenRegel);
    function BereiteVorfahreneheVor(ANummer: Integer; AMitQuellen: Boolean;
      out ADaten: TVorfahrenEheDaten; out AText: string;
      AQuelleErmitteln: TVorfahrenEheQuelleErmitteln): Boolean;
    procedure SchreibeVorfahrenehe(const AText, ANummerText: string;
      ASortierteKekZeilen: TStrings);
    function BeginneVorfahrenperson: TVorfahrenPersonenKopf;
    procedure SchreibeVorfahrenpersonenkopf(const ADaten: TVorfahrenPersonenKopf;
      const AAnzeige: TVorfahrenPersonenAnzeige; ASortierteNamen: TStrings);
    procedure SchreibeVorfahrenDoppelzeile(const AText: string);
    procedure DurchlaufeVorfahrenausgabe(AVerarbeiten: TVorfahrenZeileVerarbeiten);
    function LeseVorfahrenKopfquelle(var ALetzteQuelle: string;
      out ATitel: string): Boolean;
    procedure SetzeVorfahrenPersonentext(const AText: string);
    function LeseVorfahrenLebensdaten: TVorfahrenLebensdaten;
    procedure SchliesseVorfahrenpersonAb(const AText: string);
    procedure BereiteVorfahrenausgabeVor;
    procedure BereiteAdoptionenVor;
    procedure SetzeAdoptionsfeld(AFeld: TAdoptionsFeld; ANummer: Integer);
    procedure SpeichereAdoptiveltern(const AArt: string; AVater, ANummer: Integer;
      ARegel: TAdoptionsSchreibregel);
    procedure VerwirfAdoptionsaenderung;
    function LoescheAdoption(ANummer: Integer): Boolean;
    function LesePersonenbezug: TPersonenBezug;
    function LeseVorfahrentitelDaten: TVorfahrentitelDaten;
    procedure SchreibeSicherungsNachtabellen(var ADatei: TextFile;
      var ALaufnummer: Integer; AFortschritt: TListenFortschritt); overload;
    procedure SchreibeSicherungsNachtabellen(ASchreiber: TSicherungsSchreiber;
      var ALaufnummer: Integer; AFortschritt: TListenFortschritt); overload;
    procedure SchreibeSicherungsPersonen(var ADatei: TextFile;
      var ALaufnummer: Integer; AFortschritt: TListenFortschritt;
      AVorbereiten: TSicherungsKommentarVorbereiten;
      AKommentar: TSicherungsKommentarZeilen); overload;
    procedure SchreibeSicherungsPersonen(ASchreiber: TSicherungsSchreiber;
      var ALaufnummer: Integer; AFortschritt: TListenFortschritt;
      AVorbereiten: TSicherungsKommentarVorbereiten;
      AKommentar: TSicherungsKommentarZeilen); overload;
    procedure LeseSicherungsDatei(var ADatei: TextFile;
      AFortschritt: TListenFortschritt);
    procedure WiederherstellenAusSicherung(const ADateiname: string;
      AFortschritt: TListenFortschritt;
      AStatus: TSicherungsStatus = nil);
    function BereiteNamenstageVor: Integer;
    function LeseNamenstag(ANummer: Integer): TNamenstag;
    procedure TrenneFamilienbeziehung(ABezug, AZiel: Integer;
      AArt: TFamilienMenueArt);
    procedure VerknuepfeFamilienperson(AVerknuepfung: TFamilienVerknuepfung;
      ABezug, ANummer: Integer;
      const ARegeln: TFamilienVerknuepfungRegeln);
    procedure SetzeTabellenDatenbank(const AName: AnsiString);
    constructor Create(AOwner: TComponent); override;
    class procedure SetzeBdeSitzungsverzeichnis(const AVerzeichnis: string); static;
    class procedure InitialisiereBdeAlias(const AVerzeichnis: string); static;
    class procedure InitialisiereTabellenpasswort; static;
    procedure EntferneAllePasswoerter;
    procedure PruefeGedcomImportVorbedingungen;
    function PruefeGedcomBdeZeichenkodierung(AModell: TGedcomModell): Boolean;
    procedure GedcomImportTabellenOeffnen;
    procedure GedcomImportTransaktionBeginnen;
    procedure GedcomImportCommit;
    function GedcomImportRollback: Boolean;
    function GedcomImportAenderungenVerwerfen: string;
    procedure GedcomImportTransaktionSchliessen;
    procedure GedcomImportZustandWiederherstellen(ARollback: Boolean);
    procedure GedcomImportKopienFreigeben;
    function GedcomImportQuellTabelle: TDataSet;
    function GedcomImportOrtTabelle: TDataSet;
    function PersonPositionieren(ANummer: Integer): Boolean;
    procedure PersonenIndexZuruecksetzen;
    procedure BeginnePersonenLadevorgang;
    procedure BeendePersonenLadevorgang;
    function PersonenLadevorgangAktiv: Boolean;
    procedure BeginneSicherungsWiederherstellung;
    procedure BeendeSicherungsWiederherstellung;
    function SchliesseTabellenLeerlauf: Boolean;
    function OeffneTabellenLeerlauf: Boolean;
    function TabellenLeerlaufGeschlossen: Boolean;
    function LeerlaufFehler: string;
  end;

procedure AHNRestoreTrace(const AText: string);

var
  DataModule2: TDataModule2;

implementation

uses AHNHelpers, AHNPersonenNummern, AHNVirtuelleFelder,
  AHNAdoptionDatenzugriff, StrUtils,
  AHNFamilienname, AHNPersonenBezeichnung,
  AHNDatenSchema,
  AHNDatenmodulUIStrings, AHNDatenmodulTechnischeStrings,
  AHNZeichenHelfer, AHNSicherungFormat, AHNNamenstageDaten, AHNProfil,
  AHNTabellenLeerlauf, Forms, Variants, AHNImportExportFormatStrings,
  AHNImportExportUIStrings, bde, Contnrs;

{$R ..\Forms\Datenmodul.DFM}

const
  BdeTabellenpasswort = 'hheerrii';

var
  GTraceLock: TRTLCriticalSection;
  GTracePfad: string = '';

function RestoreTracePfad: string;
begin
  if GTracePfad = '' then
    GTracePfad := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
      'AHNWIN_restore.log';
  Result := GTracePfad;
end;

function DateiVersion(const APfad: string): string;
var
  Dummy, Len: DWORD;
  Buf: Pointer;
  Info: PVSFixedFileInfo;
  InfoLen: UINT;
begin
  Result := '';
  Len := GetFileVersionInfoSize(PChar(APfad), Dummy);
  if Len = 0 then Exit;
  GetMem(Buf, Len);
  try
    if GetFileVersionInfo(PChar(APfad), 0, Len, Buf) and
       VerQueryValue(Buf, '\', Pointer(Info), InfoLen) and (Info <> nil) then
      Result := Format('%d.%d.%d.%d', [HiWord(Info.dwFileVersionMS),
        LoWord(Info.dwFileVersionMS), HiWord(Info.dwFileVersionLS),
        LoWord(Info.dwFileVersionLS)]);
  finally
    FreeMem(Buf);
  end;
end;

procedure RestoreTraceSchreibe(const AText: string; ANeu: Boolean);
var
  Stream: TFileStream;
  S: AnsiString;
  Pfad: string;
begin
  try
    EnterCriticalSection(GTraceLock);
    try
      Pfad := RestoreTracePfad;
      S := AnsiString(AText + #13#10);
      if ANeu then
        Stream := TFileStream.Create(Pfad, fmCreate)
      else if FileExists(Pfad) then
        Stream := TFileStream.Create(Pfad, fmOpenReadWrite or fmShareDenyNone)
      else
        Stream := TFileStream.Create(Pfad, fmCreate);
      try
        if not ANeu then Stream.Seek(0, soEnd);
        if Length(S) > 0 then
          Stream.WriteBuffer(S[1], Length(S));
      finally
        Stream.Free;
      end;
    finally
      LeaveCriticalSection(GTraceLock);
    end;
  except
  end;
end;

procedure RestoreTrace(const AText: string);
begin
  RestoreTraceSchreibe(FormatDateTime('hh:nn:ss.zzz', Now) + ' [' +
    IntToStr(GetCurrentThreadId) + '] ' + AText, False);
end;

procedure AHNRestoreTrace(const AText: string);
begin
  RestoreTrace(AText);
end;

procedure RestoreTraceStart(const ADatei: string);
var
  ExePfad, DatenPfad, Text, VersionText: string;
  OS: TOSVersionInfo;
  F: TFileStream;
  Groesse: Int64;
begin
  ExePfad := ParamStr(0);
  VersionText := DateiVersion(ExePfad);
  if VersionText = '' then
    VersionText := '(keine Versionsressource)';
  Text := '=== AHNENWIN Restore-Trace ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' ===' + #13#10;
  Text := Text + 'Programm: ' + ExePfad + #13#10;
  Text := Text + 'Version: ' + VersionText + #13#10;
  try
    F := TFileStream.Create(ExePfad, fmOpenRead or fmShareDenyNone);
    try
      Groesse := F.Size;
    finally
      F.Free;
    end;
    Text := Text + 'Programmdatei: ' + IntToStr(Groesse) + ' Bytes, geaendert ' +
      DateTimeToStr(FileDateToDateTime(FileAge(ExePfad))) + #13#10;
  except
  end;
  Text := Text + 'Restore-Datei: ' + ADatei + #13#10;
  try
    F := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
    try
      Groesse := F.Size;
    finally
      F.Free;
    end;
    Text := Text + 'Restore-Dateigroesse: ' + IntToStr(Groesse) + ' Bytes' + #13#10;
  except
  end;
  DatenPfad := Session.NetFileDir;
  if DatenPfad = '' then DatenPfad := '(NetFileDir leer)';
  Text := Text + 'BDE-NetFileDir: ' + DatenPfad + #13#10;
  Text := Text + 'Arbeitsverzeichnis: ' + GetCurrentDir + #13#10;
  Text := Text + 'TEMP: ' + GetEnvironmentVariable('TEMP') + #13#10;
  Text := Text + 'Benutzer: ' + GetEnvironmentVariable('USERNAME') +
    ' Rechner: ' + GetEnvironmentVariable('COMPUTERNAME') + #13#10;
  OS.dwOSVersionInfoSize := SizeOf(OS);
  if GetVersionEx(OS) then
    Text := Text + Format('Windows: %d.%d.%d Build %d' + #13#10,
      [OS.dwMajorVersion, OS.dwMinorVersion, OS.dwBuildNumber, OS.dwPlatformId]);
  RestoreTraceSchreibe(Text, True);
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

function Schluesselfelder(ADataSet: TDataSet): string;
var
  T: TTable;
  I: Integer;
  Def: TIndexDef;
begin
  Result := '';
  if not (ADataSet is TTable) then Exit;
  T := TTable(ADataSet);
  if T.IndexDefs = nil then Exit;
  T.IndexDefs.Update;
  for I := 0 to T.IndexDefs.Count - 1 do
  begin
    Def := T.IndexDefs[I];
    if (ixPrimary in Def.Options) and (Def.Fields <> '') then
    begin
      Result := Def.Fields;
      Exit;
    end;
  end;
end;

procedure TLeerlaufDataSet.Merken;
var
  I, Anzahl: Integer;
  Feld: TField;
  Felder: TStringList;
  Schluessel, Rest, Name: string;
  P: Integer;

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

begin
  FFilter := FDataSet.Filter;
  FFiltered := FDataSet.Filtered;
  FFilterOptions := FDataSet.FilterOptions;
  FWarEdit := FDataSet.State = dsEdit;
  FWarLeer := FDataSet.IsEmpty;
  if FDataSet is TTable then
  begin
    FIndexName := TTable(FDataSet).IndexName;
    FIndexFieldNames := TTable(FDataSet).IndexFieldNames;
  end;
  FKeyGueltig := False;
  FKeyFields := '';
  if FWarLeer then Exit;

  { Zuerst den Primaerschluessel verwenden: das Wiedereroeffnen findet den
    Datensatz dann ueber einen Index statt ueber einen Tabellendurchlauf. }
  Schluessel := Schluesselfelder(FDataSet);
  Felder := TStringList.Create;
  try
    if Schluessel <> '' then
    begin
      Rest := Schluessel;
      while Rest <> '' do
      begin
        P := Pos(';', Rest);
        if P = 0 then
        begin
          Name := Rest;
          Rest := '';
        end
        else
        begin
          Name := Copy(Rest, 1, P - 1);
          Rest := Copy(Rest, P + 1, MaxInt);
        end;
        Feld := FDataSet.FindField(Trim(Name));
        if FeldAlsSchluesselGeeignet(Feld) then
          Felder.AddObject(Feld.FieldName, Feld)
        else
        begin
          Felder.Clear;
          Break;
        end;
      end;
    end;
    if Felder.Count > 0 then
    begin
      UebernehmeFelder;
      Exit;
    end;

    { Tabellen ohne Primaerschluessel oder Abfragen: alle einfachen Felder
      als exakten Schluessel merken. }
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
    if FDataSet is TTable then
    begin
      if FIndexName <> '' then
        TTable(FDataSet).IndexName := FIndexName
      else
      begin
        TTable(FDataSet).IndexName := '';
        if FIndexFieldNames <> '' then
          TTable(FDataSet).IndexFieldNames := FIndexFieldNames;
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

procedure TDataModule2.SpeichereEheVerbindungsart(AFeld: TField;
  const AWert: string);
begin
  if (AFeld = nil) or (AFeld.DataSet = nil) then Exit;
  AFeld.DataSet.Edit;
  AFeld.AsString := AWert;
  SpeichereEheFallsNoetig(AFeld.DataSet);
end;

constructor TDataModule2.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  LadeNamenstage(cdsNamenstage);
end;

destructor TDataModule2.Destroy;
var
  I: Integer;
begin
  StoppeOrtsvorschlaege;
  if FLeerlaufZustaende <> nil then
  begin
    for I := 0 to FLeerlaufZustaende.Count - 1 do
      TObject(FLeerlaufZustaende[I]).Free;
    FreeAndNil(FLeerlaufZustaende);
  end;
  inherited Destroy;
end;

procedure TDataModule2.UebernehmePersonenID(const AID: string);
begin
  tblPersonen.Edit;
  tblPersonenIndm.AsString := AID;
end;

procedure TDataModule2.AktualisierePersonenLebensstatus;
begin
  tblPersonen.Refresh;
end;

procedure TDataModule2.SpeicherePersonenalter(ABerechnen: TPersonenalterBerechnen);
var
  Daten: TPersonenAltersdaten;
begin
  tblPersonen.CheckBrowseMode;
  BeginnePersonenLadevorgang;
  try
    tblPersonen.Edit;
    Daten.Geburt.Tag := tblPersonenGebtag.AsString;
    Daten.Geburt.Monat := tblPersonenGebmonat.AsString;
    Daten.Geburt.Jahr := tblPersonenGebjahr.AsString;
    Daten.Tod.Jahr := tblPersonenStjahr.AsString;
    Daten.Tod.Monat := tblPersonenStmonat.AsString;
    Daten.Tod.Tag := tblPersonenSttag.AsString;
    Daten.Taufe.Jahr := tblPersonenTaufjahr.AsString;
    Daten.Taufe.Monat := tblPersonenTaufmonat.AsString;
    Daten.Taufe.Tag := tblPersonenTauftag.AsString;
    tblPersonenAlter.AsString := ABerechnen(Daten);
    tblPersonen.Post;
  finally
    BeendePersonenLadevorgang;
  end;
end;

procedure TDataModule2.AktualisiereDetailsPersonennummer(
  AHatVornamen: Boolean; ARegel: TPersonennummerVergaberegel);
var
  HatReserve: Boolean;
  ReserveNummer: Integer;
begin
  if tblPersonenNummer.AsInteger - 1 < 0 then
    if AHatVornamen then
    begin
      tblNummernReserve.First;
      HatReserve := tblNummernReserve.RecordCount > 0;
      ReserveNummer := 0;
      if HatReserve then ReserveNummer := tblNummernReserveNum.AsInteger;
      case ARegel(HatReserve, ReserveNummer) of
        pnvReserve:
        begin
          tblPersonen.Edit;
          tblPersonenNummer.AsInteger := tblNummernReserveNum.AsInteger;
          tblNummernReserve.Delete;
          if tblPersonenNummer.AsInteger > gIntWert120 then
            gIntWert120 := tblPersonenNummer.AsInteger;
        end;
        pnvNeu:
        begin
          tblPersonen.Edit;
          tblPersonenNummer.AsInteger := gIntWert120 + 1;
          Inc(gIntWert120);
        end;
      end;
    end;
  tblPersonen.FindKey([tblPersonenNummer.AsInteger]);
end;

procedure TDataModule2.AktualisiereEintragPersonennummer(
  AHatVornamen: Boolean; ARegel: TPersonennummerVergaberegel);
var
  HatReserve: Boolean;
  ReserveNummer: Integer;
begin
  if tblPersonenNummer.AsInteger - 1 < 0 then
    if AHatVornamen then
    begin
      tblNummernReserve.First;
      HatReserve := tblNummernReserve.RecordCount > 0;
      ReserveNummer := 0;
      if HatReserve then ReserveNummer := tblNummernReserveNum.AsInteger;
      case ARegel(HatReserve, ReserveNummer) of
        pnvReserve:
        begin
          tblPersonen.Edit;
          tblPersonenNummer.AsInteger := tblNummernReserveNum.AsInteger;
          tblNummernReserve.Delete;
          if tblPersonenNummer.AsInteger > gIntWert120 then
            gIntWert120 := tblPersonenNummer.AsInteger;
        end;
        pnvNeu:
        begin
          tblPersonen.Edit;
          tblPersonenNummer.AsInteger := gIntWert120 + 1;
          Inc(gIntWert120);
        end;
      end;
    end;
  if tblNummernReserve.FindKey([tblPersonenNummer.AsInteger]) then
    tblNummernReserve.Delete;
end;

procedure TDataModule2.LesePersonenDatum(ADatum: TAHNPersonenDatum;
  out ATeile: TAHNDatumsTeile);
begin
  case ADatum of
    apdGeburt:
      begin
        ATeile.Tag := tblPersonenGebtag.AsString;
        ATeile.Monat := tblPersonenGebmonat.AsString;
        ATeile.Jahr := tblPersonenGebjahr.AsString;
      end;
    apdTaufe:
      begin
        ATeile.Tag := tblPersonenTauftag.AsString;
        ATeile.Monat := tblPersonenTaufmonat.AsString;
        ATeile.Jahr := tblPersonenTaufjahr.AsString;
      end;
    apdTod:
      begin
        ATeile.Tag := tblPersonenSttag.AsString;
        ATeile.Monat := tblPersonenStmonat.AsString;
        ATeile.Jahr := tblPersonenStjahr.AsString;
      end;
    apdBeerdigung:
      begin
        ATeile.Tag := tblPersonenBegtag.AsString;
        ATeile.Monat := tblPersonenBegmonat.AsString;
        ATeile.Jahr := tblPersonenBegjahr.AsString;
      end;
  end;
end;

procedure TDataModule2.RegistriereBeruf(const ABeruf: string);
begin
  tblBerufe.IndexName := DSIndexBeruf;
  if Trim(ABeruf) = '' then
    Exit;
  if not tblBerufe.FindKey([ABeruf]) then
  begin
    tblBerufe.Append;
    tblBerufeOcc.AsString := ABeruf;
    tblBerufe.Post;
  end;
end;

procedure TDataModule2.RegistriereHofname(const AHofname: string);
begin
  if Trim(AHofname) = '' then
    Exit;
  if not tblHofnamen.FindKey([AHofname]) then
  begin
    tblHofnamen.Append;
    tblHofnamenHofname.AsString := AHofname;
    tblHofnamen.Post;
  end;
end;

procedure TDataModule2.LeseEheDatum(ADatum: TAHNEheDatum;
  out ATeile: TAHNDatumsTeile);
begin
  case ADatum of
    aedKirchlich:
      begin
        ATeile.Tag := tblEhenHtag.AsString;
        ATeile.Monat := tblEhenHmonat.AsString;
        ATeile.Jahr := tblEhenHjahr.AsString;
      end;
    aedStandesamt:
      begin
        ATeile.Tag := tblEhenSatag.AsString;
        ATeile.Monat := tblEhenSamonat.AsString;
        ATeile.Jahr := tblEhenSajahr.AsString;
      end;
    aedTrennung:
      begin
        ATeile.Tag := tblEhenSchtag.AsString;
        ATeile.Monat := tblEhenSchmonat.AsString;
        ATeile.Jahr := tblEhenSchjahr.AsString;
      end;
  end;
end;

function TDataModule2.MerkePersonenAnzeige(
  out AHoesteNummer: Integer): Integer;
begin
  Result := tblPersonenNummer.AsInteger;
  tblPersonen.IndexName := '';
  tblPersonen.Last;
  AHoesteNummer := tblPersonenNummer.AsInteger;
  gIntWert120 := AHoesteNummer;
  tblPersonen.First;
  tblPersonen.FindKey([Result]);
end;

class procedure TDataModule2.SetzeBdeSitzungsverzeichnis(const AVerzeichnis: string);
begin
  Session.NetFileDir := AVerzeichnis;
end;

class procedure TDataModule2.InitialisiereBdeAlias(const AVerzeichnis: string);
begin
  Session.ConfigMode := [cfmSession];
  if Length(AVerzeichnis) <= 120 then
    Session.AddStandardAlias(' ', AVerzeichnis, 'PARADOX')
  else
  begin
    { Paradox kann lange absolute Alias-Pfade nicht oeffnen. }
    Session.AddStandardAlias(' ', '.', 'PARADOX');
    SetCurrentDir(AVerzeichnis);
  end;
end;

class procedure TDataModule2.InitialisiereTabellenpasswort;
begin
  Session.AddPassword(BdeTabellenpasswort);
end;

procedure TDataModule2.EntferneAllePasswoerter;
begin
  Session.RemoveAllPasswords;
end;

function TDataModule2.KopieTabelleTabelle(AOriginal: TTable;
  const AIndex: string): TTable;
begin
  Result := TTable.Create(nil);
  try
    Result.SessionName := AOriginal.SessionName;
    Result.DatabaseName := AOriginal.DatabaseName;
    Result.TableName := AOriginal.TableName;
    Result.IndexName := AIndex;
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure TDataModule2.PruefeGedcomImportVorbedingungen;
var
  Datenbank: TDatabase;
  N: Integer;
  Tabelle: TDBDataSet;

  procedure PruefeDatenbank(ATabelle: TTable);
  begin
    if (CompareText(ATabelle.DatabaseName, tblPersonen.DatabaseName) <> 0) or
      (CompareText(ATabelle.SessionName, tblPersonen.SessionName) <> 0) then
      raise Exception.Create(IEGedcomDatenbankenVerschieden);
  end;

begin
  PruefeDatenbank(tblEhen);
  PruefeDatenbank(tblAdoptionen);
  PruefeDatenbank(tblGedcomQuellenTitel);
  PruefeDatenbank(tblOrte);
  for N := 0 to ComponentCount - 1 do
    if Components[N] is TDBDataSet then
    begin
      Tabelle := TDBDataSet(Components[N]);
      if Tabelle.Active and (Tabelle.State in [dsEdit, dsInsert]) and
        (CompareText(Tabelle.DatabaseName, tblPersonen.DatabaseName) = 0) and
        (CompareText(Tabelle.SessionName, tblPersonen.SessionName) = 0) then
        raise Exception.Create(IEGedcomOffeneAenderungen + ' (' +
          Tabelle.Name + ')');
    end;
  Datenbank := tblPersonen.OpenDatabase;
  try
    if Datenbank.InTransaction then
      raise Exception.Create(IEGedcomTransaktionAktiv);
  finally
    tblPersonen.CloseDatabase(Datenbank);
  end;
end;

function TDataModule2.PruefeGedcomBdeZeichenkodierung(
  AModell: TGedcomModell): Boolean;
var
  PersonenTabelle, EhenTabelle, QuellenTabelle, OrteTabelle: TTable;
  I, J: Integer;
  P: TGedcomPerson;
  F: TGedcomFamilie;

  function Lesetabelle(AOriginal: TTable): TTable;
  begin
    Result := TTable.Create(nil);
    try
      Result.SessionName := AOriginal.SessionName;
      Result.DatabaseName := AOriginal.DatabaseName;
      Result.TableName := AOriginal.TableName;
      Result.ReadOnly := True;
      Result.Open;
      if Result.Locale = nil then
        raise Exception.Create('BDE-Sprachtreiber nicht verfuegbar. ' +
          'Es wurden keine Daten importiert.');
    except
      Result.Free;
      raise;
    end;
  end;

  procedure PruefeText(ATabelle: TTable; const AText: string);
  var
    AnsiText, NativeText, RueckText: AnsiString;
    Verlust: LongBool;
    Status: DBIResult;
  begin
    if AText = '' then Exit;
    AnsiText := AnsiString(AText);
    SetLength(NativeText, Length(AnsiText));
    SetLength(RueckText, Length(AnsiText));
    Verlust := False;
    Status := DbiAnsiToNative(ATabelle.Locale, PAnsiChar(NativeText),
      PAnsiChar(AnsiText), Length(AnsiText), Verlust);
    if (Status = 0) and not Verlust then
      Status := DbiNativeToAnsi(ATabelle.Locale, PAnsiChar(RueckText),
        PAnsiChar(NativeText), Length(NativeText), Verlust);
    if Status <> 0 then
      raise Exception.Create('BDE-Zeichenpruefung fehlgeschlagen. ' +
        'Es wurden keine Daten importiert.');
    if Verlust or (AnsiText <> RueckText) then Result := True;
  end;

  procedure PruefeListe(AListe: TStrings);
  var N: Integer;
  begin
    for N := 0 to AListe.Count - 1 do PruefeText(PersonenTabelle, AListe[N]);
  end;

  procedure PruefeNotizen(AListe: TObjectList);
  var N: Integer; Notiz: TGedcomNotiz;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Notiz := TGedcomNotiz(AListe[N]);
      PruefeText(PersonenTabelle, Notiz.Kontext);
      PruefeText(PersonenTabelle, Notiz.Text);
    end;
  end;

  procedure PruefeFakten(AListe: TObjectList);
  var N: Integer; Fakt: TGedcomFakt;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Fakt := TGedcomFakt(AListe[N]);
      PruefeText(PersonenTabelle, Fakt.Tag);
      PruefeText(PersonenTabelle, Fakt.Wert);
      PruefeText(PersonenTabelle, Fakt.Unterstruktur);
      PruefeText(PersonenTabelle, Fakt.AenderungsDatum);
      PruefeText(PersonenTabelle, Fakt.AenderungsZeit);
    end;
  end;

  procedure PruefeQuellen(AListe: TObjectList; AFamilie: Boolean);
  var N: Integer; Quelle: TGedcomQuelle;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Quelle := TGedcomQuelle(AListe[N]);
      PruefeText(PersonenTabelle, Quelle.Kontext);
      PruefeText(PersonenTabelle, Quelle.Titel);
      PruefeText(PersonenTabelle, Quelle.Seite);
      if Length(Trim(Quelle.Titel)) <= QuellenTabelle.FieldByName('Titel').Size then
        PruefeText(QuellenTabelle, Trim(Quelle.Titel));
      if AFamilie and ((Quelle.Kontext = 'MARR') or
        (Quelle.Kontext = 'DIV') or (Quelle.Kontext = 'DIVF')) then
        PruefeText(EhenTabelle, Trim(Quelle.Titel));
    end;
  end;

  procedure PruefeEreignisse(AListe: TObjectList; AFamilie: Boolean);
  var N, J: Integer; Ereignis: TGedcomEreignis; Ort: TGedcomOrt;
    Ortsname: TGedcomOrtsname;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Ereignis := TGedcomEreignis(AListe[N]);
      PruefeText(PersonenTabelle, Ereignis.Tag);
      PruefeText(PersonenTabelle, Ereignis.Typ);
      PruefeText(PersonenTabelle, Ereignis.Datum);
      PruefeText(PersonenTabelle, Ereignis.Ort);
      PruefeText(PersonenTabelle, Ereignis.Beschreibung);
      PruefeText(PersonenTabelle, Ereignis.Religion);
      PruefeText(PersonenTabelle, Ereignis.Adresse);
      PruefeFakten(Ereignis.Todesursachen);
      PruefeNotizen(Ereignis.Notizen);
      Ort := Ereignis.Ortsdaten;
      if Ort <> nil then
      begin
        PruefeText(PersonenTabelle, Ort.Original);
        PruefeText(PersonenTabelle, Ort.Name);
        PruefeText(OrteTabelle, Ort.Name);
        PruefeText(OrteTabelle, Ort.PLZ);
        PruefeText(OrteTabelle, Ort.Gov);
        PruefeText(OrteTabelle, Ort.Breite);
        PruefeText(OrteTabelle, Ort.Laenge);
        PruefeText(OrteTabelle, Ort.Maid);
        PruefeText(OrteTabelle, Ort.Kreis);
        PruefeText(OrteTabelle, Ort.Bundesland);
        PruefeText(OrteTabelle, Ort.Staat);
        PruefeText(OrteTabelle, Ort.Regierungsbezirk);
        for J := 0 to Ort.Ortsnamen.Count - 1 do
        begin
          Ortsname := TGedcomOrtsname(Ort.Ortsnamen[J]);
          PruefeText(PersonenTabelle, Ortsname.Wert);
          PruefeText(PersonenTabelle, Ortsname.Sprache);
          PruefeText(PersonenTabelle, Ortsname.Typ);
        end;
        if AFamilie and (SameText(Ereignis.Tag, 'MARR') or
          SameText(Ereignis.Tag, 'DIV') or SameText(Ereignis.Tag, 'DIVF')) then
          PruefeText(EhenTabelle, Ort.Name);
      end;
    end;
  end;

begin
  Result := False;
  PersonenTabelle := nil;
  EhenTabelle := nil;
  QuellenTabelle := nil;
  OrteTabelle := nil;
  try
    PersonenTabelle := Lesetabelle(tblPersonen);
    EhenTabelle := Lesetabelle(tblEhen);
    QuellenTabelle := Lesetabelle(tblGedcomQuellenTitel);
    OrteTabelle := Lesetabelle(tblOrte);
    for I := 0 to AModell.Personen.Count - 1 do
    begin
      P := TGedcomPerson(AModell.Personen[I]);
      PruefeText(PersonenTabelle, P.Name);
      PruefeText(PersonenTabelle, P.Vornamen);
      PruefeText(PersonenTabelle, P.Geschlecht);
      PruefeListe(P.AlternativeNamen);
      PruefeFakten(P.Rufnamen);
      PruefeFakten(P.Spitznamen);
      PruefeNotizen(P.Notizen);
      PruefeFakten(P.Fakten);
      PruefeQuellen(P.Quellen, False);
      PruefeEreignisse(P.Ereignisse, False);
    end;
    for I := 0 to AModell.Familien.Count - 1 do
    begin
      F := TGedcomFamilie(AModell.Familien[I]);
      PruefeNotizen(F.Notizen);
      for J := 0 to F.Fakten.Count - 1 do
        if SameText(TGedcomFakt(F.Fakten[J]).Tag, 'ADDR') then
          PruefeText(PersonenTabelle, TGedcomFakt(F.Fakten[J]).Wert);
      PruefeQuellen(F.Quellen, True);
      PruefeEreignisse(F.Ereignisse, True);
    end;
  finally
    OrteTabelle.Free;
    QuellenTabelle.Free;
    EhenTabelle.Free;
    PersonenTabelle.Free;
  end;
end;

procedure TDataModule2.GedcomImportTabellenOeffnen;
begin
  FGedcomImportAlterEhenIndex := tblEhen.IndexName;
  FGedcomImportAlterPersonenIndex := tblPersonen.IndexName;
  FGedcomImportAltePersonenIndexfelder := tblPersonen.IndexFieldNames;
  FGedcomImportAlterEhenMaster := tblEhen.MasterSource;
  FGedcomImportPersonenControlsDisabled := False;
  FGedcomImportEhenControlsDisabled := False;
  FGedcomImportQuellKopie := nil;
  FGedcomImportOrtKopie := nil;
  tblPersonen.Open;
  tblEhen.MasterSource := nil;
  tblEhen.Open;
  tblAdoptionen.Open;
  FGedcomImportQuellKopie := KopieTabelleTabelle(tblGedcomQuellenTitel, 'tit');
  FGedcomImportOrtKopie := KopieTabelleTabelle(tblOrte, 'ort_');
  tblPersonen.DisableControls;
  FGedcomImportPersonenControlsDisabled := True;
  tblEhen.DisableControls;
  FGedcomImportEhenControlsDisabled := True;
end;

procedure TDataModule2.GedcomImportTransaktionBeginnen;
begin
  FGedcomImportIsolationGesetzt := False;
  FGedcomImportDatenbank := tblPersonen.OpenDatabase;
  try
    if FGedcomImportDatenbank.InTransaction then
      raise Exception.Create(IEGedcomTransaktionAktiv);
    FGedcomImportAlteIsolation := FGedcomImportDatenbank.TransIsolation;
    FGedcomImportDatenbank.TransIsolation := tiDirtyRead;
    FGedcomImportIsolationGesetzt := True;
    FGedcomImportDatenbank.StartTransaction;
  except
    try
      if FGedcomImportIsolationGesetzt then
        FGedcomImportDatenbank.TransIsolation := FGedcomImportAlteIsolation;
    finally
      tblPersonen.CloseDatabase(FGedcomImportDatenbank);
      FGedcomImportDatenbank := nil;
      FGedcomImportIsolationGesetzt := False;
    end;
    raise;
  end;
end;

procedure TDataModule2.GedcomImportCommit;
begin
  if FGedcomImportDatenbank <> nil then
    FGedcomImportDatenbank.Commit;
end;

function TDataModule2.GedcomImportRollback: Boolean;
begin
  Result := False;
  if (FGedcomImportDatenbank <> nil) and
    FGedcomImportDatenbank.InTransaction then
  begin
    FGedcomImportDatenbank.Rollback;
    Result := True;
  end;
end;

function TDataModule2.GedcomImportAenderungenVerwerfen: string;
  procedure Verwerfe(ATabelle: TTable);
  begin
    if ATabelle = nil then Exit;
    try
      if ATabelle.State in [dsEdit, dsInsert] then
        ATabelle.Cancel;
    except
      on E: Exception do
        Result := Result + #13#10 + ATabelle.TableName + ': ' + E.Message;
    end;
  end;
begin
  Result := '';
  Verwerfe(tblPersonen);
  Verwerfe(tblEhen);
  Verwerfe(tblAdoptionen);
  Verwerfe(FGedcomImportQuellKopie);
  Verwerfe(FGedcomImportOrtKopie);
end;

procedure TDataModule2.GedcomImportTransaktionSchliessen;
begin
  if FGedcomImportDatenbank = nil then Exit;
  try
    if FGedcomImportIsolationGesetzt then
      FGedcomImportDatenbank.TransIsolation := FGedcomImportAlteIsolation;
  finally
    tblPersonen.CloseDatabase(FGedcomImportDatenbank);
    FGedcomImportDatenbank := nil;
    FGedcomImportIsolationGesetzt := False;
  end;
end;

procedure TDataModule2.GedcomImportZustandWiederherstellen(ARollback: Boolean);
begin
  try
    try
      if ARollback then
      begin
        tblPersonen.Refresh;
        if FGedcomImportAltePersonenIndexfelder <> '' then
          tblPersonen.IndexFieldNames := FGedcomImportAltePersonenIndexfelder
        else
          tblPersonen.IndexName := FGedcomImportAlterPersonenIndex;
      end;
    finally
      try
        tblEhen.IndexName := FGedcomImportAlterEhenIndex;
      finally
        tblEhen.MasterSource := FGedcomImportAlterEhenMaster;
      end;
    end;
  finally
    try
      if FGedcomImportEhenControlsDisabled then
      begin
        tblEhen.EnableControls;
        FGedcomImportEhenControlsDisabled := False;
      end;
    finally
      if FGedcomImportPersonenControlsDisabled then
      begin
        tblPersonen.EnableControls;
        FGedcomImportPersonenControlsDisabled := False;
      end;
    end;
  end;
end;

procedure TDataModule2.GedcomImportKopienFreigeben;
begin
  FreeAndNil(FGedcomImportQuellKopie);
  FreeAndNil(FGedcomImportOrtKopie);
end;

function TDataModule2.GedcomImportQuellTabelle: TDataSet;
begin
  Result := FGedcomImportQuellKopie;
end;

function TDataModule2.GedcomImportOrtTabelle: TDataSet;
begin
  Result := FGedcomImportOrtKopie;
end;

function TDataModule2.PersonPositionieren(ANummer: Integer): Boolean;
begin
  Result := tblPersonen.FindKey([ANummer]);
end;

procedure TDataModule2.PersonenIndexZuruecksetzen;
begin
  tblPersonen.IndexName := '';
end;

procedure TDataModule2.SetzeTabellenDatenbank(const AName: AnsiString);
begin
  { Die Import-Quelltabelle behaelt ihren dynamisch gesetzten Datenbanknamen. }
  tblPersonen.DatabaseName := AName;
  tblOrtAbkuerzungen.DatabaseName := AName;
  tblPersonen2.DatabaseName := AName;
  tblNummernReserve.DatabaseName := AName;
  tblEhen.DatabaseName := AName;
  tblPersonen3.DatabaseName := AName;
  tblPersonen4.DatabaseName := AName;
  tblPersonen5.DatabaseName := AName;
  tblPersonen6.DatabaseName := AName;
  tblEhen2.DatabaseName := AName;
  tblNachnamen.DatabaseName := AName;
  tblOrte.DatabaseName := AName;
  tblAusgabeZeilen.DatabaseName := AName;
  tblEhen3.DatabaseName := AName;
  tblWeiterePersonen.DatabaseName := AName;
  tblPersonen7.DatabaseName := AName;
  tblEhen4.DatabaseName := AName;
  tblFokoAbkuerzungen.DatabaseName := AName;
  tblFokoMitglieder.DatabaseName := AName;
  tblFokoHofdaten.DatabaseName := AName;
  tblNummernZusaetze.DatabaseName := AName;
  tblVorfahren.DatabaseName := AName;
  tblGedcomHeader.DatabaseName := AName;
  tblGedcomRepos.DatabaseName := AName;
  tblAlphabetListe.DatabaseName := AName;
  tblGedcomNg2h1.DatabaseName := AName;
  tblGedcomQuellen.DatabaseName := AName;
  tblGedcomNg2h2.DatabaseName := AName;
  tblAdoptionen.DatabaseName := AName;
  tblPaare.DatabaseName := AName;
  tblGedcomEreignisse.DatabaseName := AName;
  tblOrteFoko.DatabaseName := AName;
  tblBerufe.DatabaseName := AName;
  tblLfbh.DatabaseName := AName;
  tblHofnamen.DatabaseName := AName;
  tblGedcomQuellenTitel.DatabaseName := AName;
end;

type
  TBDEElternAbfrage = class
  private
    FPersonen: TTable;
    FVater, FMutter: TField;
  public
    constructor Create(APersonen: TTable);
    function Lese(ANummer: Integer; out AVater, AMutter: Integer): Boolean;
  end;

constructor TBDEElternAbfrage.Create(APersonen: TTable);
begin
  inherited Create;
  FPersonen := APersonen;
end;

function TBDEElternAbfrage.Lese(ANummer: Integer;
  out AVater, AMutter: Integer): Boolean;
begin
  Result := FPersonen.FindKey([ANummer]);
  if Result then
  begin
    if FVater = nil then FVater := FPersonen.FieldByName(DSFeldVater);
    AVater := FVater.AsInteger;
    if FMutter = nil then FMutter := FPersonen.FieldByName(DSFeldMutter);
    AMutter := FMutter.AsInteger;
  end;
end;

procedure TDataModule2.VerknuepfeFamilienperson(
  AVerknuepfung: TFamilienVerknuepfung; ABezug, ANummer: Integer;
  const ARegeln: TFamilienVerknuepfungRegeln);
var
  Personen, Ehen: TTable;
  Datenbank: TDatabase;
  Geschlecht, Feld: string;
  Bezug: Integer;
  ElternAbfrage: TBDEElternAbfrage;
  VaterFeld, MutterFeld, ElternFeld: TField;
  EheNummer, EhePartner, EheVerbindung: TField;
begin
  Bezug := ABezug;
  ARegeln.PruefeAuswahl(AVerknuepfung, Bezug, ANummer);
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  ElternAbfrage := nil;
  Datenbank := nil;
  try
    Personen.DatabaseName := tblPersonen.DatabaseName;
    Personen.TableName := tblPersonen.TableName;
    Personen.Open;
    if not Personen.FindKey([Bezug]) then
      raise Exception.Create(DMBezugspersonFehlt);
    Geschlecht := UpperCase(Trim(Personen.FieldByName(DSFeldGeschlecht).AsString));
    Feld := ARegeln.Elternfeld(AVerknuepfung, Geschlecht);
    if not Personen.FindKey([ANummer]) then
      raise Exception.Create(DMAusgewaehltePersonFehlt);
    if AVerknuepfung in [fvVater, fvMutter, fvKind] then
    begin
      VaterFeld := Personen.FieldByName(DSFeldVater);
      MutterFeld := Personen.FieldByName(DSFeldMutter);
      ElternAbfrage := TBDEElternAbfrage.Create(Personen);
      if ((AVerknuepfung = fvKind) and
          ARegeln.FuehrtZuKreis(Bezug, ANummer, ElternAbfrage.Lese)) or
         ((AVerknuepfung <> fvKind) and
          ARegeln.FuehrtZuKreis(ANummer, Bezug, ElternAbfrage.Lese)) then
        raise Exception.Create(DMElternKindKreis);
      if not Personen.FindKey([ANummer]) then
        raise Exception.Create(DMAusgewaehltePersonFehlt);
      if AVerknuepfung <> fvKind then
      begin
        if (VaterFeld.AsInteger = Bezug) or
           (MutterFeld.AsInteger = Bezug) then
          raise Exception.Create(DMElternKindKreis);
        Personen.FindKey([Bezug]);
      end;
      Personen.Edit;
      try
        Feld := ARegeln.WaehleElternfeld(
          AVerknuepfung, Bezug, ANummer,
          VaterFeld.AsInteger, MutterFeld.AsInteger, Feld);
        if Feld = DSFeldVater then ElternFeld := VaterFeld
        else if Feld = DSFeldMutter then ElternFeld := MutterFeld
        else ElternFeld := Personen.FieldByName(Feld);
        if AVerknuepfung = fvKind then
          ElternFeld.AsInteger := Bezug
        else
          ElternFeld.AsInteger := ANummer;
        Personen.Post;
      except
        if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
        raise;
      end;
    end
    else if AVerknuepfung = fvPartner then
    begin
      Ehen.DatabaseName := tblPersonen.DatabaseName;
      Ehen.TableName := tblEhen.TableName;
      Ehen.Open;
      EheNummer := Ehen.FieldByName(DSFeldNummer);
      EhePartner := Ehen.FieldByName(DSFeldEhepartner);
      EheVerbindung := Ehen.FieldByName(DSFeldVerbindung);
      Ehen.First;
      while not Ehen.Eof do
      begin
        if ((EheNummer.AsInteger = Bezug) and
            (EhePartner.AsInteger = ANummer)) or
           ((EheNummer.AsInteger = ANummer) and
            (EhePartner.AsInteger = Bezug)) then
          raise Exception.Create(DMVerbindungBesteht);
        Ehen.Next;
      end;
      Datenbank := Personen.OpenDatabase;
      if Datenbank.InTransaction then
        raise Exception.Create(DMVerbindungTransaktion);
      Datenbank.TransIsolation := tiDirtyRead;
      Datenbank.StartTransaction;
      try
        Ehen.Append;
        EheNummer.AsInteger := Bezug;
        EhePartner.AsInteger := ANummer;
        EheVerbindung.AsString := EheVerbindungEheschliessung;
        Ehen.Post;
        Ehen.Append;
        EheNummer.AsInteger := ANummer;
        EhePartner.AsInteger := Bezug;
        EheVerbindung.AsString := EheVerbindungEheschliessung;
        Ehen.Post;
        Datenbank.Commit;
      except
        if Ehen.State in [dsEdit, dsInsert] then Ehen.Cancel;
        if Datenbank.InTransaction then Datenbank.Rollback;
        raise;
      end;
    end;
  finally
    if Datenbank <> nil then Personen.CloseDatabase(Datenbank);
    ElternAbfrage.Free;
    Ehen.Free;
    Personen.Free;
  end;
  tblPersonen.Refresh;
  tblPersonen.IndexName := '';
  tblPersonen.FindKey([Bezug]);
  if tblPersonen4.Active then tblPersonen4.Refresh;
end;

procedure TDataModule2.TrenneFamilienbeziehung(ABezug, AZiel: Integer;
  AArt: TFamilienMenueArt);
var
  Personen, Ehen: TTable;
  Datenbank: TDatabase;
  Kind, Elternteil, Entfernt: Integer;
  Feld: string;
  VaterFeld, MutterFeld, ElternFeld: TField;
  EheNummer, EhePartner: TField;
begin
  if (ABezug <= 0) or (AZiel <= 0) or (ABezug = AZiel) or
     not tblPersonen.Active or
     not (tblPersonen.State in [dsBrowse, dsEdit]) or
     (tblPersonenNummer.AsInteger <> ABezug) then
    raise Exception.Create(DMFamilienbeziehungVeraltet);
  if tblPersonen.State = dsEdit then
    tblPersonen.Post;
  if tblPersonenNummer.AsInteger <> ABezug then
    raise Exception.Create(DMFamilienbeziehungVeraltet);
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Datenbank := nil;
  EheNummer := nil;
  EhePartner := nil;
  try
    Personen.DatabaseName := tblPersonen.DatabaseName;
    Personen.TableName := tblPersonen.TableName;
    Personen.Open;
    if not Personen.FindKey([AZiel]) or not Personen.FindKey([ABezug]) then
      raise Exception.Create(DMFamilienpersonFehlt);
    Datenbank := Personen.OpenDatabase;
    if Datenbank.InTransaction then
      raise Exception.Create(DMTrennenTransaktion);
    if AArt = fmPartner then
    begin
      Ehen.DatabaseName := Personen.DatabaseName;
      Ehen.TableName := tblEhen.TableName;
      Ehen.Open;
      EheNummer := Ehen.FieldByName(DSFeldNummer);
      EhePartner := Ehen.FieldByName(DSFeldEhepartner);
    end;
    Datenbank.TransIsolation := tiDirtyRead;
    Datenbank.StartTransaction;
    try
      if AArt = fmPartner then
      begin
        Entfernt := 0;
        Ehen.First;
        while not Ehen.Eof do
          if ((EheNummer.AsInteger = ABezug) and
              (EhePartner.AsInteger = AZiel)) or
             ((EheNummer.AsInteger = AZiel) and
              (EhePartner.AsInteger = ABezug)) then
          begin
            Ehen.Delete;
            Inc(Entfernt);
          end
          else Ehen.Next;
        if Entfernt = 0 then
          raise Exception.Create(DMVerbindungFehlt);
      end
      else
      begin
        if AArt = fmKindBiologisch then
        begin
          Kind := AZiel;
          Elternteil := ABezug;
          Feld := '';
        end
        else
        begin
          Kind := ABezug;
          Elternteil := AZiel;
          if AArt = fmVater then Feld := DSFeldVater else Feld := DSFeldMutter;
        end;
        if not Personen.FindKey([Kind]) then
          raise Exception.Create(DMKindFehlt);
        VaterFeld := Personen.FieldByName(DSFeldVater);
        MutterFeld := Personen.FieldByName(DSFeldMutter);
        if Feld = '' then
        begin
          if VaterFeld.AsInteger = Elternteil then Feld := DSFeldVater
          else if MutterFeld.AsInteger = Elternteil then Feld := DSFeldMutter;
        end;
        ElternFeld := nil;
        if Feld = DSFeldVater then ElternFeld := VaterFeld
        else if Feld = DSFeldMutter then ElternFeld := MutterFeld;
        if (ElternFeld = nil) or (ElternFeld.AsInteger <> Elternteil) then
          raise Exception.Create(DMElternbeziehungFehlt);
        Personen.Edit;
        ElternFeld.AsInteger := 0;
        Personen.Post;
      end;
      Datenbank.Commit;
    except
      if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
      if Datenbank.InTransaction then Datenbank.Rollback;
      raise;
    end;
  finally
    if Datenbank <> nil then Personen.CloseDatabase(Datenbank);
    Ehen.Free;
    Personen.Free;
  end;
  tblPersonen.Refresh;
  if tblPersonen4.Active then tblPersonen4.Refresh;
end;

procedure TDataModule2.SchreibePersonenEntwurf(ANummer: Integer;
  const AWerte: TPersonenEntwurfDaten);
begin
    if tblPersonen.State in [dsEdit, dsInsert] then
      tblPersonen.Post;
    tblPersonen.Append;
    tblPersonenNummer.AsInteger := ANummer;
    tblPersonenVater.AsInteger := AWerte.Vater;
    tblPersonenMutter.AsInteger := AWerte.Mutter;
    tblPersonenName.AsString := AWerte.Name;
    tblPersonenVornamen.AsString := AWerte.Vornamen;
    tblPersonenGeschlecht.AsString := AWerte.Geschlecht;
    tblPersonenReligion.AsString := AWerte.Religion;
    tblPersonenBeruf.AsString := AWerte.Beruf;
    tblPersonenGebtag.AsString := AWerte.Gebtag;
    tblPersonenGebmonat.AsString := AWerte.Gebmonat;
    tblPersonenGebjahr.AsString := AWerte.Gebjahr;
    tblPersonenGebort.AsString := AWerte.Gebort;
    tblPersonenTauftag.AsString := AWerte.Tauftag;
    tblPersonenTaufmonat.AsString := AWerte.Taufmonat;
    tblPersonenTaufjahr.AsString := AWerte.Taufjahr;
    tblPersonenTaufort.AsString := AWerte.Taufort;
    tblPersonenTaufpat.AsString := AWerte.Taufpat;
    tblPersonenLebensort.AsString := AWerte.Lebensort;
    tblPersonenSttag.AsString := AWerte.Sttag;
    tblPersonenStmonat.AsString := AWerte.Stmonat;
    tblPersonenStjahr.AsString := AWerte.Stjahr;
    tblPersonenStort.AsString := AWerte.Stort;
    tblPersonenTodesurs.AsString := AWerte.Todesurs;
    tblPersonenBegtag.AsString := AWerte.Begtag;
    tblPersonenBegmonat.AsString := AWerte.Begmonat;
    tblPersonenBegjahr.AsString := AWerte.Begjahr;
    tblPersonenBegort.AsString := AWerte.Begort;
    tblPersonenQuelleg.AsString := AWerte.Quelleg;
    tblPersonenQuellet.AsString := AWerte.Quellet;
    tblPersonenQuelles.AsString := AWerte.Quelles;
    tblPersonenQuelleb.AsString := AWerte.Quelleb;
    tblPersonenQuelle.AsString := AWerte.Quelle;
    tblPersonenLebt.AsString := AWerte.Lebt;
    tblPersonenNamex.AsString := AWerte.Namex;
    tblPersonenIDNR.AsString := AWerte.IDNR;
    tblPersonenKistat.AsString := AWerte.Kistat;
    tblPersonenHausname.AsString := AWerte.Hausname;
    tblPersonenRufname.AsString := AWerte.Rufname;
    tblPersonenKommentar.AsString := AWerte.Kommentar;
    tblPersonen.Post;
end;

procedure TDataModule2.SchreibePersonenBeziehungsplan(ANeueNummer: Integer;
  const APlan: TPersonenAenderungen);
var
  i: Integer;
begin
    for i := 0 to High(APlan) do
      case APlan[i].Art of
        paaElternverweis:
          begin
            if APlan[i].PersonNummer = ANeueNummer then
            begin
              tblPersonen.Edit;
              if APlan[i].Elternfeld = pefVater then
                tblPersonenVater.AsInteger := APlan[i].Wert
              else
                tblPersonenMutter.AsInteger := APlan[i].Wert;
              tblPersonen.Post;
            end
            else
            begin
              if not tblPersonen.FindKey([APlan[i].PersonNummer]) then
                raise Exception.Create(DMElternverweisPersonFehlt);
              tblPersonen.Edit;
              if ((APlan[i].Elternfeld = pefVater) and
                  (tblPersonenVater.AsInteger > 0)) or
                 ((APlan[i].Elternfeld = pefMutter) and
                  (tblPersonenMutter.AsInteger > 0)) then
                raise Exception.Create(DMElternstelleBelegt);
              if APlan[i].Elternfeld = pefVater then
                tblPersonenVater.AsInteger := APlan[i].Wert
              else
                tblPersonenMutter.AsInteger := APlan[i].Wert;
              tblPersonen.Post;
            end;
          end;
        paaPartnerverbindung:
          begin
            tblEhen.MasterSource := nil;
            tblEhen.IndexName := '';
            tblEhen.Append;
            tblEhenNummer.AsInteger := APlan[i].PersonNummer;
            tblEhenEpnum.AsInteger := APlan[i].PartnerNummer;
            tblEhenVerbind.AsString := APlan[i].Verbindungsart;
            tblEhen.Post;
          end;
      end;

end;

function TDataModule2.BestaetigePersonenEntwurf(AktuellePersonNummer: Integer;
  const AWerte: TPersonenEntwurfDaten; AErzeugePlan: TPersonenPlanErzeugen;
  AWiederhergestellt: TPersonenWiederhergestellt): Integer;
var
  datenbank: TDatabase;
  ruecksprungNummer: Integer;
  plan: TPersonenAenderungen;
  i: Integer;
  aufrufEigeneTransaktion: Boolean;
  reservierteNummer: Integer;
  alterNaechsteZaehler, alterHoechstZaehler: Integer;
  alterTable5Index: string;
  alterTable5MasterSource: TDataSource;
  quellen: TTable;
  nachnamen: TTable;
  table1SchonOffen, table3SchonOffen, table4SchonOffen,
    table5SchonOffen: Boolean;

  procedure RegistriereEntwurfsquelle(const AWert: string);
  var
    titel: string;
  begin
    titel := Trim(AWert);
    if (titel = '') or quellen.FindKey([titel]) then Exit;
    quellen.Append;
    quellen.FieldByName(DSFeldTitel).AsString := titel;
    quellen.Post;
  end;

  procedure RegistriereEntwurfsnamen;
  var
    nachname: string;
  begin
    nachname := AWerte.Name;
    if (Trim(nachname) = '') or nachnamen.FindKey([nachname]) then Exit;
    nachnamen.Append;
    nachnamen.FieldByName(tblNachnamenName.FieldName).AsString := nachname;
    nachnamen.Post;
  end;

begin
  Result := 0;
  { Erforderliche BDE-Tabellen eigenstaendig oeffnen. }
  table1SchonOffen := tblPersonen.Active;
  table3SchonOffen := tblPersonen2.Active;
  table4SchonOffen := tblNummernReserve.Active;
  table5SchonOffen := tblEhen.Active;
  if not table1SchonOffen then tblPersonen.Open;
  if not table3SchonOffen then tblPersonen2.Open;
  if not table4SchonOffen then tblNummernReserve.Open;
  if not table5SchonOffen then tblEhen.Open;
  alterTable5Index := tblEhen.IndexName;
  alterTable5MasterSource := tblEhen.MasterSource;

  { Beziehung vor dem ersten BDE-Schreibschritt vollstaendig validieren. }
  alterNaechsteZaehler := gIntWert16;
  alterHoechstZaehler := gIntWert120;
  reservierteNummer := ErmittleFreiePersonennummer(
    alterNaechsteZaehler, alterHoechstZaehler);
  plan := AErzeugePlan(reservierteNummer);
  for i := 0 to High(plan) do
    if (plan[i].PersonNummer <= 0) or (plan[i].Wert < 0) or
       (plan[i].PartnerNummer < 0) then
      raise Exception.Create(DMBeziehungsplanUngueltig);

  { Bestehende Eingaben der aktuellen Person werden vor dem isolierten
    Personen/Beziehungs-Commit nach dem bisherigen Hostverhalten gesichert. }
  if tblPersonen.State in [dsEdit, dsInsert] then
    tblPersonen.Post;
  ruecksprungNummer := tblPersonenNummer.AsInteger;

  datenbank := tblPersonen.OpenDatabase;
  quellen := nil;
  nachnamen := nil;
  try
    if (datenbank = nil) or (tblPersonen.Database <> datenbank) or
       (tblPersonen2.Database <> datenbank) or
       (tblNummernReserve.Database <> datenbank) or
       (tblEhen.Database <> datenbank) then
      raise Exception.Create(DMDatenbankenVerschieden);

    if (Trim(AWerte.Quelle) <> '') or (Trim(AWerte.Quelleg) <> '') or
       (Trim(AWerte.Quellet) <> '') or (Trim(AWerte.Quelles) <> '') or
       (Trim(AWerte.Quelleb) <> '') then
    begin
      quellen := TTable.Create(nil);
      quellen.DatabaseName := tblPersonen.DatabaseName;
      quellen.TableName := tblGedcomQuellenTitel.TableName;
      quellen.IndexName := DSIndexTitel;
      quellen.Open;
      if quellen.Database <> datenbank then
        raise Exception.Create(DMDatenbankenVerschieden);
    end;

    if Trim(AWerte.Name) <> '' then
    begin
      nachnamen := TTable.Create(nil);
      nachnamen.DatabaseName := tblPersonen.DatabaseName;
      nachnamen.TableName := tblNachnamen.TableName;
      nachnamen.IndexName := DSIndexNachname;
      nachnamen.Open;
      if nachnamen.Database <> datenbank then
        raise Exception.Create(DMDatenbankenVerschieden);
    end;

    if datenbank.InTransaction then
      raise Exception.Create(DMEntwurfTransaktion);
    aufrufEigeneTransaktion := True;
    datenbank.TransIsolation := tiDirtyRead;
    datenbank.StartTransaction;
    try
    EntferneReserviertePersonennummer(reservierteNummer);
    if reservierteNummer > gIntWert120 then
      gIntWert120 := reservierteNummer;

    tblPersonen.IndexName := '';
    if (AktuellePersonNummer > 0) and
      not tblPersonen.FindKey([AktuellePersonNummer]) then
      raise Exception.Create(DMBestaetigungBezugspersonFehlt);

    SchreibePersonenEntwurf(reservierteNummer, AWerte);

    if Assigned(quellen) then
    begin
      RegistriereEntwurfsquelle(AWerte.Quelle);
      RegistriereEntwurfsquelle(AWerte.Quelleg);
      RegistriereEntwurfsquelle(AWerte.Quellet);
      RegistriereEntwurfsquelle(AWerte.Quelles);
      RegistriereEntwurfsquelle(AWerte.Quelleb);
    end;
    if Assigned(nachnamen) then
      RegistriereEntwurfsnamen;

    SchreibePersonenBeziehungsplan(reservierteNummer, plan);

    if aufrufEigeneTransaktion then
      datenbank.Commit;
    Result := reservierteNummer;
    gIntWert18 := ruecksprungNummer;
    gIntWert16 := reservierteNummer + 1;
    tblEhen.IndexName := DSIndexNummer;
    tblEhen.MasterSource := dscPersonen;
    tblPersonen.IndexName := '';
    if tblPersonen.FindKey([ruecksprungNummer]) then
      AWiederhergestellt;
  except
    if tblPersonen.State in [dsEdit, dsInsert] then
      tblPersonen.Cancel;
    if tblEhen.State in [dsEdit, dsInsert] then
      tblEhen.Cancel;
    if Assigned(quellen) and (quellen.State in [dsEdit, dsInsert]) then
      quellen.Cancel;
    if Assigned(nachnamen) and (nachnamen.State in [dsEdit, dsInsert]) then
      nachnamen.Cancel;
    if aufrufEigeneTransaktion and datenbank.InTransaction then
      datenbank.Rollback;
    gIntWert16 := alterNaechsteZaehler;
    gIntWert120 := alterHoechstZaehler;
    tblEhen.MasterSource := nil;
    tblEhen.IndexName := alterTable5Index;
    tblEhen.MasterSource := alterTable5MasterSource;
    tblPersonen.IndexName := '';
    tblPersonen.FindKey([ruecksprungNummer]);
      raise;
    end;
  finally
    quellen.Free;
    nachnamen.Free;
    if datenbank <> nil then
      tblPersonen.CloseDatabase(datenbank);
    if not table5SchonOffen then tblEhen.Close;
    if not table4SchonOffen then tblNummernReserve.Close;
    if not table3SchonOffen then tblPersonen2.Close;
    if not table1SchonOffen then tblPersonen.Close;
  end;
end;

function TDataModule2.ErmittleFreiePersonennummer(ANaechste,
  AHoechste: Integer): Integer;
begin
  tblNummernReserve.Open;
  tblNummernReserve.IndexName := '';
  tblNummernReserve.First;
  while not tblNummernReserve.Eof do
  begin
    if tblNummernReserveNum.AsInteger > 0 then Break;
    tblNummernReserve.Next;
  end;
  if not tblNummernReserve.Eof then
    Result := tblNummernReserveNum.AsInteger
  else if ANaechste > AHoechste then
    Result := ANaechste
  else
    Result := AHoechste + 1;
  tblPersonen.IndexName := '';
  while tblPersonen.FindKey([Result]) do
    Inc(Result);
end;

procedure TDataModule2.EntferneReserviertePersonennummer(ANummer: Integer);
begin
  tblPersonen.IndexName := '';
  if tblPersonen.FindKey([ANummer]) then
    raise Exception.Create(DMNummerVergeben);
  tblNummernReserve.IndexName := '';
  tblNummernReserve.First;
  while not tblNummernReserve.Eof do
  begin
    if tblNummernReserveNum.AsInteger = ANummer then
    begin
      tblNummernReserve.Delete;
      Break;
    end;
    tblNummernReserve.Next;
  end;
end;

function TDataModule2.BereiteNamenstageVor: Integer;
begin
  if not cdsNamenstage.Active then
    LadeNamenstage(cdsNamenstage);
  cdsNamenstage.First;
  Result := cdsNamenstage.RecordCount;
end;

function TDataModule2.LeseNamenstag(ANummer: Integer): TNamenstag;
begin
  if not cdsNamenstage.FindKey([ANummer]) then
    raise Exception.CreateFmt('Namenstag %d nicht gefunden', [ANummer]);
  Result.Name := cdsNamenstageName.AsString;
  Result.Tag := cdsNamenstageTag.AsString;
  Result.Monat := cdsNamenstageMonat.AsString;
end;

procedure TDataModule2.LeseSicherungsDatei(var ADatei: TextFile;
  AFortschritt: TListenFortschritt);
var
  laufNummer, i, positionsIndex, alterWert: Integer;
  zeile, pufferText, text1, text2: string;

  { Liefert das naechste #$0F-getrennte Feld und entfernt es samt Trenner
    aus der Zeile. Bei fehlendem Trenner bleibt das Ergebnis wie im
    bisherigen Code leer (Copy(zeile, 1, -1) = '') und die Zeile
    unveraendert. Pos wird nur noch einmal je Feld berechnet; das
    bisherige Muster scannte mit Pos/Copy je Feld zweimal und legte
    dabei zwei Kopien der Zeile an. }
  function NaechstesFeld(var AZeile: string): string;
  var
    trennPos: Integer;
  begin
    trennPos := Pos(#$0F, AZeile);
    Result := Copy(AZeile, 1, trennPos - 1);
    if trennPos > 0 then
      Delete(AZeile, 1, trennPos);
  end;

begin
  laufNummer := 0;
  alterWert := 0;
  zeile := '';
  { BDE kennt keinen Sammel-Import aus Textzeilen: jeder Satz muss
    einzeln angefuegt und gepostet werden, damit die Paradox-Indizes
    konsistent bleiben. Die datengebundenen Kontexte sind deshalb fuer
    die Dauer der Wiederherstellung getrennt; DisableControls ist pro
    Tabelle gezaehlt und bleibt mit den Enable-Aufrufen am Ende und mit
    den vorhandenen Aufrufen in TForm1.Sikoein abgeglichen. }
  tblPersonen.DisableControls;
  tblEhen.DisableControls;
  tblAdoptionen.DisableControls;
  tblOrte.DisableControls;
  tblGedcomQuellenTitel.DisableControls;
  tblNummernReserve.DisableControls;
  try
      // Personensaetze
      while zeile <> SicherungEhen do
      begin
        Inc(laufNummer);
        AFortschritt(laufNummer);
        ReadLn(ADatei, zeile);
        if Trim(zeile) = SicherungEhen then Break;
        if laufNummer = 1 then tblPersonen.Edit
        else tblPersonen.Append;

        tblPersonenNummer.AsInteger := StrToInt(NaechstesFeld(zeile));
        if tblPersonenNummer.AsInteger > alterWert + 1 then
          for i := alterWert + 1 to tblPersonenNummer.AsInteger - 1 do
          begin
            tblNummernReserve.Append;
            tblNummernReserveNum.AsInteger := i;
            tblNummernReserve.Post;
          end;
        alterWert := tblPersonenNummer.AsInteger;

        pufferText := NaechstesFeld(zeile);
        if Trim(pufferText) <> '' then
          tblPersonenVater.AsInteger := StrToInt(pufferText);
        pufferText := NaechstesFeld(zeile);
        if Trim(pufferText) <> '' then
          tblPersonenMutter.AsInteger := StrToInt(pufferText);

        tblPersonenName.AsString := NaechstesFeld(zeile);
        tblPersonenVornamen.AsString := NaechstesFeld(zeile);
        tblPersonenGeschlecht.AsString := NaechstesFeld(zeile);
        tblPersonenReligion.AsString := NaechstesFeld(zeile);
        tblPersonenBeruf.AsString := NaechstesFeld(zeile);
        tblPersonenGebtag.AsString := NaechstesFeld(zeile);
        tblPersonenGebmonat.AsString := NaechstesFeld(zeile);
        tblPersonenGebjahr.AsString := NaechstesFeld(zeile);
        tblPersonenGebort.AsString := NaechstesFeld(zeile);
        tblPersonenTauftag.AsString := NaechstesFeld(zeile);
        tblPersonenTaufmonat.AsString := NaechstesFeld(zeile);
        tblPersonenTaufjahr.AsString := NaechstesFeld(zeile);
        tblPersonenTaufort.AsString := NaechstesFeld(zeile);
        tblPersonenTaufpat.AsString := NaechstesFeld(zeile);
        tblPersonenLebensort.AsString := NaechstesFeld(zeile);
        tblPersonenSttag.AsString := NaechstesFeld(zeile);
        tblPersonenStmonat.AsString := NaechstesFeld(zeile);
        tblPersonenStjahr.AsString := NaechstesFeld(zeile);
        tblPersonenStort.AsString := NaechstesFeld(zeile);
        tblPersonenTodesurs.AsString := NaechstesFeld(zeile);
        tblPersonenBegtag.AsString := NaechstesFeld(zeile);
        tblPersonenBegmonat.AsString := NaechstesFeld(zeile);
        tblPersonenBegjahr.AsString := NaechstesFeld(zeile);
        tblPersonenBegort.AsString := NaechstesFeld(zeile);
        tblPersonenQuelleg.AsString := NaechstesFeld(zeile);
        tblPersonenQuellet.AsString := NaechstesFeld(zeile);
        tblPersonenQuelles.AsString := NaechstesFeld(zeile);
        tblPersonenQuelleb.AsString := NaechstesFeld(zeile);

        if Pos(#$10, zeile) > 0 then
        begin
          text1 := '';
          text2 := Trim(NaechstesFeld(zeile));
          if (text2 <> '') and (text2[1] = #$10) then
            Delete(text2, 1, 1);
          while Pos(#$10, text2) > 0 do
          begin
            if Copy(text2, 1, 1) = #$10 then
              text1 := text1 + #13#10
            else
              text1 := text1 + Copy(text2, 1, Pos(#$10, text2) - 1) + #13#10;
            Delete(text2, 1, Pos(#$10, text2));
          end;
          tblPersonenKommentar.AsString := text1 + text2;
        end
        else
          tblPersonenKommentar.Clear;

        tblPersonenLebt.AsString := NaechstesFeld(zeile);
        tblPersonenNamex.AsString := NaechstesFeld(zeile);
        tblPersonenIDNR.AsString := NaechstesFeld(zeile);
        tblPersonenKistat.AsString := NaechstesFeld(zeile);
        tblPersonenHausname.AsString := NaechstesFeld(zeile);
        tblPersonenAdr1.AsString := NaechstesFeld(zeile);
        tblPersonenAdr2.AsString := NaechstesFeld(zeile);
        tblPersonenPLZ.AsString := NaechstesFeld(zeile);
        tblPersonenOrt.AsString := NaechstesFeld(zeile);
        tblPersonenAdrzus.AsString := NaechstesFeld(zeile);
        tblPersonenIndj.AsString := NaechstesFeld(zeile);
        tblPersonenIndm.AsString := NaechstesFeld(zeile);
        tblPersonenIndt.AsString := NaechstesFeld(zeile);
        tblPersonenAlter.AsString := NaechstesFeld(zeile);
        tblPersonenTel.AsString := NaechstesFeld(zeile);
        tblPersonenEma.AsString := NaechstesFeld(zeile);
        tblPersonenUr.AsString := NaechstesFeld(zeile);

        if Pos(#$0F, zeile) > 0 then
        begin
          tblPersonenQuelle.AsString := NaechstesFeld(zeile);
          tblPersonenRufname.AsString := zeile;
        end
        else
          tblPersonenQuelle.AsString := zeile;
        tblPersonen.Post;
      end;

      // Eheschliessungen (mrg)
      while not Eof(ADatei) do
      begin
        Inc(laufNummer);
        AFortschritt(laufNummer);
        ReadLn(ADatei, zeile);
        if Eof(ADatei) then Break;
        if Pos(SicherungAdoptionen, zeile) > 0 then Break;
        if Pos(SicherungOrte, zeile) > 0 then Break;
        if Pos(SicherungQuellen, zeile) > 0 then Break;
        tblEhen.Append;
        tblEhenNummer.AsInteger := StrToInt(NaechstesFeld(zeile));
        tblEhenEpnum.AsInteger := StrToInt(NaechstesFeld(zeile));
        tblEhenHtag.AsString := NaechstesFeld(zeile);
        tblEhenHmonat.AsString := NaechstesFeld(zeile);
        tblEhenHjahr.AsString := NaechstesFeld(zeile);
        tblEhenHort.AsString := NaechstesFeld(zeile);
        tblEhenTrauz.AsString := NaechstesFeld(zeile);
        tblEhenSatag.AsString := NaechstesFeld(zeile);
        tblEhenSamonat.AsString := NaechstesFeld(zeile);
        tblEhenSajahr.AsString := NaechstesFeld(zeile);
        tblEhenSaort.AsString := NaechstesFeld(zeile);
        tblEhenSatrauz.AsString := NaechstesFeld(zeile);
        tblEhenVerbind.AsString := NaechstesFeld(zeile);
        tblEhenSchtag.AsString := NaechstesFeld(zeile);
        tblEhenSchmonat.AsString := NaechstesFeld(zeile);
        tblEhenSchjahr.AsString := NaechstesFeld(zeile);
        tblEhenSchort.AsString := NaechstesFeld(zeile);
        tblEhenHqu.AsString := NaechstesFeld(zeile);
        tblEhenSaqu.AsString := NaechstesFeld(zeile);
        tblEhenSchqu.AsString := NaechstesFeld(zeile);
        // Quirk des Originals: Indj (460) wird uebersprungen, Indm
        // uebernimmt dessen Token; das letzte Token entfaellt.
        tblEhenIndm.AsString := NaechstesFeld(zeile);
        tblEhen.Post;
      end;

      // Adoptionen (adop)
      if Trim(zeile) = SicherungAdoptionen then
      begin
        tblAdoptionen.Open;
        ReadLn(ADatei, zeile);
        while (Trim(zeile) <> SicherungOrte) and
          (Trim(zeile) <> SicherungQuellen) do
        begin
          Inc(laufNummer);
          AFortschritt(laufNummer);
          tblAdoptionen.Append;
          tblAdoptionenNummer.AsInteger := StrToInt(NaechstesFeld(zeile));
          zeile := Trim(zeile);
          tblAdoptionenAv.AsInteger := StrToInt(NaechstesFeld(zeile));
          zeile := Trim(zeile);
          tblAdoptionenAm.AsInteger := StrToInt(zeile);
          tblAdoptionen.Post;
          if Eof(ADatei) then Break;
          ReadLn(ADatei, zeile);
        end;
      end;

      // Orte (ortv). Korrektur: das fruehere doppelte ReadLn verschluckte
      // den ersten Ortssatz; die Originaldateien (Data.hej/Test.hej)
      // beginnen direkt nach der Marke mit dem ersten Ortssatz.
      if Trim(zeile) = SicherungOrte then
      begin
        tblOrte.Open;
        tblOrte.IndexName := '';
        ReadLn(ADatei, zeile);
        while Trim(zeile) <> SicherungQuellen do
        begin
          Inc(laufNummer);
          AFortschritt(laufNummer);
          tblOrte.Append;
          positionsIndex := 0;
          while Pos(#$0F, zeile) > 0 do
          begin
            tblOrte.Fields[positionsIndex].AsString := NaechstesFeld(zeile);
            Inc(positionsIndex);
          end;
          tblOrte.Fields[positionsIndex].AsString := zeile;
          tblOrte.Post;
          if Eof(ADatei) then Break;
          ReadLn(ADatei, zeile);
        end;
      end;

      // Quellen (quellv)
      if Trim(zeile) = SicherungQuellen then
      begin
        tblGedcomQuellenTitel.Open;
        tblGedcomQuellenTitel.IndexName := '';
        ReadLn(ADatei, zeile);
        while True do
        begin
          Inc(laufNummer);
          AFortschritt(laufNummer);
          tblGedcomQuellenTitel.Append;
          positionsIndex := 1;
          while Pos(#$0F, zeile) > 0 do
          begin
            tblGedcomQuellenTitel.Fields[positionsIndex].AsString :=
              NaechstesFeld(zeile);
            Inc(positionsIndex);
          end;
          tblGedcomQuellenTitel.Fields[positionsIndex].AsString := zeile;
          tblGedcomQuellenTitel.Post;
          if Eof(ADatei) then Break;
          ReadLn(ADatei, zeile);
        end;
      end;

  finally
    tblNummernReserve.EnableControls;
    tblGedcomQuellenTitel.EnableControls;
    tblOrte.EnableControls;
    tblAdoptionen.EnableControls;
    tblEhen.EnableControls;
    tblPersonen.EnableControls;
  end;
end;

type
  TSicherungsIndexSicherung = record
    Tabelle: TTable;
    TabellenNr: Integer;
    Name: string;
    Felder: string;
    Optionen: TIndexOptions;
    DescFields: string;
    Entfernt: Boolean;
    WiederAngelegt: Boolean;
  end;
  TSicherungsIndexSicherungArray = array of TSicherungsIndexSicherung;

  { Baut die entfernten Sekundaerindizes in einem eigenen Thread mit
    eigener BDE-Session auf, damit der UI-Thread waehrenddessen die
    Nachrichtenschleife weiter bedienen kann. }
  TSicherungsIndexThread = class(TThread)
  private
    FPfad: string;
    FNetFileDir: string;
    FDatabaseName: string;
    FTabellenNamen: array of string;
    FIndizes: TSicherungsIndexSicherungArray;
  protected
    procedure Execute; override;
  public
    Fgesamt: Integer;
    Ferledigt: Integer;
    FfehlerText: string;
    constructor Create(const APfad, ANetFileDir, ADatabaseName: string;
      const ATabellenNamen: array of string;
      const AIndizes: TSicherungsIndexSicherungArray);
  end;

function SicherungsIndexVorhanden(ATabelle: TTable;
  const AName: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  if ATabelle.IndexDefs = nil then Exit;
  ATabelle.IndexDefs.Update;
  for I := 0 to ATabelle.IndexDefs.Count - 1 do
    if SameText(ATabelle.IndexDefs[I].Name, AName) then
    begin
      Result := True;
      Exit;
    end;
end;

constructor TSicherungsIndexThread.Create(const APfad, ANetFileDir,
  ADatabaseName: string; const ATabellenNamen: array of string;
  const AIndizes: TSicherungsIndexSicherungArray);
var
  I: Integer;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FPfad := APfad;
  FNetFileDir := ANetFileDir;
  FDatabaseName := ADatabaseName;
  SetLength(FTabellenNamen, Length(ATabellenNamen));
  for I := 0 to High(ATabellenNamen) do
    FTabellenNamen[I] := ATabellenNamen[I];
  FIndizes := AIndizes;
  Fgesamt := 0;
  for I := 0 to High(FIndizes) do
    if FIndizes[I].Entfernt and not FIndizes[I].WiederAngelegt then
      Inc(Fgesamt);
end;

procedure TSicherungsIndexThread.Execute;
var
  T: TTable;
  TIdx, K: Integer;
  HatJob: Boolean;
begin
  try
    RestoreTrace('Worker: Start Execute, DatabaseName=' + FDatabaseName);
    for TIdx := 0 to High(FTabellenNamen) do
    begin
      HatJob := False;
      for K := 0 to High(FIndizes) do
        if FIndizes[K].Entfernt and not FIndizes[K].WiederAngelegt and
           (FIndizes[K].TabellenNr = TIdx) then
        begin
          HatJob := True;
          Break;
        end;
      if not HatJob then Continue;

      try
        T := TTable.Create(nil);
        try
          RestoreTrace('Worker: oeffne Tabelle ' + FTabellenNamen[TIdx]);
          T.SessionName := '';
          T.DatabaseName := FDatabaseName;
          T.TableName := FTabellenNamen[TIdx];
          T.AutoRefresh := False;
          T.Exclusive := True;
          T.Open;
          RestoreTrace('Worker: Tabelle offen ' + FTabellenNamen[TIdx]);
          for K := 0 to High(FIndizes) do
            if FIndizes[K].Entfernt and not FIndizes[K].WiederAngelegt and
               (FIndizes[K].TabellenNr = TIdx) then
            begin
              RestoreTrace('Worker: vor Index ' + FIndizes[K].Name);
              if not SicherungsIndexVorhanden(T, FIndizes[K].Name) then
                T.AddIndex(FIndizes[K].Name, FIndizes[K].Felder,
                  FIndizes[K].Optionen, FIndizes[K].DescFields);
              FIndizes[K].WiederAngelegt := True;
              InterlockedIncrement(Ferledigt);
              RestoreTrace('Worker: nach Index ' + FIndizes[K].Name);
            end;
          T.Close;
        finally
          T.Free;
        end;
      except
        on E: Exception do
        begin
          RestoreTrace('Worker: Fehler ' + E.ClassName + ': ' + E.Message);
          if FfehlerText = '' then
            FfehlerText := E.ClassName + ': ' + E.Message;
        end;
      end;
    end;
  except
    on E: Exception do
    begin
      RestoreTrace('Worker: Fehler aussen ' + E.ClassName + ': ' + E.Message);
      if FfehlerText = '' then
        FfehlerText := E.ClassName + ': ' + E.Message;
    end;
  end;
end;

procedure TDataModule2.WiederherstellenAusSicherung(const ADateiname: string;
  AFortschritt: TListenFortschritt; AStatus: TSicherungsStatus);
const
  ZielAnzahl = 6;
  PersonenFeldNamen: array[0..49] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Geschlecht', 'Religion',
    'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort', 'Tauftag', 'Taufmonat',
    'Taufjahr', 'Taufort', 'Taufpat', 'Lebensort', 'Sttag', 'Stmonat', 'Stjahr',
    'Stort', 'Todesurs', 'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Indj', 'Indm', 'Indt',
    'Alter', 'Tel', 'Ema', 'Ur', 'Quelle', 'Rufname');
  EhenFeldNamen: array[0..21] of string = (
    'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz', 'Satag',
    'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag', 'Schmonat',
    'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indj', 'Indm');
  AdoptionFeldNamen: array[0..2] of string = ('Nummer', 'Av', 'Am');
  OrteFeldNamen: array[0..12] of string = (
    'Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
    'Abk', 'Lg', 'Bg', 'Maid');
  QuellenFeldNamen: array[0..10] of string = (
    'Titel', 'Abk', 'Ereig', 'Von', 'Bis', 'Standort', 'Publ', 'Rep', 'Bem',
    'Bestand', 'Med');
var
  Gesperrte: TList;
  Ziel: array[0..ZielAnzahl - 1] of TTable;
  Kanal: array[0..ZielAnzahl - 1] of TTable;
  KanalAnzahl: Integer;
  Indizes: TSicherungsIndexSicherungArray;
  IndexAnzahl: Integer;
  PF: array[0..49] of TField;
  PFKommentar: TField;
  EF: array[0..21] of TField;
  AF: array[0..2] of TField;
  OrtF: array[0..12] of TField;
  QF: array[0..10] of TField;
  RF: TField;
  FehlerText: string;
  F: TextFile;
  I, J: Integer;
  HatJobs: Boolean;
  OrtScanWarAktiv: Boolean;
  Def: TIndexDef;
  Komp: TComponent;
  DS: TDataSet;
  Z: TLeerlaufDataSet;

  function KanalFeld(ATabelle: TTable; const AName: string): TField;
  begin
    Result := ATabelle.FindField(AName);
    if Result = nil then
      raise Exception.CreateFmt('Feld "%s" in Tabelle "%s" fehlt.',
        [AName, ATabelle.TableName]);
  end;

  function OeffneKanalTabelle(AQuelle: TTable): TTable;
  begin
    Result := TTable.Create(nil);
    try
      Result.SessionName := AQuelle.SessionName;
      Result.DatabaseName := AQuelle.DatabaseName;
      Result.TableName := AQuelle.TableName;
      Result.AutoRefresh := False;
      Result.Exclusive := True;
      Result.Open;
    except
      Result.Free;
      raise;
    end;
  end;

  function DatenbankPfad(ATabelle: TTable): string;
  var
    Params: TStringList;
  begin
    if DirectoryExists(ATabelle.DatabaseName) then
    begin
      Result := ATabelle.DatabaseName;
      Exit;
    end;
    Result := '';
    Params := TStringList.Create;
    try
      try
        Session.GetAliasParams(ATabelle.DatabaseName, Params);
        Result := Params.Values['PATH'];
      except
        Result := '';
      end;
    finally
      Params.Free;
    end;
    if Result = '' then
      Result := Session.NetFileDir;
  end;

  procedure LeereHilfstabelle(ATabelle: TTable);
  var
    T: TTable;
  begin
    T := TTable.Create(nil);
    try
      T.SessionName := ATabelle.SessionName;
      T.DatabaseName := ATabelle.DatabaseName;
      T.TableName := ATabelle.TableName;
      T.AutoRefresh := False;
      T.Exclusive := True;
      T.Open;
      T.EmptyTable;
      T.Close;
    finally
      T.Free;
    end;
  end;

  procedure SchliesseKanalTabellen;
  var
    K: Integer;
  begin
    for K := KanalAnzahl - 1 downto 0 do
      if (Kanal[K] <> nil) and Kanal[K].Active then
      begin
        if Kanal[K].State in [dsEdit, dsInsert] then
          Kanal[K].Cancel;
        Kanal[K].Close;
      end;
  end;

  procedure OeffneKanalTabellen;
  var
    K: Integer;
  begin
    for K := 0 to KanalAnzahl - 1 do
      if (Kanal[K] <> nil) and not Kanal[K].Active then
      begin
        Kanal[K].IndexName := '';
        Kanal[K].Exclusive := True;
        Kanal[K].Open;
      end;
  end;

  procedure SammleDatasets(AOwner: TComponent);
  var
    K: Integer;
  begin
    if AOwner = nil then Exit;
    for K := 0 to AOwner.ComponentCount - 1 do
    begin
      Komp := AOwner.Components[K];
      if not ((Komp is TTable) or (Komp is TQuery)) then Continue;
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

  procedure StelleIndizesWiederHer;
  var
    K: Integer;
  begin
    for K := 0 to IndexAnzahl - 1 do
      if Indizes[K].Entfernt and not Indizes[K].WiederAngelegt then
      begin
        if not Indizes[K].Tabelle.Active then Continue;
        if Assigned(AStatus) then AStatus('Indizes aufbauen');
        if not SicherungsIndexVorhanden(Indizes[K].Tabelle,
          Indizes[K].Name) then
          Indizes[K].Tabelle.AddIndex(Indizes[K].Name,
            Indizes[K].Felder, Indizes[K].Optionen,
            Indizes[K].DescFields);
        Indizes[K].WiederAngelegt := True;
        if Assigned(AStatus) then AStatus('Indizes aufbauen');
      end;
  end;

  procedure BaueIndizesImHintergrund;
  var
    K: Integer;
    HatJobs: Boolean;
    TabellenNamen: array[0..ZielAnzahl - 1] of string;
    Pfad, NetFileDir: string;
    Thread: TSicherungsIndexThread;
    WaitRes: DWORD;
    LetzterStand: Integer;
    WarteRunden: Integer;
  begin
    HatJobs := False;
    for K := 0 to IndexAnzahl - 1 do
      if Indizes[K].Entfernt and not Indizes[K].WiederAngelegt then
      begin
        HatJobs := True;
        Break;
      end;
    if not HatJobs then Exit;

    Pfad := DatenbankPfad(Ziel[0]);
    RestoreTrace('BaueIndizes: Pfad=' + Pfad + ' NetFileDir=' + Session.NetFileDir);
    if Pfad = '' then Exit;
    NetFileDir := Session.NetFileDir;

    SchliesseKanalTabellen;
    RestoreTrace('BaueIndizes: Kanal geschlossen');

    for K := 0 to ZielAnzahl - 1 do
      TabellenNamen[K] := Ziel[K].TableName;

    Thread := TSicherungsIndexThread.Create(Pfad, NetFileDir,
      Ziel[0].DatabaseName, TabellenNamen, Indizes);
    try
      Thread.Resume;
      RestoreTrace('BaueIndizes: Thread gestartet');
      LetzterStand := -1;
      WarteRunden := 0;
      repeat
        Inc(WarteRunden);
        if Assigned(AStatus) then
        begin
          if Thread.Ferledigt <> LetzterStand then
          begin
            LetzterStand := Thread.Ferledigt;
            if Thread.Fgesamt > 0 then
            begin
              RestoreTrace('vor AStatus ' + IntToStr(LetzterStand) + '/' +
                IntToStr(Thread.Fgesamt));
              AStatus(Format('Indizes aufbauen (%d/%d)',
                [LetzterStand, Thread.Fgesamt]));
              RestoreTrace('nach AStatus');
            end
            else
            begin
              RestoreTrace('vor AStatus ohne Zaehler');
              AStatus('Indizes aufbauen');
              RestoreTrace('nach AStatus');
            end;
          end
          else
          begin
            if (WarteRunden mod 50) = 0 then
              RestoreTrace('vor AStatus leer, Runde ' + IntToStr(WarteRunden));
            AStatus('');
            if (WarteRunden mod 50) = 0 then
              RestoreTrace('nach AStatus leer');
          end;
        end;
        WaitRes := WaitForSingleObject(Thread.Handle, 20);
      until WaitRes = WAIT_OBJECT_0;
      RestoreTrace('BaueIndizes: Thread fertig, erledigt=' +
        IntToStr(Thread.Ferledigt) + '/' + IntToStr(Thread.Fgesamt) +
        ' Fehler=' + Thread.FfehlerText);
      if Assigned(AStatus) then
        AStatus(Format('Indizes aufbauen (%d/%d)',
          [Thread.Ferledigt, Thread.Fgesamt]));
      if (Thread.FfehlerText <> '') and (FehlerText = '') then
        FehlerText := Thread.FfehlerText;
    finally
      Thread.Free;
    end;

    HatJobs := False;
    for K := 0 to IndexAnzahl - 1 do
      if Indizes[K].Entfernt and not Indizes[K].WiederAngelegt then
      begin
        HatJobs := True;
        Break;
      end;
    if HatJobs then
    begin
      { Fallback: verbliebene Indizes im Hauptthread aufbauen. }
      try
        RestoreTrace('Fallback: oeffne Kanal');
        OeffneKanalTabellen;
        RestoreTrace('Fallback: stelle Indizes her');
        StelleIndizesWiederHer;
        RestoreTrace('Fallback: schliesse Kanal');
        SchliesseKanalTabellen;
      except
        on E: Exception do
        begin
          RestoreTrace('Fallback Fehler: ' + E.ClassName + ': ' + E.Message);
          if FehlerText = '' then
            FehlerText := E.ClassName + ': ' + E.Message;
        end;
      end;
    end;
  end;

  procedure LeseKanal(var ADatei: TextFile);
  var
    laufNummer, i, positionsIndex, alterWert: Integer;
    zeile, pufferText, text1, text2: string;

    function NaechstesFeld(var AZeile: string): string;
    var
      trennPos: Integer;
    begin
      trennPos := Pos(#$0F, AZeile);
      Result := Copy(AZeile, 1, trennPos - 1);
      if trennPos > 0 then
        Delete(AZeile, 1, trennPos);
    end;

  begin
    laufNummer := 0;
    alterWert := 0;
    zeile := '';
    { Personensaetze }
    while zeile <> SicherungEhen do
    begin
      Inc(laufNummer);
      AFortschritt(laufNummer);
      ReadLn(ADatei, zeile);
      if Trim(zeile) = SicherungEhen then Break;
      if laufNummer = 1 then Kanal[0].Edit else Kanal[0].Append;

      PF[0].AsInteger := StrToInt(NaechstesFeld(zeile));
      if PF[0].AsInteger > alterWert + 1 then
        for i := alterWert + 1 to PF[0].AsInteger - 1 do
        begin
          Kanal[5].Append;
          RF.AsInteger := i;
          Kanal[5].Post;
        end;
      alterWert := PF[0].AsInteger;

      pufferText := NaechstesFeld(zeile);
      if Trim(pufferText) <> '' then PF[1].AsInteger := StrToInt(pufferText);
      pufferText := NaechstesFeld(zeile);
      if Trim(pufferText) <> '' then PF[2].AsInteger := StrToInt(pufferText);

      for i := 3 to 30 do
        PF[i].AsString := NaechstesFeld(zeile);

      if Pos(#$10, zeile) > 0 then
      begin
        text1 := '';
        text2 := Trim(NaechstesFeld(zeile));
        if (text2 <> '') and (text2[1] = #$10) then
          Delete(text2, 1, 1);
        while Pos(#$10, text2) > 0 do
        begin
          if Copy(text2, 1, 1) = #$10 then
            text1 := text1 + #13#10
          else
            text1 := text1 + Copy(text2, 1, Pos(#$10, text2) - 1) + #13#10;
          Delete(text2, 1, Pos(#$10, text2));
        end;
        PFKommentar.AsString := NormalisiereVirtuelleFelder(text1 + text2);
      end
      else
        PFKommentar.Clear;

      for i := 31 to 47 do
        PF[i].AsString := NaechstesFeld(zeile);

      if Pos(#$0F, zeile) > 0 then
      begin
        PF[48].AsString := NaechstesFeld(zeile);
        PF[49].AsString := zeile;
      end
      else
        PF[48].AsString := zeile;
      Kanal[0].Post;
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');

    { Eheschliessungen (mrg) }
    while not Eof(ADatei) do
    begin
      Inc(laufNummer);
      AFortschritt(laufNummer);
      ReadLn(ADatei, zeile);
      if Eof(ADatei) then Break;
      if Pos(SicherungAdoptionen, zeile) > 0 then Break;
      if Pos(SicherungOrte, zeile) > 0 then Break;
      if Pos(SicherungQuellen, zeile) > 0 then Break;
      Kanal[1].Append;
      EF[0].AsInteger := StrToInt(NaechstesFeld(zeile));
      EF[1].AsInteger := StrToInt(NaechstesFeld(zeile));
      for i := 2 to 19 do
        EF[i].AsString := NaechstesFeld(zeile);
      { Quirk des Originals: Indj wird uebersprungen, Indm uebernimmt
        dessen Token; das letzte Token entfaellt. }
      EF[21].AsString := NaechstesFeld(zeile);
      Kanal[1].Post;
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');

    { Adoptionen (adop) }
    if Trim(zeile) = SicherungAdoptionen then
    begin
      ReadLn(ADatei, zeile);
      while (Trim(zeile) <> SicherungOrte) and
        (Trim(zeile) <> SicherungQuellen) do
      begin
        Inc(laufNummer);
        AFortschritt(laufNummer);
        Kanal[2].Append;
        AF[0].AsInteger := StrToInt(NaechstesFeld(zeile));
        zeile := Trim(zeile);
        AF[1].AsInteger := StrToInt(NaechstesFeld(zeile));
        zeile := Trim(zeile);
        AF[2].AsInteger := StrToInt(zeile);
        Kanal[2].Post;
        if Eof(ADatei) then Break;
        ReadLn(ADatei, zeile);
      end;
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');

    { Orte (ortv) }
    if Trim(zeile) = SicherungOrte then
    begin
      ReadLn(ADatei, zeile);
      while Trim(zeile) <> SicherungQuellen do
      begin
        Inc(laufNummer);
        AFortschritt(laufNummer);
        Kanal[3].Append;
        positionsIndex := 0;
        while Pos(#$0F, zeile) > 0 do
        begin
          OrtF[positionsIndex].AsString := NaechstesFeld(zeile);
          Inc(positionsIndex);
        end;
        if positionsIndex <= 12 then
          OrtF[positionsIndex].AsString := zeile;
        Kanal[3].Post;
        if Eof(ADatei) then Break;
        ReadLn(ADatei, zeile);
      end;
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');

    { Quellen (quellv) }
    if Trim(zeile) = SicherungQuellen then
    begin
      ReadLn(ADatei, zeile);
      while True do
      begin
        Inc(laufNummer);
        AFortschritt(laufNummer);
        Kanal[4].Append;
        positionsIndex := 0;
        while Pos(#$0F, zeile) > 0 do
        begin
          QF[positionsIndex].AsString := NaechstesFeld(zeile);
          Inc(positionsIndex);
        end;
        if positionsIndex <= 10 then
          QF[positionsIndex].AsString := zeile;
        Kanal[4].Post;
        if Eof(ADatei) then Break;
        ReadLn(ADatei, zeile);
      end;
    end;
    if Assigned(AStatus) then AStatus('Sich.einlesen');
  end;

begin
  RestoreTraceStart(ADateiname);
  RestoreTrace('WiederherstellenAusSicherung betreten');
  Ziel[0] := tblPersonen;
  Ziel[1] := tblEhen;
  Ziel[2] := tblAdoptionen;
  Ziel[3] := tblOrte;
  Ziel[4] := tblGedcomQuellenTitel;
  Ziel[5] := tblNummernReserve;
  for I := 0 to ZielAnzahl - 1 do
    Kanal[I] := nil;
  KanalAnzahl := 0;
  Gesperrte := TList.Create;
  IndexAnzahl := 0;
  FehlerText := '';
  OrtScanWarAktiv := False;
  try
    try
      { Der Orts-Scan haelt eigene, dynamisch erzeugte Tabellen und einen
        aktiven Timer. Waehrend des Index-Neuaufbaus im Hintergrundthread
        wuerde der Timer sonst beim ProcessMessages auf dieselben, dort
        exklusiv geoeffneten Tabellen zugreifen. }
      if FOrtScan <> nil then
      begin
        OrtScanWarAktiv := True;
        RestoreTrace('OrtsScan war aktiv, wird gestoppt');
        StoppeOrtsvorschlaege;
      end;
      RestoreTrace('OrtsScan-Status geklaert');

      { Alle offenen Tabellen und Abfragen schliessen, damit die
        Zieldateien exklusiv geoeffnet werden koennen. }
      SammleDatasets(Self);
      if Screen <> nil then
        for I := 0 to Screen.FormCount - 1 do
          SammleDatasets(Screen.Forms[I]);
      RestoreTrace('Datasets gesammelt: ' + IntToStr(Gesperrte.Count));
      for I := Gesperrte.Count - 1 downto 0 do
        TLeerlaufDataSet(Gesperrte[I]).Schliessen;
      RestoreTrace('UI-Datasets geschlossen');

      { Frueher leerte Datenlschen1 die Haupttabellen mit ihren
        DataSources. Die abgeleiteten Hilfstabellen werden jetzt ueber
        eigene, exklusiv geoeffnete Tabellenobjekte geleert. }
      try LeereHilfstabelle(tblFokoMitglieder); except end;
      try LeereHilfstabelle(tblGedcomQuellen); except end;
      try LeereHilfstabelle(tblNachnamen); except end;
      try LeereHilfstabelle(tblAusgabeZeilen); except end;
      try LeereHilfstabelle(tblGedcomHeader); except end;
      try LeereHilfstabelle(tblGedcomRepos); except end;
      try LeereHilfstabelle(tblBerufe); except end;
      RestoreTrace('Hilfstabellen geleert');

      { Separater Restore-Kanal ohne DataSources/Controls und ohne
        Master-Detail-Bindungen. }
      for I := 0 to ZielAnzahl - 1 do
      begin
        RestoreTrace('oeffne Kanal ' + IntToStr(I) + ': ' + Ziel[I].TableName);
        Kanal[I] := OeffneKanalTabelle(Ziel[I]);
        KanalAnzahl := I + 1;
      end;
      RestoreTrace('Kanal geoeffnet');

      for I := 0 to 49 do
        PF[I] := KanalFeld(Kanal[0], PersonenFeldNamen[I]);
      PFKommentar := KanalFeld(Kanal[0], 'Kommentar');
      for I := 0 to 21 do
        EF[I] := KanalFeld(Kanal[1], EhenFeldNamen[I]);
      for I := 0 to 2 do
        AF[I] := KanalFeld(Kanal[2], AdoptionFeldNamen[I]);
      for I := 0 to 12 do
        OrtF[I] := KanalFeld(Kanal[3], OrteFeldNamen[I]);
      for I := 0 to 10 do
        QF[I] := KanalFeld(Kanal[4], QuellenFeldNamen[I]);
      RF := KanalFeld(Kanal[5], 'Num');
      RestoreTrace('Felder zugeordnet');

      { Sekundaerindizes merken und entfernen: waehrend des Einlesens wird
        nur der Primaerschluessel gepflegt, danach werden alle Indizes in
        einem Durchgang neu aufgebaut. }
      for I := 0 to KanalAnzahl - 1 do
      begin
        if Kanal[I].IndexDefs = nil then Continue;
        Kanal[I].IndexDefs.Update;
        for J := 0 to Kanal[I].IndexDefs.Count - 1 do
        begin
          Def := Kanal[I].IndexDefs[J];
          if ixPrimary in Def.Options then Continue;
          SetLength(Indizes, IndexAnzahl + 1);
          Indizes[IndexAnzahl].Tabelle := Kanal[I];
          Indizes[IndexAnzahl].TabellenNr := I;
          Indizes[IndexAnzahl].Name := Def.Name;
          Indizes[IndexAnzahl].Felder := Def.Fields;
          Indizes[IndexAnzahl].Optionen := Def.Options;
          Indizes[IndexAnzahl].DescFields := Def.DescFields;
          Indizes[IndexAnzahl].Entfernt := False;
          Indizes[IndexAnzahl].WiederAngelegt := False;
          Inc(IndexAnzahl);
        end;
      end;
      RestoreTrace('Indizes gesammelt: ' + IntToStr(IndexAnzahl));
      for I := 0 to IndexAnzahl - 1 do
      begin
        Indizes[I].Tabelle.DeleteIndex(Indizes[I].Name);
        Indizes[I].Entfernt := True;
      end;
      RestoreTrace('Indizes entfernt');

      { Paradox-Truncate (DbiEmptyTable) ueber den Kanal: leert die
        Zieldateien schnell und ohne UI-/DataSource-Beteiligung. }
      for I := 0 to KanalAnzahl - 1 do
        Kanal[I].EmptyTable;
      RestoreTrace('Kanal geleert');

      BeginneSicherungsWiederherstellung;
      try
        AssignFile(F, ADateiname);
        Reset(F);
        RestoreTrace('Lesen start');
        try
          LeseKanal(F);
        finally
          CloseFile(F);
        end;
        RestoreTrace('Lesen fertig');
      finally
        BeendeSicherungsWiederherstellung;
      end;

    except
      on E: Exception do
        FehlerText := E.ClassName + ': ' + E.Message;
    end;

    try
      BaueIndizesImHintergrund;
    except
      on E: Exception do
        if FehlerText = '' then
          FehlerText := E.ClassName + ': ' + E.Message;
    end;
  finally
    try
      RestoreTrace('finally betreten, FehlerText=' + FehlerText);
      { Letzte Absicherung: noch fehlende Indizes synchron nachholen. }
      try
        HatJobs := False;
        for I := 0 to IndexAnzahl - 1 do
          if Indizes[I].Entfernt and not Indizes[I].WiederAngelegt then
          begin
            HatJobs := True;
            Break;
          end;
        if HatJobs and (KanalAnzahl > 0) then
        begin
          OeffneKanalTabellen;
          StelleIndizesWiederHer;
        end;
      except
        on E: Exception do
          if FehlerText = '' then
            FehlerText := E.ClassName + ': ' + E.Message;
      end;

      for I := KanalAnzahl - 1 downto 0 do
        if Kanal[I] <> nil then
          try
            if Kanal[I].Active then
            begin
              if Kanal[I].State in [dsEdit, dsInsert] then
                Kanal[I].Cancel;
              Kanal[I].Close;
            end;
          except
            on E: Exception do
              if FehlerText = '' then
                FehlerText := E.ClassName + ': ' + E.Message;
          end;
      for I := 0 to ZielAnzahl - 1 do
        FreeAndNil(Kanal[I]);

      for I := 0 to Gesperrte.Count - 1 do
        try
          TLeerlaufDataSet(Gesperrte[I]).Oeffnen;
        except
          on E: Exception do
            if FehlerText = '' then
              FehlerText := E.ClassName + ': ' + E.Message;
        end;

      { Nach der Wiederherstellung sind alte Bearbeitungsstaende der
        UI-Zieldatensaetze ungueltig; sie werden im Browse-Modus geoeffnet. }
      for I := 0 to ZielAnzahl - 1 do
        if Ziel[I].Active and (Ziel[I].State in [dsEdit, dsInsert]) then
          try
            Ziel[I].Cancel;
          except
          end;

      RestoreTrace('UI-Datasets wieder geoeffnet');
      if OrtScanWarAktiv then
        try
          StarteOrtsvorschlaege;
        except
        end;
      RestoreTrace('Restore abgeschlossen');
    finally
      for I := 0 to Gesperrte.Count - 1 do
        TObject(Gesperrte[I]).Free;
      Gesperrte.Free;
    end;
  end;

  if FehlerText <> '' then
    raise Exception.Create(FehlerText);
end;

procedure TDataModule2.SchreibeSicherungsPersonen(
  ASchreiber: TSicherungsSchreiber; var ALaufnummer: Integer;
  AFortschritt: TListenFortschritt;
  AVorbereiten: TSicherungsKommentarVorbereiten;
  AKommentar: TSicherungsKommentarZeilen);
var
  i: Integer;
  KommentarZeilen: TStrings;
begin
  while not tblPersonen.Eof do
  begin
    if tblPersonenNummer.AsInteger > 0 then
    begin
      AFortschritt(ALaufnummer);
      ASchreiber.Schreibe(IntToStr(tblPersonenNummer.AsInteger));
      ASchreiber.SchreibeFeld(IntToStr(tblPersonenVater.AsInteger));
      ASchreiber.SchreibeFeld(IntToStr(tblPersonenMutter.AsInteger));
      ASchreiber.SchreibeFeld(tblPersonenName.AsString);
      ASchreiber.SchreibeFeld(tblPersonenVornamen.AsString);
      ASchreiber.SchreibeFeld(tblPersonenGeschlecht.AsString);
      ASchreiber.SchreibeFeld(tblPersonenReligion.AsString);
      ASchreiber.SchreibeFeld(tblPersonenBeruf.AsString);
      ASchreiber.SchreibeFeld(tblPersonenGebtag.AsString);
      ASchreiber.SchreibeFeld(tblPersonenGebmonat.AsString);
      ASchreiber.SchreibeFeld(tblPersonenGebjahr.AsString);
      ASchreiber.SchreibeFeld(tblPersonenGebort.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTauftag.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTaufmonat.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTaufjahr.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTaufort.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTaufpat.AsString);
      ASchreiber.SchreibeFeld(tblPersonenLebensort.AsString);
      ASchreiber.SchreibeFeld(tblPersonenSttag.AsString);
      ASchreiber.SchreibeFeld(tblPersonenStmonat.AsString);
      ASchreiber.SchreibeFeld(tblPersonenStjahr.AsString);
      ASchreiber.SchreibeFeld(tblPersonenStort.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTodesurs.AsString);
      ASchreiber.SchreibeFeld(tblPersonenBegtag.AsString);
      ASchreiber.SchreibeFeld(tblPersonenBegmonat.AsString);
      ASchreiber.SchreibeFeld(tblPersonenBegjahr.AsString);
      ASchreiber.SchreibeFeld(tblPersonenBegort.AsString);
      if Trim(tblPersonenQuelleg.AsString) = '' then
        ASchreiber.SchreibeFeld('')
      else
        ASchreiber.SchreibeFeld(tblPersonenQuelleg.AsString);
      if Trim(tblPersonenQuellet.AsString) = '' then
        ASchreiber.SchreibeFeld('')
      else
        ASchreiber.SchreibeFeld(tblPersonenQuellet.AsString);
      if Trim(tblPersonenQuelles.AsString) = '' then
        ASchreiber.SchreibeFeld('')
      else
        ASchreiber.SchreibeFeld(tblPersonenQuelles.AsString);
      if Trim(tblPersonenQuelleb.AsString) = '' then
        ASchreiber.SchreibeFeld('')
      else
        ASchreiber.SchreibeFeld(tblPersonenQuelleb.AsString);
      AVorbereiten;
      if Trim(tblPersonenKommentar.AsString) <> '' then
      begin
        ASchreiber.SchreibeFeld('');
        ASchreiber.SchreibeZeichen(#$10);
        KommentarZeilen := AKommentar;
        for i := 0 to KommentarZeilen.Count - 1 do
        begin
          ASchreiber.Schreibe(KommentarZeilen[i]);
          ASchreiber.SchreibeZeichen(#$10);
        end;
      end;
      ASchreiber.SchreibeFeld(tblPersonenLebt.AsString);
      ASchreiber.SchreibeFeld(tblPersonenNamex.AsString);
      ASchreiber.SchreibeFeld(tblPersonenIDNR.AsString);
      ASchreiber.SchreibeFeld(tblPersonenKistat.AsString);
      ASchreiber.SchreibeFeld(tblPersonenHausname.AsString);
      ASchreiber.SchreibeFeld(tblPersonenAdr1.AsString);
      ASchreiber.SchreibeFeld(tblPersonenAdr2.AsString);
      ASchreiber.SchreibeFeld(tblPersonenPLZ.AsString);
      ASchreiber.SchreibeFeld(tblPersonenOrt.AsString);
      ASchreiber.SchreibeFeld(tblPersonenAdrzus.AsString);
      ASchreiber.SchreibeFeld(tblPersonenIndj.AsString);
      ASchreiber.SchreibeFeld(tblPersonenIndm.AsString);
      ASchreiber.SchreibeFeld(tblPersonenIndt.AsString);
      ASchreiber.SchreibeFeld(tblPersonenAlter.AsString);
      ASchreiber.SchreibeFeld(tblPersonenTel.AsString);
      ASchreiber.SchreibeFeld(tblPersonenEma.AsString);
      ASchreiber.SchreibeFeld(tblPersonenUr.AsString);
      ASchreiber.SchreibeFeld(tblPersonenQuelle.AsString);
      if Trim(tblPersonenRufname.AsString) = '' then
        ASchreiber.SchreibeFeldZeile('')
      else
        ASchreiber.SchreibeFeldZeile(tblPersonenRufname.AsString);
    end;
    tblPersonen.Next;
    Inc(ALaufnummer);
  end;
end;

procedure TDataModule2.SchreibeSicherungsNachtabellen(
  ASchreiber: TSicherungsSchreiber; var ALaufnummer: Integer;
  AFortschritt: TListenFortschritt);
begin
  tblEhen4.Open;
  tblEhen4.IndexName := DSIndexNummer;
  tblEhen4.First;
  ASchreiber.SchreibeZeile(SicherungEhen);
  while not tblEhen4.Eof do
  begin
    AFortschritt(ALaufnummer);
    ASchreiber.Schreibe(IntToStr(tblEhen4Nummer.AsInteger));
    ASchreiber.SchreibeFeld(IntToStr(tblEhen4Epnum.AsInteger));
    ASchreiber.SchreibeFeld(tblEhen4Htag.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Hmonat.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Hjahr.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Hort.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Trauz.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Satag.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Samonat.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Sajahr.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Saort.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Satrauz.AsString);
    if tblEhen4Verbind.AsString = 'Eheschlie' + #223 + 'ung' then
      ASchreiber.SchreibeFeld('Eheschliessung')
    else
      ASchreiber.SchreibeFeld(tblEhen4Verbind.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Schtag.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Schmonat.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Schjahr.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Schort.AsString);
    if Trim(tblEhen4Hqu.AsString) = '' then
      ASchreiber.SchreibeFeld('')
    else
      ASchreiber.SchreibeFeld(tblEhen4Hqu.AsString);
    if Trim(tblEhen4Saqu.AsString) = '' then
      ASchreiber.SchreibeFeld('')
    else
      ASchreiber.SchreibeFeld(tblEhen4Saqu.AsString);
    if Trim(tblEhen4Schqu.AsString) = '' then
      ASchreiber.SchreibeFeld('')
    else
      ASchreiber.SchreibeFeld(tblEhen4Schqu.AsString);
    ASchreiber.SchreibeFeld(tblEhen4Indj.AsString);
    ASchreiber.SchreibeFeldZeile(tblEhen4Indm.AsString);
    tblEhen4.Next;
    if tblEhen4.Eof then Break;
    Inc(ALaufnummer);
  end;

  tblAdoptionen.Open;
  ASchreiber.SchreibeZeile(SicherungAdoptionen);
  if tblAdoptionen.RecordCount > 0 then
  begin
    tblAdoptionen.IndexName := '';
    tblAdoptionen.First;
    while not tblAdoptionen.Eof do
    begin
      AFortschritt(ALaufnummer);
      ASchreiber.Schreibe(IntToStr(tblAdoptionenNummer.AsInteger));
      ASchreiber.SchreibeFeld(IntToStr(tblAdoptionenAv.AsInteger));
      ASchreiber.SchreibeFeldZeile(IntToStr(tblAdoptionenAm.AsInteger));
      tblAdoptionen.Next;
      Inc(ALaufnummer);
    end;
  end;

  tblOrte.Open;
  ASchreiber.SchreibeZeile(SicherungOrte);
  if tblOrte.RecordCount > 0 then
  begin
    tblOrte.IndexName := '';
    tblOrte.First;
    while not tblOrte.Eof do
    begin
      AFortschritt(ALaufnummer);
      ASchreiber.Schreibe(tblOrteOrt.AsString);
      ASchreiber.SchreibeFeld(tblOrtePLZ.AsString);
      ASchreiber.SchreibeFeld(tblOrteLand.AsString);
      ASchreiber.SchreibeFeld(tblOrteRegBez.AsString);
      ASchreiber.SchreibeFeld(tblOrteGov.AsString);
      ASchreiber.SchreibeFeld(tblOrteBland.AsString);
      ASchreiber.SchreibeFeld(tblOrteGde.AsString);
      ASchreiber.SchreibeFeld(tblOrtePfr.AsString);
      ASchreiber.SchreibeFeld(tblOrteLkr.AsString);
      ASchreiber.SchreibeFeld(tblOrteAbk.AsString);
      ASchreiber.SchreibeFeld(tblOrteLg.AsString);
      ASchreiber.SchreibeFeld(tblOrteBg.AsString);
      ASchreiber.SchreibeFeldZeile(tblOrteMaid.AsString);
      tblOrte.Next;
      Inc(ALaufnummer);
    end;
  end;

  tblGedcomQuellenTitel.Open;
  ASchreiber.SchreibeZeile(SicherungQuellen);
  if tblGedcomQuellenTitel.RecordCount > 0 then
  begin
    tblGedcomQuellenTitel.IndexName := '';
    tblGedcomQuellenTitel.First;
    while not tblGedcomQuellenTitel.Eof do
    begin
      AFortschritt(ALaufnummer);
      ASchreiber.Schreibe(tblGedcomQuellenTitelTitel.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelAbk.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelEreig.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelVon.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelBis.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelStandort.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelPubl.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelRep.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelBem.AsString);
      ASchreiber.SchreibeFeld(tblGedcomQuellenTitelBestand.AsString);
      ASchreiber.SchreibeFeldZeile(tblGedcomQuellenTitelMed.AsString);
      tblGedcomQuellenTitel.Next;
      Inc(ALaufnummer);
    end;
  end;
end;

procedure TDataModule2.SchreibeSicherungsPersonen(var ADatei: TextFile;
  var ALaufnummer: Integer; AFortschritt: TListenFortschritt;
  AVorbereiten: TSicherungsKommentarVorbereiten;
  AKommentar: TSicherungsKommentarZeilen);
var
  i: Integer;
  KommentarZeilen: TStrings;
begin
      // Schleife ueber alle Personensaetze
      while not tblPersonen.Eof do
      begin
        if tblPersonenNummer.AsInteger > 0 then
        begin
          AFortschritt(ALaufnummer);
          Write(ADatei, IntToStr(tblPersonenNummer.AsInteger));
          Write(ADatei, #$0F + IntToStr(tblPersonenVater.AsInteger));
          Write(ADatei, #$0F + IntToStr(tblPersonenMutter.AsInteger));
          Write(ADatei, #$0F + tblPersonenName.AsString);
          Write(ADatei, #$0F + tblPersonenVornamen.AsString);
          Write(ADatei, #$0F + tblPersonenGeschlecht.AsString);
          Write(ADatei, #$0F + tblPersonenReligion.AsString);
          Write(ADatei, #$0F + tblPersonenBeruf.AsString);
          Write(ADatei, #$0F + tblPersonenGebtag.AsString);
          Write(ADatei, #$0F + tblPersonenGebmonat.AsString);
          Write(ADatei, #$0F + tblPersonenGebjahr.AsString);
          Write(ADatei, #$0F + tblPersonenGebort.AsString);
          Write(ADatei, #$0F + tblPersonenTauftag.AsString);
          Write(ADatei, #$0F + tblPersonenTaufmonat.AsString);
          Write(ADatei, #$0F + tblPersonenTaufjahr.AsString);
          Write(ADatei, #$0F + tblPersonenTaufort.AsString);
          Write(ADatei, #$0F + tblPersonenTaufpat.AsString);
          Write(ADatei, #$0F + tblPersonenLebensort.AsString);
          Write(ADatei, #$0F + tblPersonenSttag.AsString);
          Write(ADatei, #$0F + tblPersonenStmonat.AsString);
          Write(ADatei, #$0F + tblPersonenStjahr.AsString);
          Write(ADatei, #$0F + tblPersonenStort.AsString);
          Write(ADatei, #$0F + tblPersonenTodesurs.AsString);
          Write(ADatei, #$0F + tblPersonenBegtag.AsString);
          Write(ADatei, #$0F + tblPersonenBegmonat.AsString);
          Write(ADatei, #$0F + tblPersonenBegjahr.AsString);
          Write(ADatei, #$0F + tblPersonenBegort.AsString);
          if Trim(tblPersonenQuelleg.AsString) = '' then
            Write(ADatei, #$0F)
          else
            Write(ADatei, #$0F + tblPersonenQuelleg.AsString);
          if Trim(tblPersonenQuellet.AsString) = '' then
            Write(ADatei, #$0F)
          else
            Write(ADatei, #$0F + tblPersonenQuellet.AsString);
          if Trim(tblPersonenQuelles.AsString) = '' then
            Write(ADatei, #$0F)
          else
            Write(ADatei, #$0F + tblPersonenQuelles.AsString);
          if Trim(tblPersonenQuelleb.AsString) = '' then
            Write(ADatei, #$0F)
          else
            Write(ADatei, #$0F + tblPersonenQuelleb.AsString);
          AVorbereiten;
          if Trim(tblPersonenKommentar.AsString) <> '' then
          begin
            Write(ADatei, #$0F#$10);
            KommentarZeilen := AKommentar;
            for i := 0 to KommentarZeilen.Count - 1 do
              Write(ADatei, KommentarZeilen[i] + #$10);
          end;
          Write(ADatei, #$0F + tblPersonenLebt.AsString);
          Write(ADatei, #$0F + tblPersonenNamex.AsString);
          Write(ADatei, #$0F + tblPersonenIDNR.AsString);
          Write(ADatei, #$0F + tblPersonenKistat.AsString);
          Write(ADatei, #$0F + tblPersonenHausname.AsString);
          Write(ADatei, #$0F + tblPersonenAdr1.AsString);
          Write(ADatei, #$0F + tblPersonenAdr2.AsString);
          Write(ADatei, #$0F + tblPersonenPLZ.AsString);
          Write(ADatei, #$0F + tblPersonenOrt.AsString);
          Write(ADatei, #$0F + tblPersonenAdrzus.AsString);
          Write(ADatei, #$0F + tblPersonenIndj.AsString);
          Write(ADatei, #$0F + tblPersonenIndm.AsString);
          Write(ADatei, #$0F + tblPersonenIndt.AsString);
          Write(ADatei, #$0F + tblPersonenAlter.AsString);
          Write(ADatei, #$0F + tblPersonenTel.AsString);
          Write(ADatei, #$0F + tblPersonenEma.AsString);
          Write(ADatei, #$0F + tblPersonenUr.AsString);
          Write(ADatei, #$0F + tblPersonenQuelle.AsString);
          if Trim(tblPersonenRufname.AsString) = '' then
            WriteLn(ADatei, #$0F)
          else
            WriteLn(ADatei, #$0F + tblPersonenRufname.AsString);
        end;
        tblPersonen.Next;
        Inc(ALaufnummer);
      end;

end;

procedure TDataModule2.SchreibeSicherungsNachtabellen(var ADatei: TextFile;
  var ALaufnummer: Integer; AFortschritt: TListenFortschritt);
begin
      // Eheschliessungen (mrg)
      tblEhen4.Open;
      tblEhen4.IndexName := DSIndexNummer;
      tblEhen4.First;
      WriteLn(ADatei, SicherungEhen);
      while not tblEhen4.Eof do
      begin
        AFortschritt(ALaufnummer);
        Write(ADatei, IntToStr(tblEhen4Nummer.AsInteger));
        Write(ADatei, #$0F + IntToStr(tblEhen4Epnum.AsInteger));
        Write(ADatei, #$0F + tblEhen4Htag.AsString);
        Write(ADatei, #$0F + tblEhen4Hmonat.AsString);
        Write(ADatei, #$0F + tblEhen4Hjahr.AsString);
        Write(ADatei, #$0F + tblEhen4Hort.AsString);
        Write(ADatei, #$0F + tblEhen4Trauz.AsString);
        Write(ADatei, #$0F + tblEhen4Satag.AsString);
        Write(ADatei, #$0F + tblEhen4Samonat.AsString);
        Write(ADatei, #$0F + tblEhen4Sajahr.AsString);
        Write(ADatei, #$0F + tblEhen4Saort.AsString);
        Write(ADatei, #$0F + tblEhen4Satrauz.AsString);
        if tblEhen4Verbind.AsString = 'Eheschlie' + #223 + 'ung' then
          Write(ADatei, #$0F + 'Eheschliessung')
        else
          Write(ADatei, #$0F + tblEhen4Verbind.AsString);
        Write(ADatei, #$0F + tblEhen4Schtag.AsString);
        Write(ADatei, #$0F + tblEhen4Schmonat.AsString);
        Write(ADatei, #$0F + tblEhen4Schjahr.AsString);
        Write(ADatei, #$0F + tblEhen4Schort.AsString);
        if Trim(tblEhen4Hqu.AsString) = '' then
          Write(ADatei, #$0F)
        else
          Write(ADatei, #$0F + tblEhen4Hqu.AsString);
        if Trim(tblEhen4Saqu.AsString) = '' then
          Write(ADatei, #$0F)
        else
          Write(ADatei, #$0F + tblEhen4Saqu.AsString);
        if Trim(tblEhen4Schqu.AsString) = '' then
          Write(ADatei, #$0F)
        else
          Write(ADatei, #$0F + tblEhen4Schqu.AsString);
        Write(ADatei, #$0F + tblEhen4Indj.AsString);
        WriteLn(ADatei, #$0F + tblEhen4Indm.AsString);
        tblEhen4.Next;
        if tblEhen4.Eof then Break;
        Inc(ALaufnummer);
      end;

      // Adoptionen (adop)
      tblAdoptionen.Open;
      WriteLn(ADatei, SicherungAdoptionen);
      if tblAdoptionen.RecordCount > 0 then
      begin
        tblAdoptionen.IndexName := '';
        tblAdoptionen.First;
        while not tblAdoptionen.Eof do
        begin
          AFortschritt(ALaufnummer);
          Write(ADatei, IntToStr(tblAdoptionenNummer.AsInteger));
          Write(ADatei, #$0F + IntToStr(tblAdoptionenAv.AsInteger));
          WriteLn(ADatei, #$0F + IntToStr(tblAdoptionenAm.AsInteger));
          tblAdoptionen.Next;
          Inc(ALaufnummer);
        end;
      end;

      // Orte (ortv)
      tblOrte.Open;
      WriteLn(ADatei, SicherungOrte);
      if tblOrte.RecordCount > 0 then
      begin
        tblOrte.IndexName := '';
        tblOrte.First;
        while not tblOrte.Eof do
        begin
          AFortschritt(ALaufnummer);
          Write(ADatei, tblOrteOrt.AsString);
          Write(ADatei, #$0F + tblOrtePLZ.AsString);
          Write(ADatei, #$0F + tblOrteLand.AsString);
          Write(ADatei, #$0F + tblOrteRegBez.AsString);
          Write(ADatei, #$0F + tblOrteGov.AsString);
          Write(ADatei, #$0F + tblOrteBland.AsString);
          Write(ADatei, #$0F + tblOrteGde.AsString);
          Write(ADatei, #$0F + tblOrtePfr.AsString);
          Write(ADatei, #$0F + tblOrteLkr.AsString);
          Write(ADatei, #$0F + tblOrteAbk.AsString);
          Write(ADatei, #$0F + tblOrteLg.AsString);
          Write(ADatei, #$0F + tblOrteBg.AsString);
          WriteLn(ADatei, #$0F + tblOrteMaid.AsString);
          tblOrte.Next;
          Inc(ALaufnummer);
        end;
      end;

      // Quellen (quellv)
      tblGedcomQuellenTitel.Open;
      WriteLn(ADatei, SicherungQuellen);
      if tblGedcomQuellenTitel.RecordCount > 0 then
      begin
        tblGedcomQuellenTitel.IndexName := '';
        tblGedcomQuellenTitel.First;
        while not tblGedcomQuellenTitel.Eof do
        begin
          AFortschritt(ALaufnummer);
          Write(ADatei, tblGedcomQuellenTitelTitel.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelAbk.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelEreig.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelVon.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelBis.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelStandort.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelPubl.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelRep.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelBem.AsString);
          Write(ADatei, #$0F + tblGedcomQuellenTitelBestand.AsString);
          WriteLn(ADatei, #$0F + tblGedcomQuellenTitelMed.AsString);
          tblGedcomQuellenTitel.Next;
          Inc(ALaufnummer);
        end;
      end;
end;

function TDataModule2.LeseVorfahrentitelDaten: TVorfahrentitelDaten;
begin
  Result.Religion := tblPersonenReligion.AsString;
  Result.Geburtsjahr := tblPersonenGebjahr.AsString;
  Result.Sterbejahr := tblPersonenStjahr.AsString;
end;

function TDataModule2.LesePersonenbezug: TPersonenBezug;
begin
  Result.Nummer := tblPersonenNummer.AsInteger;
  Result.Geschlecht := tblPersonenGeschlecht.AsString;
  Result.VaterNummer := tblPersonenVater.AsInteger;
  Result.MutterNummer := tblPersonenMutter.AsInteger;
end;

function TDataModule2.LesePlausibilitaetsGrunddaten: TPlausibilitaetsGrunddaten;
begin
  Result.Name := tblPersonenName.AsString;
  Result.Vornamen := tblPersonenVornamen.AsString;
  Result.Geburtsort := tblPersonenGebort.AsString;
  Result.Taufort := tblPersonenTaufort.AsString;
  Result.Sterbeort := tblPersonenStort.AsString;
  Result.Bestattungsort := tblPersonenBegort.AsString;
  Result.Geschlecht := tblPersonenGeschlecht.AsString;
  Result.Rufname := tblPersonenRufname.AsString;
end;

procedure TDataModule2.LeseVerwandteAusKette(const AKette: string;
  AStartnummer: Integer; AFilter: TVerwandtenFilter;
  AEmpfaenger: TVerwandtenEmpfaenger);
var
  I, Anzahl, Nummer: Integer;
begin
  tblPersonen6.IndexName := '';
  Anzahl := Round(Length(AKette) / 7);
  for I := 1 to Anzahl do
  begin
    Nummer := StrToInt(Copy(AKette, (I - 1) * 7 + 1, 6));
    tblPersonen6.FindKey([Nummer]);
    case AFilter of
      vfNeffen:
        if (tblPersonen6Mutter.AsInteger <> AStartnummer) and
           (tblPersonen6Vater.AsInteger <> AStartnummer) and
           (UpperCase(tblPersonen6Geschlecht.AsString) = 'M') then
          AEmpfaenger(LeseVerwandtenPerson);
      vfNichten:
        if UpperCase(tblPersonen6Geschlecht.AsString) = 'W' then
          AEmpfaenger(LeseVerwandtenPerson);
      vfAlle:
        AEmpfaenger(LeseVerwandtenPerson);
    end;
  end;
end;

procedure TDataModule2.PositioniereVerwandtenPerson(ANummer: Integer);
begin
  tblPersonen6.IndexName := '';
  tblPersonen6.FindKey([ANummer]);
end;

function TDataModule2.LeseVerwandtenPerson: TVerwandtenPerson;
begin
  Result.Nummer := tblPersonen6Nummer.AsInteger;
  Result.Name := tblPersonen6Name.AsString;
  Result.Vornamen := tblPersonen6Vornamen.AsString;
  Result.Namex := tblPersonen6Namex.AsString;
  Result.Beruf := tblPersonen6Beruf.AsString;
  Result.Lebensort := tblPersonen6Lebensort.AsString;
  Result.Gebort := tblPersonen6Gebort.AsString;
  Result.Stort := tblPersonen6Stort.AsString;
  Result.Gebjahr := tblPersonen6Gebjahr.AsString;
  Result.Taufjahr := tblPersonen6Taufjahr.AsString;
  Result.Sterbejahr := tblPersonen6Stjahr.AsString;
  Result.Begjahr := tblPersonen6Begjahr.AsString;
end;

procedure TDataModule2.LeseTantenUndOnkel(const AMaenner, AFrauen: string;
  AMaennlicheListe: Boolean; AEmpfaenger: TVerwandtenEmpfaenger);
var
  I, Anzahl, Nummer: Integer;
  HauptKette, ZielGeschlecht, PartnerGeschlecht: string;
  BuchMarke: TBookmark;

  procedure PartnerAusgeben;
  begin
    if tblEhen2.FindKey([tblPersonen6Nummer.AsInteger]) then
    begin
      BuchMarke := TBookmark(PChar(tblPersonen6.Bookmark));
      while tblEhen2Nummer.AsInteger = tblPersonen6Nummer.AsInteger do
      begin
        tblPersonen6.FindKey([tblEhen2Epnum.AsInteger]);
        AEmpfaenger(LeseVerwandtenPerson);
        tblEhen2.Next;
        if tblEhen2.Eof then Break;
        tblPersonen6.GotoBookmark(BuchMarke);
      end;
    end;
  end;
begin
  if AMaennlicheListe then
  begin
    HauptKette := AMaenner;
    ZielGeschlecht := 'M';
    PartnerGeschlecht := 'W';
  end
  else
  begin
    HauptKette := AFrauen;
    ZielGeschlecht := 'W';
    PartnerGeschlecht := 'M';
  end;
  tblPersonen6.IndexName := '';
  Anzahl := Round(Length(HauptKette) / 7);
  for I := 1 to Anzahl do
  begin
    if Copy(HauptKette, (I - 1) * 7 + 7, 1) = '#' then Continue;
    Nummer := StrToInt(Copy(HauptKette, (I - 1) * 7 + 1, 6));
    tblPersonen6.FindKey([Nummer]);
    if UpperCase(tblPersonen6Geschlecht.AsString) = ZielGeschlecht then
      AEmpfaenger(LeseVerwandtenPerson);
    tblEhen2.IndexName := DSIndexNummer;
    if UpperCase(tblPersonen6Geschlecht.AsString) = PartnerGeschlecht then
      PartnerAusgeben;
  end;
  if AMaennlicheListe then
  begin
    tblPersonen6.IndexName := '';
    Anzahl := Round(Length(AFrauen) / 7);
    for I := 1 to Anzahl do
    begin
      Nummer := StrToInt(Copy(AFrauen, (I - 1) * 7 + 1, 6));
      tblPersonen6.FindKey([Nummer]);
      tblEhen2.IndexName := DSIndexNummer;
      PartnerAusgeben;
    end;
  end;
end;

procedure TDataModule2.LeseVerwandteFuerNichtenNeffen(AStartnummer, AVater,
  AMutter: Integer; AMaennlicheListe: Boolean;
  AEmpfaenger: TVerwandtschaftsKetteEmpfaenger);
var
  Partner, Elternteil: Integer;
begin
  tblPersonen6.IndexName := DSIndexVater;
  tblPersonen6.First;
  if AVater > 0 then
  begin
    tblPersonen6.FindKey([AVater]);
    while tblPersonen6Vater.AsInteger = AVater do
    begin
      if tblPersonen6Nummer.AsInteger <> AStartnummer then
        AEmpfaenger(tblPersonen6Nummer.AsInteger, False);
      tblPersonen6.Next;
      if tblPersonen6.Eof then Break;
    end;
  end;
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;
  if tblEhen2.FindKey([AVater]) then
    while tblEhen2Nummer.AsInteger = AVater do
    begin
      if tblEhen2Epnum.AsInteger <> AMutter then
      begin
        tblPersonen6.IndexName := DSIndexMutter;
        tblPersonen6.First;
        tblPersonen6.FindKey([tblEhen2Epnum.AsInteger]);
        while tblPersonen6Vater.AsInteger = tblEhen2Epnum.AsInteger do
        begin
          if tblPersonen6Nummer.AsInteger <> AStartnummer then
            AEmpfaenger(tblPersonen6Nummer.AsInteger, False);
          tblPersonen6.Next;
          if tblPersonen6.Eof then Break;
        end;
      end;
      tblEhen2.Next;
      if tblEhen2.Eof then Break;
    end;
  tblEhen2.IndexName := DSIndexNummer;
  tblEhen2.First;
  if tblEhen2.FindKey([AStartnummer]) then
    while tblEhen2Nummer.AsInteger = AStartnummer do
    begin
      if tblEhen2Epnum.AsInteger > 0 then
      begin
        Partner := tblEhen2Epnum.AsInteger;
        tblPersonen6.IndexName := '';
        tblPersonen6.First;
        tblPersonen6.FindKey([Partner]);
        if tblPersonen6Vater.AsInteger > 0 then
        begin
          Elternteil := tblPersonen6Vater.AsInteger;
          tblPersonen6.IndexName := DSIndexVater;
          tblPersonen6.First;
          tblPersonen6.FindKey([Elternteil]);
          while tblPersonen6Vater.AsInteger = Elternteil do
          begin
            if (not AMaennlicheListe or
                (tblPersonen6Mutter.AsInteger <> AStartnummer)) and
               (tblPersonen6Nummer.AsInteger <> Partner) then
              AEmpfaenger(tblPersonen6Nummer.AsInteger, True);
            tblPersonen6.Next;
            if tblPersonen6.Eof then Break;
          end;
        end;
        tblPersonen6.IndexName := '';
        tblPersonen6.First;
        tblPersonen6.FindKey([Partner]);
        if tblPersonen6Mutter.AsInteger > 0 then
        begin
          Elternteil := tblPersonen6Mutter.AsInteger;
          tblPersonen6.IndexName := DSIndexMutter;
          tblPersonen6.First;
          tblPersonen6.FindKey([Elternteil]);
          while (AMaennlicheListe and (tblPersonen6Mutter.AsInteger = Elternteil)) or
                (not AMaennlicheListe and (tblPersonen6Vater.AsInteger = Elternteil)) do
          begin
            if not AMaennlicheListe or
               (tblPersonen6Vater.AsInteger <> AStartnummer) then
              AEmpfaenger(tblPersonen6Nummer.AsInteger, True);
            tblPersonen6.Next;
            if tblPersonen6.Eof then Break;
          end;
        end;
      end;
      tblEhen2.Next;
      if tblEhen2.Eof then Break;
    end;
end;

procedure TDataModule2.LeseNichtenNeffen(const AVerwandte: string;
  AStartnummer: Integer; ANurMaennlich: Boolean;
  AEmpfaenger: TVerwandtschaftsKetteEmpfaenger);
var
  I, Anzahl, Nummer: Integer;
  Geschlecht: string;
begin
  if Trim(AVerwandte) = '' then Exit;
  Anzahl := Round(Length(AVerwandte) / 7);
  tblPersonen6.IndexName := '';
  for I := 1 to Anzahl do
  begin
    Nummer := StrToInt(Copy(AVerwandte, (I - 1) * 7 + 1, 6));
    tblPersonen6.FindKey([Nummer]);
    Geschlecht := UpperCase(tblPersonen6Geschlecht.AsString);
    if (Geschlecht <> 'M') and (Geschlecht <> 'W') then Continue;
    if Geschlecht = 'M' then tblPersonen6.IndexName := DSIndexVater
    else tblPersonen6.IndexName := DSIndexMutter;
    tblPersonen6.First;
    tblPersonen6.FindKey([Nummer]);
    while tblPersonen6Vater.AsInteger = Nummer do
    begin
      if (tblPersonen6Nummer.AsInteger <> AStartnummer) and
         (not ANurMaennlich or
          (UpperCase(tblPersonen6Geschlecht.AsString) = 'M')) then
        AEmpfaenger(tblPersonen6Nummer.AsInteger, True);
      tblPersonen6.Next;
      if tblPersonen6.Eof then Break;
    end;
  end;
end;

procedure TDataModule2.LeseCousinen(const AVaterKette, AMutterKette,
  AGeschlecht: string; AEmpfaenger: TVerwandtschaftsKetteEmpfaenger);
  procedure Scanne(const AKette: string; AVater: Boolean);
  var
    I, Anzahl, Nummer: Integer;
  begin
    if AVater then tblPersonen6.IndexName := DSIndexVater
    else tblPersonen6.IndexName := DSIndexMutter;
    tblPersonen6.First;
    Anzahl := Round(Length(AKette) / 7);
    for I := 1 to Anzahl do
    begin
      Nummer := StrToInt(Copy(AKette, (I - 1) * 7 + 1, 6));
      tblPersonen6.FindKey([Nummer]);
      while (AVater and (tblPersonen6Vater.AsInteger = Nummer)) or
        (not AVater and (tblPersonen6Mutter.AsInteger = Nummer)) do
      begin
        if UpperCase(tblPersonen6Geschlecht.AsString) = AGeschlecht then
          AEmpfaenger(tblPersonen6Nummer.AsInteger, True);
        tblPersonen6.Next;
        if tblPersonen6.Eof then Break;
      end;
    end;
  end;
begin
  Scanne(AVaterKette, True);
  Scanne(AMutterKette, False);
end;

procedure TDataModule2.BereitePlausibilitaetslaufVor;
begin
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;
  tblPersonen.Open;
  tblPersonen.IndexName := '';
  tblPersonen.First;
  tblPersonen7.Open;
  tblPersonen7.IndexName := '';
  tblPersonen7.First;
end;

procedure TDataModule2.PruefeAllePersonen(AGesamt: Integer; var AAnzahl: Integer;
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln);
var
  Bearbeitet, Aktuell, Bezug: Integer;
begin
  Bearbeitet := 0;
  while True do
  begin
    Aktuell := tblPersonenNummer.AsInteger;
    try
      Inc(Bearbeitet);
      AFortschritt(Bearbeitet, AGesamt);
      ARegeln.Grunddaten(Aktuell,
        LesePlausibilitaetsGrunddaten, AAnzahl, AZeile);
      ARegeln.Elternteil(Aktuell, True,
        LesePlausibilitaetsElternteil(True), AAnzahl, AZeile);
      ARegeln.Elternteil(Aktuell, False,
        LesePlausibilitaetsElternteil(False), AAnzahl, AZeile);
      PruefePlausibilitaetsPartner(Aktuell, AAnzahl, AZeile, ARegeln);
      tblPersonen.FindKey([Aktuell]);
      ARegeln.Lebensdaten(Aktuell,
        LesePlausibilitaetsLebensdaten, AAnzahl, AZeile);
      Bezug := tblPersonenNummer.AsInteger;
      PruefeElternLebenszeit(Bezug, True, AAnzahl, AZeile, ARegeln);
      tblPersonen.FindKey([Aktuell]);
      Bezug := tblPersonenNummer.AsInteger;
      PruefeElternLebenszeit(Bezug, False, AAnzahl, AZeile, ARegeln);
      tblPersonen.FindKey([Bezug]);
      if tblEhen2.FindKey([tblPersonenNummer.AsInteger]) then
        while (not tblEhen2.Eof) and (tblEhen2Nummer.AsInteger = Aktuell) do
        begin
          ARegeln.Ehe(Bezug,
            LesePlausibilitaetsEhe, AAnzahl, AZeile);
          tblEhen2.Next;
        end;
    except
      AAnzahl := AZeile(tblPersonenNummer.AsInteger,
        DMPlausibilitaetDatumsfehler);
    end;
    tblPersonen.FindKey([Aktuell]);
    tblPersonen.Next;
    if tblPersonen.Eof then Break;
  end;
end;

procedure TDataModule2.PruefeElternLebenszeit(ANummer: Integer; AVater: Boolean;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln);
var
  Elternnummer, Kindjahr, Elternmonate, Kindmonate, Sterbejahr: Integer;

  procedure ElternteilSuchen;
  begin
    if AVater then
      Elternnummer := tblPersonenVater.AsInteger
    else
      Elternnummer := tblPersonenMutter.AsInteger;
    tblPersonen.FindKey([Elternnummer]);
  end;

  procedure GeburtPruefen;
  begin
    ARegeln.Elterngeburt(ANummer, Kindjahr, AVater,
      tblPersonenGebjahr.AsString, AAnzahl, AZeile);
  end;

  procedure SterbejahrPruefen;
  begin
    if Trim(tblPersonenStjahr.AsString) <> '' then
      try
        Sterbejahr := StrToInt(Trim(tblPersonenStjahr.AsString));
        tblPersonen.FindKey([ANummer]);
        ARegeln.Elternsterbejahr(ANummer, Sterbejahr, AVater,
          tblPersonenGebjahr.AsString, AAnzahl, AZeile);
      except
      end;
  end;
begin
  if AVater then
    Elternnummer := tblPersonenVater.AsInteger
  else
    Elternnummer := tblPersonenMutter.AsInteger;
  if (Elternnummer <= 0) or (Trim(tblPersonenGebjahr.AsString) = '') then Exit;
  Kindjahr := StrToInt(Trim(tblPersonenGebjahr.AsString));
  if Trim(tblPersonenGebmonat.AsString) <> '' then
  begin
    tblPersonen.FindKey([Elternnummer]);
    GeburtPruefen;
    if Trim(tblPersonenStjahr.AsString) <> '' then
    begin
      if Trim(tblPersonenStmonat.AsString) <> '' then
      begin
        try
          Elternmonate := ARegeln.Monatszahl(
            tblPersonenStjahr.AsString, tblPersonenStmonat.AsString);
          tblPersonen.FindKey([ANummer]);
          Kindmonate := ARegeln.Monatszahl(
            tblPersonenGebjahr.AsString, tblPersonenGebmonat.AsString);
          ARegeln.Elternsterbemonat(ANummer, Kindmonate,
            Elternmonate, AVater, AAnzahl, AZeile);
        except
        end;
      end
      else
      begin
        tblPersonen.FindKey([ANummer]);
        ElternteilSuchen;
        GeburtPruefen;
        SterbejahrPruefen;
      end;
    end;
  end
  else
  begin
    tblPersonen.FindKey([ANummer]);
    ElternteilSuchen;
    GeburtPruefen;
    SterbejahrPruefen;
  end;
end;

procedure TDataModule2.BereiteAdoptionenVor;
begin
  tblAdoptionen.Open;
  tblAdoptionen.IndexName := '';
end;

procedure TDataModule2.SetzeAdoptionsfeld(AFeld: TAdoptionsFeld; ANummer: Integer);
begin
  case AFeld of
    afVater: tblAdoptionenAv.AsInteger := ANummer;
    afMutter: tblAdoptionenAm.AsInteger := ANummer;
  end;
end;

procedure TDataModule2.SpeichereAdoptiveltern(const AArt: string;
  AVater, ANummer: Integer; ARegel: TAdoptionsSchreibregel);
begin
  if not Assigned(ARegel) then
    raise Exception.Create(DMAdoptionsSchreibregelFehlt);
  if tblAdoptionen.FindKey([tblPersonenNummer.AsInteger]) then
    tblAdoptionen.Edit
  else
  begin
    tblAdoptionen.Append;
    tblAdoptionenNummer.AsInteger := tblPersonenNummer.AsInteger;
  end;
  ARegel(AArt, AVater, ANummer, SetzeAdoptionsfeld);
  tblAdoptionen.Post;
end;

procedure TDataModule2.VerwirfAdoptionsaenderung;
begin
  if tblAdoptionen.State in [dsEdit, dsInsert] then
    tblAdoptionen.Cancel;
end;

function TDataModule2.LoescheAdoption(ANummer: Integer): Boolean;
begin
  BereiteAdoptionenVor;
  Result := tblAdoptionen.FindKey([ANummer]);
  if Result then tblAdoptionen.Delete;
end;

function TDataModule2.LeseSpitzVorfahrenEheWert(
  AWert: TSpitzVorfahrenEheWert): AnsiString;
begin
  case AWert of
    sveVerbindung: Result := tblEhen4Verbind.AsString;
    sveSaJahr: Result := tblEhen4Sajahr.AsString;
    sveSaOrt: Result := tblEhen4Saort.AsString;
    sveSaTag: Result := tblEhen4Satag.AsString;
    sveSaMonat: Result := tblEhen4Samonat.AsString;
    sveQuelle: Result := tblEhen4Hqu.AsString;
    sveTrauzeugen: Result := tblEhen4Satrauz.AsString;
  else
    Result := '';
  end;
end;

function TDataModule2.ErzeugeSpitzVorfahren(ANummer: Integer;
  const AText, AKekStart: string; const ARegeln: TSpitzVorfahrenlaufRegeln;
  AMitQuellen, AMitTrauzeugen: Boolean;
  AEheFormatieren: TSpitzVorfahrenEheFormatieren; AStart: TNotifyEvent;
  AFortschritt: TListenFortschritt): Boolean;
var
  d, oo: Double;
  EheText: AnsiString;
begin
  if not Assigned(AEheFormatieren) then
    raise Exception.Create(DMSpitzVorfahrenEheformatFehlt);
  Result := False;
  {00601278-006012CA: Drei Tabellen des Datenmoduls werden geoeffnet.}
  tblPersonen6.Open;            {00601278}
  tblPersonen6.IndexName := '';
  tblPersonen7.Open;           {00601294}
  tblPersonen7.IndexName := '';
  tblEhen4.Open;           {006012B0}
  tblEhen4.IndexName := DSIndexEheNm;
  {006012CF-00601313: Kekul-Start (d) und der Basisfaktor 1 fuer die
    Ahnentafel-Nummern. Die Originalwerte werden als Double gefuehrt
    (Extended-Zwischenwerte des FPU-Netzes).}
  d := StrToFloat(AKekStart);     {006012CF}
  oo := 1.0;
  {0060135F-00601381: Arbeits-Tabelle Table24 neu anlegen.}
  tblVorfahren.Close;
  tblVorfahren.EmptyTable;
  tblVorfahren.Open;
  tblVorfahren.IndexName := '';
  tblVorfahren.Append;
  tblVorfahrenNummer.AsInteger := ANummer; {006013B7}
  tblVorfahrenLfdn.AsInteger := ARegeln.Laufnummer;
  tblVorfahrenPp.AsInteger := ARegeln.Personen;
  tblVorfahrenGen.AsInteger := ARegeln.Generation;
  tblVorfahrenKek.AsFloat := d;            {006013E8}
  tblVorfahrenKekr.AsFloat := oo;          {006012FD}
  tblVorfahrenGeschlecht.AsString := AText; {0060143E}
  tblVorfahren.Post;                        {00601449}
  {0060147A-006014B0: Existiert die Wurzel nicht, ist nichts zu tun.}
  tblPersonen7.IndexName := '';             {0060147A}
  if not tblPersonen7.FindKey([ANummer]) then
    Exit;                                          {006014B0}
  {006014B6-006014F2: Fortschrittsanzeige setzen.}
  if Assigned(AStart) then AStart(Self);
  if Assigned(AFortschritt) then AFortschritt(ARegeln.Personen);
  {006014F7-00601F23: Jede Tabellenzeile erzeugt den naechsten Schritt.
    Der Zyklus endet, wenn der Hochzaehler h die Zielgeneration
    ueberschreitet oder keine laufende Nummer mehr existiert.}
  repeat
    {006014CD-006014F2: Fortschrittszeile fuer diese Zeile setzen.}
    if Assigned(AFortschritt) then AFortschritt(ARegeln.Personen);
    {006014F7-0060151E: Datensatz der laufenden Nummer c lesen.}
    if not tblVorfahren.FindKey([ARegeln.Suchindex]) then
      Break;                                       {0060151E}
    d := tblVorfahrenKek.AsFloat;           {00601524}
    oo := tblVorfahrenKekr.AsFloat;         {00601535}
    {00601549-00601593: Neue Generation ab der naechsten Zweierpotenz.}
    if not ARegeln.BeginneZeile(oo) then
      Break;                                       {0060159C}
    {006015A2-006015D1: Der Personenstammsatz zur laufenden Nummer.}
    if tblVorfahrenNummer.AsInteger <= 0 then
      Continue;                                    {006015AF}
    if not tblPersonen7.FindKey([tblVorfahrenNummer.AsInteger]) then
      Continue;                                    {006015D1}
    {==== Vaterzweig 006015E8-00601D8E ====
      Beide Elternteile werden fuer denselben Stammesatz geprueft; die
      Auswertung des Richtungskennzeichens (gModus) liegt in den
      Beschreibungsbloecken der Registerphase.}
    {006015E8-006015F5: Fehlt der Vater, wird nur der Mutterzweig gemacht.}
    if tblPersonen7Vater.AsInteger > 0 then
    begin
      {006015FB-00601636: Nummernkennung des Vaters und Duplikatscheck}
      if ARegeln.ReserviereElternteil(tblPersonen7Vater.AsInteger) then
      begin
        {0060164E-0060165D: Der Vater liegt im Personenstamm (Tabelle9)}
        if tblPersonen6.FindKey([tblPersonen7Vater.AsInteger]) then
        begin
          ARegeln.MerkeElternteil(tblPersonen7Vater.AsInteger);
          tblVorfahren.Append;              {00601670}
          tblVorfahrenNummer.AsInteger := tblPersonen7Vater.AsInteger; {0060167D}
          tblVorfahrenLfdn.AsInteger := ARegeln.Laufnummer;
          tblVorfahrenPp.AsInteger := ARegeln.Personen;
          tblVorfahrenKekr.AsFloat := oo * 2.0; {006016AD}
          tblVorfahrenKek.AsFloat := d * 2.0;   {006016CD}
          tblVorfahrenGeschlecht.AsString := 'm'; {006016F5}
          {0060173B-0060195B: Das Ehepaar-Register zum Vater. Ohne
            Treffer wird der Beschreibungsteil uebersprungen (00601D61).}
          if tblEhen4.FindKey([tblPersonen7Vater.AsInteger]) then {00601742}
          begin
            {00601764-00601D5B: Jede Registerzeile des Vaters ergaenzt
              die Beschreibung der Ehe; sie wird in der Arbeits-Tabelle
              Table24 aufgebaut.}
            while (not tblEhen4.Eof) and
                  (tblEhen4Epnum.AsInteger = tblPersonen7Vater.AsInteger) do
            begin
              if AEheFormatieren(LeseSpitzVorfahrenEheWert, AMitQuellen,
                AMitTrauzeugen, EheText) then
                tblVorfahrenHd.AsString := EheText;
              {00601D43-00601D4A: Row-Ende-Flag des BDE-Zeilenpuffers
                pruefen. Die naechste Registerzeile muss zum selben
                Eintrag des Vaters gehoeren.}
              tblEhen4.Next;
              {00601D61-00601D82: Der Zeilenwert wird bei neuen
                Hoechstwerten in die Spalte Gen geschrieben.}
              if ARegeln.NeueHoechsteGeneration then
              begin
                tblVorfahrenGen.AsInteger := ARegeln.Generation;
              end;
              tblVorfahren.Post;            {00601D82}
            end; {while Registerzeilen}
          end
          else                                     {00601D59}
          begin
            if ARegeln.NeueHoechsteGeneration then
            begin
              tblVorfahrenGen.AsInteger := ARegeln.Generation;
            end;
            tblVorfahren.Post;              {00601D82}
          end;
        end;
      end;
    end;

    {==== Mutterzweig 00601D92-00601F01 ====
      Er wird fuer denselben Stammesatz durchgefuehrt wie der Vater;
      der bisher ergaenzte Paar-Kontext bestimmt die Beschreibung.}
    {00601D8C-00601DCF: Die Mutter wird geprueft, Duplikate werden
      uebersprungen.}
    if tblPersonen7Mutter.AsInteger > 0 then
    begin
      if ARegeln.ReserviereElternteil(tblPersonen7Mutter.AsInteger) then
      begin
        {00601DF0-00601E0B: Vorkommen im Personenstamm pruefen}
        if tblPersonen6.FindKey([tblPersonen7Mutter.AsInteger]) then
        begin
          ARegeln.MerkeElternteil(tblPersonen7Mutter.AsInteger);
          tblVorfahren.Append;              {00601E14}
          tblVorfahrenNummer.AsInteger := tblPersonen7Mutter.AsInteger; {00601E29}
          tblVorfahrenLfdn.AsInteger := ARegeln.Laufnummer;
          tblVorfahrenPp.AsInteger := ARegeln.Personen;
          tblVorfahrenKekr.AsFloat := oo * 2.0 + 1; {00601E59}
          tblVorfahrenKek.AsFloat := d * 2.0 + 1;   {00601E7F}
          tblVorfahrenGeschlecht.AsString := 'w'; {00601EAD}
          if ARegeln.NeueHoechsteGeneration then
          begin
            tblVorfahrenGen.AsInteger := ARegeln.Generation;
          end;
          tblVorfahren.Post;                {00601F0E}
        end;
      end;
    end;
  until False;                                     {00601F1E}
  Result := True;
end;

function TDataModule2.BeginneVorfahrenperson: TVorfahrenPersonenKopf;
begin
  tblAusgabeZeilen.Append;
  Result.Kek := tblVorfahrenKek.AsFloat;
  Result.Nummer := tblPersonen7Nummer.AsInteger;
  Result.Name := tblPersonen7Name.AsString;
  Result.Vornamen := tblPersonen7Vornamen.AsString;
  Result.Religion := tblPersonen7Religion.AsString;
  Result.Beruf := tblPersonen7Beruf.AsString;
  Result.Hausname := tblPersonen7Hausname.AsString;
  Result.ID := tblPersonen7IDNR.AsString;
  Result.Geburtsjahr := tblPersonen7Gebjahr.AsString;
  Result.Sterbejahr := tblPersonen7Stjahr.AsString;
end;

procedure TDataModule2.DurchlaufeVorfahrenausgabe(
  AVerarbeiten: TVorfahrenZeileVerarbeiten);
begin
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  tblGedcomQuellenTitel.First;
  while not tblVorfahren.Eof do
  begin
    if not AVerarbeiten then Break;
    tblVorfahren.Next;
  end;
end;

function TDataModule2.LeseVorfahrenKopfquelle(var ALetzteQuelle: string;
  out ATitel: string): Boolean;
var
  Quelle: string;
begin
  Quelle := tblPersonen7Quelleg.AsString;
  Result := Trim(Quelle) <> ALetzteQuelle;
  if Result then
  begin
    tblGedcomQuellenTitel.FindKey([Quelle]);
    ATitel := tblGedcomQuellenTitelTitel.AsString;
    ALetzteQuelle := Quelle;
  end
  else
    ATitel := '';
end;

procedure TDataModule2.SetzeVorfahrenPersonentext(const AText: string);
begin
  tblAusgabeZeilenZeile.AsString := AText;
end;

function TDataModule2.LeseVorfahrenLebensdaten: TVorfahrenLebensdaten;
begin
  Result.Gebtag := tblPersonen7Gebtag.AsString;
  Result.Gebmonat := tblPersonen7Gebmonat.AsString;
  Result.Gebjahr := tblPersonen7Gebjahr.AsString;
  Result.Gebort := tblPersonen7Gebort.AsString;
  Result.Tauftag := tblPersonen7Tauftag.AsString;
  Result.Taufmonat := tblPersonen7Taufmonat.AsString;
  Result.Taufjahr := tblPersonen7Taufjahr.AsString;
  Result.Taufort := tblPersonen7Taufort.AsString;
  Result.Sttag := tblPersonen7Sttag.AsString;
  Result.Stmonat := tblPersonen7Stmonat.AsString;
  Result.Stjahr := tblPersonen7Stjahr.AsString;
  Result.Stort := tblPersonen7Stort.AsString;
  Result.Quellet := tblPersonen7Quellet.AsString;
  Result.Begtag := tblPersonen7Begtag.AsString;
  Result.Begmonat := tblPersonen7Begmonat.AsString;
  Result.Begjahr := tblPersonen7Begjahr.AsString;
  Result.Begort := tblPersonen7Begort.AsString;
  Result.Quelleb := tblPersonen7Quelleb.AsString;
  Result.Lebensort := tblPersonen7Lebensort.AsString;
  Result.Quelleg := tblPersonen7Quelleg.AsString;
end;

procedure TDataModule2.SchliesseVorfahrenpersonAb(const AText: string);
begin
  SetzeVorfahrenPersonentext(AText);
  tblAusgabeZeilen.Post;
end;

procedure TDataModule2.SchreibeVorfahrenpersonenkopf(
  const ADaten: TVorfahrenPersonenKopf; const AAnzeige: TVorfahrenPersonenAnzeige;
  ASortierteNamen: TStrings);
begin
  tblAusgabeZeilenNm.AsString := AAnzeige.Kek;
  tblAusgabeZeilenZeile.AsString := AAnzeige.Name;
  tblAusgabeZeilenNm3.AsString := ADaten.Name;
  ASortierteNamen.Add(AAnzeige.Sortierzeile);
end;

procedure TDataModule2.SchreibeVorfahrenDoppelzeile(const AText: string);
begin
  tblAusgabeZeilen.Append;
  tblAusgabeZeilenNm.AsString := AText;
  tblAusgabeZeilenZeile.AsString := AText;
  tblAusgabeZeilen.Post;
end;

procedure TDataModule2.SucheVorfahrenEhequelle(const ATitel: string);
begin
  tblGedcomQuellenTitel.FindKey([ATitel]);
end;

function TDataModule2.LeseVorfahrenEhequelle: string;
begin
  Result := tblGedcomQuellenTitelTitel.AsString;
end;

function TDataModule2.BereiteVorfahreneheVor(ANummer: Integer;
  AMitQuellen: Boolean; out ADaten: TVorfahrenEheDaten; out AText: string;
  AQuelleErmitteln: TVorfahrenEheQuelleErmitteln): Boolean;
var
  Zugriff: TVorfahrenQuelleZugriff;
begin
  if not Assigned(AQuelleErmitteln) then
    raise Exception.Create(DMVorfahrenEhequelleErmittlungFehlt);
  Result := False;
  if ANummer <= 0 then Exit;
  tblEhen4.FindKey([tblPersonen7Nummer.AsInteger]);
  if not tblEhen4.FindKey([tblPersonen7Nummer.AsInteger]) then Exit;
  while (tblEhen4Epnum.AsInteger <> ANummer) and not tblEhen4.Eof do
    tblEhen4.Next;
  if tblEhen4Epnum.AsInteger <> ANummer then Exit;
  tblAusgabeZeilen.Edit;
  AText := tblAusgabeZeilenZeile.AsString;
  ADaten.Verbindung := tblEhen4Verbind.AsString;
  ADaten.SaTag := tblEhen4Satag.AsString;
  ADaten.SaMonat := tblEhen4Samonat.AsString;
  ADaten.SaJahr := tblEhen4Sajahr.AsString;
  ADaten.SaOrt := tblEhen4Saort.AsString;
  ADaten.SaTrauzeugen := tblEhen4Satrauz.AsString;
  ADaten.HTag := tblEhen4Htag.AsString;
  ADaten.HMonat := tblEhen4Hmonat.AsString;
  ADaten.HJahr := tblEhen4Hjahr.AsString;
  ADaten.HOrt := tblEhen4Hort.AsString;
  ADaten.Trauzeugen := tblEhen4Trauz.AsString;
  ADaten.SchTag := tblEhen4Schtag.AsString;
  ADaten.SchMonat := tblEhen4Schmonat.AsString;
  ADaten.SchJahr := tblEhen4Schjahr.AsString;
  ADaten.SchOrt := tblEhen4Schort.AsString;
  Zugriff.Suchen := SucheVorfahrenEhequelle;
  Zugriff.Lesen := LeseVorfahrenEhequelle;
  AQuelleErmitteln(ADaten, AMitQuellen, Zugriff, ADaten.Quellentitel);
  Result := True;
end;

procedure TDataModule2.SchreibeVorfahrenehe(const AText, ANummerText: string;
  ASortierteKekZeilen: TStrings);
begin
  tblAusgabeZeilenZeile.AsString := AText;
  tblAusgabeZeilen.Post;
  ASortierteKekZeilen.Add(ANummerText + #15 + Zahl25(tblVorfahrenKek.AsFloat));
end;

procedure TDataModule2.OrdneVorfahrenausgabe(AAlphabetisch: Boolean;
  AFormat: TVorfahrenGruppenFormat; ARegel: TVorfahrenGruppenRegel);
var
  LetzterName: string;
begin
  tblAusgabeZeilen.IndexName := '';
  if not AAlphabetisch then Exit;
  tblAusgabeZeilen.IndexName := DSIndexAusgabeAlphabetisch;
  tblAusgabeZeilen.First;
  LetzterName := '000000';
  while not tblAusgabeZeilen.Eof do
  begin
    if ARegel(tblAusgabeZeilenNm3.AsString, LetzterName) then
    begin
      tblAusgabeZeilen.Append;
      tblAusgabeZeilenNm3.AsString := LetzterName;
      tblAusgabeZeilen.Post;
      tblAusgabeZeilen.Append;
      tblAusgabeZeilenZeile.AsString := AFormat(LetzterName);
      tblAusgabeZeilenNm3.AsString := LetzterName;
      tblAusgabeZeilen.Post;
      tblAusgabeZeilen.Append;
      tblAusgabeZeilenZeile.AsString := ' ';
      tblAusgabeZeilenNm3.AsString := LetzterName;
      tblAusgabeZeilen.Post;
    end;
    tblAusgabeZeilen.Next;
  end;
  tblAusgabeZeilen.IndexName := DSIndexAusgabeAlphabetisch;
end;

procedure TDataModule2.BereiteVorfahrenvorschauVor;
begin
  tblAusgabeZeilen.First;
  tblAusgabeZeilen.Open;
end;

function TDataModule2.LeseVorfahrenVorschau(AZeilen: TStrings;
  AFormat: TVorfahrenVorschauFormat): Boolean;
var
  Zeile: string;
begin
  Result := False;
  tblAusgabeZeilen.First;
  while not tblAusgabeZeilen.Eof do
  begin
    Zeile := AFormat(tblAusgabeZeilenNm.AsString, tblAusgabeZeilenZeile.AsString);
    AZeilen.Add(Zeile);
    if Trim(Zeile) <> '' then Result := True;
    tblAusgabeZeilen.Next;
  end;
end;

procedure TDataModule2.HaengeAlphabetischeVorfahrenlisteAn(
  const AUeberschrift: string);

  procedure SchreibeTrennzeile(const AText: string);
  begin
    tblAusgabeZeilen.Append;
    tblAusgabeZeilenNm.AsString := ' ';
    tblAusgabeZeilenZeile.AsString := AText;
    tblAusgabeZeilen.Post;
  end;
begin
  SchreibeTrennzeile(' ');
  SchreibeTrennzeile(AUeberschrift);
  SchreibeTrennzeile(' ');
  tblAlphabetListe.IndexName := DSIndexAlphabetListeName;
  tblAlphabetListe.First;
  while not tblAlphabetListe.Eof do
  begin
    tblAusgabeZeilen.Append;
    tblAusgabeZeilenNm.AsString := Trim(tblAlphabetListeKn.AsString);
    tblAusgabeZeilenZeile.AsString := tblAlphabetListeNamvorn.AsString;
    tblAusgabeZeilen.Post;
    tblAlphabetListe.Next;
  end;
end;

function TDataModule2.BereiteChronologischeVorfahrenzeileVor(
  ABasis, AGrenze: Integer; var AGeneration: Integer; var AText: string;
  out ANummer: Integer; ARegel: TVorfahrenGenerationsRegel): Boolean;
var
  Aktion: TVorfahrenGenerationsAktion;
begin
  if Round(tblVorfahrenKek.AsFloat) mod 2 = 0 then
  begin
    tblAusgabeZeilen.Append;
    tblAusgabeZeilenZeile.AsString := ' ';
    tblAusgabeZeilen.Post;
  end;
  ANummer := tblPersonen7Nummer.AsInteger;
  Aktion := ARegel(tblVorfahrenKek.AsFloat,
    ABasis, AGrenze, AGeneration);
  Result := Aktion <> vgaEnde;
  if Aktion = vgaUeberschrift then
  begin
    tblAusgabeZeilen.Append;
    RoemischeZahl(AGeneration, AText);
    tblAusgabeZeilenZeile.AsString := AText;
    tblAusgabeZeilen.Post;
    Inc(AGeneration);
  end;
end;

procedure TDataModule2.SchreibeVorfahrenAlphabetzeile(
  AFormat: TVorfahrenAlphabetFormat; var ANummerText, ADatumText: string);
var
  Daten: TVorfahrenAlphabetDaten;
  Zeile: TVorfahrenAlphabetZeile;
begin
  tblAlphabetListe.Append;
  tblAlphabetListeDsn.AsInteger := tblVorfahrenNummer.AsInteger;
  tblAlphabetListeKn.AsString := FloatToStr(tblVorfahrenKek.AsFloat);
  Daten.Name := tblPersonen7Name.AsString;
  Daten.Vornamen := tblPersonen7Vornamen.AsString;
  Daten.Gebtag := tblPersonen7Gebtag.AsString;
  Daten.Gebmonat := tblPersonen7Gebmonat.AsString;
  Daten.Gebjahr := tblPersonen7Gebjahr.AsString;
  Daten.Tauftag := tblPersonen7Tauftag.AsString;
  Daten.Taufmonat := tblPersonen7Taufmonat.AsString;
  Daten.Taufjahr := tblPersonen7Taufjahr.AsString;
  Daten.Sttag := tblPersonen7Sttag.AsString;
  Daten.Stmonat := tblPersonen7Stmonat.AsString;
  Daten.Stjahr := tblPersonen7Stjahr.AsString;
  Daten.Begtag := tblPersonen7Begtag.AsString;
  Daten.Begmonat := tblPersonen7Begmonat.AsString;
  Daten.Begjahr := tblPersonen7Begjahr.AsString;
  Zeile := AFormat(Daten);
  tblAlphabetListeNamvorn.AsString := Zeile.Name;
  if Zeile.HatGeburt then
  begin
    tblAlphabetListeNamvorn.AsString := tblAlphabetListeNamvorn.AsString +
      Zeile.Geburtszusatz;
    tblAlphabetListeGeb.AsString := Zeile.Geburtsjahr;
  end;
  if Zeile.HatTod then
  begin
    tblAlphabetListeNamvorn.AsString := tblAlphabetListeNamvorn.AsString +
      Zeile.Sterbezusatz;
    tblAlphabetListeSterb.AsString := Zeile.Sterbejahr;
  end;
  if Zeile.HatGeburt or Zeile.HatTod then
  begin
    ANummerText := Zeile.LetzterDatumstext;
    ADatumText := Zeile.LetztesDatum;
  end;
  tblAlphabetListe.Post;
end;

function TDataModule2.BereiteVorfahrenzeileVor(AMitAhnenschwund: Boolean;
  AIstDuplikat: TVorfahrenDuplikatPruefung): Integer;
var
  Laufnummer, Person: Integer;
begin
  Result := 0;
  if AMitAhnenschwund and AIstDuplikat(tblVorfahrenNummer.AsInteger) then
  begin
    Laufnummer := tblVorfahrenPp.AsInteger;
    Person := tblVorfahrenNummer.AsInteger;
    tblVorfahren.IndexName := DSIndexDatensatz;
    tblVorfahren.FindKey([Person]);
    Result := Round(tblVorfahrenKek.AsFloat);
    tblVorfahren.IndexName := '';
    tblVorfahren.FindKey([Laufnummer]);
  end;
  tblPersonen7.FindKey([tblVorfahrenNummer.AsInteger]);
end;

function TDataModule2.ErzeugeVorfahrenlauf(AStartnummer, ABasis: Integer;
  out AGenerationen, APersonen: Integer;
  const ARegeln: TVorfahrenlaufRegeln): Boolean;
var
  Zeile, Lauf, Generation: Integer;
  Kek: Extended;

  procedure SchreibeVorfahre(ANummer: Integer; AKek: Extended);
  begin
    tblVorfahren.Append;
    tblVorfahrenPp.AsInteger := Zeile;
    tblVorfahrenLfdn.AsInteger := Zeile;
    tblVorfahrenNummer.AsInteger := ANummer;
    tblVorfahrenKek.AsFloat := AKek;
    tblVorfahren.Post;
  end;
begin
  AGenerationen := 0;
  APersonen := 0;
  tblVorfahren.Open;
  tblVorfahren.Close;
  tblVorfahren.EmptyTable;
  tblVorfahren.Open;
  tblVorfahren.IndexName := '';
  tblPersonen7.Open;
  tblPersonen7.IndexName := '';
  tblEhen4.Open;
  tblEhen4.IndexName := DSIndexNummer;
  Result := tblPersonen7.FindKey([AStartnummer]);
  if not Result then Exit;
  Zeile := 1;
  SchreibeVorfahre(tblPersonen7Nummer.AsInteger, ABasis);
  Lauf := 1;
  Inc(Zeile);
  while tblVorfahren.FindKey([Lauf]) do
  begin
    tblPersonen7.FindKey([tblVorfahrenNummer.AsInteger]);
    Kek := tblVorfahrenKek.AsFloat * 2;
    if not ARegeln.InnerhalbGrenze(Kek) then Break;
    if tblPersonen7Vater.AsInteger > 0 then
    begin
      SchreibeVorfahre(tblPersonen7Vater.AsInteger, Kek);
      ARegeln.MerkeElternteil(tblPersonen7Vater.AsInteger);
      Inc(Zeile);
    end;
    if not ARegeln.InnerhalbGrenze(Kek) then Break;
    Kek := Kek + 1;
    if tblPersonen7Mutter.AsInteger > 0 then
    begin
      SchreibeVorfahre(tblPersonen7Mutter.AsInteger, Kek);
      ARegeln.MerkeElternteil(tblPersonen7Mutter.AsInteger);
      Inc(Zeile);
    end;
    if not ARegeln.Weiter(Kek) then Break;
    Inc(Lauf);
  end;
  tblVorfahren.First;
  while not tblVorfahren.Eof do
  begin
    Generation := ARegeln.Generation(tblVorfahrenKek.AsFloat);
    if Generation > AGenerationen then AGenerationen := Generation;
    tblVorfahren.Next;
  end;
  APersonen := ARegeln.PersonenAnzahl;
end;

procedure TDataModule2.BereiteVorfahrenausgabeVor;
begin
  tblPersonen7.IndexName := '';
  tblAusgabeZeilen.Open;
  tblAusgabeZeilen.Close;
  tblAusgabeZeilen.EmptyTable;
  tblAusgabeZeilen.Open;
  tblAlphabetListe.Open;
  tblAlphabetListe.Close;
  tblAlphabetListe.EmptyTable;
  tblAlphabetListe.Open;
  tblVorfahren.First;
end;

function TDataModule2.BereitePersonennameVor(const AName: string): Boolean;
begin
  tblPersonen.Edit;
  tblPersonenName.AsString := AName;
  Result := not tblNachnamen.FindKey([AName]);
end;

procedure TDataModule2.RegistrierePersonenname(const AName: string);
begin
  tblNachnamen.Append;
  tblNachnamenName.AsString := AName;
  tblNachnamen.Post;
end;

procedure TDataModule2.BereiteNamenseingabeVor;
begin
  tblNachnamen.Open;
  tblEhen.Open;
end;

function TDataModule2.FuegeSuchtrefferAlsPartnerEin(APerson,
  APartner: Integer): Boolean;
begin
  Result := False;
  tblEhen2.Open;
  tblEhen2.IndexName := '';
  tblEhen.First;
  while not tblEhen.Eof and (tblEhenNummer.AsInteger = APerson) do
  begin
    if tblEhenEpnum.AsInteger = APartner then Exit;
    tblEhen.Next;
  end;
  tblEhen2.Append;
  tblEhen2Nummer.AsInteger := APerson;
  tblEhen2Epnum.AsInteger := APartner;
  tblEhen2Verbind.AsString := EheVerbindungEheschliessung;
  tblEhen2Hqu.AsString := '';
  tblEhen2Saqu.AsString := '';
  tblEhen2Schqu.AsString := '';
  tblEhen2.Post;
  tblEhen2.Append;
  tblEhen2Nummer.AsInteger := APartner;
  tblEhen2Epnum.AsInteger := APerson;
  tblEhen2Verbind.AsString := EheVerbindungEheschliessung;
  tblEhen2Hqu.AsString := '';
  tblEhen2Saqu.AsString := '';
  tblEhen2Schqu.AsString := '';
  tblEhen2.Post;
  Result := True;
end;

procedure TDataModule2.SetzeSuchtrefferAlsKind(APerson, APartner, ABezug,
  AKind: Integer; AZuordnung: TSuchtrefferKindEltern);
var
  Zuordnung: TKindElternZuordnung;
begin
  tblPersonen6.IndexName := '';
  tblPersonen6.FindKey([ABezug]);
  Zuordnung := AZuordnung(
    tblPersonen6Geschlecht.AsString, APerson, APartner);
  tblPersonen6.FindKey([AKind]);
  tblPersonen6.Edit;
  if Zuordnung.Setzen then
  begin
    tblPersonen6Vater.AsInteger := Zuordnung.Vater;
    tblPersonen6Mutter.AsInteger := Zuordnung.Mutter;
  end;
  tblPersonen6.Post;
end;

procedure TDataModule2.BeginneSuchtrefferAlsEltern(
  AElternfeld: TSuchtrefferElternfeld);
var
  Geschlecht: string;
begin
  tblPersonen.Edit;
  Geschlecht := AElternfeld(tblPersonen6Geschlecht.AsString);
  if Geschlecht = 'M' then
    tblPersonenVater.AsInteger := tblPersonen6Nummer.AsInteger;
  if Geschlecht = 'W' then
    tblPersonenMutter.AsInteger := tblPersonen6Nummer.AsInteger;
end;

procedure TDataModule2.EntferneBiologischeEltern(AKind: Integer);
var
  Personen: TTable;
begin
  Personen := TTable.Create(nil);
  try
    Personen.DatabaseName := tblPersonen.DatabaseName;
    Personen.TableName := tblPersonen.TableName;
    Personen.Open;
    if Personen.FindKey([AKind]) then
    begin
      Personen.Edit;
      Personen.FieldByName(DSFeldVater).AsInteger := 0;
      Personen.FieldByName(DSFeldMutter).AsInteger := 0;
      Personen.Post;
    end;
  finally
    Personen.Free;
  end;
  if tblPersonen4.Active then tblPersonen4.Refresh;
end;

function TDataModule2.PositioniereEheFuerPartner(ADaten: TDataSet;
  APartner: Integer; out AQuellen: TEheQuellen): Boolean;
var
  Person: Integer;
  Position: TBookmark;
begin
  Result := False;
  if not Assigned(ADaten) or not ADaten.Active or ADaten.IsEmpty then Exit;
  Person := ADaten.FieldByName(DSFeldNummer).AsInteger;
  if ADaten = tblEhen then tblEhen.IndexName := DSIndexNummer;
  Position := ADaten.GetBookmark;
  try
    ADaten.First;
    while not ADaten.Eof do
    begin
      if (ADaten.FieldByName(DSFeldNummer).AsInteger = Person) and
        (ADaten.FieldByName(DSFeldEhepartner).AsInteger = APartner) then
      begin
        AQuellen.Kirche := ADaten.FieldByName(DSFeldHeiratsquelle).AsString;
        AQuellen.Standesamt := ADaten.FieldByName(DSFeldStandesamtquelle).AsString;
        AQuellen.Scheidung := ADaten.FieldByName(DSFeldScheidungsquelle).AsString;
        Result := True;
        Break;
      end;
      ADaten.Next;
    end;
    if not Result and ADaten.BookmarkValid(Position) then
      ADaten.GotoBookmark(Position);
  finally
    ADaten.FreeBookmark(Position);
  end;
end;

procedure TDataModule2.SpeichereEheFallsNoetig(ADaten: TDataSet);
var
  Ehen: TTable;
  Datenbank: TDatabase;
  Werte: array of Variant;
  I, Person, Partner, Vorwaerts, Rueckwaerts, DatensatzNummer: Integer;
  Gepostet, IsolationGeaendert, WarInsert: Boolean;
  AlteIsolation: TTransIsolation;

  function AnzahlVerbindungen(AVon, ANach: Integer): Integer;
  begin
    Result := 0;
    if not Ehen.FindKey([AVon]) then Exit;
    while not Ehen.Eof and
      (Ehen.FieldByName(DSFeldNummer).AsInteger = AVon) do
    begin
      if Ehen.FieldByName(DSFeldEhepartner).AsInteger = ANach then Inc(Result);
      Ehen.Next;
    end;
  end;
begin
  if not Assigned(ADaten) or not (ADaten.State in [dsEdit, dsInsert]) then Exit;
  if not (ADaten is TTable) then
  begin
    ADaten.Post;
    Exit;
  end;
  Person := ADaten.FieldByName(DSFeldNummer).AsInteger;
  Partner := ADaten.FieldByName(DSFeldEhepartner).AsInteger;
  DatensatzNummer := ADaten.FieldByName(DSFeldEheDatensatz).AsInteger;
  WarInsert := ADaten.State = dsInsert;
  if (Person <= 0) or (Partner <= 0) or (Person = Partner) then
    raise Exception.Create(DMEheUngueltig);
  SetLength(Werte, ADaten.FieldCount);
  for I := 0 to ADaten.FieldCount - 1 do
    if (ADaten.Fields[I].FieldKind = fkData) and not ADaten.Fields[I].ReadOnly then
      Werte[I] := ADaten.Fields[I].Value;
  Ehen := TTable.Create(nil);
  Datenbank := nil;
  Gepostet := False;
  IsolationGeaendert := False;
  AlteIsolation := tiDirtyRead;
  try
    Ehen.SessionName := TTable(ADaten).SessionName;
    Ehen.DatabaseName := TTable(ADaten).DatabaseName;
    Ehen.TableName := TTable(ADaten).TableName;
    Ehen.IndexName := DSIndexNummer;
    Ehen.Open;
    Datenbank := TTable(ADaten).OpenDatabase;
    if Datenbank.InTransaction then raise Exception.Create(DMEheTransaktion);
    AlteIsolation := Datenbank.TransIsolation;
    Datenbank.TransIsolation := tiDirtyRead;
    IsolationGeaendert := True;
    Datenbank.StartTransaction;
    try
      Vorwaerts := AnzahlVerbindungen(Person, Partner);
      Rueckwaerts := AnzahlVerbindungen(Partner, Person);
      if (WarInsert and (Vorwaerts <> 0)) or
        (not WarInsert and (Vorwaerts <> 1)) or (Rueckwaerts > 1) then
        raise Exception.Create(DMEheMehrdeutig);
      ADaten.Post;
      Gepostet := True;
      if Rueckwaerts = 0 then
      begin
        Ehen.Append;
        Ehen.FieldByName(DSFeldNummer).AsInteger := Partner;
        Ehen.FieldByName(DSFeldEhepartner).AsInteger := Person;
      end
      else
      begin
        Ehen.FindKey([Partner]);
        while Ehen.FieldByName(DSFeldEhepartner).AsInteger <> Person do
          Ehen.Next;
        Ehen.Edit;
      end;
      for I := Low(DSFelderEheSpiegel) to High(DSFelderEheSpiegel) do
        Ehen.FieldByName(DSFelderEheSpiegel[I]).Value :=
          ADaten.FieldByName(DSFelderEheSpiegel[I]).Value;
      Ehen.Post;
      Datenbank.Commit;
    except
      if Ehen.State in [dsEdit, dsInsert] then Ehen.Cancel;
      if Datenbank.InTransaction then Datenbank.Rollback;
      if Gepostet or not (ADaten.State in [dsEdit, dsInsert]) then
      begin
        ADaten.Refresh;
        if WarInsert then
          ADaten.Append
        else
        begin
          if not ADaten.Locate(DSFeldEheDatensatz, DatensatzNummer, []) then
            raise Exception.Create(DMEheWiederherstellung);
          ADaten.Edit;
        end;
        for I := 0 to ADaten.FieldCount - 1 do
          if (ADaten.Fields[I].FieldKind = fkData) and not ADaten.Fields[I].ReadOnly then
            ADaten.Fields[I].Value := Werte[I];
      end;
      raise;
    end;
  finally
    try
      Ehen.Free;
    finally
      if Datenbank <> nil then
      begin
        if IsolationGeaendert then Datenbank.TransIsolation := AlteIsolation;
        TTable(ADaten).CloseDatabase(Datenbank);
      end;
    end;
  end;
end;

procedure TDataModule2.EntfernePartnerverbindung(APartner: Integer);
var
  Ehen: TTable;
  Datenbank: TDatabase;
  Person: Integer;
  AlteIsolation: TTransIsolation;
  IsolationGeaendert: Boolean;

  function EntferneRichtung(AVon, ANach: Integer): Integer;
  begin
    Result := 0;
    if not Ehen.FindKey([AVon]) then Exit;
    while not Ehen.Eof and
      (Ehen.FieldByName(DSFeldNummer).AsInteger = AVon) do
      if Ehen.FieldByName(DSFeldEhepartner).AsInteger = ANach then
      begin
        Ehen.Delete;
        Inc(Result);
      end
      else
        Ehen.Next;
  end;

begin
  Person := tblPersonenNummer.AsInteger;
  if (Person <= 0) or (APartner <= 0) or (Person = APartner) then Exit;
  if tblEhen.State in [dsEdit, dsInsert] then
    if tblEhen.Modified then
      SpeichereEheFallsNoetig(tblEhen)
    else
      tblEhen.Cancel;
  Ehen := TTable.Create(nil);
  Datenbank := nil;
  IsolationGeaendert := False;
  AlteIsolation := tiDirtyRead;
  try
    Ehen.SessionName := tblEhen.SessionName;
    Ehen.DatabaseName := tblEhen.DatabaseName;
    Ehen.TableName := tblEhen.TableName;
    Ehen.IndexName := DSIndexNummer;
    Ehen.Open;
    Datenbank := tblEhen.OpenDatabase;
    if Datenbank.InTransaction then raise Exception.Create(DMEheTransaktion);
    AlteIsolation := Datenbank.TransIsolation;
    Datenbank.TransIsolation := tiDirtyRead;
    IsolationGeaendert := True;
    Datenbank.StartTransaction;
    try
      if EntferneRichtung(Person, APartner) > 0 then
        EntferneRichtung(APartner, Person);
      Datenbank.Commit;
    except
      if Datenbank.InTransaction then Datenbank.Rollback;
      raise;
    end;
  finally
    try
      Ehen.Free;
    finally
      if Datenbank <> nil then
      begin
        if IsolationGeaendert then Datenbank.TransIsolation := AlteIsolation;
        tblEhen.CloseDatabase(Datenbank);
      end;
    end;
  end;
  tblEhen.Refresh;
end;

procedure TDataModule2.BereiteSuchtrefferVor(const AIndex: string);
begin
  tblPersonen6.Refresh;
  tblPersonen6.Open;
  tblPersonen6.IndexName := AIndex;
  tblPersonen6.Open;
end;

procedure TDataModule2.SetzeAuswahlJahresfilter(AJahr: Integer);
begin
  tblPersonen6.Filter := jahrFilterText(AJahr);
  tblPersonen6.Filtered := True;
end;

procedure TDataModule2.BereiteAuswahllisteVor(const AIndex: string);
begin
  tblPersonen6.IndexName := AIndex;
  tblPersonen.Refresh;
  tblPersonen2.Refresh;
  tblPersonen6.Refresh;
  tblPersonen5.Refresh;
  tblPersonen7.Open;
  tblPersonen7.Refresh;
end;

procedure TDataModule2.SucheAuswahlNummer(ANummer: Integer);
begin
  tblPersonen6.IndexName := '';
  tblPersonen6.FindKey([ANummer]);
end;

procedure TDataModule2.SucheAuswahlNamen(const AIndex, AName, AVorname: string);
var
  Bookmark: TBookmark;
  NamexField, FamiliennameField, AliasField: TField;
  NamexTeile: TNamexTeile;
  Familienname, Alias: string;

  function FieldText(AField: TField): string;
  begin
    if (AField = nil) or AField.IsNull then Result := ''
    else Result := AField.AsString;
  end;

  function MatchesCurrentPerson: Boolean;
  begin
    Familienname := FieldText(FamiliennameField);
    Alias := FieldText(AliasField);
    if NamexField <> nil then
    begin
      ZerlegeNamex(NamexField.AsString, NamexTeile);
      if Familienname = '' then Familienname := NamexTeile.Familienname;
      if Alias = '' then Alias := NamexTeile.Alias;
    end;
    Result := PersonenNameSuchePasst(tblPersonen6Name.AsString,
      tblPersonen6Vornamen.AsString, Familienname, Alias, AName, AVorname);
  end;

begin
  tblPersonen6.IndexName := AIndex;
  tblPersonen6.FindNearest([AName, AVorname]);
  if tblPersonen6.IsEmpty then Exit;
  NamexField := tblPersonen6.FindField('Namex');
  FamiliennameField := tblPersonen6.FindField('Familienname');
  AliasField := tblPersonen6.FindField('AKA');
  Bookmark := tblPersonen6.GetBookmark;
  try
    if MatchesCurrentPerson then Exit;
    tblPersonen6.First;
    while not tblPersonen6.Eof do
    begin
      if MatchesCurrentPerson then Exit;
      tblPersonen6.Next;
    end;
    if tblPersonen6.BookmarkValid(Bookmark) then
      tblPersonen6.GotoBookmark(Bookmark);
  finally
    tblPersonen6.FreeBookmark(Bookmark);
  end;
end;

procedure TDataModule2.SucheAuswahlBuchstaben(const ABuchstabe: string);
begin
  tblPersonen6.FindNearest([ABuchstabe]);
end;

function TDataModule2.PositioniereAuswahlperson(ANummer: Integer): Boolean;
begin
  Result := tblPersonenNummer.AsInteger > 0;
  if Result then
  begin
    tblPersonen.IndexName := '';
    tblPersonen.FindKey([ANummer]);
  end;
end;

procedure TDataModule2.PositionierePersonenNachImport(var AHoechsteNummer: Integer);
begin
  tblPersonen.Open;
  tblPersonen.IndexName := '';
  tblPersonen.Last;
  AHoechsteNummer := tblPersonenNummer.AsInteger;
  tblPersonen.First;
end;

procedure TDataModule2.OeffneNachDOSImport;
begin
  tblNummernReserve.Open;
  tblEhen.Open;
end;

procedure TDataModule2.OeffneEhenNachOSImport;
begin
  tblEhen.Close;
  tblEhen.Open;
end;

function TDataModule2.SucheHausnamen(const AName: string): Boolean;
begin
  Result := False;
  tblPersonen.First;
  repeat
    if Trim(tblPersonenHausname.AsString) = Trim(AName) then
    begin
      Result := True;
      Break;
    end;
    tblPersonen.Next;
  until tblPersonen.Eof;
end;

procedure TDataModule2.PositionierePerson(ANummer: Integer);
var
  tblPersonen: TTable;
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPersonen.FindKey([ANummer]);
end;

function TDataModule2.FindePerson(ANummer: Integer;
  ANummernindex: Boolean): Boolean;
begin
  if ANummernindex then tblPersonen.IndexName := '';
  Result := tblPersonen.FindKey([ANummer]);
end;

procedure TDataModule2.BereiteKindPartnerSucheVor;
begin
  tblPersonen5.Open;
  tblPersonen5.IndexName := '';
end;

function TDataModule2.LeseKindPartnerNamen(ANummer: Integer;
  out AName, AVorname: string): Boolean;
begin
  Result := tblPersonen5.FindKey([ANummer]);
  if Result then
  begin
    AName := tblPersonen5Name.AsString;
    AVorname := tblPersonen5Vornamen.AsString;
  end;
end;

procedure TDataModule2.LeseAktuellenPersonennamen(out AName, AVorname: string);
begin
  AName := tblPersonenName.AsString;
  AVorname := tblPersonenVornamen.AsString;
end;

function TDataModule2.LeseFamilienblattPerson7: TFamilienblattAdoptivPerson;
begin
  Result.Vorhanden := True;
  Result.Name := tblPersonen7Name.AsString;
  Result.Vornamen := tblPersonen7Vornamen.AsString;
  Result.Beruf := tblPersonen7Beruf.AsString;
end;

function TDataModule2.LeseFamilienblattVerwandtenAdoptiveltern(
  out ADaten: TFamilienblattAdoptivEltern): Boolean;
begin
  tblOrte.IndexName := '';
  ADaten.Vater.Vorhanden := False;
  ADaten.Mutter.Vorhanden := False;
  Result := tblPersonen7.FindKey([tblPersonen6Nummer.AsInteger]);
  if not Result then Exit;
  if tblPersonen7Kistat.AsString <> '' then
  begin
    tblAdoptionen.Open;
    tblAdoptionen.IndexName := '';
    if tblAdoptionen.FindKey([tblPersonen6Nummer.AsInteger]) then
      if tblPersonen7.FindKey([tblAdoptionenAv.AsInteger]) then
      begin
        ADaten.Vater := LeseFamilienblattPerson7;
        tblPersonen7.FindKey([tblAdoptionenAm.AsInteger]);
        if tblPersonen7.FindKey([tblAdoptionenAm.AsInteger]) then
          ADaten.Mutter := LeseFamilienblattPerson7;
      end;
  end;
end;

function TDataModule2.LeseFamilienblattAdoptivkinder: TFamilienblattAdoptivPersonen;
var
  Anzahl: Integer;
begin
  SetLength(Result, 0);
  tblAdoptionen.Open;
  if UpperCase(tblPersonen6Geschlecht.AsString) = 'M' then
    tblAdoptionen.IndexName := DSIndexAdoptivvater;
  if UpperCase(tblPersonen6Geschlecht.AsString) = 'W' then
    tblAdoptionen.IndexName := DSIndexAdoptivmutter;
  if tblAdoptionen.FindKey([tblPersonen6Nummer.AsInteger]) then
  begin
    repeat
      if tblPersonen7.FindKey([tblAdoptionenNummer.AsInteger]) then
      begin
        Anzahl := Length(Result);
        SetLength(Result, Anzahl + 1);
        Result[Anzahl] := LeseFamilienblattPerson7;
      end;
      tblAdoptionen.Next;
      if tblAdoptionen.Eof then Break;
    until (tblAdoptionenAv.AsInteger <> tblPersonen6Nummer.AsInteger) and
      (tblAdoptionenAm.AsInteger <> tblPersonen6Nummer.AsInteger);
  end;
end;

function TDataModule2.BeginneFamilienblattVerwandtenEhen: Boolean;
begin
  tblEhen4.Open;
  tblEhen4.IndexName := DSIndexNummer;
  tblPersonen7.IndexName := '';
  Result := tblEhen4.FindKey([tblPersonen6Nummer.AsInteger]);
end;

function TDataModule2.LeseFamilienblattVerwandtenEhezeile(
  out AEhe: TFamilienblattEheDaten;
  out APartner: TFamilienblattEhepartner): Boolean;
begin
  Result := (not tblEhen4.Eof) and
    (tblEhen4Nummer.AsInteger = tblPersonen6Nummer.AsInteger);
  if Result then
  begin
    AEhe := LeseFamilienblattVerwandtenEhe;
    APartner := LeseFamilienblattVerwandtenEhepartner;
  end;
end;

procedure TDataModule2.NaechsteFamilienblattVerwandtenEhe;
begin
  tblEhen4.Next;
end;

function TDataModule2.LeseFamilienblattVerwandtenEhepartner: TFamilienblattEhepartner;
var
  Nummer: Integer;

  procedure LesePerson(out APerson: TFamilienblattAdoptivPerson);
  begin
    APerson.Vorhanden := True;
    APerson.Name := tblPersonen7Name.AsString;
    APerson.Vornamen := tblPersonen7Vornamen.AsString;
    APerson.Beruf := tblPersonen7Beruf.AsString;
  end;
begin
  Result.Gefunden := tblPersonen7.FindKey([tblEhen4Epnum.AsInteger]);
  if Result.Gefunden then LesePerson(Result.Partner);
  Nummer := tblPersonen7Nummer.AsInteger;
  Result.Vater.Vorhanden := False;
  Result.Mutter.Vorhanden := False;
  if (tblPersonen7Vater.AsInteger > 0) or (tblPersonen7Mutter.AsInteger > 0) then
  begin
    if tblPersonen7Vater.AsInteger > 0 then
    begin
      tblPersonen7.FindKey([tblPersonen7Vater.AsInteger]);
      LesePerson(Result.Vater);
      tblPersonen7.FindKey([Nummer]);
    end;
    if tblPersonen7Mutter.AsInteger > 0 then
    begin
      tblPersonen7.FindKey([tblPersonen7Mutter.AsInteger]);
      LesePerson(Result.Mutter);
    end;
    tblPersonen7.FindKey([Nummer]);
  end;
  Result.Leben.Gebtag := tblPersonen7Gebtag.AsString;
  Result.Leben.Gebmonat := tblPersonen7Gebmonat.AsString;
  Result.Leben.Gebjahr := tblPersonen7Gebjahr.AsString;
  Result.Leben.Gebort := tblPersonen7Gebort.AsString;
  Result.Leben.Tauftag := tblPersonen7Tauftag.AsString;
  Result.Leben.Taufmonat := tblPersonen7Taufmonat.AsString;
  Result.Leben.Taufjahr := tblPersonen7Taufjahr.AsString;
  Result.Leben.Taufort := tblPersonen7Taufort.AsString;
  Result.Leben.Sttag := tblPersonen7Sttag.AsString;
  Result.Leben.Stmonat := tblPersonen7Stmonat.AsString;
  Result.Leben.Stjahr := tblPersonen7Stjahr.AsString;
  Result.Leben.Stort := tblPersonen7Stort.AsString;
end;

function TDataModule2.LeseFamilienblattVerwandtenEhe: TFamilienblattEheDaten;
begin
  Result.Verbindung := tblEhen4Verbind.AsString;
  Result.SaTag := tblEhen4Satag.AsString;
  Result.SaMonat := tblEhen4Samonat.AsString;
  Result.SaJahr := tblEhen4Sajahr.AsString;
  Result.SaOrt := tblEhen4Saort.AsString;
  Result.HTag := tblEhen4Htag.AsString;
  Result.HMonat := tblEhen4Hmonat.AsString;
  Result.HJahr := tblEhen4Hjahr.AsString;
  Result.HOrt := tblEhen4Hort.AsString;
end;

function TDataModule2.LeseFamilienblattVerwandtenLeben: TFamilienblattLebensdaten;
begin
  Result.Gebtag := tblPersonen6Gebtag.AsString;
  Result.Gebmonat := tblPersonen6Gebmonat.AsString;
  Result.Gebjahr := tblPersonen6Gebjahr.AsString;
  Result.Gebort := tblPersonen6Gebort.AsString;
  Result.Gebquelle := tblPersonen6Quelleg.AsString;
  Result.Tauftag := tblPersonen6Tauftag.AsString;
  Result.Taufmonat := tblPersonen6Taufmonat.AsString;
  Result.Taufjahr := tblPersonen6Taufjahr.AsString;
  Result.Taufort := tblPersonen6Taufort.AsString;
  Result.Taufquelle := tblPersonen6Quellet.AsString;
  Result.Taufpaten := tblPersonen6Taufpat.AsString;
  Result.Sttag := tblPersonen6Sttag.AsString;
  Result.Stmonat := tblPersonen6Stmonat.AsString;
  Result.Stjahr := tblPersonen6Stjahr.AsString;
  Result.Stort := tblPersonen6Stort.AsString;
  Result.Stquelle := tblPersonen6Quelles.AsString;
  Result.Todesursache := tblPersonen6Todesurs.AsString;
  Result.Alter := tblPersonen6Alter.AsString;
  Result.Begtag := tblPersonen6Begtag.AsString;
  Result.Begmonat := tblPersonen6Begmonat.AsString;
  Result.Begjahr := tblPersonen6Begjahr.AsString;
  Result.Begort := tblPersonen6Begort.AsString;
  Result.Begquelle := tblPersonen6Quelleb.AsString;
  Result.Lebensort := tblPersonen6Lebensort.AsString;
end;

procedure TDataModule2.BereiteFamilienblattOrtVor(AArt: TFamilienblattOrtAktion;
  const AOrt: string);
begin
  if AArt = foaGeburt then
    tblOrte.IndexName := ''
  else
    tblOrte.FindKey([AOrt]);
end;

function TDataModule2.LeseFamilienblattVerwandtenKopf: TFamilienblattVerwandtenKopf;
begin
  Result.Nummer := tblPersonen6Nummer.AsInteger;
  Result.Name := tblPersonen6Name.AsString;
  Result.Vornamen := tblPersonen6Vornamen.AsString;
  Result.Religion := tblPersonen6Religion.AsString;
  Result.ID := tblPersonen6IDNR.AsString;
  Result.Quelle := tblPersonen6Quelle.AsString;
  Result.Schreibweisen := tblPersonen6Namex.AsString;
  Result.Beruf := tblPersonen6Beruf.AsString;
  Result.Hausname := tblPersonen6Hausname.AsString;
end;

function TDataModule2.LeseFamilienblattPersonZusatz: TFamilienblattPersonZusatz;
begin
  Result.Quelle := tblPersonenQuelle.AsString;
  Result.Schreibweisen := tblPersonenNamex.AsString;
end;

function TDataModule2.LeseFamilienblattVerwandtenKommentar: string;
begin
  Result := tblPersonen6Kommentar.AsString;
end;

function TDataModule2.LeseFamilienblattKommentar: string;
begin
  Result := tblPersonenKommentar.AsString;
end;

function TDataModule2.LeseFamilienblattLebensdaten: TFamilienblattLebensdaten;
begin
  Result.Gebtag := tblPersonenGebtag.AsString;
  Result.Gebmonat := tblPersonenGebmonat.AsString;
  Result.Gebjahr := tblPersonenGebjahr.AsString;
  Result.Gebort := tblPersonenGebort.AsString;
  Result.Gebquelle := tblPersonenQuelleg.AsString;
  Result.Tauftag := tblPersonenTauftag.AsString;
  Result.Taufmonat := tblPersonenTaufmonat.AsString;
  Result.Taufjahr := tblPersonenTaufjahr.AsString;
  Result.Taufort := tblPersonenTaufort.AsString;
  Result.Taufquelle := tblPersonenQuellet.AsString;
  Result.Taufpaten := tblPersonenTaufpat.AsString;
  Result.Sttag := tblPersonenSttag.AsString;
  Result.Stmonat := tblPersonenStmonat.AsString;
  Result.Stjahr := tblPersonenStjahr.AsString;
  Result.Stort := tblPersonenStort.AsString;
  Result.Stquelle := tblPersonenQuelles.AsString;
  Result.Todesursache := tblPersonenTodesurs.AsString;
  Result.Alter := tblPersonenAlter.AsString;
  Result.Begtag := tblPersonenBegtag.AsString;
  Result.Begmonat := tblPersonenBegmonat.AsString;
  Result.Begjahr := tblPersonenBegjahr.AsString;
  Result.Begort := tblPersonenBegort.AsString;
  Result.Begquelle := tblPersonenQuelleb.AsString;
  Result.Lebensort := tblPersonenLebensort.AsString;
end;

function TDataModule2.LeseFamilienblattPersonKopf: TFamilienblattPersonKopf;
begin
  Result.Name := tblPersonenName.AsString;
  Result.Vornamen := tblPersonenVornamen.AsString;
  Result.ID := tblPersonenIDNR.AsString;
  Result.Religion := tblPersonenReligion.AsString;
  Result.Beruf := tblPersonenBeruf.AsString;
  Result.Hausname := tblPersonenHausname.AsString;
  Result.Geburtsjahr := tblPersonenGebjahr.AsString;
  Result.Sterbejahr := tblPersonenStjahr.AsString;
end;

function TDataModule2.LeseFamilienblattAdoption(ANummer: Integer;
  out ADaten: TFamilienblattAdoptivEltern): Boolean;

  procedure LeseElternteil(AElternNummer: Integer;
    out APerson: TFamilienblattAdoptivPerson);
  begin
    APerson.Vorhanden := AElternNummer > 0;
    if not APerson.Vorhanden then Exit;
    tblPersonen7.FindKey([AElternNummer]);
    APerson.Name := tblPersonen7Name.AsString;
    APerson.Vornamen := tblPersonen7Vornamen.AsString;
    APerson.Beruf := tblPersonen7Beruf.AsString;
  end;
begin
  tblPersonen7.Open;
  tblPersonen7.IndexName := '';
  tblPersonen7.FindKey([ANummer]);
  tblAdoptionen.Open;
  tblAdoptionen.IndexName := '';
  Result := tblAdoptionen.FindKey([ANummer]);
  if Result then
  begin
    LeseElternteil(tblAdoptionenAv.AsInteger, ADaten.Vater);
    LeseElternteil(tblAdoptionenAm.AsInteger, ADaten.Mutter);
  end;
end;

function TDataModule2.PositioniereFamilienblattStartElternteil(
  AVater: Boolean): Boolean;
var
  Nummer: Integer;
begin
  if AVater then tblPersonen6.IndexName := '';
  tblPersonen6.First;
  if AVater then
    Nummer := tblPersonenVater.AsInteger
  else
    Nummer := tblPersonenMutter.AsInteger;
  Result := (Nummer > 0) and tblPersonen6.FindKey([Nummer]);
end;

function TDataModule2.LeseFamilienblattElternEhe(
  out ADaten: TFamilienblattEheDaten): Boolean;
begin
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;
  Result := tblEhen2.FindKey([tblPersonenVater.AsInteger]);
  if Result then Result := tblEhen2Epnum.AsInteger = tblPersonenMutter.AsInteger;
  if not Result then Exit;
  ADaten.Verbindung := tblEhen2Verbind.AsString;
  ADaten.HTag := tblEhen2Htag.AsString;
  ADaten.HMonat := tblEhen2Hmonat.AsString;
  ADaten.HJahr := tblEhen2Hjahr.AsString;
  ADaten.HOrt := tblEhen2Hort.AsString;
  ADaten.HQuelle := tblEhen2Hqu.AsString;
  ADaten.SchTag := tblEhen2Schtag.AsString;
  ADaten.SchMonat := tblEhen2Schmonat.AsString;
  ADaten.SchJahr := tblEhen2Schjahr.AsString;
  ADaten.SchOrt := tblEhen2Schort.AsString;
end;

function TDataModule2.LeseFamilienblattEhe: TFamilienblattEheDaten;
begin
  Result.Verbindung := tblEhenVerbind.AsString;
  Result.HTag := tblEhenHtag.AsString;
  Result.HMonat := tblEhenHmonat.AsString;
  Result.HJahr := tblEhenHjahr.AsString;
  Result.HOrt := tblEhenHort.AsString;
  Result.HTrauzeugen := tblEhenTrauz.AsString;
  Result.HQuelle := tblEhenHqu.AsString;
  Result.SaTag := tblEhenSatag.AsString;
  Result.SaMonat := tblEhenSamonat.AsString;
  Result.SaJahr := tblEhenSajahr.AsString;
  Result.SaOrt := tblEhenSaort.AsString;
  Result.SaTrauzeugen := tblEhenSatrauz.AsString;
  Result.SaQuelle := tblEhenSaqu.AsString;
  Result.SchTag := tblEhenSchtag.AsString;
  Result.SchMonat := tblEhenSchmonat.AsString;
  Result.SchJahr := tblEhenSchjahr.AsString;
  Result.SchOrt := tblEhenSchort.AsString;
  Result.SchQuelle := tblEhenSchqu.AsString;
end;

procedure TDataModule2.SetzeHausnamenfilter(const AName: string);
begin
  tblPersonen.Filter := DSFilterHausname + QuotedStr(AName);
  tblPersonen.Filtered := True;
  tblPersonen6.Filter := DSFilterHausname + QuotedStr(AName);
  tblPersonen6.Filtered := True;
end;

procedure TDataModule2.BereitePartnersucheVor;
begin
  tblPersonen6.Open;
  tblPersonen6.IndexName := '';
  tblPersonen6.First;
  tblEhen3.Open;
  tblEhen3.MasterSource := dscPersonen6;
  tblEhen3.MasterFields := 'nummer';
  tblEhen3.IndexName := DSIndexNummer;
  tblEhen3.First;
  tblPersonen7.Open;
  tblPersonen7.IndexName := '';
  tblPersonen7.First;
end;

procedure TDataModule2.DurchlaufePartnersuche(const AName, AVorname: string;
  AEmpfaenger: TPartnersucheEmpfaenger;
  AMannPruefen: TPartnersucheMannPruefen;
  AVornamePruefen: TPartnersucheVornamePruefen);
var
  Daten: TPartnersucheDaten;
begin
  tblPersonen6.First;
  while not tblPersonen6.Eof do
  begin
    if AMannPruefen(AName, tblPersonen6Name.AsString,
      tblPersonen6Geschlecht.AsString) and (tblEhen3.RecordCount > 0) then
    begin
      tblEhen3.First;
      while not tblEhen3.Eof do
      begin
        tblPersonen7.FindKey([tblEhen3Epnum.AsInteger]);
        if AVornamePruefen(AVorname,
          tblPersonen7Vornamen.AsString) then
        begin
          Daten.Nummer := tblPersonen7Nummer.AsInteger;
          Daten.Name := tblPersonen7Name.AsString;
          Daten.Vornamen := tblPersonen7Vornamen.AsString;
          Daten.Namex := tblPersonen7Namex.AsString;
          Daten.Beruf := tblPersonen7Beruf.AsString;
          Daten.Lebensort := tblPersonen7Lebensort.AsString;
          Daten.Gebort := tblPersonen7Gebort.AsString;
          Daten.Stort := tblPersonen7Stort.AsString;
          Daten.Gebjahr := tblPersonen7Gebjahr.AsString;
          Daten.Taufjahr := tblPersonen7Taufjahr.AsString;
          Daten.Stjahr := tblPersonen7Stjahr.AsString;
          Daten.Begjahr := tblPersonen7Begjahr.AsString;
          Daten.SaJahr := tblEhen3Sajahr.AsString;
          Daten.Verbindung := tblEhen3Verbind.AsString;
          Daten.HJahr := tblEhen3Hjahr.AsString;
          AEmpfaenger(Daten);
        end;
        tblEhen3.Next;
      end;
    end;
    tblPersonen6.Next;
  end;
end;

procedure TDataModule2.SchliessePartnersucheAb(ANummer: Integer);
begin
  tblEhen3.MasterSource := nil;
  tblPersonen.IndexName := '';
  tblPersonen.First;
  tblPersonen.FindKey([ANummer]);
end;

procedure TDataModule2.LoeschePersonMitBeziehungen(ANummer: Integer;
  const AGeschlecht: string);
begin
  tblEhen.First;
  while not tblEhen.Eof do tblEhen.Delete;
  tblEhen.MasterSource := nil;
  tblEhen.IndexName := DSIndexEhepartner;
  tblEhen.First;
  if tblEhen.FindKey([ANummer]) then
    while not tblEhen.Eof and
      (tblEhenEpnum.AsInteger = tblPersonenNummer.AsInteger) do
      tblEhen.Delete;
  tblEhen.IndexName := DSIndexNummer;
  tblEhen.MasterSource := dscPersonen;
  if AGeschlecht = 'M' then
  begin
    tblPersonen.IndexName := DSIndexVater;
    tblPersonen.First;
    if tblPersonen.FindKey([ANummer]) then
      while tblPersonenVater.AsInteger = ANummer do
      begin
        tblPersonen.Edit;
        tblPersonenVater.AsInteger := 0;
        if not tblPersonen.FindKey([ANummer]) then Break;
        if tblPersonen.Eof then Break;
      end;
  end
  else if AGeschlecht = 'W' then
  begin
    tblPersonen.IndexName := DSIndexMutter;
    tblPersonen.First;
    if tblPersonen.FindKey([ANummer]) then
      while tblPersonenMutter.AsInteger = ANummer do
      begin
        tblPersonen.Edit;
        tblPersonenMutter.AsInteger := 0;
        if not tblPersonen.FindKey([ANummer]) then Break;
        if tblPersonen.Eof then Break;
      end;
  end;
  tblPersonen.IndexName := '';
  if not tblNummernReserve.FindKey([ANummer]) then
  begin
    tblNummernReserve.Append;
    tblNummernReserveNum.AsInteger := ANummer;
    tblNummernReserve.Post;
  end;
  tblPersonen.FindKey([ANummer]);
  tblPersonen.Delete;
end;

procedure TDataModule2.AktualisierePersonenNachLoeschung;
begin
  tblPersonen6.Open;
  tblPersonen6.Refresh;
  tblPersonen5.Open;
  tblPersonen5.Refresh;
  tblPersonen7.Open;
  tblPersonen7.Refresh;
end;

procedure TDataModule2.BeginneBearbeitungsmodus;
begin
  tblPersonen.Edit;
  tblEhen.Edit;
end;

function TDataModule2.SpeichereVorProgrammende: Boolean;
begin
  if tblPersonen.State in [dsEdit, dsInsert] then
    try
      tblPersonen.Post;
    except
    end;
  if tblEhen.State in [dsEdit, dsInsert] then
    if (tblEhenNummer.AsInteger > 0) or (tblEhenEpnum.AsInteger > 0) then
      try
        tblEhen.Post;
      except
      end;
  Result := tblPersonenNummer.AsInteger > 0;
end;

procedure TDataModule2.SchliesseTabellenBeiProgrammende;
begin
  tblPersonen.Close;
  tblNummernReserve.Close;
  tblEhen.Close;
  tblFokoMitglieder.Close;
  tblBerufe.Close;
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
      if not ((Komponente is TTable) or (Komponente is TQuery)) then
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
  if ProgrammarbeitAktiv or (FPersonenLadevorgangTiefe > 0) or
     (FSicherungsWiederherstellungTiefe > 0) or
     FSpitzbasisScanAktiv or FOrtAktiv or (FOrtScan <> nil) then Exit;
  for I := 0 to Session.DatabaseCount - 1 do
    if Session.Databases[I].InTransaction then Exit;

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
        { Abhaengige Tabellen vor ihren Master-Tabellen schliessen. }
        for I := Liste.Count - 1 downto 0 do
        begin
          TLeerlaufDataSet(Liste[I]).Schliessen;
          Geschlossen.Add(Liste[I]);
        end;
      except
        { Bei einem Fehler den bisherigen Zustand wiederherstellen. }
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
  FreeAndNil(FLeerlaufZustaende);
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

procedure TDataModule2.SpeichereEingegebenenNachnamen(const AName: string);
begin
  if not tblNachnamen.FindKey([AName]) then
    RegistrierePersonenname(AName);
  tblPersonen.Edit;
  tblPersonenName.AsString := AName;
  tblPersonen.Post;
end;

function TDataModule2.PersonennameVollstaendig: Boolean;
begin
  Result := (tblPersonenName.AsString <> '') and
    (tblPersonenVornamen.AsString <> '');
end;

function TDataModule2.AktuellerPersonenname: string;
begin
  Result := tblPersonenName.AsString;
end;

procedure TDataModule2.BeginnePersonennameSpeichern(var AHoechsteNummer: Integer);
begin
  if tblPersonenNummer.AsInteger = 0 then
  begin
    tblPersonen.Edit;
    if tblNummernReserve.RecordCount > 0 then
    begin
      tblNummernReserve.First;
      tblPersonenNummer.AsInteger := tblNummernReserveNum.AsInteger;
      tblNummernReserve.Delete;
      if tblPersonenNummer.AsInteger > AHoechsteNummer then
        AHoechsteNummer := tblPersonenNummer.AsInteger;
    end
    else
    begin
      tblPersonenNummer.AsInteger := AHoechsteNummer + 1;
      Inc(AHoechsteNummer);
    end;
  end
  else
    tblPersonen.Edit;
end;

procedure TDataModule2.SpeicherePersonenname(ANameGewaehlt: Boolean;
  const AName: string);
begin
  if ANameGewaehlt then tblPersonenName.AsString := AName;
  tblPersonen.Post;
end;

procedure TDataModule2.SchliessePersonennameAb(const AName: string);
begin
  tblNachnamen.Open;
  tblNachnamen.IndexName := '';
  tblNachnamen.First;
  if (Trim(AName) <> '') and not tblNachnamen.FindKey([AName]) then
    RegistrierePersonenname(AName);
  if tblNummernReserve.FindKey([tblPersonenNummer.AsInteger]) then
    tblNummernReserve.Delete;
end;

procedure TDataModule2.SpeicherePersonenort(AFeld: TField; const AOrt: string;
  AUnveraendert: Boolean; var AHoechsteNummer: Integer);
begin
  if (AFeld = nil) or (AFeld.DataSet <> tblPersonen) then Exit;
  if (tblPersonenName.AsString = '') or
     (tblPersonenVornamen.AsString = '') then Exit;
  if (AFeld.AsString = AOrt) and AUnveraendert then Exit;
  if tblPersonenNummer.AsInteger = 0 then
  begin
    tblPersonen.Edit;
    if tblNummernReserve.RecordCount > 0 then
    begin
      tblNummernReserve.First;
      tblPersonenNummer.AsInteger := tblNummernReserveNum.AsInteger;
      tblNummernReserve.Delete;
      if tblPersonenNummer.AsInteger > AHoechsteNummer then
        AHoechsteNummer := tblPersonenNummer.AsInteger;
    end
    else
    begin
      Inc(AHoechsteNummer);
      tblPersonenNummer.AsInteger := AHoechsteNummer;
    end;
  end;
  tblPersonen.Edit;
  AFeld.AsString := AOrt;
  tblPersonen.Post;
  RegistriereOrt(AOrt);
end;

procedure TDataModule2.VergibFehlendePersonennummer(var AHoechsteNummer: Integer);
begin
  if tblPersonenNummer.AsInteger - 1 < 0 then
  begin
    tblPersonen.Edit;
    tblNummernReserve.First;
    if tblNummernReserve.RecordCount > 0 then
    begin
      if tblNummernReserveNum.AsInteger > 0 then
      begin
        tblPersonenNummer.AsInteger := tblNummernReserveNum.AsInteger;
        tblNummernReserve.Delete;
        if tblPersonenNummer.AsInteger > AHoechsteNummer then
          AHoechsteNummer := tblPersonenNummer.AsInteger;
      end;
    end
    else
    begin
      tblPersonenNummer.AsInteger := AHoechsteNummer + 1;
      Inc(AHoechsteNummer);
    end;
  end;
end;

procedure TDataModule2.OrdneEhenUndKinder(AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);
var
  Personennummer, Laufnummer: Integer;

  procedure Fortschritt;
  begin
    if Assigned(AFortschritt) then AFortschritt(Laufnummer);
    Inc(Laufnummer);
  end;

  procedure SchreibeKind(AGruppe: Integer);
  begin
    tblPersonen.Edit;
    tblPersonenIndj.AsString := ARegeln.Indexjahr(
      tblPersonenGebjahr.AsString, tblPersonenTaufjahr.AsString);
    tblPersonenIndt.AsString := ARegeln.NaechsteNummer(AGruppe);
    tblPersonen.Post;
  end;
begin
  Personennummer := tblPersonenNummer.AsInteger;
  Laufnummer := 1;
  tblEhen.MasterSource := nil;
  tblEhen.IndexName := DSIndexEheMh;
  tblEhen.First;
  ARegeln.Beginne(tblEhenNummer.AsInteger);
  while not tblEhen.Eof do
  begin
    Fortschritt;
    tblEhen.Edit;
    tblEhenIndm.AsString := ARegeln.NaechsteNummer(tblEhenNummer.AsInteger);
    tblEhen.Post;
    tblEhen.Next;
  end;
  tblEhen.MasterSource := dscPersonen;
  tblPersonen.DisableControls;
  tblPersonen.IndexName := DSIndexVato;
  tblPersonen.First;
  ARegeln.Beginne(tblPersonenVater.AsInteger);
  while not tblPersonen.Eof do
  begin
    Fortschritt;
    SchreibeKind(tblPersonenVater.AsInteger);
    tblPersonen.Next;
  end;
  tblPersonen.IndexName := DSIndexMuto;
  tblPersonen.First;
  ARegeln.Beginne(tblPersonenMutter.AsInteger);
  while not tblPersonen.Eof do
  begin
    Fortschritt;
    if tblPersonenVater.AsInteger = 0 then
      SchreibeKind(tblPersonenMutter.AsInteger);
    tblPersonen.Next;
  end;
  tblPersonen.IndexName := '';
  tblPersonen.FindKey([Personennummer]);
  tblEhen.EnableControls;
  tblPersonen.EnableControls;
end;

procedure TDataModule2.PruefePlausibilitaetsPartner(ANummer: Integer;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln);
var
  Geschlecht: string;
begin
  if tblEhen.RecordCount <= 0 then Exit;
  Geschlecht := tblPersonenGeschlecht.AsString;
  tblEhen.IndexName := DSIndexNummer;
  tblEhen.First;
  if tblEhen.FindKey([ANummer]) then
    while True do
    begin
      tblPersonen.FindKey([tblEhenEpnum.AsInteger]);
      ARegeln.Partner(ANummer, Geschlecht,
        tblPersonenGeschlecht.AsString, AAnzahl, AZeile);
      tblEhen.Next;
      if tblEhen.Eof or (tblEhenNummer.AsInteger <> ANummer) then Break;
    end;
end;

procedure TDataModule2.LeseElterngeschwister(AVater, AMutter: Integer;
  AEmpfaenger: TElterngeschwisterEmpfaenger);
var
  VatersVater, VatersMutter, MuttersVater, MuttersMutter: Integer;

  procedure LeseEltern(ANummer: Integer; out AElternVater, AElternMutter: Integer);
  begin
    AElternVater := 0;
    AElternMutter := 0;
    if ANummer <= 0 then Exit;
    tblPersonen6.IndexName := '';
    tblPersonen6.First;
    if tblPersonen6.FindKey([ANummer]) then
    begin
      AElternVater := tblPersonen6Vater.AsInteger;
      AElternMutter := tblPersonen6Mutter.AsInteger;
    end;
  end;

  procedure LeseKinder(AElternteil, AAusgeschlossen: Integer;
    AVaterIndex, ADuplikatePruefen: Boolean);
  begin
    if AVaterIndex then
      tblPersonen6.IndexName := DSIndexVater
    else
      tblPersonen6.IndexName := DSIndexMutter;
    tblPersonen6.First;
    if (AElternteil <= 0) or not tblPersonen6.FindKey([AElternteil]) then Exit;
    while not tblPersonen6.Eof do
    begin
      if AVaterIndex then
      begin
        if tblPersonen6Vater.AsInteger <> AElternteil then Break;
      end
      else if tblPersonen6Mutter.AsInteger <> AElternteil then Break;
      AEmpfaenger(tblPersonen6Nummer.AsInteger, AAusgeschlossen,
        tblPersonen6Geschlecht.AsString, ADuplikatePruefen);
      tblPersonen6.Next;
    end;
  end;
begin
  tblPersonen6.Open;
  LeseEltern(AVater, VatersVater, VatersMutter);
  LeseEltern(AMutter, MuttersVater, MuttersMutter);
  LeseKinder(VatersVater, AVater, True, False);
  LeseKinder(VatersMutter, AVater, False, True);
  LeseKinder(MuttersVater, AMutter, True, True);
  LeseKinder(MuttersMutter, AMutter, False, True);
end;

function TDataModule2.LesePlausibilitaetsEhe: TPlausibilitaetsEhe;
begin
  Result.Geburtsjahr := tblPersonenGebjahr.AsString;
  Result.Taufjahr := tblPersonenTaufjahr.AsString;
  Result.Sterbejahr := tblPersonenStjahr.AsString;
  Result.Bestattungsjahr := tblPersonenBegjahr.AsString;
  Result.Heiratsort := tblEhen2Hort.AsString;
  Result.Standesamtsort := tblEhen2Saort.AsString;
  Result.Scheidungsort := tblEhen2Schort.AsString;
  Result.Heiratsjahr := tblEhen2Hjahr.AsString;
  Result.Standesamtsjahr := tblEhen2Sajahr.AsString;
  Result.Scheidungsjahr := tblEhen2Schjahr.AsString;
end;

function TDataModule2.LesePlausibilitaetsElternteil(AVater: Boolean):
  TPlausibilitaetsElternteil;
begin
  if AVater then
    Result.Verweis := tblPersonenVater.AsInteger
  else
    Result.Verweis := tblPersonenMutter.AsInteger;
  Result.Nummer := 0;
  Result.Geschlecht := '';
  if Result.Verweis > 0 then
  begin
    tblPersonen7.FindKey([Result.Verweis]);
    Result.Nummer := tblPersonen7Nummer.AsInteger;
    Result.Geschlecht := tblPersonen7Geschlecht.AsString;
  end;
end;

function TDataModule2.LesePlausibilitaetsLebensdaten: TPlausibilitaetsLebensdaten;
begin
  Result.Lebt := tblPersonenLebt.AsString;
  Result.Geburtsjahr := tblPersonenGebjahr.AsString;
  Result.Taufjahr := tblPersonenTaufjahr.AsString;
  Result.Sterbejahr := tblPersonenStjahr.AsString;
  Result.Sterbemonat := tblPersonenStmonat.AsString;
  Result.Sterbetag := tblPersonenSttag.AsString;
  Result.Sterbeort := tblPersonenStort.AsString;
  Result.Bestattungsjahr := tblPersonenBegjahr.AsString;
  Result.Bestattungsmonat := tblPersonenBegmonat.AsString;
  Result.Bestattungstag := tblPersonenBegtag.AsString;
  Result.Bestattungsort := tblPersonenBegort.AsString;
end;

procedure TDataModule2.LeseGeschwisterFuerElternteil(ANummer, AAndererElternteil,
  AElternteil: Integer; const AArt: string; AElternfeld: TField;
  var AZeile: Integer;
  AEmpfaenger: TGeschwisterRohzeileEmpfaenger);
begin
  repeat
    if AElternfeld.AsInteger <> AElternteil then
      Break;

    if tblPersonen5Nummer.AsInteger <> ANummer then
    begin
      AEmpfaenger(AZeile, tblPersonen5Nummer.AsInteger,
        tblPersonen5Name.AsString,
        tblPersonen5Vornamen.AsString,
        tblPersonen5Namex.AsString,
        tblPersonen5Beruf.AsString,
        tblPersonen5Lebensort.AsString,
        tblPersonen5Gebort.AsString,
        tblPersonen5Stort.AsString,
        tblPersonen5Gebjahr.AsString,
        tblPersonen5Taufjahr.AsString,
        tblPersonen5Stjahr.AsString,
        tblPersonen5Begjahr.AsString, AArt, AAndererElternteil,
        tblPersonen5Vater.AsInteger, tblPersonen5Mutter.AsInteger,
        '');
      Inc(AZeile);
    end;

    tblPersonen5.Next;
  until tblPersonen5.Eof;
end;

procedure TDataModule2.LeseGeschwister(APerson, AVater, AMutter: Integer;
  AEmpfaenger: TGeschwisterRohzeileEmpfaenger);
var
  i, person, vater, mutter, mutter2, zeile: Integer;
  partnerVater, partnerMutter: TStringList;
begin
  person := APerson;
  vater := AVater;
  mutter := AMutter;
  partnerVater := TStringList.Create;
  partnerMutter := TStringList.Create;
  try
  tblNachnamen.Open;
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;

  { The children of the father: the ones of the mother and the others. }
  if vater > 0 then
    if tblEhen2.FindKey([vater]) then
      repeat
        if tblEhen2Nummer.AsInteger <> vater then
          Break;
        if (tblEhen2Epnum.AsInteger > 0) and
           (tblEhen2Epnum.AsInteger <> mutter) and
           (partnerVater.IndexOf(IntToStr(tblEhen2Epnum.AsInteger)) < 0) then
          partnerVater.Add(IntToStr(tblEhen2Epnum.AsInteger));
        tblEhen2.Next;
      until tblEhen2.Eof;

  { The children of the mother. }
  if mutter > 0 then
    if tblEhen2.FindKey([mutter]) then
      repeat
        if tblEhen2Nummer.AsInteger <> mutter then
          Break;
        if (tblEhen2Epnum.AsInteger > 0) and
           (tblEhen2Epnum.AsInteger <> vater) and
           (partnerMutter.IndexOf(IntToStr(tblEhen2Epnum.AsInteger)) < 0) then
          partnerMutter.Add(IntToStr(tblEhen2Epnum.AsInteger));
        tblEhen2.Next;
      until tblEhen2.Eof;

  zeile := 1;

  { The siblings of the father. }
  if vater > 0 then
  begin
    tblPersonen5.Open;
    tblPersonen5.IndexName := DSIndexVater;
    if tblPersonen5.FindKey([vater]) then
      LeseGeschwisterFuerElternteil(person, mutter, vater, 'vater',
        tblPersonen5Vater, zeile, AEmpfaenger);
  end;

  { The siblings of the mother. }
  if mutter > 0 then
  begin
    tblPersonen5.Open;
    tblPersonen5.IndexName := DSIndexMutter;
    if tblPersonen5.FindKey([mutter]) then
      LeseGeschwisterFuerElternteil(person, vater, mutter, 'mutter',
        tblPersonen5Mutter, zeile, AEmpfaenger);
  end;

  { The children of the father that do not have the same mother are
    half siblings. }
  if partnerVater.Count > 0 then
  begin
    for i := 0 to partnerVater.Count - 1 do
    begin
      tblPersonen5.Open;
      tblPersonen5.IndexName := DSIndexMutter;
      mutter2 := StrToInt(partnerVater[i]);
      if mutter2 > 0 then
        if tblPersonen5.FindKey([mutter2]) then
          repeat
            if tblPersonen5Nummer.AsInteger <> person then
            begin
              { Schritt 6: Rohdaten an die Kette; S-Zeilen bekommen ihr
                Kennungsmerkmal wie das Original als Konstante mit. }
              AEmpfaenger(zeile, tblPersonen5Nummer.AsInteger,
                tblPersonen5Name.AsString,
                tblPersonen5Vornamen.AsString,
                tblPersonen5Namex.AsString,
                tblPersonen5Beruf.AsString,
                tblPersonen5Lebensort.AsString,
                tblPersonen5Gebort.AsString,
                tblPersonen5Stort.AsString,
                tblPersonen5Gebjahr.AsString,
                tblPersonen5Taufjahr.AsString,
                tblPersonen5Stjahr.AsString,
                tblPersonen5Begjahr.AsString, 'S', 0, 0, 0, 'S');
              Inc(zeile);
            end;
            tblPersonen5.Next;
          until tblPersonen5.Eof or
            (tblPersonen5Mutter.AsInteger <> mutter2);
    end;
  end;

  { The children of the mother that do not have the same father. }
  if partnerMutter.Count > 0 then
  begin
    for i := 0 to partnerMutter.Count - 1 do
    begin
      tblPersonen5.Open;
      tblPersonen5.IndexName := DSIndexVater;
      mutter2 := StrToInt(partnerMutter[i]);
      if mutter2 > 0 then
        if tblPersonen5.FindKey([mutter2]) then
          repeat
            if tblPersonen5Nummer.AsInteger <> person then
            begin
              { Schritt 6: Rohdaten an die Kette; S-Zeilen bekommen ihr
                Kennungsmerkmal wie das Original als Konstante mit. }
              AEmpfaenger(zeile, tblPersonen5Nummer.AsInteger,
                tblPersonen5Name.AsString,
                tblPersonen5Vornamen.AsString,
                tblPersonen5Namex.AsString,
                tblPersonen5Beruf.AsString,
                tblPersonen5Lebensort.AsString,
                tblPersonen5Gebort.AsString,
                tblPersonen5Stort.AsString,
                tblPersonen5Gebjahr.AsString,
                tblPersonen5Taufjahr.AsString,
                tblPersonen5Stjahr.AsString,
                tblPersonen5Begjahr.AsString, 'S', 0, 0, 0, 'S');
              Inc(zeile);
            end;
            tblPersonen5.Next;
          until tblPersonen5.Eof or
            (tblPersonen5Vater.AsInteger <> mutter2);
    end;
  end;

  finally
    partnerMutter.Free;
    partnerVater.Free;
  end;
end;

procedure TDataModule2.StellePersonNachGeschwistersucheWieder(ANummer: Integer);
begin
  tblPersonen.Open;
  tblPersonen.First;
  tblPersonen.IndexName := '';
  tblPersonen.FindKey([ANummer]);
end;

function TDataModule2.BereiteNichtverknuepfteBeziehungenVor: Integer;
begin
  Result := tblPersonenNummer.AsInteger;
  tblAusgabeZeilen.Close;
  tblAusgabeZeilen.EmptyTable;
  tblAusgabeZeilen.Open;
  tblEhen4.Open;
  tblEhen4.IndexName := DSIndexNummer;
  tblEhen4.First;
end;

procedure TDataModule2.PositionierePersonenFuerBeziehungssuche;
begin
  tblPersonen.IndexName := '';
  tblPersonen.First;
end;

procedure TDataModule2.SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
  APerson: TBeziehungsPersonEmpfaenger);
var
  Verknuepft: Boolean;
begin
  while not tblPersonen.Eof do
  begin
    if (tblPersonenVater.AsInteger > 0) and
       (tblPersonenMutter.AsInteger > 0) then
    begin
      Verknuepft := False;
      if tblEhen4.FindKey([tblPersonenVater.AsInteger]) then
        while (not tblEhen4.Eof) and
              (tblEhen4Nummer.AsInteger = tblPersonenVater.AsInteger) do
        begin
          if tblEhen4Epnum.AsInteger = tblPersonenMutter.AsInteger then
          begin
            Verknuepft := True;
            Break;
          end;
          tblEhen4.Next;
        end;

      if not Verknuepft then
      begin
        ANummer := tblPersonenNummer.AsInteger;
        tblPersonen.FindKey([tblPersonenVater.AsInteger]);
        APerson(tblPersonenNummer.AsInteger, tblPersonenName.AsString,
          tblPersonenVornamen.AsString);
        tblPersonen.FindKey([ANummer]);
        tblPersonen.FindKey([tblPersonenMutter.AsInteger]);
        APerson(tblPersonenNummer.AsInteger, tblPersonenName.AsString,
          tblPersonenVornamen.AsString);
      end;
    end;
    tblPersonen.Next;
  end;
end;

procedure TDataModule2.StellePersonNachBeziehungssucheWieder(ANummer: Integer);
begin
  tblPersonen.FindKey([ANummer]);
end;

procedure TDataModule2.BereitePersonentabelleVor;
begin
  tblPersonen.Exclusive := True;
  tblPersonen.Exclusive := False;
end;

procedure TDataModule2.OeffnePersonentabelle;
begin
  tblPersonen.Open;
end;

procedure TDataModule2.InitialisierePersonentabelle(var ANaechsteNummer: Integer);
begin
  tblPersonen.IndexName := '';
  tblPersonen.Last;
  ANaechsteNummer := tblPersonenNummer.AsInteger + 1;
  tblPersonen.First;
end;

procedure TDataModule2.OeffneWeitereStarttabellen;
begin
  tblOrtAbkuerzungen.Open;
  tblPersonen2.Open;
  tblPersonen2.IndexName := '';
  tblNummernReserve.Open;
  tblNummernReserve.IndexName := '';
  tblEhen.Exclusive := True;
  tblEhen.Exclusive := False;
  tblEhen.Open;
  tblEhen.IndexName := DSIndexNummer;
  tblPersonen3.Open;
  tblPersonen3.IndexName := '';
  tblPersonen4.Open;
  tblPersonen4.IndexName := DSIndexVater;
  tblPersonen5.Open;
  tblPersonen5.IndexName := '';
  tblPersonen6.Open;
  tblPersonen6.IndexName := '';
  tblEhen2.Open;
  tblEhen2.IndexName := '';
  if not cdsNamenstage.Active then
    LadeNamenstage(cdsNamenstage);
end;

procedure TDataModule2.OeffneStartNamensliste;
var
  T: DWORD;
begin
  T := GetTickCount;
  tblNachnamen.Exclusive := True;
  tblNachnamen.Exclusive := False;
  tblNachnamen.Open;
  AHNProfilMark('  OeffneStartNamensliste', T);
end;

procedure TDataModule2.LeseStartNamensliste(AName: TListenwertEmpfaenger);
var
  T: DWORD;
  Anzahl: Integer;
begin
  T := GetTickCount;
  Anzahl := 0;
  tblNachnamen.First;
  while not tblNachnamen.Eof do
  begin
    AName(tblNachnamenName.AsString);
    Inc(Anzahl);
    tblNachnamen.Next;
  end;
  AHNProfilLog(Format('  LeseStartNamensliste: %d ms, %d Eintraege',
    [GetTickCount - T, Anzahl]));
end;

procedure TDataModule2.Namensvorschlaege(const AFilter: string;
  AErgebnis: TStrings; AGrenze: Integer);
var
  Filter, Wert: string;
begin
  if AErgebnis = nil then Exit;
  AErgebnis.Clear;
  if AGrenze <= 0 then Exit;
  Filter := LowerCase(Trim(AFilter));
  tblNachnamen.Open;
  tblNachnamen.IndexName := DSIndexNachname;
  tblNachnamen.First;
  while (not tblNachnamen.Eof) and (AErgebnis.Count < AGrenze) do
  begin
    Wert := Trim(tblNachnamenName.AsString);
    if (Wert <> '') and
       ((Filter = '') or (Pos(Filter, LowerCase(Wert)) > 0)) then
      AErgebnis.Add(Wert);
    tblNachnamen.Next;
  end;
end;

procedure TDataModule2.QuellenVorschlaege(const AFilter: string;
  AErgebnis: TStrings; AGrenze: Integer);
var
  Filter, Wert: string;
begin
  if AErgebnis = nil then Exit;
  AErgebnis.Clear;
  if AGrenze <= 0 then Exit;
  Filter := LowerCase(Trim(AFilter));
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  tblGedcomQuellenTitel.First;
  while (not tblGedcomQuellenTitel.Eof) and (AErgebnis.Count < AGrenze) do
  begin
    Wert := Trim(tblGedcomQuellenTitelTitel.AsString);
    if (Wert <> '') and
       ((Filter = '') or (Pos(Filter, LowerCase(Wert)) > 0)) then
      AErgebnis.Add(Wert);
    tblGedcomQuellenTitel.Next;
  end;
end;

procedure TDataModule2.LeseBerufsliste(AWerte: TStrings);
begin
  tblBerufe.IndexName := DSIndexBeruf;
  tblBerufe.First;
  while not tblBerufe.Eof do
  begin
    AWerte.Add(tblBerufeOcc.AsString);
    tblBerufe.Next;
  end;
end;

procedure TDataModule2.LeseNachnamenliste(AWerte: TStrings);
begin
  tblNachnamen.First;
  while not tblNachnamen.Eof do
  begin
    AWerte.Add(tblNachnamenName.AsString);
    tblNachnamen.Next;
  end;
end;

procedure TDataModule2.ErgaenzeLeerenNachnamen;
begin
  tblNachnamen.Last;
  tblNachnamen.First;
  if Trim(tblNachnamenName.AsString) <> '' then
  begin
    tblNachnamen.Append;
    tblNachnamenName.AsString := ' ';
    tblNachnamen.Post;
  end;
end;

procedure TDataModule2.LeseHofnamenliste(AWerte: TStrings);
begin
  tblHofnamen.IndexName := '';
  tblHofnamen.First;
  while not tblHofnamen.Eof do
  begin
    AWerte.Add(tblHofnamenHofname.AsString);
    tblHofnamen.Next;
  end;
end;

procedure TDataModule2.LeseOrtsliste(AWerte: TStrings);
begin
  tblOrte.IndexName := DSIndexOrt;
  tblOrte.First;
  while not tblOrte.Eof do
  begin
    AWerte.Add(tblOrteOrt.AsString);
    tblOrte.Next;
  end;
end;

procedure TDataModule2.LeseQuellenliste(AWerte: TStrings);
begin
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  tblGedcomQuellenTitel.First;
  while not tblGedcomQuellenTitel.Eof do
  begin
    AWerte.Add(tblGedcomQuellenTitelTitel.AsString);
    tblGedcomQuellenTitel.Next;
  end;
end;

procedure TDataModule2.LeseOFBAuswahllisten(ANamen, AOrte,
  AHofnamen: TStrings);
begin
  tblNachnamen.Open;
  tblNachnamen.First;
  while not tblNachnamen.Eof do
  begin
    if tblNachnamenName.AsString <> '' then
      ANamen.Add(tblNachnamenName.AsString);
    tblNachnamen.Next;
  end;
  tblOrte.Open;
  tblOrte.First;
  while not tblOrte.Eof do
  begin
    if tblOrteOrt.AsString <> '' then
      AOrte.Add(tblOrteOrt.AsString);
    tblOrte.Next;
  end;
  tblHofnamen.Open;
  tblHofnamen.First;
  while not tblHofnamen.Eof do
  begin
    if tblHofnamenHofname.AsString <> '' then
      AHofnamen.Add(tblHofnamenHofname.AsString);
    tblHofnamen.Next;
  end;
end;

procedure TDataModule2.PositioniereListenort(const AOrt: string);
begin
  tblOrte.FindKey([AOrt]);
end;

function TDataModule2.ZaehleFokoOhnePLZ: Integer;
begin
  Result := 0;
  tblFokoMitglieder.DisableControls;
  try
    tblFokoMitglieder.First;
    while not tblFokoMitglieder.Eof do
    begin
      if Trim(tblFokoMitgliederPLZ_KZ.AsString) = '' then Inc(Result);
      tblFokoMitglieder.Next;
    end;
  finally
    try
      tblFokoMitglieder.First;
    finally
      tblFokoMitglieder.EnableControls;
    end;
  end;
end;

procedure TDataModule2.SortiereFokoListe(ASortierung: TFokoSortierung);
begin
  case ASortierung of
    fsName: tblFokoMitglieder.IndexName := DSIndexFokoName;
    fsOrt: tblFokoMitglieder.IndexName := DSIndexFokoOrt;
  end;
  tblFokoMitglieder.First;
end;

procedure TDataModule2.LoescheFokoZeile;
begin
  tblFokoMitglieder.Delete;
end;

procedure TDataModule2.ScanneFokoExport(AEmpfaenger: TFokoExportempfaenger);
var
  Zeile: TFokoExportzeile;
begin
  tblFokoMitglieder.DisableControls;
  try
    tblFokoMitglieder.Open;
    tblFokoMitglieder.First;
    while not tblFokoMitglieder.Eof do
    begin
      Zeile.Name := tblFokoMitgliederNAME.AsString;
      Zeile.Bekenntnis := tblFokoMitgliederBEKENN.AsString;
      Zeile.Staat := tblFokoMitgliederSTAAT.AsString;
      Zeile.PLZ := tblFokoMitgliederPLZ_KZ.AsString;
      Zeile.Ort := tblFokoMitgliederORT.AsString;
      Zeile.Territorium := tblFokoMitgliederTER.AsString;
      Zeile.MK := tblFokoMitgliederMK.AsString;
      Zeile.Von := tblFokoMitgliederVON.AsString;
      Zeile.Bis := tblFokoMitgliederBIS.AsString;
      AEmpfaenger(Zeile);
      tblFokoMitglieder.Next;
    end;
  finally
    try
      if tblFokoMitglieder.Active then tblFokoMitglieder.First;
    finally
      tblFokoMitglieder.EnableControls;
    end;
  end;
end;

function TDataModule2.OeffneQuellenbearbeitung(const ATitel: string): Boolean;
begin
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  Result := tblGedcomQuellenTitel.FindKey([ATitel]);
end;

procedure TDataModule2.VerwerfeQuellenbearbeitung;
begin
  if tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    tblGedcomQuellenTitel.Cancel;
end;

function TDataModule2.LeseQuellenbearbeitungTitel: string;
begin
  if tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    tblGedcomQuellenTitel.UpdateRecord;
  Result := Trim(tblGedcomQuellenTitelTitel.AsString);
end;

function TDataModule2.LeseQuellenbearbeitungStandort: string;
begin
  Result := tblGedcomQuellenTitelStandort.AsString;
end;

procedure TDataModule2.SpeichereQuellenbearbeitung;
begin
  if tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    tblGedcomQuellenTitel.Post;
end;

function QuellenArbeitskopie(AOriginal: TTable; const AIndex: string): TTable;
begin
  Result := TTable.Create(nil);
  try
    Result.SessionName := AOriginal.SessionName;
    Result.DatabaseName := AOriginal.DatabaseName;
    Result.TableName := AOriginal.TableName;
    Result.IndexName := AIndex;
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure AktualisiereQuellenverweise(ATabelle: TTable;
  const AFelder: array of string; const AAlt, ANeu: string;
  APersonen: Boolean);
var
  I: Integer;
  Geaendert: Boolean;
  Feld, Kommentar: TField;
  Felder: array of TField;
begin
  ATabelle.First;
  if ATabelle.Eof then Exit;
  SetLength(Felder, Length(AFelder));
  for I := Low(AFelder) to High(AFelder) do
    Felder[I] := ATabelle.FieldByName(AFelder[I]);
  Kommentar := nil;
  while not ATabelle.Eof do
  begin
    Geaendert := False;
    for I := Low(AFelder) to High(AFelder) do
    begin
      Feld := Felder[I];
      if SameText(Trim(Feld.AsString), Trim(AAlt)) then
      begin
        if not Geaendert then ATabelle.Edit;
        Feld.AsString := ANeu;
        Geaendert := True;
      end;
    end;
    if Geaendert then
    begin
      if APersonen then
      begin
        if Kommentar = nil then Kommentar := ATabelle.FieldByName(DSFeldKommentar);
        Kommentar.AsString := PersonenCHANSetzen(Kommentar.AsString, Now);
      end;
      ATabelle.Post;
    end;
    ATabelle.Next;
  end;
end;

procedure TDataModule2.BenenneQuelleUm(const AAlt, ANeu: string);
var
  Quellen, Personen, Ehen: TTable;
  Datenbank: TDatabase;
  Isolation: TTransIsolation;
  Tabellen: array[0..10] of TTable;
  TitelFeld, NummerFeld: TField;
  I: Integer;
begin
  Tabellen[0] := tblPersonen;
  Tabellen[1] := tblPersonen2;
  Tabellen[2] := tblPersonen3;
  Tabellen[3] := tblPersonen4;
  Tabellen[4] := tblPersonen5;
  Tabellen[5] := tblPersonen6;
  Tabellen[6] := tblPersonen7;
  Tabellen[7] := tblEhen;
  Tabellen[8] := tblEhen2;
  Tabellen[9] := tblEhen3;
  Tabellen[10] := tblEhen4;
  for I := Low(Tabellen) to High(Tabellen) do
    if Tabellen[I].Active and (Tabellen[I].State in [dsEdit, dsInsert]) then
    begin
      Tabellen[I].UpdateRecord;
      if (Tabellen[I].State = dsInsert) or Tabellen[I].Modified then
        raise Exception.Create(DMQuelleOffeneAenderungen);
    end;
  for I := Low(Tabellen) to High(Tabellen) do
    if Tabellen[I].Active and (Tabellen[I].State = dsEdit) then
      Tabellen[I].Cancel;

  Quellen := nil;
  Personen := nil;
  Ehen := nil;
  Datenbank := nil;
  try
    Quellen := QuellenArbeitskopie(tblGedcomQuellenTitel, DSIndexTitel);
    if Quellen.FindKey([ANeu]) then
    begin
      TitelFeld := Quellen.FieldByName(DSFeldTitel);
      NummerFeld := Quellen.FieldByName(DSFeldQuellennummer);
      while not Quellen.Eof and SameText(Trim(TitelFeld.AsString), ANeu) do
      begin
        if NummerFeld.AsInteger <> tblGedcomQuellenTitelN.AsInteger then
          raise Exception.Create(DMQuellentitelVorhanden);
        Quellen.Next;
      end;
    end;
    Personen := QuellenArbeitskopie(tblPersonen, '');
    Ehen := QuellenArbeitskopie(tblEhen, '');
    Datenbank := tblGedcomQuellenTitel.OpenDatabase;
    if Datenbank.InTransaction then
      raise Exception.Create(DMQuelleTransaktion);
    Isolation := Datenbank.TransIsolation;
    Datenbank.TransIsolation := tiDirtyRead;
    try
      Datenbank.StartTransaction;
      try
        tblGedcomQuellenTitelTitel.AsString := ANeu;
        tblGedcomQuellenTitel.Post;
        AktualisiereQuellenverweise(Personen,
          ['Quelle', 'Quelleg', 'Quellet', 'Quelles', 'Quelleb'], AAlt, ANeu, True);
        AktualisiereQuellenverweise(Ehen, ['Hqu', 'Saqu', 'Schqu'], AAlt, ANeu, False);
        Datenbank.Commit;
      except
        if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
        if Ehen.State in [dsEdit, dsInsert] then Ehen.Cancel;
        if tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
          tblGedcomQuellenTitel.Cancel;
        if Datenbank.InTransaction then Datenbank.Rollback;
        tblGedcomQuellenTitel.Refresh;
        raise;
      end;
    finally
      Datenbank.TransIsolation := Isolation;
    end;
  finally
    if Datenbank <> nil then tblGedcomQuellenTitel.CloseDatabase(Datenbank);
    Ehen.Free;
    Personen.Free;
    Quellen.Free;
  end;
  for I := Low(Tabellen) to High(Tabellen) do
    if Tabellen[I].Active then Tabellen[I].Refresh;
end;

procedure TDataModule2.BenennungErsetzen(const AAlt, ANeu,
  AListenindex: string; AListe: TTable; AListenfeld, APersonenfeld: TField);
var
  Person: Integer;
begin
  Person := tblPersonenNummer.AsInteger;
  AListe.Open;
  AListe.IndexName := AListenindex;
  if AListe.FindKey([AAlt]) then
    AListe.Delete;
  if not AListe.FindKey([ANeu]) then
    if Trim(ANeu) <> '' then
    begin
      AListe.Append;
      AListenfeld.AsString := ANeu;
      AListe.Post;
    end;

  if ANeu <> AAlt then
  begin
    tblPersonen.Open;
    tblPersonen.DisableControls;
    try
      tblPersonen.First;
      while not tblPersonen.Eof do
      begin
        if APersonenfeld.AsString = AAlt then
        begin
          tblPersonen.Edit;
          APersonenfeld.AsString := ANeu;
          tblPersonen.Post;
        end;
        tblPersonen.Next;
      end;
    finally
      try
        if not (tblPersonen.State in [dsEdit, dsInsert]) then
        begin
          tblPersonen.IndexName := '';
          tblPersonen.FindKey([Person]);
        end;
      finally
        tblPersonen.EnableControls;
      end;
    end;
  end;
end;

procedure TDataModule2.BerufUmbenennen(const AAlt, ANeu: string);
begin
  BenennungErsetzen(AAlt, ANeu, DSIndexBeruf, tblBerufe, tblBerufeOcc,
    tblPersonenBeruf);
  tblPersonen2.Refresh;
  tblPersonen3.Refresh;
  tblPersonen4.Refresh;
  tblPersonen5.Refresh;
  tblPersonen6.Refresh;
end;

procedure TDataModule2.HofnameUmbenennen(const AAlt, ANeu: string);
begin
  BenennungErsetzen(AAlt, ANeu, '', tblHofnamen, tblHofnamenHofname,
    tblPersonenHausname);
  tblPersonen7.Open;
  tblPersonen7.Refresh;
  tblPersonen2.Refresh;
  tblPersonen3.Refresh;
  tblPersonen4.Refresh;
  tblPersonen5.Refresh;
  tblPersonen6.Refresh;
end;

procedure TDataModule2.NachnameUmbenennen(const AAlt, ANeu: string);
var
  Nummern: array of Integer;
  Anzahl, I: Integer;
begin
  tblNachnamen.Open;
  tblNachnamen.IndexName := DSIndexNachname;
  if tblNachnamen.FindKey([AAlt]) then
    tblNachnamen.Delete;
  if not tblNachnamen.FindKey([ANeu]) then
  begin
    tblNachnamen.Append;
    tblNachnamenName.AsString := ANeu;
    tblNachnamen.Post;
  end;

  if ANeu <> AAlt then
  begin
    if tblPersonenName.AsString = AAlt then
    begin
      tblPersonen.Edit;
      tblPersonenName.AsString := ANeu;
      tblPersonen.Post;
    end;

    tblPersonen7.Open;
    tblPersonen7.IndexName := DSIndexNameGeburt;
    tblPersonen7.SetRange([AAlt], [AAlt]);
    Anzahl := 0;
    try
      tblPersonen7.First;
      while not tblPersonen7.Eof do
      begin
        if Anzahl = Length(Nummern) then
          SetLength(Nummern, Anzahl * 2 + 16);
        Nummern[Anzahl] := tblPersonen7Nummer.AsInteger;
        Inc(Anzahl);
        tblPersonen7.Next;
      end;
    finally
      tblPersonen7.CancelRange;
      tblPersonen7.IndexName := '';
    end;
    for I := 0 to Anzahl - 1 do
      if tblPersonen7.FindKey([Nummern[I]]) then
      begin
        tblPersonen7.Edit;
        tblPersonen7Name.AsString := ANeu;
        tblPersonen7.Post;
      end;
  end
  else
  begin
    tblPersonen7.Open;
    tblPersonen7.IndexName := DSIndexNameGeburt;
    tblPersonen7.First;
    tblPersonen7.IndexName := '';
  end;

  tblPersonen.Refresh;
  tblPersonen2.Refresh;
  tblPersonen3.Refresh;
  tblPersonen4.Refresh;
  tblPersonen5.Refresh;
  tblPersonen6.Refresh;
end;

procedure TDataModule2.ScannePersonensuchfeld(AFeld: TPersonenSuchfeld;
  AFilter: TPersonenfeldPruefen;
  AEmpfaenger: TPersonenSuchtrefferEmpfaenger);
var
  Person: Integer;
  Feld: TField;
  Treffer: TPersonenSuchtreffer;
begin
  Person := tblPersonenNummer.AsInteger;
  case AFeld of
    psfName: Feld := tblPersonenName;
    psfBeruf: Feld := tblPersonenBeruf;
  else
    Feld := tblPersonenHausname;
  end;
  tblPersonen.DisableControls;
  try
    tblPersonen.IndexName := DSIndexNameGeburt;
    tblPersonen.First;
    while not tblPersonen.Eof do
    begin
      if AFilter(Feld.AsString) then
      begin
        Treffer.Nummer := tblPersonenNummer.AsInteger;
        Treffer.Name := tblPersonenName.AsString;
        Treffer.Vornamen := tblPersonenVornamen.AsString;
        Treffer.Gebjahr := tblPersonenGebjahr.AsString;
        Treffer.Taufjahr := tblPersonenTaufjahr.AsString;
        Treffer.Stjahr := tblPersonenStjahr.AsString;
        AEmpfaenger(Treffer);
      end;
      tblPersonen.Next;
    end;
  finally
    try
      tblPersonen.IndexName := '';
      tblPersonen.FindKey([Person]);
    finally
      tblPersonen.EnableControls;
    end;
  end;
end;

procedure TDataModule2.OeffneStartOrteUndQuellen;
var
  T: DWORD;
begin
  T := GetTickCount;
  tblOrte.Open;
  AHNProfilMark('  OeffneStartOrte', T);
  tblGedcomQuellenTitel.Open;
  AHNProfilMark('  OeffneStartQuellen', T);
end;

procedure TDataModule2.LeseStartQuellenliste(AQuelle: TListenwertEmpfaenger);
var
  T: DWORD;
  Anzahl: Integer;
begin
  T := GetTickCount;
  Anzahl := 0;
  tblGedcomQuellenTitel.First;
  while not tblGedcomQuellenTitel.Eof do
  begin
    AQuelle(tblGedcomQuellenTitelTitel.AsString);
    Inc(Anzahl);
    tblGedcomQuellenTitel.Next;
  end;
  AHNProfilLog(Format('  LeseStartQuellenliste: %d ms, %d Eintraege',
    [GetTickCount - T, Anzahl]));
end;

procedure TDataModule2.OeffneStartHofnamen;
var
  T: DWORD;
begin
  T := GetTickCount;
  tblHofnamen.Open;
  tblHofnamen.First;
  AHNProfilMark('  OeffneStartHofnamen', T);
end;

procedure TDataModule2.LadeAdoptiveltern(APerson: Integer;
  AZeitfilter, AAuswahlBehalten: Boolean;
  ABerechnen: TAdoptionKandidatenBerechnen;
  AFormatieren: TAdoptionKandidatFormatieren);
var
  Ehen: TQuery;
  Auswahl: Integer;
begin
  Auswahl := 0;
  if AAuswahlBehalten and cdsAdoptiveltern.Active and
     not cdsAdoptiveltern.IsEmpty then
    Auswahl := cdsAdoptiveltern.FieldByName(DSFeldNummer).AsInteger;
  qryAdoptiveltern.Close;
  qryAdoptiveltern.DatabaseName := tblPersonen.DatabaseName;
  qryAdoptiveltern.SQL.Clear;
  qryAdoptiveltern.SQL.Add(DSSQLAdoptionsPersonen);
  qryAdoptiveltern.SQL.Add(DSSQLAdoptionsReihenfolge);
  Ehen := TQuery.Create(nil);
  try
    Ehen.DatabaseName := tblPersonen.DatabaseName;
    Ehen.SQL.Text := DSSQLAdoptionsEhen;
    qryAdoptiveltern.Open;
    Ehen.Open;
    dscAdoptiveltern.DataSet := nil;
    BaueAdoptionKandidaten(qryAdoptiveltern, Ehen, cdsAdoptiveltern,
      APerson, tblPersonenVater.AsInteger, tblPersonenMutter.AsInteger,
      tblPersonenTaufpat.AsString, AZeitfilter, ABerechnen, AFormatieren);
  finally
    Ehen.Free;
    qryAdoptiveltern.Close;
  end;
  if Auswahl > 0 then
    cdsAdoptiveltern.Locate(DSFeldNummer, Auswahl, []);
  dscAdoptiveltern.DataSet := cdsAdoptiveltern;
end;

function TDataModule2.BereiteIDAktualisierungVor: Integer;
begin
  Result := tblPersonenNummer.AsInteger;
  tblPersonen.IndexName := '';
end;

function TDataModule2.LeseIDNummernfeld(AFeld: TIDNummernFeld): string;
begin
  case AFeld of
    idfID: Result := tblPersonenIDNR.AsString;
    idfNummer: Result := IntToStr(tblPersonenNummer.AsInteger);
  else
    Result := '';
  end;
end;

procedure TDataModule2.AktualisiereIDs(Aktion: TIDNummernAktion;
  AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
var
  i: Integer;
begin
  if not Assigned(ARegel) then
    raise Exception.Create(DMIDNummernRegelFehlt);
  i := 1;
  tblPersonen.First;
  while not tblPersonen.Eof do
  begin
    if Assigned(AFortschritt) then AFortschritt(i);
    Inc(i);
    tblPersonen.Edit;
    case Aktion of
      inaLoeschen, inaErsetzen, inaErgaenzen:
        tblPersonenIDNR.AsString := ARegel(Aktion, LeseIDNummernfeld);
    end;
    try
      tblPersonen.Post;
    except
    end;
    tblPersonen.Next;
  end;
end;

procedure TDataModule2.StellePersonNachIDAktualisierungWieder(ANummer: Integer);
begin
  tblPersonen.FindKey([ANummer]);
end;

procedure TDataModule2.SchliesseBearbeitungMitQuellenAb(ADaten: TDataSet;
  var AGemerktePerson: Integer);

  procedure LeereFallsBlank(const AFeldname: string);
  var
    Feld: TField;
  begin
    Feld := ADaten.FieldByName(AFeldname);
    if Trim(Feld.AsString) = '' then Feld.AsString := '';
  end;

begin
  if not Assigned(ADaten) or not ADaten.Active then Exit;
  if ADaten.IsEmpty and not (ADaten.State in [dsEdit, dsInsert]) then Exit;
  if ADaten.FieldByName(DSFeldNummer).AsInteger > 0 then
    AGemerktePerson := ADaten.FieldByName(DSFeldNummer).AsInteger;
  ADaten.Edit;
  LeereFallsBlank(DSFeldPersonenquelle);
  LeereFallsBlank(DSFeldGeburtsquelle);
  LeereFallsBlank(DSFeldTaufquelle);
  LeereFallsBlank(DSFeldSterbequelle);
  LeereFallsBlank(DSFeldBestattungsquelle);
  ADaten.Post;
end;

procedure TDataModule2.BereiteDirekteQuelleneingabeVor(AEhenOeffnen: Boolean);
begin
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  tblGedcomQuellenTitel.First;
  if AEhenOeffnen then tblEhen.Open;
end;

procedure TDataModule2.SpeichereDirekteQuelle(AFeld: TQuellenEingabefeld;
  const ATitel: string);
var
  Anzahl: Integer;
begin
  Anzahl := 0;
  if not tblGedcomQuellenTitel.FindKey([ATitel]) then
  begin
    Inc(Anzahl);
    tblGedcomQuellenTitel.Append;
    tblGedcomQuellenTitelTitel.AsString := ATitel;
    tblGedcomQuellenTitel.Post;
  end;
  case AFeld of
    qefPerson, qefGeburt, qefTaufe, qefTod, qefBestattung:
      begin
        tblPersonen.Edit;
        case AFeld of
          qefPerson: tblPersonenQuelle.AsString := IntToStr(Anzahl);
          qefGeburt: tblPersonenQuelleg.AsString := IntToStr(Anzahl);
          qefTaufe: tblPersonenQuellet.AsString := IntToStr(Anzahl);
          qefTod: tblPersonenQuelles.AsString := IntToStr(Anzahl);
          qefBestattung: tblPersonenQuelleb.AsString := IntToStr(Anzahl);
        end;
        tblPersonen.Post;
      end;
    qefHeirat, qefStandesamt, qefScheidung:
      begin
        tblEhen.Edit;
        case AFeld of
          qefHeirat: tblEhenHqu.AsString := IntToStr(Anzahl);
          qefStandesamt: tblEhenSaqu.AsString := IntToStr(Anzahl);
          qefScheidung: tblEhenSchqu.AsString := IntToStr(Anzahl);
        end;
        tblEhen.Post;
      end;
  end;
end;

function TDataModule2.BereitePersonenQuellenEingabeVor(ADaten: TDataSet;
  AFeld: TQuellenEingabefeld; const AWert: string; ASpeichern: Boolean): Boolean;
var
  Titel, Feldname: string;
begin
  Result := False;
  if not Assigned(ADaten) or not ADaten.Active then Exit;
  case AFeld of
    qefPerson: Feldname := DSFeldPersonenquelle;
    qefGeburt: Feldname := DSFeldGeburtsquelle;
    qefTaufe: Feldname := DSFeldTaufquelle;
    qefTod: Feldname := DSFeldSterbequelle;
    qefBestattung: Feldname := DSFeldBestattungsquelle;
  else
    Exit;
  end;
  ADaten.Edit;
  ADaten.FieldByName(Feldname).AsString := AWert;
  if not ASpeichern then Exit;
  ADaten.Post;
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  Titel := Trim(AWert);
  Result := (Titel <> '') and not tblGedcomQuellenTitel.FindKey([Titel]);
end;

procedure TDataModule2.RegistriereQuellenEingabe(const AWert: string);
begin
  tblGedcomQuellenTitel.Append;
  tblGedcomQuellenTitelTitel.AsString := Trim(AWert);
  tblGedcomQuellenTitel.Post;
end;

function TDataModule2.BereiteEheQuellenEingabeVor(ADaten: TDataSet;
  AFeld: TQuellenEingabefeld; const AWert: string): Boolean;
var
  Titel: string;
begin
  Result := False;
  if not Assigned(ADaten) or
    not (AFeld in [qefHeirat, qefStandesamt, qefScheidung]) then Exit;
  BeginneEhequelle(ADaten);
  SpeichereEhequelle(ADaten, AFeld, AWert);
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  Titel := Trim(AWert);
  Result := (Titel <> '') and not tblGedcomQuellenTitel.FindKey([Titel]);
end;

procedure TDataModule2.BeginneEhequelle(ADaten: TDataSet);
begin
  if Assigned(ADaten) then ADaten.Edit;
end;

procedure TDataModule2.SpeichereEhequelle(ADaten: TDataSet;
  AFeld: TQuellenEingabefeld; const AWert: string);
begin
  if not Assigned(ADaten) then Exit;
  case AFeld of
    qefHeirat: ADaten.FieldByName(DSFeldHeiratsquelle).AsString := AWert;
    qefStandesamt: ADaten.FieldByName(DSFeldStandesamtquelle).AsString := AWert;
    qefScheidung: ADaten.FieldByName(DSFeldScheidungsquelle).AsString := AWert;
  end;
  SpeichereEheFallsNoetig(ADaten);
end;

function TDataModule2.ErsetzeNamenskommas(
  AUmwandeln: TPersonennameUmwandeln): Integer;
begin
  Result := 0;
  tblPersonen.Open;
  tblPersonen.First;
  while not tblPersonen.Eof do
  begin
    if Pos(',', tblPersonenName.AsString) > 0 then
    begin
      tblPersonen.Edit;
      tblPersonenName.AsString :=
        AUmwandeln(tblPersonenName.AsString);
      tblPersonen.Post;
      Inc(Result);
    end;
    if Pos(',', tblPersonenVornamen.AsString) > 0 then
    begin
      tblPersonen.Edit;
      tblPersonenVornamen.AsString :=
        AUmwandeln(tblPersonenVornamen.AsString);
      tblPersonen.Post;
      Inc(Result);
    end;
    tblPersonen.Next;
  end;
end;

procedure TDataModule2.BereiteExcelTabellenVor;
begin
  tblPersonen.Open;
  tblPersonen.IndexName := '';
  tblPersonen.First;
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;
  tblPersonen6.Open;
  tblPersonen6.IndexName := '';
  tblOrte.Open;
end;

procedure TDataModule2.StellePersonNachExcelWieder(ANummer: Integer);
begin
  tblPersonen.Open;
  tblPersonen.First;
  tblPersonen.IndexName := '';
  tblPersonen.FindKey([ANummer]);
  tblEhen.Open;
end;

function TDataModule2.ExcelPersonAmEnde: Boolean;
begin
  Result := tblPersonen.Eof;
end;

function TDataModule2.ExcelPersonHatNummer: Boolean;
begin
  Result := tblPersonenNummer.AsInteger > 0;
end;

procedure TDataModule2.NaechsteExcelPerson;
begin
  tblPersonen.Next;
end;

function TDataModule2.ErsteExcelEhe: Boolean;
begin
  Result := tblEhen2.FindKey([tblPersonenNummer.AsInteger]);
  if Result then
    Result := tblEhen2Nummer.AsInteger = tblPersonenNummer.AsInteger;
end;

function TDataModule2.ExcelEheHatNummer: Boolean;
begin
  Result := tblEhen2Nummer.AsInteger > 0;
end;

function TDataModule2.NaechsteExcelEhe: Boolean;
begin
  tblEhen2.Next;
  Result := not tblEhen2.Eof;
  if Result then
    Result := tblEhen2Nummer.AsInteger = tblPersonenNummer.AsInteger;
end;

function TDataModule2.ExcelDatenzugriff: TExcelDatenzugriff;
begin
  Result.PersonAmEnde := ExcelPersonAmEnde;
  Result.PersonHatNummer := ExcelPersonHatNummer;
  Result.NaechstePerson := NaechsteExcelPerson;
  Result.PersonenfeldLesen := LeseExcelPersonenfeld;
  Result.ErsteEhe := ErsteExcelEhe;
  Result.EheHatNummer := ExcelEheHatNummer;
  Result.NaechsteEhe := NaechsteExcelEhe;
  Result.EhefeldLesen := LeseExcelEhefeld;
  Result.PartnerVorhanden := ExcelPartnerVorhanden;
end;

function TDataModule2.ExcelPartnerVorhanden: Boolean;
begin
  Result := tblEhen2Epnum.AsInteger > 0;
end;

function TDataModule2.LeseExcelEhefeld(AFeld: TExcelEhefeld): string;
begin
  case AFeld of
    exeVerbindung: Result := tblEhen2Verbind.AsString;
    exePartnerName:
      begin
        tblPersonen6.FindKey([tblEhen2Epnum.AsInteger]);
        Result := tblPersonen6Name.AsString;
      end;
    exePartnerVornamen: Result := tblPersonen6Vornamen.AsString;
    exePartnerNummer: Result := IntToStr(tblPersonen6Nummer.AsInteger);
    exeHtag: Result := tblEhen2Htag.AsString;
    exeHmonat: Result := tblEhen2Hmonat.AsString;
    exeHjahr: Result := tblEhen2Hjahr.AsString;
    exeHort: Result := tblEhen2Hort.AsString;
    exeTrauz: Result := tblEhen2Trauz.AsString;
    exeSatag: Result := tblEhen2Satag.AsString;
    exeSamonat: Result := tblEhen2Samonat.AsString;
    exeSajahr: Result := tblEhen2Sajahr.AsString;
    exeSaort: Result := tblEhen2Saort.AsString;
    exeSatrauz: Result := tblEhen2Satrauz.AsString;
    exeSchtag: Result := tblEhen2Schtag.AsString;
    exeSchmonat: Result := tblEhen2Schmonat.AsString;
    exeSchjahr: Result := tblEhen2Schjahr.AsString;
    exeSchort: Result := tblEhen2Schort.AsString;
  else
    Result := '';
  end;
end;

function TDataModule2.LeseExcelPersonenfeld(AFeld: TExcelPersonenfeld): string;
begin
  case AFeld of
    expNummer: Result := IntToStr(tblPersonenNummer.AsInteger);
    expVater: Result := IntToStr(tblPersonenVater.AsInteger);
    expMutter: Result := IntToStr(tblPersonenMutter.AsInteger);
    expName: Result := tblPersonenName.AsString;
    expVornamen: Result := tblPersonenVornamen.AsString;
    expRufname: Result := tblPersonenRufname.AsString;
    expGeschlecht: Result := tblPersonenGeschlecht.AsString;
    expReligion: Result := tblPersonenReligion.AsString;
    expBeruf: Result := tblPersonenBeruf.AsString;
    expGebtag: Result := tblPersonenGebtag.AsString;
    expGebmonat: Result := tblPersonenGebmonat.AsString;
    expGebjahr: Result := tblPersonenGebjahr.AsString;
    expGebort: Result := tblPersonenGebort.AsString;
    expTauftag: Result := tblPersonenTauftag.AsString;
    expTaufmonat: Result := tblPersonenTaufmonat.AsString;
    expTaufjahr: Result := tblPersonenTaufjahr.AsString;
    expTaufort: Result := tblPersonenTaufort.AsString;
    expTaufpat: Result := tblPersonenTaufpat.AsString;
    expLebensort: Result := tblPersonenLebensort.AsString;
    expSttag: Result := tblPersonenSttag.AsString;
    expStmonat: Result := tblPersonenStmonat.AsString;
    expStjahr: Result := tblPersonenStjahr.AsString;
    expStort: Result := tblPersonenStort.AsString;
    expTodesurs: Result := tblPersonenTodesurs.AsString;
    expBegtag: Result := tblPersonenBegtag.AsString;
    expBegmonat: Result := tblPersonenBegmonat.AsString;
    expBegjahr: Result := tblPersonenBegjahr.AsString;
    expBegort: Result := tblPersonenBegort.AsString;
    expQuelle: Result := tblPersonenQuelle.AsString;
    expQuelleg: Result := tblPersonenQuelleg.AsString;
    expQuellet: Result := tblPersonenQuellet.AsString;
    expQuelles: Result := tblPersonenQuelles.AsString;
    expQuelleb: Result := tblPersonenQuelleb.AsString;
    expLebt: Result := tblPersonenLebt.AsString;
    expNamex: Result := tblPersonenNamex.AsString;
    expIDNR: Result := tblPersonenIDNR.AsString;
    expKistat: Result := tblPersonenKistat.AsString;
    expHausname: Result := tblPersonenHausname.AsString;
    expAdr1: Result := tblPersonenAdr1.AsString;
    expAdr2: Result := tblPersonenAdr2.AsString;
    expPLZ: Result := tblPersonenPLZ.AsString;
    expOrt: Result := tblPersonenOrt.AsString;
    expAdrzus: Result := tblPersonenAdrzus.AsString;
    expAlter: Result := tblPersonenAlter.AsString;
  else
    Result := '';
  end;
end;

function TDataModule2.LeseTaufortFuerKorrektur: string;
begin
  Result := tblPersonenTaufort.AsString;
end;

procedure TDataModule2.KorrigiereTauforte(AStart: TNotifyEvent;
  ARegel: TTaufortKorrektur);
var
  NeuerOrt: string;
begin
  if not Assigned(ARegel) then
    raise Exception.Create(DMTaufortkorrekturFehlt);
  tblPersonen.Open;
  tblPersonen.First;
  if Assigned(AStart) then AStart(Self);
  tblPersonen.DisableControls;
  while not tblPersonen.Eof do
  begin
    if ARegel(LeseTaufortFuerKorrektur, NeuerOrt) then
    begin
      tblPersonen.Edit;
      tblPersonenTaufort.AsString := NeuerOrt;
      tblPersonen.Post;
    end;
    tblPersonen.Next;
  end;
  tblPersonen.EnableControls;
end;

procedure TDataModule2.LeereListenEingabefeld(AFeld: TListenEingabefeld);
var
  Feld: TField;
begin
  case AFeld of
    lefBestattungsquelle: Feld := tblPersonenQuelleb;
    lefHeiratsquelle: Feld := tblEhenHqu;
    lefTaufquelle: Feld := tblPersonenQuellet;
    lefSterbequelle: Feld := tblPersonenQuelles;
    lefQuelle: Feld := tblPersonenQuelle;
    lefStandesamtsquelle: Feld := tblEhenSaqu;
    lefScheidungsquelle: Feld := tblEhenSchqu;
    lefGeburtsquelle: Feld := tblPersonenQuelleg;
    lefScheidungsort: Feld := tblEhenSchort;
    lefHeiratsort: Feld := tblEhenHort;
    lefStandesamtsort: Feld := tblEhenSaort;
    lefNachname: Feld := tblPersonenName;
    lefGeburtsort: Feld := tblPersonenGebort;
    lefTaufort: Feld := tblPersonenTaufort;
    lefSterbeort: Feld := tblPersonenStort;
    lefBestattungsort: Feld := tblPersonenBegort;
  else
    Exit;
  end;
  Feld.DataSet.Edit;
  Feld.AsString := '';
  Feld.DataSet.Post;
end;

procedure TDataModule2.BereiteListenaktualisierungVor;
begin
  tblPersonen7.Open;
  tblPersonen7.IndexName := '';
  tblPersonen7.First;
  tblPersonen7.Refresh;

end;

procedure TDataModule2.AktualisiereListenTabellen(
  ANamen, AQuellentitel: TListenwertEmpfaenger;
  AFortschritt: TListenFortschritt);
var
  FortschrittWert: Integer;
begin
  FortschrittWert := 0;
  if Assigned(AFortschritt) then AFortschritt(FortschrittWert);

  tblNachnamen.Close;
  tblNachnamen.EmptyTable;
  tblNachnamen.Open;
  tblNachnamen.IndexName := DSIndexNachname;
  tblOrte.Open;
  tblOrte.First;

  //005F0DDF: Ortsdatensaetze, die nur aus Leerfeldern bestehen, loeschen.
  while not tblOrte.Eof do
  begin
    if Trim(tblOrteAbk.AsString + tblOrtePLZ.AsString +
            tblOrteGde.AsString + tblOrteLkr.AsString +
            tblOrteRegBez.AsString + tblOrteBland.AsString +
            tblOrteLand.AsString + tblOrtePfr.AsString +
            tblOrteGov.AsString + tblOrteMaid.AsString +
            tblOrteLg.AsString + tblOrteBg.AsString) = '' then
      tblOrte.Delete;
    tblOrte.Next;
  end;

  tblOrte.Open;
  tblOrte.IndexName := DSIndexOrt;
  tblBerufe.Close;
  tblBerufe.EmptyTable;
  tblBerufe.Open;
  tblBerufe.IndexName := DSIndexBeruf;
  tblHofnamen.Close;
  tblHofnamen.EmptyTable;
  tblHofnamen.Open;
  tblHofnamen.IndexName := '';
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.First;

  // Nur vollständig leere Quellendatensätze entfernen; ein Titel allein ist gültig.
  while not tblGedcomQuellenTitel.Eof do
  begin
    if Trim(tblGedcomQuellenTitelTitel.AsString +
            tblGedcomQuellenTitelAbk.AsString + tblGedcomQuellenTitelEreig.AsString +
            tblGedcomQuellenTitelVon.AsString + tblGedcomQuellenTitelBis.AsString +
            tblGedcomQuellenTitelStandort.AsString + tblGedcomQuellenTitelPubl.AsString +
            tblGedcomQuellenTitelRep.AsString + tblGedcomQuellenTitelBem.AsString +
            tblGedcomQuellenTitelBestand.AsString + tblGedcomQuellenTitelMed.AsString) = '' then
      tblGedcomQuellenTitel.Delete
    else
      tblGedcomQuellenTitel.Next;
  end;

  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;

  //005F110E: fehlende Eintraege aus Table17 in die Nachtabellen
  //uebernehmen (Namen zusaetzlich in die Namens-Comboboxen).
  while not tblPersonen7.Eof do
  begin
    Inc(FortschrittWert);
    if Assigned(AFortschritt) then AFortschritt(FortschrittWert);
    if Trim(tblPersonen7Name.AsString) <> '' then
      if not tblNachnamen.FindKey([Trim(tblPersonen7Name.AsString)]) then
      begin
        tblNachnamen.Append;
        tblNachnamenName.AsString := Trim(tblPersonen7Name.AsString);
        ANamen(Trim(tblPersonen7Name.AsString));
        tblNachnamen.Post;
      end;

    if Trim(tblPersonen7Beruf.AsString) <> '' then
      if not tblBerufe.FindKey([Trim(tblPersonen7Beruf.AsString)]) then
      begin
        tblBerufe.Append;
        tblBerufeOcc.AsString := Trim(tblPersonen7Beruf.AsString);
        tblBerufe.Post;
      end;

    if Trim(tblPersonen7Hausname.AsString) <> '' then
      if not tblHofnamen.FindKey([Trim(tblPersonen7Hausname.AsString)]) then
      begin
        tblHofnamen.Append;
        tblHofnamenHofname.AsString := Trim(tblPersonen7Hausname.AsString);
        tblHofnamen.Post;
      end;

    if Trim(tblPersonen7Taufort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblPersonen7Taufort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblPersonen7Taufort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblPersonen7Gebort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblPersonen7Gebort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblPersonen7Gebort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblPersonen7Stort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblPersonen7Stort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblPersonen7Stort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblPersonen7Begort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblPersonen7Begort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblPersonen7Begort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblPersonen7Quelle.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblPersonen7Quelle.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblPersonen7Quelle.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    if Trim(tblPersonen7Quellet.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblPersonen7Quellet.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblPersonen7Quellet.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    if Trim(tblPersonen7Quelleg.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblPersonen7Quelleg.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblPersonen7Quelleg.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    if Trim(tblPersonen7Quelles.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblPersonen7Quelles.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblPersonen7Quelles.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    if Trim(tblPersonen7Quelleb.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblPersonen7Quelleb.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblPersonen7Quelleb.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    tblPersonen7.Next;
  end;

  tblEhen4.Open;
  tblEhen4.First;

  //005F1B76: dasselbe fuer die Orts- und Quellenfelder von Table18.
  while not tblEhen4.Eof do
  begin
    Inc(FortschrittWert);
    if Assigned(AFortschritt) then AFortschritt(FortschrittWert);
    if Trim(tblEhen4Hort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblEhen4Hort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblEhen4Hort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblEhen4Saort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblEhen4Saort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblEhen4Saort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblEhen4Schort.AsString) <> '' then
      if not tblOrte.FindKey([Trim(tblEhen4Schort.AsString)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Trim(tblEhen4Schort.AsString);
        tblOrte.Post;
      end;

    if Trim(tblEhen4Hqu.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblEhen4Hqu.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblEhen4Hqu.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    if Trim(tblEhen4Saqu.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblEhen4Saqu.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblEhen4Saqu.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    if Trim(tblEhen4Schqu.AsString) <> '' then
      if not tblGedcomQuellenTitel.FindKey([Trim(tblEhen4Schqu.AsString)]) then
      begin
        tblGedcomQuellenTitel.Append;
        tblGedcomQuellenTitelTitel.AsString := Trim(tblEhen4Schqu.AsString);
        tblGedcomQuellenTitel.Post;
      end;

    tblEhen4.Next;
  end;

  tblGedcomQuellenTitel.First;

  //005F2414: alle Quellentitel in die Quellen-Comboboxen uebernehmen,
  //ebenfalls ohne Pruefung auf Leerstring.
  while not tblGedcomQuellenTitel.Eof do
  begin
    Inc(FortschrittWert);
    if Assigned(AFortschritt) then AFortschritt(FortschrittWert);
    AQuellentitel(Trim(tblGedcomQuellenTitelTitel.AsString));
    tblGedcomQuellenTitel.Next;
  end;

end;

function LeseKindAusDatensatz(ADaten: TDataSet): TPersonenKindDaten;
begin
  Result.Nummer := ADaten.FieldByName(DSFeldNummer).AsInteger;
  Result.Vater := ADaten.FieldByName(DSFeldVater).AsInteger;
  Result.Mutter := ADaten.FieldByName(DSFeldMutter).AsInteger;
  Result.Name := ADaten.FieldByName(DSFeldName).AsString;
  Result.Vornamen := ADaten.FieldByName(DSFeldVornamen).AsString;
  Result.Namex := ADaten.FieldByName('Namex').AsString;
  Result.Beruf := ADaten.FieldByName('Beruf').AsString;
  Result.Lebensort := ADaten.FieldByName('Lebensort').AsString;
  Result.Gebort := ADaten.FieldByName('Gebort').AsString;
  Result.Stort := ADaten.FieldByName('Stort').AsString;
  Result.Gebjahr := ADaten.FieldByName(DSFeldGeburtsjahr).AsString;
  Result.Taufjahr := ADaten.FieldByName(DSFeldTaufjahr).AsString;
  Result.Stjahr := ADaten.FieldByName(DSFeldSterbejahr).AsString;
  Result.Begjahr := ADaten.FieldByName(DSFeldBestattungsjahr).AsString;
end;

function TDataModule2.SpeicherePersonensatz(out AIndexfehler: Integer): Boolean;
begin
  Result := True;
  AIndexfehler := 0;
  if tblPersonen.State in [dsEdit, dsInsert] then
    if (Trim(tblPersonenName.AsString) = '') and
       (Trim(tblPersonenVornamen.AsString) = '') then
    begin
      if tblPersonen.State = dsInsert then
        tblPersonen.Cancel
      else
        tblPersonen.Post;
      Exit;
    end;
  if tblPersonen.State = dsInsert then
    if tblPersonen2.FindKey([tblPersonenNummer.AsInteger]) then
    begin
      AIndexfehler := tblPersonen.RecNo;
      Result := False;
    end
    else
      tblPersonen.Post;
end;

procedure TDataModule2.SpeichereKinderreihenfolge(
  ASprungdaten: TPersonenSprungdaten; AZeilen: Integer);
var
  I, Nummer: Integer;
begin
  tblPersonen7.Open;
  tblPersonen7.First;
  tblPersonen7.IndexName := '';
  for I := 0 to AZeilen - 1 do
    if ASprungdaten.Nummer(I, Nummer) and tblPersonen7.FindKey([Nummer]) then
    begin
      tblPersonen7.Edit;
      tblPersonen7Indj.AsString := RightStr('0000' + IntToStr(I), 4);
      tblPersonen7Indm.AsString := '';
      tblPersonen7.Post;
    end;
  tblPersonen7.Refresh;
  tblPersonen.Refresh;
end;

procedure TDataModule2.SpeichereVerbindungsreihenfolge(
  ASprungdaten: TPersonenSprungdaten; AZeilen: Integer);
var
  I, Nummer: Integer;
begin
  for I := 0 to AZeilen - 1 do
  begin
    tblEhen.First;
    while not tblEhen.Eof do
    begin
      if ASprungdaten.Nummer(I, Nummer) and
         (Nummer = tblEhenEpnum.AsInteger) then
      begin
        tblEhen.Edit;
        tblEhenIndj.AsString := RightStr('0000' + IntToStr(I), 4);
        tblEhenIndm.AsString := '';
        tblEhen.Post;
      end;
      tblEhen.Next;
    end;
  end;
  tblEhen.Refresh;
end;

procedure TDataModule2.LeseBiologischeKinder(AJahresfilter: Integer;
  out AKinder: TPersonenKinder; out APartner: TPersonenPartnerNummern;
  out AGeschlecht: string; out AAnzahl: Integer;
  out AFilterAngewendet: Boolean);
var
  I: Integer;
begin
  SetLength(AKinder, 0);
  SetLength(APartner, 0);
  AGeschlecht := '';
  AAnzahl := 0;
  AFilterAngewendet := False;
  if tblPersonen.RecordCount < 2 then Exit;
  if AJahresfilter > 1 then
  begin
    tblPersonen4.Filter := jahrFilterText(AJahresfilter);
    tblPersonen4.Filtered := True;
    AFilterAngewendet := True;
  end;
  tblEhen.First;
  while not tblEhen.Eof do
  begin
    I := Length(APartner);
    SetLength(APartner, I + 1);
    APartner[I] := tblEhenEpnum.AsInteger;
    tblEhen.Next;
  end;
  AGeschlecht := UpperCase(tblPersonenGeschlecht.AsString);
  if AGeschlecht = 'M' then
    tblPersonen4.IndexFieldNames := DSFeldindexVaterKinder
  else
    tblPersonen4.IndexFieldNames := DSFeldindexMutterKinder;
  AAnzahl := tblPersonen4.RecordCount;
  tblPersonen4.First;
  I := 0;
  while (I < AAnzahl) and not tblPersonen4.Eof do
  begin
    SetLength(AKinder, I + 1);
    AKinder[I].Nummer := tblPersonen4Nummer.AsInteger;
    AKinder[I].Vater := tblPersonen4Vater.AsInteger;
    AKinder[I].Mutter := tblPersonen4Mutter.AsInteger;
    AKinder[I].Name := tblPersonen4Name.AsString;
    AKinder[I].Vornamen := tblPersonen4Vornamen.AsString;
    AKinder[I].Namex := tblPersonen4Namex.AsString;
    AKinder[I].Gebjahr := tblPersonen4Gebjahr.AsString;
    AKinder[I].Taufjahr := tblPersonen4Taufjahr.AsString;
    AKinder[I].Stjahr := tblPersonen4Stjahr.AsString;
    AKinder[I].Begjahr := tblPersonen4Begjahr.AsString;
    Inc(I);
    tblPersonen4.Next;
  end;
end;

procedure TDataModule2.LeseAdoptivkinder(out AKinder: TPersonenKinder);
var
  Adoptiv, Personen: TTable;
  Adoptivvater, Adoptivmutter, Kindnummer: TField;
  Person, Nummer, I: Integer;
begin
  SetLength(AKinder, 0);
  Adoptiv := TTable.Create(nil);
  Personen := TTable.Create(nil);
  try
    Adoptiv.DatabaseName := tblPersonen.DatabaseName;
    Adoptiv.TableName := tblAdoptionen.TableName;
    Personen.DatabaseName := tblPersonen.DatabaseName;
    Personen.TableName := tblPersonen.TableName;
    if tblPersonen4.Filtered then
    begin
      Personen.Filter := tblPersonen4.Filter;
      Personen.Filtered := True;
    end;
    Adoptiv.Open;
    Personen.Open;
    Adoptivvater := Adoptiv.FieldByName(DSFeldAdoptivvater);
    Adoptivmutter := Adoptiv.FieldByName(DSFeldAdoptivmutter);
    Kindnummer := Adoptiv.FieldByName(DSFeldNummer);
    Person := tblPersonenNummer.AsInteger;
    Adoptiv.First;
    while not Adoptiv.Eof do
    begin
      if (Person > 0) and
         ((Adoptivvater.AsInteger = Person) or
          (Adoptivmutter.AsInteger = Person)) then
      begin
        Nummer := Kindnummer.AsInteger;
        if (Nummer > 0) and (Nummer <> Person) and Personen.FindKey([Nummer]) then
        begin
          I := Length(AKinder);
          SetLength(AKinder, I + 1);
          AKinder[I] := LeseKindAusDatensatz(Personen);
        end;
      end;
      Adoptiv.Next;
    end;
  finally
    Personen.Free;
    Adoptiv.Free;
  end;
end;

procedure TDataModule2.LeseWeitereKinder(out AKinder: TPersonenKinder;
  out APerson: Integer);
var
  Personen: TTable;
  ElternFeldRef, VaterFeld, MutterFeld, NummerFeld: TField;
  Person, Nummer, I: Integer;
  Elternfeld: string;
begin
  SetLength(AKinder, 0);
  Person := tblPersonenNummer.AsInteger;
  APerson := Person;
  if Person <= 0 then Exit;
  Personen := TTable.Create(nil);
  try
    Personen.DatabaseName := tblPersonen.DatabaseName;
    Personen.TableName := tblPersonen.TableName;
    if tblPersonen4.Filtered then
    begin
      Personen.Filter := tblPersonen4.Filter;
      Personen.Filtered := True;
    end;
    Personen.Open;
    if UpperCase(Trim(tblPersonenGeschlecht.AsString)) = 'M' then
    begin
      Personen.IndexName := DSIndexMutter;
      Elternfeld := DSFeldMutter;
    end
    else
    begin
      Personen.IndexName := DSIndexVater;
      Elternfeld := DSFeldVater;
    end;
    if not Personen.FindKey([Person]) then Exit;
    VaterFeld := Personen.FieldByName(DSFeldVater);
    MutterFeld := Personen.FieldByName(DSFeldMutter);
    NummerFeld := Personen.FieldByName(DSFeldNummer);
    if Elternfeld = DSFeldVater then ElternFeldRef := VaterFeld
    else ElternFeldRef := MutterFeld;
    while not Personen.Eof and
      (ElternFeldRef.AsInteger = Person) do
    begin
      Nummer := NummerFeld.AsInteger;
      if (Nummer > 0) and (Nummer <> Person) and
         ((MutterFeld.AsInteger = Person) or
          (VaterFeld.AsInteger = Person)) then
      begin
        I := Length(AKinder);
        SetLength(AKinder, I + 1);
        AKinder[I] := LeseKindAusDatensatz(Personen);
      end;
      Personen.Next;
    end;
  finally
    Personen.Free;
  end;
end;

procedure TDataModule2.LesePersonenVerbindungen(
  out AVerbindungen: TPersonenVerbindungen);
var
  I, Person: Integer;
  Kinder, Partner: TTable;

  procedure ErgaenzePartner(ANummer, AKind: Integer);
  var
    J: Integer;
  begin
    if (ANummer <= 0) or (ANummer = Person) or
      (AKind <= 0) or (AKind = Person) or (AKind = ANummer) then Exit;
    for J := 0 to High(AVerbindungen) do
      if AVerbindungen[J].Nummer = ANummer then Exit;
    if not Partner.FindKey([ANummer]) then Exit;
    J := Length(AVerbindungen);
    SetLength(AVerbindungen, J + 1);
    AVerbindungen[J].Nummer := ANummer;
    AVerbindungen[J].Gespeichert := False;
    AVerbindungen[J].Name := Partner.FieldByName(DSFeldName).AsString;
    AVerbindungen[J].Vornamen := Partner.FieldByName(DSFeldVornamen).AsString;
    AVerbindungen[J].Namex := Partner.FieldByName('Namex').AsString;
    AVerbindungen[J].Beruf := Partner.FieldByName('Beruf').AsString;
    AVerbindungen[J].Lebensort := Partner.FieldByName('Lebensort').AsString;
    AVerbindungen[J].Gebort := Partner.FieldByName('Gebort').AsString;
    AVerbindungen[J].Stort := Partner.FieldByName('Stort').AsString;
    AVerbindungen[J].Gebjahr := Partner.FieldByName(DSFeldGeburtsjahr).AsString;
    AVerbindungen[J].Taufjahr := Partner.FieldByName(DSFeldTaufjahr).AsString;
    AVerbindungen[J].Sttag := Partner.FieldByName(DSFeldSterbetag).AsString;
    AVerbindungen[J].Stmonat := Partner.FieldByName(DSFeldSterbemonat).AsString;
    AVerbindungen[J].Stjahr := Partner.FieldByName(DSFeldSterbejahr).AsString;
    AVerbindungen[J].Begtag := Partner.FieldByName(DSFeldBestattungstag).AsString;
    AVerbindungen[J].Begmonat := Partner.FieldByName(DSFeldBestattungsmonat).AsString;
    AVerbindungen[J].Begjahr := Partner.FieldByName(DSFeldBestattungsjahr).AsString;
  end;

  procedure SucheKinder(const AIndex, AElternfeld, APartnerfeld: string);
  var
    Elternfeld, Partnerfeld, Kindfeld: TField;
  begin
    Kinder.IndexName := AIndex;
    if not Kinder.FindKey([Person]) then Exit;
    Elternfeld := Kinder.FieldByName(AElternfeld);
    Partnerfeld := Kinder.FieldByName(APartnerfeld);
    Kindfeld := Kinder.FieldByName(DSFeldNummer);
    while not Kinder.Eof and (Elternfeld.AsInteger = Person) do
    begin
      ErgaenzePartner(Partnerfeld.AsInteger, Kindfeld.AsInteger);
      Kinder.Next;
    end;
  end;
begin
  SetLength(AVerbindungen, tblEhen.RecordCount);
  tblEhen.First;
  for I := 0 to High(AVerbindungen) do
  begin
    AVerbindungen[I].Nummer := tblEhenEpnum.AsInteger;
    AVerbindungen[I].Gespeichert := True;
    if AVerbindungen[I].Nummer > 0 then
    begin
      AVerbindungen[I].Name := tblPersonen3Name.AsString;
      AVerbindungen[I].Vornamen := tblPersonen3Vornamen.AsString;
      AVerbindungen[I].Namex := tblPersonen3Namex.AsString;
      AVerbindungen[I].Beruf := tblPersonen3Beruf.AsString;
      AVerbindungen[I].Lebensort := tblPersonen3Lebensort.AsString;
      AVerbindungen[I].Gebort := tblPersonen3Gebort.AsString;
      AVerbindungen[I].Stort := tblPersonen3Stort.AsString;
      AVerbindungen[I].Gebjahr := tblPersonen3Gebjahr.AsString;
      AVerbindungen[I].Taufjahr := tblPersonen3Taufjahr.AsString;
      AVerbindungen[I].Sttag := tblPersonen3Sttag.AsString;
      AVerbindungen[I].Stmonat := tblPersonen3Stmonat.AsString;
      AVerbindungen[I].Stjahr := tblPersonen3Stjahr.AsString;
      AVerbindungen[I].Begtag := tblPersonen3Begtag.AsString;
      AVerbindungen[I].Begmonat := tblPersonen3Begmonat.AsString;
      AVerbindungen[I].Begjahr := tblPersonen3Begjahr.AsString;
    end;
    AVerbindungen[I].Verbindungsart := tblEhenVerbind.AsString;
    AVerbindungen[I].Trennungsjahr := tblEhenSajahr.AsString;
    AVerbindungen[I].Heiratsjahr := tblEhenHjahr.AsString;
    tblEhen.Next;
  end;
  Person := tblPersonenNummer.AsInteger;
  if Person <= 0 then Exit;
  Kinder := TTable.Create(nil);
  Partner := TTable.Create(nil);
  try
    Kinder.DatabaseName := tblPersonen.DatabaseName;
    Kinder.TableName := tblPersonen.TableName;
    Partner.DatabaseName := tblPersonen.DatabaseName;
    Partner.TableName := tblPersonen.TableName;
    Kinder.Open;
    Partner.Open;
    SucheKinder(DSIndexVater, DSFeldVater, DSFeldMutter);
    SucheKinder(DSIndexMutter, DSFeldMutter, DSFeldVater);
  finally
    Partner.Free;
    Kinder.Free;
  end;
end;

procedure TDataModule2.LesePersonenEltern(out AEltern: TPersonenElternDaten);
var
  Adoptiv: TTable;
  Vater, Mutter: Integer;

  function LeseElternperson(ANummer: Integer): TElternPersonDaten;
  begin
    Result.Gefunden := tblPersonen5.FindKey([ANummer]);
    Result.Nummer := 0;
    Result.Name := '';
    Result.Vornamen := '';
    Result.Namex := '';
    Result.Geschlecht := '';
    Result.Beruf := '';
    Result.Lebensort := '';
    Result.Gebort := '';
    Result.Stort := '';
    Result.Gebjahr := '';
    Result.Taufjahr := '';
    Result.Stjahr := '';
    Result.Begjahr := '';
    if Result.Gefunden then
    begin
      Result.Nummer := tblPersonen5Nummer.AsInteger;
      Result.Name := tblPersonen5Name.AsString;
      Result.Vornamen := tblPersonen5Vornamen.AsString;
      Result.Namex := tblPersonen5Namex.AsString;
      Result.Geschlecht := tblPersonen5Geschlecht.AsString;
      Result.Beruf := tblPersonen5Beruf.AsString;
      Result.Lebensort := tblPersonen5Lebensort.AsString;
      Result.Gebort := tblPersonen5Gebort.AsString;
      Result.Stort := tblPersonen5Stort.AsString;
      Result.Gebjahr := tblPersonen5Gebjahr.AsString;
      Result.Taufjahr := tblPersonen5Taufjahr.AsString;
      Result.Stjahr := tblPersonen5Stjahr.AsString;
      Result.Begjahr := tblPersonen5Begjahr.AsString;
    end;
  end;
begin
  tblPersonen5.IndexName := '';
  AEltern.Vater := LeseElternperson(tblPersonenVater.AsInteger);
  AEltern.Mutter := LeseElternperson(tblPersonenMutter.AsInteger);
  Adoptiv := TTable.Create(nil);
  try
    Adoptiv.DatabaseName := tblPersonen.DatabaseName;
    Adoptiv.TableName := tblAdoptionen.TableName;
    Adoptiv.Open;
    Vater := 0;
    Mutter := 0;
    if Adoptiv.FindKey([tblPersonenNummer.AsInteger]) then
    begin
      Vater := Adoptiv.FieldByName(DSFeldAdoptivvater).AsInteger;
      Mutter := Adoptiv.FieldByName(DSFeldAdoptivmutter).AsInteger;
    end;
    AEltern.AdoptivvaterNummer := Vater;
    AEltern.AdoptivmutterNummer := Mutter;
    AEltern.Adoptivvater := LeseElternperson(Vater);
    AEltern.Adoptivmutter := LeseElternperson(Mutter);
  finally
    Adoptiv.Free;
  end;
end;

procedure TDataModule2.LesePersonenAnzeigeKopf(
  out AKopf: TPersonenAnzeigeKopf);
begin
  AKopf.Name := tblPersonenName.AsString;
  AKopf.Quelle := tblPersonenQuelle.AsString;
  AKopf.QuelleGeburt := tblPersonenQuelleg.AsString;
  AKopf.QuelleTaufe := tblPersonenQuellet.AsString;
  AKopf.QuelleSterben := tblPersonenQuelles.AsString;
  AKopf.QuelleBeerdigung := tblPersonenQuelleb.AsString;
end;

procedure TDataModule2.BeginnePersonenLadevorgang;
begin
  Inc(FPersonenLadevorgangTiefe);
  BeginneProgrammarbeit;
end;

procedure TDataModule2.BeendePersonenLadevorgang;
begin
  if FPersonenLadevorgangTiefe <= 0 then
    raise Exception.Create(DMLademodusNichtAktiv);
  Dec(FPersonenLadevorgangTiefe);
  BeendeProgrammarbeit;
end;

function TDataModule2.PersonenLadevorgangAktiv: Boolean;
begin
  Result := FPersonenLadevorgangTiefe > 0;
end;

procedure TDataModule2.BeginneSicherungsWiederherstellung;
begin
  BeginnePersonenLadevorgang;
  Inc(FSicherungsWiederherstellungTiefe);
end;

procedure TDataModule2.BeendeSicherungsWiederherstellung;
begin
  if FSicherungsWiederherstellungTiefe <= 0 then
    raise Exception.Create(DMWiederherstellungNichtAktiv);
  Dec(FSicherungsWiederherstellungTiefe);
  BeendePersonenLadevorgang;
end;

procedure TDataModule2.PersonenBeforePost(DataSet: TDataSet);
var
  Kommentar: TField;
  Snapshot, Normalisiert: string;
begin
  Kommentar := DataSet.FindField(DSFeldKommentar);
  if Kommentar = nil then
    raise Exception.Create(DMKommentarfeldFehlt);

  if DataSet.State = dsInsert then
  begin
    { Waehrend der .hej-Wiederherstellung werden Kommentare und Zeiten
      wie im Original unveraendert uebernommen: keine neue UID und keine
      neue Aenderungszeit (wie bei CHAN dokumentiert). GEDCOM-Import und
      neue Personen im Editor laufen mit Tiefe 0 und erhalten die UID. }
    if FSicherungsWiederherstellungTiefe = 0 then
      Kommentar.AsString := PersonenUIDErgaenzen(Kommentar.AsString);
    if (FSicherungsWiederherstellungTiefe = 0) and
      not HatPersonenCHAN(Kommentar.AsString) then
      Kommentar.AsString := PersonenCHANSetzen(Kommentar.AsString, Now);
  end
  else if (DataSet.State = dsEdit) and not PersonenLadevorgangAktiv then
  begin
    if DataSet = tblPersonen then Snapshot := FPersonenBearbeitungSnapshot
    else if DataSet = tblPersonen6 then Snapshot := FPersonen6BearbeitungSnapshot
    else if DataSet = tblPersonen7 then Snapshot := FPersonen7BearbeitungSnapshot
    else Snapshot := '';
    if (Snapshot <> '') and (Snapshot <> PersonenSnapshot(DataSet)) then
      Kommentar.AsString := PersonenCHANSetzen(Kommentar.AsString, Now);
  end;
  Normalisiert := NormalisiereVirtuelleFelder(Kommentar.AsString);
  if Normalisiert <> Kommentar.AsString then Kommentar.AsString := Normalisiert;
end;

function TDataModule2.PersonenSnapshot(DataSet: TDataSet): string;
var
  I: Integer;
  Feld: TField;
  Wert: string;
begin
  Result := '';
  for I := 0 to DataSet.FieldCount - 1 do
  begin
    Feld := DataSet.Fields[I];
    if Feld.DataType = ftGraphic then Continue;
    if Feld.IsNull then Wert := #0
    else Wert := #1 + Feld.AsString;
    Result := Result + IntToStr(Length(Feld.FieldName)) + ':' + Feld.FieldName +
      IntToStr(Length(Wert)) + ':' + Wert;
  end;
end;

procedure TDataModule2.PersonenBeforeEdit(DataSet: TDataSet);
var
  Snapshot: string;
begin
  Snapshot := PersonenSnapshot(DataSet);
  if DataSet = tblPersonen then FPersonenBearbeitungSnapshot := Snapshot
  else if DataSet = tblPersonen6 then FPersonen6BearbeitungSnapshot := Snapshot
  else if DataSet = tblPersonen7 then FPersonen7BearbeitungSnapshot := Snapshot;
end;

procedure TDataModule2.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FOrtPauseBesitzer) then
  begin
    FOrtPauseBesitzer := nil;
    FOrtPauseAbfrage := nil;
  end;
end;

procedure TDataModule2.SetzeOrtPauseAbfrage(ABesitzer: TComponent;
  AAbfrage: TOrtPauseAbfrage);
begin
  if FOrtPauseBesitzer <> nil then
    FOrtPauseBesitzer.RemoveFreeNotification(Self);
  FOrtPauseBesitzer := ABesitzer;
  FOrtPauseAbfrage := AAbfrage;
  if FOrtPauseBesitzer <> nil then FOrtPauseBesitzer.FreeNotification(Self);
end;

procedure TDataModule2.StoppeOrtsvorschlaege;
begin
  if FOrtAktiv then
    raise Exception.Create(DMOrtsberechnungAktiv);
  if FOrtTimer <> nil then FOrtTimer.Enabled := False;
  FreeAndNil(FOrtTimer);
  SchliesseOrtScan;
  FreeAndNil(FOrtIndex);
  FOrtFehler := '';
  FOrtFertig := False;
  FOrtPausiert := False;
end;

procedure TDataModule2.SchliesseOrtScan;
var
  I: Integer;
begin
  FreeAndNil(FOrtScan);
  for I := Low(FOrtTabellen) to High(FOrtTabellen) do
    FreeAndNil(FOrtTabellen[I]);
end;

procedure TDataModule2.StarteOrtsvorschlaege;
var
  I: Integer;
  Quellen: array[0..3] of TTable;
begin
  if FOrtAktiv then
    raise Exception.Create(DMOrtsberechnungAktiv);
  StoppeOrtsvorschlaege;
  Quellen[0] := tblPersonen6;
  Quellen[1] := tblEhen4;
  Quellen[2] := tblGedcomQuellenTitel;
  Quellen[3] := tblOrte;
  try
    FOrtIndex := TOrtVorschlaege.Create;
    for I := Low(FOrtTabellen) to High(FOrtTabellen) do
    begin
      FOrtTabellen[I] := TTable.Create(nil);
      FOrtTabellen[I].SessionName := Quellen[I].SessionName;
      FOrtTabellen[I].DatabaseName := Quellen[I].DatabaseName;
      FOrtTabellen[I].TableName := Quellen[I].TableName;
      FOrtTabellen[I].ReadOnly := True;
    end;
    FOrtScan := TOrtScan.Create(FOrtIndex, FOrtTabellen[0], FOrtTabellen[1],
      FOrtTabellen[2], FOrtTabellen[3]);
    FOrtMenge := 100;
    FOrtTimer := TTimer.Create(nil);
    FOrtTimer.Enabled := False;
    FOrtTimer.Interval := 100;
    FOrtTimer.OnTimer := OrtTimerTick;
    FOrtTimer.Enabled := True;
  except
    StoppeOrtsvorschlaege;
    raise;
  end;
end;

procedure TDataModule2.PausiereOrtsvorschlaege(APausieren: Boolean);
begin
  FOrtPausiert := APausieren;
end;

procedure TDataModule2.OrtTimerTick(Sender: TObject);
var
  Anfang, Dauer, Anzahl: Cardinal;
  NeueMenge: Double;
begin
  if FOrtPausiert or FOrtAktiv or (FOrtScan = nil) then Exit;
  if Assigned(FOrtPauseAbfrage) and FOrtPauseAbfrage then Exit;
  FOrtAktiv := True;
  FOrtTimer.Enabled := False;
  try
    try
      Anfang := GetTickCount;
      Anzahl := FOrtScan.Schritt(FOrtMenge, 75);
      Dauer := Cardinal(GetTickCount - Anfang);
      if Anzahl > 0 then
      begin
        if Dauer = 0 then NeueMenge := FOrtMenge * 2
        else NeueMenge := Anzahl * 75.0 / Dauer;
        if NeueMenge < 1 then NeueMenge := 1;
        if NeueMenge > 1000 then NeueMenge := 1000;
        FOrtMenge := Round(NeueMenge);
      end;
      if FOrtScan.Fertig then
      begin
        SchliesseOrtScan;
        FOrtFertig := True;
      end
      else
      begin
        if Dauer < 100 then FOrtTimer.Interval := 100 - Dauer
        else FOrtTimer.Interval := 1;
        FOrtTimer.Enabled := True;
      end;
    except
      on E: Exception do
      begin
        FOrtFehler := E.Message;
        SchliesseOrtScan;
      end;
    end;
  finally
    FOrtAktiv := False;
  end;
end;

procedure TDataModule2.VerarbeiteOrtsvorschlaege;
begin
  OrtTimerTick(nil);
end;

procedure TDataModule2.OrtsvorschlagSnapshot(const AFilter: string;
  AVerwendeteOrte, AErgebnis: TStrings);
begin
  if FOrtFehler <> '' then
    raise Exception.Create(DMOrtsvorschlaegeFehler + FOrtFehler);
  if FOrtIndex = nil then
    raise Exception.Create(DMOrtsvorschlaegeNichtGestartet);
  FOrtIndex.Snapshot(AFilter, AVerwendeteOrte, AErgebnis, 20);
end;

procedure TDataModule2.MerkeOrtsvorschlag(const AOrt: string);
begin
  if FOrtIndex <> nil then FOrtIndex.Merke(AOrt);
end;

procedure TDataModule2.RegistriereOrt(const AOrt: string);
begin
  MerkeOrtsvorschlag(AOrt);
  if Trim(AOrt) <> '' then
  begin
    tblOrte.Open;
    tblOrte.IndexName := DSIndexOrt;
    if not tblOrte.FindKey([AOrt]) then
    begin
      tblOrte.Append;
      tblOrteOrt.AsString := AOrt;
      tblOrte.Post;
    end;
  end;
end;

procedure TDataModule2.RegistriereDetailsEheorte(const AHeirat, AStandesamt,
  AScheidung: string);
var
  Orte: array[0..2] of string;
  I: Integer;
begin
  Orte[0] := AHeirat;
  Orte[1] := AStandesamt;
  Orte[2] := AScheidung;
  for I := 0 to 2 do
    if Trim(Orte[I]) <> '' then
      if not tblOrte.FindKey([Copy(Orte[I], 1, 10)]) then
      begin
        tblOrte.Append;
        tblOrteOrt.AsString := Orte[I];
        tblOrte.Post;
      end;
  for I := 0 to 2 do
    MerkeOrtsvorschlag(Orte[I]);
end;

procedure TDataModule2.PruefeDetailsEhePersonenquelle(APersonen: TDataSet);
begin
  if (APersonen = nil) or not APersonen.Active or
    not (APersonen is TTable) then
    raise Exception.Create(DMEhePersonenquelleUngueltig);
  if (CompareText(TTable(APersonen).DatabaseName, tblEhen.DatabaseName) <> 0) or
    (CompareText(TTable(APersonen).SessionName, tblEhen.SessionName) <> 0) or
    (CompareText(TTable(APersonen).TableName, tblPersonen.TableName) <> 0) then
    raise Exception.Create(DMEhePersonenquelleUngueltig);
end;

procedure TDataModule2.SpeichereDetailsEhe(APersonen: TDataSet; APartner: Integer;
  ALesen: TEheSpiegelwerteLesen);
var
  Werte: TEheSpiegelwerte;
  Ehen: TTable;
  EigeneTabelle: Boolean;
begin
  PruefeDetailsEhePersonenquelle(APersonen);
  if APartner <= 0 then
  begin
    if (APersonen = tblPersonen) and (tblEhen.RecordCount > 0) then
      if (tblEhenNummer.AsInteger = 0) or (tblEhenEpnum.AsInteger = 0) then
        tblEhen.Delete;
    Exit;
  end;
  if APersonen.FieldByName(DSFeldNummer).AsInteger <= 0 then Exit;
  if APersonen.State in [dsEdit, dsInsert] then APersonen.Post;
  ALesen(Werte);
  EigeneTabelle := APersonen <> tblPersonen;
  if EigeneTabelle then Ehen := TTable.Create(nil)
  else Ehen := tblEhen;
  try
    if EigeneTabelle then
    begin
      Ehen.SessionName := TTable(APersonen).SessionName;
      Ehen.DatabaseName := TTable(APersonen).DatabaseName;
      Ehen.TableName := tblEhen.TableName;
      Ehen.Open;
    end;
    Ehen.Append;
    Ehen.FieldByName(DSFeldNummer).AsInteger :=
      APersonen.FieldByName(DSFeldNummer).AsInteger;
    Ehen.FieldByName(DSFeldEhepartner).AsInteger := APartner;
    Ehen.FieldByName(DSFeldVerbindung).AsString := Werte.Verbindung;
    Ehen.FieldByName(DSFeldHeiratstag).AsString := Werte.HTag;
    Ehen.FieldByName(DSFeldHeiratsmonat).AsString := Werte.HMonat;
    Ehen.FieldByName(DSFeldHeiratsjahr).AsString := Werte.HJahr;
    Ehen.FieldByName(DSFeldHeiratszeugen).AsString := Werte.HTrauzeugen;
    Ehen.FieldByName(DSFeldHeiratsquelle).AsString := Werte.HQuelle;
    Ehen.FieldByName(DSFeldHeiratsort).AsString := Werte.HOrt;
    Ehen.FieldByName(DSFeldStandesamttag).AsString := Werte.SaTag;
    Ehen.FieldByName(DSFeldStandesamtmonat).AsString := Werte.SaMonat;
    Ehen.FieldByName(DSFeldStandesamtjahr).AsString := Werte.SaJahr;
    Ehen.FieldByName(DSFeldStandesamtzeugen).AsString := Werte.SaTrauzeugen;
    Ehen.FieldByName(DSFeldStandesamtquelle).AsString := Werte.SaQuelle;
    Ehen.FieldByName(DSFeldStandesamtort).AsString := Werte.SaOrt;
    Ehen.FieldByName(DSFeldScheidungstag).AsString := Werte.SchTag;
    Ehen.FieldByName(DSFeldScheidungsmonat).AsString := Werte.SchMonat;
    Ehen.FieldByName(DSFeldScheidungsjahr).AsString := Werte.SchJahr;
    Ehen.FieldByName(DSFeldScheidungsort).AsString := Werte.SchOrt;
    Ehen.FieldByName(DSFeldScheidungsquelle).AsString := Werte.SchQuelle;
    SpeichereEheFallsNoetig(Ehen);
  finally
    if EigeneTabelle then Ehen.Free;
  end;
end;

procedure TDataModule2.UebernehmeDetailsElternteil(APersonen: TDataSet;
  AKind, AElternteil: Integer; ARolle: TFamilienVerknuepfung);
begin
  if (APersonen = nil) or not APersonen.Active then
    raise Exception.Create(DMAusgewaehltePersonFehlt);
  if APersonen.State in [dsEdit, dsInsert] then APersonen.Post;
  if APersonen is TTable then TTable(APersonen).IndexName := '';
  if not APersonen.Locate(DSFeldNummer, AKind, []) then
    raise Exception.Create(DMKindFehlt);
  APersonen.Edit;
  if ARolle = fvVater then
    APersonen.FieldByName(DSFeldVater).AsInteger := AElternteil;
  if ARolle = fvMutter then
    APersonen.FieldByName(DSFeldMutter).AsInteger := AElternteil;
  APersonen.Post;
  if APersonen is TTable then APersonen.Refresh;
  if APersonen = tblPersonen then
  begin
    tblPersonen2.Refresh;
    tblPersonen6.Refresh;
  end;
end;

procedure TDataModule2.BereiteElternEinfuegenVor;
begin
  if tblPersonen.State in [dsEdit, dsInsert] then
  begin
    if tblPersonenNummer.AsInteger > 0 then
      tblPersonen.Post
    else
      tblPersonen.Delete;
  end;
  tblNachnamen.Open;
end;

function TDataModule2.EntferneNamenlosenDetailsDatensatz(
  APersonen: TDataSet): Boolean;
begin
  Result := False;
  if (APersonen = nil) or (APersonen.State <> dsInsert) then Exit;
  if Trim(APersonen.FieldByName(DSFeldName).AsString) = '' then
    if Trim(APersonen.FieldByName(DSFeldVornamen).AsString) = '' then
    begin
      APersonen.Cancel;
      Result := True;
    end;
end;

procedure TDataModule2.PositioniereNachDetails(APersonen: TDataSet;
  ANummer: Integer);
begin
  if (APersonen = nil) or not APersonen.Active then Exit;
  if APersonen.State in [dsEdit, dsInsert] then APersonen.Post;
  if APersonen is TTable then
  begin
    TTable(APersonen).IndexName := '';
    TTable(APersonen).FindKey([ANummer]);
  end
  else
    APersonen.Locate(DSFeldNummer, ANummer, []);
end;

procedure TDataModule2.AktualisiereDetailsIndexdatum(APersonen: TDataSet);
var
  Jahr, Monat, Tag: string;
begin
  if (APersonen = nil) or not APersonen.Active or
    ((APersonen.State <> dsInsert) and APersonen.IsEmpty) then Exit;
  if Trim(APersonen.FieldByName(DSFeldGeburtsjahr).AsString) <> '' then
  begin
    Jahr := APersonen.FieldByName(DSFeldGeburtsjahr).AsString;
    Monat := APersonen.FieldByName(DSFeldGeburtsmonat).AsString;
    Tag := APersonen.FieldByName(DSFeldGeburtstag).AsString;
  end
  else
  begin
    Jahr := APersonen.FieldByName(DSFeldTaufjahr).AsString;
    Monat := APersonen.FieldByName(DSFeldTaufmonat).AsString;
    Tag := APersonen.FieldByName(DSFeldTauftag).AsString;
  end;
  APersonen.Edit;
  APersonen.FieldByName(DSFeldIndexjahr).AsString := Jahr;
  APersonen.FieldByName(DSFeldIndexmonat).AsString := Monat;
  APersonen.FieldByName(DSFeldIndextag).AsString := Tag;
  APersonen.Post;
end;

function TDataModule2.PositioniereOrtsdatei(const AOrt: string): Boolean;
begin
  tblOrte.Open;
  tblOrte.IndexName := DSIndexOrt;
  tblOrte.First;
  Result := False;
  if Trim(AOrt) <> '' then Result := tblOrte.FindKey([AOrt]);
end;

procedure TDataModule2.BereiteDirekteOrtseingabeVor;
begin
  tblOrte.Open;
  tblEhen.Open;
end;

procedure TDataModule2.SpeichereDirektenOrt(AFeld: TOrtsEingabefeld;
  const AOrt: string);
begin
  if not tblOrte.FindKey([AOrt]) then
  begin
    tblOrte.Append;
    tblOrteOrt.AsString := AOrt;
    tblOrte.Post;
  end;
  case AFeld of
    oefGeburt, oefTaufe, oefTod, oefBestattung, oefAdresse:
      begin
        tblPersonen.Edit;
        case AFeld of
          oefGeburt: tblPersonenGebort.AsString := AOrt;
          oefTaufe: tblPersonenTaufort.AsString := AOrt;
          oefTod: tblPersonenStort.AsString := AOrt;
          oefBestattung: tblPersonenBegort.AsString := AOrt;
          oefAdresse: tblPersonenOrt.AsString := AOrt;
        end;
        tblPersonen.Post;
      end;
    oefHeirat, oefStandesamt, oefScheidung:
      begin
        tblEhen.Edit;
        case AFeld of
          oefHeirat: tblEhenHort.AsString := AOrt;
          oefStandesamt: tblEhenSaort.AsString := AOrt;
          oefScheidung: tblEhenSchort.AsString := AOrt;
        end;
        tblEhen.Post;
      end;
  end;
end;

procedure TDataModule2.SpeichereEheort(AFeld: TField; const AOrt: string;
  AUnveraendert: Boolean);
begin
  if (AFeld = nil) or (AFeld.DataSet = nil) then Exit;
  if not (SameText(AFeld.FieldName, DSFeldHeiratsort) or
    SameText(AFeld.FieldName, DSFeldStandesamtort) or
    SameText(AFeld.FieldName, DSFeldScheidungsort)) then Exit;
  if (AFeld.AsString = AOrt) and AUnveraendert then Exit;
  AFeld.DataSet.Edit;
  AFeld.AsString := AOrt;
  SpeichereEheFallsNoetig(AFeld.DataSet);
  RegistriereOrt(AOrt);
end;

function TDataModule2.OrtsvorschlaegeFertig: Boolean;
begin
  Result := FOrtFertig and (FOrtFehler = '');
end;

function TDataModule2.ListenberichtDatenZurBindung: TDataSet;
begin
  tblAusgabeZeilen.Close;
  Result := tblAusgabeZeilen;
end;

procedure TDataModule2.OeffneListenberichtDaten;
begin
  tblAusgabeZeilen.Open;
end;

function TDataModule2.PersonenDataSet: TDataSet;
begin
  Result := tblPersonen;
end;

function TDataModule2.Personen2DataSet: TDataSet;
begin
  Result := tblPersonen2;
end;

function TDataModule2.Personen3DataSet: TDataSet;
begin
  Result := tblPersonen3;
end;

function TDataModule2.Personen4DataSet: TDataSet;
begin
  Result := tblPersonen4;
end;

function TDataModule2.Personen5DataSet: TDataSet;
begin
  Result := tblPersonen5;
end;

function TDataModule2.Personen6DataSet: TDataSet;
begin
  Result := tblPersonen6;
end;

function TDataModule2.Personen7DataSet: TDataSet;
begin
  Result := tblPersonen7;
end;

function TDataModule2.EhenDataSet: TDataSet;
begin
  Result := tblEhen;
end;

function TDataModule2.Ehen2DataSet: TDataSet;
begin
  Result := tblEhen2;
end;

function TDataModule2.Ehen3DataSet: TDataSet;
begin
  Result := tblEhen3;
end;

function TDataModule2.Ehen4DataSet: TDataSet;
begin
  Result := tblEhen4;
end;

function TDataModule2.AusgabeZeilenDataSet: TDataSet;
begin
  Result := tblAusgabeZeilen;
end;

function TDataModule2.WeiterePersonenDataSet: TDataSet;
begin
  Result := tblWeiterePersonen;
end;

function TDataModule2.GedcomQuellenTitelDataSet: TDataSet;
begin
  Result := tblGedcomQuellenTitel;
end;

function TDataModule2.GedcomQuellenDataSet: TDataSet;
begin
  Result := tblGedcomQuellen;
end;

function TDataModule2.AdoptionenDataSet: TDataSet;
begin
  Result := tblAdoptionen;
end;

function TDataModule2.OFBArbeitDataSet: TDataSet;
begin
  Result := tblOFBArbeit;
end;

function TDataModule2.ImportQuelleDataSet: TDataSet;
begin
  Result := tblImportQuelle;
end;

function TDataModule2.PaareDataSet: TDataSet;
begin
  Result := tblPaare;
end;

function TDataModule2.OrteDataSet: TDataSet;
begin
  Result := tblOrte;
end;

function TDataModule2.FokoHofdatenDataSet: TDataSet;
begin
  Result := tblFokoHofdaten;
end;

function TDataModule2.FokoMitgliederDataSet: TDataSet;
begin
  Result := tblFokoMitglieder;
end;

function TDataModule2.VorfahrenDataSet: TDataSet;
begin
  Result := tblVorfahren;
end;

function TDataModule2.FokoAbkuerzungenDataSet: TDataSet;
begin
  Result := tblFokoAbkuerzungen;
end;

function TDataModule2.AdoptivelternDataSet: TDataSet;
begin
  Result := cdsAdoptiveltern;
end;

function TDataModule2.NachnamenDataSet: TDataSet;
begin
  Result := tblNachnamen;
end;

function TDataModule2.NummernReserveDataSet: TDataSet;
begin
  Result := tblNummernReserve;
end;

function TDataModule2.BerufeDataSet: TDataSet;
begin
  Result := tblBerufe;
end;

function TDataModule2.GedcomHeaderDataSet: TDataSet;
begin
  Result := tblGedcomHeader;
end;

function TDataModule2.GedcomReposDataSet: TDataSet;
begin
  Result := tblGedcomRepos;
end;

function TDataModule2.OrtAbkuerzungenDataSet: TDataSet;
begin
  Result := tblOrtAbkuerzungen;
end;

function TDataModule2.HofnamenDataSet: TDataSet;
begin
  Result := tblHofnamen;
end;

function TDataModule2.NummernZusaetzeDataSet: TDataSet;
begin
  Result := tblNummernZusaetze;
end;

function TDataModule2.AlphabetListeDataSet: TDataSet;
begin
  Result := tblAlphabetListe;
end;

class function TDataModule2.SortierungIndex(ASortierung: TSortierung): string;
begin
  case ASortierung of
    soStandard: Result := '';
    soNummer: Result := 'num';
    soNameGeburt: Result := 'namgeb';
    soVater: Result := 'vat';
    soMutter: Result := 'mut';
    soOrt: Result := 'ort_';
    soTitel: Result := 'tit';
    soQuelle: Result := 'qu';
    soOFBHeirat: Result := 'heir';
    soOFBPro: Result := 'Pro';
    soOFBName: Result := 'na';
    soEheName: Result := 'nm';
    soAdoptionVater: Result := 'adopv';
    soAdoptionMutter: Result := 'adopm';
    soDatensatz: Result := 'dsn';
    soLaufnummer: Result := 'laufNummer';
    soLFN: Result := 'lfn';
    soNamOrt: Result := 'NamOrt';
    soRegister: Result := 'namort';
    soBeruf: Result := 'ber';
    soFokoName: Result := 'nam';
    soFokoOrt: Result := 'ort';
    soAusgabeAlphabetisch: Result := 'Valf';
    soAlphabetListeName: Result := 'namvg';
    soAlphabetListeNameGross: Result := 'Namvg';
    soAlphabetListeDatensatz: Result := 'ds';
    soEhepartner: Result := 'ep';
    soEheMh: Result := 'mh';
    soVato: Result := 'vato';
    soMuto: Result := 'muto';
    soNachname: Result := 'nam_';
    soPaarVater: Result := 'v';
    soPaarMutter: Result := 'm';
    soGeba: Result := 'geba';
  else
    Result := '';
  end;
end;

class function TDataModule2.SortierungAusIndex(
  const AIndex: string): TSortierung;
var
  S: TSortierung;
begin
  for S := Low(TSortierung) to High(TSortierung) do
    if SameText(SortierungIndex(S), AIndex) then
    begin
      Result := S;
      Exit;
    end;
  Result := soStandard;
end;

procedure TDataModule2.Sortiere(ADataSet: TDataSet;
  ASortierung: TSortierung);
begin
  if ADataSet is TTable then
    TTable(ADataSet).IndexName := SortierungIndex(ASortierung)
  else if ADataSet is TClientDataSet then
    TClientDataSet(ADataSet).IndexName := SortierungIndex(ASortierung)
  else
    raise Exception.Create('Sortiere: nur BDE- oder ClientDataSets unterstuetzt');
end;

function TDataModule2.AktuelleSortierung(ADataSet: TDataSet): TSortierung;
begin
  if ADataSet is TTable then
    Result := SortierungAusIndex(TTable(ADataSet).IndexName)
  else if ADataSet is TClientDataSet then
    Result := SortierungAusIndex(TClientDataSet(ADataSet).IndexName)
  else
    raise Exception.Create('AktuelleSortierung: nur BDE- oder ClientDataSets unterstuetzt');
end;

function TDataModule2.IstSortiert(ADataSet: TDataSet;
  ASortierung: TSortierung): Boolean;
begin
  Result := AktuelleSortierung(ADataSet) = ASortierung;
end;

function TDataModule2.Suche(ADataSet: TDataSet;
  const ASchluessel: array of const): Boolean;
begin
  if ADataSet is TTable then
    Result := TTable(ADataSet).FindKey(ASchluessel)
  else if ADataSet is TClientDataSet then
    Result := TClientDataSet(ADataSet).FindKey(ASchluessel)
  else
    raise Exception.Create('Suche: nur BDE- oder ClientDataSets unterstuetzt');
end;

function TDataModule2.SucheMitSortierung(ADataSet: TDataSet;
  ASortierung: TSortierung; const ASchluessel: array of const): Boolean;
begin
  Sortiere(ADataSet, ASortierung);
  Result := Suche(ADataSet, ASchluessel);
end;

procedure TDataModule2.LeereTabelle(ADataSet: TDataSet);
begin
  if ADataSet is TTable then
    TTable(ADataSet).EmptyTable
  else if ADataSet is TClientDataSet then
    TClientDataSet(ADataSet).EmptyDataSet
  else
    raise Exception.Create('LeereTabelle: nur BDE- oder ClientDataSets unterstuetzt');
end;

procedure TDataModule2.SetzeTabellenName(ADataSet: TDataSet;
  const AName: string);
begin
  if ADataSet is TTable then
    TTable(ADataSet).TableName := AName
  else
    raise Exception.Create('SetzeTabellenName: nur BDE-Tabellen unterstuetzt');
end;

procedure TDataModule2.AktualisiereIndexDefs(ADataSet: TDataSet);
begin
  if ADataSet is TTable then
    TTable(ADataSet).IndexDefs.Update
  else if ADataSet is TClientDataSet then
    TClientDataSet(ADataSet).IndexDefs.Update
  else
    raise Exception.Create('AktualisiereIndexDefs: nur BDE- oder ClientDataSets unterstuetzt');
end;

function TDataModule2.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := tblWeiterePersonen.RecordCount;
end;

function TDataModule2.GlobaleSuchergebnisseDaten: TDataSet;
begin
  Result := tblWeiterePersonen;
end;

procedure TDataModule2.OeffneGlobaleSuchergebnisse;
begin
  tblWeiterePersonen.Open;
end;

class function TDataModule2.FilterFeldInfo(AFeld: TFilterFeld): TFilterFeldInfo;
begin
  Result.Textzone := (Ord(AFeld) >= Ord(ffVerbind)) and
    (Ord(AFeld) <= Ord(ffSchort));
  case AFeld of
    ffName: begin Result.Anzeige := 'Name'; Result.Feld := 'a.name'; end;
    ffNameX: begin Result.Anzeige := 'and.Namensschreibw.'; Result.Feld := 'a.namex'; end;
    ffVornamen: begin Result.Anzeige := 'Vornamen'; Result.Feld := 'a.vornamen'; end;
    ffRufname: begin Result.Anzeige := 'Rufname'; Result.Feld := 'a.rufname'; end;
    ffGeschlecht: begin Result.Anzeige := 'Geschlecht'; Result.Feld := 'a.geschlecht'; end;
    ffLebt: begin Result.Anzeige := 'lebt'; Result.Feld := 'a.lebt'; end;
    ffReligion: begin Result.Anzeige := 'Bekenntnis'; Result.Feld := 'a.religion'; end;
    ffBeruf: begin Result.Anzeige := 'Beruf'; Result.Feld := 'a.beruf'; end;
    ffHausname: begin Result.Anzeige := 'Hofname'; Result.Feld := 'a.hausname'; end;
    ffIDNR: begin Result.Anzeige := 'ID-Nr.'; Result.Feld := 'a.IDNR'; end;
    ffGebtag: begin Result.Anzeige := 'Geburt: Tag'; Result.Feld := 'a.gebtag'; end;
    ffGebmonat: begin Result.Anzeige := 'Geburt: Monat'; Result.Feld := 'a.gebmonat'; end;
    ffGebjahr: begin Result.Anzeige := 'Geburt: Jahr'; Result.Feld := 'a.gebjahr'; end;
    ffGebort: begin Result.Anzeige := 'Geburtsort'; Result.Feld := 'a.gebort'; end;
    ffTauftag: begin Result.Anzeige := 'Taufe: Tag'; Result.Feld := 'a.tauftag'; end;
    ffTaufmonat: begin Result.Anzeige := 'Taufe: Monat'; Result.Feld := 'a.taufmonat'; end;
    ffTaufjahr: begin Result.Anzeige := 'Taufe: Jahr'; Result.Feld := 'a.taufjahr'; end;
    ffTaufort: begin Result.Anzeige := 'Taufort'; Result.Feld := 'a.taufort'; end;
    ffTaufpat: begin Result.Anzeige := 'Taufpate'; Result.Feld := 'a.taufpat'; end;
    ffLebensort: begin Result.Anzeige := 'Lebensort'; Result.Feld := 'a.lebensort'; end;
    ffSttag: begin Result.Anzeige := 'Tod: Tag'; Result.Feld := 'a.sttag'; end;
    ffStmonat: begin Result.Anzeige := 'Tod: Monat'; Result.Feld := 'a.stmonat'; end;
    ffStjahr: begin Result.Anzeige := 'Tod: Jahr'; Result.Feld := 'a.stjahr'; end;
    ffStort: begin Result.Anzeige := 'Sterbeort'; Result.Feld := 'a.stort'; end;
    ffTodesurs: begin Result.Anzeige := 'Todesursache'; Result.Feld := 'a.todesurs'; end;
    ffBegtag: begin Result.Anzeige := 'Bestattung: Tag'; Result.Feld := 'a.begtag'; end;
    ffBegmonat: begin Result.Anzeige := 'Bestattung: Monat'; Result.Feld := 'a.begmonat'; end;
    ffBegjahr: begin Result.Anzeige := 'Bestattung: Jahr'; Result.Feld := 'a.begjahr'; end;
    ffBegort: begin Result.Anzeige := 'Bestattungsort'; Result.Feld := 'a.begort'; end;
    ffKommentar: begin Result.Anzeige := 'Text'; Result.Feld := 'a.kommentar'; end;
    ffVerbind: begin Result.Anzeige := 'Verbindung'; Result.Feld := 'b.verbind'; end;
    ffHtag: begin Result.Anzeige := 'K.Heirat: Tag'; Result.Feld := 'b.htag'; end;
    ffHmonat: begin Result.Anzeige := 'K.Heirat: Monat'; Result.Feld := 'b.hmonat'; end;
    ffHjahr: begin Result.Anzeige := 'K.Heirat: Jahr'; Result.Feld := 'b.hjahr'; end;
    ffHort: begin Result.Anzeige := 'K.Heiratsort'; Result.Feld := 'b.hort'; end;
    ffTrauz: begin Result.Anzeige := 'K.Trauzeuge'; Result.Feld := 'b.trauz'; end;
    ffSatag: begin Result.Anzeige := 'S.Heirat: Tag'; Result.Feld := 'b.satag'; end;
    ffSamonat: begin Result.Anzeige := 'S.Heirat: Monat'; Result.Feld := 'b.samonat'; end;
    ffSajahr: begin Result.Anzeige := 'S.Heirat: Jahr'; Result.Feld := 'b.sajahr'; end;
    ffSaort: begin Result.Anzeige := 'S.Heiratsort'; Result.Feld := 'b.saort'; end;
    ffSatrauz: begin Result.Anzeige := 'S.Trauzeuge'; Result.Feld := 'b.satrauz'; end;
    ffSchtag: begin Result.Anzeige := 'Scheidung: Tag'; Result.Feld := 'b.schtag'; end;
    ffSchmonat: begin Result.Anzeige := 'Scheidung: Monat'; Result.Feld := 'b.schmonat'; end;
    ffSchjahr: begin Result.Anzeige := 'Scheidung: Jahr'; Result.Feld := 'b.schjahr'; end;
    ffSchort: begin Result.Anzeige := 'Scheidungsort'; Result.Feld := 'b.schort'; end;
    ffNummer: begin Result.Anzeige := 'Datensatz-Nr.'; Result.Feld := 'a.nummer'; end;
    ffPartnerName: begin Result.Anzeige := 'Partner-Name'; Result.Feld := ''; end;
  else
    begin
      Result.Anzeige := '';
      Result.Feld := '';
      Result.Textzone := False;
    end;
  end;
end;

class function TDataModule2.FilterKnotenSQL(AKnoten: TFilterKnoten): string;
var
  Info: TFilterFeldInfo;
  Teil: string;
begin
  Result := '';
  if AKnoten = nil then
    Exit;
  case AKnoten.Art of
    fkaUnd:
      Result := '(' + FilterKnotenSQL(AKnoten.Links) + ' and ' +
        FilterKnotenSQL(AKnoten.Rechts) + ')';
    fkaOder:
      Result := '(' + FilterKnotenSQL(AKnoten.Links) + ' or ' +
        FilterKnotenSQL(AKnoten.Rechts) + ')';
    fkaBlatt:
      begin
        Info := FilterFeldInfo(AKnoten.Feld);
        case AKnoten.Operator of
          foEnthaelt:
            Teil := Info.Feld + ' like "%' + AKnoten.Wert + '%"';
          foBeginntMit:
            Teil := Info.Feld + ' like "' + AKnoten.Wert + '%"';
          foGleich:
            Teil := Info.Feld + '="' + AKnoten.Wert + '"';
          foUngleich:
            Teil := Info.Feld + '<>"' + AKnoten.Wert + '"';
          foGroesser:
            Teil := Info.Feld + '>"' + AKnoten.Wert + '"';
          foKleiner:
            Teil := Info.Feld + '<"' + AKnoten.Wert + '"';
          foGroesserGleich:
            Teil := Info.Feld + '>="' + AKnoten.Wert + '"';
          foKleinerGleich:
            Teil := Info.Feld + '<="' + AKnoten.Wert + '"';
        else
          Teil := Info.Feld;
        end;
        if AKnoten.Negiert then
          Result := 'not (' + Teil + ')'
        else
          Result := Teil;
      end;
  end;
end;

class function TDataModule2.FilterBaumTextzone(AKnoten: TFilterKnoten): Boolean;
begin
  Result := False;
  if AKnoten = nil then
    Exit;
  case AKnoten.Art of
    fkaUnd, fkaOder:
      Result := FilterBaumTextzone(AKnoten.Links) or
        FilterBaumTextzone(AKnoten.Rechts);
    fkaBlatt:
      Result := FilterFeldInfo(AKnoten.Feld).Textzone;
  end;
end;

class function TDataModule2.GlobaleSucheSQL(AFilter: TFilterKnoten): string;
var
  crit: string;
begin
  crit := FilterKnotenSQL(AFilter);
  Result := 'select a.nummer as nummer, a.geschlecht as geschlecht, ' +
    'b.epnum as PNr, a.name, a.vornamen, a.gebjahr, a.taufjahr, ' +
    'b.hjahr, b.sajahr' + #13#10;
  if FilterBaumTextzone(AFilter) then
  begin
    Result := Result + 'from awd a, mrg b' + #13#10;
    Result := Result + 'where b.nummer=a.nummer and ' + crit + #13#10;
  end
  else
  begin
    Result := Result + 'from awd a left outer join mrg b' + #13#10;
    Result := Result + 'on a.nummer=b.nummer' + #13#10;
    if crit <> '' then
      Result := Result + 'where ' + crit + #13#10;
  end;
  Result := Result + 'order by a.name, a.vornamen, a.gebjahr, ' +
    'a.taufjahr, b.hjahr, b.sajahr';
end;

function TDataModule2.OeffneGlobaleSuche(AFilter: TFilterKnoten): TDataSet;
begin
  qryWert1.Close;
  qryWert1.SessionName := tblPersonen.SessionName;
  qryWert1.DatabaseName := tblPersonen.DatabaseName;
  qryWert1.SQL.Text := GlobaleSucheSQL(AFilter);
  qryWert1.Open;
  Result := qryWert1;
end;

procedure TDataModule2.SchliesseGlobaleSuche;
begin
  qryWert1.Close;
end;

function TDataModule2.ErzeugeQuellenliste: Boolean;
begin
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  tblGedcomQuellenTitel.First;
  Result := tblGedcomQuellenTitel.RecordCount <> 0;
  if not Result then
    Exit;

  tblAusgabeZeilen.Open;
  tblAusgabeZeilen.Close;
  tblAusgabeZeilen.EmptyTable;
  tblAusgabeZeilen.Open;
  tblAusgabeZeilen.Append;
  tblAusgabeZeilenZeile.AsString := ' ';
  tblAusgabeZeilen.Post;
  repeat
    tblAusgabeZeilen.Append;
    tblAusgabeZeilenZeile.AsString := tblGedcomQuellenTitelTitel.AsString;
    tblAusgabeZeilen.Post;
    tblGedcomQuellenTitel.Next;
  until tblGedcomQuellenTitel.Eof;
end;

function TDataModule2.OrtslistenPersonenAnzahl: Integer;
begin
  Result := tblPersonen.RecordCount;
end;

function TDataModule2.FamilienblattPersonenAnzahl: Integer;
begin
  Result := tblPersonen.RecordCount;
end;

function TDataModule2.SpitzbasisPersonenAnzahl: Integer;
begin
  Result := tblPersonen.RecordCount;
end;

function TDataModule2.SpitzbasisProbandHatEltern: Boolean;
begin
  tblNachnamen.Open;
  Result := (tblPersonenVater.AsInteger <> 0) or (tblPersonenMutter.AsInteger <> 0);
end;

function TDataModule2.GeschachtelteNachfahrenPersonenAnzahl: Integer;
begin
  Result := tblPersonen.RecordCount;
end;

function TDataModule2.GeschachtelteNachfahrenStartNummer: Integer;
begin
  Result := tblPersonenNummer.AsInteger;
end;

function TDataModule2.GeschachtelteNachfahrenStartGeschlecht: string;
begin
  Result := UpperCase(tblPersonenGeschlecht.AsString);
end;

procedure TDataModule2.BereiteGeschachtelteNachfahrenJahresfilterVor(
  AJahr: Integer);
begin
  tblPersonen6.Filter := jahrFilterText(AJahr);
  tblPersonen6.Filtered := True;
  tblPersonen7.Filter := jahrFilterText(AJahr);
  tblPersonen7.Filtered := True;
end;

procedure TDataModule2.BereiteSpitzbasisScanVor(AProbandenAhnen: Boolean;
  AJahresfilter: Integer; out AGesamt: Integer);
begin
  FSpitzbasisScanAktiv := True;
  BeginneProgrammarbeit;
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
    MerkeSpitzbasisTabellenzustand(tblPersonen5, FSpitzbasisTable8Zustand);
    MerkeSpitzbasisTabellenzustand(tblPersonen6, FSpitzbasisTable9Zustand);
    MerkeSpitzbasisTabellenzustand(tblEhen4, FSpitzbasisTable18Zustand);
    MerkeSpitzbasisTabellenzustand(tblVorfahren, FSpitzbasisTable24Zustand);
    FSpitzbasisZustandGesichert := True;

    tblAlphabetListe.Close;
    tblAlphabetListe.EmptyTable;
    tblAlphabetListe.Open;

    if AProbandenAhnen then
    begin
      tblPersonen6.Open;
      tblPersonen6.IndexName := '';
      tblVorfahren.Open;
      tblVorfahren.IndexName := '';
      tblVorfahren.First;
      AGesamt := tblVorfahren.RecordCount;
    end
    else
    begin
      tblPersonen6.Open;
      tblPersonen6.IndexName := '';
      tblPersonen6.First;
      AGesamt := tblPersonen6.RecordCount;
    end;

    tblEhen4.Open;
    tblPersonen5.Open;
    tblPersonen5.IndexName := '';
    tblEhen4.IndexName := DSIndexNummer;
    if AJahresfilter > 1 then
    begin
      tblPersonen5.Filter := jahrFilterText(AJahresfilter);
      tblPersonen5.Filtered := True;
      tblPersonen6.Filter := jahrFilterText(AJahresfilter);
      tblPersonen6.Filtered := True;
    end;
    if not AProbandenAhnen then
    begin
      AGesamt := tblPersonen6.RecordCount;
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

function TDataModule2.LeseSpitzbasisWert(AWert: TSpitzbasisWert): string;
begin
  case AWert of
    sbGebjahr: Result := tblPersonen6Gebjahr.AsString;
    sbGebort: Result := tblPersonen6Gebort.AsString;
    sbGebtag: Result := tblPersonen6Gebtag.AsString;
    sbGebmonat: Result := tblPersonen6Gebmonat.AsString;
    sbTaufjahr: Result := tblPersonen6Taufjahr.AsString;
    sbTaufort: Result := tblPersonen6Taufort.AsString;
    sbTauftag: Result := tblPersonen6Tauftag.AsString;
    sbTaufmonat: Result := tblPersonen6Taufmonat.AsString;
    sbStjahr: Result := tblPersonen6Stjahr.AsString;
    sbStort: Result := tblPersonen6Stort.AsString;
    sbSttag: Result := tblPersonen6Sttag.AsString;
    sbStmonat: Result := tblPersonen6Stmonat.AsString;
    sbBegjahr: Result := tblPersonen6Begjahr.AsString;
    sbBegort: Result := tblPersonen6Begort.AsString;
    sbBegtag: Result := tblPersonen6Begtag.AsString;
    sbBegmonat: Result := tblPersonen6Begmonat.AsString;
    sbName: Result := tblPersonen6Name.AsString;
    sbVornamen: Result := tblPersonen6Vornamen.AsString;
  else
    Result := '';
  end;
end;

function TDataModule2.LeseSpitzbasisNummer: Integer;
begin
  Result := tblPersonen6Nummer.AsInteger;
end;

function TDataModule2.LeseSpitzbasisVater: Integer;
begin
  Result := tblPersonen6Vater.AsInteger;
end;

function TDataModule2.LeseSpitzbasisMutter: Integer;
begin
  Result := tblPersonen6Mutter.AsInteger;
end;

function TDataModule2.LeseSpitzbasisKek: Double;
begin
  Result := tblVorfahrenKek.AsFloat;
end;

procedure TDataModule2.SchreibeSpitzbasisNummer(const AText: string);
begin
  tblAlphabetListeKn.AsString := AText;
end;

function TDataModule2.LeseSpitzbasisText: string;
begin
  Result := tblAlphabetListeNamvorn.AsString;
end;

procedure TDataModule2.SchreibeSpitzbasisText(const AText: string);
begin
  tblAlphabetListeNamvorn.AsString := AText;
end;

procedure TDataModule2.ScanneSpitzbasis(AArt: TSpitzbasisArt;
  AGesamt: Integer; const AFortschritt: ISpitzbasisFortschritt;
  const AFormatierung: TSpitzbasisFormatierung;
  const ARegeln: TSpitzbasisAuswahlRegeln);
var
  datensatz: TDataSet;
  counter: Integer;
  trenner: string;
  spitzenAhnen, probandenAhnen: Boolean;
  Zugriff: TSpitzbasisLebensdatenZugriff;
  KopfZugriff: TSpitzbasisKopfZugriff;
  AuswahlZugriff: TSpitzbasisAuswahlZugriff;

begin
  if not Assigned(AFormatierung.Lebensdaten) or
    not Assigned(AFormatierung.Kopf) or not Assigned(AFormatierung.Hinweis) then
    raise Exception.Create(DMSpitzbasisFormatierungFehlt);
  if not Assigned(ARegeln.SpitzenAhn) or not Assigned(ARegeln.BasisAlter) then
    raise Exception.Create(DMSpitzbasisAuswahlregelnFehlen);
  Zugriff.LeseWert := LeseSpitzbasisWert;
  Zugriff.LeseText := LeseSpitzbasisText;
  Zugriff.SchreibeText := SchreibeSpitzbasisText;
  KopfZugriff.LeseWert := LeseSpitzbasisWert;
  KopfZugriff.LeseNummer := LeseSpitzbasisNummer;
  KopfZugriff.LeseKek := LeseSpitzbasisKek;
  KopfZugriff.SchreibeNummer := SchreibeSpitzbasisNummer;
  KopfZugriff.SchreibeText := SchreibeSpitzbasisText;
  AuswahlZugriff.LeseWert := LeseSpitzbasisWert;
  AuswahlZugriff.LeseVater := LeseSpitzbasisVater;
  AuswahlZugriff.LeseMutter := LeseSpitzbasisMutter;
  spitzenAhnen := AArt <> sbaBasisAhnen;
  probandenAhnen := AArt = sbaProbandenSpitzenAhnen;
  if probandenAhnen then
    datensatz := tblVorfahren
  else
    datensatz := tblPersonen6;

  datensatz.First;
  counter := 0;
  while not datensatz.Eof do
  begin
    if Assigned(AFortschritt) then
      AFortschritt.Fortschritt(counter, AGesamt);

    if probandenAhnen then
      tblPersonen6.FindKey([tblVorfahrenNummer.AsInteger]);

    if spitzenAhnen then
    begin
      if ARegeln.SpitzenAhn(AuswahlZugriff) then
      begin
        trenner := '';
        if tblEhen4.FindKey([tblPersonen6Nummer.AsInteger]) then
          trenner := AFormatierung.Hinweis(sbhVerbindung,
            tblEhen4Verbind.AsString);

        tblAlphabetListe.Append;
        AFormatierung.Kopf(KopfZugriff, probandenAhnen, trenner);
        tblAlphabetListeKmt.AsString := tblPersonen6Lebensort.AsString;
        AFormatierung.Lebensdaten(Zugriff);
        tblAlphabetListe.Post;
      end;
    end
    else if ARegeln.BasisAlter(AuswahlZugriff) then
    begin
      if not tblEhen4.FindKey([tblPersonen6Nummer.AsInteger]) then
      begin
        trenner := '';
        tblPersonen5.IndexName := '';
        if UpperCase(tblPersonen6Geschlecht.AsString) = 'M' then
          tblPersonen5.IndexName := DSIndexVater
        else if UpperCase(tblPersonen6Geschlecht.AsString) = 'W' then
          tblPersonen5.IndexName := DSIndexMutter;
        if (tblPersonen5.IndexName <> '') and
          tblPersonen5.FindKey([tblPersonen6Nummer.AsInteger]) then
          trenner := AFormatierung.Hinweis(sbhNachfahren, '');
        tblAlphabetListe.Append;
        AFormatierung.Kopf(KopfZugriff, False, trenner);
        tblAlphabetListeKmt.AsString := tblPersonen6Lebensort.AsString;
        AFormatierung.Lebensdaten(Zugriff);
        tblAlphabetListe.Post;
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
      StelleSpitzbasisTabellenzustandWiederHer(tblPersonen5, FSpitzbasisTable8Zustand);
    finally
      try
        StelleSpitzbasisTabellenzustandWiederHer(tblPersonen6, FSpitzbasisTable9Zustand);
      finally
        try
          StelleSpitzbasisTabellenzustandWiederHer(tblEhen4, FSpitzbasisTable18Zustand);
        finally
          StelleSpitzbasisTabellenzustandWiederHer(tblVorfahren, FSpitzbasisTable24Zustand);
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
    if tblAlphabetListe.Active and (tblAlphabetListe.State in [dsEdit, dsInsert]) then
      tblAlphabetListe.Cancel;
    if tblAlphabetListe.Active then
      tblAlphabetListe.Close;
    if not AScanErfolgreich then
    begin
      tblAlphabetListe.Open;
      tblAlphabetListe.EmptyTable;
      tblAlphabetListe.Close;
    end;
  finally
    if FSpitzbasisZustandGesichert then
      StelleSpitzbasisScanIndizesZurueck;
    FSpitzbasisScanAktiv := False;
    BeendeProgrammarbeit;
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
  tblAlphabetListe.Open;
  if AArt = sbaProbandenSpitzenAhnen then
    tblAlphabetListe.IndexName := DSIndexAlphabetListeDatensatz
  else
    tblAlphabetListe.IndexName := DSIndexAlphabetListeNameGross;
end;

procedure TDataModule2.OeffneAltImportQuellen;
begin
  tblGedcomQuellen.Open;
  tblGedcomQuellen.IndexName := DSIndexQuelle;
  tblGedcomQuellen.First;
end;

procedure TDataModule2.ErmittleAltImportOffset(var AOffset: Integer);
begin
  if tblPersonen.RecordCount > 0 then
  begin
    tblPersonen.IndexName := '';
    tblPersonen.Last;
    AOffset := tblPersonenNummer.AsInteger;
  end;
end;

procedure TDataModule2.PositioniereNachAltImport(var AHoechsteNummer: Integer);
begin
  tblPersonen.Last;
  AHoechsteNummer := tblPersonenNummer.AsInteger;
  tblPersonen.First;
end;

class function TDataModule2.DataSetFindKey(ADataSet: TDataSet;
  const AValues: array of const): Boolean;
begin
  if ADataSet is TTable then
    Result := TTable(ADataSet).FindKey(AValues)
  else
    raise Exception.Create('DataSetFindKey: nur BDE-Tabellen unterstuetzt');
end;

class procedure TDataModule2.ErstelleAhnenDOSHilfstabelleTabelle(ATabelle: TDataSet;
  const APfad: string);
var
  Tabelle: TTable;
begin
  Tabelle := ATabelle as TTable;
  Tabelle.TableType := ttParadox;
  { B3.4/M13: das Original legte 'ahntab' ohne DatabaseName an und
    erreichte den Datenordner nur ueber den Start-CWD-Wechsel. Nach dem
    Entfernen dieses Wechsels landete die Hilfstabelle im fremden CWD.
    Die explizite Basis auf APfad stellt das urspruengliche wirksame
    Ziel wieder her; die benutzergewaehlte DB-Quelle bleibt Table23. }
  Tabelle.DatabaseName := APfad;
  Tabelle.TableName := IEAhnenDOSHilfstabelle;
  Tabelle.FieldDefs.Clear;
  Tabelle.FieldDefs.Add('n', ftAutoInc, 0, True);
  Tabelle.FieldDefs.Add('num', ftInteger, 0, True);
  Tabelle.FieldDefs.Add('name', ftString, 30, False);
  Tabelle.FieldDefs.Add('vornamen', ftString, 30, False);
  Tabelle.FieldDefs.Add('code', ftString, 30, False);
  Tabelle.FieldDefs.Add('geschlecht', ftString, 1, False);
  Tabelle.FieldDefs.Add('religion', ftString, 2, False);
  Tabelle.FieldDefs.Add('beruf', ftString, 30, False);
  Tabelle.FieldDefs.Add('Lebensorte', ftString, 80, False);
  Tabelle.FieldDefs.Add('gebtag', ftString, 2, False);
  Tabelle.FieldDefs.Add('gebmonat', ftString, 2, False);
  Tabelle.FieldDefs.Add('gebjahr', ftString, 4, False);
  Tabelle.FieldDefs.Add('gebort', ftString, 40, False);
  Tabelle.FieldDefs.Add('tauftag', ftString, 10, False);
  Tabelle.FieldDefs.Add('taufort', ftString, 40, False);
  Tabelle.FieldDefs.Add('taufpat', ftString, 55, False);
  Tabelle.FieldDefs.Add('htag1', ftString, 2, False);
  Tabelle.FieldDefs.Add('hmonat1', ftString, 2, False);
  Tabelle.FieldDefs.Add('hjahr1', ftString, 4, False);
  Tabelle.FieldDefs.Add('hort1', ftString, 40, False);
  Tabelle.FieldDefs.Add('trauz1', ftString, 55, False);
  Tabelle.FieldDefs.Add('htag2', ftString, 2, False);
  Tabelle.FieldDefs.Add('hmonat2', ftString, 2, False);
  Tabelle.FieldDefs.Add('hjahr2', ftString, 4, False);
  Tabelle.FieldDefs.Add('hort2', ftString, 40, False);
  Tabelle.FieldDefs.Add('trauz2', ftString, 55, False);
  Tabelle.FieldDefs.Add('htag3', ftString, 2, False);
  Tabelle.FieldDefs.Add('hmonat3', ftString, 2, False);
  Tabelle.FieldDefs.Add('hjahr3', ftString, 4, False);
  Tabelle.FieldDefs.Add('hort3', ftString, 40, False);
  Tabelle.FieldDefs.Add('trauz3', ftString, 55, False);
  Tabelle.FieldDefs.Add('sttag', ftString, 2, False);
  Tabelle.FieldDefs.Add('stmonat', ftString, 2, False);
  Tabelle.FieldDefs.Add('stjahr', ftString, 4, False);
  Tabelle.FieldDefs.Add('stort', ftString, 40, False);
  Tabelle.FieldDefs.Add('stalter', ftString, 3, False);
  Tabelle.FieldDefs.Add('todesurs', ftString, 15, False);
  Tabelle.FieldDefs.Add('begrtag', ftString, 10, False);
  Tabelle.FieldDefs.Add('begrort', ftString, 40, False);
  Tabelle.FieldDefs.Add('quelle', ftString, 60, False);
  Tabelle.FieldDefs.Add('sonstiges', ftString, 60, False);
  Tabelle.FieldDefs.Add('kommentar', ftMemo, 10, False);
  Tabelle.FieldDefs.Add('tx', ftString, 1, False);
  { 005AFF40..5AFF76: IndexDefs - Primverzeichnis auf 'n', Arbeits-
    verzeichnis 'ein' auf name;gebjahr;gebmonat;gebtag. }
  Tabelle.IndexDefs.Clear;
  Tabelle.IndexDefs.Add('', 'n', [ixPrimary]);
  Tabelle.IndexDefs.Add(IEAhnenDOSArbeitsindex, IEAhnenDOSIndexfelder,
    [ixCaseInsensitive]);
  Tabelle.CreateTable;
  Tabelle.IndexName := IEAhnenDOSArbeitsindex;
  Tabelle.Open;
end;

class function TDataModule2.OeffneOSBImportQuelleTabelle(ATabelle: TDataSet;
  const ADatei: string): Integer;
var
  Tabelle: TTable;
begin
  Tabelle := ATabelle as TTable;
  Tabelle.Close;
  Tabelle.DatabaseName := Copy(ADatei, 1, Length(ADatei) - Length(IEOSBDatei));
  Tabelle.TableName := IEOSBDatei;
  Tabelle.Open;
  Tabelle.Last;
  Result := Tabelle.FieldByName(IEAltImportNummer).AsInteger;
  Tabelle.First;
end;

class procedure TDataModule2.OeffneAhnenDOSImportQuelleTabelle(ATabelle: TDataSet;
  const ADatei: string);
var
  Tabelle: TTable;
begin
  Tabelle := ATabelle as TTable;
  Tabelle.Close;
  Tabelle.DatabaseName := Copy(ADatei, 1, Length(ADatei) - Length(IEAhnenDOSDatei));
  Tabelle.TableName := IEAhnenDOSDatei;
  Tabelle.Open;
  Tabelle.First;
end;

function TDataModule2.ErstelleAhnenDOSHilfstabelle(
  const APfad: string): TDataSet;
begin
  SchliesseAhnenDOSHilfstabelle;
  FAhnenDOSHilfstabelle := TTable.Create(nil);
  try
    FAhnenDOSHilfstabelle.SessionName := tblPersonen.SessionName;
    ErstelleAhnenDOSHilfstabelleTabelle(FAhnenDOSHilfstabelle, APfad);
  except
    FreeAndNil(FAhnenDOSHilfstabelle);
    raise;
  end;
  Result := FAhnenDOSHilfstabelle;
end;

function TDataModule2.OeffneOSBImportQuelle(const ADatei: string): Integer;
begin
  Result := OeffneOSBImportQuelleTabelle(tblImportQuelle, ADatei);
end;

procedure TDataModule2.OeffneAhnenDOSImportQuelle(const ADatei: string);
begin
  OeffneAhnenDOSImportQuelleTabelle(tblImportQuelle, ADatei);
end;

procedure TDataModule2.SchliesseAhnenDOSHilfstabelle;
begin
  if FAhnenDOSHilfstabelle <> nil then
  begin
    FAhnenDOSHilfstabelle.Close;
    FreeAndNil(FAhnenDOSHilfstabelle);
  end;
end;

procedure TDataModule2.BeginneRegisteraufbau;
begin
  tblNummernZusaetze.Open;
  tblNummernZusaetze.Close;
  tblNummernZusaetze.EmptyTable;
  tblNummernZusaetze.Open;
  tblNummernZusaetze.IndexName := DSIndexRegister;
  tblNummernZusaetze.Append;
end;

procedure TDataModule2.HaengeRegisterZusatzAn(const ATrenner,
  AZusatz: AnsiString);
begin
  tblNummernZusaetzeZus.AsString := tblNummernZusaetzeZus.AsString +
    ATrenner + AZusatz;
end;

procedure TDataModule2.FuegeRegistereintragHinzu(const AName,
  AZusatz: AnsiString);
begin
  tblNummernZusaetze.Post;
  tblNummernZusaetze.Append;
  tblNummernZusaetzeNo.AsString := AName;
  tblNummernZusaetzeZus.AsString := AZusatz;
end;

procedure TDataModule2.BeendeRegisteraufbau;
var
  S: AnsiString;
begin
  tblNummernZusaetze.Post;
  tblNummernZusaetze.First;
  S := tblNummernZusaetzeNo.AsString;
  if Trim(S) = '' then
    tblNummernZusaetze.Delete;
end;

procedure TDataModule2.LeseRegisterVorschauZeilen(AZeilen: TStrings);
begin
  tblNummernZusaetze.First;
  while not tblNummernZusaetze.Eof do
  begin
    AZeilen.Add(tblNummernZusaetzeNo.AsString + '  ' +
      tblNummernZusaetzeZus.AsString);
    tblNummernZusaetze.Next;
  end;
end;

procedure TDataModule2.SetzeAdressenExportJahresfilter(AJahr: Integer);
begin
  tblPersonen7.Filter := jahrFilterText(AJahr);
  tblPersonen7.Filtered := True;
end;

procedure TDataModule2.OeffneAdressenExportPersonen;
begin
  tblPersonen7.Open;
  tblPersonen7.IndexName := DSIndexNameGeburt;
end;


procedure TDataModule2.BeginneGedcomExport;
var
  Personen, Ehen, Ehen2, Personen4, Personen7, Paare, Orte,
    QuellenTitel, Quellen, Vorfahren, Adoptionen: TTable;

  function OeffneExportTabelle(AQuelle: TTable; AReadOnly: Boolean): TTable;
  begin
    Result := TTable.Create(nil);
    try
      Result.SessionName := AQuelle.SessionName;
      Result.DatabaseName := AQuelle.DatabaseName;
      Result.TableName := AQuelle.TableName;
      Result.AutoRefresh := False;
      Result.ReadOnly := AReadOnly;
      Result.Exclusive := False;
      Result.FilterOptions := AQuelle.FilterOptions;
      Result.Filtered := False;
      Result.IndexFieldNames := '';
      Result.IndexName := AQuelle.IndexName;
      Result.Open;
    except
      Result.Free;
      raise;
    end;
  end;

begin
  if FGedcomExportAktiv then
    Exit;
  Personen := nil;
  Ehen := nil;
  Ehen2 := nil;
  Personen4 := nil;
  Personen7 := nil;
  Paare := nil;
  Orte := nil;
  QuellenTitel := nil;
  Quellen := nil;
  Vorfahren := nil;
  Adoptionen := nil;
  try
    Personen := OeffneExportTabelle(tblPersonen, True);
    Ehen := OeffneExportTabelle(tblEhen, True);
    Ehen2 := OeffneExportTabelle(tblEhen2, True);
    Personen4 := OeffneExportTabelle(tblPersonen4, True);
    Personen7 := OeffneExportTabelle(tblPersonen7, True);
    Paare := OeffneExportTabelle(tblPaare, False);
    Orte := OeffneExportTabelle(tblOrte, True);
    QuellenTitel := OeffneExportTabelle(tblGedcomQuellenTitel, True);
    Quellen := OeffneExportTabelle(tblGedcomQuellen, True);
    Vorfahren := OeffneExportTabelle(tblVorfahren, True);
    Adoptionen := OeffneExportTabelle(tblAdoptionen, True);
    FGedcomExportPersonen := Personen;
    FGedcomExportEhen := Ehen;
    FGedcomExportEhen2 := Ehen2;
    FGedcomExportPersonen4 := Personen4;
    FGedcomExportPersonen7 := Personen7;
    FGedcomExportPaare := Paare;
    FGedcomExportOrte := Orte;
    FGedcomExportQuellenTitel := QuellenTitel;
    FGedcomExportQuellen := Quellen;
    FGedcomExportVorfahren := Vorfahren;
    FGedcomExportAdoptionen := Adoptionen;
    FGedcomExportAktiv := True;
  except
    Personen.Free;
    Ehen.Free;
    Ehen2.Free;
    Personen4.Free;
    Personen7.Free;
    Paare.Free;
    Orte.Free;
    QuellenTitel.Free;
    Quellen.Free;
    Vorfahren.Free;
    Adoptionen.Free;
    raise;
  end;
end;

procedure TDataModule2.BeendeGedcomExport;
begin
  FGedcomExportAktiv := False;
  FreeAndNil(FGedcomExportPersonen);
  FreeAndNil(FGedcomExportEhen);
  FreeAndNil(FGedcomExportEhen2);
  FreeAndNil(FGedcomExportPersonen4);
  FreeAndNil(FGedcomExportPersonen7);
  FreeAndNil(FGedcomExportPaare);
  FreeAndNil(FGedcomExportOrte);
  FreeAndNil(FGedcomExportQuellenTitel);
  FreeAndNil(FGedcomExportQuellen);
  FreeAndNil(FGedcomExportVorfahren);
  FreeAndNil(FGedcomExportAdoptionen);
end;

function TDataModule2.GedcomExportPersonenDataSet: TDataSet;
begin
  Result := FGedcomExportPersonen;
end;

function TDataModule2.GedcomExportPaareDataSet: TDataSet;
begin
  Result := FGedcomExportPaare;
end;

function TDataModule2.GedcomExportOrteDataSet: TDataSet;
begin
  Result := FGedcomExportOrte;
end;

function TDataModule2.GedcomExportQuellenTitelDataSet: TDataSet;
begin
  Result := FGedcomExportQuellenTitel;
end;

function TDataModule2.GedcomExportQuellenDataSet: TDataSet;
begin
  Result := FGedcomExportQuellen;
end;

function TDataModule2.GedcomExportVorfahrenDataSet: TDataSet;
begin
  Result := FGedcomExportVorfahren;
end;

procedure TDataModule2.BereiteGedcomElternBeziehungenVor(
  AFortschritt: TGedcomVorbereitungFortschritt);
var
  tblPersonen: TTable;
  tblPersonenNummer: TField;
  tblEhen2: TTable;
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPersonenNummer := tblPersonen.FieldByName('Nummer');
  if FGedcomExportAktiv and (FGedcomExportEhen2 <> nil) then
    tblEhen2 := FGedcomExportEhen2
  else
    tblEhen2 := Self.tblEhen2;
  tblPersonen.IndexName := '';
  tblPersonen.First;
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;
  tblEhen2.First;
  while not tblPersonen.Eof do
  begin
    if Assigned(AFortschritt) then AFortschritt(tblPersonenNummer.AsInteger);
    tblPersonen.Next;
  end;
end;

procedure TDataModule2.SetzeGedcomExportJahresfilter(AJahr: Integer);
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
  begin
    FGedcomExportPersonen.Filter := jahrFilterText(AJahr);
    FGedcomExportPersonen.Filtered := True;
    Exit;
  end;
  tblPersonen.Filter := jahrFilterText(AJahr);
  tblPersonen.Filtered := True;
  tblPersonen6.Filter := jahrFilterText(AJahr);
  tblPersonen6.Filtered := True;
end;

function TDataModule2.LeseGedcomExportPerson: TGedcomExportPerson;
var
  tblPersonen: TTable;
  tblPersonenAdr1: TField;
  tblPersonenAdr2: TField;
  tblPersonenAdrzus: TField;
  tblPersonenBeruf: TField;
  tblPersonenEma: TField;
  tblPersonenGeschlecht: TField;
  tblPersonenHausname: TField;
  tblPersonenIDNR: TField;
  tblPersonenLebensort: TField;
  tblPersonenLebt: TField;
  tblPersonenName: TField;
  tblPersonenNamex: TField;
  tblPersonenNummer: TField;
  tblPersonenOrt: TField;
  tblPersonenPLZ: TField;
  tblPersonenQuelle: TField;
  tblPersonenQuelleb: TField;
  tblPersonenQuelleg: TField;
  tblPersonenQuelles: TField;
  tblPersonenQuellet: TField;
  tblPersonenReligion: TField;
  tblPersonenRufname: TField;
  tblPersonenTaufpat: TField;
  tblPersonenTel: TField;
  tblPersonenTodesurs: TField;
  tblPersonenUr: TField;
  tblPersonenVornamen: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPersonenAdr1 := tblPersonen.FieldByName('Adr1');
  tblPersonenAdr2 := tblPersonen.FieldByName('Adr2');
  tblPersonenAdrzus := tblPersonen.FieldByName('Adrzus');
  tblPersonenBeruf := tblPersonen.FieldByName('Beruf');
  tblPersonenEma := tblPersonen.FieldByName('Ema');
  tblPersonenGeschlecht := tblPersonen.FieldByName('Geschlecht');
  tblPersonenHausname := tblPersonen.FieldByName('Hausname');
  tblPersonenIDNR := tblPersonen.FieldByName('IDNR');
  tblPersonenLebensort := tblPersonen.FieldByName('Lebensort');
  tblPersonenLebt := tblPersonen.FieldByName('Lebt');
  tblPersonenName := tblPersonen.FieldByName('Name');
  tblPersonenNamex := tblPersonen.FieldByName('Namex');
  tblPersonenNummer := tblPersonen.FieldByName('Nummer');
  tblPersonenOrt := tblPersonen.FieldByName('Ort');
  tblPersonenPLZ := tblPersonen.FieldByName('PLZ');
  tblPersonenQuelle := tblPersonen.FieldByName('Quelle');
  tblPersonenQuelleb := tblPersonen.FieldByName('Quelleb');
  tblPersonenQuelleg := tblPersonen.FieldByName('Quelleg');
  tblPersonenQuelles := tblPersonen.FieldByName('Quelles');
  tblPersonenQuellet := tblPersonen.FieldByName('Quellet');
  tblPersonenReligion := tblPersonen.FieldByName('Religion');
  tblPersonenRufname := tblPersonen.FieldByName('Rufname');
  tblPersonenTaufpat := tblPersonen.FieldByName('Taufpat');
  tblPersonenTel := tblPersonen.FieldByName('Tel');
  tblPersonenTodesurs := tblPersonen.FieldByName('Todesurs');
  tblPersonenUr := tblPersonen.FieldByName('Ur');
  tblPersonenVornamen := tblPersonen.FieldByName('Vornamen');
  Result.Nummer := tblPersonenNummer.AsInteger;
  Result.Vornamen := tblPersonenVornamen.AsString;
  Result.Name := tblPersonenName.AsString;
  Result.Namex := tblPersonenNamex.AsString;
  Result.Rufname := tblPersonenRufname.AsString;
  Result.Hausname := tblPersonenHausname.AsString;
  Result.Geschlecht := tblPersonenGeschlecht.AsString;
  Result.Beruf := tblPersonenBeruf.AsString;
  Result.Religion := tblPersonenReligion.AsString;
  Result.ID := tblPersonenIDNR.AsString;
  Result.Lebt := tblPersonenLebt.AsString;
  Result.Taufpaten := tblPersonenTaufpat.AsString;
  Result.Todesursache := tblPersonenTodesurs.AsString;
  Result.Quelle := tblPersonenQuelle.AsString;
  Result.Geburtsquelle := tblPersonenQuelleg.AsString;
  Result.Taufquelle := tblPersonenQuellet.AsString;
  Result.Sterbequelle := tblPersonenQuelles.AsString;
  Result.Bestattungsquelle := tblPersonenQuelleb.AsString;
  Result.Lebensort := tblPersonenLebensort.AsString;
  Result.Adresse1 := tblPersonenAdr1.AsString;
  Result.Adresse2 := tblPersonenAdr2.AsString;
  Result.Adresszusatz := tblPersonenAdrzus.AsString;
  Result.PLZ := tblPersonenPLZ.AsString;
  Result.Ort := tblPersonenOrt.AsString;
  Result.Telefon := tblPersonenTel.AsString;
  Result.Email := tblPersonenEma.AsString;
  Result.Webseite := tblPersonenUr.AsString;
end;

function TDataModule2.LeseGedcomExportQuelle: TGedcomExportQuelle;
var
  tblGedcomQuellenTitel: TTable;
  tblGedcomQuellenTitelAbk: TField;
  tblGedcomQuellenTitelBem: TField;
  tblGedcomQuellenTitelBestand: TField;
  tblGedcomQuellenTitelBis: TField;
  tblGedcomQuellenTitelEreig: TField;
  tblGedcomQuellenTitelMed: TField;
  tblGedcomQuellenTitelN: TField;
  tblGedcomQuellenTitelPubl: TField;
  tblGedcomQuellenTitelStandort: TField;
  tblGedcomQuellenTitelTitel: TField;
  tblGedcomQuellenTitelVon: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportQuellenTitel <> nil) then
    tblGedcomQuellenTitel := FGedcomExportQuellenTitel
  else
    tblGedcomQuellenTitel := Self.tblGedcomQuellenTitel;
  tblGedcomQuellenTitelAbk := tblGedcomQuellenTitel.FieldByName('Abk');
  tblGedcomQuellenTitelBem := tblGedcomQuellenTitel.FieldByName('Bem');
  tblGedcomQuellenTitelBestand := tblGedcomQuellenTitel.FieldByName('Bestand');
  tblGedcomQuellenTitelBis := tblGedcomQuellenTitel.FieldByName('Bis');
  tblGedcomQuellenTitelEreig := tblGedcomQuellenTitel.FieldByName('Ereig');
  tblGedcomQuellenTitelMed := tblGedcomQuellenTitel.FieldByName('Med');
  tblGedcomQuellenTitelN := tblGedcomQuellenTitel.FieldByName('N');
  tblGedcomQuellenTitelPubl := tblGedcomQuellenTitel.FieldByName('Publ');
  tblGedcomQuellenTitelStandort := tblGedcomQuellenTitel.FieldByName('Standort');
  tblGedcomQuellenTitelTitel := tblGedcomQuellenTitel.FieldByName('Titel');
  tblGedcomQuellenTitelVon := tblGedcomQuellenTitel.FieldByName('Von');
  Result.Nummer := tblGedcomQuellenTitelN.AsInteger;
  Result.Satznummer := tblGedcomQuellenTitel.RecNo;
  Result.Titel := tblGedcomQuellenTitelTitel.AsString;
  Result.Abkuerzung := tblGedcomQuellenTitelAbk.AsString;
  Result.Ereignis := tblGedcomQuellenTitelEreig.AsString;
  Result.Von := tblGedcomQuellenTitelVon.AsString;
  Result.Bis := tblGedcomQuellenTitelBis.AsString;
  Result.Standort := tblGedcomQuellenTitelStandort.AsString;
  Result.Publikation := tblGedcomQuellenTitelPubl.AsString;
  Result.Bestand := tblGedcomQuellenTitelBestand.AsString;
  Result.Bemerkung := tblGedcomQuellenTitelBem.AsString;
  Result.Medium := tblGedcomQuellenTitelMed.AsString;
end;

function TDataModule2.LeseGedcomExportOrt: TGedcomExportOrt;
var
  tblOrte: TTable;
  tblOrteAbk: TField;
  tblOrteBg: TField;
  tblOrteBland: TField;
  tblOrteGov: TField;
  tblOrteLand: TField;
  tblOrteLg: TField;
  tblOrteLkr: TField;
  tblOrteMaid: TField;
  tblOrteOrt: TField;
  tblOrtePLZ: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportOrte <> nil) then
    tblOrte := FGedcomExportOrte
  else
    tblOrte := Self.tblOrte;
  tblOrteAbk := tblOrte.FieldByName('Abk');
  tblOrteBg := tblOrte.FieldByName('Bg');
  tblOrteBland := tblOrte.FieldByName('Bland');
  tblOrteGov := tblOrte.FieldByName('Gov');
  tblOrteLand := tblOrte.FieldByName('Land');
  tblOrteLg := tblOrte.FieldByName('Lg');
  tblOrteLkr := tblOrte.FieldByName('Lkr');
  tblOrteMaid := tblOrte.FieldByName('Maid');
  tblOrteOrt := tblOrte.FieldByName('Ort');
  tblOrtePLZ := tblOrte.FieldByName('PLZ');
  Result.Name := tblOrteOrt.AsString;
  Result.Abkuerzung := tblOrteAbk.AsString;
  Result.PLZ := tblOrtePLZ.AsString;
  Result.Kreis := tblOrteLkr.AsString;
  Result.Bundesland := tblOrteBland.AsString;
  Result.Land := tblOrteLand.AsString;
  Result.GOV := tblOrteGov.AsString;
  Result.Maidenhead := tblOrteMaid.AsString;
  Result.Breite := tblOrteBg.AsString;
  Result.Laenge := tblOrteLg.AsString;
end;

function TDataModule2.LeseGedcomVorfahrenLaufnummer: Integer;
var
  tblVorfahren: TTable;
  tblVorfahrenLfdn: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportVorfahren <> nil) then
    tblVorfahren := FGedcomExportVorfahren
  else
    tblVorfahren := Self.tblVorfahren;
  tblVorfahrenLfdn := tblVorfahren.FieldByName('Lfdn');
  Result := tblVorfahrenLfdn.AsInteger;
end;

function TDataModule2.LeseGedcomExportPaar: TGedcomExportPaar;
var
  tblPaare: TTable;
  tblPaareFk: TField;
  tblPaareFm: TField;
  tblPaareFn: TField;
  tblPaareFv: TField;
  tblPaareH: TField;
  tblPaareHo: TField;
  tblPaareHq: TField;
  tblPaareHtz: TField;
  tblPaareS: TField;
  tblPaareSch: TField;
  tblPaareScho: TField;
  tblPaareSchq: TField;
  tblPaareSo: TField;
  tblPaareSq: TField;
  tblPaareStz: TField;
  tblPaareVb: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportPaare <> nil) then
    tblPaare := FGedcomExportPaare
  else
    tblPaare := Self.tblPaare;
  tblPaareFk := tblPaare.FieldByName('Fk');
  tblPaareFm := tblPaare.FieldByName('Fm');
  tblPaareFn := tblPaare.FieldByName('Fn');
  tblPaareFv := tblPaare.FieldByName('Fv');
  tblPaareH := tblPaare.FieldByName('H');
  tblPaareHo := tblPaare.FieldByName('Ho');
  tblPaareHq := tblPaare.FieldByName('Hq');
  tblPaareHtz := tblPaare.FieldByName('Htz');
  tblPaareS := tblPaare.FieldByName('S');
  tblPaareSch := tblPaare.FieldByName('Sch');
  tblPaareScho := tblPaare.FieldByName('Scho');
  tblPaareSchq := tblPaare.FieldByName('Schq');
  tblPaareSo := tblPaare.FieldByName('So');
  tblPaareSq := tblPaare.FieldByName('Sq');
  tblPaareStz := tblPaare.FieldByName('Stz');
  tblPaareVb := tblPaare.FieldByName('Vb');
  Result.Nummer := tblPaareFn.AsString;
  Result.Vater := tblPaareFv.AsString;
  Result.Mutter := tblPaareFm.AsString;
  Result.Kinder := tblPaareFk.AsString;
  Result.Verbindung := tblPaareVb.AsString;
  Result.Kirche.Datum := tblPaareH.AsString;
  Result.Kirche.Ort := tblPaareHo.AsString;
  Result.Kirche.Zeugen := tblPaareHtz.AsString;
  Result.Kirche.Quelle := tblPaareHq.AsString;
  Result.Standesamt.Datum := tblPaareS.AsString;
  Result.Standesamt.Ort := tblPaareSo.AsString;
  Result.Standesamt.Zeugen := tblPaareStz.AsString;
  Result.Standesamt.Quelle := tblPaareSq.AsString;
  Result.Scheidung.Datum := tblPaareSch.AsString;
  Result.Scheidung.Ort := tblPaareScho.AsString;
  Result.Scheidung.Zeugen := '';
  Result.Scheidung.Quelle := tblPaareSchq.AsString;
end;

function TDataModule2.LeseGedcomEheQuellen: TGedcomFamilienQuellen;
var
  tblEhen: TTable;
  tblEhenHqu: TField;
  tblEhenSaqu: TField;
  tblEhenSchqu: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportEhen <> nil) then
    tblEhen := FGedcomExportEhen
  else
    tblEhen := Self.tblEhen;
  tblEhenHqu := tblEhen.FieldByName('Hqu');
  tblEhenSaqu := tblEhen.FieldByName('Saqu');
  tblEhenSchqu := tblEhen.FieldByName('Schqu');
  Result.Kirche := tblEhenHqu.AsString;
  Result.Standesamt := tblEhenSaqu.AsString;
  Result.Scheidung := tblEhenSchqu.AsString;
end;

function TDataModule2.LeseGedcomExportEhe: TGedcomExportEhe;
var
  tblEhen: TTable;
  tblEhenHjahr: TField;
  tblEhenHmonat: TField;
  tblEhenHort: TField;
  tblEhenHtag: TField;
  tblEhenSajahr: TField;
  tblEhenSamonat: TField;
  tblEhenSaort: TField;
  tblEhenSatag: TField;
  tblEhenSatrauz: TField;
  tblEhenSchjahr: TField;
  tblEhenSchmonat: TField;
  tblEhenSchort: TField;
  tblEhenSchtag: TField;
  tblEhenTrauz: TField;
  tblEhenVerbind: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportEhen <> nil) then
    tblEhen := FGedcomExportEhen
  else
    tblEhen := Self.tblEhen;
  tblEhenHjahr := tblEhen.FieldByName('Hjahr');
  tblEhenHmonat := tblEhen.FieldByName('Hmonat');
  tblEhenHort := tblEhen.FieldByName('Hort');
  tblEhenHtag := tblEhen.FieldByName('Htag');
  tblEhenSajahr := tblEhen.FieldByName('Sajahr');
  tblEhenSamonat := tblEhen.FieldByName('Samonat');
  tblEhenSaort := tblEhen.FieldByName('Saort');
  tblEhenSatag := tblEhen.FieldByName('Satag');
  tblEhenSatrauz := tblEhen.FieldByName('Satrauz');
  tblEhenSchjahr := tblEhen.FieldByName('Schjahr');
  tblEhenSchmonat := tblEhen.FieldByName('Schmonat');
  tblEhenSchort := tblEhen.FieldByName('Schort');
  tblEhenSchtag := tblEhen.FieldByName('Schtag');
  tblEhenTrauz := tblEhen.FieldByName('Trauz');
  tblEhenVerbind := tblEhen.FieldByName('Verbind');
  Result.Verbindung := tblEhenVerbind.AsString;
  Result.Kirche.Tag := tblEhenHtag.AsString;
  Result.Kirche.Monat := tblEhenHmonat.AsString;
  Result.Kirche.Jahr := tblEhenHjahr.AsString;
  Result.Kirche.Ort := tblEhenHort.AsString;
  Result.Kirche.Zeugen := tblEhenTrauz.AsString;
  Result.Standesamt.Tag := tblEhenSatag.AsString;
  Result.Standesamt.Monat := tblEhenSamonat.AsString;
  Result.Standesamt.Jahr := tblEhenSajahr.AsString;
  Result.Standesamt.Ort := tblEhenSaort.AsString;
  Result.Standesamt.Zeugen := tblEhenSatrauz.AsString;
  Result.Scheidung.Tag := tblEhenSchtag.AsString;
  Result.Scheidung.Monat := tblEhenSchmonat.AsString;
  Result.Scheidung.Jahr := tblEhenSchjahr.AsString;
  Result.Scheidung.Ort := tblEhenSchort.AsString;
  Result.Scheidung.Zeugen := '';
  Result.Quellen := LeseGedcomEheQuellen;
end;

procedure TDataModule2.PositioniereGedcomVorfahrenEhe(
  const AEintrag: AnsiString; var AAnzahl: Integer);
var
  tblEhen: TTable;
  tblPersonen: TTable;
  tblVorfahren: TTable;
  tblEhenEpnum: TField;
  tblEhenNummer: TField;
  tblVorfahrenNummer: TField;
  Nummer: Integer;
begin
  if FGedcomExportAktiv and (FGedcomExportEhen <> nil) then
    tblEhen := FGedcomExportEhen
  else
    tblEhen := Self.tblEhen;
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  if FGedcomExportAktiv and (FGedcomExportVorfahren <> nil) then
    tblVorfahren := FGedcomExportVorfahren
  else
    tblVorfahren := Self.tblVorfahren;
  tblEhenEpnum := tblEhen.FieldByName('Epnum');
  tblEhenNummer := tblEhen.FieldByName('Nummer');
  tblVorfahrenNummer := tblVorfahren.FieldByName('Nummer');
  Nummer := StrToInt(Copy(AEintrag, 1, 6));
  tblVorfahren.FindKey([Nummer]);
  Nummer := tblVorfahrenNummer.AsInteger;
  tblPersonen.FindKey([Nummer]);
  { Der Export nutzt eine eigene Ehen-Tabelle ohne MasterSource. Deshalb
    wird die fruehere Master-Detail-Filterung hier explizit ueber den
    Index 'num' nachgebildet. }
  tblEhen.IndexName := DSIndexNummer;
  AAnzahl := 0;
  if tblEhen.FindKey([Nummer]) then
    while not tblEhen.Eof and (tblEhenNummer.AsInteger = Nummer) do
    begin
      Inc(AAnzahl);
      tblEhen.Next;
    end;
  if AAnzahl = 0 then
  begin
    if not tblEhen.IsEmpty then
    begin
      tblEhen.Last;
      tblEhen.Next;
    end;
    Exit;
  end;
  tblEhen.FindKey([Nummer]);
  if AAnzahl > 1 then
  begin
    while not tblEhen.Eof and (tblEhenNummer.AsInteger = Nummer) do
    begin
      if tblEhenNummer.AsInteger = tblVorfahrenNummer.AsInteger then
      begin
        tblVorfahren.FindKey([StrToInt(Copy(AEintrag, 7, 6))]);
        if tblEhenEpnum.AsInteger = tblVorfahrenNummer.AsInteger then
          Break;
        tblVorfahren.FindKey([StrToInt(Copy(AEintrag, 1, 6))]);
      end;
      tblEhen.Next;
    end;
  end;
end;

function TDataModule2.LeseGedcomPersonEreignis(
  AArt: TGedcomPersonEreignisArt): TGedcomPersonEreignis;
var
  tblPersonen: TTable;
  tblPersonenBegjahr: TField;
  tblPersonenBegmonat: TField;
  tblPersonenBegort: TField;
  tblPersonenBegtag: TField;
  tblPersonenGebjahr: TField;
  tblPersonenGebmonat: TField;
  tblPersonenGebort: TField;
  tblPersonenGebtag: TField;
  tblPersonenStjahr: TField;
  tblPersonenStmonat: TField;
  tblPersonenStort: TField;
  tblPersonenSttag: TField;
  tblPersonenTaufjahr: TField;
  tblPersonenTaufmonat: TField;
  tblPersonenTaufort: TField;
  tblPersonenTauftag: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPersonenBegjahr := tblPersonen.FieldByName('Begjahr');
  tblPersonenBegmonat := tblPersonen.FieldByName('Begmonat');
  tblPersonenBegort := tblPersonen.FieldByName('Begort');
  tblPersonenBegtag := tblPersonen.FieldByName('Begtag');
  tblPersonenGebjahr := tblPersonen.FieldByName('Gebjahr');
  tblPersonenGebmonat := tblPersonen.FieldByName('Gebmonat');
  tblPersonenGebort := tblPersonen.FieldByName('Gebort');
  tblPersonenGebtag := tblPersonen.FieldByName('Gebtag');
  tblPersonenStjahr := tblPersonen.FieldByName('Stjahr');
  tblPersonenStmonat := tblPersonen.FieldByName('Stmonat');
  tblPersonenStort := tblPersonen.FieldByName('Stort');
  tblPersonenSttag := tblPersonen.FieldByName('Sttag');
  tblPersonenTaufjahr := tblPersonen.FieldByName('Taufjahr');
  tblPersonenTaufmonat := tblPersonen.FieldByName('Taufmonat');
  tblPersonenTaufort := tblPersonen.FieldByName('Taufort');
  tblPersonenTauftag := tblPersonen.FieldByName('Tauftag');
  Result.Art := AArt;
  case AArt of
    gpeGeburt:
      begin
        Result.Tag := tblPersonenGebtag.AsString;
        Result.Monat := tblPersonenGebmonat.AsString;
        Result.Jahr := tblPersonenGebjahr.AsString;
        Result.Ort := tblPersonenGebort.AsString;
      end;
    gpeTaufe:
      begin
        Result.Tag := tblPersonenTauftag.AsString;
        Result.Monat := tblPersonenTaufmonat.AsString;
        Result.Jahr := tblPersonenTaufjahr.AsString;
        Result.Ort := tblPersonenTaufort.AsString;
      end;
    gpeTod:
      begin
        Result.Tag := tblPersonenSttag.AsString;
        Result.Monat := tblPersonenStmonat.AsString;
        Result.Jahr := tblPersonenStjahr.AsString;
        Result.Ort := tblPersonenStort.AsString;
      end;
    gpeBestattung:
      begin
        Result.Tag := tblPersonenBegtag.AsString;
        Result.Monat := tblPersonenBegmonat.AsString;
        Result.Jahr := tblPersonenBegjahr.AsString;
        Result.Ort := tblPersonenBegort.AsString;
      end;
  end;
end;

function TDataModule2.SucheGedcomQuellentitel(const ATitel: AnsiString;
  out ASatznummer: Integer): Boolean;
var
  tblGedcomQuellenTitel: TTable;
begin
  if FGedcomExportAktiv and (FGedcomExportQuellenTitel <> nil) then
    tblGedcomQuellenTitel := FGedcomExportQuellenTitel
  else
    tblGedcomQuellenTitel := Self.tblGedcomQuellenTitel;
  Result := tblGedcomQuellenTitel.FindKey([ATitel]);
  if Result then
    ASatznummer := tblGedcomQuellenTitel.RecNo
  else
    ASatznummer := 0;
end;

function TDataModule2.SucheGedcomEreignisOrt(const AOrt: AnsiString): Boolean;
var
  tblOrte: TTable;
begin
  if FGedcomExportAktiv and (FGedcomExportOrte <> nil) then
    tblOrte := FGedcomExportOrte
  else
    tblOrte := Self.tblOrte;
  Result := tblOrte.FindKey([AOrt]);
end;

function TDataModule2.LeseGedcomEreignisOrt: TGedcomEreignisOrt;
var
  tblOrte: TTable;
  tblOrteBland: TField;
  tblOrteLand: TField;
  tblOrteLkr: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportOrte <> nil) then
    tblOrte := FGedcomExportOrte
  else
    tblOrte := Self.tblOrte;
  tblOrteBland := tblOrte.FieldByName('Bland');
  tblOrteLand := tblOrte.FieldByName('Land');
  tblOrteLkr := tblOrte.FieldByName('Lkr');
  Result.Kreis := tblOrteLkr.AsString;
  Result.Bundesland := tblOrteBland.AsString;
  Result.Land := tblOrteLand.AsString;
end;

function TDataModule2.GedcomEreignisOrtSatznummer: Integer;
var
  tblOrte: TTable;
begin
  if FGedcomExportAktiv and (FGedcomExportOrte <> nil) then
    tblOrte := FGedcomExportOrte
  else
    tblOrte := Self.tblOrte;
  Result := tblOrte.RecNo;
end;

procedure TDataModule2.PositioniereGedcomEreignisOrt(ANummer: Integer);
var
  tblOrte: TTable;
begin
  { Im Original setzt der PLAC-Export vor dem Schreiben des _LOC-Satzes
    tblOrte.RecNo auf die gesammelte Satznummer. Fuer den Export gilt
    dieselbe Umleitung auf die eigene Ortstabelle wie beim Lesen. }
  if FGedcomExportAktiv and (FGedcomExportOrte <> nil) then
    tblOrte := FGedcomExportOrte
  else
    tblOrte := Self.tblOrte;
  tblOrte.RecNo := ANummer;
end;

procedure TDataModule2.DurchlaufeGedcomFamilienverweise(
  AEmpfaenger: TGedcomFamilienverweisEmpfaenger);
var
  tblPaare: TTable;
  tblPersonen: TTable;
  tblPaareFk: TField;
  tblPaareFm: TField;
  tblPaareFn: TField;
  tblPaareFv: TField;
  tblPersonenMutter: TField;
  tblPersonenNummer: TField;
  tblPersonenVater: TField;
  Nummer, AndererElternteil, Kind: AnsiString;
  Gemeldet: TStringList;

  procedure MeldeEinmal(AKind: Boolean);
  var
    Schluessel: string;
  begin
    if AKind then Schluessel := 'K' else Schluessel := 'P';
    Schluessel := Schluessel + tblPaareFn.AsString;
    if Gemeldet.IndexOf(Schluessel) >= 0 then Exit;
    Gemeldet.Add(Schluessel);
    AEmpfaenger(AKind, tblPaareFn.AsString);
  end;

  procedure MeldePartner(const AIndex, AFeld: string);
  begin
    tblPaare.IndexName := AIndex;
    Nummer := Zahl6(tblPersonenNummer.AsInteger);
    if tblPaare.FindKey([Nummer]) then
      while not tblPaare.Eof and (tblPaare.FieldByName(AFeld).AsString = Nummer) do
      begin
        MeldeEinmal(False);
        tblPaare.Next;
      end;
  end;

begin
  if FGedcomExportAktiv and (FGedcomExportPaare <> nil) then
    tblPaare := FGedcomExportPaare
  else
    tblPaare := Self.tblPaare;
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPaareFk := tblPaare.FieldByName('Fk');
  tblPaareFm := tblPaare.FieldByName('Fm');
  tblPaareFn := tblPaare.FieldByName('Fn');
  tblPaareFv := tblPaare.FieldByName('Fv');
  tblPersonenMutter := tblPersonen.FieldByName('Mutter');
  tblPersonenNummer := tblPersonen.FieldByName('Nummer');
  tblPersonenVater := tblPersonen.FieldByName('Vater');
  Gemeldet := TStringList.Create;
  try
    MeldePartner(DSIndexPaarVater, tblPaareFv.FieldName);
    MeldePartner(DSIndexPaarMutter, tblPaareFm.FieldName);
    Kind := Zahl6(tblPersonenNummer.AsInteger) + '*';
    if tblPersonenVater.AsInteger > 0 then
    begin
      tblPaare.IndexName := DSIndexPaarVater;
      tblPaare.First;
      Nummer := Zahl6(tblPersonenVater.AsInteger);
      if tblPaare.FindKey([Nummer]) then
      begin
        AndererElternteil := Zahl6(tblPersonenMutter.AsInteger);
        while tblPaareFv.AsString = Nummer do
        begin
          if ((tblPaareFm.AsString = AndererElternteil) or
            (tblPaareFm.AsString = Zahl6(0))) and
            (Pos(Kind, tblPaareFk.AsString) > 0) then
            MeldeEinmal(True);
          tblPaare.Next;
          if tblPaare.Eof then Break;
        end;
      end;
    end;
    if tblPersonenMutter.AsInteger > 0 then
    begin
      tblPaare.IndexName := DSIndexPaarMutter;
      tblPaare.First;
      Nummer := Zahl6(tblPersonenMutter.AsInteger);
      if tblPaare.FindKey([Nummer]) then
      begin
        AndererElternteil := Zahl6(tblPersonenVater.AsInteger);
        while tblPaareFm.AsString = Nummer do
        begin
          if ((tblPaareFv.AsString = AndererElternteil) or
            (tblPaareFv.AsString = Zahl6(0))) and
            (Pos(Kind, tblPaareFk.AsString) > 0) then
            MeldeEinmal(True);
          tblPaare.Next;
          if tblPaare.Eof then Break;
        end;
      end;
    end;
  finally
    Gemeldet.Free;
  end;
end;

function TDataModule2.HatGedcomPersonKommentar: Boolean;
var
  tblPersonen: TTable;
  tblPersonenKommentar: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPersonenKommentar := tblPersonen.FieldByName('Kommentar');
  Result := Trim(tblPersonenKommentar.AsString) <> '';
end;

procedure TDataModule2.LeseGedcomPersonKommentar(AZeilen: TStrings);
var
  tblPersonen: TTable;
  tblPersonenKommentar: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPersonenKommentar := tblPersonen.FieldByName('Kommentar');
  AZeilen.Assign(tblPersonenKommentar);
end;

procedure TDataModule2.ErstelleGedcomPaare(
  var AAdoptionsVerweise: AnsiString; AFortschritt: TGedcomPaarFortschritt);
var
  tblAdoptionen: TTable;
  tblEhen: TTable;
  tblPaare: TTable;
  tblPersonen: TTable;
  tblPersonen7: TTable;
  tblAdoptionenAm: TField;
  tblAdoptionenAv: TField;
  tblAdoptionenNummer: TField;
  tblEhenEpnum: TField;
  tblEhenHjahr: TField;
  tblEhenHmonat: TField;
  tblEhenHort: TField;
  tblEhenHqu: TField;
  tblEhenHtag: TField;
  tblEhenIndj: TField;
  tblEhenIndm: TField;
  tblEhenNummer: TField;
  tblEhenSajahr: TField;
  tblEhenSamonat: TField;
  tblEhenSaort: TField;
  tblEhenSaqu: TField;
  tblEhenSatag: TField;
  tblEhenSatrauz: TField;
  tblEhenSchjahr: TField;
  tblEhenSchmonat: TField;
  tblEhenSchort: TField;
  tblEhenSchqu: TField;
  tblEhenSchtag: TField;
  tblEhenTrauz: TField;
  tblEhenVerbind: TField;
  tblPaareFk: TField;
  tblPaareFm: TField;
  tblPaareFn: TField;
  tblPaareFv: TField;
  tblPaareH: TField;
  tblPaareHo: TField;
  tblPaareHq: TField;
  tblPaareHtz: TField;
  tblPaareIndj: TField;
  tblPaareIndm: TField;
  tblPaareS: TField;
  tblPaareSch: TField;
  tblPaareScho: TField;
  tblPaareSchq: TField;
  tblPaareSo: TField;
  tblPaareSq: TField;
  tblPaareStz: TField;
  tblPaareVb: TField;
  tblPersonen7Mutter: TField;
  tblPersonen7Nummer: TField;
  tblPersonen7Vater: TField;
  tblPersonenGeschlecht: TField;
  tblPersonenNummer: TField;
  zaehler: Integer;                 {005A63C3 [ebp-10] Zaehler (Fn-Nummer)}
  anzahl: Integer;                 {005A63D5 [ebp-14] = Table1.RecordCount (Fortschritt)}
  aktualisiert: Integer;                 {005A75FB [ebp-18] 1 = Table31-Eintrag aktualisiert}
  vaterNummer: Integer;                 {005A7615 [esi] Table31Av (Vater-Nummer)}
  mutterNummer: Integer;                 {005A7624 [edi] Table31Am (Mutter-Nummer)}
  trefferFlag: Boolean;                {005A6529 [esi] Treffer-Flag des Table32-Scans}
  t: AnsiString;                {005A64A2 [ebp-8] toter Reset (einziges Vorkommen)}
  fk: AnsiString;               {005A64AA [ebp-4] Kinder-Liste im Table5-Lauf}
  uk: AnsiString;               {005A71AC [ebp-0C] Kinder-Liste im Post-Loop}
  n6, ep6, fn6: AnsiString;     {00576EB0-Temps: 6-stellige Nummer, Epnum, StrToInt(Fn)}
  ExportPersonen: TTable;
  GefiltertePaare: TStringList;

  function PaarVerbindung(const AVerbindung: string): string;
  begin
    if SameText(Trim(AVerbindung), EheVerbindungVerlobung) then
      Result := GedcomPaarVerlobung
    else
      Result := UpperCase(Copy(AVerbindung, 1, 1));
  end;

begin
  if FGedcomExportAktiv and (FGedcomExportAdoptionen <> nil) then
    tblAdoptionen := FGedcomExportAdoptionen
  else
    tblAdoptionen := Self.tblAdoptionen;
  if FGedcomExportAktiv and (FGedcomExportEhen <> nil) then
    tblEhen := FGedcomExportEhen
  else
    tblEhen := Self.tblEhen;
  if FGedcomExportAktiv and (FGedcomExportPaare <> nil) then
    tblPaare := FGedcomExportPaare
  else
    tblPaare := Self.tblPaare;
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  if FGedcomExportAktiv and (FGedcomExportPersonen7 <> nil) then
    tblPersonen7 := FGedcomExportPersonen7
  else
    tblPersonen7 := Self.tblPersonen7;
  tblAdoptionenAm := tblAdoptionen.FieldByName('Am');
  tblAdoptionenAv := tblAdoptionen.FieldByName('Av');
  tblAdoptionenNummer := tblAdoptionen.FieldByName('Nummer');
  tblEhenEpnum := tblEhen.FieldByName('Epnum');
  tblEhenHjahr := tblEhen.FieldByName('Hjahr');
  tblEhenHmonat := tblEhen.FieldByName('Hmonat');
  tblEhenHort := tblEhen.FieldByName('Hort');
  tblEhenHqu := tblEhen.FieldByName('Hqu');
  tblEhenHtag := tblEhen.FieldByName('Htag');
  tblEhenIndj := tblEhen.FieldByName('Indj');
  tblEhenIndm := tblEhen.FieldByName('Indm');
  tblEhenNummer := tblEhen.FieldByName('Nummer');
  tblEhenSajahr := tblEhen.FieldByName('Sajahr');
  tblEhenSamonat := tblEhen.FieldByName('Samonat');
  tblEhenSaort := tblEhen.FieldByName('Saort');
  tblEhenSaqu := tblEhen.FieldByName('Saqu');
  tblEhenSatag := tblEhen.FieldByName('Satag');
  tblEhenSatrauz := tblEhen.FieldByName('Satrauz');
  tblEhenSchjahr := tblEhen.FieldByName('Schjahr');
  tblEhenSchmonat := tblEhen.FieldByName('Schmonat');
  tblEhenSchort := tblEhen.FieldByName('Schort');
  tblEhenSchqu := tblEhen.FieldByName('Schqu');
  tblEhenSchtag := tblEhen.FieldByName('Schtag');
  tblEhenTrauz := tblEhen.FieldByName('Trauz');
  tblEhenVerbind := tblEhen.FieldByName('Verbind');
  tblPersonen7Mutter := tblPersonen7.FieldByName('Mutter');
  tblPersonen7Nummer := tblPersonen7.FieldByName('Nummer');
  tblPersonen7Vater := tblPersonen7.FieldByName('Vater');
  tblPersonenGeschlecht := tblPersonen.FieldByName('Geschlecht');
  tblPersonenNummer := tblPersonen.FieldByName('Nummer');
  { 005A634C: gedausx - baut Table32 (Paar-Tabelle) auf:
    pro Person (Table1) und pro Ehe (Table5) wird - falls nicht schon ueber
    den Index v/m ein passender Eintrag existiert - ein Datensatz mit den
    Ehe-, Scheidungs- und Verbindungsdaten angehaengt (Dedup-Scan auf
    Table32, Kinder-Liste fk aus Table17 index vat/mut).
    Nach dem Table1-Lauf werden die Table31-Adressen eingepflegt
    (Edit mit Fk-Ergaenzung bzw. neuer Eintrag; AAdoptionsVerweise sammelt
    'Nummer*Fn#' fuer den Folgelauf) und Eintraege ohne Partner
    (Table17 vat/mut ohne Gegennummer) nachgetragen.
    Die Aufrufe von Zahl6 stehen vor der jeweiligen Aussage -
    die Auswerte-Reihenfolge innerhalb der CatN-Ausdruecke weicht dadurch
    geringfuegig ab (siehe Recon-Notizen).
    SEH-Rahmen/Prolog-Teardown (@LStrArrayClr 64/F/2/3, @LStrClr) -
    nicht transkribiert. }

  tblAdoptionen.Open;                                    //005A6373..637B
  tblAdoptionen.IndexName := '';                         //005A6380..638A
  tblAdoptionen.First;
  tblPaare.Open;                                    //005A638F..6397
  tblPaare.Close;                                   //005A639C..63A4
  tblPaare.EmptyTable;                              //005A63A9..63B1
  tblPaare.Open;                                    //005A63B6..63BE
  tblPaareFk := tblPaare.FieldByName('Fk');
  tblPaareFm := tblPaare.FieldByName('Fm');
  tblPaareFn := tblPaare.FieldByName('Fn');
  tblPaareFv := tblPaare.FieldByName('Fv');
  tblPaareH := tblPaare.FieldByName('H');
  tblPaareHo := tblPaare.FieldByName('Ho');
  tblPaareHq := tblPaare.FieldByName('Hq');
  tblPaareHtz := tblPaare.FieldByName('Htz');
  tblPaareIndj := tblPaare.FieldByName('Indj');
  tblPaareIndm := tblPaare.FieldByName('Indm');
  tblPaareS := tblPaare.FieldByName('S');
  tblPaareSch := tblPaare.FieldByName('Sch');
  tblPaareScho := tblPaare.FieldByName('Scho');
  tblPaareSchq := tblPaare.FieldByName('Schq');
  tblPaareSo := tblPaare.FieldByName('So');
  tblPaareSq := tblPaare.FieldByName('Sq');
  tblPaareStz := tblPaare.FieldByName('Stz');
  tblPaareVb := tblPaare.FieldByName('Vb');
  zaehler := 0;                                                    //005A63C3 [ebp-10]
  { toter Zugriff auf Table1Nummer.AsInteger - Ergebnis ungenutzt } //005A63C8..63D2
  anzahl := tblPersonen.RecordCount;                       //005A63D5..63E2 [ebp-14]
  tblPersonen.IndexName := '';                          //005A63E5..63EC
  tblPersonen.First;                                    //005A63F1..63F6
  tblPersonen7.Open;                                    //005A63FB..6403
  tblPersonen7.IndexName := '';                         //005A6408..6412
  tblPersonen7.First;                                   //005A6417..641F
  tblEhen.IndexName := DSIndexNummer;                       //005A6424..6431

  while not tblPersonen.Eof do                          //005A6436 jmp / cond 005A75C2..75CE
  begin
    if Assigned(AFortschritt) then
      AFortschritt(tblPersonenNummer.AsInteger, anzahl);
    t := '';                                                   //005A64A2..64A5 toter Reset
    fk := '';                                                  //005A64AA..64AD
    if tblEhen.FindKey([tblPersonenNummer.AsInteger]) then
    begin
      while not tblEhen.Eof and
        (tblEhenNummer.AsInteger = tblPersonenNummer.AsInteger) do
      begin
        if UpperCase(tblPersonenGeschlecht.AsString) = 'M' then //005A64DC..6504 jne->005A6AEB
        begin
          tblPaare.IndexName := DSIndexPaarVater;                //005A650A..6517
          tblPaare.First;                           //005A651C..6524
          trefferFlag := False;                                       //005A6529 [esi]
          n6 := Zahl6(tblPersonenNummer.AsInteger); //005A652B..6546 [ebp-34]
          if tblPaare.FindKey([n6]) then            //005A654A..655E je->005A65F7
            while tblPaareFv.AsString = n6 do       //005A6564 jmp / cond 005A65BF..65F1
            begin
              ep6 := Zahl6(tblEhenEpnum.AsInteger); //005A6566..658F [ebp-3C]
              if tblPaareFm.AsString = ep6 then     //005A6593..6598 jne->005A65A1
              begin
                trefferFlag := True;                                  //005A659A [esi]
                Break;                                         //005A659F jmp->005A65F7
              end;
              tblPaare.Next;                        //005A65A1..65A9
              if tblPaare.Eof then Break;           //005A65AE..65BD jne->005A65F7
            end;
          tblPaare.First;                           //005A65F7..65FF
          n6 := Zahl6(tblPersonenNummer.AsInteger); //005A6604..6619 [ebp-48]
          if not (tblPaare.FindKey([n6]) and trefferFlag) then //005A6623..663B je->005A6641 / jne->005A7179
          begin
            Inc(zaehler);                                          //005A6641
            tblPaare.Append;                        //005A6644..664C
            n6 := Zahl6(tblPersonenNummer.AsInteger); //005A6651..6666 [ebp-4C]
            tblPaareFv.AsString := n6;              //005A6669..6673 [2C4]
            ep6 := Zahl6(tblEhenEpnum.AsInteger); //005A6679..668E [ebp-50]
            tblPaareFm.AsString := ep6;             //005A6691..669B [2C8]
            tblPaareH.AsString :=                   //005A66A1..66F4 [2D4]
              GedcomDatum(tblEhenHtag.AsString,    {418 Tag}
                           tblEhenHmonat.AsString,  {41C Monat}
                           tblEhenHjahr.AsString);  {420 Jahr}
            tblPaareHo.AsString :=
              tblEhenHort.AsString;                 //005A66FA..6717 [2D8]
            tblPaareHtz.AsString :=
              tblEhenTrauz.AsString;                //005A671D..673A [310]
            tblPaareHq.AsString :=
              tblEhenHqu.AsString;                  //005A6740..675D [2F8]
            tblPaareS.AsString :=                   //005A6763..67B6 [2DC]
              GedcomDatum(tblEhenSatag.AsString,   {42C Tag}
                           tblEhenSamonat.AsString, {430 Monat}
                           tblEhenSajahr.AsString); {434 Jahr}
            tblPaareSo.AsString :=
              tblEhenSaort.AsString;                //005A67BC..67D9 [2E0]
            tblPaareStz.AsString :=
              tblEhenSatrauz.AsString;              //005A67DF..6802 [314]
            tblPaareSq.AsString :=
              tblEhenSaqu.AsString;                 //005A6808..682B [2FC]
            tblPaareSch.AsString :=                 //005A6831..689C [2E4]
              GedcomDatum(tblEhenSchtag.AsString,  {444 Tag}
                           tblEhenSchmonat.AsString,{448 Monat}
                           tblEhenSchjahr.AsString);{44C Jahr}
            tblPaareScho.AsString :=
              tblEhenSchort.AsString;               //005A68A2..68C5 [2E8]
            tblPaareSchq.AsString :=
              tblEhenSchqu.AsString;                //005A68CB..68EE [300]
            tblPaareVb.AsString :=                  //005A68F4..6944 [2EC]
              PaarVerbindung(tblEhenVerbind.AsString);
            tblPaareFn.AsString := IntToStr(zaehler);   //005A694A..6968 [2D0]
            tblPaareIndj.AsString :=
              tblEhenIndj.AsString;                 //005A696E..6991 [2F0]
            tblPaareIndm.AsString :=
              tblEhenIndm.AsString;                 //005A6997..69BA [2F4]
            fk := '';                                          //005A69C0..69C3
            tblPersonen7.IndexName := DSIndexVater;            //005A69C8..69D5
            tblPersonen7.First;                         //005A69DA..69E2
            if tblPersonen7.FindKey([tblPersonenNummer.AsInteger]) then //005A69E7..6A0F je->005A6AAC
              while tblPersonen7Vater.AsInteger = tblPersonenNummer.AsInteger do //005A6A15 jmp / cond 005A6A88..6AA6
              begin
                if tblPersonen7Mutter.AsInteger = tblEhenEpnum.AsInteger then //005A6A17..6A35 jne->005A6A6A
                begin
                  n6 := Zahl6(tblPersonen7Nummer.AsInteger); //005A6A37..6A4D [ebp-0BC]
                  fk := fk + n6 + '*';                         //005A6A52..6A65 CatN3
                end;
                tblPersonen7.Next;                      //005A6A6A..6A72
                if tblPersonen7.Eof then Break;         //005A6A77..6A86 jne->005A6AAC
              end;
            if Trim(fk) <> '' then                             //005A6AAC..6AC1 jbe->005A6AD6
              tblPaareFk.AsString := fk;            //005A6AC3..6AD0 (ungetrimmt)
            tblPaare.Post;                          //005A6AD6..6AE0 vtbl+248
          end;                                                 //005A6AE6 jmp->005A7179
        end
        else if UpperCase(tblPersonenGeschlecht.AsString) = 'W' then //005A6AEB..6B1F jne->005A7179
        begin
          tblPaare.IndexName := DSIndexPaarMutter;                //005A6B25..6B32
          tblPaare.First;                           //005A6B37..6B3F
          trefferFlag := False;                                       //005A6B44 [esi]
          n6 := Zahl6(tblPersonenNummer.AsInteger); //005A6B46..6B67 [ebp-0CC]
          if tblPaare.FindKey([n6]) then            //005A6B6B..6B7F je->005A6C30
            while tblPaareFm.AsString = n6 do       //005A6B85 jmp / cond 005A6BEC..6C2A
            begin
              ep6 := Zahl6(tblEhenEpnum.AsInteger); //005A6B87..6BB4 [ebp-0D4]
              if tblPaareFv.AsString = ep6 then     //005A6BB9..6BC5 jne->005A6BCE
              begin
                trefferFlag := True;                                  //005A6BC7 [esi]
                Break;                                         //005A6BCC jmp->005A6C30
              end;
              tblPaare.Next;                        //005A6BCE..6BD6
              if tblPaare.Eof then Break;           //005A6BDB..6BEA jne->005A6C30
            end;
          tblPaare.First;                           //005A6C30..6C38
          n6 := Zahl6(tblPersonenNummer.AsInteger); //005A6C3D..6C55 [ebp-0E0]
          if not (tblPaare.FindKey([n6]) and trefferFlag) then //005A6C62..6C7A je->005A6C80 / jne->005A7179
          begin
            Inc(zaehler);                                          //005A6C80
            tblPaare.Append;                        //005A6C83..6C8B
            ep6 := Zahl6(tblEhenEpnum.AsInteger); //005A6C90..6CA8 [ebp-0E4]
            tblPaareFv.AsString := ep6;             //005A6CAE..6CB8 [2C4]
            n6 := Zahl6(tblPersonenNummer.AsInteger); //005A6CBE..6CD6 [ebp-0E8]
            tblPaareFm.AsString := n6;              //005A6CDC..6CE6 [2C8]
            tblPaareH.AsString :=                   //005A6CEC..6D57 [2D4]
              GedcomDatum(tblEhenHtag.AsString,    {418 Tag}
                           tblEhenHmonat.AsString,  {41C Monat}
                           tblEhenHjahr.AsString);  {420 Jahr}
            tblPaareHo.AsString :=
              tblEhenHort.AsString;                 //005A6D5D..6D80 [2D8]
            tblPaareHtz.AsString :=
              tblEhenTrauz.AsString;                //005A6D86..6DA9 [310]
            tblPaareHq.AsString :=
              tblEhenHqu.AsString;                  //005A6DAF..6DD2 [2F8]
            tblPaareS.AsString :=                   //005A6DD8..6E43 [2DC]
              GedcomDatum(tblEhenSatag.AsString,   {42C Tag}
                           tblEhenSamonat.AsString, {430 Monat}
                           tblEhenSajahr.AsString); {434 Jahr}
            tblPaareSo.AsString :=
              tblEhenSaort.AsString;                //005A6E49..6E6C [2E0]
            tblPaareStz.AsString :=
              tblEhenSatrauz.AsString;              //005A6E72..6E95 [314]
            tblPaareSq.AsString :=
              tblEhenSaqu.AsString;                 //005A6E9B..6EBE [2FC]
            tblPaareSch.AsString :=                 //005A6EC4..6F2F [2E4]
              GedcomDatum(tblEhenSchtag.AsString,  {444 Tag}
                           tblEhenSchmonat.AsString,{448 Monat}
                           tblEhenSchjahr.AsString);{44C Jahr}
            tblPaareScho.AsString :=
              tblEhenSchort.AsString;               //005A6F35..6F58 [2E8]
            tblPaareSchq.AsString :=
              tblEhenSchqu.AsString;                //005A6F5E..6F81 [300]
            tblPaareVb.AsString :=                  //005A6F87..6FD7 [2EC]
              PaarVerbindung(tblEhenVerbind.AsString);
            tblPaareFn.AsString := IntToStr(zaehler);   //005A6FDD..6FFB [2D0]
            tblPaareIndj.AsString :=
              tblEhenIndj.AsString;                 //005A7001..7024 [2F0]
            tblPaareIndm.AsString :=
              tblEhenIndm.AsString;                 //005A702A..704D [2F4]
            fk := '';                                          //005A7053..7056
            tblPersonen7.IndexName := DSIndexMutter;            //005A705B..7068
            tblPersonen7.First;                         //005A706D..7075
            if tblPersonen7.FindKey([tblPersonenNummer.AsInteger]) then //005A707A..70A2 je->005A713F
              while tblPersonen7Mutter.AsInteger = tblPersonenNummer.AsInteger do //005A70A8 jmp / cond 005A711B..7139
              begin
                if tblPersonen7Vater.AsInteger = tblEhenEpnum.AsInteger then //005A70AA..70C8 jne->005A70FD
                begin
                  n6 := Zahl6(tblPersonen7Nummer.AsInteger); //005A70CA..70E0 [ebp-154]
                  fk := fk + n6 + '*';                         //005A70E5..70F8 CatN3
                end;
                tblPersonen7.Next;                      //005A70FD..7105
                if tblPersonen7.Eof then Break;         //005A710A..7119 jne->005A713F
              end;
            if Trim(fk) <> '' then                             //005A713F..7154 jbe->005A7169
              tblPaareFk.AsString := fk;            //005A7156..7163 (ungetrimmt)
            tblPaare.Post;                          //005A7169..7173 vtbl+248
          end;
        end;
        tblEhen.Next;                               //005A7179..7181
        if tblEhen.Eof then Break;                  //005A7186..7195 jne->005A71AC
      end;
    end;
    uk := '';                                                  //005A71AC..71AF
    {--- 005A71B4 M-Post-Loop (sequenziell, kein else) ---}
    if UpperCase(tblPersonenGeschlecht.AsString) = 'M' then //005A71B4..71E8 jne->005A73AF
    begin
      tblPersonen7.IndexName := DSIndexVater;                  //005A71EE..71FB
      tblPersonen7.First;                               //005A7200..7208
      if tblPersonen7.FindKey([tblPersonenNummer.AsInteger]) then //005A720D..7235 je->005A72C3
        while tblPersonen7Vater.AsInteger = tblPersonenNummer.AsInteger do //005A723B jmp / cond 005A729F..72BD
        begin
          if tblPersonen7Mutter.AsInteger = 0 then      //005A723D..724C jne->005A7281
          begin
            n6 := Zahl6(tblPersonen7Nummer.AsInteger); //005A724E..7264 [ebp-164]
            uk := uk + n6 + '*';                               //005A7269..727C CatN3
          end;
          tblPersonen7.Next;                            //005A7281..7289
          if tblPersonen7.Eof then Break;               //005A728E..729D jne->005A72C3
        end;
      if Trim(uk) <> '' then                                   //005A72C3..72D8 jbe->005A73AF
      begin
        Inc(zaehler);                                              //005A72DE
        tblPaare.Append;                            //005A72E1..72E9
        n6 := Zahl6(tblPersonenNummer.AsInteger);  //005A72EE..7306 [ebp-16C]
        tblPaareFv.AsString := n6;                  //005A730C..7316 [2C4]
        n6 := Zahl6(0);                                   //005A731C..7329 [ebp-170] xor eax,eax
        tblPaareFm.AsString := n6;                  //005A732F..7339 [2C8]
        tblPaareFk.AsString := uk;                  //005A733F..734C [2CC]
        tblPaareFn.AsString := IntToStr(zaehler);       //005A7352..7370 [2D0]
        tblPaareIndj.AsString :=
          tblEhenIndj.AsString;                     //005A7376..7399 [2F0]
        tblPaare.Post;                              //005A739F..73A9 vtbl+248
      end;
    end;
    {--- 005A73AF W-Post-Loop (sequenziell, kein else) ---}
    if UpperCase(tblPersonenGeschlecht.AsString) = 'W' then //005A73AF..73E3 jne->005A75AA
    begin
      tblPersonen7.IndexName := DSIndexMutter;                  //005A73E9..73F6
      tblPersonen7.First;                               //005A73FB..7403
      if tblPersonen7.FindKey([tblPersonenNummer.AsInteger]) then //005A7408..7430 je->005A74BE
        while tblPersonen7Mutter.AsInteger = tblPersonenNummer.AsInteger do //005A7436 jmp / cond 005A749A..74B8
        begin
          if tblPersonen7Vater.AsInteger = 0 then       //005A7438..7447 jne->005A747C
          begin
            n6 := Zahl6(tblPersonen7Nummer.AsInteger); //005A7449..745F [ebp-184]
            uk := uk + n6 + '*';                               //005A7464..7477 CatN3
          end;
          tblPersonen7.Next;                            //005A747C..7484
          if tblPersonen7.Eof then Break;               //005A7489..7498 jne->005A74BE
        end;
      if Trim(uk) <> '' then                                   //005A74BE..74D3 jbe->005A75AA
      begin
        Inc(zaehler);                                              //005A74D9
        tblPaare.Append;                            //005A74DC..74E4
        n6 := Zahl6(0);                                   //005A74E9..74F6 [ebp-18C]
        tblPaareFv.AsString := n6;                  //005A74FC..7506 [2C4]
        n6 := Zahl6(tblPersonenNummer.AsInteger);  //005A750C..7524 [ebp-190]
        tblPaareFm.AsString := n6;                  //005A752A..7534 [2C8]
        tblPaareFk.AsString := uk;                  //005A753A..7547 [2CC]
        tblPaareFn.AsString := IntToStr(zaehler);       //005A754D..756B [2D0]
        tblPaareIndj.AsString :=
          tblEhenIndj.AsString;                     //005A7571..7594 [2F0]
        tblPaare.Post;                              //005A759A..75A4 vtbl+248
      end;
    end;
    tblPersonen.Next;                                   //005A75AA..75AF
    if tblPersonen.Eof then Break;                      //005A75B4..75C0 jne->005A75D4
  end;
  ExportPersonen := TTable.Create(nil);
  GefiltertePaare := nil;
  try
    GefiltertePaare := TStringList.Create;
    ExportPersonen.SessionName := tblPersonen.SessionName;
    ExportPersonen.DatabaseName := tblPersonen.DatabaseName;
    ExportPersonen.TableName := tblPersonen.TableName;
    ExportPersonen.Filter := tblPersonen.Filter;
    ExportPersonen.FilterOptions := tblPersonen.FilterOptions;
    ExportPersonen.Filtered := tblPersonen.Filtered;
    ExportPersonen.Open;
    tblPersonen.First;
    while not tblPersonen.Eof do
    begin
      ErgaenzeGedcomElternfamilie(ExportPersonen, GefiltertePaare);
      tblPersonen.Next;
    end;
  finally
    GefiltertePaare.Free;
    ExportPersonen.Free;
  end;
  zaehler := tblPaare.RecordCount;
  AAdoptionsVerweise := '';                                         //005A75D4..75D9
  if tblAdoptionen.RecordCount > 0 then                  //005A75DE..75F0 jle->005A7B58
  begin
    while not tblAdoptionen.Eof do                       //005A75F6 jmp / cond 005A7B43..7B52
    begin
      aktualisiert := 0;                                                //005A75FB..75FD [ebp-18]
      if tblAdoptionenAv.AsInteger > 0 then              //005A7600..760F jle->005A77E4
      begin
        vaterNummer := tblAdoptionenAv.AsInteger;                //005A7615..7622 [esi]
        mutterNummer := tblAdoptionenAm.AsInteger;                //005A7624..7631 [edi]
        tblPaare.IndexName := DSIndexPaarVater;                  //005A7633..7640
        n6 := Zahl6(vaterNummer);                                 //005A7645..765B [ebp-19C]
        if tblPaare.FindKey([n6]) then              //005A765F..7673 je->005A79BC
          while StrToInt(tblPaareFv.AsString) = vaterNummer do //005A7679 jmp / cond 005A77B9..77DF
          begin
            if StrToInt(tblPaareFm.AsString) = mutterNummer then //005A767E..769E jne->005A7797
            begin
              tblPaare.Edit;                        //005A76A4..76AC
              n6 := Zahl6(tblAdoptionenNummer.AsInteger); //005A76CC..76E4 [ebp-1AC]
              tblPaareFk.AsString :=                //005A76B1..7709 CatN3
                tblPaareFk.AsString + n6 + '*';
              tblPaare.Post;                        //005A770F..7719 vtbl+248
              n6 := Zahl6(tblAdoptionenNummer.AsInteger); //005A7725..773D [ebp-1B0]
              fn6 := Zahl6(StrToInt(tblPaareFn.AsString)); //005A7748..7771 [ebp-1B4]
              AAdoptionsVerweise := AAdoptionsVerweise + n6 + '*' + fn6 + '#'; //005A771F..7786 CatN5
              aktualisiert := 1;                                        //005A778B [ebp-18]
              Break;                                           //005A7792 jmp->005A79BC
            end;
            tblPaare.Next;                          //005A7797..779F
            if tblPaare.Eof then Break;             //005A77A4..77B3 jne->005A79BC
          end;
      end
      else if tblAdoptionenAm.AsInteger > 0 then         //005A77E4..77F3 jle->005A79BC
      begin
        vaterNummer := tblAdoptionenAv.AsInteger;                //005A77F9..7806 [esi]
        mutterNummer := tblAdoptionenAm.AsInteger;                //005A7808..7815 [edi]
        tblPaare.IndexName := DSIndexPaarMutter;                  //005A7817..7824
        n6 := Zahl6(mutterNummer);                                 //005A7829..783F [ebp-1C0]
        if tblPaare.FindKey([n6]) then              //005A7843..7857 je->005A79BC
          while StrToInt(tblPaareFm.AsString) = mutterNummer do //005A785D jmp / cond 005A7996..79B6
          begin
            if StrToInt(tblPaareFv.AsString) = vaterNummer then //005A7862..7882 jne->005A7978
            begin
              tblPaare.Edit;                        //005A7888..7890
              n6 := Zahl6(tblAdoptionenNummer.AsInteger); //005A78BD..78C8 [ebp-1D0]
              tblPaareFk.AsString :=                //005A7895..78ED CatN3
                tblPaareFk.AsString + n6 + '*';
              tblPaare.Post;                        //005A78F3..78FD vtbl+248
              n6 := Zahl6(tblAdoptionenNummer.AsInteger); //005A7909..7921 [ebp-1D4]
              fn6 := Zahl6(StrToInt(tblPaareFn.AsString)); //005A792C..7955 [ebp-1D8]
              AAdoptionsVerweise := AAdoptionsVerweise + n6 + '*' + fn6 + '#'; //005A7903..796A CatN5
              aktualisiert := 1;                                        //005A796F [ebp-18]
              Break;                                           //005A7976 jmp->005A79BC
            end;
            tblPaare.Next;                          //005A7978..7980
            if tblPaare.Eof then Break;             //005A7985..7994 jne->005A79BC
          end;
      end;
      if aktualisiert = 0 then                                          //005A79BC..79C0 jne->005A7B25
      begin
        Inc(zaehler);                                              //005A79C6
        tblPaare.Append;                            //005A79C9..79D1
        n6 := Zahl6(tblAdoptionenAv.AsInteger);     //005A79D6..79EE [ebp-1E4]
        tblPaareFv.AsString := n6;                  //005A79F4..79FE [2C4]
        n6 := Zahl6(tblAdoptionenAm.AsInteger);     //005A7A04..7A1C [ebp-1E8]
        tblPaareFm.AsString := n6;                  //005A7A22..7A2C [2C8]
        n6 := Zahl6(tblAdoptionenNummer.AsInteger); //005A7A32..7A4A [ebp-1EC]
        tblPaareFk.AsString := n6 + '*';            //005A7A4A..7A6A LStrCat+Set [2CC]
        tblPaareFn.AsString := IntToStr(zaehler);       //005A7A70..7A8E [2D0]
        tblPaareVb.AsString := 'A';                 //005A7A94..7AA3 [2EC]
        tblPaare.Post;                              //005A7AA9..7AB3 vtbl+248
        n6 := Zahl6(tblAdoptionenNummer.AsInteger); //005A7ABF..7AD7 [ebp-1F4]
        fn6 := Zahl6(StrToInt(tblPaareFn.AsString)); //005A7AE2..7B0B [ebp-1F8]
        AAdoptionsVerweise := AAdoptionsVerweise + n6 + '*' + fn6 + '#'; //005A7AB9..7B20 CatN5
      end;
      tblAdoptionen.Next;                                //005A7B25..7B2D
      if tblAdoptionen.Eof then Break;                   //005A7B32..7B41 jne->005A7B58
    end;
  end;
  { Epilogue: SEH-Rahmen abbauen und String-Temps freigeben - compiler
    generated, nicht transkribiert:
      @LStrArrayClr 0x64 ab [ebp-1FC], 0xF ab [ebp-6C], 2 ab [ebp-28],
      @LStrClr [ebp-1C], 3 ab [ebp-0C], @HandleFinally }        //005A7B58..7BAA
end;

function TDataModule2.LeseGedcomVorfahrenAuswahl: AnsiString;
var
  tblVorfahren: TTable;
  tblVorfahrenNummer: TField;
begin
  if FGedcomExportAktiv and (FGedcomExportVorfahren <> nil) then
    tblVorfahren := FGedcomExportVorfahren
  else
    tblVorfahren := Self.tblVorfahren;
  tblVorfahrenNummer := tblVorfahren.FieldByName('Nummer');
  Result := '';
  tblVorfahren.First;
  while not tblVorfahren.Eof do
  begin
    Result := Result + Zahl6(tblVorfahrenNummer.AsInteger) + '*';
    tblVorfahren.Next;
  end;
end;

procedure TDataModule2.ErgaenzeGedcomElternfamilie(APersonen: TTable;
  AGefiltertePaare: TStrings);
var
  tblPaare: TTable;
  tblPersonen: TTable;
  tblPaareFk: TField;
  tblPaareFm: TField;
  tblPaareFn: TField;
  tblPaareFv: TField;
  tblPersonenMutter: TField;
  tblPersonenNummer: TField;
  tblPersonenVater: TField;
  Vater, Mutter, Kind, PaarSchluessel, GesuchteNummer: AnsiString;
  PaarNummer, Index: Integer;
  Gefiltert: Boolean;
begin
  if FGedcomExportAktiv and (FGedcomExportPaare <> nil) then
    tblPaare := FGedcomExportPaare
  else
    tblPaare := Self.tblPaare;
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  tblPaareFk := tblPaare.FieldByName('Fk');
  tblPaareFm := tblPaare.FieldByName('Fm');
  tblPaareFn := tblPaare.FieldByName('Fn');
  tblPaareFv := tblPaare.FieldByName('Fv');
  tblPersonenMutter := tblPersonen.FieldByName('Mutter');
  tblPersonenNummer := tblPersonen.FieldByName('Nummer');
  tblPersonenVater := tblPersonen.FieldByName('Vater');
  if (tblPersonenVater.AsInteger <= 0) or
     (tblPersonenMutter.AsInteger <= 0) or
     (tblPersonenVater.AsInteger = tblPersonenMutter.AsInteger) then Exit;
  if APersonen.FindKey([tblPersonenVater.AsInteger]) then
    Vater := Zahl6(tblPersonenVater.AsInteger)
  else
    Vater := Zahl6(0);
  if APersonen.FindKey([tblPersonenMutter.AsInteger]) then
    Mutter := Zahl6(tblPersonenMutter.AsInteger)
  else
    Mutter := Zahl6(0);
  if (Vater = Zahl6(0)) and (Mutter = Zahl6(0)) then Exit;
  Gefiltert := (Vater = Zahl6(0)) or (Mutter = Zahl6(0));
  GesuchteNummer := '';
  if Gefiltert then
  begin
    PaarSchluessel := Zahl6(tblPersonenVater.AsInteger) +
      Zahl6(tblPersonenMutter.AsInteger);
    Index := AGefiltertePaare.IndexOfName(string(PaarSchluessel));
    if Index >= 0 then
      GesuchteNummer := AGefiltertePaare.ValueFromIndex[Index];
  end;
  Kind := Zahl6(tblPersonenNummer.AsInteger) + '*';
  tblPaare.IndexName := DSIndexPaarVater;
  if tblPaare.FindKey([Vater]) then
  begin
    while not tblPaare.Eof and (tblPaareFv.AsString = Vater) do
    begin
      if (tblPaareFm.AsString = Mutter) and
        (not Gefiltert or ((GesuchteNummer <> '') and
          (tblPaareFn.AsString = GesuchteNummer))) then
      begin
        if Pos(Kind, tblPaareFk.AsString) = 0 then
        begin
          tblPaare.Edit;
          tblPaareFk.AsString := tblPaareFk.AsString + Kind;
          tblPaare.Post;
        end;
        Exit;
      end;
      tblPaare.Next;
    end;
  end;
  PaarNummer := tblPaare.RecordCount + 1;
  tblPaare.Append;
  tblPaareFv.AsString := Vater;
  tblPaareFm.AsString := Mutter;
  tblPaareFk.AsString := Kind;
  tblPaareFn.AsString := IntToStr(PaarNummer);
  tblPaare.Post;
  if Gefiltert then
    AGefiltertePaare.Add(string(PaarSchluessel) + '=' + IntToStr(PaarNummer));
end;

procedure TDataModule2.ErstelleGedcomVorfahrenFamilien(
  const AAuswahl: AnsiString; APaare, AKinder: TStrings;
  APersonGewaehlt: TGedcomPersonAuswahl; APaarNeu: TGedcomPaarAufnahme);
var
  tblEhen: TTable;
  tblPersonen: TTable;
  tblPersonen4: TTable;
  tblVorfahren: TTable;
  tblEhenEpnum: TField;
  tblEhenNummer: TField;
  tblPersonen4Mutter: TField;
  tblPersonen4Nummer: TField;
  tblPersonen4Vater: TField;
  tblPersonenGeschlecht: TField;
  tblPersonenNummer: TField;
  tblVorfahrenLfdn: TField;
  tblVorfahrenNummer: TField;
  nummerRettung: Integer;               {005B42DB [ebp-10] Table1Nummer-Restaurierung}
  paarIndex: Integer;               {005B42D9 [edi] Paar-Zaehler}
  laufNummer: Integer;               {[esi] Table24Lfdn-Zwischenspeicher fuer dsn-Lauf}
  s8: AnsiString;             {005B42D1 [ebp-8] Dedup-Nadel-Liste}
  s0C: AnsiString;            {005B4342 [ebp-0C] Paar-Eintrag (12 Zeichen)}
  s4: AnsiString;             {005B434A [ebp-4] Kinder-Teil ('*'+6stellig)}
  u, v: AnsiString;           {00576EB0-Zwischenwerte (6-stellige Nummern)}
begin
  if FGedcomExportAktiv and (FGedcomExportEhen <> nil) then
    tblEhen := FGedcomExportEhen
  else
    tblEhen := Self.tblEhen;
  if FGedcomExportAktiv and (FGedcomExportPersonen <> nil) then
    tblPersonen := FGedcomExportPersonen
  else
    tblPersonen := Self.tblPersonen;
  if FGedcomExportAktiv and (FGedcomExportPersonen4 <> nil) then
    tblPersonen4 := FGedcomExportPersonen4
  else
    tblPersonen4 := Self.tblPersonen4;
  if FGedcomExportAktiv and (FGedcomExportVorfahren <> nil) then
    tblVorfahren := FGedcomExportVorfahren
  else
    tblVorfahren := Self.tblVorfahren;
  tblEhenEpnum := tblEhen.FieldByName('Epnum');
  tblEhenNummer := tblEhen.FieldByName('Nummer');
  tblPersonen4Mutter := tblPersonen4.FieldByName('Mutter');
  tblPersonen4Nummer := tblPersonen4.FieldByName('Nummer');
  tblPersonen4Vater := tblPersonen4.FieldByName('Vater');
  tblPersonenGeschlecht := tblPersonen.FieldByName('Geschlecht');
  tblPersonenNummer := tblPersonen.FieldByName('Nummer');
  tblVorfahrenLfdn := tblVorfahren.FieldByName('Lfdn');
  tblVorfahrenNummer := tblVorfahren.FieldByName('Nummer');
  { 005B4288: gedausxv - baut APaare (Paar-Eintraege) und
    AKinder (Kinder-Eintraege) fuer den FAMS/FAMC-Export in gedausv.
    Laeufert ueber Table24 ('lfn'), je Paar-Eintrag:
      s0C(12) + s4(7*n Kinder) + paarIndex(6)  =  18+7n Zeichen.
    SEH-Rahmen/Prolog-Teardown (@LStrArrayClr 2F/3) - nicht transkribiert. }

  s8 := '';                                                       {005B42D1..42D4 @LStrClr [ebp-8]}
  paarIndex := 0;                                                       {005B42D9 xor edi,edi}
  nummerRettung := tblPersonenNummer.AsInteger;                      {005B42DB..42E8 [534]+58}
  { Table24.RecordCount - toter Aufruf, Ergebnis ungenutzt }
                                                                {005B42EB..42F5 vtbl+14C}
  tblVorfahren.IndexName := DSIndexLaufnummer;                         {005B42FB..4308}
  tblVorfahren.First;                                      {005B430D..4315}
  tblEhen.IndexName := DSIndexNummer;
  while not tblVorfahren.Eof do                            {005B513D..514C je->005B431F}
  begin
    tblPersonen.FindKey([tblVorfahrenNummer.AsInteger]); {005B431F..433D [5C] FindKey}
    s0C := '';                                                    {005B4342..4345 @LStrClr [ebp-0C]}
    s4 := '';                                                     {005B434A..434D @LStrClr [ebp-4]}
    if tblEhen.FindKey([tblPersonenNummer.AsInteger]) then
    begin
      while not tblEhen.Eof and
        (tblEhenNummer.AsInteger = tblPersonenNummer.AsInteger) do
      begin
        u := Zahl6(tblEhenEpnum.AsInteger);       {005B437C..438C [414]+58}
        if APersonGewaehlt(AAuswahl, u) then             {005B4391..43AE jle->005B4B49}
        begin
          if APaarNeu(s8, tblPersonenNummer.AsInteger,
            tblEhenEpnum.AsInteger) then
          begin
            if UpperCase(tblPersonenGeschlecht.AsString) = 'M' then {005B44B2..44DA jne->005B47FC}
            begin
              {--- 005B44E0 M-Zweig ---}
              laufNummer := tblVorfahrenLfdn.AsInteger;         {005B44E0..44ED [228]+58 -> esi}
              u := Zahl6(tblPersonenNummer.AsInteger); {005B44F1..44FF}
              if APersonGewaehlt(AAuswahl, u) then           {005B4504..4521 jle->005B4570}
              begin
                tblVorfahren.IndexName := DSIndexDatensatz;         {005B4523..4530}
                tblVorfahren.FindKey([tblPersonenNummer.AsInteger]); {005B4535..4556}
                s0C := Zahl6(tblVorfahrenLfdn.AsInteger); {005B455B..456B s0C :=}
              end;
              u := Zahl6(tblEhenEpnum.AsInteger); {005B4570..4580}
              if APersonGewaehlt(AAuswahl, u) then           {005B4585..45A2 jle->005B45FC}
              begin
                tblVorfahren.IndexName := DSIndexDatensatz;         {005B45A4..45B1}
                tblVorfahren.FindKey([tblEhenEpnum.AsInteger]); {005B45B6..45D7}
                v := Zahl6(tblVorfahrenLfdn.AsInteger); {005B45DC..45EC}
                s0C := s0C + v;                                 {005B45F1..45F7 @LStrCat}
              end;
              tblVorfahren.IndexName := DSIndexLaufnummer;           {005B45FC..4609}
              tblVorfahren.FindKey([laufNummer]);               {005B460E..4622}
              tblPersonen4.IndexFieldNames := DSFeldindexVater;    {005B4627..4634 SetIndexFieldNames}
              if tblPersonen4.FindKey([tblPersonenNummer.AsInteger]) then {005B4639..4661 je->005B47A9}
                while tblPersonen4Vater.AsInteger = tblPersonenNummer.AsInteger do {005B4785..47A3 je->005B466C}
                begin
                  u := Zahl6(tblPersonen4Nummer.AsInteger); {005B466C..467C [0A78]+58}
                  if APersonGewaehlt(AAuswahl, u) then       {005B4681..469E jle->005B4767}
                    if tblPersonen4Mutter.AsInteger = tblEhenEpnum.AsInteger then {005B46A4..46C2 jne->005B4767}
                    begin
                      laufNummer := tblVorfahrenLfdn.AsInteger; {005B46C8..46D5}
                      tblVorfahren.IndexName := DSIndexDatensatz;   {005B46D7..46E4}
                      tblVorfahren.FindKey([tblPersonen4Nummer.AsInteger]); {005B46E9..470A}
                      v := Zahl6(tblVorfahrenLfdn.AsInteger); {005B470F..4727}
                      s4 := s4 + '*' + v;                       {005B472C..4737 CatN3}
                      tblVorfahren.IndexName := DSIndexLaufnummer;   {005B473C..4749}
                      tblVorfahren.FindKey([laufNummer]);       {005B474E..4762}
                    end;
                  tblPersonen4.Next;                      {005B4767..476F}
                  if tblPersonen4.Eof then Break;         {005B4774..4783 jne->005B47A9}
                end;
              Inc(paarIndex);                                         {005B47A9}
              u := Zahl6(paarIndex);                             {005B47AA..47B5}
              s0C := s0C + s4 + u;                              {005B47BA..47C5 CatN3}
              APaare.Add(s0C);                           {005B47CA..47D4 vtbl+38}
              AKinder.Add(s4 + u);                        {005B47D7..47F9 Cat3+Add}
            end;
            {--- 005B47FC W-Zweig (sequenziell, kein else) ---}
            if UpperCase(tblPersonenGeschlecht.AsString) = 'W' then {005B47FC..4824 jne->005B4B49}
            begin
              laufNummer := tblVorfahrenLfdn.AsInteger;         {005B482A..4837}
              u := Zahl6(tblPersonenNummer.AsInteger); {005B4839..4849}
              if APersonGewaehlt(AAuswahl, u) then           {005B484E..486B jle->005B48BA}
              begin
                tblVorfahren.IndexName := DSIndexDatensatz;         {005B486D..487A}
                tblVorfahren.FindKey([tblPersonenNummer.AsInteger]); {005B487F..48A0}
                s0C := Zahl6(tblVorfahrenLfdn.AsInteger); {005B48A5..48B5 s0C :=}
              end;
              u := Zahl6(tblEhenEpnum.AsInteger); {005B48BA..48CA}
              if APersonGewaehlt(AAuswahl, u) then           {005B48CF..48EC jle->005B4937}
              begin
                { Original setzt hier KEIN IndexName - Index bleibt von Vorblock ('dsn') }
                tblVorfahren.FindKey([tblEhenEpnum.AsInteger]); {005B48EE..490F}
                v := Zahl6(tblVorfahrenLfdn.AsInteger); {005B4914..4924}
                s0C := v + s0C;                                 {005B4929..4932 Cat3 umgekehrt}
              end;
              tblVorfahren.IndexName := DSIndexLaufnummer;           {005B4937..4944}
              tblVorfahren.FindKey([laufNummer]);               {005B4949..495D}
              tblPersonen4.IndexFieldNames := DSFeldindexMutter;   {005B4962..496F}
              if tblPersonen4.FindKey([tblPersonenNummer.AsInteger]) then {005B4974..499C je->005B4AE4}
                while tblPersonen4Mutter.AsInteger = tblPersonenNummer.AsInteger do {005B4AC0..4ADE je->005B49A7}
                begin
                  u := Zahl6(tblPersonen4Nummer.AsInteger); {005B49A7..49B7}
                  if APersonGewaehlt(AAuswahl, u) then       {005B49BC..49D9 jle->005B4AA2}
                    if tblPersonen4Vater.AsInteger = tblEhenEpnum.AsInteger then {005B49DF..49FD jne->005B4AA2}
                    begin
                      laufNummer := tblVorfahrenLfdn.AsInteger; {005B4A03..4A10}
                      tblVorfahren.IndexName := DSIndexDatensatz;   {005B4A12..4A1F}
                      tblVorfahren.FindKey([tblPersonen4Nummer.AsInteger]); {005B4A24..4A45}
                      v := Zahl6(tblVorfahrenLfdn.AsInteger); {005B4A4A..4A62}
                      s4 := s4 + '*' + v;                       {005B4A67..4A72 CatN3}
                      tblVorfahren.IndexName := DSIndexLaufnummer;   {005B4A77..4A84}
                      tblVorfahren.FindKey([laufNummer]);       {005B4A89..4A9D}
                    end;
                  tblPersonen4.Next;                      {005B4AA2..4AAA}
                  if tblPersonen4.Eof then Break;         {005B4AAF..4ABE jne->005B4AE4}
                end;
              Inc(paarIndex);                                         {005B4AE4}
              u := Zahl6(paarIndex);                             {005B4AE5..4AF3}
              s0C := s0C + s4 + u;                              {005B4AF8..4B06 CatN3}
              APaare.Add(s0C);                           {005B4B0B..4B15}
              AKinder.Add(s4 + u);                        {005B4B18..4B46 Cat3+Add}
          end;
          end;
        end;
        s4 := '';                                                 {005B4B49..4B4C @LStrClr [ebp-4]}
        tblEhen.Next;                                  {005B4B51..4B59}
      end;
    end;
    {--- 005B4B84 zweites Paar (ohne Table5-Partner) ---}
    s4 := '';                                                     {005B4B84..4B87}
    s0C := '';                                                    {005B4B8C..4B8F}
    if UpperCase(tblPersonenGeschlecht.AsString) = 'M' then {005B4B94..4BC8 jne->005B4E5C}
    begin
      tblPersonen4.IndexFieldNames := DSFeldindexVater;              {005B4BCE..4BDB}
      if tblPersonen4.FindKey([tblPersonenNummer.AsInteger]) then {005B4BE0..4C08 je->005B4D50}
        while tblPersonen4Vater.AsInteger = tblPersonenNummer.AsInteger do {005B4D2C..4D4A je->005B4C13}
        begin
          if tblPersonen4Mutter.AsInteger = 0 then          {005B4C13..4C22 jne->005B4D0E}
          begin
            u := Zahl6(tblPersonen4Nummer.AsInteger);  {005B4C28..4C3B}
            if APersonGewaehlt(AAuswahl, u) then               {005B4C40..4C63 jle->005B4D0E}
            begin
              laufNummer := tblVorfahrenLfdn.AsInteger;           {005B4C69..4C76}
              tblVorfahren.IndexName := DSIndexDatensatz;             {005B4C78..4C85}
              tblVorfahren.FindKey([tblPersonen4Nummer.AsInteger]); {005B4C8A..4CAB}
              v := Zahl6(tblVorfahrenLfdn.AsInteger); {005B4CB0..4CCB}
              s4 := s4 + '*' + v;                                 {005B4CD0..4CDE CatN3}
              tblVorfahren.IndexName := DSIndexLaufnummer;             {005B4CE3..4CF0}
              tblVorfahren.FindKey([laufNummer]);                 {005B4CF5..4D09}
            end;
          end;
          tblPersonen4.Next;                                {005B4D0E..4D16}
          if tblPersonen4.Eof then Break;                   {005B4D1B..4D2A jne->005B4D50}
        end;
      if s4 <> '' then                                            {005B4D50..4D54 jbe->005B511F}
      begin
        Inc(paarIndex);                                                 {005B4D5A}
        laufNummer := tblVorfahrenLfdn.AsInteger;                 {005B4D5B..4D68}
        tblVorfahren.IndexName := DSIndexDatensatz;                   {005B4D6A..4D77}
        tblVorfahren.FindKey([tblPersonenNummer.AsInteger]); {005B4D7C..4D9D}
        u := Zahl6(tblVorfahrenLfdn.AsInteger);       {005B4DA2..4DB5}
        v := Zahl6(paarIndex);                                     {005B4DCE..4DD0}
        APaare.Add(u + '000000' + s4 + v);                 {005B4DBA..4DF8 CatN4+Add}
        AKinder.Add(s4 + v);                                {005B4DFB..4E29 Cat3+Add}
        tblVorfahren.IndexName := DSIndexLaufnummer;                   {005B4E2C..4E39}
        tblVorfahren.FindKey([laufNummer]);                       {005B4E3E..4E52}
      end;
    end
    else if UpperCase(tblPersonenGeschlecht.AsString) = 'W' then {005B4E5C..4E90 jne->005B511F}
    begin
      tblPersonen4.IndexFieldNames := DSFeldindexMutter;             {005B4E96..4EA3}
      if tblPersonen4.FindKey([tblPersonenNummer.AsInteger]) then {005B4EA8..4ED0 je->005B5018}
        while tblPersonen4Mutter.AsInteger = tblPersonenNummer.AsInteger do {005B4FF4..5012 je->005B4EDB}
        begin
          if tblPersonen4Vater.AsInteger = 0 then           {005B4EDB..4EEA jne->005B4FD6}
          begin
            u := Zahl6(tblPersonen4Nummer.AsInteger);  {005B4EF0..4F03}
            if APersonGewaehlt(AAuswahl, u) then               {005B4F08..4F2B jle->005B4FD6}
            begin
              laufNummer := tblVorfahrenLfdn.AsInteger;           {005B4F31..4F3E}
              tblVorfahren.IndexName := DSIndexDatensatz;             {005B4F40..4F4D}
              tblVorfahren.FindKey([tblPersonen4Nummer.AsInteger]); {005B4F52..4F73}
              v := Zahl6(tblVorfahrenLfdn.AsInteger); {005B4F78..4F93}
              s4 := s4 + '*' + v;                                 {005B4F98..4FA6 CatN3}
              tblVorfahren.IndexName := DSIndexLaufnummer;             {005B4FAB..4FB8}
              tblVorfahren.FindKey([laufNummer]);                 {005B4FBD..4FD1}
            end;
          end;
          tblPersonen4.Next;                                {005B4FD6..4FDE}
          if tblPersonen4.Eof then Break;                   {005B4FE3..4FF2 jne->005B5018}
        end;
      if s4 <> '' then                                            {005B5018..501C jbe->005B511F}
      begin
        Inc(paarIndex);                                                 {005B5022}
        laufNummer := tblVorfahrenLfdn.AsInteger;                 {005B5023..5030}
        tblVorfahren.IndexName := DSIndexDatensatz;                   {005B5032..503F}
        tblVorfahren.FindKey([tblPersonenNummer.AsInteger]); {005B5044..5065}
        u := Zahl6(tblVorfahrenLfdn.AsInteger);       {005B506F..5082}
        v := Zahl6(paarIndex);                                     {005B5090..5098}
        APaare.Add('000000' + u + s4 + v);                 {005B506A..50C0 CatN4+Add}
        AKinder.Add(s4 + v);                                {005B50C3..50F1 Cat3+Add}
        tblVorfahren.IndexName := DSIndexLaufnummer;                   {005B50F4..5101}
        tblVorfahren.FindKey([laufNummer]);                       {005B5106..511A}
      end;
    end;
    tblVorfahren.Next;                                     {005B511F..5127}
  end;
  {--- 005B5152 Epilog ---}
  tblVorfahren.IndexName := DSIndexDatensatz;                         {005B5152..515F}
  tblPersonen.FindKey([nummerRettung]);                              {005B5164..5178 [5C] FindKey}
  { SEH-Teardown + @LStrArrayClr [ebp-0D4],2F / [ebp-0C],3 - nicht transkribiert }
end;

procedure TDataModule2.PositioniereAdressenExport;
begin
  tblPersonen7.First;
end;

procedure TDataModule2.DurchlaufeAdressenExport(
  AEmpfaenger: TAdressenExportEmpfaenger;
  AFortschritt: TAdressenExportFortschritt);
var
  Satz: Integer;
  Person: TAdressenExportPerson;
begin
  Satz := 1;
  while not tblPersonen7.Eof do
  begin
    if Assigned(AFortschritt) then AFortschritt(Satz);
    if LeseAdressenExportPerson(Person) then AEmpfaenger(Person);
    tblPersonen7.Next;
    Inc(Satz);
  end;
end;

function TDataModule2.LeseAdressenExportPerson(
  out APerson: TAdressenExportPerson): Boolean;
begin
  Result := False;
  if tblPersonen7Lebt.AsString <> 'j' then Exit;
  APerson.Ort := '';
  if tblOrte.FindKey([tblPersonen7Ort.AsString]) then
    APerson.Ort := tblOrteOrt.AsString;
  APerson.Adresse1 := tblPersonen7Adr1.AsString;
  APerson.Adresse2 := tblPersonen7Adr2.AsString;
  APerson.PLZ := tblPersonen7PLZ.AsString;
  APerson.Zusatz := tblPersonen7Adrzus.AsString;
  if APerson.Adresse1 + APerson.Adresse2 + APerson.PLZ +
    APerson.Ort + APerson.Zusatz = '' then Exit;
  APerson.Geschlecht := tblPersonen7Geschlecht.AsString;
  APerson.Vornamen := tblPersonen7Vornamen.AsString;
  APerson.Name := tblPersonen7Name.AsString;
  Result := True;
end;

procedure TDataModule2.BereiteOFBLebensPersonenVor;
begin
  tblPersonen.IndexName := '';
  tblPersonen.First;
end;

procedure TDataModule2.LeseOFBLebensPerson(ANummer: Integer;
  out APerson: TOFBLebensPerson);
begin
  tblPersonen.FindKey([ANummer]);
  APerson.Nummer := tblPersonenNummer.AsInteger;
  APerson.Name := tblPersonenName.AsString;
  APerson.Vornamen := tblPersonenVornamen.AsString;
  APerson.Religion := tblPersonenReligion.AsString;
  APerson.Beruf := tblPersonenBeruf.AsString;
  APerson.Hausname := tblPersonenHausname.AsString;
  APerson.Gebtag := tblPersonenGebtag.AsString;
  APerson.Gebmonat := tblPersonenGebmonat.AsString;
  APerson.Gebjahr := tblPersonenGebjahr.AsString;
  APerson.Gebort := tblPersonenGebort.AsString;
  APerson.Tauftag := tblPersonenTauftag.AsString;
  APerson.Taufmonat := tblPersonenTaufmonat.AsString;
  APerson.Taufjahr := tblPersonenTaufjahr.AsString;
  APerson.Taufort := tblPersonenTaufort.AsString;
  APerson.Taufpat := tblPersonenTaufpat.AsString;
  APerson.Sttag := tblPersonenSttag.AsString;
  APerson.Stmonat := tblPersonenStmonat.AsString;
  APerson.Stjahr := tblPersonenStjahr.AsString;
  APerson.Stort := tblPersonenStort.AsString;
end;

function TDataModule2.LeseOFBVerweis(ANummer: Integer;
  var AAlterIndex: AnsiString; out AVerweis: Integer): Boolean;
begin
  AAlterIndex := tblOFBArbeit.IndexName;
  tblOFBArbeit.IndexName := DSIndexArbeitPerson;
  tblOFBArbeit.First;
  Result := tblOFBArbeit.FindKey([StrToInt(Zahl6(ANummer))]);
  if Result then
    AVerweis := tblOFBArbeitNm.AsInteger;
  tblOFBArbeit.IndexName := AAlterIndex;
end;

procedure TDataModule2.ErgaenzeOFBOrtsverzeichnis(const AOrtsverweise,
  AUeberschrift: AnsiString; AFormatieren: TOFBOrtszeilenFormatierer);
var
  u: AnsiString;
begin
  if Trim(AOrtsverweise) <> '' then                         {00594C32..C49 Trim jbe->00594EC3}
  begin
    tblOrte.Open;                               {00594C4F..C5C [0CC]}
    tblOrte.IndexName := DSIndexOrt;                {00594C61..C73 [5956AC]}
    tblAusgabeZeilen.Append;                             {00594C78..C85 [0E0]}
    tblAusgabeZeilenZeile.AsString := ' ';               {00594C8A..C9E [1E8]+0B0 edx=595458}
    tblAusgabeZeilen.Post;                               {00594CA4..CB3 +248}
    tblAusgabeZeilen.Append;                             {00594CB9..CC6}
    tblAusgabeZeilenZeile.AsString := ' ';               {00594CCB..CDF}
    tblAusgabeZeilen.Post;                               {00594CE5..CF4}
    tblAusgabeZeilen.Append;                             {00594CFA..D07}
    tblAusgabeZeilenZeile.AsString := AUeberschrift; {00594D0C..D20 [5956BC]}
    tblAusgabeZeilen.Post;                               {00594D26..D35}
    tblAusgabeZeilen.Append;                             {00594D3B..D48}
    tblAusgabeZeilenZeile.AsString := ' ';               {00594D4D..D61}
    tblAusgabeZeilen.Post;                               {00594D67..D76}
    tblOrte.First;                              {00594D7C..D89 [0CC]}
    while not tblOrte.Eof do                    {00594D9C jmp->4E95; cond 4E95..4EA9 je->4DA1}
    begin
      u := Zahl6(tblOrte.RecNo);           {00594DA1..DBC vtbl+150 -> [ebp-0B30]}
      if Pos(u, AOrtsverweise) > 0 then                     {00594DC1..DD4 @LStrPos jle->00594E6D}
      begin
        tblAusgabeZeilen.Append;                         {00594DDA..DE7}
        tblAusgabeZeilenZeile.AsString :=                {00594DEC..E38 CatN edx=3}
          AFormatieren(tblOrteAbk.AsString, tblOrteOrt.AsString);                  {[0A44] vtbl+60}
        tblAusgabeZeilen.Post;                           {00594E3D..E67}
      end;
      tblOrte.Next;                             {00594E6D..E7A}
    end;                            {00594E7F..E93 Bottom-Check faellt auf 4E95}
  end;                                {00594EB7 jmp->00594EC3}
end;

procedure TDataModule2.BereiteOFBArbeitsdatenVor(ANurHofnamen,
  AMitLedigen: Boolean);
var
  leseMarke: TBookmark;
  eheIndex: Integer;
  s, u: AnsiString;
begin
  { 0058E9AD: tblOFBArbeit-Nachlauf }
  tblPersonen.IndexName := '';                              {0058E9AD..E9B9 xor edx,edx}
  tblEhen4.IndexName := DSIndexNummer;                          {0058E9BE..E9D0 [5953AC]}
  tblOFBArbeit.IndexName := DSIndexArbeitPerson;                                  {0058E9D5..E9E7 [595418]}
  tblOFBArbeit.First;                                               {0058E9EC..E9F9}
  while not tblOFBArbeit.Eof do                                     {0058E9FE jmp->EEE0 / EEF4 je->EA03}
  begin
    u := tblOFBArbeitProb.AsString;                                 {0058EA03..EA15 [910]+60 [ebp-48]}
    leseMarke := TBookmark(PChar(tblOFBArbeit.Bookmark));                 {0058EA18..EA2D vtbl+150}
    tblPersonen.FindKey([StrToInt(u)]);                     {0058EA30..EA57 ohne Test}
    if tblPersonenVater.AsInteger > 0 then                  {0058EA5C..EA70 jle->EC57 [538]}
    begin
      s := Zahl6(tblPersonenVater.AsInteger);          {0058EA76..EA8E 6-stellig}
      if tblOFBArbeit.FindKey([s]) then                             {0058EA93..EAC5 je->EC57}
        if tblPersonenMutter.AsInteger > 0 then             {0058EACB..EADF jle->EC57 [53C]}
        begin
          s := Zahl6(tblPersonenMutter.AsInteger);     {0058EAE5..EB1C [53C]}
          if Pos(s, tblOFBArbeitEh.AsString) > 0 then               {0058EB21..EB2F jle->EC57}
          begin
            tblPersonen.IndexName := DSIndexMutter;                 {0058EB35..EB44 [595424]}
            if not tblPersonen.FindKey([StrToInt(u)]) then  {0058EB49..EB77 jne->EC57}
              if not tblEhen4.FindKey([StrToInt(u)]) then {0058EB7D..EBAE jne->EC57}
              begin
                tblOFBArbeit.GotoBookmark(leseMarke);                     {0058EBB4..EBC6 vtbl+1A0}
                if not AMitLedigen then                          {0058EBCC..EBD3 jne->EC18}
                begin
                  tblOFBArbeit.Edit;                                {0058EBD5..EBE2}
                  tblOFBArbeitNm.AsInteger := 1;                    {0058EBE7..EBFB +0A8 edx=1}
                  tblOFBArbeit.Post;                                {0058EC01..EC10}
                end
                else
                begin
                  tblOFBArbeit.Edit;                                {0058EC18..EC25}
                  tblOFBArbeitNm.AsInteger := -1;                   {0058EC2A..EC3C or edx,-1}
                  tblOFBArbeit.Post;                                {0058EC42..EC51}
                end;
              end;
          end;
        end;
    end;
    tblPersonen.IndexName := '';                            {0058EC57..EC63 xor edx,edx}
    tblPersonen.FindKey([StrToInt(u)]);                     {0058EC68..EC8F ohne Test}
    if tblPersonenMutter.AsInteger > 0 then                 {0058EC94..ECA8 jle->EE8F [53C]}
    begin
      s := Zahl6(tblPersonenMutter.AsInteger);         {0058ECAE..ECC6 6-stellig}
      if tblOFBArbeit.FindKey([s]) then                             {0058ECCB..ECFD je->EE8F}
        if tblPersonenVater.AsInteger > 0 then              {0058ED03..ED17 jle->EE8F [538]}
          if Pos(IntToStr(tblPersonenVater.AsInteger),      {0058ED1D..ED67 IntToStr-Nadel}
                 tblOFBArbeitEh.AsString) > 0 then
          begin
            tblPersonen.IndexName := DSIndexVater;                 {0058ED6D..ED7C [595430]}
            if not tblPersonen.FindKey([StrToInt(u)]) then  {0058ED81..EDAF jne->EE8F}
              if not tblEhen4.FindKey([StrToInt(u)]) then {0058EDB5..EDE6 jne->EE8F}
              begin
                tblOFBArbeit.GotoBookmark(leseMarke);                     {0058EDEC..EDFE vtbl+1A0}
                if not AMitLedigen then                          {0058EE04..EE0B jne->EE50}
                begin
                  tblOFBArbeit.Edit;                                {0058EE0D..EE1A}
                  tblOFBArbeitNm.AsInteger := 1;                    {0058EE1F..EE33 +0A8 edx=1}
                  tblOFBArbeit.Post;                                {0058EE39..EE48}
                end
                else
                begin
                  tblOFBArbeit.Edit;                                {0058EE50..EE5D}
                  tblOFBArbeitNm.AsInteger := -1;                   {0058EE62..EE74 or edx,-1}
                  tblOFBArbeit.Post;                                {0058EE7A..EE89}
                end;
              end;
          end;
    end;
    tblPersonen.IndexName := '';                            {0058EE8F..EE9B xor edx,edx}
    tblOFBArbeit.GotoBookmark(leseMarke);                                 {0058EEA0..EEB2 vtbl+1A0}
    tblOFBArbeit.Next;                                              {0058EEB8..EEC5}
  end; { 0058EEE0..EEF4: Eof-Kante }
  { 0058EEFA: Delete-Loop #1 — raeumt gvar!=0-Markierungen (Nm=-1) }
  tblOFBArbeit.First;                                               {0058EEFA..EF07}
  while not tblOFBArbeit.Eof do                                     {0058EF0C jmp->EF5F / EF73 je->EF0E}
  begin
    if tblOFBArbeitNm.AsInteger = -1 then                           {0058EF1B..EF21 inc; jne->EF37}
      tblOFBArbeit.Delete                                           {0058EF23..EF30 jmp->EF5F, kein Next}
    else if tblOFBArbeit.Eof then                                   {0058EF37..EF3B jne->EF75}
      Break                                                        {0058EF75 = na-Loop}
    else
      tblOFBArbeit.Next;                                            {0058EF4D..EF5A}
  end;
  { 0058EF75: 'na'-Nummerierung }
  tblOFBArbeit.IndexName := DSIndexArbeitNa;                                   {0058EF75..EF87 [59543C]}
  tblOFBArbeit.First;                                               {0058EF8C..EF99}
  eheIndex := 0;                                                        {0058EF9E xor esi,esi}
  while not tblOFBArbeit.Eof do                                     {0058EFA0 jmp->F0C4 / F0D8 je->EFA5}
  begin
    if tblOFBArbeitNm.AsInteger = 1 then                            {0058EFB2..EFB8 dec; jne->F008}
    begin
      if not ANurHofnamen then                                          {0058EFBA..EFBE jne->F09C}
      begin
        tblOFBArbeit.Edit;                                          {0058EFC4..EFD1}
        tblOFBArbeitNm.AsInteger := -1;                             {0058EFD6..EFE8 or edx,-1}
        tblOFBArbeit.Post;                                          {0058EFEE..EFFD}
      end;
    end
    else
    begin
      Inc(eheIndex);                                                    {0058F008}
      tblOFBArbeit.Edit;                                            {0058F009..F016}
      tblOFBArbeitNm.AsInteger := eheIndex;                              {0058F01B..F02C edx=esi}
      if not ANurHofnamen then                                          {0058F032..F036 jne->F087}
        tblOFBArbeitHei.AsString := Copy(                           {0058F038..F081 LStrCopy}
          tblOFBArbeitIx.AsString, 1, 4);
      tblOFBArbeit.Post;                                            {0058F087..F096}
    end;
    tblOFBArbeit.Next;                                              {0058F09C..F0A9}
  end;
  { 0058F0DE: Delete-Loop #2 — raeumt na-Loop-Markierungen (Nm=-1) }
  tblOFBArbeit.First;                                               {0058F0DE..F0EB}
  while not tblOFBArbeit.Eof do                                     {0058F0F0 jmp->F143 / F157 je->F0F2}
  begin
    if tblOFBArbeitNm.AsInteger = -1 then                           {0058F101..F105 inc; jne->F11B}
      tblOFBArbeit.Delete                                           {0058F107..F114 jmp->F143, kein Next}
    else if tblOFBArbeit.Eof then                                   {0058F11B..F11F jne->F159}
      Break                                                        {0058F159 = Aus-Loop}
    else
      tblOFBArbeit.Next;                                            {0058F131..F13E}
  end;
  { 0058F159: Aus-Copy-Loop — Eltern-Nm -> tblOFBArbeitAus [920] }
  tblPersonen.IndexName := '';                              {0058F159..F165}
  tblEhen4.IndexName := DSIndexNummer;                          {0058F16A..F17C [5953AC]}
  tblOFBArbeit.IndexName := DSIndexArbeitPerson;                                  {0058F181..F193 [595418]}
  tblOFBArbeit.First;                                               {0058F198..F1A5}
  while not tblOFBArbeit.Eof do                                     {0058F1AA jmp->F3E7 / F3FB je->F1AF}
  begin
    u := tblOFBArbeitProb.AsString;                                 {0058F1AF..F1C1 [910]+60 [ebp-48]}
    leseMarke := TBookmark(PChar(tblOFBArbeit.Bookmark));                 {0058F1C4..F1D9 vtbl+150}
    tblPersonen.FindKey([StrToInt(u)]);                     {0058F1DC..F203 ohne Test}
    if tblPersonenVater.AsInteger > 0 then                  {0058F208..F21C jle->F2E8 [538]}
    begin
      s := Zahl6(tblPersonenVater.AsInteger);          {0058F222..F23A 6-stellig}
      if tblOFBArbeit.FindKey([s]) then                             {0058F23F..F271 je->F3BF = skip}
      begin
        eheIndex := tblOFBArbeitNm.AsInteger;                            {0058F277..F289 [90C]+58 -> [ebp-2C]}
        tblOFBArbeit.GotoBookmark(leseMarke);                             {0058F28C..F29E vtbl+1A0}
        tblOFBArbeit.Edit;                                          {0058F2A4..F2B1}
        tblOFBArbeitAus.AsInteger := eheIndex;                           {0058F2B6..F2C8 [920] := Eltern-Nm}
        tblOFBArbeit.Post;                                          {0058F2CE..F2DD}
      end;
    end
    else if tblPersonenMutter.AsInteger > 0 then            {0058F2E8..F2FC jle->F3BF [53C]}
    begin
      s := Zahl6(tblPersonenMutter.AsInteger);         {0058F302..F31A 6-stellig}
      if tblOFBArbeit.FindKey([s]) then                             {0058F31F..F351 je->F3BF = skip}
      begin
        eheIndex := tblOFBArbeitNm.AsInteger;                            {0058F353..F365 [90C]+58 -> [ebp-2C]}
        tblOFBArbeit.GotoBookmark(leseMarke);                             {0058F368..F37A vtbl+1A0}
        tblOFBArbeit.Edit;                                          {0058F380..F38D}
        tblOFBArbeitAus.AsInteger := eheIndex;                           {0058F392..F3A4 [920] := Eltern-Nm}
        tblOFBArbeit.Post;                                          {0058F3AA..F3B9}
      end;
    end;
    tblOFBArbeit.Next;                                              {0058F3BF..F3CC}
  end;
end;

procedure TDataModule2.ErstelleOFBFrauen(APersonPruefen: TOFBPersonPruefung;
  AMitLedigen, ANachVornamen, ANachGeburt, ANachHeirat: Boolean;
  const ARegeln: TOFBArbeitsregeln);
var
  noch, dup: Boolean;
  eheIndex: Integer;
  s, u, u48: AnsiString;
begin
  while not tblPersonen.Eof do                              {0058E996..A7 je->DAAA}
  begin
    if UpperCase(tblPersonenGeschlecht.AsString) = 'W' then  {0058DAAA..E3 [548] jne->E974}
    begin
      if not AMitLedigen then                                     {0058DAE9..F0 jne->DBAF}
      begin
        { W-Knoten (DB6E..DB6C): FindKey Table15; bei Fail Next-Schleife
          mit Pos(Geschlecht,'WwxX') [595408] — Spiegel des M-Knotens;
          Eof-Ausgaenge: DAF8->DBAF (Filter), DB20->DB6E (FindKey). }
        noch := True;
        while noch do
        begin
          if tblEhen3.FindKey([tblPersonenNummer.AsInteger]) then  {0058DB6E..A9 [0E8] 'num'}
            Break;                                                  { -> DBAF }
          tblPersonen.Next;                                  {0058DAF8}
          if tblPersonen.Eof then
            Break;                                                  {0058DB18 jne->DBAF}
          if Pos(tblPersonenGeschlecht.AsString, 'WwxX') <> 0 then  {0058DB42..6C}
            noch := True                                             { -> DB6E }
          else
          begin
            repeat                                                  { DB20/DB42 }
              tblPersonen.Next;                              {0058DB20}
              if tblPersonen.Eof then
              begin
                Break;
              end;
            until Pos(tblPersonenGeschlecht.AsString, 'WwxX') <> 0;  {0058DB42}
            noch := True;                                           { -> DB6E }
          end;
        end;
      end;
      { 0058DBAF: W-Filterblock (Spiegel CFF0) }
      if APersonPruefen then
      begin
        u48 := Zahl6(tblPersonenNummer.AsInteger);      {0058DF98..DFAA [534] -> [ebp-48]}
        if tblEhen4.FindKey(                             {0058DFB2..DFED je->E689}
           [tblPersonenNummer.AsInteger]) then
        begin
          eheIndex := 1;                                                 {0058DFF3 esi:=1}
          while tblEhen4Nummer.AsInteger =              {0058E656..7E je->DFFD / jmp->E974}
                tblPersonenNummer.AsInteger do
          begin
            tblOFBArbeit.IndexName := DSIndexArbeitPerson;                          {0058E00A..E00F [595418]}
            u := Zahl6(tblEhen4Epnum.AsInteger);     {0058E014..E02C [ebp-1BC]}
            if tblOFBArbeit.FindKey([u]) then                        {0058E031..E063 +2C4 je->E10E}
            begin
              dup := True; { 2. FindKey je->E629: skip }
              s := Zahl6(tblEhen4Nummer.AsInteger); {0058E069..E081 [ebp-1C0]}
              if tblOFBArbeit.FindKey([s]) then                      {0058E086..E0B8 je->E629}
                dup := Pos(u, tblOFBArbeitEh.AsString) > 0;           {0058E0BE..E108 jne->E629}
            end
            else
              dup := False; { 1. FindKey-Fail -> E10E Append }
            if not dup then                                          {0058E10E..}
            begin
              BeginneOFBArbeitsEintrag(ANachVornamen,
                ANachGeburt, False, ARegeln.PersonSortieren);
              tblOFBArbeitEh.AsString :=                              {0058E36F..E3DA CatN3 [914]}
                tblOFBArbeitEh.AsString + u + '*';
              if (ANachHeirat) and (eheIndex = 1) then
                SetzeOFBEheSortierwert(True, ARegeln.EheSortieren);
              SetzeOFBHeimatkennung(False, ARegeln.HeimatLesen);
              tblOFBArbeit.Post;                                      {0058E614..E623 +248}
            end;
            tblEhen4.Next;                               {0058E629..E636}
            if tblEhen4.Eof then                         {0058E648..E64F jne->E974}
              Break;
            Inc(eheIndex);                                               {0058E655}
          end;
        end
        else
        begin
          { 0058E689: kein Ehen-Fund (Table18-FindKey fehlgeschlagen) }
          if not AMitLedigen then                                 {0058E689..E690 jne->E6A6}
            tblPersonen.IndexName := DSIndexMutter;                  {0058E692..E6A1 [595424]}
          if tblPersonen.FindKey([StrToInt(u48)]) then       {0058E6A6..E6D4 je->E937}
          begin
            tblPersonen.IndexName := '';                     {0058E6DA..E6E6 xor edx,edx}
            tblPersonen.FindKey([StrToInt(u48)]);            {0058E6EB..E712 ohne Test}
            BeginneOFBArbeitsEintrag(ANachVornamen,
              ANachGeburt, True, ARegeln.PersonSortieren);
            tblOFBArbeit.Post;                                       {0058E922..E931 +248}
          end;
          { 0058E937: zurueckpositionieren — nach Post ODER bei FindKey-Fail }
          tblPersonen.IndexName := '';                       {0058E937..E943 xor edx,edx}
          tblPersonen.FindKey([StrToInt(u48)]);              {0058E948..E96F}
        end;
      end;
    end;
    tblPersonen.Next;                                       {0058E974..7E}
    if tblPersonen.Eof then                                 {0058E98D..94 jne->E9AD}
      Break;
  end;
end;

procedure TDataModule2.ErstelleOFBMaenner(APersonPruefen: TOFBPersonPruefung;
  AMitLedigen, ANachVornamen, ANachGeburt, ANachHeirat: Boolean;
  const ARegeln: TOFBArbeitsregeln);
var
  noch: Boolean;
  eheIndex: Integer;
  u: AnsiString;
begin
  while not tblPersonen.Eof do                              {0058DA45..56 [5C]+0A1 je->CEFD}
  begin
    if UpperCase(tblPersonenGeschlecht.AsString) = 'M' then  {0058CEFD..2A [548] jne->DA23}
    begin
      if not AMitLedigen then                                     {0058CF30..3D jne->CFF0 / jmp->CFAF}
      begin
        { CFAF-Knoten (0058CFAF..FEA): FindKey der aktuellen Person auf
          Table15; bei Fail Table1 vorruecken, bis eine MmxX-Person
          (Pos(Geschlecht,'MmxX')<>0) erreicht ist; Pos-Weg und Eof-
          Ausgaenge laufen auf CFAF (FindKey-Wdh.) oder CFF0 (M-Filter-
          block) zusammen. }
        noch := True;                                               { CFAF-Loop-Control }
        while noch do
        begin
          if tblEhen3.FindKey([tblPersonenNummer.AsInteger]) then  {0058CFAF..FE8 [0E8] 'num'}
            Break;                                                  { found -> 0058CFF0 }
          tblPersonen.Next;                                  {0058CF3F}
          if tblPersonen.Eof then
            Break;                                                  {0058CF58 jne->CFF0}
          if Pos(tblPersonenGeschlecht.AsString, 'MmxX') <> 0 then  {0058CF89..AD 5953D0}
            noch := True                                             { Pos<>0 -> CFAF }
          else
          begin
            repeat                                                  { CF67/CF89 }
              tblPersonen.Next;                              {0058CF67}
              if tblPersonen.Eof then
              begin
                Break;
              end;
            until Pos(tblPersonenGeschlecht.AsString, 'MmxX') <> 0;  {0058CF89 = CF67-Condition}
            noch := True;                                           { Pos<>0 -> CFAF }
          end;
        end;
      end;
      { 0058CFF0: M-Filterblock }
      if APersonPruefen then
      begin
        BeginneOFBArbeitsEintrag(ANachVornamen,
          ANachGeburt, False, ARegeln.PersonSortieren);
        if ANachHeirat then
          SetzeOFBHeimatkennung(True, ARegeln.HeimatLesen);
        if tblEhen4.FindKey(                             {0058D75D..D798 je->D9CB}
           [tblPersonenNummer.AsInteger]) then
        begin
          eheIndex := 1;                                                 {0058D79E esi:=1}
          while tblEhen4Nummer.AsInteger =              {0058D99D..D9C5 je->D7A8}
                tblPersonenNummer.AsInteger do
          begin
            u := Zahl6(tblEhen4Epnum.AsInteger);    {0058D7A8..D7E3 [4CC]}
            tblOFBArbeitEh.AsString :=                               {0058D7E9..D813 CatN3 [914]}
              tblOFBArbeitEh.AsString + u + '*';
            if (ANachHeirat) and (eheIndex = 1) then
              SetzeOFBEheSortierwert(False, ARegeln.EheSortieren);
            tblEhen4.Next;                               {0058D974..D981}
            if tblEhen4.Eof then                         {0058D993 jne->D9CB}
              Break;
            Inc(eheIndex);                                               {0058D99C}
          end;
        end;
        tblOFBArbeitEh.AsString := tblOFBArbeitEh.AsString + '000000*'; {0058D9CB..DA08 5953EC}
        tblOFBArbeit.Post;                                           {0058DA0E..DA1D vtbl+248}
      end;
    end;
    tblPersonen.Next;                                        {0058DA23..32 Tail}
    if tblPersonen.Eof then                                  {0058DA3C..43 jne->DA5C}
      Break;
  end;
end;

procedure TDataModule2.SetzeOFBEheSortierwert(AWeiblich: Boolean;
  AEheSortieren: TOFBEheSortieren);
var
  Ehe: TOFBSortierEhe;
  Wert: AnsiString;
begin
  Ehe.Sajahr := tblEhen4Sajahr.AsString;
  Ehe.Samonat := tblEhen4Samonat.AsString;
  Ehe.Satag := tblEhen4Satag.AsString;
  Ehe.Hjahr := tblEhen4Hjahr.AsString;
  Ehe.Hmonat := tblEhen4Hmonat.AsString;
  Ehe.Htag := tblEhen4Htag.AsString;
  if AEheSortieren(Ehe, AWeiblich, Wert) then
    tblOFBArbeitIx.AsString := Wert;
end;

procedure TDataModule2.SetzeOFBHeimatkennung(AImmerLeeren: Boolean;
  AHeimatLesen: TOFBHeimatLesen);
var
  Wert: AnsiString;
begin
  if AImmerLeeren then tblOFBArbeitHei.AsString := '';
  if AHeimatLesen(tblPersonenKommentar.AsString, Wert) then
    tblOFBArbeitHei.AsString := Wert;
end;

procedure TDataModule2.BeginneOFBArbeitsEintrag(ANachVornamen, ANachGeburt,
  ANurVornamen: Boolean; APersonSortieren: TOFBPersonSortieren);
var
  Person: TOFBSortierPerson;
  Sortierwert: AnsiString;
begin
  tblOFBArbeit.Append;
  tblOFBArbeitNam.AsString := tblPersonenName.AsString;
  Person.Vornamen := tblPersonenVornamen.AsString;
  Person.Gebjahr := tblPersonenGebjahr.AsString;
  Person.Gebmonat := tblPersonenGebmonat.AsString;
  Person.Gebtag := tblPersonenGebtag.AsString;
  Person.Taufjahr := tblPersonenTaufjahr.AsString;
  Person.Taufmonat := tblPersonenTaufmonat.AsString;
  Person.Tauftag := tblPersonenTauftag.AsString;
  if APersonSortieren(Person, ANachVornamen, False, ANurVornamen,
    Sortierwert) then
    tblOFBArbeitIx.AsString := Sortierwert;
  tblOFBArbeitProb.AsString := Zahl6(tblPersonenNummer.AsInteger);
  if APersonSortieren(Person, False, ANachGeburt, ANurVornamen,
    Sortierwert) then
    tblOFBArbeitIx.AsString := Sortierwert;
end;

procedure TDataModule2.LeseOFBFilterPerson(out AName, AHof, AGeburt, ATaufe,
  ATod, ABestattung: AnsiString);
begin
  AName := tblPersonenName.AsString;
  AHof := tblPersonenHausname.AsString;
  AGeburt := tblPersonenGebort.AsString;
  ATaufe := tblPersonenTaufort.AsString;
  ATod := tblPersonenStort.AsString;
  ABestattung := tblPersonenBegort.AsString;
end;

function TDataModule2.PositioniereOFBFilterEhen: Boolean;
begin
  Result := tblEhen4.FindKey([tblPersonenNummer.AsInteger]);
end;

function TDataModule2.LeseOFBFilterEhe(out AStandesamt, AKirche,
  AScheidung: AnsiString): Boolean;
begin
  Result := tblEhen4Nummer.AsInteger = tblPersonenNummer.AsInteger;
  if Result then
  begin
    AStandesamt := tblEhen4Saort.AsString;
    AKirche := tblEhen4Hort.AsString;
    AScheidung := tblEhen4Schort.AsString;
  end;
end;

function TDataModule2.NaechsteOFBFilterEhe: Boolean;
begin
  tblEhen4.Next;
  Result := not tblEhen4.Eof;
end;

function TDataModule2.LeseOFBOrt(const AOrt: AnsiString;
  out AAbkuerzung: AnsiString; out ADatensatz: Integer): Boolean;
begin
  tblOrte.IndexName := DSIndexOrt;
  Result := tblOrte.FindKey([AOrt]);
  if Result then
  begin
    AAbkuerzung := tblOrteAbk.AsString;
    if Trim(AAbkuerzung) <> '' then
      ADatensatz := tblOrte.RecNo
    else
      ADatensatz := 0;
  end;
end;

procedure TDataModule2.BereiteFamilienblattQuellenVor;
begin
  tblGedcomQuellenTitel.Open;
  tblGedcomQuellenTitel.IndexName := DSIndexTitel;
  tblGedcomQuellenTitel.First;
end;

function TDataModule2.SammleOrtsliste(const ANameOderOrt: string;
  AAllePersonen, AOrtsliste: Boolean): TStringList;
var
  liste: TStringList;
begin
  liste := TStringList.Create;
  liste.Sorted := True;
  liste.Duplicates := dupIgnore;

  tblPersonen5.Open;
  tblPersonen5.IndexName := DSIndexNameGeburt;
  tblPersonen5.First;
  tblEhen2.Open;
  tblEhen2.IndexName := DSIndexNummer;

  if AOrtsliste and AAllePersonen then
  begin
    tblOrte.IndexName := DSIndexOrt;
    tblOrte.First;
    while not tblOrte.EOF do
    begin
      liste.Add(tblOrteOrt.AsString);
      tblOrte.Next;
    end;
  end
  else if AOrtsliste then
  begin
    tblPersonen5.IndexName := DSIndexNameGeburt;
    tblPersonen5.FindKey([ANameOderOrt]);
    while True do
    begin
      if tblPersonen5.EOF then
        Break;
      liste.Add(tblPersonen5Gebort.AsString);
      liste.Add(tblPersonen5Taufort.AsString);
      liste.Add(tblPersonen5Stort.AsString);
      liste.Add(tblPersonen5Begort.AsString);
      tblEhen2.First;
      while True do
      begin
        if tblEhen2.EOF then
          Break;
        if tblEhen2Nummer.AsInteger = tblPersonen5Nummer.AsInteger then
        begin
          liste.Add(tblEhen2Hort.AsString);
          liste.Add(tblEhen2Saort.AsString);
          liste.Add(tblEhen2Schort.AsString);
        end;
        tblEhen2.Next;
      end;
      tblPersonen5.Next;
      if tblPersonen5.EOF then
        Break;
      if tblPersonen5Name.AsString <> ANameOderOrt then
        Break;
    end;
  end;

  if not AOrtsliste then
  begin
    while not tblPersonen5.Eof do
    begin
      if AAllePersonen then
      begin
        if Trim(tblPersonen5Name.AsString) <> '' then
          liste.Add(tblPersonen5Name.AsString);
      end
      else if (tblPersonen5Gebort.AsString = ANameOderOrt) or
              (tblPersonen5Taufort.AsString = ANameOderOrt) or
              (tblPersonen5Stort.AsString = ANameOderOrt) or
              (tblPersonen5Begort.AsString = ANameOderOrt) or
              ((Trim(ANameOderOrt) <> '') and
               (Pos(ANameOderOrt, tblPersonen5Lebensort.AsString) > 0)) then
        liste.Add(tblPersonen5Name.AsString);

      tblEhen2.First;
      if not AAllePersonen then
        if tblEhen2.FindKey([tblPersonen5Nummer.AsInteger]) then
          while (not tblEhen2.Eof) and
                (tblEhen2Nummer.AsInteger = tblPersonen5Nummer.AsInteger) do
          begin
            if (tblEhen2Hort.AsString = ANameOderOrt) or
               (tblEhen2Saort.AsString = ANameOderOrt) or
               (tblEhen2Schort.AsString = ANameOderOrt) then
              liste.Add(tblPersonen5Name.AsString);
            tblEhen2.Next;
          end;
      tblPersonen5.Next;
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
  tblAusgabeZeilen.Open;
  tblAusgabeZeilen.Close;
  tblAusgabeZeilen.EmptyTable;
  tblAusgabeZeilen.Open;
  for i := 0 to AOrte.Count - 1 do
  begin
    tblAusgabeZeilen.Append;
    tblAusgabeZeilenZeile.AsString := AOrte[i];
    tblAusgabeZeilen.Post;
  end;
end;

function TDataModule2.PersonenlistenAnzahl: Integer;
begin
  Result := tblPersonen.RecordCount;
end;

function TDataModule2.BerichtZeilenAnzahl: Integer;
begin
  Result := tblAusgabeZeilen.RecordCount;
end;

function TDataModule2.BereitePersonenlistenScanVor: Integer;
begin
  FPersonenlistenAktuelleNummer := tblPersonenNummer.AsInteger;
  Result := FPersonenlistenAktuelleNummer;
  try
    tblAusgabeZeilen.Open;
    tblAusgabeZeilen.Close;
    tblAusgabeZeilen.EmptyTable;
    tblAusgabeZeilen.Open;
    tblPersonen.IndexName := DSIndexNameGeburt;
    tblPersonen7.Open;
    tblPersonen7.Refresh;
    tblPersonen.DisableControls;
    FPersonenlistenTable1ControlsDisabled := True;
    tblEhen.DisableControls;
    FPersonenlistenTable5ControlsDisabled := True;
  except
    SchliessePersonenlistenScan(FPersonenlistenAktuelleNummer);
    raise;
  end;
end;

type
  TPersonenlistenDuplikatDaten = class(TInterfacedObject, IPersonenlistenDuplikatDaten)
  private
    FDaten: TDataModule2;
    FOptionen: TPersonenlistenOptionen;
    FFormatieren: TPersonenlistenOptionenFormatieren;
  public
    constructor Create(ADaten: TDataModule2; AOptionen: TPersonenlistenOptionen;
      AFormatieren: TPersonenlistenOptionenFormatieren);
    function Name: string;
    function Vornamen: string;
    function Nummer: Integer;
    function OptionenText: string;
    procedure BeginneZeile;
    procedure SetzeZeilentext(const AText: string);
    procedure SpeichereZeile;
  end;

constructor TPersonenlistenDuplikatDaten.Create(ADaten: TDataModule2;
  AOptionen: TPersonenlistenOptionen; AFormatieren: TPersonenlistenOptionenFormatieren);
begin
  inherited Create;
  FDaten := ADaten;
  FOptionen := AOptionen;
  FFormatieren := AFormatieren;
end;

function TPersonenlistenDuplikatDaten.Name: string;
begin
  Result := FDaten.tblPersonenName.AsString;
end;

function TPersonenlistenDuplikatDaten.Vornamen: string;
begin
  Result := FDaten.tblPersonenVornamen.AsString;
end;

function TPersonenlistenDuplikatDaten.Nummer: Integer;
begin
  Result := FDaten.tblPersonenNummer.AsInteger;
end;

function TPersonenlistenDuplikatDaten.OptionenText: string;
var
  Werte: TPersonenlistenOptionswerte;
begin
  if ploGeburtsjahr in FOptionen then
    Werte[ploGeburtsjahr] := FDaten.tblPersonenGebjahr.AsString;
  if ploGeburtsort in FOptionen then
    Werte[ploGeburtsort] := FDaten.tblPersonenGebort.AsString;
  if ploTaufjahr in FOptionen then
    Werte[ploTaufjahr] := FDaten.tblPersonenTaufjahr.AsString;
  if ploTaufort in FOptionen then
    Werte[ploTaufort] := FDaten.tblPersonenTaufort.AsString;
  if ploSterbejahr in FOptionen then
    Werte[ploSterbejahr] := FDaten.tblPersonenStjahr.AsString;
  if ploSterbeort in FOptionen then
    Werte[ploSterbeort] := FDaten.tblPersonenStort.AsString;
  if ploBestattungsjahr in FOptionen then
    Werte[ploBestattungsjahr] := FDaten.tblPersonenBegjahr.AsString;
  if ploBestattungsort in FOptionen then
    Werte[ploBestattungsort] := FDaten.tblPersonenBegort.AsString;
  if ploBeruf in FOptionen then
    Werte[ploBeruf] := FDaten.tblPersonenBeruf.AsString;
  if ploIDNR in FOptionen then
    Werte[ploIDNR] := FDaten.tblPersonenIDNR.AsString;
  Result := FFormatieren(Werte, FOptionen);
end;

procedure TPersonenlistenDuplikatDaten.BeginneZeile;
begin
  FDaten.tblAusgabeZeilen.Append;
end;

procedure TPersonenlistenDuplikatDaten.SetzeZeilentext(const AText: string);
begin
  FDaten.tblAusgabeZeilenZeile.AsString := AText;
end;

procedure TPersonenlistenDuplikatDaten.SpeichereZeile;
begin
  FDaten.tblAusgabeZeilen.Post;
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
  laufNummer: Integer;
  DuplikatDaten: IPersonenlistenDuplikatDaten;

  procedure FuegeRasterzeileHinzu(const AName: string; ANummer: Integer);
  begin
    SetLength(ARasterZeilen, Length(ARasterZeilen) + 1);
    ARasterZeilen[High(ARasterZeilen)].Name := AName;
    ARasterZeilen[High(ARasterZeilen)].Nummer := ANummer;
  end;

  procedure FortschrittAktualisieren;
  begin
    if Assigned(AFortschritt) then
      AFortschritt.Fortschritt(laufNummer);
    Inc(laufNummer);
  end;

begin
  if (APersonenlistenArt = plaMehrfachEintraege) and
    not Assigned(AOptionenFormatieren) then
    raise Exception.Create(DMPersonenlistenFormatierungFehlt);
  if (APersonenlistenArt = plaMehrfachEintraege) and
    not Assigned(ADuplikate) then
    raise Exception.Create(DMMehrfacheintraegeVerarbeitungFehlt);
  if (APersonenlistenArt = plaEinzelpersonen) and
    not Assigned(AEinzelpersonFormatieren) then
    raise Exception.Create(DMEinzelpersonenFormatierungFehlt);
  SetLength(ARasterZeilen, 0);
  laufNummer := 1;
  if APersonenlistenArt = plaMehrfachEintraege then
  begin
    ADuplikate.Zuruecksetzen;
    DuplikatDaten := TPersonenlistenDuplikatDaten.Create(Self, AOptionen,
      AOptionenFormatieren);
  end;
  tblPersonen.First;

  if APersonenlistenArt = plaEinzelpersonen then
  begin
    while not tblPersonen.Eof do
    begin
      FortschrittAktualisieren;
      tblPersonen7.IndexName := '';
      if UpperCase(tblPersonenGeschlecht.AsString) = 'M' then
        tblPersonen7.IndexName := DSIndexVater
      else if UpperCase(tblPersonenGeschlecht.AsString) = 'W' then
        tblPersonen7.IndexName := DSIndexMutter;

      { The historic handler re-enabled controls for the relationship check. }
      tblPersonen.EnableControls;
      tblEhen.EnableControls;
      try
        if (tblPersonenVater.AsInteger - 1 < 0) and
           (tblPersonenMutter.AsInteger - 1 < 0) and
           (not tblPersonen7.FindKey([tblPersonenNummer.AsInteger])) and
           (tblEhen.RecordCount = 0) then
        begin
          tblPersonen7.IndexName := '';
          tblPersonen7.FindKey([tblPersonenNummer.AsInteger]);
          if Trim(tblPersonen7Kistat.AsString) = '' then
            FuegeRasterzeileHinzu(AEinzelpersonFormatieren(LeseEinzelpersonenWert),
              tblPersonen7Nummer.AsInteger);
        end;
      finally
        tblPersonen.DisableControls;
        tblEhen.DisableControls;
      end;
      tblPersonen.Next;
    end;
  end
  else
  begin
    while not tblPersonen.Eof do
    begin
      FortschrittAktualisieren;
      try
        ADuplikate.Verarbeite(DuplikatDaten);
      except
        { Die Originalschleife ignoriert fehlerhafte Saetze und faehrt fort. }
      end;
      tblPersonen.Next;
    end;
  end;
end;

function TDataModule2.LeseEinzelpersonenWert(AWert: TEinzelpersonenWert): string;
begin
  case AWert of
    epName: Result := tblPersonen7Name.AsString;
    epVornamen: Result := tblPersonen7Vornamen.AsString;
    epBeruf: Result := tblPersonen7Beruf.AsString;
    epGeburtsjahr: Result := tblPersonen7Gebjahr.AsString;
    epGeburtsort: Result := tblPersonen7Gebort.AsString;
    epGeburtstag: Result := tblPersonen7Gebtag.AsString;
    epGeburtsmonat: Result := tblPersonen7Gebmonat.AsString;
    epTaufjahr: Result := tblPersonen7Taufjahr.AsString;
    epTaufort: Result := tblPersonen7Taufort.AsString;
    epTauftag: Result := tblPersonen7Tauftag.AsString;
    epTaufmonat: Result := tblPersonen7Taufmonat.AsString;
    epSterbejahr: Result := tblPersonen7Stjahr.AsString;
    epSterbeort: Result := tblPersonen7Stort.AsString;
    epSterbetag: Result := tblPersonen7Sttag.AsString;
    epSterbemonat: Result := tblPersonen7Stmonat.AsString;
    epBestattungsjahr: Result := tblPersonen7Begjahr.AsString;
    epBestattungsort: Result := tblPersonen7Begort.AsString;
    epBestattungstag: Result := tblPersonen7Begtag.AsString;
    epBestattungsmonat: Result := tblPersonen7Begmonat.AsString;
  else
    Result := '';
  end;
end;

procedure TDataModule2.SchliessePersonenlistenScan(APersonenNummer: Integer);
begin
  try
    tblPersonen.IndexName := '';
    if APersonenNummer > 0 then
      tblPersonen.FindKey([APersonenNummer]);
  finally
    if FPersonenlistenTable1ControlsDisabled then
    begin
      tblPersonen.EnableControls;
      FPersonenlistenTable1ControlsDisabled := False;
    end;
    if FPersonenlistenTable5ControlsDisabled then
    begin
      tblEhen.EnableControls;
      FPersonenlistenTable5ControlsDisabled := False;
    end;
  end;
end;


procedure TDataModule2.OeffneBerichtsdaten;
begin
  tblAusgabeZeilen.Open;
end;

initialization
  InitializeCriticalSection(GTraceLock);

finalization
  DeleteCriticalSection(GTraceLock);

end.
