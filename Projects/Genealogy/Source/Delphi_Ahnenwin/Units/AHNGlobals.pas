unit AHNGlobals;

{-------------------------------------------------------------------------------
  AHNGlobals - the application-wide global variables of AHNENWIN 5.1.

  The IDR disassembly names these variables g<Adresse>; the names are
  kept verbatim so that every reference stays traceable to the original
  binary. The comment behind each declaration records the type that the
  disassembly shows and the units that use the variable.

  The form instances are deliberately NOT in this unit: they belong to
  the unit that declares the corresponding class, because
  Application.CreateForm needs them by reference.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, DB, DBTables, DBCommon, Controls, Graphics, Forms;

type
  { The chart layout arrays of Unit13 (Phase A). Both grids hold one
    TChartRow per person; every row is $198 = 408 bytes. The 8-byte
    cells are accessed as 4-byte dwords at row-relative byte offsets
    (cell lo = +0, cell hi = +4). Lines with a fixed row index use the
    idiom  [base + index*51*8 + off]  =  [base + index*$198 + off].
    The IDR gvar labels that point *inside* these arrays are mapped to
    (row, dword index) pairs in the comments of the variables below;
    the recon keeps one variable per grid and re-expresses the inner
    offsets arithmetically, exactly as the disassembly does. }
  TChartRow = array[0..101] of Integer; // 408 bytes = $198
  TChartRows = array[0..10000] of TChartRow; // row 0 plus the 10000 original chart rows

  { The person mirror built by TForm13.Vorf_erm1/Nach_erm: one record
    per person, $214 = 532 bytes, Count $13880 = 80000. Pinned fields
    (relative to the record start, base 0061F30C): +0 num (LongInt),
    +4 flag (LongInt), +8 kind (LongInt), +$137 ShortString[28]
    (the Len byte is compared with 'W' = female marker), +$10E and
    +$160 further ShortString[28]; +$204/+206 are word fields of the
    previous record in negative-offset form ([ebx-$A]/[ebx-$8]). }
  TPersonRec = array[0..531] of Byte; // 532 bytes = $214
  TPersonRecs = array[0..79999] of TPersonRec;

  { nachf_neu BFS node grid (base 01044CE8). Every row is $94 = 148
    bytes, 10000 rows; the IDR labels touching this grid map as:
    01044CE8 = dword +$00 (Nummer), 01044CEC = +$04 (Row), 01044CF0 =
    +$08 (Col), 01044CF4 = +$0C (Ref1 = father node), 01044CF8 = +$10
    (Ref2 = mother node), 01044CFC = +$14 (Flag1), 01044D00 = +$18
    (Flag2 = spouse marker), 01044D04 = +$1C (Order), 01044D08/0C =
    +$20/+$24, 01044D10 = +$28 (Flag3), 01044D14 = ShortString Name
    (+$2C, max 50 bytes), 01044D47 = ShortString Partner (+$5F, max
    50 bytes), 01044D7C = start of row 1 (the $94-byte $2710-Schleife
    clears rows 1..10000). Raw Bytes: Row[0..50] = Name ShortString
    (Len byte at 0), Row[51..101] = Partner ShortString. }
  TNachfNode = packed record
    Nummer, Row, Col, Ref1, Ref2, Flag1, Flag2, Order, F20, F24, Flag3: Integer; // $00-$2B
    Raw: array[0..103] of Byte; // $2C: Name ShortString, $5F: Partner ShortString
  end;
  TNachfNodes = array[0..9999] of TNachfNode;
  PNachfNode = ^TNachfNode;

var
  gIntReserve: Integer; //0054F9C4  used by Unit26
  gIntReserve2: Integer; //0055AEC8  used by Unit10
  gIntReserve3: Integer; //0055D720  used by Unit16
  gIntReserve4: Integer; //0055DA64  used by Unit16
  gIntReserve5: Integer; //0055E0FC  used by Unit16
  gIntReserve6: Integer; //005679EC  used by Unit13
  gIntReserve7: Integer; //005679F0  used by Unit13
  gIntReserve8: Integer; //0056A95C  used by Unit13
  gIntReserve9: Integer; //0056EAE8  used by Unit13
  gIntReserve10: Integer; //0056EAEC  used by Unit13
  gIntReserve11: Integer; //00570274  used by Unit13
  gIntReserve12: Integer; //00570C00  used by Unit13
  gIntReserve13: Integer; //005723EC  used by Unit13
  gIntReserve14: Integer; //00572958  used by Unit13
  gIntReserve15: Integer; //00582408  used by Unit3
  gIntReserve16: Integer; //005AF168  used by Unit3
  gIntReserve17: Integer; //005B2120  used by Unit3
  gIntReserve18: Integer; //005B2124  used by Unit3
  gIntReserve19: Integer; //005BBD24  used by Unit3
  gIntReserve20: Integer; //005C5468  used by Unit3
  gIntReserve21: Integer; //005C546C  used by Unit3
  gIntReserve22: Integer; //005CB1D0  used by Unit11
  gIntReserve23: Integer; //005CB208  used by Unit11
  gIntReserve24: Integer; //005CBC40  used by Unit21
  gIntReserve25: Integer; //005CBD60  used by Unit21
  gIntReserve26: Integer; //005CC2D8  used by Unit21
  gIntReserve27: Integer; //005D6558  used by Unit1
  gIntReserve28: Integer; //005D8B08  used by Unit1
  gIntReserve29: Integer; //005D924C  used by Unit1
  gIntReserve30: Integer; //005DF4B8  used by Unit1
  gIntReserve31: Integer; //005DF510  used by Unit1
  gIntReserve32: Integer; //005E2860  used by Unit1
  gIntReserve33: Integer; //005E5318  used by Unit1
  gIntReserve34: Integer; //005E55E8  used by Unit1
  gIntReserve35: Integer; //005E62D0  used by Unit1
  gIntReserve36: Integer; //005E7A10  used by Unit1
  gIntReserve37: Integer; //005EBA68  used by Unit1
  gIntReserve38: Integer; //005EBB54  used by Unit1
  gIntReserve39: Integer; //005EEAF0  used by Unit1
  gIntReserve40: Integer; //005EEB3C  used by Unit1
  gIntReserve41: Integer; //005F02D4  used by Unit1
  gIntReserve42: Integer; //005FC568  used by Unit1
  gIntReserve43: Integer; //006052CC  used by Unit1
  gIntReserve44: Integer; //0060C610  used by Unit1
  gIntReserve45: Integer; //0060E584  used by Unit1
  gIntReserve46: Integer; //00615FC8  used by Unit1
  gIntReserve47: Integer; //00618924  used by Unit1
  gObjReserve: Variant; //0061E858  used by Unit1
  gObjReserve2: TScreen; //0061EC3C  used by Unit1, Unit11, Unit13, Unit16, Unit18, Unit19, Unit20, Unit22, Unit26, Unit27, Unit29, Unit3, Unit33, Unit6, Unit7
  gIntReserve48: Integer; //0061ED68  used by Unit1
  gListBoxText: AnsiString; //0061EFB8  used by Unit14
  gStrReserve: AnsiString; //0061EFBC  used by Unit14
  gListBoxItemIndex: Integer; //0061EFC0  used by Unit14
  gSachZeilenZaehler: Integer; //0061EFCC  used by Unit1, Unit17  (Familienblatt-Zeilenzaehler: inc/add 1 bzw. 3 im Binary)
  gIntWert17: Integer; //0061EFD0  used by Unit1, Unit17
  gIntReserve172: Integer; //0061EFD4  used by Unit17
  gStrTextWert18: AnsiString; //0061EFE0  used by Unit18, Unit27
  gSuchKriterien: AnsiString; //0061EFE4  used by Unit18
  gIntWert26: Integer; //0061F000  used by Unit26
  gIntWert262: Integer; //0061F004  used by Unit26
  gStrTextWert26: AnsiString; //0061F008  used by Unit26, Unit27
  gEheKetten: AnsiString; //0061F014  used by Unit19
  gStrTextWert19: AnsiString; //0061F018  used by Unit19
  gNummernKette: AnsiString; //0061F01C  used by Unit19
  gStartNummerText: AnsiString; //0061F020  used by Unit19
  gGenerationsText: AnsiString; //0061F024  used by Unit19
  gListenTitel: AnsiString; //0061F028  used by Unit1, Unit16, Unit16.Speichernunter1Click, Unit19
  gStrTextWert192: AnsiString; //0061F02C  used by Unit19
  gStrTextWert193: AnsiString; //0061F030  used by Unit19
  gNamensZeile: AnsiString; //0061F034  used by Unit16, Unit19
  gStrWert19: AnsiString; //0061F038  used by Unit19
  gStrReserve2: AnsiString; //0061F03C  used by Unit19
  gSuchKette: AnsiString; //0061F040  used by Unit19
  gAktuellePersonNr: Integer; //0061F044  used by Unit19
  gPersonenZaehler: Integer; //0061F048  used by Unit19, Unit3
  gIntWert19: Integer; //0061F04C  used by Unit19
  gSortierteNamen: TStringList; //0061F050  used by Unit1, Unit16, Unit19
  gSortierteKekZeilen: TStringList; //0061F054  used by Unit1, Unit16, Unit19
  gIntReserve192: Integer; //0061F058  used by Unit19
  gFeldText0: AnsiString; //0061F064  used by Unit32
  gFeldText2: AnsiString; //0061F068  used by Unit32
  gFeldText1: AnsiString; //0061F06C  used by Unit32
  gFeldText3: AnsiString; //0061F070  used by Unit32
  gFeldText4: AnsiString; //0061F074  used by Unit32
  gFeldText5: AnsiString; //0061F078  used by Unit32
  gFeldText6: AnsiString; //0061F07C  used by Unit32
  gFeldText7: AnsiString; //0061F080  used by Unit32
  gFeldText8: AnsiString; //0061F084  used by Unit32
  gFeldText9: AnsiString; //0061F088  used by Unit32
  gFeldText10: AnsiString; //0061F08C  used by Unit32
  gFeldText11: AnsiString; //0061F090  used by Unit32
  gFeldText12: AnsiString; //0061F094  used by Unit32
  gFeldText13: AnsiString; //0061F098  used by Unit32
  gFeldText14: AnsiString; //0061F09C  used by Unit32
  gBildPfad: AnsiString; //0061F0A0  used by Unit1, Unit32
  gStrTextWert1: AnsiString; //0061F0A4  used by Unit1, Unit32
  gSeitenZahl: Integer; //0061F0B8  used by Unit1, Unit16, Unit3
  gListenZaehlerA: Integer; //0061F0BC  used by Unit1, Unit16
  gListenZaehlerB: Integer; //0061F0C0  used by Unit1, Unit16
  gStrTextWert24: AnsiString; //0061F0CC  used by Unit24
  gStrTextWert242: AnsiString; //0061F0D0  used by Unit24
  gListBoxAuswahl: AnsiString; //0061F0EC  used by Unit29, Unit30
  gListBoxIndex: Integer; //0061F0F0  used by Unit29
  gAktivesFormular: TForm; //0061F0FC  used by Unit1
  gChartZeilenHoehe: Integer; //0061F110  used by Unit13
  gChartYAbstand: Integer; //0061F114  used by Unit13 (writes = @ROUND result, reads = dword imul/add: IDR's "Single" label is wrong)
  gChartXAbstand: Integer; //0061F118  used by Unit13 (all list accesses are dword/fild: IDR's "Single" label is wrong)
  gIntWert1: Integer; //0061F11C  used by Unit1, Unit13
  gGrafikSkala: Extended; //0061F120  used by Unit1, Unit13
  gIntReserve49: Integer; //0061F124  used by Unit13
  gIntReserve50: Integer; //0061F128  used by Unit13
  gStrReserve13: TStringList; //0061F12C  used by Unit13
  gStrTextWert13: array[0..50] of AnsiString; //0061F1F0  Unit13.nachf_neu: per-generation AnsiString slots at 0061F1F0+4*n; the IDR label 0061F1F4 = slot 1 (form close finalizes 50 slots from 0061F1F4, nachf_neu clears slots 1..50 and appends child lists of generation edi to slot edi+1 = [edi*4+61F1F4])
  gSuchZaehler: Integer; //0061F2BC  used by Unit12, Unit13
  gIntWert12: Integer; //0061F2C0  used by Unit12, Unit13
  gIntWert122: Integer; //0061F2C4  used by Unit12, Unit13
  gIntWert123: Integer; //0061F2C8  used by Unit12, Unit13
  gIntWert124: Integer; //0061F2CC  used by Unit12, Unit13
  gIntWert125: Integer; //0061F2D0  used by Unit12, Unit13
  gIntWert126: Integer; //0061F2D4  used by Unit12, Unit13
  gIntWert127: Integer; //0061F2D8  used by Unit12
  gIntWert13: Integer; //0061F2DC  used by Unit13
  gStrReserve3: AnsiString; //0061F2E0  used by Unit13
  gStrReserve4: AnsiString; //0061F2E4  used by Unit13
  gStrReserve5: AnsiString; //0061F2E8  used by Unit13
  gStrWert13: AnsiString; //0061F2EC  used by Unit13
  gIntWert132: Integer; //0061F2F0  used by Unit13
  gIntWert133: Integer; //0061F2F4  used by Unit13
  gIntWert134: Integer; //0061F2F8  used by Unit13
  gPersonenSpiegel: TPersonRecs; //0061F30C  person mirror grid, Unit13 (80000 rows of $214)
  gIntReserve51: Integer; //0061F314  used by Unit13
  gObjWert13: TNachfNodes; //01044CE8  nachf_neu BFS node grid (10000 rows of $94; labels 01044CEC/F8/D14/D47/D7C are fields of row 0/1, see TNachfNode comment)
  gIntReserve52: Integer; //011AE038  used by Unit13
  { ancestor-row grid A (base 011AE1C4): fields so far pinned â€”
    row[r]: dword[0] = label 011AE1C4, dword[2] (+8) = label 011AE1CC;
    row (r+1): label 011AE35C = dword[0], 011AE360 = dword[1],
    011AE364 = dword[2]; labels 011AE368/370 sit past that row tail. }
  gChartRasterA: TChartRows; //011AE1C4  chart grid A (10000 x $198), Unit13
  gIntReserve53: Integer; //011AE1C8  used by Unit13
  gIntReserve54: Integer; //011AE1CC  used by Unit13
  gIntReserve55: Integer; //011AE1D0  used by Unit13
  gIntReserve56: Integer; //011AE1D8  used by Unit13
  gIntReserve57: Integer; //011AE1E0  used by Unit13
  gIntReserve58: Integer; //011AE1E4  used by Unit13
  gIntReserve59: Integer; //011AE1E8  used by Unit13
  gIntReserve60: Integer; //011AE1EC  used by Unit13
  gIntReserve61: Integer; //011AE1F0  used by Unit13
  gIntReserve62: Integer; //011AE1F4  used by Unit13
  gIntReserve63: Integer; //011AE1FC  used by Unit13
  gIntReserve64: Integer; //011AE200  used by Unit13
  gIntReserve65: Integer; //011AE204  used by Unit13
  gIntReserve66: Integer; //011AE208  used by Unit13
  gIntReserve67: Integer; //011AE20C  used by Unit13
  gIntReserve68: Integer; //011AE25C  used by Unit13
  gIntReserve69: Integer; //011AE285  used by Unit13
  gStrTextWert132: AnsiString; //011AE2BC  used by Unit13
  gStrTextWert133: AnsiString; //011AE2C0  used by Unit13
  gIntWert14: Integer; //011AE2C4  used by Unit1, Unit13, Unit3
  gChartTextSlots: array[0..24] of AnsiString; //011AE2C8, character lines built by TForm13.zerleg
  gIntReserve71: Integer; //011AE300  used by Unit13
  gIntReserve72: Integer; //011AE302  used by Unit13
  gIntReserve73: Integer; //011AE304  used by Unit13
  gIntReserve74: Integer; //011AE306  used by Unit13
  gIntWert135: Integer; //011AE318  used by Unit13
  gIntWert136: Integer; //011AE31C  used by Unit13
  gIntWert137: Integer; //011AE320  used by Unit13
  gIntWert138: Integer; //011AE324  used by Unit13
  gIntWert139: Integer; //011AE328  used by Unit13 (all list accesses are dword mov/cmp/fild: IDR's "Single" label is wrong)
  gObjTextWert13: TCanvas; //011AE32C  used by Unit13
  gIntWert1310: Integer; //011AE330  used by Unit13
  gIntWert1311: Integer; //011AE334  used by Unit13 (all list accesses are dword/fild: IDR's "Single" label is wrong)
  gIntWert1312: Integer; //011AE338  used by Unit13
  gIntWert1313: Integer; //011AE33C  used by Unit13
  gIntWert1314: Integer; //011AE340  used by Unit13
  gIntWert1315: Integer; //011AE344  used by Unit13
  gIntWert1316: Integer; //011AE348  used by Unit13 (all list accesses are dword/fild: IDR's "Single" label is wrong)
  gNumWert13: Extended; //011AE34C  used by Unit13
  gObjWert132: TBitmap; //011AE358  used by Unit13
  gIntReserve132: Integer; //011AE35C = grid A: label for row (r+1) dword[0]; used by Unit13
  gIntReserve75: Integer; //011AE360 = grid A: label for row (r+1) dword[1]; used by Unit13
  gIntReserve76: Integer; //011AE364 = grid A: label for row (r+1) dword[2]; used by Unit13
  gIntReserve133: Integer; //011AE368  used by Unit13
  gIntReserve77: Integer; //011AE370  used by Unit13
  gIntReserve78: Integer; //011AE378  used by Unit13
  gStrReserve133: TStringList; //015924DC  used by Unit13
  gObjWert133: TChartRows; //015924E4  chart grid C working copy (10000 x $198), Unit13
  { ancestor-row grid B (base 019764C4): fields so far pinned â€”
    row[r]: dword[0] = label 019764C4, dword[1] (+4) = 019764C8,
    dword[5] (+$14) = 019764D8, dword[7] (+$1C) = 019764E0;
    row (r+1): dword[0] = 0197665C, dword[1] (+8) = 01976664,
    dword[3] (+$C) = 01976668, dword[5] (+$14) = 01976670. }
  gChartRasterB: TChartRows; //019764C4  chart grid B (10000 x $198), Unit13
  gIntReserve79: Integer; //019764C8 = grid B: label for row[r] dword[1]; used by Unit13
  gIntReserve80: Integer; //019764CC = grid B: label for row[r] dword[2]; used by Unit13
  gIntReserve81: Integer; //019764D8 = grid B: label for row[r] dword[5]; used by Unit13
  gIntReserve82: Integer; //019764E0 = grid B: label for row[r] dword[7]; used by Unit13
  gIntReserve134: Integer; //0197665C = grid B: label for row (r+1) dword[0]; used by Unit13
  gIntReserve83: Integer; //01976664 = grid B: label for row (r+1) dword[1]; used by Unit13
  gIntReserve84: Integer; //01976668 = grid B: label for row (r+1) dword[3]; used by Unit13
  gIntReserve85: Integer; //01976670 = grid B: label for row (r+1) dword[5]; used by Unit13
  gStrReserve6: TStringList; //01D5A7DC  used by Unit13
  gStrReserve134: TStringList; //0213E95C  used by Unit13
  gArrWert13: array[0..10499] of Integer; //02522AD8  per-person x col, Unit13.nach_erm (equals 02522ADC-4)
  gArrWert132: array[0..10499] of Integer; //0252C718  per-person y col, Unit13.nach_erm (equals 0252C71C-4)
  gIntWert1317: Integer; //0253635C  used by Unit13
  gIntWert1318: Integer; //02536360  used by Unit13
  gIntWert1319: Integer; //02536364  used by Unit13
  gIntWert1320: Integer; //02536368  used by Unit13
  gNumWert132: Extended; //0253636C  used by Unit13
  gIntReserve86: Integer; //02536370  used by Unit13
  gIntReserve87: Integer; //02536374  used by Unit13
  gIntWert1321: Integer; //02536378  used by Unit13
  gIntWert1322: Integer; //0253637C  used by Unit13
  gIntWert1323: Integer; //02536380  used by Unit13
  gIntWert1324: Integer; //02536384  used by Unit13
  gIntWert1325: Integer; //02536388  used by Unit13
  gStrListAuswahl28: AnsiString; //0253639C  used by Unit28, Unit34
  gIntListIndex28: Integer; //025363A0  used by Unit28
  gStrListIndex36: AnsiString; //025363B4  used by Unit36, Unit37
  gIntListIndex36: Integer; //025363B8  used by Unit36
  gStrListIndex39: AnsiString; //025363CC  used by Unit39, Unit40
  gIntListIndex39: Integer; //025363D0  used by Unit39
  gIntReserve310: Integer; //025363DC  used by Unit3
  gIntWert24: Integer; //025363E0  used by Unit24, Unit3
  gIntWert242: Integer; //025363E4  used by Unit24, Unit3
  gIntWert243: Integer; //025363E8  used by Unit24, Unit3
  gIntWert244: Integer; //025363EC  used by Unit24, Unit3
  gIntWert245: Integer; //025363F0  used by Unit24, Unit3
  gIntWert246: Integer; //025363F4  used by Unit24, Unit3
  gIntWert247: Integer; //025363F8  used by Unit24, Unit3
  gIntWert248: Integer; //025363FC  used by Unit24, Unit3
  gIntWert249: Integer; //02536400  used by Unit24, Unit3
  gIntWert2410: Integer; //02536404  used by Unit24, Unit3
  gIntWert2411: Integer; //02536408  used by Unit24
  gIntWert2412: Integer; //0253640C  used by Unit24
  gIntWert2413: Integer; //02536410  used by Unit24, Unit3
  gIntWert2414: Integer; //02536414  used by Unit24, Unit3
  gIntWert2415: Integer; //02536418  used by Unit24, Unit3
  gIntWert2416: Integer; //0253641C  used by Unit24, Unit3
  gIntWert2417: Integer; //02536420  used by Unit24, Unit3
  gIntWert2418: Integer; //02536424  used by Unit24, Unit3
  gStrReserve7: AnsiString; //02536428  used by Unit3
  gStrReserve8: AnsiString; //0253642C  used by Unit3
  gStrTextWert3: AnsiString; //02536430  used by Unit3
  gStrWert192: AnsiString; //02536434  used by Unit19, Unit3
  gStrWert16: AnsiString; //02536438  used by Unit16, Unit16.Speichernunter1Click, Unit3
  gStrTextWert32: AnsiString; //0253643C  used by Unit3
  gStrWert162: TStringList; //02536440  used by Unit16, Unit3
  gStrWert163: TStringList; //02536444  used by Unit16, Unit3
  gStrSortierListe3: TStringList; //02536448  used by Unit3
  gStrSortierListe32: TStringList; //0253644C  used by Unit3
  gStrReserve9: AnsiString; //02536450  used by Unit3
  gStrWert3: AnsiString; //02536454  used by Unit3
  gObjReserve3: Text; //02536458  used by Unit3
  gStrTextWert33: AnsiString; //02536624  used by Unit3
  gStrTextWert34: AnsiString; //02536628  used by Unit3
  gStrTextWert35: AnsiString; //0253662C  used by Unit3
  gStrTextWert36: AnsiString; //02536630  used by Unit3
  gStrReserve10: AnsiString; //02536634  used by Unit3
  gStrReserve11: AnsiString; //02536638  used by Unit3
  gIntWert3: Integer; //0253663C  used by Unit3
  gIntWert32: Integer; //02536640  used by Unit3
  gNumWert3: Single; //02536644  used by Unit3
  gIntWert33: Integer; //02536648  used by Unit3
  gIntWert34: Integer; //0253664C  used by Unit3
  gIntWert35: Integer; //02536650  used by Unit3
  gIntWert36: Integer; //02536654  used by Unit3
  gIntWert37: Integer; //02536658  used by Unit3
  gStrTextWert37: AnsiString; //0253665C  used by Unit3
  gStrTextWert38: AnsiString; //02536660  used by Unit3
  gStrTextWert39: AnsiString; //02536664  used by Unit3
  gNumWert32: Single; //02536668  used by Unit3
  gNumWert33: Single; //0253666C  used by Unit3
  gObjReserve32: Text; //02536670  used by Unit3
  gIntWert38: Integer; //0253683C  used by Unit3
  gIntWert39: Integer; //02536840  used by Unit3
  gIntWert310: Integer; //02536844  used by Unit3
  gStrTextWert310: AnsiString; //02536848  used by Unit3
  gStrTextWert311: AnsiString; //0253684C  used by Unit3
  gStrTextWert312: AnsiString; //02536850  used by Unit3
  gStrTextWert313: AnsiString; //02536854  used by Unit3
  gStrTextWert314: AnsiString; //02536858  used by Unit3
  gStrTextWert315: AnsiString; //0253685C  used by Unit3
  gObjTextWert3: TTable; //02536860  used by Unit3
  gIntWert311: Integer; //02536864  used by Unit3
  gIntWert312: Integer; //02536868  used by Unit3
  gIntWert15: Integer; //0253686C  used by Unit1, Unit3
  gStrWert32: AnsiString; //02536870  used by Unit3
  gIntWert9: Integer; //02536884  used by Unit9
  gIntWert92: Integer; //02536888  used by Unit9
  gObjWert11: TCanvas; //02536894  used by Unit11
  gNumWert11: Double; //02536898  used by Unit11
  gIntWert11: Integer; //0253689C  used by Unit11
  gNumWert112: Single; //025368A0  used by Unit11
  gNumWert113: Single; //025368A4  used by Unit11
  gIntWert112: Integer; //025368A8  used by Unit11
  gStrWert11: AnsiString; //025368AC  used by Unit11
  gIntWert113: Integer; //025368B0  used by Unit11
  gIntWert114: Integer; //025368B4  used by Unit11
  gIntWert115: Integer; //025368B8  used by Unit11
  gIntWert116: Integer; //025368BC  used by Unit11
  gIntWert117: Integer; //025368C0  used by Unit11
  gIntWert118: Integer; //025368C4  used by Unit11
  gIntWert6: Integer; //025368E8  used by Unit6
  gIntWert16: Integer; //0253690C  used by Unit1
  gIntWert18: Integer; //02536910  used by Unit1
  gIntWert110: Integer; //02536914  used by Unit1
  gIntWert111: Integer; //02536918  used by Unit1
  gObjWert1: TDateTime; //0253691C  used by Unit1, Unit9
  gObjWert12: TDateTime; //02536924  used by Unit1, Unit9
  gModus: AnsiString; //0253692C  used by Unit1, Unit10, Unit12, Unit13, Unit16, Unit16.Speichernunter1Click, Unit17, Unit19, Unit3
  gStrWert1: AnsiString; //02536930  used by Unit1, Unit16, Unit16.Speichernunter1Click, Unit17, Unit22
  gUntertitel: AnsiString; //02536934  used by Unit1, Unit16, Unit16.Speichernunter1Click, Unit17, Unit19, Unit22
  gStrReserve12: AnsiString; //02536938  used by Unit1
  gStrWert18: AnsiString; //0253693C  used by Unit1, Unit18
  gIntWert119: Integer; //02536940  used by Unit1, Unit3
  gIntWert120: Integer; //02536944  used by Unit1, Unit3
  gIntWert121: Integer; //02536948  used by Unit1, Unit12
  gIntWert128: Integer; //0253694C  used by Unit1, Unit26
  gStrReserve14: AnsiString; //02536950  used by Unit1
  gStrReserve15: AnsiString; //02536954  used by Unit1
  gStrTextWert12: AnsiString; //02536958  used by Unit1
  gStrTextWert14: AnsiString; //0253695C  used by Unit1
  gHtmlDatei: TTextRec; //02536960  used by Unit1
  gIntWert129: Byte; //02536B2C  used by Unit1
  gStrWert12: AnsiString; //02536B30  used by Unit1
  gStrWert14: AnsiString; //02536B34  used by Unit1
  gStrTextWert15: AnsiString; //02536B38  used by Unit1
  gStrTextWert16: AnsiString; //02536B3C  used by Unit1
  gStrTextWert17: AnsiString; //02536B40  used by Unit1
  gStrTextWert110: AnsiString; //02536B44  used by Unit1
  gStrTextWert111: AnsiString; //02536B48  used by Unit1
  gStrTextWert112: AnsiString; //02536B4C  used by Unit1
  gStrTextWert113: AnsiString; //02536B50  used by Unit1, Unit24
  gIntWert130: Integer; //02536B54  used by Unit1
  gStrTextWert114: AnsiString; //02536B58  used by Unit1, Unit32
  gStrTextWert115: AnsiString; //02536B5C  used by Unit1
  gStrTextWert116: AnsiString; //02536B60  used by Unit1
  gIntWert131: Integer; //02536B64  used by Unit1
  gIntWert140: Integer; //02536B68  used by Unit1, Unit35
  gIntWert141: Integer; //02536B6C  used by Unit1, Unit35
  gIntWert142: Integer; //02536B70  used by Unit1, Unit35
  gIntWert143: Integer; //02536B74  used by Unit1, Unit35
  gIntWert144: Integer; //02536B78  used by Unit1, Unit35
  gIntWert145: Integer; //02536B7C  used by Unit1, Unit35
  gIntWert146: Integer; //02536B80  used by Unit1, Unit35
  gIntWert147: Integer; //02536B84  used by Unit1, Unit35
  gIntWert148: Integer; //02536B88  used by Unit1, Unit35
  gIntWert149: Integer; //02536B8C  used by Unit1, Unit35
  gIntWert150: Integer; //02536B90  used by Unit1, Unit35
  gIntWert1326: Integer; //02536B94  used by Unit13
  gStrTextWert117: AnsiString; //02536B98  used by Unit1, Unit35
  gDatenPfad: AnsiString; //02536B9C  used by Unit1, Unit10, Unit13, Unit3, Unit32
  gJahresFilter: Integer; //02536BA0  used by Unit1, Unit10, Unit11, Unit13, Unit16, Unit18, Unit19, Unit26, Unit3
  gIntWert151: Integer; //02536BA4  used by Unit1
  gIntWert152: Integer; //02536BA8  used by Unit1, Unit11
  gIntWert153: Integer; //02536BAC  used by Unit1, Unit11
  gObjWert14: TFileStream; //02536BB0  used by Unit1
  gStrWert15: string[50]; //02536BB4  used by Unit1

{ Flat dword accessors for chart grid A (gChartRasterA). Every
  disassembly term  [esi + T*8 + K]  with  esi = 011AE35C = base + $198
  translates to the flat dword index  2*T + 102 + (K div 4)  of the
  grid. Used by the Unit13 Phase-B walkers (sub_00568C9C etc.). }
function ChartAFlat(I: Integer): Integer;
procedure SetChartAFlat(I, AValue: Integer);
function ChartBFlat(I: Integer): Integer;
procedure SetChartBFlat(I, AValue: Integer);

{ AnsiString-pointer slot accessors for the same flat dword space.
  LStrClr/LStrAsg in the listing operate directly on 4-byte string
  pointer slots inside grid A (e.g. [ebx*8+11AE1D0],
  [esi+eax*8-150]). }
function ChartAAnsi(I: Integer): PAnsiString;
function ChartSlotAnsi(I: Integer): PAnsiString; // 011AE2C8 + 4*I
function ChartBAnsi(I: Integer): PAnsiString;
{ ShortString fields live at raw byte offsets inside the 408-byte
  chart rows (they are NOT aligned dwords). Blocks seen: offset 152
  (ShortString, ID), 193 (ShortString[40], 'M'/'W' flag), 322
  (ShortString[50], photo filename). }
function ChartAShort(Row, Ofs: Integer): PShortString;
function ChartBShort(Row, Ofs: Integer): PShortString;
function AncestorNum(Row: Integer): Integer;
procedure SetAncestorNum(Row, AValue: Integer);
function AncestorRec(Row: Integer): PByte;

{ Refaktor-Helfer: der Jahresfilter wird in vielen Methoden identisch
  aufgebaut (Table1/Table9/Table17). }
function jahrFilterText(jahr: Integer): AnsiString;

implementation

function jahrFilterText(jahr: Integer): AnsiString;
begin
  Result := 'gebjahr<=' + IntToStr(jahr) + ' and taufjahr<=' + IntToStr(jahr);
end;

function ChartAFlat(I: Integer): Integer;
begin
  Result := PInteger(PChar(@gChartRasterA) + 4 * I)^;
end;

procedure SetChartAFlat(I, AValue: Integer);
begin
  PInteger(PChar(@gChartRasterA) + 4 * I)^ := AValue;
end;

{ Grid B equivalents: a term  [T*8 + 19764C4]  translates to the flat
  dword index 2*T of gChartRasterB. }
function ChartBFlat(I: Integer): Integer;
begin
  Result := PInteger(PChar(@gChartRasterB) + 4 * I)^;
end;

procedure SetChartBFlat(I, AValue: Integer);
begin
  PInteger(PChar(@gChartRasterB) + 4 * I)^ := AValue;
end;

function ChartAAnsi(I: Integer): PAnsiString;
begin
  Result := PAnsiString(PChar(@gChartRasterA) + 4 * I);
end;

function ChartSlotAnsi(I: Integer): PAnsiString;
begin
  Result := @gChartTextSlots[I];
end;

function ChartBAnsi(I: Integer): PAnsiString;
begin
  Result := PAnsiString(PChar(@gChartRasterB) + 4 * I);
end;

function ChartAShort(Row, Ofs: Integer): PShortString;
begin
  Result := PShortString(PChar(@gChartRasterA) + 408 * Row + Ofs);
end;

function ChartBShort(Row, Ofs: Integer): PShortString;
begin
  Result := PShortString(PChar(@gChartRasterB) + 408 * Row + Ofs);
end;

function AncestorNum(Row: Integer): Integer;
begin
  { Vorf_erm1-Nodes: Nummer (dword +0) der Zeile Row (1..80000); die
    Zeile r hat die Bytebasis 61F30C + $214*(r-1). }
  Result := PInteger(PChar(@gPersonenSpiegel) + $214 * (Row - 1))^;
end;

procedure SetAncestorNum(Row, AValue: Integer);
begin
  PInteger(PChar(@gPersonenSpiegel) + $214 * (Row - 1))^ := AValue;
end;

function AncestorRec(Row: Integer): PByte;
begin
  { Vorf_erm1/Nach_erm: TPersonRec-Zeilen der Spiegelbasis
    0061F30C; Zeile r hat die Bytebasis 61F30C + $214*(r-1). }
  Result := PByte(PChar(@gPersonenSpiegel) + $214 * (Row - 1));
end;

end.
