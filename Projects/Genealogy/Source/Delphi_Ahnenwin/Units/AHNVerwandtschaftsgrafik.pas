unit AHNVerwandtschaftsgrafik;

{-------------------------------------------------------------------------------
  AHNVerwandtschaftsgrafik (formerly Unit13) - TForm13, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit13.pas and the original resource
  Source\Projects_AhnenWin\Form13.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, StrUtils, Classes, ExtCtrls, Buttons, Dialogs, StdCtrls, WPPDFR1, WPPDFR2, WPPDFPRP, Forms, Controls, Grids, DB, Graphics, AHNDialogDienst;

type
  TForm13 = class(TForm)
  published
    panSteuerung: TPanel; //2F0
    sbtZoomWeniger: TSpeedButton; //2F4
    sbtZoomAlle: TSpeedButton; //2F8
    sbtBoxWeniger: TSpeedButton; //2FC
    dlgDrucken: TPrintDialog; //300
    lblZoom: TLabel; //304
    btnSymmetrie: TButton; //308
    dlgSchrift: TFontDialog; //30C
    sbtBoxMehr: TSpeedButton; //310
    btnNachRechts: TButton; //314
    btnNachLinks: TButton; //318
    btnJPG: TButton; //31C
    dlgSpeichern: TSaveDialog; //320
    dlgDruckerEinstellung: TPrinterSetupDialog; //324
    sbtZoomMehr: TSpeedButton; //328
    btnLinksKlein: TButton; //32C
    btnRechtsKlein: TButton; //330
    lblBoxbreite: TLabel; //334
    pntGrafik: TPaintBox; //338
    scrVertikal: TScrollBar; //33C
    scrHorizontal: TScrollBar; //340
    memNotizen: TMemo; //344
    btnLinksGross: TButton; //348
    btnRechtsGross: TButton; //34C
    lblLinienbreite: TLabel; //350
    pdfDrucker: TWPPDFPrinter; //354
    sbtPDF: TSpeedButton; //358
    pdfEigenschaften: TWPPDFProperties; //35C
    procedure sub_0056CAD4; //0056CAD4
    procedure nr2; //0056CB30
    procedure nz1(ACanvas: TCanvas); //0056D6B4, ACanvas in EDX
    procedure nz2(ACanvas: TCanvas); //0056EB10, ACanvas in EDX
    procedure schieb_vm; //0056862C
    procedure schieb_vm1; //00568528
    procedure scrVertikalChange(Sender: TObject); //00572484
    procedure scrHorizontalChange(Sender: TObject); //00572490
    procedure nr1; //0056C0D4
    procedure Nach_erm; //0056A970
    procedure kek_ord; //005686F0
    procedure Proband1Click(ARoot, AOther: Integer); //005729E4, Register code; original pushes Sender additionally
    procedure btnLinksGrossClick(Sender: TObject); //00573120
    procedure vorf_erm2(ARoot, AOther: Integer); //00572A78
    procedure sbtPDFClick(Sender: TObject); //00573450
    procedure sam2(AOther: Integer); //00572D98, AOther in EDX
    procedure Symm; //00568834
    procedure kek_ord_2; //00568774
    procedure Verwandtschaft1Click(Sender: TObject); //0057249C
    procedure btnRechtsGrossClick(Sender: TObject); //005730D4
    procedure Vorf_erm1(AGens, AShift: Integer); //00563CF8, AGens in EDX, AShift in ECX
    procedure memein(AValue: Integer); //00566220, AValue in EDX
    procedure zerleg(AVal1: Integer; AVal2: Integer; ACanvas: TCanvas); //005675D8, IDR lists a function; result unused at 0056932E
    procedure FormCreate(Sender: TObject); //00570740
    procedure Vorf_erm; //00567A30
    procedure btnSymmetrieClick(Sender: TObject); //005707C0
    procedure btnNachRechtsClick(Sender: TObject); //00570838
    procedure sbtBoxMehrClick(Sender: TObject); //0057082C
    procedure FormShow(Sender: TObject); //00570294
    procedure UpDown1Click; //005661E8
    procedure sbtBoxWenigerClick(Sender: TObject); //005704A8
    procedure FormClose(sender:tobject;var action:tcloseaction); //00570728
    procedure sbtZoomAlleClick(Sender: TObject); //00570694
    procedure btnNachLinksClick(Sender: TObject); //00570854
    procedure vr1; //00570D1C
    procedure sbtZoomMehrClick(Sender: TObject); //00572478
    procedure vz1(AValue: TCanvas); //005711D4, AValue in EDX
    procedure vz2(AValue: TCanvas); //00569504, AValue in EDX
    procedure Vr2; //0056904C
    procedure nachf_neu(AGen: Integer); //00564668, AGen in EDX
    procedure btnJPGClick(Sender: TObject); //00570890
    procedure pntGrafikPaint(Sender:TObject); //00570C14
    procedure btnRechtsKleinClick(Sender: TObject); //00572448
    procedure btnLinksKleinClick(Sender: TObject); //00572404
  private
    FGrafikBereit: Boolean;
  end;

var
  Form13: TForm13;

implementation

uses
  AHNGrafikoptionen, AHNDatenmodul, AHNGlobals, AHNHelpers, AHNViewModel, AHNVerwandtschaftsgrafikVM, Math, Printers, jpeg, Types, AHNHauptfenster;
{$R ..\Forms\Verwandtschaftsgrafik.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure sub_005637C4(AValue: Integer; var AResult: AnsiString);
var
  s: AnsiString;
begin
  { Formats the number to 6 digits, zero padded from the right. }
  s := '000000' + IntToStr(AValue);
  AResult := Copy(s, Length(s) - 5, 6);
end;

procedure sub_00563868(AIn: AnsiString; var AOut: AnsiString);
var
  i: Integer;
  c: AnsiChar;
begin
  { Uppercases AIn character by character; the German umlauts
    (which UpperCase does not handle) are mapped manually to
    their respective uppercase form first. }
  AOut := '';
  for i := 1 to Length(AIn) do
  begin
    c := AnsiChar(AIn[i]);
    if c = #$E4 then
      AOut := AOut + #$C4
    else
    begin
      if c = #$F6 then
        AOut := AOut + #$D6
      else
      begin
        if c = #$FC then
          AOut := AOut + #$DC
        else
          AOut := AOut + UpperCase(AnsiString(c));
      end;
    end;
  end;
end;

procedure sub_00563A0C(AIn: AnsiString; var AErgebnis: AnsiString);
var
  s: AnsiString;
  i: Integer;
begin
  { Normalizes a date/comment entry: the prefixes ("..", "HK ", "vor...",
    "nach...") are evaluated, then leading dots and blanks are removed
    and the remaining dots are stripped. }
  AErgebnis := AIn;
  s := AIn;
  if Trim(s) = '..' then
  begin
    AErgebnis := '';
    exit;
  end;
  if Copy(s, 1, 2) = 'HK' then
  begin
    AErgebnis := 'HK ' + Copy(s, 4, 7);
    exit;
  end;
  if Pos('vo.r', s) > 0 then
  begin
    AErgebnis := Copy(s, 1, 2) + Copy(s, 4, 1) + ' ' + RightStr(s, 4);
    exit;
  end;
  if Pos('na.ch', s) > 0 then
  begin
    AErgebnis := Copy(s, 1, 2) + Copy(s, 4, 2) + ' ' + RightStr(s, 4);
    exit;
  end;
  if Trim(s) = '' then
    exit;
  AErgebnis := '';
  while (Length(s) > 0) and ((s[1] = '.') or (s[1] = ' ')) do
    s := Copy(s, 2, 9);
  AErgebnis := s;
  if (Length(s) > 0) and (s[1] > '9') then
  begin
    AErgebnis := '';
    for i := 1 to Length(s) do
      if s[i] <> '.' then
        AErgebnis := AErgebnis + s[i];
    if Length(AErgebnis) > 0 then
      for i := 1 to Length(AErgebnis) do
        if AErgebnis[i] < ':' then
        begin
          Insert(' ', AErgebnis, i);
          break;
        end;
  end;
end;

procedure sub_0056897C(AValue: Integer);
var
  generationenAnzahl, durchlaeufe, generation, zeilenIndex, zielSpalte, nachbarWert, differenz: Integer;
begin
  { 0056897C: generationenAnzahl-passed normalizer on the grid-A "hi dword" pair
    (offsets -194/-184/+4 like sub_00568C9C), but comparing with
    jge/jle and running generationenAnzahl full durchlaeufe over the level loop. The
    propagation condition compares the level dword with generation+1. }
  generationenAnzahl := AValue;
  if generationenAnzahl <= 0 then
    exit;
  durchlaeufe := generationenAnzahl;                                   //0056898B-96
  while durchlaeufe > 0 do
  begin
    generation := generationenAnzahl - 1;                                //0056899A-A0
    while generation > 1 do
    begin
      zeilenIndex := TForm13ViewModel.PowerIndex(generation);         //005689A7-CA
      while ChartAFlat(102 * zeilenIndex + 1) = 0 do     //005689CF-DD skipper
        Inc(zeilenIndex);
      repeat                                     //00568AD7-E2
        if ChartAFlat(102 * zeilenIndex + 5) = generation then  //00568AD8-E2
        begin
          if ChartAFlat(132 * zeilenIndex + 1) > 0 then  //005689E4-F3
          begin
            nachbarWert := ChartAFlat(132 * zeilenIndex + 1);    //005689F5-FC
            if nachbarWert < ChartAFlat(102 * zeilenIndex + 1) then        //00568A03-A6 jge
            begin
              differenz := ChartAFlat(102 * zeilenIndex + 1) - nachbarWert;    //00568A10-A28
              SetChartAFlat(132 * zeilenIndex + 1,
                ChartAFlat(102 * zeilenIndex + 1));              //00568A2C-A3B
              zielSpalte := 2 * zeilenIndex + 1;                        //00568A2C-A30
              while ChartAFlat(66 * zielSpalte + 5) = generation + 1 do  //00568A5A-69
              begin
                if ChartAFlat(66 * zielSpalte + 1) > 0 then     //00568A44-4C
                  SetChartAFlat(66 * zielSpalte + 1,
                    ChartAFlat(66 * zielSpalte + 1) + differenz);   //00568A4E-52
                Inc(zielSpalte);                                //00568A59
              end;
            end;
          end
          else if ChartAFlat(132 * zeilenIndex + 103) > 0 then   //00568A6D-72
          begin
            nachbarWert := ChartAFlat(102 * zeilenIndex + 1);            //00568A74
            if nachbarWert > ChartAFlat(132 * zeilenIndex + 102) then    //00568A7B-7E jle
            begin
              differenz := nachbarWert - ChartAFlat(132 * zeilenIndex + 103); //00568A80-95
              SetChartAFlat(132 * zeilenIndex + 103, nachbarWert);       //00568A99-AAA
              zielSpalte := 2 * zeilenIndex + 2;                        //00568A99-A9D
              while ChartAFlat(66 * zielSpalte + 5) = generation + 1 do  //00568AC6-D5
              begin
                if ChartAFlat(66 * zielSpalte + 1) > 0 then     //00568AB0-B8
                  SetChartAFlat(66 * zielSpalte + 1,
                    ChartAFlat(66 * zielSpalte + 1) + differenz);   //00568ABA-BE
                Inc(zielSpalte);                                //00568AC5
              end;
            end;
          end;
          Inc(zeilenIndex);                                      //00568AD7
        end
        else
        begin
          Dec(generation);                                      //00568AE8
          Break;                                         //00568AE9-EC / AF2
        end;
      until False;
    end;
    Dec(durchlaeufe);                                         //00568AF2-F6
  end;
end;

procedure sub_00568B04(AValue: Integer);
var
  generationenAnzahl, durchlaeufe, generation, zeilenIndex, zielSpalte, differenz: Integer;
begin
  { 00568B04: same normalizer as sub_0056897C, one dword lower in the
    cell (offsets -198/-184/bare) like sub_00568E3C vs 968C9C. }
  generationenAnzahl := AValue;
  if generationenAnzahl <= 0 then
    exit;
  durchlaeufe := generationenAnzahl;                                   //00568B13-18
  while durchlaeufe > 0 do
  begin
    generation := generationenAnzahl - 1;                                //00568B22-25
    while generation > 1 do
    begin
      zeilenIndex := TForm13ViewModel.PowerIndex(generation);         //00568B2F-52
      while ChartAFlat(102 * zeilenIndex) = 0 do         //00568B57-65 skipper
        Inc(zeilenIndex);
      repeat                                     //00568C6D-78
        if ChartAFlat(102 * zeilenIndex + 5) = generation then  //00568C6E-78
        begin
          if ChartAFlat(204 * zeilenIndex) > 0 then      //00568B6C-7C
          begin
            if ChartAFlat(204 * zeilenIndex) <
               ChartAFlat(102 * zeilenIndex) then        //00568B7E-8C jge
            begin
              differenz := ChartAFlat(102 * zeilenIndex) -
                       ChartAFlat(204 * zeilenIndex);    //00568B92-A5
              SetChartAFlat(204 * zeilenIndex,
                ChartAFlat(102 * zeilenIndex));          //00568BAE-BBF
              zielSpalte := 2 * zeilenIndex + 1;                //00568BA9-BAD
              while ChartAFlat(102 * zielSpalte + 5) = generation + 1 do  //00568BDE-ED
              begin
                if ChartAFlat(102 * zielSpalte) > 0 then         //00568BC8-D0
                  SetChartAFlat(102 * zielSpalte,
                    ChartAFlat(102 * zielSpalte) + differenz);       //00568BD2-D6
                Inc(zielSpalte);                                //00568BDD
              end;
            end;
          end
          else if ChartAFlat(204 * zeilenIndex + 102) > 0 then   //00568BF1-FC
          begin
            if ChartAFlat(102 * zeilenIndex) >
               ChartAFlat(204 * zeilenIndex + 102) then          //00568BFE-0F jle
            begin
              differenz := ChartAFlat(102 * zeilenIndex) -
                       ChartAFlat(204 * zeilenIndex + 102);      //00568C11-25
              SetChartAFlat(204 * zeilenIndex + 102,
                ChartAFlat(102 * zeilenIndex));                 //00568C29-41
              zielSpalte := 2 * zeilenIndex + 2;                       //00568C29-C2D
              while ChartAFlat(102 * zielSpalte + 5) = generation + 1 do  //00568C5C-6B
              begin
                if ChartAFlat(102 * zielSpalte) > 0 then        //00568C46-4E
                  SetChartAFlat(102 * zielSpalte,
                    ChartAFlat(102 * zielSpalte) + differenz);      //00568C50-54
                Inc(zielSpalte);                               //00568C5B
              end;
            end;
          end;
          Inc(zeilenIndex);                                     //00568C6D
        end
        else
        begin
          Dec(generation);                                     //00568C7E
          Break;                                        //00568C7F-82 / C88
        end;
      until False;
    end;
    Dec(durchlaeufe);                                        //00568C88-8C
  end;
end;

{ Addressing for the vertical walker below uses flat dword indexes of
  grid A via ChartAFlat/SetChartAFlat:
  every term [esi + T*8 + K] with esi = 011AE35C = base + $198 becomes
  index 2*T + 102 + (K div 4). With T = $21*ebx = 51*ebx (set by
  "imul eax,ebx,33") the indexes 102*ebx+c address row ebx dword c,
  and with T = $66*ebx = 102*ebx ("add eax,eax; imul ...,33") the
  indexes 204*ebx+c address the corresponding fields of the paired
  "doubling" row; the propagation loops walk T = $33*eax = 51*eax,
  i.e. index 102*eax+c. The "Power" call idiom is the Pascal-convention
  build of Power(2.0, N) with N = level-1 (first push = 2.0 exponent
  high/low, last = base N), so Round(Power(2.0, lvl-1)) = 2^(lvl-1). }

procedure sub_00568C9C(AValue: Integer);
var
  generationenAnzahl, generation, zeilenIndex, folgendeZeile, wertLinks, differenz: Integer;
begin
  { 00568C9C. }
  generationenAnzahl := AValue;
  generation := generationenAnzahl - 1;
  while generation >= 1 do
  begin
    zeilenIndex := TForm13ViewModel.PowerIndex(generation);          //00568CB8-DDB
    while ChartAFlat(102 * zeilenIndex + 1) = 0 do      //00568CE2-F0 skipper
      Inc(zeilenIndex);
    repeat                                      //00568E17-E2B
      if ChartAFlat(102 * zeilenIndex + 5) = generation then   //00568E18-E22
      begin
        if ChartAFlat(102 * zeilenIndex + 1) > 0 then   //00568CF7-FF
        begin
          if (ChartAFlat(102 * zeilenIndex + 103) > 0) and        //00568D05-0D
             (ChartAFlat(132 * zeilenIndex + 1) <> 0) and         //00568D0F-1E
             (ChartAFlat(132 * zeilenIndex + 103) <> 0) then      //00568D20-2C
            sub_0056897C(generationenAnzahl);                              //00568D2E-31
        end;
        wertLinks := ChartAFlat(132 * zeilenIndex + 1);                  //00568D36-3D
        if wertLinks > 0 then                                    //00568D44-46
        begin
          if wertLinks <> ChartAFlat(102 * zeilenIndex + 1) then         //00568D48-56
          begin
            differenz := wertLinks - ChartAFlat(102 * zeilenIndex + 1);      //00568D5C-6F
            SetChartAFlat(102 * zeilenIndex + 1, wertLinks);             //00568D73-7A
            folgendeZeile := zeilenIndex + 1;                               //00568D81
            while ChartAFlat(66 * folgendeZeile + 5) = generation do       //00568D84-A6
            begin
              if ChartAFlat(66 * folgendeZeile + 1) > 0 then        //00568D86-8E
                SetChartAFlat(66 * folgendeZeile + 1,
                  ChartAFlat(66 * folgendeZeile + 1) + differenz);      //00568D90-94
              Inc(folgendeZeile);                                   //00568D9B
            end;
          end;
        end
        else if ChartAFlat(132 * zeilenIndex + 103) > 0 then      //00568DAA-AF
        begin
          if ChartAFlat(102 * zeilenIndex + 1) <>
             ChartAFlat(132 * zeilenIndex + 103) then             //00568DB1-C3
          begin
            differenz := ChartAFlat(132 * zeilenIndex + 103) -
                     ChartAFlat(102 * zeilenIndex + 1);           //00568DC5-DA
            SetChartAFlat(102 * zeilenIndex + 1,
              ChartAFlat(132 * zeilenIndex + 103));               //00568DDE-E9
            folgendeZeile := zeilenIndex + 1;                               //00568DF0
            while ChartAFlat(66 * folgendeZeile + 5) = generation do       //00568DF3-15
            begin
              if ChartAFlat(66 * folgendeZeile + 1) > 0 then        //00568DF5-FD
                SetChartAFlat(66 * folgendeZeile + 1,
                  ChartAFlat(66 * folgendeZeile + 1) + differenz);      //00568DFF-03
              Inc(folgendeZeile);                                   //00568E0A
            end;
          end;
        end;
        Inc(zeilenIndex);                                         //00568E17
      end
      else
      begin
        Dec(generation);                                         //00568E28
        Break;                                            //00568E29-2B / CB8
      end;
    until False;
  end;
end;

procedure sub_00568E3C(AValue: Integer);
var
  generationenAnzahl, generation, zeilenIndex, folgendeZeile, wertLinks, differenz: Integer;
begin
  { 00568E3C: same walker as sub_00568C9C, one dword lower in every
    8-byte cell (offsets -198/-184/bare instead of -194/-184/+4) and
    calling sub_00568B04 instead of sub_0056897C. }
  generationenAnzahl := AValue;
  generation := generationenAnzahl - 1;
  while generation >= 1 do
  begin
    zeilenIndex := TForm13ViewModel.PowerIndex(generation);          //00568E58-7B
    while ChartAFlat(102 * zeilenIndex) = 0 do          //00568E82-90 skipper
      Inc(zeilenIndex);
    repeat                                      //00568FB1-FC5
      if ChartAFlat(102 * zeilenIndex + 5) = generation then   //00568FB2-BC
      begin
        if ChartAFlat(102 * zeilenIndex) > 0 then       //00568E97-9F
        begin
          if (ChartAFlat(102 * zeilenIndex + 102) > 0) and        //00568EA5-AC
             (ChartAFlat(204 * zeilenIndex) = 0) and              //00568EAE-BD
             (ChartAFlat(204 * zeilenIndex + 102) = 0) then       //00568EBF-CA
            sub_00568B04(generationenAnzahl);                              //00568ECC-F0
        end;
        wertLinks := ChartAFlat(204 * zeilenIndex);                      //00568ED4-E2
        if wertLinks > 0 then                                    //00568EE2-E4
        begin
          if wertLinks <> ChartAFlat(102 * zeilenIndex) then             //00568EED-F4
          begin
            differenz := wertLinks - ChartAFlat(102 * zeilenIndex);          //00568EFA-0D
            SetChartAFlat(102 * zeilenIndex, wertLinks);                 //00568F11-18
            folgendeZeile := zeilenIndex + 1;                               //00568F1F
            while ChartAFlat(102 * folgendeZeile + 5) = generation do       //00568F22-44
            begin
              if ChartAFlat(102 * folgendeZeile) > 0 then            //00568F24-2C
                SetChartAFlat(102 * folgendeZeile,
                  ChartAFlat(102 * folgendeZeile) + differenz);          //00568F2E-32
              Inc(folgendeZeile);                                   //00568F39
            end;
          end;
        end
        else if ChartAFlat(204 * zeilenIndex + 102) > 0 then      //00568F48-4C
        begin
          if ChartAFlat(102 * zeilenIndex) <>
             ChartAFlat(204 * zeilenIndex + 102) then             //00568F4E-5F
          begin
            differenz := ChartAFlat(204 * zeilenIndex + 102) -
                     ChartAFlat(102 * zeilenIndex);               //00568F61-75
            SetChartAFlat(102 * zeilenIndex,
              ChartAFlat(204 * zeilenIndex + 102));               //00568F79-83
            folgendeZeile := zeilenIndex + 1;                               //00568F8A
            while ChartAFlat(102 * folgendeZeile + 5) = generation do       //00568F8D-AF
            begin
              if ChartAFlat(102 * folgendeZeile) > 0 then            //00568F8F-97
                SetChartAFlat(102 * folgendeZeile,
                  ChartAFlat(102 * folgendeZeile) + differenz);          //00568F99-9D
              Inc(folgendeZeile);                                   //00568FA4
            end;
          end;
        end;
        Inc(zeilenIndex);                                         //00568FB1
      end
      else
      begin
        Dec(generation);                                         //00568FC2
        Break;                                            //00568FC3-5 / E58
      end;
    until False;
  end;
end;

procedure sub_00568FD4;
var
  best, r: Integer;
begin
  { 00568FD4: scan chart grid A (gChartRasterA) while row r's
    active/Count field is > 0, tracking the maximum of the row's
    dword[5]; the disassembly anchors the array at label 011AE35C =
    grid A row (r+1) dword[0], so the terms are
    [ebx + r*408 - $190] = gridA[r].dword[2] and
    [ebx + r*408 - $184] = gridA[r].dword[5].
    The maximum level is passed to sub_00568C9C; gIntWert139 is not altered here. }
  best := 0;
  r := 1;
  while gChartRasterA[r][2] > 0 do
  begin
    if gChartRasterA[r][5] > best then
      best := gChartRasterA[r][5];
    Inc(r);
  end;
  sub_00568C9C(best);
end;

type
  TLayoutZeile = record
    ErsterPartner, LetzterPartner, NaechsterPartner: Integer;
    ErstesKind, LetztesKind, NaechstesKind, Gruppe: Integer;
    Breite, Gruppenbreite, Beginn, Offset, Position: Integer;
    Aktiv, Partnerzeile, Platzhalter: Boolean;
  end;

function LayoutKinderbreite(const ADaten: array of TLayoutZeile;
  AGruppe: Integer): Integer;
var
  k: Integer;
begin
  Result := 0;
  k := ADaten[AGruppe].ErstesKind;
  while k > 0 do
  begin
    Inc(Result, ADaten[k].Breite);
    k := ADaten[k].NaechstesKind;
  end;
end;

function LayoutLetzteKindposition(const ADaten: array of TLayoutZeile;
  AGruppe, ABeginn: Integer): Integer;
var
  k, position: Integer;
begin
  Result := ABeginn;
  position := ABeginn;
  k := ADaten[AGruppe].ErstesKind;
  while k > 0 do
  begin
    Result := Max(Result, position + ADaten[k].Offset);
    Inc(position, ADaten[k].Breite);
    k := ADaten[k].NaechstesKind;
  end;
end;

procedure LayoutPlatziereKinder(var ADaten: array of TLayoutZeile;
  AGruppe, ABeginn: Integer);
var
  k, position: Integer;
begin
  position := ABeginn;
  k := ADaten[AGruppe].ErstesKind;
  while k > 0 do
  begin
    ADaten[k].Beginn := position;
    Inc(position, ADaten[k].Breite);
    k := ADaten[k].NaechstesKind;
  end;
end;

procedure LayoutGrundgruppe(var ADaten: array of TLayoutZeile;
  AGruppe: Integer);
begin
  ADaten[AGruppe].Gruppenbreite := LayoutKinderbreite(ADaten, AGruppe);
  ADaten[AGruppe].Offset := 0;
  if ADaten[AGruppe].Gruppenbreite > 0 then
    ADaten[AGruppe].Offset := LayoutLetzteKindposition(ADaten, AGruppe, 0);
  ADaten[AGruppe].Breite := Max(ADaten[AGruppe].Gruppenbreite,
    ADaten[AGruppe].Offset + 1);
end;

procedure BerechneFamilienlayout(var ADaten: array of TLayoutZeile);
var
  i, partner, breite, cursor, frei, letzteKindPosition,
    letzterKindPartner, grenze, vorher, erstesKind, zweitesKind: Integer;
begin
  for i := High(ADaten) downto 1 do
    if ADaten[i].Aktiv and not ADaten[i].Partnerzeile then
    begin
      LayoutGrundgruppe(ADaten, i);
      cursor := ADaten[i].Gruppenbreite;
      breite := ADaten[i].Offset;
      grenze := -1;
      letzterKindPartner := 0;
      partner := ADaten[i].ErsterPartner;
      while partner > 0 do
      begin
        ADaten[partner].Gruppenbreite := LayoutKinderbreite(ADaten, partner);
        if ADaten[partner].Gruppenbreite > 0 then
          letzterKindPartner := partner;
        partner := ADaten[partner].NaechsterPartner;
      end;
      partner := ADaten[i].ErsterPartner;
      while partner > 0 do
      begin
        if (grenze >= 0) and (ADaten[partner].Gruppenbreite > 0) then
          cursor := Max(cursor, grenze + 1);
        ADaten[partner].Beginn := cursor;
        letzteKindPosition := LayoutLetzteKindposition(ADaten, partner, cursor);
        Inc(cursor, ADaten[partner].Gruppenbreite);
        vorher := breite;
        Inc(breite);
        if (ADaten[partner].Gruppenbreite > 0) and
           (partner <> letzterKindPartner) then
          breite := Max(breite, letzteKindPosition);
        ADaten[partner].Offset := breite;
        if ADaten[partner].Gruppenbreite > 0 then
          grenze := Max(grenze, Max(letzteKindPosition, (vorher + breite) div 2));
        partner := ADaten[partner].NaechsterPartner;
      end;
      ADaten[i].Breite := Max(cursor, breite + 1);
    end;

  frei := 1;
  for i := 1 to High(ADaten) do
    if ADaten[i].Aktiv and not ADaten[i].Partnerzeile and
       (ADaten[i].Gruppe = 0) then
    begin
      ADaten[i].Beginn := frei;
      Inc(frei, ADaten[i].Breite);
    end;
  for i := 1 to High(ADaten) do
    if ADaten[i].Aktiv and not ADaten[i].Partnerzeile and
       (ADaten[i].Beginn > 0) then
    begin
      ADaten[i].Position := ADaten[i].Beginn + ADaten[i].Offset;
      LayoutPlatziereKinder(ADaten, i, ADaten[i].Beginn);
      erstesKind := ADaten[i].ErstesKind;
      if erstesKind > 0 then
      begin
        zweitesKind := ADaten[erstesKind].NaechstesKind;
        if (zweitesKind > 0) and ADaten[erstesKind].Platzhalter and
           not ADaten[zweitesKind].Platzhalter then
          ADaten[erstesKind].Beginn := ADaten[zweitesKind].Beginn +
            ADaten[zweitesKind].Offset - 1
        else if (zweitesKind > 0) and ADaten[zweitesKind].Platzhalter and
                not ADaten[erstesKind].Platzhalter then
          ADaten[zweitesKind].Beginn := ADaten[erstesKind].Beginn +
            ADaten[erstesKind].Offset + 1;
      end;
      partner := ADaten[i].ErsterPartner;
      while partner > 0 do
      begin
        LayoutPlatziereKinder(ADaten, partner,
          ADaten[i].Beginn + ADaten[partner].Beginn);
        ADaten[partner].Position := ADaten[i].Beginn + ADaten[partner].Offset;
        partner := ADaten[partner].NaechsterPartner;
      end;
    end;
end;

procedure OrdneHorizontaleVorfahren;
var
  daten: array of TLayoutZeile;
  letzteZeile, zeile, vater, mutter: Integer;
begin
  letzteZeile := 0;
  while (letzteZeile < 9999) and
    (gChartRasterA[letzteZeile + 1][2] > 0) do
    Inc(letzteZeile);
  if letzteZeile = 0 then Exit;
  SetLength(daten, letzteZeile + 1);
  daten[1].Aktiv := True;
  for zeile := 1 to letzteZeile do
    if daten[zeile].Aktiv and (gChartRasterA[zeile][3] > 0) then
    begin
      vater := zeile * 2;
      mutter := vater + 1;
      if vater <= letzteZeile then
      begin
        daten[zeile].ErstesKind := vater;
        daten[vater].Aktiv := True;
        daten[vater].Gruppe := zeile;
        daten[vater].Platzhalter := gChartRasterA[vater][3] = 0;
        if (mutter <= letzteZeile) and
          ((gChartRasterA[vater][3] > 0) or
           (gChartRasterA[mutter][3] > 0)) then
        begin
          daten[zeile].ErstesKind := mutter;
          daten[mutter].NaechstesKind := vater;
          daten[mutter].Aktiv := True;
          daten[mutter].Gruppe := zeile;
          daten[mutter].Platzhalter := gChartRasterA[mutter][3] = 0;
        end;
      end;
    end;
  BerechneFamilienlayout(daten);
  for zeile := letzteZeile downto 1 do
  begin
    vater := zeile * 2;
    mutter := vater + 1;
    if (mutter <= letzteZeile) and daten[vater].Aktiv and daten[mutter].Aktiv and
       (gChartRasterA[vater][3] > 0) and (gChartRasterA[mutter][3] > 0) then
    begin
      if (gChartRasterA[vater][7] = 0) and (gChartRasterA[vater][8] = 0) and
         ((gChartRasterA[mutter][7] > 0) or (gChartRasterA[mutter][8] > 0)) then
        daten[vater].Position := daten[mutter].Position + 1
      else if (gChartRasterA[mutter][7] = 0) and (gChartRasterA[mutter][8] = 0) and
              ((gChartRasterA[vater][7] > 0) or (gChartRasterA[vater][8] > 0)) then
        daten[mutter].Position := daten[vater].Position - 1;
    end;
    if (vater <= letzteZeile) and daten[vater].Aktiv then
      daten[zeile].Position := daten[vater].Position;
  end;
  for zeile := 1 to letzteZeile do
  begin
    if daten[zeile].Aktiv and (daten[zeile].Position > 0) then
    begin
      gChartRasterA[zeile][1] := daten[1].Breite + 1 - daten[zeile].Position;
      gChartRasterA[zeile][0] := gChartRasterA[zeile][5] + 2;
    end
    else
    begin
      gChartRasterA[zeile][0] := 0;
      gChartRasterA[zeile][1] := 0;
    end;
  end;
end;

procedure TextOutPersonenname(ACanvas: TCanvas; AX, AY: Integer;
  const AText: AnsiString; ANameStyle: TFontStyles);
var
  nameTeil, bekenntnisTeil, vornameTeil, suffix: AnsiString;
  trennerName, trennerVorname, x: Integer;
begin
  trennerName := Pos(#1, AText);
  trennerVorname := Pos(#2, AText);
  if (trennerName = 0) or (trennerVorname <= trennerName) then
  begin
    ACanvas.TextOut(AX, AY, TForm13ViewModel.SichtbarerNameText(AText));
    Exit;
  end;

  nameTeil := Copy(AText, 1, trennerName - 1);
  bekenntnisTeil := Copy(AText, trennerName + 1,
    trennerVorname - trennerName - 1);
  vornameTeil := Copy(AText, trennerVorname + 1, MaxInt);
  suffix := '';
  if Pos(' (', nameTeil) > 0 then
  begin
    suffix := Copy(nameTeil, Pos(' (', nameTeil) + 1, MaxInt);
    nameTeil := Copy(nameTeil, 1, Pos(' (', nameTeil) - 1);
  end;

  ACanvas.Font.Style := ANameStyle;
  ACanvas.TextOut(AX, AY, nameTeil);
  x := AX + ACanvas.TextWidth(nameTeil) + 2;
  ACanvas.Font.Style := [];
  ACanvas.TextOut(x, AY, suffix + bekenntnisTeil);
  Inc(x, ACanvas.TextWidth(suffix + bekenntnisTeil) + 2);
  ACanvas.Font.Style := ANameStyle;
  ACanvas.TextOut(x, AY, vornameTeil);
end;

procedure sub_00569010;
var
  best, r: Integer;
begin
  { 00569010: identical scan (see sub_00568FD4); pass its maximum to sub_00568E3C. }
  best := 0;
  r := 1;
  while gChartRasterA[r][2] > 0 do
  begin
    if gChartRasterA[r][5] > best then
      best := gChartRasterA[r][5];
    Inc(r);
  end;
  sub_00568E3C(best);
end;

procedure TForm13.sub_0056CAD4;
var
  generation, anzahlDurchlaeufe, zeile, zellWert: Integer;
begin
  { 0056CAD4: horizontal push variant for the 'Nachgr2' layout -
    same conditional slot-right-shift as nr1's push passes, but on
    the x/d0 columns: anchor eax = 11AE370 = row R + 20 (d5); thus
    [eax] = d5(row), [eax-14] = d0(row), [eax+198] = d5(next row),
    [eax+184] = d0(next row). One push pass over the row pairs for
    every level anzahlDurchlaeufe = 328-1 (levels 2..328-1); nothing is written
    in-place beyond next-row d0. Flat index convention:
    ChartAFlat(102*zeile + 5) = d5, ChartAFlat(102*zeile) = d0. }
  if gIntWert139 < 2 then                                        //0056CAD6-D
    Exit;                                                          //0056CADD
  anzahlDurchlaeufe := gIntWert139 - 2;                                      //0056CADF-E5
  if anzahlDurchlaeufe < 0 then                                                //0056CAE8
    Exit;
  anzahlDurchlaeufe := anzahlDurchlaeufe + 1;                                              //0056CAEA
  generation := 2;                                                        //0056CAEB
  repeat
    if gIntWert1315 > 1 then begin                                //0056CAF0-F7
      zeile := 1;                                                      //0056CAFB
      repeat
        zellWert := ChartAFlat(102 * zeile + 5);                            //0056CB00-C
        if (generation = zellWert) and                                         //0056CB02-C
           (zellWert = ChartAFlat(102 * (zeile + 1) + 5)) then
        begin
          zellWert := ChartAFlat(102 * zeile);                              //0056CB0E
          if zellWert >= ChartAFlat(102 * (zeile + 1)) then begin           //0056CB11-F
            zellWert := zellWert + 1;                                        //0056CB19
            SetChartAFlat(102 * (zeile + 1), zellWert);                     //0056CB1A
          end;
        end;
        zeile := zeile + 1;                                                //0056CB20-26
      until zeile > gIntWert1315 - 1;
    end;
    generation := generation + 1;                                                //0056CB28
    anzahlDurchlaeufe := anzahlDurchlaeufe - 1;                                            //0056CB29-2A
  until anzahlDurchlaeufe <= 0;
end;

procedure OrdneNachfahren(Vertikal: Boolean);
var
  daten: array of TLayoutZeile;
  anzahl, i, vater, mutter, gruppe, partner: Integer;

  function Gueltig(AZeile: Integer): Boolean;
  begin
    Result := (AZeile > 0) and (AZeile <= anzahl) and
      (gChartRasterA[AZeile][3] > 0);
  end;

  procedure SetzePosition(AZeile, APosition: Integer);
  begin
    if Vertikal then
    begin
      gChartRasterA[AZeile][0] := APosition;
      gChartRasterA[AZeile][1] := gChartRasterA[AZeile][5];
    end
    else
    begin
      gChartRasterA[AZeile][0] := gChartRasterA[AZeile][5];
      gChartRasterA[AZeile][1] := APosition;
    end;
  end;

begin
  anzahl := Min(gIntWert1315 - 1, High(gChartRasterA));
  if anzahl < 1 then Exit;
  SetLength(daten, anzahl + 1);
  for i := 1 to anzahl do
  begin
    daten[i].Aktiv := True;
    daten[i].Partnerzeile := gChartRasterA[i][11] > 0;
  end;
  for i := 1 to anzahl do
    if gChartRasterA[i][11] > 0 then
    begin
      partner := gChartRasterA[i][10];
      if Gueltig(partner) and
         (gChartRasterA[partner][5] = gChartRasterA[i][5]) then
      begin
        if daten[partner].ErsterPartner = 0 then
          daten[partner].ErsterPartner := i
        else
          daten[daten[partner].LetzterPartner].NaechsterPartner := i;
        daten[partner].LetzterPartner := i;
      end;
    end;

  for i := 1 to anzahl do
    if gChartRasterA[i][11] = 0 then
    begin
      vater := gChartRasterA[i][7];
      mutter := gChartRasterA[i][8];
      if not Gueltig(vater) or
         (gChartRasterA[vater][5] <> gChartRasterA[i][5] - 1) then vater := 0;
      if not Gueltig(mutter) or
         (gChartRasterA[mutter][5] <> gChartRasterA[i][5] - 1) then mutter := 0;
      gruppe := 0;
      if (vater > 0) and (mutter > 0) then
      begin
        if (gChartRasterA[vater][11] > 0) and
           (gChartRasterA[vater][10] = mutter) then gruppe := vater
        else if (gChartRasterA[mutter][11] > 0) and
                (gChartRasterA[mutter][10] = vater) then gruppe := mutter;
      end;
      if gruppe = 0 then
      begin
        if (vater > 0) and (gChartRasterA[vater][11] = 0) then gruppe := vater
        else if (mutter > 0) and (gChartRasterA[mutter][11] = 0) then gruppe := mutter
        else if vater > 0 then gruppe := vater
        else if mutter > 0 then gruppe := mutter;
      end;
      if gruppe > 0 then
      begin
        daten[i].Gruppe := gruppe;
        if daten[gruppe].ErstesKind = 0 then
          daten[gruppe].ErstesKind := i
        else
          daten[daten[gruppe].LetztesKind].NaechstesKind := i;
        daten[gruppe].LetztesKind := i;
      end;
    end;

  BerechneFamilienlayout(daten);
  for i := 1 to anzahl do
    if daten[i].Position > 0 then
      SetzePosition(i, daten[i].Position);
end;

procedure TForm13.nr2;
var
  zeile, kindIndex, startIndex, anzahl, generation, verarbeiteteZeile: Integer;
  generationZaehler, letzteZeile, aktuelleGeneration, positionsIndex: Integer;
  textHilf1, textHilf2, textHilf3: AnsiString;
  markierteListe, verarbeiteteListe, generationText, meldung: AnsiString;
  paar1, paar2: AnsiString;
begin
  { 0056CB30: Nachfahren-Graph 'Nachgr2' vorbereiten (nr2). Same grid-A
    zeile layout as nr1 (anchor edi = 011AE35C = zeile 1 start, so
    [edi + 408*zeile + K] = zeile 'zeile' at in-zeile offset K). Differences to
    nr1: 011AE33C/011AE340 swapped, 61F114 gets *30 as well, x1/y1 are
    preloaded from gArrWert13/0252C718, duplicate Nummer warnings
    go to memNotizen, and the alignment works on father/mother pairs
    (d7/d8) before calling sub_0056CAD4. Stack locals: [ebp-38] =
    current generation, [ebp-3C] = position within the generation,
    [ebp-40] = marker list, [ebp-44] = verarbeiteteListe list,
    [ebp-34] = last matched zeile, verarbeiteteZeile = the verarbeiteteListe zeile register
    (kept across both alignment phases, 0 on entry). }
  verarbeiteteZeile := 0;
  gIntWert1313 := Round(gGrafikSkala * 45);                       //0056CB88-67
  gIntWert1314 := 30;                                              //0056CB6C
  gChartXAbstand := Round(gGrafikSkala * 30);                       //0056CB76
  gChartYAbstand := Round(gGrafikSkala * 75);
  gIntWert1311 := Round(gGrafikSkala * 120) + gIntWert1312;      //0056CB9E-9
  Screen.Cursor := crHourGlass;                                     //0056CBB-E9
  gIntWert1319 := 0;                                               //0056CBCE
  gIntWert1320 := 0;                                               //0056CBD5
  if pntGrafik.Canvas = gObjTextWert13 then begin                    //0056CBDC-F1
    gIntWert1319 := scrVertikal.Position;                           //0056CBF3
    gIntWert1320 := scrHorizontal.Position;                           //0056CC07
  end;
  gIntWert1316 := 0;                                               //0056CC1B
  gIntWert1322 := 0;                                               //0056CC22
  gIntWert135 := 0;                                               //0056CC29
  gObjTextWert13.Font.Name := 'Arial';                               //0056CC30
  gObjTextWert13.Font.Size := Round(gGrafikSkala * 9);              //0056CC42
  gIntWert135 := -gObjTextWert13.Font.Height + 2;                  //0056CC62
  pntGrafik.Canvas.Font.Size := Round(gGrafikSkala * 9);           //0056CC79
  gIntWert135 := -pntGrafik.Canvas.Font.Height + 2;               //0056CCA3
  gNumWert132 := 1.0;                                             //0056CCC4

  if Printer.Canvas = gObjTextWert13 then begin                      //0056CCDF-EF
    gNumWert132 := 0.6;                                           //0056CCF5
    Printer.Canvas.Font.Name := 'Arial';                            //0056CD12
    Printer.Canvas.Font.Size := Round(gGrafikSkala * 9);           //0056CD29
    anzahl := pntGrafik.Canvas.Pen.Width;                            //0056CD50
    Printer.Canvas.Pen.Width := Round(anzahl * gNumWert132);       //0056CDA3-CD8E
  end;
  if pntGrafik.Canvas <> gObjTextWert13 then                         //0056CD8E
    gNumWert132 := 1.13;                                          //0056CDA5

  DataModule2.tblPersonen7.IndexName := '';                              //0056CDC2-D6
  markierteListe := '';                                                     //0056CDD6
  verarbeiteteListe := '';                                                  //0056CDE3
  aktuelleGeneration := 1;                                                      //0056CDEB
  positionsIndex := 1;                                                      //0056CDF2

  { 0056CE0C-E1: reload columns x1/y1 from the 'Nachgr2' sources. }
  zeile := 1;
  while ChartAFlat(102 * zeile + 2) > 0 do begin                      //0056D0E5-0F0
    SetChartAFlat(102 * zeile, gArrWert13[zeile]);                   //0056CE0C-5
    SetChartAFlat(102 * zeile + 1, gArrWert132[zeile]);               //0056CE1A
    if ChartAFlat(102 * zeile + 5) <> aktuelleGeneration then begin               //0056CE1A-3A
      aktuelleGeneration := ChartAFlat(102 * zeile + 5);
      positionsIndex := 1;
    end;
    for startIndex := 0 to 19 do begin                                      //0056CE3A-70
      ChartSlotAnsi(startIndex)^ := '';
      ChartAAnsi(102 * zeile + 18 + startIndex)^ := '';
    end;
    DataModule2.tblPersonen7.FindKey([ChartAFlat(102 * zeile + 3)]);       //0056CE72-95
    memein(ChartAFlat(102 * zeile + 11));                             //0056CE9A
    sub_005637C4(ChartAFlat(102 * zeile + 3), textHilf2);                 //0056CEAC-B9
    textHilf2 := textHilf2 + '*';                                           //0056CEBE-C6
    if Pos(textHilf2, markierteListe) = 0 then begin                            //0056CECB-CED8
      { Nummer not seen yet: append the generation/position markers. }
      sub_005637C4(ChartAFlat(102 * zeile + 3), textHilf1);                //0056CEE1-EE
      markierteListe := markierteListe + textHilf1 + '*' +                               //0056CEDE-76
        RightStr('0' + IntToStr(aktuelleGeneration), 2) + '*' +
        RightStr('00' + IntToStr(positionsIndex), 3) + '*';
    end else begin
      { Nummer already markierteListe: emit a duplicate warning. }
      sub_005637C4(ChartAFlat(102 * zeile + 3), textHilf1);                //0056CF8C
      generationText := Copy(markierteListe, Pos(textHilf1, markierteListe) + 7, 2);            //0056CFA1-BC
      textHilf3 := Copy(markierteListe, Pos(textHilf1, markierteListe) + 10, 3);             //0056CFE9-19
      meldung := '***' + #13#10 + 's.a. Gen. ' +                        //0056CFD2-45
        IntToStr(StrToInt(generationText)) + ' Pos. ' +
        IntToStr(StrToInt(textHilf3));
      memNotizen.Lines.Add(meldung);                                         //0056D04A-61
      sub_005637C4(ChartAFlat(102 * zeile + 3), textHilf1);                //0056D067
      verarbeiteteListe := verarbeiteteListe + textHilf1 + '*';                          //0056D064-8F
    end;
    zerleg(gIntWert1311, gIntWert135, gObjTextWert13);            //0056D094-A
    for startIndex := 0 to 19 do                                            //0056D0AE-DF
      ChartAAnsi(102 * zeile + 18 + startIndex)^ := ChartSlotAnsi(startIndex)^;
    Inc(zeile);                                                       //0056D0E1
    Inc(positionsIndex);                                                    //0056D0E2
  end;

  if gSuchZaehler = 1 then                                          //0056D0F6-D
    gIntWert1316 := Round(((gIntWert1322 * gIntWert135) +        //0056D0FF-10
      gIntWert135) * 4 / 5);

  { 0056D129-222: mark pass for Vater d7 (zeile index) / Mutter d8,
    stopping at rows 1 .. 011AE344-1; bytes 316/318 flag verarbeiteteListe
    rows. Anchor edi = 011AE364 = zeile 1 d2: [edi] = d2(zeile),
    [edi+4] = d3(zeile). }
  if gIntWert1315 > 1 then                                         //0056D129-31
    for zeile := 1 to gIntWert1315 - 1 do
      if ChartAFlat(102 * zeile + 2) > 0 then begin                    //0056D13F-47
        kindIndex := 1;                                                  //0056D14D
        while ChartAFlat(102 * kindIndex + 2) > 0 do begin               //0056D202-E
          if (ChartAFlat(102 * kindIndex + 7) > 0) and                   //0056D159-91
             (ChartAFlat(102 * kindIndex + 7) = ChartAFlat(102 * zeile + 3)) and
             (ChartAShort(kindIndex, 316)^ <> '*') then begin
            SetChartAFlat(102 * kindIndex + 7, zeile);                     //0056D193-8
            ChartAShort(kindIndex, 316)^ := '*';
          end;
          { same for the mother d8/b318 }
          if (ChartAFlat(102 * kindIndex + 8) > 0) and                   //0056D1AC-E4
             (ChartAFlat(102 * kindIndex + 8) = ChartAFlat(102 * zeile + 3)) and
             (ChartAShort(kindIndex, 318)^ <> '*') then begin
            SetChartAFlat(102 * kindIndex + 8, zeile);                     //0056D1E6-F
            ChartAShort(kindIndex, 318)^ := '*';
          end;
          Inc(kindIndex);                                                //0056D1FF
        end;
      end;

  { 0056D224-2D4: d10 partner pass - the partner zeile index is the
    kindIndex's own index minus one, and x1/y1 are then synced back to
    the 'Nachgr2' sources gArrWert13/0252C718 (converted anchors:
    [edi-8] = d0(zeile), [edi-4] = d1(zeile)). }
  if gIntWert1315 > 1 then                                         //0056D224-C
    for zeile := 1 to gIntWert1315 - 1 do
      if ChartAFlat(102 * zeile + 2) > 0 then begin                    //0056D248-B
        kindIndex := 1;
        while ChartAFlat(102 * kindIndex + 2) > 0 do begin               //0056D29D-A0
          if (ChartAFlat(102 * kindIndex + 10) > 0) and                  //0056D256-93
             (ChartAFlat(102 * kindIndex + 10) = ChartAFlat(102 * zeile + 3)) and
             (ChartAShort(kindIndex, 320)^ <> '*') then begin
            SetChartAFlat(102 * kindIndex + 10, kindIndex - 1);              //0056D288
            ChartAShort(kindIndex, 320)^ := '*';
          end;
          Inc(kindIndex);
        end;
        gArrWert13[zeile] := ChartAFlat(102 * zeile);                 //0056D2AE
        gArrWert132[zeile] := ChartAFlat(102 * zeile + 1);             //0056D2B6
      end;

  { 0056D2D5-46A: alignment over father/mother pairs. Per zeile:
    paar1 = Num2Str(d7) + '*' + Num2Str(d8) is rebuilt first (it is
    built for every zeile - also for rows failing the d5/verarbeiteteListe
    checks, mirroring the listing). Anchor conversions: [ebx] = d7,
    [ebx+4] = d8, [ebx-8] = d5, [ebx-10] = d3, [ebx-1C] = d0 of the
    zeile; sub_0056CAD4 pushes overlapping siblings. }
  anzahl := Round(gIntWert139 / 2) + 1;                            //0056D2D5-6
  if anzahl > 0 then                                                 //0056D2E7-9
    repeat
      if gIntWert139 >= 1 then begin                              //0056D2F2-F7
        generation := gIntWert139;                                       //0056D300
        repeat
          letzteZeile := 0;                                             //0056D303
          if gIntWert1315 > 0 then begin                           //0056D316-A
            for zeile := 1 to gIntWert1315 do begin                  //0056D31B-450
              sub_005637C4(ChartAFlat(102 * zeile + 7), textHilf1);        //0056D31B-23
              sub_005637C4(ChartAFlat(102 * zeile + 8), textHilf2);       //0056D333-C
              paar1 := textHilf1 + '*' + textHilf2;                          //0056D347-40
              if ChartAFlat(102 * zeile + 5) = generation then begin         //0056D354-60
                sub_005637C4(ChartAFlat(102 * zeile + 3), textHilf3);     //0056D366
                if Pos(textHilf3, verarbeiteteListe) = 0 then begin             //0056D36E-E
                  verarbeiteteZeile := ChartAFlat(102 * zeile + 7);                 //0056D384
                  if ChartAFlat(102 * zeile + 8) < verarbeiteteZeile then           //0056D386-C
                    verarbeiteteZeile := ChartAFlat(102 * zeile + 8);
                  sub_005637C4(ChartAFlat(102 * zeile + 7), textHilf1);    //0056D395-D3B7
                  sub_005637C4(ChartAFlat(102 * zeile + 8), textHilf2);   //0056D3AD
                  paar2 := textHilf1 + '*' + textHilf2;                      //0056D3BB-6
                  if CompareStr(paar2, paar1) <> 0 then begin       //0056D3CB-9
                    if (verarbeiteteZeile > 0) and (verarbeiteteZeile <> letzteZeile) then begin        //0056D3DB-2
                      sub_005637C4(ChartAFlat(102 * zeile + 7), textHilf1); //0056D3EA
                      sub_005637C4(ChartAFlat(102 * zeile + 8), textHilf2); //0056D402
                      paar1 := textHilf1 + '*' + textHilf2;                  //0056D410
                      if ChartAFlat(102 * verarbeiteteZeile) > ChartAFlat(102 * zeile) then //0056D41D-2
                        SetChartAFlat(102 * zeile, ChartAFlat(102 * verarbeiteteZeile)) //0056D43B-6
                      else
                        SetChartAFlat(102 * verarbeiteteZeile, ChartAFlat(102 * zeile)); //0056D43B-D441
                      sub_0056CAD4;                                 //0056D448
                      letzteZeile := verarbeiteteZeile;                               //0056D44D
                    end;
                  end;
                end;
              end;
            end;
          end;
          Dec(generation);                                                 //0056D45D
        until generation <= 0;
      end;
      Dec(anzahl);                                                   //0056D531
    until anzahl <= 0;

  { 0056D46A-52B: alignment from generation 2 upward zeile by zeile - the
    verarbeiteteZeile + 1 guard skips rows already covered by the last verarbeiteteListe
    pair, then the d0 columns of both rows in a pair are equalized
    (max of both) before sub_0056CAD4. }
  if gIntWert139 >= 2 then begin                                  //0056D46A-79
    anzahl := gIntWert139 - 2;                                     //0056D470
    anzahl := anzahl + 1;                                             //0056D479
    generationZaehler := 2;                                                       //0056D47A
    repeat
      letzteZeile := 0;                                                 //0056D481
      if gIntWert1315 > 0 then begin                               //0056D486-91
        for zeile := 1 to gIntWert1315 do begin                      //0056D496-D51E
          if not ((verarbeiteteZeile + 1 >= ChartAFlat(102 * zeile + 7)) and        //0056D49B-24
                  (verarbeiteteZeile + 1 >= ChartAFlat(102 * zeile + 8))) then begin
            if ChartAFlat(102 * zeile + 5) = generationZaehler then begin           //0056D4A7-AD
              sub_005637C4(ChartAFlat(102 * zeile + 3), textHilf1);        //0056D4AF
              if Pos(textHilf1, verarbeiteteListe) = 0 then begin                //0056D4BD-CD
                verarbeiteteZeile := ChartAFlat(102 * zeile + 7);                   //0056D4CF-D6
                if ChartAFlat(102 * zeile + 8) < verarbeiteteZeile then
                  verarbeiteteZeile := ChartAFlat(102 * zeile + 8);
                if (verarbeiteteZeile > 0) and (verarbeiteteZeile <> letzteZeile) then begin            //0056D4DC-E3
                  if ChartAFlat(102 * verarbeiteteZeile) > ChartAFlat(102 * zeile) then //0056D4E5-1
                    SetChartAFlat(102 * zeile, ChartAFlat(102 * verarbeiteteZeile)) //0056D503
                  else
                    SetChartAFlat(102 * verarbeiteteZeile, ChartAFlat(102 * zeile)); //0056D503-9
                  sub_0056CAD4;                                     //0056D510
                  letzteZeile := verarbeiteteZeile;                                   //0056D515
                end;
              end;
            end;
          end;
        end;
      end;
      Inc(generationZaehler);                                                     //0056D527
      Dec(anzahl);                                                   //0056D52A-D34
    until anzahl <= 0;
  end;

  OrdneNachfahren(True);
  gIntWert137 := 0;
  gIntWert138 := 0;
  { 0056D53A-8A: track the maximal d0 column in gIntWert137 and the
    maximal d1 zeile in gIntWert138. }
  zeile := 1;
  while ChartAFlat(102 * zeile + 2) > 0 do begin                      //0056D57E-8A
    if ChartAFlat(102 * zeile) > gIntWert137 then                   //0056D541-4
      gIntWert137 := ChartAFlat(102 * zeile);                       //0056D550
    if ChartAFlat(102 * zeile + 1) > gIntWert138 then               //0056D560-D
      gIntWert138 := ChartAFlat(102 * zeile + 1);                   //0056D578
    Inc(zeile);                                                       //0056D57E
  end;

  scrVertikal.LargeChange := pntGrafik.Width - 5;                    //0056D58C-91
  scrHorizontal.LargeChange := pntGrafik.Height - 5;                   //0056D5AD-C7
  scrVertikal.SmallChange := 10;                                     //0056D5D1
  scrHorizontal.SmallChange := 10;                                     //0056D5E3
  Screen.Cursor := crDefault;                                       //0056D5F2
end;

procedure ZeichneNachfahrenVerbindungen(ACanvas: TCanvas; Vertikal: Boolean);
var
  zeile, vater, mutter, partner, haupt, hoehe: Integer;
  anzahlPartner, rangPartner, vorgaenger, letzterPartner: array of Integer;

  function Gueltig(AZeile: Integer): Boolean;
  begin
    Result := (AZeile > 0) and (AZeile < gIntWert1315) and
      (gChartRasterB[AZeile][3] > 0);
  end;

  procedure Linie(X1, Y1, X2, Y2: Integer);
  begin
    ACanvas.MoveTo(Round(X1 * gNumWert132), Round(Y1 * gNumWert132));
    ACanvas.LineTo(Round(X2 * gNumWert132), Round(Y2 * gNumWert132));
  end;

  function VorherigerPartner(APartner: Integer): Integer;
  begin
    Result := vorgaenger[APartner];
  end;

  function Partnerspur(APartner: Integer): Integer;
  var
    haupt, abstand: Integer;
  begin
    haupt := gChartRasterB[APartner][10];
    { Earlier branches leave on the outside of later partnership lines. }
    if Vertikal then
    begin
      abstand := Min((anzahlPartner[haupt] - rangPartner[APartner] - 1) * 4,
        Max(0, hoehe div 2 - 4));
      Result := gChartRasterB[APartner][1] + hoehe div 2 + abstand;
    end
    else
    begin
      abstand := Min((anzahlPartner[haupt] - rangPartner[APartner] - 1) * 4,
        Max(0, gIntWert1311 div 2 - 4));
      Result := gChartRasterB[APartner][0] + gIntWert1311 div 2 + abstand;
    end;
  end;

  procedure Paarlinie(AHaupt, APartner: Integer);
  var
    vorher, aktuell, spur: Integer;
  begin
    spur := Partnerspur(APartner);
    aktuell := APartner;
    while aktuell <> AHaupt do
    begin
      vorher := VorherigerPartner(aktuell);
      if not Gueltig(vorher) or (vorher >= aktuell) then Break;
      if Vertikal then
        Linie(gChartRasterB[vorher][0] + gIntWert1311, spur,
          gChartRasterB[aktuell][0], spur)
      else
        Linie(spur, gChartRasterB[vorher][1] + hoehe,
          spur, gChartRasterB[aktuell][1]);
      aktuell := vorher;
    end;
  end;

  procedure Kindlinie(AElter, AKind, APaar: Integer);
  var
    x1, y1, x2, y2, achse: Integer;
  begin
    if Vertikal then
    begin
      if APaar > 0 then
      begin
        x1 := (gChartRasterB[VorherigerPartner(APaar)][0] +
          gIntWert1311 + gChartRasterB[APaar][0]) div 2;
        y1 := Partnerspur(APaar);
      end
      else
      begin
        x1 := gChartRasterB[AElter][0] + gIntWert1311 div 2;
        y1 := gChartRasterB[AElter][1] + hoehe;
      end;
      x2 := gChartRasterB[AKind][0] + gIntWert1311 div 2;
      y2 := gChartRasterB[AKind][1];
      achse := (gChartRasterB[AKind][1] -
        gChartYAbstand div 2);
      Linie(x1, y1, x1, achse);
      Linie(x1, achse, x2, achse);
      Linie(x2, achse, x2, y2);
    end
    else
    begin
      if APaar > 0 then
      begin
        x1 := Partnerspur(APaar);
        y1 := (gChartRasterB[VorherigerPartner(APaar)][1] +
          hoehe + gChartRasterB[APaar][1]) div 2;
      end
      else
      begin
        x1 := gChartRasterB[AElter][0] + gIntWert1311;
        y1 := gChartRasterB[AElter][1] + hoehe div 2;
      end;
      x2 := gChartRasterB[AKind][0];
      y2 := gChartRasterB[AKind][1] + hoehe div 2;
      achse := gChartRasterB[AKind][0] - gChartXAbstand div 2;
      Linie(x1, y1, achse, y1);
      Linie(achse, y1, achse, y2);
      Linie(achse, y2, x2, y2);
    end;
  end;

begin
  hoehe := gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316;
  ACanvas.Pen.Color := clBlack;
  SetLength(anzahlPartner, gIntWert1315);
  SetLength(rangPartner, gIntWert1315);
  SetLength(vorgaenger, gIntWert1315);
  SetLength(letzterPartner, gIntWert1315);
  for zeile := 1 to gIntWert1315 - 1 do
  begin
    haupt := gChartRasterB[zeile][10];
    if (gChartRasterB[zeile][11] > 0) and Gueltig(haupt) and
       (gChartRasterB[haupt][5] = gChartRasterB[zeile][5]) then
    begin
      vorgaenger[zeile] := letzterPartner[haupt];
      if vorgaenger[zeile] = 0 then vorgaenger[zeile] := haupt;
      rangPartner[zeile] := anzahlPartner[haupt];
      Inc(anzahlPartner[haupt]);
      letzterPartner[haupt] := zeile;
    end;
  end;
  for zeile := 1 to gIntWert1315 - 1 do
  begin
    haupt := gChartRasterB[zeile][10];
    if (gChartRasterB[zeile][11] > 0) and Gueltig(haupt) and
       (gChartRasterB[haupt][5] = gChartRasterB[zeile][5]) then
      Paarlinie(haupt, zeile);
  end;
  for zeile := 1 to gIntWert1315 - 1 do
  begin
    vater := gChartRasterB[zeile][7];
    mutter := gChartRasterB[zeile][8];
    if not Gueltig(vater) then vater := 0;
    if not Gueltig(mutter) then mutter := 0;
    partner := 0;
    if (vater > 0) and (mutter > 0) then
    begin
      if (gChartRasterB[vater][11] > 0) and
         (gChartRasterB[vater][10] = mutter) then
        partner := vater
      else if (gChartRasterB[mutter][11] > 0) and
              (gChartRasterB[mutter][10] = vater) then
        partner := mutter;
    end;
    if partner > 0 then
      Kindlinie(0, zeile, partner)
    else
    begin
      if vater > 0 then Kindlinie(vater, zeile, 0);
      if (mutter > 0) and (mutter <> vater) then Kindlinie(mutter, zeile, 0);
    end;
  end;
end;

procedure TForm13.nz1(ACanvas: TCanvas); //0056D6B4
{ Draws the "Nachfahren" chart variant 1 from the grid-B working copy.
  Listing: esi = $197665C = gChartRasterB[1]; every  [esi + 408*zeile + X]
  translates to  gChartRasterB[zeile][(408 + X) div 4]  (same map as vz1:
  -198->d0, -194->d1, -190->d2, -18C->d3, -184->d5, -17C/-178->d7/d8,
  -174->d9, -170/-16C->d10/d11, -168->d12, -150->ptrs@72, -100->@152,
  -0D7->@193, -56->@322); every  [edi*8 + 11AE1CC + n]  with
  edi = 51*zeile -> gChartRasterA[zeile][k]. EBP aliases: [ebp-8] = ACanvas. }
var
  zeile, verschiebung, textX, slotZeile, slotIndex: Integer;      // [ebp-14]=[ebp-10]=[ebp-0C]
  nameText, vornameText, textHilf, schonVerarbeitet: AnsiString;         // [ebp-154..]/[ebp-1C]
  img: TImage;                                     // edi in the photo block
  q1, q2: Integer;
  ratio: Extended;                                 // [ebp-1D4]
  jpegFlag: Boolean;                               // [ebp-1D]
  aRect: TRect;                                    // [ebp-34]
begin
  { 0056D6B4: copies grid A rows into grid B, rescales the coordinates
    and paints title, child connectors, boxes, names and photos. }
  Screen.Cursor := crHourGlass;                                     //0056D6E0-EB
  pntGrafik.Canvas.Brush.Color := $FFFFFF;                          //0056D6F0-07
  pntGrafik.Canvas.FillRect(Rect(0, 0, pntGrafik.Width, pntGrafik.Height)); //0056D70C-32
  gIntWert1319 := 0;                                               //0056D737-3E
  gIntWert1320 := 0;                                               //0056D73E-40
  if pntGrafik.Canvas = ACanvas then begin                          //0056D745-57
    gIntWert1319 := scrVertikal.Position;                           //0056D759-68
    gIntWert1320 := scrHorizontal.Position;                           //0056D76D-7C
  end;
  { Copy grid A -> grid B (rescaled). }
  zeile := 1;                                                         //0056D781
  while gChartRasterA[zeile][2] > 0 do begin                          //0056D786-953 loop
    DataModule2.tblPersonen7.FindKey([gChartRasterA[zeile][3]]);           //0056D78B-B0
    gChartRasterB[zeile][2] := gChartRasterA[zeile][2];                 //0056D7B0-B7
    gChartRasterB[zeile][3] := gChartRasterA[zeile][3];                 //0056D7BE-C5
    gChartRasterB[zeile][5] := gChartRasterA[zeile][5];                 //0056D7CC-D3
    textHilf := UpperCase(ChartAShort(zeile, 193)^);                      //0056D7DA-D08
    ChartBShort(zeile, 193)^ := textHilf;                                 //0056D813-26 (@PStrNCpy cl=28)
    gChartRasterB[zeile][7] := gChartRasterA[zeile][7];                 //0056D827-2E
    gChartRasterB[zeile][8] := gChartRasterA[zeile][8];                 //0056D835-3C
    for verschiebung := 0 to 19 do                                         //0056D843-61 (@CopyArray 20 dwords)
      ChartBAnsi(102 * zeile + 18 + verschiebung)^ := ChartAAnsi(102 * zeile + 18 + verschiebung)^;
    ChartBShort(zeile, 152)^ := ChartAShort(zeile, 152)^;               //0056D862-76 (@PStrNCpy cl=28)
    gChartRasterB[zeile][9] := gChartRasterA[zeile][9];                 //0056D877-7E
    gChartRasterB[zeile][10] := gChartRasterA[zeile][10];               //0056D885-8C
    gChartRasterB[zeile][11] := gChartRasterA[zeile][11];               //0056D893-9A
    ChartBShort(zeile, 322)^ := ChartAShort(zeile, 322)^;               //0056D8A1-B2 (@PStrNCpy cl=50)
    gChartRasterB[zeile][12] := gChartRasterA[zeile][12];               //0056D8B3-BA
    gChartRasterB[zeile][0] := (gChartRasterA[zeile][0] - 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314 - gIntWert1319; //0056D8C1-E7
    gChartRasterB[zeile][1] := (gChartRasterA[zeile][1] - 1) * (gIntWert1322 * gIntWert135 + gIntWert135 + gChartYAbstand + gIntWert1316) + gIntWert1313 - gIntWert1320; //0056D8EE-27
    if gChartRasterA[zeile][0] > gIntWert137 then                   //0056D92E-3E
      gIntWert137 := gChartRasterA[zeile][0];                       //0056D940-4F
    Inc(zeile);                                                       //0056D94F
  end;
  { Title "Nachfahren von <Name> <Vorname>" from the zeile-1 person. }
  DataModule2.tblPersonen7.FindKey([gChartRasterB[1][3]]);               //0056D961-82
  textHilf := DataModule2.tblPersonen7Name.AsString;                         //0056D987-9F
  sub_00563868(textHilf, nameText);                                        //0056D9A5-AB
  vornameText := DataModule2.tblPersonen7Vornamen.AsString;                     //0056D9BB-D3
  schonVerarbeitet := 'Nachfahren von ' + nameText + ' ' + vornameText;
  ACanvas.TextOut(Round(gNumWert132 * 30) - gIntWert1319,        //0056D9F0-2C
    Round(gNumWert132 * 5) - gIntWert1320, schonVerarbeitet);
  gIntWert138 := 0;                                               //0056DA31-33
  gIntWert136 := 0;                                               //0056DA38-3A
  ZeichneNachfahrenVerbindungen(ACanvas, False);
  { Extrema, boxes, person text, 20 names, photo. }
  zeile := 1;                                                         //0056DF12
  while gChartRasterB[zeile][2] > 0 do begin                          //0056DF17-E9AB loop
    if (gChartRasterB[zeile][1] - gIntWert1313 + gIntWert1320) div (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) > gIntWert138 then //0056DF1C-8E (idiv)
      gIntWert138 := (gChartRasterB[zeile][1] - gIntWert1313 + gIntWert1320) div (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316); //0056DF55-8D (identical recompute)
    if (gChartRasterB[zeile][0] - gIntWert1314 + gIntWert1319) div (gChartXAbstand + gIntWert1311) > gIntWert136 then //0056DF8E-B2 (idiv)
      gIntWert136 := (gChartRasterB[zeile][0] - gIntWert1314 + gIntWert1319) div (gChartXAbstand + gIntWert1311); //0056DFBA-E1 (identical recompute)
    if gChartRasterB[zeile][3] > 0 then begin                         //0056DFE6-EE
      schonVerarbeitet := '';                                               //0056DFF4-FC (@LStrClr)
      if gIntWert122 = 1 then                                     //0056DFFC-E
        schonVerarbeitet := 'DS: ' + IntToStr(gChartRasterB[zeile][3]);       //0056E005-28 ('DS: ')
      if gIntWert123 = 1 then                                     //0056E02D-34
        if Length(ChartBShort(zeile, 152)^) > 0 then begin            //0056E036-3E (len byte cmp)
          if schonVerarbeitet = '' then begin                               //0056E040-7B
            textHilf := 'ID: ' + ChartBShort(zeile, 152)^;                //0056E046-67 (PStrCpy/PStrNCat cl=2C)
            schonVerarbeitet := textHilf;                                       //0056E06D-76 (@LStrFromString)
          end
          else
            schonVerarbeitet := schonVerarbeitet + ' ID: ' + ChartBShort(zeile, 152)^; //0056E07D-AD (@LStrCatN)
        end;
      ACanvas.Font.Size := Round(gGrafikSkala * 9) - 1;            //0056E1F7-11
      ACanvas.TextOut(Round(gChartRasterB[zeile][0] * gNumWert132) + 2, //0056E216-F
        Round((gChartRasterB[zeile][1] - gIntWert135) * gNumWert132) + 1,
        schonVerarbeitet);
      ACanvas.Font.Size := Round(gGrafikSkala * 9);                //0056E264-F0
      DataModule2.tblPersonen7.FindKey([gChartRasterB[zeile][3]]);         //0056E290-A2
      slotZeile := 0;                                                 //0056E2A7-AE ([ebp-10])
      slotIndex := 0;                                                   //0056E2AC-B1 ([ebp-0C])
      repeat                                                        //0056E2B4-79F
        ACanvas.Font.Style := [];                                   //0056E2B4-C0 (TFont.SetStyle byte 0)
        if slotIndex = 0 then                                           //0056E2C5-C9
          ACanvas.Font.Style := [fsBold];                           //0056E2CB-D7 (byte 1)
        if slotIndex = 0 then                                           //0056E2DC-E2
          if RightStr(ChartBAnsi(102 * zeile + 18)^, 1) = '#' then begin //0056E2E2-0C
            ChartBAnsi(102 * zeile + 18)^ := Copy(ChartBAnsi(102 * zeile + 18)^, 1, Length(ChartBAnsi(102 * zeile + 18)^) - 1); //0056E30E-31 (LStrCopy len-1)
            ACanvas.Font.Style := [fsBold];                         //0056E336-42
          end;
        if slotIndex = 1 then                                           //0056E347-4B
          if RightStr(ChartBAnsi(102 * zeile + 19)^, 1) = '#' then begin //0056E34D-77
            ChartBAnsi(102 * zeile + 19)^ := Copy(ChartBAnsi(102 * zeile + 19)^, 1, Length(ChartBAnsi(102 * zeile + 19)^) - 1); //0056E379-9C
            ACanvas.Font.Style := [fsBold];                         //0056E3A1-AD
          end;
        if slotIndex = 2 then                                           //0056E3B2-B6
          if RightStr(ChartBAnsi(102 * zeile + 20)^, 1) = '#' then begin //0056E3B8-E2
            ChartBAnsi(102 * zeile + 20)^ := Copy(ChartBAnsi(102 * zeile + 20)^, 1, Length(ChartBAnsi(102 * zeile + 20)^) - 1); //0056E3E4-:07
            ACanvas.Font.Style := [fsBold];                         //0056E40C-18
          end;
        if slotIndex = 3 then                                           //0056E41D-21
          if RightStr(ChartBAnsi(102 * zeile + 21)^, 1) = '#' then begin //0056E423-4D
            ChartBAnsi(102 * zeile + 21)^ := Copy(ChartBAnsi(102 * zeile + 21)^, 1, Length(ChartBAnsi(102 * zeile + 21)^) - 1); //0056E44F-72
            ACanvas.Font.Style := [fsBold];                         //0056E477-83
          end;
        textHilf := TForm13ViewModel.SichtbarerNameText(ChartBAnsi(102 * zeile + 18 + slotIndex)^);
        textX := ACanvas.TextWidth(textHilf); //0056E488-A3
        textX := Round((gIntWert1311 * gNumWert132 - textX) / 2); //0056E4A3-C4 (fsubrp)
        if (slotIndex = 0) and (Pos(#1, ChartBAnsi(102 * zeile + 18)^) > 0) then
          TextOutPersonenname(ACanvas,
            Round(gChartRasterB[zeile][0] * gNumWert132) + textX,
            Round((gChartRasterB[zeile][1] + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132) + 3,
            ChartBAnsi(102 * zeile + 18)^, [fsBold])
        else
          ACanvas.TextOut(Round(gChartRasterB[zeile][0] * gNumWert132) + textX, //0056E4C7-25
            Round((gChartRasterB[zeile][1] + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132) + 3,
            textHilf);
        Inc(slotZeile);                                               //0056E791 ([ebp-10])
        Inc(slotIndex);                                                 //0056E794 ([ebp-0C])
      until slotIndex = 20;                                             //0056E79B-F (cmp $14)
      ACanvas.Brush.Style := bsClear;                               //0056E52A-32
      ACanvas.Pen.Color := 0;                                       //0056E537-3F
      if ChartBShort(zeile, 193)^ = 'M' then                          //0056E544-5A (@AStrCmp)
        ACanvas.Rectangle(Round(gChartRasterB[zeile][0] * gNumWert132),       //0056E560-F8
          Round(gChartRasterB[zeile][1] * gNumWert132),
          Round((gChartRasterB[zeile][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[zeile][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132));
      if ChartBShort(zeile, 193)^ = 'W' then                          //0056E5FD-13 (@AStrCmp)
        ACanvas.RoundRect(Round(gChartRasterB[zeile][0] * gNumWert132),       //0056E619-B5
          Round(gChartRasterB[zeile][1] * gNumWert132),
          Round((gChartRasterB[zeile][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[zeile][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132), 15, 15);
      if ChartBShort(zeile, 193)^ = 'X' then begin                    //0056E6BA-D0 (@AStrCmp)
        ACanvas.Pen.Color := 0;                                     //0056E6D6-DE
        ACanvas.RoundRect(Round(gChartRasterB[zeile][0] * gNumWert132),       //0056E6E3-7F
          Round(gChartRasterB[zeile][1] * gNumWert132),
          Round((gChartRasterB[zeile][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[zeile][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132), 15, 15);
      end;
      ACanvas.Pen.Color := 0;                                       //0056E784-8C
      if gSuchZaehler = 1 then begin                               //0056E7A5-AC
        if ChartBShort(zeile, 322)^ > ' ' then begin                  //0056E7B2-C3 (@PStrCmp vs ' ', jbe skip)
          img := TImage.Create(Self);                               //0056E7C9-D3 (AOwner)
          textHilf := ChartBShort(zeile, 322)^;                           //0056E7DA-EC (@LStrFromString)
          img.Picture.LoadFromFile(textHilf);                           //0056E7EC-F8
          jpegFlag := img.Picture.Graphic is TJPEGImage;            //0056E7FD-11
          if jpegFlag then begin                                    //0056E814-18
            ratio := img.Height / img.Picture.Graphic.Height;       //0056E81A-3B (fdivrp)
            img.Width := Round(img.Picture.Graphic.Width * ratio);  //0056E83F-6B
          end;
          q1 := Round((gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5); //0056E870-9B (shl 2, fdiv 5)
          q2 := Round(img.Width / img.Height * ((gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5)); //0056E8CD-90
          aRect := Rect(Round((gChartRasterB[zeile][0] + 4) * gNumWert132),   //ALeft  0056E957-:6F
            Round((gChartRasterB[zeile][1] + 2) * gNumWert132),              //ATop   0056E93C-56
            Round((gChartRasterB[zeile][0] + q2) * gNumWert132),             //ARight 0056E925-38
            Round((gChartRasterB[zeile][1] + q1) * gNumWert132));            //ABottom 0056E8C8-:0D
          img.Proportional := True;                                 //0056E97B-7F
          ACanvas.StretchDraw(aRect, img.Picture.Graphic);          //0056E984-93
          img.Free;                                                 //0056E998-9A
        end;
      end;
    end;
    Inc(zeile);                                                       //0056E99F
  end;
  scrVertikal.Max := (gIntWert136 + 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314; //0056E9B1-C5
  scrHorizontal.Max := (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) * gIntWert138 + gIntWert1313; //0056E9DA-06
  Screen.Cursor := crDefault;                                       //0056EA14-1D
end;

procedure TForm13.nz2(ACanvas: TCanvas); //0056EB10
{ The relationship paths are shared with nz1 and transposed for this view. }
var
  zeile, verschiebung, textX, slotZeile, slotIndex: Integer;      // [ebp-14]=[ebp-10]=[ebp-0C]
  nameText, vornameText, textHilf, schonVerarbeitet: AnsiString;         // [ebp-154..]/[ebp-1C]
  img: TImage;                                     // edi in the photo block
  q1, q2: Integer;
  ratio: Extended;                                 // [ebp-1D4]
  jpegFlag: Boolean;                               // [ebp-1D]
  aRect: TRect;                                    // [ebp-34]
begin
  Screen.Cursor := crHourGlass;                                     //0056EB3C-47
  pntGrafik.Canvas.Brush.Color := $FFFFFF;                          //0056EB4C-63
  pntGrafik.Canvas.FillRect(Rect(0, 0, pntGrafik.Width, pntGrafik.Height)); //0056EB68-8E
  gIntWert1319 := 0;                                               //0056EB93-95
  gIntWert1320 := 0;                                               //0056EB9A-9C
  if pntGrafik.Canvas = ACanvas then begin                          //0056EBA1-B3
    gIntWert1319 := scrVertikal.Position;                           //0056EBB5-C4
    gIntWert1320 := scrHorizontal.Position;                           //0056EBC9-D8
  end;
  { Copy grid A -> grid B (rescaled, identical to nz1). }
  zeile := 1;                                                         //0056EBDD
  while gChartRasterA[zeile][2] > 0 do begin                          //0056EBE2-DB7 loop
    DataModule2.tblPersonen7.FindKey([gChartRasterA[zeile][3]]);           //0056EBE7-C07
    gChartRasterB[zeile][2] := gChartRasterA[zeile][2];                 //0056EC0C-13
    gChartRasterB[zeile][3] := gChartRasterA[zeile][3];                 //0056EC1A-21
    gChartRasterB[zeile][5] := gChartRasterA[zeile][5];                 //0056EC28-2F
    textHilf := UpperCase(ChartAShort(zeile, 193)^);                      //0056EC36-54
    ChartBShort(zeile, 193)^ := textHilf;                                 //0056EC6F-7E
    gChartRasterB[zeile][7] := gChartRasterA[zeile][7];                 //0056EC83-8A
    gChartRasterB[zeile][8] := gChartRasterA[zeile][8];                 //0056EC91-98
    for verschiebung := 0 to 19 do                                         //0056EC9F-B9 (@CopyArray 20 dwords)
      ChartBAnsi(102 * zeile + 18 + verschiebung)^ := ChartAAnsi(102 * zeile + 18 + verschiebung)^;
    ChartBShort(zeile, 152)^ := ChartAShort(zeile, 152)^;               //0056ECBE-CE (@PStrNCpy cl=28)
    gChartRasterB[zeile][9] := gChartRasterA[zeile][9];                 //0056ECD3-DA
    gChartRasterB[zeile][10] := gChartRasterA[zeile][10];               //0056ECE1-E8
    gChartRasterB[zeile][11] := gChartRasterA[zeile][11];               //0056ECEF-F6
    ChartBShort(zeile, 322)^ := ChartAShort(zeile, 322)^;               //0056ECFD-0A (@PStrNCpy cl=50)
    gChartRasterB[zeile][12] := gChartRasterA[zeile][12];               //0056ED0F-16
    gChartRasterB[zeile][0] := (gChartRasterA[zeile][0] - 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314 - gIntWert1319; //0056ED1D-43
    gChartRasterB[zeile][1] := (gChartRasterA[zeile][1] - 1) * (gIntWert1322 * gIntWert135 + gIntWert135 + gChartYAbstand + gIntWert1316) + gIntWert1313 - gIntWert1320; //0056ED4A-83
    if gChartRasterA[zeile][0] > gIntWert137 then                   //0056ED8A-94
      gIntWert137 := gChartRasterA[zeile][0];                       //0056ED9C-A6
    Inc(zeile);                                                       //0056EDAB
  end;
  { Title "Nachfahren von <Name> <Vorname>" from the zeile-1 person. }
  DataModule2.tblPersonen7.FindKey([gChartRasterB[1][3]]);               //0056EDBD-D9
  textHilf := DataModule2.tblPersonen7Name.AsString;                         //0056EDE3-FB
  sub_00563868(textHilf, nameText);                                        //0056EE01-07
  vornameText := DataModule2.tblPersonen7Vornamen.AsString;                     //0056EE17-2F
  schonVerarbeitet := 'Nachfahren von ' + nameText + ' ' + vornameText;
  ACanvas.TextOut(Round(gNumWert132 * 30) - gIntWert1319,        //0056EE45-83
    Round(gNumWert132 * 5) - gIntWert1320, schonVerarbeitet);
  gIntWert138 := 0;                                               //0056EE8D-8F
  gIntWert136 := 0;                                               //0056EE94-96
  ZeichneNachfahrenVerbindungen(ACanvas, True);
  { Extrema, boxes, person text, 20 names, photo. }
  zeile := 1;                                                         //0056F0E3
  ACanvas.Pen.Color := 0;                                           //0056F0E8-F0
  while gChartRasterB[zeile][2] > 0 do begin                          //0056F0F5-128 loop
    if gChartRasterB[zeile][5] > gIntWert138 then                   //0056F6F8-05
      gIntWert138 := gChartRasterB[zeile][5];                       //0056F707-16 (plain d5 max!)
    if (gChartRasterB[zeile][0] - gIntWert1314 + gIntWert1319) div (gChartXAbstand + gIntWert1311) > gIntWert136 then //0056F716-3A (idiv)
      gIntWert136 := (gChartRasterB[zeile][0] - gIntWert1314 + gIntWert1319) div (gChartXAbstand + gIntWert1311); //0056F742-78 (identical recompute)
    if gChartRasterB[zeile][3] > 0 then begin                         //0056F76E-76
      schonVerarbeitet := '';                                               //0056F77C-7F (@LStrClr)
      if gIntWert122 = 1 then                                     //0056F784-8B
        schonVerarbeitet := 'DS: ' + IntToStr(gChartRasterB[zeile][3]);       //0056F78D-B0 ('DS: ')
      if gIntWert123 = 1 then                                     //0056F7B5-BC
        if Length(ChartBShort(zeile, 152)^) > 0 then begin            //0056F7BE-C6 (len byte cmp)
          if schonVerarbeitet = '' then begin                               //0056F7C8-C
            textHilf := 'ID: ' + ChartBShort(zeile, 152)^;                //0056F7CE-F5 (PStrCpy/PStrNCat cl=2C)
            schonVerarbeitet := textHilf;                                       //0056F7F5-:0 (LStrFromString)
          end
          else
            schonVerarbeitet := schonVerarbeitet + ' ID: ' + ChartBShort(zeile, 152)^; //0056F805-30 (@LStrCatN)
        end;
      ACanvas.Font.Size := Round(gGrafikSkala * 9) - 1;            //0056F97F-9F
      ACanvas.TextOut(Round(gChartRasterB[zeile][0] * gNumWert132) + 2, //0056F99E-E7
        Round((gChartRasterB[zeile][1] - gIntWert135) * gNumWert132) + 1,
        schonVerarbeitet);
      ACanvas.Font.Size := Round(gGrafikSkala * 9);                //0056F9EC-05
      DataModule2.tblPersonen7.FindKey([gChartRasterB[zeile][3]]);         //0056FA0A-2A
      slotZeile := 0;                                                 //0056FA2F-31 ([ebp-10])
      slotIndex := 0;                                                   //0056FA34-36 ([ebp-0C])
      repeat                                                        //0056FA39-FF23
        ACanvas.Font.Style := [];                                   //0056FA3C-48 (TFont.SetStyle byte 0)
        if slotIndex = 0 then                                           //0056FA4D-51
          ACanvas.Font.Style := [fsBold];                           //0056FA53-5F
        if slotIndex = 0 then                                           //0056FA64-68
          if RightStr(ChartBAnsi(102 * zeile + 18)^, 1) = '#' then begin //0056FA6A-94
            ChartBAnsi(102 * zeile + 18)^ := Copy(ChartBAnsi(102 * zeile + 18)^, 1, Length(ChartBAnsi(102 * zeile + 18)^) - 1); //0056FA96-B9 (LStrCopy len-1)
            ACanvas.Font.Style := [fsBold];                         //0056FABE-CA
          end;
        if slotIndex = 1 then                                           //0056FACF-D3
          if RightStr(ChartBAnsi(102 * zeile + 19)^, 1) = '#' then begin //0056FAD5-FF
            ChartBAnsi(102 * zeile + 19)^ := Copy(ChartBAnsi(102 * zeile + 19)^, 1, Length(ChartBAnsi(102 * zeile + 19)^) - 1); //0056FB01-24
            ACanvas.Font.Style := [fsBold];                         //0056FB29-35
          end;
        if slotIndex = 2 then                                           //0056FB3A-3E
          if RightStr(ChartBAnsi(102 * zeile + 20)^, 1) = '#' then begin //0056FB40-6A
            ChartBAnsi(102 * zeile + 20)^ := Copy(ChartBAnsi(102 * zeile + 20)^, 1, Length(ChartBAnsi(102 * zeile + 20)^) - 1); //0056FB6C-:8F
            ACanvas.Font.Style := [fsBold];                         //0056FB94-A0
          end;
        if slotIndex = 3 then                                           //0056FBA5-A9
          if RightStr(ChartBAnsi(102 * zeile + 21)^, 1) = '#' then begin //0056FBAB-D5
            ChartBAnsi(102 * zeile + 21)^ := Copy(ChartBAnsi(102 * zeile + 21)^, 1, Length(ChartBAnsi(102 * zeile + 21)^) - 1); //0056FBD7-FA
            ACanvas.Font.Style := [fsBold];                         //0056FBFF-:0B
          end;
        textHilf := TForm13ViewModel.SichtbarerNameText(ChartBAnsi(102 * zeile + 18 + slotIndex)^);
        textX := ACanvas.TextWidth(textHilf); //0056FC10-25
        textX := Round((gIntWert1311 * gNumWert132 - textX) / 2); //0056FC2B-4C (fsubrp)
        if (slotIndex = 0) and (Pos(#1, ChartBAnsi(102 * zeile + 18)^) > 0) then
          TextOutPersonenname(ACanvas,
            Round(gChartRasterB[zeile][0] * gNumWert132) + textX,
            Round((gChartRasterB[zeile][1] + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132) + 3,
            ChartBAnsi(102 * zeile + 18)^, [fsBold])
        else
          ACanvas.TextOut(Round(gChartRasterB[zeile][0] * gNumWert132) + textX, //0056FC4F-AB
            Round((gChartRasterB[zeile][1] + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132) + 3,
            textHilf);
        Inc(slotZeile);                                               //0056FF19 ([ebp-10])
        Inc(slotIndex);                                                 //0056FF1C ([ebp-0C])
      until slotIndex = 20;                                             //0056FF23-7 (cmp $14)
      ACanvas.Brush.Style := bsClear;                               //0056FCB2-BA
      ACanvas.Pen.Color := 0;                                       //0056FCBF-C7
      if ChartBShort(zeile, 193)^ = 'M' then                          //0056FCCC-E2 (@AStrCmp)
        ACanvas.Rectangle(Round(gChartRasterB[zeile][0] * gNumWert132),       //0056FCE8-80
          Round(gChartRasterB[zeile][1] * gNumWert132),
          Round((gChartRasterB[zeile][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[zeile][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132));
      if ChartBShort(zeile, 193)^ = 'W' then                          //0056FD85-96 (@AStrCmp)
        ACanvas.RoundRect(Round(gChartRasterB[zeile][0] * gNumWert132),       //0056FDA1-:3D
          Round(gChartRasterB[zeile][1] * gNumWert132),
          Round((gChartRasterB[zeile][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[zeile][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132), 15, 15);
      if ChartBShort(zeile, 193)^ = 'X' then begin                    //0056FE42-58 (@AStrCmp)
        ACanvas.Pen.Color := 0;                                     //0056FE5E-66
        ACanvas.RoundRect(Round(gChartRasterB[zeile][0] * gNumWert132),       //0056FE6B-:07
          Round(gChartRasterB[zeile][1] * gNumWert132),
          Round((gChartRasterB[zeile][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[zeile][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132), 15, 15);
      end;
      ACanvas.Pen.Color := 0;                                       //0056FF0C-14
      if gSuchZaehler = 1 then begin                               //0056FF2D-34
        if ChartBShort(zeile, 322)^ > ' ' then begin                  //0056FF3A-4B (@PStrCmp vs ' ', jbe skip)
          img := TImage.Create(Self);                               //0056FF51-60 (AOwner)
          textHilf := ChartBShort(zeile, 322)^;                           //0056FF62-74 (@LStrFromString)
          img.Picture.LoadFromFile(textHilf);                           //0056FF74-80
          jpegFlag := img.Picture.Graphic is TJPEGImage;            //0056FF85-9C
          if jpegFlag then begin                                    //0056FF9C-A0
            ratio := img.Height / img.Picture.Graphic.Height;       //0056FFA2-C1 (fdivrp)
            img.Width := Round(img.Picture.Graphic.Width * ratio);  //0056FFC7-F3
          end;
          q1 := Round((gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5); //0056FFF8-23 (shl 2, fdiv 5)
          q2 := Round(img.Width / img.Height * ((gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5)); //00570055-85
          aRect := Rect(Round((gChartRasterB[zeile][0] + 4) * gNumWert132),   //ALeft  005700DF-:F7
            Round((gChartRasterB[zeile][1] + 2) * gNumWert132),              //ATop   005700C1-E
            Round((gChartRasterB[zeile][0] + q2) * gNumWert132),             //ARight 005700AD-C0
            Round((gChartRasterB[zeile][1] + q1) * gNumWert132));            //ABottom 00570050-:0D
          img.Proportional := True;                                 //00570103-07
          ACanvas.StretchDraw(aRect, img.Picture.Graphic);          //0057010C-20
          img.Free;                                                 //00570120-22
        end;
      end;
    end;
    Inc(zeile);                                                       //00570127
  end;
  scrVertikal.Max := (gIntWert136 + 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314; //00570139-4E
  scrHorizontal.Max := (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) * gIntWert138 + gIntWert1313; //00570162-8E
  Screen.Cursor := crDefault;                                       //0057019C-A5
end;

procedure TForm13.schieb_vm1;
var
  maxWert, zeilenIndex, dwordWert, spaltenIndex, schiebIndex, quellIndex, basisIndex: Integer;
begin
  { 00568528: first scan grid B rows (while row[r].dword[2] > 0,
    anchor [zeilenIndex*8+19764CC] = flat idx 102*zeilenIndex+2) to find maxWert = the
    maximum of row dword[5]; then for schiebIndex = 1 .. maxWert-1 walk all rows
    and shift row dword[1] ([zeilenIndex-8] on the 1976668 anchor = row[r][3]): }
  gIntWert138 := 0;                                 //0056852C-2E
  maxWert := 0;
  zeilenIndex := 1;                                           //00568535
  while gChartRasterB[zeilenIndex][2] > 0 do                  //00568550-5B
  begin
    if maxWert < gChartRasterB[zeilenIndex][5] then               //0056853C-48
      maxWert := gChartRasterB[zeilenIndex][5];
    Inc(zeilenIndex);
  end;
  quellIndex := maxWert - 1;                                     //0056855D-F
  while quellIndex > 0 do                                    //00568560-20
  begin
    schiebIndex := 1;                                         //00568568
    for dwordWert := 1 to gIntWert1315 do                  //0056856D-18
    begin
      if gChartRasterB[dwordWert][3] > 0 then               //00568580-83
      begin
        if schiebIndex = gChartRasterB[dwordWert][5] then           //00568589-8C
        begin
          spaltenIndex := gChartRasterB[dwordWert][6];               //0056858E
          if spaltenIndex > 0 then                             //00568591-93
            gChartRasterB[dwordWert][1] :=                  //00568595-9F
              ChartBFlat(102 * spaltenIndex + 1)
          else
          begin
            spaltenIndex := gChartRasterB[dwordWert][7];             //005685A4
            if spaltenIndex > 0 then
              gChartRasterB[dwordWert][1] :=                //005685A4-B5
                ChartBFlat(102 * spaltenIndex + 1);
          end;
        end
        else if (gChartRasterB[dwordWert][6] = 0) and       //005685BA-C4
                (gChartRasterB[dwordWert][7] = 0) and
                (maxWert > gChartRasterB[dwordWert][5]) and     //005685C6-C9 jle
                (gChartRasterB[dwordWert][5] = gChartRasterB[dwordWert - 1][5]) and //005685CD-D3
                (gChartRasterB[dwordWert][3] > 0) and       //005685D5-D8
                (gChartRasterB[dwordWert - 1][3] > 0) and   //005685DA-E1
                (gChartRasterB[dwordWert - 1][4] >= gChartRasterB[dwordWert][1]) then //005685E3-EC jl
        begin
          basisIndex := gChartRasterB[dwordWert - 1][4];           //005685E3
          spaltenIndex := gIntWert1322 * gIntWert135 +       //005685EE-607
                 gIntWert135 + gChartXAbstand +
                 gIntWert1316 + basisIndex;
          gChartRasterB[dwordWert][1] := spaltenIndex;               //0056860D-0F
        end;
      end;
    end;
    Dec(quellIndex);                                         //0056861F
  end;
end;

procedure TForm13.schieb_vm;
var
  anzahlDurchlaeufe, schiebIndex, zeilenIndex, zellWert, zielIndex: Integer;
begin
  { 0056862C: like schieb_vm1, but the outer count is 011AE328-1 and
    the row dword[0] ([zeilenBasis-0C]) is shifted instead of dword[1]. }
  anzahlDurchlaeufe := gIntWert139 - 1;                           //0056862F-35
  while anzahlDurchlaeufe > 0 do
  begin
    schiebIndex := 1;                                         //0056863E
    for zeilenIndex := 1 to gIntWert1315 do                  //00568643-DB
    begin
      if gChartRasterB[zeilenIndex][3] > 0 then               //00568656-59
      begin
        if schiebIndex = gChartRasterB[zeilenIndex][5] then           //0056865B-5E
        begin
          zellWert := gChartRasterB[zeilenIndex][6];               //00568660
          if zellWert > 0 then
            gChartRasterB[zeilenIndex][0] :=                  //00568667-71
              ChartBFlat(102 * zellWert)
          else
          begin
            zellWert := gChartRasterB[zeilenIndex][7];             //00568676
            if zellWert > 0 then
              gChartRasterB[zeilenIndex][0] :=                //00568676-87
                ChartBFlat(102 * zellWert);
          end;
        end
        else if (gChartRasterB[zeilenIndex][6] = 0) and       //0056868C-96
                (gChartRasterB[zeilenIndex][7] = 0) and
                (gChartRasterB[zeilenIndex][5] < gIntWert139) and    //00568698-A1 jge
                (gChartRasterB[zeilenIndex][5] = gChartRasterB[zeilenIndex - 1][5]) and //005686A3-A9
                (gChartRasterB[zeilenIndex][3] > 0) and       //005686AB-AE
                (gChartRasterB[zeilenIndex - 1][3] > 0) and   //005686B0-B7
                (gChartRasterB[zeilenIndex - 1][0] >= gChartRasterB[zeilenIndex][0]) then //005686B9-C2 jl
        begin
          zielIndex := gChartRasterB[zeilenIndex - 1][0];           //005686B9
          gChartRasterB[zeilenIndex][0] := zielIndex +              //005686C4-D2
            gIntWert1311 + gChartXAbstand;
        end;
      end;
    end;
    Dec(anzahlDurchlaeufe);                                         //005686E2
  end;
end;

procedure TForm13.scrVertikalChange(Sender: TObject);
begin
  { 00572484: Scrollbalken 1 -> Graphik neu zeichnen. }
  pntGrafik.Refresh;
end;

procedure TForm13.scrHorizontalChange(Sender: TObject);
begin
  { 00572490: Scrollbalken 2 -> Graphik neu zeichnen. }
  pntGrafik.Refresh;
end;

procedure TForm13.nr1;
var
  zeile, kindIndex, startIndex, anzahl, generation, verarbeiteteZeile: Integer;
begin
  { 0056C0D4: Nachfahren-Graph 'Nachgr1' vorbereiten (nr1). Devil of
    the listing: rows of grid A are 408-byte records; verarbeiteteZeile in the
    listing is the zeile number and [edi + 408*verarbeiteteZeile + off] = zeile verarbeiteteZeile at
    in-zeile offset off (edi anchors zeile 1, so K>0 relative terms move
    one zeile up). Recon uses the flat dword helpers with flat index
    102*zeile + off/4 plus ChartAShort for bytes 316/318/320. |
    Stack locals: [esp+14] = loop counter (anzahl), [esp+18] = pen
    width, [esp] = Self. }
  gIntWert1314 := Round(gGrafikSkala * 45);                       //0056C0E7-F8
  gIntWert1313 := 30;                                              //0056C0FD
  gChartXAbstand := Round(gGrafikSkala * 90);
  gChartYAbstand := Round(gGrafikSkala * 20);                       //0056C11D
  gIntWert1311 := Round(gGrafikSkala * 120) + gIntWert1312;      //0056C133-4A
  Screen.Cursor := crHourGlass;                                     //0056C14F-5A
  gIntWert1319 := 0;                                               //0056C15F-8
  gIntWert1320 := 0;                                               //0056C166
  if pntGrafik.Canvas = gObjTextWert13 then begin                    //0056C16D-82
    gIntWert1319 := scrVertikal.Position;                           //0056C184-A1
    gIntWert1320 := scrHorizontal.Position;                           //0056C1A7
  end;
  gIntWert1316 := 0;                                               //0056C1AC-B2
  gIntWert1322 := 0;                                               //0056C1B3-B5
  gIntWert135 := 0;                                               //0056C1BA-C0
  gObjTextWert13.Font.Name := 'Arial';                               //0056C1C1-E
  gObjTextWert13.Font.Size := Round(gGrafikSkala * 9);              //0056C1D3-E6
  gIntWert135 := -gObjTextWert13.Font.Height + 2;                  //0056C1F3-7
  pntGrafik.Canvas.Font.Size := Round(gGrafikSkala * 9);           //0056C20A-30
  gIntWert135 := -pntGrafik.Canvas.Font.Height + 2;               //0056C234-8
  gNumWert132 := 1.0;                                             //0056C255

  if Printer.Canvas = gObjTextWert13 then begin                      //0056C270-9
    gNumWert132 := 0.6;                                           //0056C286-9A
    Printer.Canvas.Font.Name := 'Arial';                            //0056C2A3-D
    Printer.Canvas.Font.Size := Round(gGrafikSkala * 9);           //0056C2BA-D9
    anzahl := pntGrafik.Canvas.Pen.Width;                            //0056C2E1-F3
    Printer.Canvas.Pen.Width := Round(anzahl * gNumWert132);       //0056C2FC-3F
  end;
  if pntGrafik.Canvas <> gObjTextWert13 then                         //0056C321-8
    gNumWert132 := 1.13;                                          //0056C338-F

  DataModule2.tblPersonen7.IndexName := '';                              //0056C355-64

  { 0056C369-C426: reset the 20 AnsiString slots per zeile, replay the
   ameron zeile data via Table17->memein, and run zerleg for each zeile. }
  zeile := 1;
  while ChartAFlat(102 * zeile + 2) > 0 do begin                      //0056C427-32
    for startIndex := 0 to 19 do begin                                      //0056C373-A2
      ChartSlotAnsi(startIndex)^ := '';
      ChartAAnsi(102 * zeile + 18 + startIndex)^ := '';
    end;
    DataModule2.tblPersonen7.FindKey([ChartAFlat(102 * zeile + 3)]);       //0056C3A4-CA
    memein(ChartAFlat(102 * zeile + 11));                             //0056C3CF-D9
    zerleg(gIntWert1311, gIntWert135, gObjTextWert13);            //0056C3DE-F4
    for startIndex := 0 to 19 do begin                                      //0056C3F9-24
      ChartAAnsi(102 * zeile + 18 + startIndex)^ := ChartSlotAnsi(startIndex)^;
    end;
    Inc(zeile);                                                       //0056C426
  end;

  if gSuchZaehler = 1 then                                          //0056C438-F
    gIntWert1316 := Round(((gIntWert1322 * gIntWert135) +        //0056C441-E
      gIntWert135) * 4 / 5);

  { 0056C46D-C52B: pass 1 - replace d7 Vater person numbers by the
    zeile index carrying the same Nummer (d3); the '*' ShortStrings at
    bytes 316/318/320 remember already processed rows. }
  zeile := 1;
  while ChartAFlat(102 * zeile + 2) > 0 do begin                      //0056C508-25
    kindIndex := 1;
    while ChartAFlat(102 * kindIndex + 2) > 0 do begin                  //0056C47C-C52B
      if (ChartAFlat(102 * kindIndex + 7) > 0) and                      //0056C481-9F
         (ChartAFlat(102 * kindIndex + 7) = ChartAFlat(102 * zeile + 3)) and
         (ChartAShort(kindIndex, 316)^ <> '*') then begin               //0056C4A1-B4
        SetChartAFlat(102 * kindIndex + 7, zeile);                        //0056C4BA-94 mov 2A01
        ChartAShort(kindIndex, 316)^ := '*';
      end;
      { 0056C4C4-C51A: same for the mother d8/b318. }
      if (ChartAFlat(102 * kindIndex + 8) > 0) and
         (ChartAFlat(102 * kindIndex + 8) = ChartAFlat(102 * zeile + 3)) and
         (ChartAShort(kindIndex, 318)^ <> '*') then begin
        SetChartAFlat(102 * kindIndex + 8, zeile);
        ChartAShort(kindIndex, 318)^ := '*';
      end;
      Inc(kindIndex);
    end;
    Inc(zeile);
  end;

  { 0056C52B-C599: pass 2 - same scan over the partner link d10; the
    partner zeile index is ebx-1 here. }
  zeile := 1;
  while ChartAFlat(102 * zeile + 2) > 0 do begin                      //0056C580-B
    kindIndex := 1;
    while ChartAFlat(102 * kindIndex + 2) > 0 do begin                  //0056C537-C
      if (ChartAFlat(102 * kindIndex + 10) > 0) and                     //0056C539-67
         (ChartAFlat(102 * kindIndex + 10) = ChartAFlat(102 * zeile + 3)) and
         (ChartAShort(kindIndex, 320)^ <> '*') then begin               //0056C559-C
        SetChartAFlat(102 * kindIndex + 10, kindIndex - 1);                 //0056C56E-8
        ChartAShort(kindIndex, 320)^ := '*';
      end;
      Inc(kindIndex);
    end;
    Inc(zeile);
  end;

  { 0056C59B-C732: column alignment. Anchor conversions: [eax] = d5,
    [eax-10] = d1, [eax+8] = d7, [eax+0C] = d8 of the current zeile;
    [eax+198] = d1 of the next zeile, [eax+1A8] = its d5. The inner
    kindIndex terms [edi+W-17C/-178] = d7/d8 and [edi+W-194] = d1 of zeile
    W. Level ecx runs over generations. }
  if gIntWert139 >= 3 then begin                                  //0056C59B-A8
    anzahl := gIntWert139 - 3 + 1;                                 //0056C5A8-C
    generation := 3;                                                       //0056C5BB
    repeat
      verarbeiteteZeile := 0;                                                     //0056C5C0
      if gIntWert139 >= 3 then begin                              //0056C5C2-A
        for zeile := 1 to gIntWert1315 do begin                      //0056C5D9-56
          if (ChartAFlat(102 * zeile + 5) = generation) and                  //0056C5DC-E8
             (verarbeiteteZeile <> ChartAFlat(102 * zeile + 7)) and
             (verarbeiteteZeile <> ChartAFlat(102 * zeile + 8)) then begin
            { childs carrying d7 }
            if (ChartAFlat(102 * zeile + 7) > 0) and                  //0056C5EA-1A
               ((ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 7) > 0) or
                (ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 8) > 0)) then begin
              verarbeiteteZeile := ChartAFlat(102 * zeile + 1);                     //0056C610
              SetChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 1, verarbeiteteZeile);
              verarbeiteteZeile := ChartAFlat(102 * zeile + 7);                     //0056C61A
            end;
            { the same for d8/mother childs }
            if (ChartAFlat(102 * zeile + 8) > 0) and                  //0056C61D-D
               ((ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 7) > 0) or
                (ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 8) > 0)) then begin
              verarbeiteteZeile := ChartAFlat(102 * zeile + 1);                     //0056C63F-6
              SetChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 1, verarbeiteteZeile);
              verarbeiteteZeile := ChartAFlat(102 * zeile + 8);                     //0056C64D
            end;
          end;
        end;
      end;
      { 0056C658-8C: push overlapping siblings of the same generation
        one column right. }
      for zeile := 1 to gIntWert1315 do begin                        //0056C658-8C
        verarbeiteteZeile := ChartAFlat(102 * zeile + 1);                           //0056C665
        if (ChartAFlat(102 * zeile + 5) > 1) and                      //0056C66A-F
           (ChartAFlat(102 * zeile + 5) = ChartAFlat(102 * (zeile + 1) + 5)) and
           (verarbeiteteZeile >= ChartAFlat(102 * (zeile + 1) + 1)) then begin      //0056C677-C
          Inc(verarbeiteteZeile);                                                 //0056C67F
          SetChartAFlat(102 * (zeile + 1) + 1, verarbeiteteZeile);                  //0056C680
        end;
      end;
      { 0056C68E-F5: second pass - parent d1 onto the kindIndex column. }
      for zeile := 1 to gIntWert1315 do begin                        //0056C68E-F5
        if ChartAFlat(102 * zeile + 5) = generation then begin               //0056C69B-D
          if (ChartAFlat(102 * zeile + 7) > 0) and                    //0056C69F-F
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 8) > 0)) then
            SetChartAFlat(102 * zeile + 1,                            //0056C6BD-6
              ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 1));
          if (ChartAFlat(102 * zeile + 8) > 0) and                    //0056C6C7-E5
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 8) > 0)) then
            SetChartAFlat(102 * zeile + 1,                            //0056C6E5-C
              ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 1));
        end;
      end;
      { 0056C6F7-2B: horizontal push again. }
      for zeile := 1 to gIntWert1315 do begin
        verarbeiteteZeile := ChartAFlat(102 * zeile + 1);
        if (ChartAFlat(102 * zeile + 5) > 1) and
           (ChartAFlat(102 * zeile + 5) = ChartAFlat(102 * (zeile + 1) + 5)) and
           (verarbeiteteZeile >= ChartAFlat(102 * (zeile + 1) + 1)) then begin
          Inc(verarbeiteteZeile);
          SetChartAFlat(102 * (zeile + 1) + 1, verarbeiteteZeile);
        end;
      end;
      Inc(generation);                                                     //0056C72D-2
      Dec(anzahl);                                                   //0056C72E-32
    until anzahl <= 0;
  end;

  { 0056C738-C7C7: single scan - parent d1 onto kindIndex column for the
    generations 3..anzahl-2. }
  if gIntWert139 >= 3 then begin
    anzahl := gIntWert139 - 3;                                     //0056C745-A
    anzahl := anzahl + 1;                                             //0056C74F
    generation := 3;                                                       //0056C754
    repeat
      for zeile := 1 to gIntWert1315 do begin                        //0056C759-C0
        if ChartAFlat(102 * zeile + 5) = generation then begin               //0056C766-C
          if (ChartAFlat(102 * zeile + 7) > 0) and                    //0056C76A-F
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 8) > 0)) then
            SetChartAFlat(102 * zeile + 1,                            //0056C788-F
              ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 1));
          if (ChartAFlat(102 * zeile + 8) > 0) and                    //0056C792-B
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 8) > 0)) then
            SetChartAFlat(102 * zeile + 1,                            //0056C7B0-7
              ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 1));
        end;
      end;
      Inc(generation);                                                     //0056C7C2-3
      Dec(anzahl);
    until anzahl <= 0;
  end;

  { 0056C7C9-C805: horizontal push once more. }
  for zeile := 1 to gIntWert1315 do begin
    verarbeiteteZeile := ChartAFlat(102 * zeile + 1);
    if (ChartAFlat(102 * zeile + 5) > 1) and
       (ChartAFlat(102 * zeile + 5) = ChartAFlat(102 * (zeile + 1) + 5)) and
       (verarbeiteteZeile >= ChartAFlat(102 * (zeile + 1) + 1)) then begin
      Inc(verarbeiteteZeile);
      SetChartAFlat(102 * (zeile + 1) + 1, verarbeiteteZeile);
    end;
  end;

  { 0056C807-C8D1: alignment from generation 2 upward. }
  if gIntWert139 >= 2 then begin                                  //0056C807-E
    anzahl := gIntWert139 - 2 + 1;                                 //0056C814-3
    generation := 2;                                                       //0056C827
    repeat
      for zeile := 1 to gIntWert1315 do begin                        //0056C82C-93
        if ChartAFlat(102 * zeile + 5) = generation then begin               //0056C839-A
          if (ChartAFlat(102 * zeile + 7) > 0) and                    //0056C83D-5
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 8) > 0)) then
            SetChartAFlat(102 * zeile + 1,                            //0056C85B-4
              ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 1));
          if (ChartAFlat(102 * zeile + 8) > 0) and                    //0056C865-D
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 8) > 0)) then
            SetChartAFlat(102 * zeile + 1,                            //0056C883-A
              ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 1));
        end;
      end;
      { 0056C895-CC: push. }
      for zeile := 1 to gIntWert1315 do begin
        verarbeiteteZeile := ChartAFlat(102 * zeile + 1);
        if (ChartAFlat(102 * zeile + 5) > 1) and
           (ChartAFlat(102 * zeile + 5) = ChartAFlat(102 * (zeile + 1) + 5)) and
           (verarbeiteteZeile >= ChartAFlat(102 * (zeile + 1) + 1)) then begin
          Inc(verarbeiteteZeile);
          SetChartAFlat(102 * (zeile + 1) + 1, verarbeiteteZeile);
        end;
      end;
      Inc(generation);                                                     //0056C8CC-D1
      Dec(anzahl);
    until anzahl <= 0;
  end;

  { 0056C8D7-C98C: children adopt the parent's column, generations
    from gIntWert139 downto 2. verarbeiteteZeile = the last processed kindIndex zeile. }
  verarbeiteteZeile := 0;                                                         //0056C8D7-9
  if gIntWert139 >= 2 then begin                                  //0056C8D9-F
    generation := gIntWert139;                                           //0056C8E6-E
    repeat
      for zeile := 1 to gIntWert1315 do begin                        //0056C906-7D
        if (ChartAFlat(102 * zeile + 5) = generation) and                    //0056C909-B
           (verarbeiteteZeile <> ChartAFlat(102 * zeile + 7)) and
           (verarbeiteteZeile <> ChartAFlat(102 * zeile + 8)) then begin
          if (ChartAFlat(102 * zeile + 7) > 0) and                    //0056C90D-39
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 8) > 0)) then begin
            SetChartAFlat(102 * ChartAFlat(102 * zeile + 7) + 1,      //0056C939-8
              ChartAFlat(102 * zeile + 1));
            verarbeiteteZeile := ChartAFlat(102 * zeile + 7);                       //0056C947
          end;
          if (ChartAFlat(102 * zeile + 8) > 0) and                    //0056C94A-7A
             ((ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 7) > 0) or
              (ChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 8) > 0)) then begin
            SetChartAFlat(102 * ChartAFlat(102 * zeile + 8) + 1,      //0056C96C-A
              ChartAFlat(102 * zeile + 1));
            verarbeiteteZeile := ChartAFlat(102 * zeile + 8);                       //0056C97A
          end;
        end;
      end;
      Dec(generation);                                                     //0056C988-C
    until generation <= 1;
  end;

  { 0056C992-C9CE: final horizontal push. }
  for zeile := 1 to gIntWert1315 do begin
    verarbeiteteZeile := ChartAFlat(102 * zeile + 1);
    if (ChartAFlat(102 * zeile + 5) > 1) and
       (ChartAFlat(102 * zeile + 5) = ChartAFlat(102 * (zeile + 1) + 5)) and
       (verarbeiteteZeile >= ChartAFlat(102 * (zeile + 1) + 1)) then begin
      Inc(verarbeiteteZeile);
      SetChartAFlat(102 * (zeile + 1) + 1, verarbeiteteZeile);
    end;
  end;

  OrdneNachfahren(False);
  gIntWert137 := 0;
  gIntWert138 := 0;
  { 0056C9D0-CA22: track the maximal x/d1 column in gIntWert137 and
    gIntWert138. }
  zeile := 1;
  while ChartAFlat(102 * zeile + 2) > 0 do begin                      //0056CA17-22
    if ChartAFlat(102 * zeile + 1) > gIntWert137 then               //0056C9D7-E4
      gIntWert137 := ChartAFlat(102 * zeile + 1);
    if ChartAFlat(102 * zeile + 1) > gIntWert138 then               //0056C9F5-16
      gIntWert138 := ChartAFlat(102 * zeile + 1);
    Inc(zeile);
  end;

  gIntWert137 := gIntWert137 - 1;                               //0056CA24
  scrVertikal.LargeChange := pntGrafik.Width - 5;                    //0056CA2A-48
  scrHorizontal.LargeChange := pntGrafik.Height - 5;                   //0056CA4B-6C
  scrVertikal.SmallChange := 10;                                     //0056CA6C-B
  scrHorizontal.SmallChange := 10;                                     //0056CA7E
  Screen.Cursor := crDefault;                                       //0056CA90-9C
end;

procedure TForm13.Nach_erm;
var
  startNr, zeilenIndex, zaehler, blockIndex, personenNummer, personIndex, startIndex: Integer;
  spaltenWert, colx, ardy, rowMark, hauptZeile: Integer;
  chain, nextChain, markers: AnsiString;
  textHilf, textHilf2: AnsiString;
  kindNummerText: AnsiString;

  procedure DirekteKinderHinzufuegen(AParentNummer: Integer;
    var AChain: AnsiString);
  var
    geschlecht, kinderIndex: AnsiString;
    kindNummer: Integer;
  begin
    { The original follows children inside each MRG partner block. Preserve
      that path, but also collect the direct father/mother foreign-key links:
      a person can have recorded children without a corresponding MRG row. }
    DataModule2.tblPersonen7.IndexName := '';
    if not DataModule2.tblPersonen7.FindKey([AParentNummer]) then
      Exit;
    geschlecht := UpperCase(DataModule2.tblPersonen7Geschlecht.AsString);
    if geschlecht = 'M' then
      kinderIndex := 'vat'
    else if geschlecht = 'W' then
      kinderIndex := 'mut'
    else
      Exit;

    DataModule2.tblPersonen7.IndexName := kinderIndex;
    if not DataModule2.tblPersonen7.FindKey([AParentNummer]) then
    begin
      DataModule2.tblPersonen7.IndexName := '';
      Exit;
    end;
    while not DataModule2.tblPersonen7.Eof do
    begin
      if (geschlecht = 'M') and
         (DataModule2.tblPersonen7Vater.AsInteger <> AParentNummer) then
        Break;
      if (geschlecht = 'W') and
         (DataModule2.tblPersonen7Mutter.AsInteger <> AParentNummer) then
        Break;

      kindNummer := DataModule2.tblPersonen7Nummer.AsInteger;
      sub_005637C4(kindNummer, kindNummerText);
      if (kindNummer > 0) and (Pos(kindNummerText, AChain) = 0) then
        AChain := AChain + kindNummerText;
      DataModule2.tblPersonen7.Next;
    end;
    { Keep the table on the parent before the caller's spouse check and the
      second BFS phase. The original spouse walk restored this cursor via a
      VCL virtual that is absent from the recovered DMT, so an additional
      child scan must restore explicitly as well. }
    DataModule2.tblPersonen7.IndexName := '';
    DataModule2.tblPersonen7.FindKey([AParentNummer]);
  end;

  procedure ElternzeilenAufloesen;
  var
    kind, zeile, partner, vater, mutter, vaterZeile, mutterZeile,
      vaterTreffer, mutterTreffer, paarTreffer, paarVater, paarMutter: Integer;
  begin
    for kind := 1 to gIntWert1315 - 1 do
    begin
      vater := gChartRasterA[kind][7];
      mutter := gChartRasterA[kind][8];
      vaterZeile := 0;
      mutterZeile := 0;
      vaterTreffer := 0;
      mutterTreffer := 0;
      paarTreffer := 0;
      paarVater := 0;
      paarMutter := 0;
      if (vater > 0) or (mutter > 0) then
        for zeile := 1 to gIntWert1315 - 1 do
          if (gChartRasterA[zeile][3] > 0) and
             (gChartRasterA[zeile][5] = gChartRasterA[kind][5] - 1) then
          begin
            if (vater > 0) and (gChartRasterA[zeile][3] = vater) then
            begin
              Inc(vaterTreffer);
              vaterZeile := zeile;
            end;
            if (mutter > 0) and (gChartRasterA[zeile][3] = mutter) then
            begin
              Inc(mutterTreffer);
              mutterZeile := zeile;
            end;
            partner := gChartRasterA[zeile][10];
            if (vater > 0) and (mutter > 0) and (vater <> mutter) and
               (gChartRasterA[zeile][11] > 0) and (partner > 0) and
               (partner < gIntWert1315) and
               (gChartRasterA[partner][5] = gChartRasterA[zeile][5]) then
            begin
              if (gChartRasterA[partner][3] = vater) and
                 (gChartRasterA[zeile][3] = mutter) then
              begin
                Inc(paarTreffer);
                paarVater := partner;
                paarMutter := zeile;
              end
              else if (gChartRasterA[partner][3] = mutter) and
                      (gChartRasterA[zeile][3] = vater) then
              begin
                Inc(paarTreffer);
                paarVater := zeile;
                paarMutter := partner;
              end;
            end;
          end;
      if paarTreffer = 1 then
      begin
        vaterZeile := paarVater;
        mutterZeile := paarMutter;
      end
      else if paarTreffer > 1 then
      begin
        vaterZeile := 0;
        mutterZeile := 0;
      end
      else
      begin
        if vaterTreffer <> 1 then vaterZeile := 0;
        if mutterTreffer <> 1 then mutterZeile := 0;
      end;
      gChartRasterA[kind][7] := vaterZeile;
      gChartRasterA[kind][8] := mutterZeile;
      ChartAShort(kind, 316)^ := '*';
      ChartAShort(kind, 318)^ := '*';
    end;
  end;
begin
  { 0056A970: Nachfahren-Ermittlung. Fills chart grid A and the x/y
    column arrays gArrWert13/gArrWert132 per person; the flat
    dword layout of grid A is reached via ChartAFlat/SetChartAFlat,
    the in-row ShortStrings via ChartAShort(zeilenIndex, 152/193/322/...)
    and the AnsiString aux slots via ChartAAnsi/ChartSlotAnsi.
    The assembly dumps 48 zero dwords onto the stack; all locals
    therefore start with '' / nil (markers, chain, nextChain). }
  markers := '';
  chain := '';
  nextChain := '';

  { 0056A99D-AA12: scale/margin setup }
  Screen.Cursor := crHourGlass;                                     //0056A9A4
  gNumWert132 := 0;                                               //0056A9AD-BF
  gIntWert1321 := 0;
  gIntWert1322 := 0;
  gChartXAbstand := Round(gGrafikSkala * 20);                       //0056A9C8-9F
  gChartYAbstand := Round(gGrafikSkala * 30);                       //0056A9DE-EF
  gIntWert1315 := 0;                                               //0056A9F4
  gIntWert136 := 0;                                               //0056A9FB
  if gSuchZaehler = 1 then                                         //0056AA02-12
    Inc(gIntWert1311, 10);                                         //0056AA0B

  { 0056AA12-AB1B: clear grid A and grid B rows 1..10000. Grid A gets
    d0..d3, d5, d7, d8, d10..d12 plus the in-row bytes 316/318/31A/31C;
    grid B gets d0..d3, d5..d12 plus the same bytes. }
  for zeilenIndex := 10000 downto 1 do
  begin
    SetChartAFlat(102 * zeilenIndex + 0, 0);                                 //0056AA31
    SetChartAFlat(102 * zeilenIndex + 2, 0);                                 //0056AA36
    SetChartAFlat(102 * zeilenIndex + 1, 0);                                 //0056AA3B
    SetChartAFlat(102 * zeilenIndex + 3, 0);                                 //0056AA40
    SetChartAFlat(102 * zeilenIndex + 11, 0);                                //0056AA50
    SetChartAFlat(102 * zeilenIndex + 12, 0);                                //0056AA55
    SetChartAFlat(102 * zeilenIndex + 5, 0);                                 //0056AA60
    SetChartAFlat(102 * zeilenIndex + 7, 0);                                 //0056AA68
    SetChartAFlat(102 * zeilenIndex + 8, 0);                                 //0056AA70
    ChartAShort(zeilenIndex, 316)^ := #0;                                    //0056AA7B-82
    ChartAShort(zeilenIndex, 318)^ := #0;                                    //0056AA82-85
    ChartAShort(zeilenIndex, 320)^ := #0;                                    //0056AA8C-8F
    ChartAShort(zeilenIndex, 322)^ := #0;                                    //0056AA96-99
    SetChartAFlat(102 * zeilenIndex + 10, 0);                                //0056AAA0-A5
    SetChartBFlat(102 * zeilenIndex + 3, 0);                                 //0056AAA8-AAAC
    SetChartBFlat(102 * zeilenIndex + 2, 0);                                 //0056AAAC-AAE
    ChartBShort(zeilenIndex, 316)^ := #0;                                    //0056AAB1-B5
    ChartBShort(zeilenIndex, 318)^ := #0;                                    //0056AAB8-B8
    ChartBShort(zeilenIndex, 320)^ := #0;                                    //0056AABF-BF
    SetChartBFlat(102 * zeilenIndex + 9, 0);                                 //0056AAC6-C8
    SetChartBFlat(102 * zeilenIndex + 1, 0);                                 //0056AACB-CD
    SetChartBFlat(102 * zeilenIndex + 0, 0);                                 //0056AAD0-D2
    SetChartBFlat(102 * zeilenIndex + 10, 0);                                //0056AAD5-D7
    SetChartBFlat(102 * zeilenIndex + 11, 0);                                //0056AADA-DC
    SetChartBFlat(102 * zeilenIndex + 5, 0);                                 //0056AADF-AE4
    SetChartBFlat(102 * zeilenIndex + 7, 0);                                 //0056AAE6
    SetChartBFlat(102 * zeilenIndex + 8, 0);                                 //0056AAEB
    ChartBShort(zeilenIndex, 322)^ := #0;                                    //0056AAEE-F5
    SetChartBFlat(102 * zeilenIndex + 12, 0);                                //0056AAF5-A7
  end;                                                              //0056AB08-1E

  { 0056AB24-AD64: locate the starting person; the filter on
    Geburt/taufjahr is only applied when more than the merely present }
  startNr := DataModule2.tblPersonenNummer.AsInteger;                     //0056AB24-31
  gIntReserve133 := startNr;                                         //root title for vz1/vz2
  gIntWert132 := StrToInt(Form12.SpinEdit1.Text);                  //0056AB34-51
  if gJahresFilter > 1 then                                         //0056AB56-5E
  begin
    DataModule2.tblPersonen7.Filter := jahrFilterText(gJahresFilter);    //0056AB60-99
    DataModule2.tblPersonen7.Filtered := True;                            //0056ABAE-B8
    Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;                                    //0056ABC0-D2
  end;
  DataModule2.tblPersonen7.FindKey([startNr]);                            //0056ABD7-F3
  if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) = 'M' then    //0056ABF3-2F
    DataModule2.tblPersonen7.IndexName := 'vat';                          //0056AC1D-2A
  if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) = 'W' then    //0056AC2F-6B
    DataModule2.tblPersonen7.IndexName := 'mut';                          //0056AC59-66
  DataModule2.tblPersonen7.FindKey([startNr]);                            //0056AC6B-87
  if not DataModule2.tblPersonen7.FindKey([startNr]) then                 //0056AC75-89
  begin
    ShowMessage('Keine Nachfahren gefunden.');                       //0056AC8B-90
    Exit;  //0056AC95: finally does NOT restore the cursor here
  end;
  pntGrafik.Canvas.Font.Name := 'Arial';                             //0056AC9A-B1
  pntGrafik.Canvas.Font.Size := Round(gGrafikSkala * 9);            //0056ACB6-DB (5C02C: 9)
  gIntWert135 := -pntGrafik.Canvas.Font.Height + 2;                //0056ACE0-D07 (fild/ROUND identity)
  gIntWert1313 := Round(gGrafikSkala * 45);                        //0056AD0C-1D
  gIntWert1314 := Round(gGrafikSkala * 20);                        //0056AD22-33
  gChartXAbstand := Round(gGrafikSkala * 20);                        //0056AD38-49
  gChartYAbstand := Round(gGrafikSkala * 30);                        //0056AD4E-5F
  gIntWert1310 := 1;                                                //0056AD6C
  DataModule2.tblPersonen7.IndexName := '';                               //0056AD76-80
  DataModule2.tblPersonen7.FindKey([startNr]);                            //0056AD85-9C
  sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, chain);          //0056ADA1-B1

  { Phase 1 (0056ADB6-B47B): BFS over marriage chunks, collects the
    marked numbers that will be filled in phase 2 into nextChain. }
  while gIntWert1310 <= gIntWert132 do                            //0056ADB6-C1
  begin
    zaehler := Length(chain) div 6;                                      //0056ADC7-DD
    if zaehler > 0 then                                                  //0056ADD9
    begin
      blockIndex := 1;                                                 //0056ADE2
      while zaehler > 0 do                                               //0056B44E-51
      begin
        personenNummer := StrToInt(Copy(chain, 6 * (blockIndex - 1) + 1, 6));    //0056ADE9-E0E
        sub_005637C4(personenNummer, textHilf);                                    //0056AE11-17
        textHilf := textHilf + '*';                                          //0056AE1C-24
        if Pos(textHilf, markers) = 0 then                               //0056AE29-36
        begin
          sub_005637C4(personenNummer, textHilf2);                                 //0056AE3B-41
          markers := markers + textHilf2 + '*';                          //0056AE3E-56
        end;
        DataModule2.tblEhen4.IndexName := 'num';                      //0056AE5B-68
        if DataModule2.tblEhen4.FindKey([personenNummer]) then                  //0056AE6D-8B
        begin
          while (not DataModule2.tblEhen4.Eof) and                    //0056BE03-12
                (DataModule2.tblEhen4Nummer.AsInteger = personenNummer) do      //0056BE05-15
          begin
            sub_005637C4(DataModule2.tblEhen4Epnum.AsInteger, textHilf);  //0056AE96-A9
            chain := chain + textHilf;                                   //0056AEAE-B7
            sub_005637C4(DataModule2.tblEhen4Epnum.AsInteger, textHilf);  //0056AEBC-F
            textHilf := textHilf + '*';                                      //0056AED4-DF
            if Pos(textHilf, markers) = 0 then                           //0056AEE4-F4
            begin
              sub_005637C4(DataModule2.tblEhen4Epnum.AsInteger, textHilf2); //0056AEF6-F0C
              markers := markers + textHilf2 + '*';                      //0056AEF9-24
            end;
            DataModule2.tblPersonen7.IndexName := '';                       //0056AF3C-46
            DataModule2.tblPersonen7.FindKey([DataModule2.tblEhen4Epnum.AsInteger]); //0056AF4B-6C
            // 0056AF7E: v1A0 GotoBookmark = bare ret (no-op)
            if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) = 'M' then //0056AF97-C6
            begin
              DataModule2.tblPersonen7.IndexName := 'vat';                  //0056AFD9
              if DataModule2.tblPersonen7.FindKey([personenNummer]) then              //0056AFE3
                while (not DataModule2.tblPersonen7.Eof) and                //0056B19F-AE
                      (DataModule2.tblPersonen7Vater.AsInteger = personenNummer) do   //0056B1B0-C0
                begin
                  rowMark := DataModule2.tblPersonen7Mutter.AsInteger;      //0056B00C-19
                  if rowMark = DataModule2.tblEhen4Epnum.AsInteger then //0056B01B-2A
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B030-43
                    nextChain := nextChain + textHilf;                     //0056B048-51
                    if gIntWert1310 < gIntWert132 then              //0056B056-61
                    begin
                      sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B067-7A
                      textHilf := textHilf + '*';                              //0056B07F-8A
                      if Pos(textHilf, markers) = 0 then                   //0056B08F-9F
                      begin
                        sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf2); //0056B0A5-B5
                        markers := markers + textHilf2 + '*';              //0056B0A8-D3
                      end;
                    end;
                  end
                  else if rowMark = 0 then                             //0056B0DD-EC
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B0F2-FC
                    nextChain := nextChain + textHilf;                     //0056B10A-13
                    if gIntWert1310 < gIntWert132 then              //0056B118-23
                    begin
                      sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B125-2F
                      textHilf := textHilf + '*';                              //0056B13D-43
                      if Pos(textHilf, markers) = 0 then                   //0056B14D-5D
                      begin
                        sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf2); //0056B15F-6F
                        markers := markers + textHilf2 + '*';              //0056B162-8D
                      end;
                    end;
                  end;
                  DataModule2.tblPersonen7.Next;                            //0056B192
                end;
            end
            else if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) = 'W' then //0056B1C6-F5
            begin
              DataModule2.tblPersonen7.IndexName := 'mut';                  //0056B200
              if DataModule2.tblPersonen7.FindKey([personenNummer]) then              //0056B212
                while (not DataModule2.tblPersonen7.Eof) and                //0056B3C1-DD
                      (DataModule2.tblPersonen7Mutter.AsInteger = personenNummer) do  //0056B3DF-94
                begin
                  rowMark := DataModule2.tblPersonen7Vater.AsInteger;       //0056B23B-45
                  if rowMark = DataModule2.tblEhen4Epnum.AsInteger then //0056B248-59
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B25F-6C
                    nextChain := nextChain + textHilf;                     //0056B277-80
                    if gIntWert1310 < gIntWert132 then              //0056B285-90
                    begin
                      sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B296-A3
                      textHilf := textHilf + '*';                              //0056B2AE-B9
                      if Pos(textHilf, markers) = 0 then                   //0056B2BE-CE
                      begin
                        sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf2); //0056B2D4-E4
                        markers := markers + textHilf2 + '*';              //0056B2D7-FA
                      end;
                    end;
                  end
                  else if rowMark = 0 then                             //0056B30C-1B
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B321-2E
                    nextChain := nextChain + textHilf;                     //0056B339-42
                    if gIntWert1310 < gIntWert132 then              //0056B347-52
                    begin
                      sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056B354-5E
                      textHilf := textHilf + '*';                              //0056B361-72
                      if Pos(textHilf, markers) = 0 then                   //0056B37C-8C
                      begin
                        sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf2); //0056B38E-9E
                        markers := markers + textHilf2 + '*';              //0056B391-B8
                      end;
                    end;
                  end;
                  DataModule2.tblPersonen7.Next;                            //0056B3C1
                end;
            end;
            DataModule2.tblPersonen7.IndexName := '';                       //0056B3F5-FF
            // 0056B40F: v1A0 GotoBookmark(marke) = no-op
            DataModule2.tblEhen4.Next;                                  //0056B417-1F
          end;  // while Table18
        end;    // FindKey([personenNummer])
        if gIntWert1310 < gIntWert132 then
          DirekteKinderHinzufuegen(personenNummer, nextChain);
        Inc(blockIndex);                                               //0056B44B
        Dec(zaehler);                                                    //0056B44E
      end;
    end;
    chain := nextChain;                                              //0056B457-5D
    nextChain := '';                                                 //0056B462-65
    Inc(gIntWert1310);                                              //0056B46A
  end;                                                               //0056B470-7B

  { Phase 2 (0056B481-BE58): breadth fill of grid A row zeilenIndex: person
    rows then one marriage row per spouse of personenNummer. }
  zeilenIndex := 1;                                                          //0056B481
  colx := 1;                                                         //0056B486
  ardy := 1;                                                         //0056B48D
  gIntWert1310 := 1;                                                //0056B494
  DataModule2.tblPersonen7.IndexName := '';                               //0056B49E-A8
  DataModule2.tblPersonen7.FindKey([startNr]);                            //0056B4AD-C4
  sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, chain);          //0056B4C9-D9
  nextChain := '';                                                   //0056B4DE-E1
  while gIntWert1310 <= gIntWert132 do                            //0056B4E6-F1
  begin
    zaehler := Length(chain) div 6;                                      //0056B4F7-09
    if zaehler > 0 then
    begin
      blockIndex := 1;                                                 //0056B512
      while zaehler > 0 do                                               //0056BE1E-21
      begin
        personenNummer := StrToInt(Copy(chain, 6 * (blockIndex - 1) + 1, 6));    //0056B519-44
        hauptZeile := zeilenIndex;
        DataModule2.tblPersonen7.FindKey([personenNummer]);                         //0056B547-63
        SetChartAFlat(102 * zeilenIndex + 2, zeilenIndex);                           //0056B563-66
        SetChartAFlat(102 * zeilenIndex + 3, DataModule2.tblPersonen7Nummer.AsInteger); //0056B56D-7A
        SetChartAFlat(102 * zeilenIndex + 7, DataModule2.tblPersonen7Vater.AsInteger); //0056B581-8E
        SetChartAFlat(102 * zeilenIndex + 8, DataModule2.tblPersonen7Mutter.AsInteger); //0056B595-A2
        ChartAShort(zeilenIndex, 152)^ := Copy(DataModule2.tblPersonen7IDNR.AsString, 1, 40); //0056B5A9-E1
        if gSuchZaehler = 1 then                                    //0056B5E6
        begin
          textHilf := gDatenPfad + '\bilder\b' + IntToStr(ChartAFlat(102 * zeilenIndex + 3)) + 'a.jpg'; //0056B5F3-27
          if FileExists(textHilf) then                                   //0056B62C-37
          begin
            textHilf := gDatenPfad + '\bilder\b' + IntToStr(ChartAFlat(102 * zeilenIndex + 3)) + 'a.jpg'; //0056B63B-B6F (recomputed)
            ChartAShort(zeilenIndex, 322)^ := Copy(textHilf, 1, 50);             //0056B674-99
          end;
        end;
        if zeilenIndex = 1 then                                              //0056B69E-A1
        begin
          SetChartAFlat(102 * zeilenIndex + 7, 0);                           //0056B6A3-A5
          SetChartAFlat(102 * zeilenIndex + 8, 0);                           //0056B6AC-AE
        end;
        ChartAShort(zeilenIndex, 193)^ := Copy(UpperCase(DataModule2.tblPersonen7Geschlecht.AsString), 1, 40); //0056B6B5-6D9
        if gModus = 'Nachgr1' then                            //0056B703-14
        begin
          SetChartAFlat(102 * zeilenIndex + 0, (gIntWert1310 - 1) + ardy);  //0056B716-1F
          SetChartAFlat(102 * zeilenIndex + 1, colx);                        //0056B726-29
        end;
        if gModus = 'Nachgr2' then                            //0056B730-41
        begin
          SetChartAFlat(102 * zeilenIndex + 0, colx);                        //0056B743-46
          SetChartAFlat(102 * zeilenIndex + 1, (gIntWert1310 - 1) + ardy);  //0056B74D-56
        end;
        for startIndex := 0 to 19 do                                         //0056B75D-76
          ChartSlotAnsi(startIndex)^ := '';
        SetChartAFlat(102 * zeilenIndex + 5, gIntWert1310);                 //0056B778-81
        Inc(zeilenIndex);                                                    //0056B788
        Inc(colx);                                                   //0056B789
        if colx > gIntWert136 then                                 //0056B78C-95
          gIntWert136 := colx;                                     //0056B797
        DataModule2.tblEhen4.IndexName := 'num';                      //0056B79F-AC
        if DataModule2.tblEhen4.FindKey([personenNummer]) then                  //0056B7B1-CF
        begin
          personIndex := 0;                                                 //0056B7D5-D7
          while (not DataModule2.tblEhen4.Eof) and                    //0056BDF4-E03
                (DataModule2.tblEhen4Nummer.AsInteger = personenNummer) do      //0056BE05-15
          begin
            Inc(personIndex);                                               //0056B7DF
            sub_005637C4(DataModule2.tblEhen4Epnum.AsInteger, textHilf);  //0056B7E2-F5
            chain := chain + textHilf;                                   //0056B7FA-03
            DataModule2.tblPersonen7.IndexName := '';                     //0056B81B-25
            if not DataModule2.tblPersonen7.FindKey([DataModule2.tblEhen4Epnum.AsInteger]) then
            begin
              DataModule2.tblEhen4.Next;
              Continue;
            end;
            SetChartAFlat(102 * zeilenIndex + 2, zeilenIndex);                       //0056B850-53
            SetChartAFlat(102 * zeilenIndex + 3, DataModule2.tblPersonen7Nummer.AsInteger); //0056B85A-67
            ChartAShort(zeilenIndex, 193)^ := Copy(UpperCase(DataModule2.tblPersonen7Geschlecht.AsString), 1, 40); //0056B86E-87D
            SetChartAFlat(102 * zeilenIndex + 7, 0);                         //0056B8BC-BE
            SetChartAFlat(102 * zeilenIndex + 8, 0);                         //0056B8C5-C7
            ChartAShort(zeilenIndex, 152)^ := Copy(DataModule2.tblPersonen7IDNR.AsString, 1, 40); //0056B8CE-F06
            SetChartAFlat(102 * zeilenIndex + 10, hauptZeile);
            ChartAShort(zeilenIndex, 320)^ := '*';
            SetChartAFlat(102 * zeilenIndex + 11, DataModule2.tblEhen4Nummer.AsInteger); //0056B919-26
            SetChartAFlat(102 * zeilenIndex + 12, personIndex);                     //0056B92D-30
            if gModus = 'Nachgr1' then                        //0056B937-48
            begin
              SetChartAFlat(102 * zeilenIndex + 0, (gIntWert1310 - 1) + ardy); //0056B94A-53
              SetChartAFlat(102 * zeilenIndex + 1, colx);                    //0056B95A-5D
            end;
            if gModus = 'Nachgr2' then                        //0056B964-75
            begin
              SetChartAFlat(102 * zeilenIndex + 0, colx);                    //0056B977-7A
              SetChartAFlat(102 * zeilenIndex + 1, (gIntWert1310 - 1) + ardy); //0056B981-8A
            end;
            if gSuchZaehler = 1 then                                //0056B991-98
            begin
              textHilf := gDatenPfad + '\bilder\b' + IntToStr(ChartAFlat(102 * zeilenIndex + 3)) + 'a.jpg'; //0056B99E-2D
              if FileExists(textHilf) then                               //0056B9D7-E2
              begin
                textHilf := gDatenPfad + '\bilder\b' + IntToStr(ChartAFlat(102 * zeilenIndex + 3)) + 'a.jpg'; //0056B9E6-A0F (recomputed)
                ChartAShort(zeilenIndex, 322)^ := Copy(textHilf, 1, 50);         //0056BA1F-44
              end;
            end;
            for startIndex := 0 to 19 do                                     //0056BA49-64
              ChartSlotAnsi(startIndex)^ := '';
            { 0056BA66-B82: DEAD block - guarded by cmp [ebp-0C],0 which
              is never 0 here (20 from the slot-clear loop); skipped. }
            for startIndex := 1 to 19 do                                     //0056BA85-ACC
            begin
              textHilf := Trim(ChartSlotAnsi(startIndex)^);                      //0056BA91-9E
              if textHilf <> '' then
                ChartAAnsi(102 * zeilenIndex + 17)^ := ChartAAnsi(102 * zeilenIndex + 17)^ + #13#10 + ChartSlotAnsi(startIndex)^; //0056BAA7-C7
            end;
            SetChartAFlat(102 * zeilenIndex + 5, gIntWert1310);             //0056BAD4-DD
            Inc(zeilenIndex);                                                //0056BAE4
            Inc(colx);                                               //0056BAE5
            if colx > gIntWert136 then                             //0056BAE8-96
              gIntWert136 := colx;                                 //0056BAF3
            // 0056BB03: v1A0 GotoBookmark(marke) = no-op
            if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) = 'M' then //0056BB21-50
            begin
              DataModule2.tblPersonen7.IndexName := 'vat';                 //0056BB5B
              if DataModule2.tblPersonen7.FindKey([personenNummer]) then             //0056BB6D
                while (not DataModule2.tblPersonen7.Eof) and               //0056BC3F-5B
                      (DataModule2.tblPersonen7Vater.AsInteger = personenNummer) do  //0056BC5D-6D
                begin
                  rowMark := DataModule2.tblPersonen7Mutter.AsInteger;      //0056BB96-A3
                  if rowMark = 0 then                                  //0056BBA5
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056BBA7-E4
                    if Pos(textHilf, nextChain) = 0 then                   //0056BBC5
                    begin
                      sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf2); //0056BBD1-E4
                      nextChain := nextChain + textHilf2;                  //0056BBE9-F2
                    end;
                  end
                  else if rowMark = DataModule2.tblEhen4Epnum.AsInteger then //0056BBF9-17
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056BC19
                    nextChain := nextChain + textHilf;                     //0056BC26-3A
                  end;
                  DataModule2.tblPersonen7.Next;                            //0056BC3F
                end;
            end
            else if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) = 'W' then //0056BC73-A2
            begin
              DataModule2.tblPersonen7.IndexName := 'mut';                 //0056BCAD
              if DataModule2.tblPersonen7.FindKey([personenNummer]) then             //0056BCC9
                while (not DataModule2.tblPersonen7.Eof) and               //0056BD82-8D
                      (DataModule2.tblPersonen7Mutter.AsInteger = personenNummer) do //0056BDAF-BF
                begin
                  rowMark := DataModule2.tblPersonen7Vater.AsInteger;       //0056BCE8-F2
                  if rowMark = 0 then                                  //0056BCF5
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056BCF9-D03
                    if Pos(textHilf, nextChain) = 0 then                   //0056BD11-1F
                    begin
                      sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf2); //0056BD23-36
                      nextChain := nextChain + textHilf2;                  //0056BD3B-44
                    end;
                  end
                  else if rowMark = DataModule2.tblEhen4Epnum.AsInteger then //0056BD4B-67
                  begin
                    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, textHilf); //0056BD6B
                    nextChain := nextChain + textHilf;                     //0056BD78-8C
                  end;
                  DataModule2.tblPersonen7.Next;                            //0056BD91
                end;
            end;
            DataModule2.tblPersonen7.IndexName := '';                      //0056BDC5
            // 0056BDE1: v1A0 GotoBookmark(marke) = no-op
            DataModule2.tblEhen4.Next;                                 //0056BDE7
          end;  // while Table18
        end;    // FindKey([personenNummer])
        if gIntWert1310 < gIntWert132 then
          DirekteKinderHinzufuegen(personenNummer, nextChain);
        Inc(blockIndex);                                               //0056BE1B
        Dec(zaehler);                                                    //0056BE1E
      end;
    end;
    chain := nextChain;                                              //0056BE27-2D
    nextChain := '';                                                 //0056BE32-35
    Inc(gIntWert1310);                                              //0056BE3A
    colx := 1;                                                       //0056BE40
    gIntWert1315 := zeilenIndex;                                            //0056BE47
  end;                                                               //0056BE4D-58

  ElternzeilenAufloesen;

  { Phase 3 (0056BE5E-BF24): tail bookkeeping }
  Screen.Cursor := crDefault;                                        //0056BE5E-67
  gIntWert139 := 0;                                                //0056BE6C-6E
  zeilenIndex := 1;                                                          //0056BE73
  while ChartAFlat(102 * zeilenIndex + 2) > 0 do                             //0056BEB6-C1
  begin
    if ChartAFlat(102 * zeilenIndex + 5) > gIntWert139 then                //0056BE7A-87
      gIntWert139 := ChartAFlat(102 * zeilenIndex + 5);                    //0056BE89-93
    gArrWert13[zeilenIndex] := ChartAFlat(102 * zeilenIndex + 0);                 //0056BE99-A0
    gArrWert132[zeilenIndex] := ChartAFlat(102 * zeilenIndex + 1);                 //0056BEA7-AE
    Inc(zeilenIndex);                                                        //0056BEB5
  end;
  ShowMessage(IntToStr(gIntWert139) + ' Generationen / ' +        //0056BEC3-F0
    IntToStr(gIntWert1315 - 1) + ' Personen gefunden');
  gObjTextWert13 := pntGrafik.Canvas;                                 //0056BF15-24
end;

procedure TForm13.kek_ord;
var
  durchlaufIndex, spaltenWert, zeilenBasis, generation: Integer;
begin
  { 005686F0: for durchlaufIndex = gIntWert139-1 downto 1, walk rows on the
    1976670 anchor = grid B row[r] dword[5] ([zeilenBasis-14] = [r][0],
    [zeilenBasis-1AC] = [r-1][0], [zeilenBasis-8] = [r][3], [zeilenBasis-1A0] = [r-1][3],
    [zeilenBasis+190] = [r+1][3], [zeilenBasis+8] = [r][7], [zeilenBasis+0C] = [r][8]): }
  durchlaufIndex := gIntWert139 - 1;                            //005686F7-FA
  while durchlaufIndex >= 1 do
  begin
    for spaltenWert := 1 to gIntWert1315 do                   //005686FF-68
    begin
      zeilenBasis := spaltenWert;  // anchor 1976670 = row(r) dword[5]
      generation := gChartRasterB[zeilenBasis][5];                    //0056870E
      if (generation < gIntWert139) and                     //00568710-12 jge
         (gChartRasterB[zeilenBasis - 1][5] = generation) and         //00568714-1A jne
         (gChartRasterB[zeilenBasis][3] > 0) and               //0056871C-20
         (gChartRasterB[zeilenBasis - 1][3] > 0) and           //00568722-29
         (gChartRasterB[zeilenBasis + 1][3] > 0) and           //0056872B-32
         (gChartRasterB[zeilenBasis][0] <= gChartRasterB[zeilenBasis - 1][0]) and //00568734-3D jg
         (gChartRasterB[zeilenBasis][7] = 0) and               //0056873F-43
         (gChartRasterB[zeilenBasis][8] = 0) then              //00568745-49
      begin
        generation := gIntWert1311 + gChartXAbstand;          //0056874B-51
        generation := generation + generation;                              //00568757
        gChartRasterB[zeilenBasis][0] := generation +                 //00568759-5F
          gChartRasterB[zeilenBasis - 1][0];
      end;
    end;
    Dec(durchlaufIndex);                                          //0056876A-6D
  end;
end;

procedure TForm13.Proband1Click(ARoot, AOther: Integer);
begin
  { 005729E4. The original pushed the Sender object argument
    into an extra stack slot, which is ignored by the body. }
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;   //005729F0
  Form1.aus1.Click;                                   //005729F7-1E
  if DataModule2.tblPersonen.RecordCount >= 2 then         //00572A21-36
    vorf_erm2(ARoot, AOther)                          //00572A44-4A
  else
    ShowMessage('Keine Daten verf' + #252 + 'gbar.'); //00572A38-42
end;

procedure TForm13.btnLinksGrossClick(Sender: TObject);
begin
  { 00573120: Linie dunnern - Strichbreite verkleinern, aber nicht unter 1. }
  if (pntGrafik.Canvas.Pen.Width - 1) > 0 then
  begin
    pntGrafik.Canvas.Pen.Width := pntGrafik.Canvas.Pen.Width - 1;
    pntGrafik.Refresh;
  end;
end;

procedure TForm13.vorf_erm2(ARoot, AOther: Integer);
var
  chunk, numStr: AnsiString;
  n, i: Integer;
begin
  { 00572A78. Collects the ancestors of ARoot in gStrTextWert132 as
    a sequence of 6-digit numbers, each followed by a '*' (7 chars per
    block). Marriage partners (Epnum chunks) are appended as well.
    Afterwards sam2 walks the ancestors of AOther and compares them
    against this list, setting gIntWert1326 := 1 on the first match. }
  gStrTextWert132 := '';                                 //00572AAB
  DataModule2.tblPersonen7.Open;                            //00572AB5-BD
  DataModule2.tblPersonen7.IndexName := '';                 //00572AC2-CC
  DataModule2.tblEhen4.Open;                            //00572AD1-D9
  DataModule2.tblEhen4.IndexName := 'num';              //00572ADE-E6
  if DataModule2.tblPersonen7.FindKey([ARoot]) then         //00572AFA-B07
  begin
    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, numStr); //00572B0C-20
    gStrTextWert132 := numStr + '*';                     //00572B25-32
  end;
  i := 1;                                              //00572B37
  while Length(gStrTextWert132) >= 7 * i do              //00572B3C-4F
  begin
    chunk := Copy(gStrTextWert132, 7 * i - 6, 6);        //00572B55-B2
    if Trim(chunk) = '000000' then                     //00572B73-8B
    begin
      sam2(AOther);                                    //00572D3B-41
      Exit;                                            //00572D46
    end;
    n := StrToInt(chunk);                              //00572B91-FA
    if n > 0 then                                      //00572BBB-BF1
    begin
      if DataModule2.tblPersonen7.FindKey([n]) then         //00572BC1-D5
      begin
        if DataModule2.tblPersonen7Vater.AsInteger > 0 then //00572BE2-EC
        begin
          sub_005637C4(DataModule2.tblPersonen7Vater.AsInteger, numStr); //00572BF3-C0C
          gStrTextWert132 := gStrTextWert132 + numStr + '*'; //00572C0E-24
        end;
        if DataModule2.tblPersonen7Mutter.AsInteger > 0 then //00572C25-2F
        begin
          sub_005637C4(DataModule2.tblPersonen7Mutter.AsInteger, numStr); //00572C36-4B
          gStrTextWert132 := gStrTextWert132 + numStr + '*'; //00572C4C-67
        end;
      end;
      if n <> ARoot then                               //00572C68-6B
      begin
        if DataModule2.tblEhen4.FindKey([n]) then       //00572C71-85
        begin
          { 00572C92/D1F: head tests Table18Nummer = ARoot; Eof is
            checked only after Next, in the body tail. }
          while (not DataModule2.tblEhen4.Eof) and      //00572D0E-1D
                (DataModule2.tblEhen4Nummer.AsInteger = ARoot) do //00572D1F-2F
          begin
            if DataModule2.tblEhen4Epnum.AsInteger > 0 then  //00572C97-A1
            begin
              sub_005637C4(DataModule2.tblEhen4Epnum.AsInteger, numStr); //00572CA8-CBA
              if Pos(numStr, gStrTextWert132) = 0 then    //00572CC0-CD
                gStrTextWert132 := gStrTextWert132 + numStr + '*'; //00572CCF-00
            end;
            DataModule2.tblEhen4.Next;                  //00572D01-09
          end;
        end;
      end;
    end;
    Inc(i);                                            //00572D35-36
  end;
  sam2(AOther);                                        //00572D3B-41
end;

procedure TForm13.sbtPDFClick(Sender: TObject);
var
  ZoomSave: Extended;  //00573463 [ebp-28]
  PageTotal: Integer;   //005734FA [ebp-10], Kopie [ebp-1C]
  PageContent: Integer; //0057333 [ebp-0C, von Sub_00573314]
  DrawUsedY: Integer;    //005733E3 [ebp-14]
  DrawStep: Integer;     //005733E6 [ebp-18]
  DrawFlag: Boolean;     //005736D8 [ebp-1]
  pdfPfad: string;       { vom SaveDialog gewaehlter PDF-Zielpfad }
  pdfDialog: TSaveDialog;

  procedure WritePage; //0057316C (verschachtelt), [ebp+8] = sbtPDF-Kontext
  var
    canvas: TCanvas;   //00573173 [ebx] -> gObjTextWert13
  begin
    if DrawFlag then                                   //00573187-E2
      pdfDrucker.EndDoc;
    pdfDrucker.StartPage(PageContent, PageTotal, 0, $64, $64); //0057319D-B9 [vmt+4C]
    canvas := pdfDrucker.Canvas;                     //005731C4-64 (005373F4)
    gObjTextWert13 := canvas;                            //005731C9-CE
    canvas.Font.Name := pntGrafik.Canvas.Font.Name;      //005731CE-FC
    if gModus = 'Vorgr1' then
      vz1(canvas)                                       //0057320D-2A
    else if gModus = 'Vorgr2' then
      vz2(canvas)                                       //0057322C-55
    else if gModus = 'Nachgr1' then
      nz1(canvas)                                       //00573257-80
    else if gModus = 'Nachgr2' then
      nz2(canvas);                                      //00573282-B6
    DrawFlag := True;                                   //005732AB-B2
  end;

  procedure Sub_00573314; //00573314 (verschachtelt): Inhalts-/Seitenhoehe
  begin
    if gModus = 'Vorgr1' then
      PageContent := (gIntWert1311 + gChartXAbstand) * gIntWert139 +
        gIntWert1314                                   //0057332A-44
    else if gModus = 'Vorgr2' then
      PageContent := (gIntWert137 + 1) * (gIntWert1311 + gChartXAbstand) +
        gIntWert1314                                   //0057335A-77
    else if gModus = 'Nachgr1' then
      PageContent := (gIntWert1311 + gChartXAbstand) * gIntWert139 +
        gIntWert1314                                   //0057338D-A7
    else if gModus = 'Nachgr2' then
      PageContent := (gIntWert1311 + gChartXAbstand) * gIntWert137 +
        gIntWert1314;                                  //005733BD-D7
    if (not DrawFlag) or (DrawUsedY + DrawStep > PageTotal) then
      WritePage;                                        //005733DA-05 (0057316C)
    //0057340A: [ebp-14] += [ebp-18]; im Original ohne Initialisierung
    DrawUsedY := DrawUsedY + DrawStep;
  end;

begin
  { 00573450: PDF-Ausgabe des Graphen: Alle Masstaebe umrechnen auf
    0.63-Faktor (Zoom), bereiten den PDF-Drucker je nach Aufrufmodus
    vor und fertig die Seite(n) in pdfDrucker.Canvas. Danach Zoom
    zuruecksetzen und Form13.Refresh. }
  { Der PDF-Export fragt jetzt vor dem Zeichnen nach dem Zielpfad. Der
    Vorschlag entspricht dem bisherigen festen Namen des jeweiligen Modus. }
  pdfDialog := TSaveDialog.Create(nil);
  try
    pdfPfad := PdfZielPfad(DialogDienst, pdfDialog,
      PdfVorschlagDateiname(gModus));
  finally
    pdfDialog.Free;
  end;
  if pdfPfad = '' then
    Exit;
  gIntWert137 := 0;
  ZoomSave := gGrafikSkala;
  if gModus = 'Vorgr1' then                     //00573480-91
  begin
    gGrafikSkala := 0.63;                              //00573493
    pdfDrucker.Filename := pdfPfad;                  //005734B0
    vr1;                                                //005734C8
    PageTotal := (gIntWert137 + 1) *                  //005734CD-F8
      (gIntWert1322 * gIntWert135 + gChartYAbstand +
      gIntWert135 + gIntWert1316) + gIntWert1313;
  end
  else if gModus = 'Vorgr2' then                //00573502-13
  begin
    gGrafikSkala := 0.63;                              //00573515
    pdfDrucker.Filename := pdfPfad;                  //00573532
    Vr2;                                                //0057354A
    PageTotal := (gIntWert1322 * gIntWert135 +       //0057354F-78
      gChartYAbstand + gIntWert135 + gIntWert1316) *
      gIntWert132 + gIntWert1313;
  end
  else if gModus = 'Nachgr1' then               //00573580-91
  begin
    gGrafikSkala := 0.63;                              //00573593
    pdfDrucker.Filename := pdfPfad;                  //005735B0
    nr1;                                                //005735C8
    PageTotal := (gIntWert137 + 1) *                  //005735CD-F8
      (gIntWert1322 * gIntWert135 + gChartYAbstand +
      gIntWert135 + gIntWert1316) + gIntWert1313;
  end
  else if gModus = 'Nachgr2' then               //005735FF-10
  begin
    gGrafikSkala := 0.63;                              //00573612
    pdfDrucker.Filename := pdfPfad;                  //0057362F
    nr2;                                                //00573647
    PageTotal := (gIntWert1322 * gIntWert135 +       //0057364C-75
      gChartYAbstand + gIntWert135 + gIntWert1316) *
      gIntWert132 + gIntWert1313;
  end;
  pdfDrucker.SetLicenseLibrary('Ahnw50.dll');         //00573678-86 (00537710)
  WPPDFRegisterLicense('Heribert Reitmeier',            //0057368B-95 (00536D90)
    'A144arg6fm45afqf96d4@80B340EF');
  if pdfDrucker.Field70 then                        //0057369A-B2
    pdfDrucker.Field70 := False;                     //005736AA-AD (00537824)
  pdfDrucker.CanvasReference := wprefScreen;         //005736BB (byte[+64] := 0)
  pdfDrucker.StartDocument;                          //005736BF-64 (005379E0, vmt+40)
  DrawFlag := False;                                    //005736D8
  DrawUsedY := 0;                                       //00573400? im Original
  DrawStep := 0;                                        //nicht sichtbar ([ebp-14/-18])
  try                                                   //005736C4-CF
    Sub_00573314;                                       //005736DC-E2
  finally                                               //005736EB-F4
    if DrawFlag then
      pdfDrucker.EndDoc;                             //005736F6-A? (00538C98, vmt+48)
    pdfDrucker.FinishDocument;                       //00573704-F (00538D00, vmt+54)
    gGrafikSkala := ZoomSave;                           //0057371A-30
    gObjTextWert13 := pntGrafik.Canvas;                   //00573737-46
    pntGrafik.Refresh;                                   //0057374B-54
  end;
end;

procedure TForm13.sam2(AOther: Integer);
var
  blockText, nummernText, textHilf: AnsiString;
  n, i: Integer;
begin
  { 00572D98. Walks the ancestors of AOther (6-digit number blocks
    separated by '*'), building the list in gStrTextWert133 and comparing
    against the ancestor list in gStrTextWert132 (Vorfahren of ARoot, set
    up by vorf_erm2). A match sets gIntWert1326 := 1 and aborts with
    both lists left intact; exhaustion clears both lists. }
  gStrTextWert133 := '';                                 //00572DB2-C2
  DataModule2.tblPersonen7.Open;                            //00572DC7-D4
  DataModule2.tblPersonen7.IndexName := '';                 //00572DD9-E8
  DataModule2.tblEhen4.Open;                            //00572DED-FA
  DataModule2.tblEhen4.IndexName := 'num';              //00572DFF-11
  if DataModule2.tblPersonen7.FindKey([AOther]) then        //00572E16-2F
  begin
    sub_005637C4(DataModule2.tblPersonen7Nummer.AsInteger, nummernText); //00572E38-4D
    textHilf := nummernText + '*';                              //00572E4A-5A
    if Pos(textHilf, gStrTextWert132) > 0 then               //00572E5F-6D
    begin
      gIntWert1326 := 1;                              //00572E71-76
      Exit;                                            //00572E7C
    end;
    gStrTextWert133 := nummernText + '*';                     //00572E81-A5
  end;
  i := 1;                                              //00572EAA-AF
  while Length(gStrTextWert133) >= 7 * i do              //00572EAF-BF
  begin
    blockText := Copy(gStrTextWert133, 7 * i - 6, 6);        //00572EC5-DB
    if Trim(blockText) = '000000' then                     //00572EE0-EF8
    begin
      gStrTextWert132 := '';                             //00573072-77
      gStrTextWert133 := '';                             //0057307C-7E
      Exit;                                            //00573083 (finally part)
    end;
    n := StrToInt(blockText);                              //00572EFE-FA
    if n > 0 then                                      //00572F23-25
    begin
      if DataModule2.tblPersonen7.FindKey([n]) then         //00572F2B-44
      begin
        if DataModule2.tblPersonen7Vater.AsInteger > 0 then //00572F51-63
        begin
          sub_005637C4(DataModule2.tblPersonen7Vater.AsInteger, nummernText); //00572F67-7C
          textHilf := nummernText + '*';                        //00572F81-89
          if Pos(textHilf, gStrTextWert132) > 0 then         //00572F8E-9C
          begin
            gIntWert1326 := 1;                        //00572FA0-A5
            Exit;                                      //00572FAB
          end;
          sub_005637C4(DataModule2.tblPersonen7Vater.AsInteger, nummernText); //00572FB2-C7
          gStrTextWert133 := gStrTextWert133 + nummernText + '*'; //00572FCC-00
        end;
        if DataModule2.tblPersonen7Mutter.AsInteger > 0 then //00572FE0-FF2
        begin
          sub_005637C4(DataModule2.tblPersonen7Mutter.AsInteger, nummernText); //00572FF6-00573008
          textHilf := nummernText + '*';                        //00573010-18
          if Pos(textHilf, gStrTextWert132) > 0 then         //0057301D-2B
          begin
            gIntWert1326 := 1;                        //0057302F-34
            Exit;                                      //0057303A
          end;
          sub_005637C4(DataModule2.tblPersonen7Mutter.AsInteger, nummernText); //0057303E-53
          gStrTextWert133 := gStrTextWert133 + nummernText + '*'; //00573058-67
        end;
      end;
    end;
    Inc(i);                                            //0057306C-6D
  end;
  gStrTextWert132 := '';                                 //00573072-77
  gStrTextWert133 := '';                                 //0057307C-7E
end;

procedure TForm13.Symm;
var
  zeile, zeilenIndex, zellBasis, zellWert, generation, nummer: Integer;
begin
  { 00568834: two backward row walks over grid B (gChartRasterB),
    from row gIntWert1315 downto 1 (Step $198).
    Grid B local offsets at the [zeilenIndex][5] anchor ebx:
      [ebx] = [zeilenIndex][5], [ebx+8] = [zeilenIndex][7], [ebx+0C] = [zeilenIndex][8],
      [ebx-14] = [zeilenIndex][0]; the second walk anchors at [zeilenIndex][7]:
      [zellBasis-8] = [zeilenIndex][5], [zellBasis-10] = [zeilenIndex][3], [zellBasis-1A0] = [zeilenIndex-1][5],
      [zellBasis-1A8] = [zeilenIndex-1][3], [zellBasis-1B4] = [zeilenIndex-1][0],
      [zellBasis-1C] = [zeilenIndex][0]. Row-index terms [T*8 + 19764C4] translate
    to flat dword index 2*T (ChartBFlat). gIntWert1311 and
    gChartXAbstand are read as plain dword integers throughout. }

  { Part 1 (00568847-905). }
  for zeile := gIntWert1315 downto 1 do
  begin
    zeilenIndex := zeile;
    if gIntWert1310 > 2 then                            //00568851-58
    begin
      if gChartRasterB[zeilenIndex][5] < gIntWert139 then      //0056885E-66 jge
      begin
        nummer := gChartRasterB[zeilenIndex][7];                    //00568897
        if (nummer > 0) and (gChartRasterB[zeilenIndex][8] > 0) then //0056889A-A2
        begin
          //005688A4-D5: midpoint move
          zellBasis := Round((ChartBFlat(102 * gChartRasterB[zeilenIndex][8]) -
                        ChartBFlat(102 * gChartRasterB[zeilenIndex][7])) / 2.0) +
                 ChartBFlat(102 * nummer);
          gChartRasterB[zeilenIndex][0] := zellBasis;                  //005688D5
        end;
        zellBasis := gChartRasterB[zeilenIndex][0];                    //005688E4
        generation := zellBasis div (gIntWert1311 + gChartXAbstand);  //005688E8-E8 idiv
        if generation > gIntWert136 then                      //005688EF-F5 jle
          gIntWert136 := generation - 1;                      //005688F7-F8
      end;
    end;
  end;

  { Part 2 (0056889D-971). }
  for zeile := gIntWert1315 downto 1 do
  begin
    zeilenIndex := zeile;
    if (gChartRasterB[zeilenIndex][7] = 0) and                   //00568923-25
       (gChartRasterB[zeilenIndex][8] = 0) then                  //00568927-2B
    begin
      zellWert := gChartRasterB[zeilenIndex][5];                      //0056892D
      if (zellWert < gIntWert139) and                       //00568930-36 jge
         (zellWert = gChartRasterB[zeilenIndex - 1][5]) and           //00568938-3E jne
         (gChartRasterB[zeilenIndex][3] > 0) and                 //00568940-44
         (gChartRasterB[zeilenIndex - 1][3] > 0) and             //00568946-4D
         (gChartRasterB[zeilenIndex - 1][0] >= gChartRasterB[zeilenIndex][0]) then //0056894F-58 jl
      begin
        zellWert := gChartRasterB[zeilenIndex - 1][0];                //0056894F
        gChartRasterB[zeilenIndex][0] := zellWert + gIntWert1311 +    //0056895A-66
          gChartXAbstand;
      end;
    end;
  end;
end;

procedure TForm13.kek_ord_2;
var
  generation, durchlaufIndex, zellWert, zellBasis, zeilenIndex: Integer;
begin
  { 00568774: counter trap makes EXACTLY two row walks (durchlaufIndex = V-1-V =
    -1; the bottom dec generation/inc durchlaufIndex pair drives generation = V-1 then V-2).
    Conditions like kek_ord but keyed on generation: [r][5] and [r-1][5]
    must both equal generation. Then [r][0] := [r-1][0] + sum, and [r-1][0]
    is nudged +/- sum depending on the parity of [r][2]
    ([zellBasis-0C] = row[r] dword[2]; and 80000001 idiom = sign-corrected
    odd test). }
  generation := gIntWert139;                                //0056877C
  durchlaufIndex := -1;                                           //0056877E-83
  while durchlaufIndex <> 0 do
  begin
    for zellWert := 1 to gIntWert1315 do                   //0056878A-1F
    begin
      zellBasis := zellWert;
      zeilenIndex := gChartRasterB[zellBasis][5];                    //0056879D
      if (zeilenIndex < gIntWert139) and                     //0056879F-A1 jge
         (generation = gChartRasterB[zellBasis][5]) and             //005687A3-A5
         (generation = gChartRasterB[zellBasis - 1][5]) and         //005687A7-AD
         (gChartRasterB[zellBasis][3] > 0) and               //005687AF-B3
         (gChartRasterB[zellBasis - 1][3] > 0) then          //005687B5-BC
      begin
        gChartRasterB[zellBasis][0] :=                       //005687BE-D0
          gChartRasterB[zellBasis - 1][0] +
          gIntWert1311 + gChartXAbstand;
        zeilenIndex := gChartRasterB[zellBasis][2] and 80000001;     //005687D3-E2
        if zeilenIndex = 0 then                                //005687E3-E5 jne
          gChartRasterB[zellBasis - 1][0] :=                 //005687E7-F9
            gChartRasterB[zellBasis - 1][0] +
            gIntWert1311 + gChartXAbstand
        else
          gChartRasterB[zellBasis - 1][0] :=                 //00568801-13
            gChartRasterB[zellBasis - 1][0] -
            gIntWert1311 - gChartXAbstand;
      end;
    end;
    Dec(generation);                                          //00568825
    Inc(durchlaufIndex);                                          //00568826
  end;
end;

procedure TForm13.Verwandtschaft1Click(Sender: TObject);
var
  curNum, eli: Integer;
  s, s2: AnsiString;
begin
  { 0057249C. Compares the ancestors of the current person (Table1)
    and the person whose number is in gIntWert14 (asked for by the
    caller / input dialog), showing both captions and the result
    message. The final verdict comes from vorf_erm2/sam2 via
    gIntWert1326. }
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;   //005724C8-E2
  Form1.aus1.Click;                                    //005724E7-F6
  curNum := DataModule2.tblPersonenNummer.AsInteger;        //005724F9-08
  s := DataModule2.tblPersonenName.AsString + ' ' +         //00572509-8
       DataModule2.tblPersonenVornamen.AsString;            //CatN3 00572537-8
  if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then //00572541-60
    s := s + ' * ' + DataModule2.tblPersonenGebjahr.AsString //00572562-8A
  else if Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '' then //0057258C-D5
    s := s + ' ~ ' + DataModule2.tblPersonenTaufjahr.AsString; //005725AD-D0
  s := s + ' [DS: ' + IntToStr(curNum) + ']';          //005725D5-F8
  // [ebp-10] AnsiString is cleared, never read: omitted.
  if gIntWert14 = 0 then                            //00572608-0F
    Exit;
  eli := gIntWert14;                                //00572623 (ebx; try/except noise)
  if not DataModule2.tblPersonen.FindKey([gIntWert14]) then //00572651-62
  begin
    ShowMessage('Datensatz-Nummer nicht vorhanden');   //0057266B-70
    DataModule2.tblPersonen.FindKey([eli]);                 //00572675-86
    Exit;                                              //0057268B
  end;
  DataModule2.tblPersonen.FindKey([eli]);                   //00572690-A1
  if gIntWert14 = curNum then                       //005726A6-A9
  begin
    MessageDlg('Die beiden Personen sind identisch.',  //005726AB-BB
               mtInformation, [mbOK], 0);
    Exit;                                              //005726C0
  end;
  gIntWert1326 := 0;                                  //005726C5-CC
  Screen.Cursor := crHourGlass;                        //005726CE-E9
  Proband1Click(curNum, gIntWert14);                //005726DE-E9 (Sender pushed)
  DataModule2.tblPersonen.FindKey([gIntWert14]);         //005726EE-F8
  s2 := DataModule2.tblPersonenName.AsString + ' ' +        //00572704-24
        DataModule2.tblPersonenVornamen.AsString;
  if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then //0057273C-53
    s2 := s2 + ' * ' + DataModule2.tblPersonenGebjahr.AsString //0057275D-85
  else if Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '' then //00572787-A6
    s2 := s2 + ' ~ ' + DataModule2.tblPersonenTaufjahr.AsString; //005727A8-C6
  s2 := s2 + ' [DS: ' + IntToStr(gIntWert14) + ']'; //005727D0-F2
  DataModule2.tblPersonen.FindKey([eli]);                   //005727F7-08
  Screen.Cursor := crDefault;                          //0057280D-16
  gModus := '';                                 //0057281B-20
  if gIntWert1326 = 0 then                            //00572825-2D
    ShowMessage(s + ' und ' + #13#10 + s2 + #13#10 +   //0057282F-59
                'sind nicht blutsverwandt.')
  else
    ShowMessage(s + ' und ' + #13#10 + s2 + #13#10 +   //00572860-8A
                'sind blutsverwandt.');
end;

procedure TForm13.btnRechtsGrossClick(Sender: TObject);
begin
  { 005730D4: Linie dicker machen - Strichbreite erhohen, max. 3. }
  if pntGrafik.Canvas.Pen.Width < 3 then
  begin
    pntGrafik.Canvas.Pen.Width := pntGrafik.Canvas.Pen.Width + 1;
    pntGrafik.Refresh;
  end;
end;

procedure TForm13.Vorf_erm1(AGens, AShift: Integer);
var
  StartNum: Integer;    //00563D38 [ebp-10]
  GenLimit: Integer;    //00563D12 [ebp-8] (EDX)
  SlotShift: Integer;   //00563D0F [ebp-0C] (ECX)
  MaxSlot: Integer;     //00563E1F [ebp-14]
  TermFlag: Integer;    //00563D3D [ebp-18]
  ParentCount: Integer; //00563D40 [ebp-1C]
  Partner: AnsiString;  //00563E17 [ebp-20]
  IterLeft: Integer;    //00563E5F [ebp-24]
  line, dRes, sVerbind: AnsiString;  //[ebp-15C/-158, -188, -144]
  sv: ShortString;      //00563EF0 [ebp-12C] LStrToString-Puffer
  p, q: PByte;          //00563E67 ebx / 00563D4C
  zeilenIndex: Integer;         //00563E62 Zeilenindex
  n, v, j, t, prevNum: Integer;
begin
  { 00563CF8: Vorfahrenspiegel: BFS ueber den TPersonRec-Spiegel
    (gPersonenSpiegel, Zeile r = 61F30C + $214*(r-1) = 61F0F8 + $214*r).
    Ausgangszeile 1 = Table1-Datensatz StartNum; Vater einer Zeile r
    landet in Zeile 2*r (+0-Ebene 61F0F8-Pool), Mutter in Zeile 2*r+1
    (61F30C-Pool). Pro Zeile: FindKey Table1, Name/Geschlecht (trim+
    uppercase, max. $28), IDNR/Religion in die Zeile, HeckTeil
    Table10 (Index 'num'): nur wenn Epnum = Nummer der Vorzeile; per
    Table10Verbind 'Ehes'->'ooS '/'oo ' (Sa/H-Datum) bzw. 'and'->
    'o-o ' (H-Datum); Partnerzelle [Zeile r-1]+$189 nur Geschlecht
    'W'. danach Slot-Loop j = 0..$28 (Round(j^2)) und Vater/Mutter-
    Expansionsmorph. AShift ([ebp-0C]) skaliert die Slotbasis
    Round(MaxSlot^2)*AShift + zeilenIndex - Round(MaxSlot^2). Deviations:
    init-Loop [q-$10]/[q-8] (Zeile 0 Schwanz +$204/+$20C, vor der
    1-basierten recon-Spiegelfamilie) nur fuer t > 1; Partner-/Epnum-
    Vorzeilenzugriff fuer zeilenIndex = 1 uebersprungen; Strcat-Varianten
    via Delphikat; GetText + UpperCase/Trim zusammengefasst. }
  GenLimit := AGens;                                     //00563D12
  SlotShift := AShift;                                   //00563D0F
  StartNum := DataModule2.tblPersonenNummer.AsInteger;        //00563D26-38
  TermFlag := 0;                                         //00563D3B-3D
  ParentCount := 1;                                      //00563D40
  q := PByte(PChar(@gPersonenSpiegel));                     //00563D4C
  t := $13880;                                           //00563D47
  repeat
    PInteger(q)^ := 0;                                   //00563D53
    if t > 1 then                                        //00563D57 Deviation
    begin
      PInteger(PChar(q) - $10)^ := 0;                    //00563D57
      PInteger(PChar(q) - 8)^ := 0;                      //00563D5C
    end;
    (PChar(q) + $137)^ := #0;                            //00563D5F
    PInteger(PChar(q) + $C)^ := 0;                       //00563D68
    PInteger(PChar(q) + 8)^ := 0;                        //00563D6D
    PInteger(PChar(q) + $10)^ := 0;                      //00563D72
    PInteger(PChar(q) + $14)^ := 0;                      //00563D77
    PInteger(PChar(q) + 4)^ := 0;                        //00563D7C
    (PChar(q) + $189)^ := #0;                            //00563D7F
    Inc(q, $214);                                        //00563D86
    Dec(t);                                              //00563D8C
  until t = 0;
  DataModule2.tblPersonen.Open;                               //00563D8F-59
  DataModule2.tblPersonen.IndexName := '';                    //00563DA8
  DataModule2.tblPersonen.FindKey([StartNum]);                //00563DC8
  DataModule2.tblEhen2.Open;                              //00563DDA
  DataModule2.tblEhen2.IndexName := 'num';                //00563DF1
  PInteger(PChar(AncestorRec(1)) + 8)^ := 1;             //00563DF6 [61F314]
  SetAncestorNum(1, DataModule2.tblPersonenNummer.AsInteger); //00563E00-12
  Partner := '';                                         //00563E17
  MaxSlot := -1;                                         //00563E1F
  Screen.Cursor := crHourGlass;                          //00563E26-31
  IterLeft := Round(Power(2.0, GenLimit)) - 1;           //00563E36-56
  if IterLeft > 0 then                                   //00563E57-59
  begin
    zeilenIndex := 1;                                            //00563E62
    repeat
      p := AncestorRec(zeilenIndex);                             //00563E67
      n := PInteger(p)^;                                 //00563E6C
      if n > 0 then
      begin
        DataModule2.tblPersonen.FindKey([n]);                 //00563E7D-8C
        n := DataModule2.tblPersonenNummer.AsInteger;         //00563E91-A3
        PInteger(p)^ := n;                               //00563EA3
        sv := Trim(UpperCase(DataModule2.tblPersonenGeschlecht.AsString)); //00563EA5-EF
        if Length(sv) > $28 then SetLength(sv, $28);     //00563F03
        PShortString(PChar(p) + $137)^ := sv;            //00563EFB
        sv := DataModule2.tblPersonenIDNR.AsString;           //00563F08-44
        if Length(sv) > $28 then SetLength(sv, $28);
        PShortString(PChar(p) + $10E)^ := sv;            //00563F3C
        sv := DataModule2.tblPersonenReligion.AsString;       //00563F49-85
        if Length(sv) > $28 then SetLength(sv, $28);
        PShortString(PChar(p) + $160)^ := sv;            //00563F7D
        PInteger(PChar(p) + 8)^ := zeilenIndex;                  //00563F8A
        v := DataModule2.tblPersonenVater.AsInteger;          //00563F8D-F9
        if v > 0 then                                    //00563FA1
          PInteger(PChar(p) + 4)^ := 1                   //00563FB9
        else if DataModule2.tblPersonenMutter.AsInteger > 0 then  //00563FB7
          PInteger(PChar(p) + 4)^ := 1;
      end
      else
      begin
        PInteger(p)^ := 0;                               //00563FC2-64
        PInteger(PChar(p) + 8)^ := zeilenIndex;                  //00563FC6
      end;
      DataModule2.tblEhen2.First;                         //00563FC9-D6
      if PShortString(PChar(p) + $137)^ = 'W' then       //00563FDB-F0
      begin
        if DataModule2.tblEhen2.FindKey([n]) then         //00563FF6-18
        begin
          prevNum := 0;                                  //Deviation, zeilenIndex = 1
          if zeilenIndex > 1 then
            prevNum := PInteger(PChar(p) - $214)^;       //00564035 [ebx-$214]
          while (not DataModule2.tblEhen2.Eof) and        //0056439E-9C
                (DataModule2.tblEhen2Nummer.AsInteger = n) do
          begin
            if DataModule2.tblEhen2Epnum.AsInteger = prevNum then  //00564023-3B
            begin
              sVerbind := DataModule2.tblEhen2Verbind.AsString;    //00564041-59
              if Pos('Ehes', sVerbind) > 0 then           //00564064-6B
              begin
                if (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') or  //00564071-A1
                   (Trim(DataModule2.tblEhen2Saort.AsString) <> '') then //005640BB-D3
                begin
                  line := DataModule2.tblEhen2Satag.AsString + '.' +     //005640D9-48
                          DataModule2.tblEhen2Samonat.AsString + '.' +
                          DataModule2.tblEhen2Sajahr.AsString;
                  sub_00563A0C(line, dRes);              //00564159
                  Partner := 'ooS ' + dRes;              //0056416C
                  Partner := Partner + ' ' +             //00564171-9F
                    DataModule2.tblEhen2Saort.AsString;
                end
                else
                begin
                  line := DataModule2.tblEhen2Htag.AsString + '.' +      //005641A9-18
                          DataModule2.tblEhen2Hmonat.AsString + '.' +
                          DataModule2.tblEhen2Hjahr.AsString;
                  sub_00563A0C(line, dRes);              //00564229
                  Partner := 'oo ' + dRes;               //00564237
                  Partner := Partner + ' ' +             //00564241-6F
                    DataModule2.tblEhen2Hort.AsString;
                end;
              end
              else if Pos('and', sVerbind) > 0 then      //00564291-A3
              begin
                line := DataModule2.tblEhen2Htag.AsString + '.' +         //005642A9-18
                        DataModule2.tblEhen2Hmonat.AsString + '.' +
                        DataModule2.tblEhen2Hjahr.AsString;
                sub_00563A0C(line, dRes);                //00564329
                Partner := 'o-o ' + dRes;                //00564337
                Partner := Partner + ' ' +               //00564341-6F
                  DataModule2.tblEhen2Hort.AsString;
              end;
              Break;                                     //005643B8
            end;
            DataModule2.tblEhen2.Next;                    //00564376-83
          end;
          if Trim(Partner) <> '' then                    //005643CF-E4
            if zeilenIndex > 1 then                              //Deviation, zeilenIndex = 1
            begin
              sv := Partner;                             //005643E6-F4
              if Length(sv) > $28 then SetLength(sv, $28);
              PShortString(PChar(p) - $8B)^ := sv;       //005643FF Zeile zeilenIndex-1, +$189
            end;
        end;
      end;
      Partner := '';                                     //0056440C-14
      for j := 0 to $28 do                               //00564414-7D
        if (zeilenIndex >= Round(Power(2.0, j))) and (j > MaxSlot) then  //00564416-5A
        begin
          PInteger(PChar(p) + $C)^ := j + 1;             //0056445C
          MaxSlot := j;                                  //00564462
          if ParentCount = 0 then                        //00564465-69
            TermFlag := 1                                //0056446B
          else
            ParentCount := 0;                            //00564474-76
        end;
      if TermFlag = 1 then Break;                        //0056447F-83
      j := Round(Power(2.0, MaxSlot));                   //00564489-A9
      v := j * SlotShift + (zeilenIndex - Round(Power(2.0, MaxSlot)));   //005644AB-D3
      PInteger(PChar(p) + $10)^ := v;                    //005644D5
      PInteger(PChar(p) + $14)^ := zeilenIndex;                  //005644D8
      if n > 0 then                                      //005644F7-FA
      begin
        v := DataModule2.tblPersonenVater.AsInteger;          //005644FC-0E
        if v > 0 then
        begin
          PInteger(PChar(AncestorRec(2 * zeilenIndex)))^ := v;   //00564524
          Inc(ParentCount);                              //0056452B
        end;
        v := DataModule2.tblPersonenMutter.AsInteger;         //0056452E-42
        if v > 0 then
        begin
          PInteger(PChar(AncestorRec(2 * zeilenIndex + 1)))^ := v;  //00564556
          Inc(ParentCount);                              //0056455D
        end;
      end;
      Inc(zeilenIndex);                                          //00564560
      Dec(IterLeft);                                     //00564567
    until IterLeft = 0;                                  //0056456A
  end;
  if MaxSlot + 1 < GenLimit then                         //00564570-77
    GenLimit := MaxSlot;                                 //00564579-7C
  DataModule2.tblPersonen.FindKey([StartNum]);                //0056457F-98
  Screen.Cursor := crDefault;                            //0056459D-A6
  if GenLimit > 3 then                                   //005645AB-B1
    btnSymmetrie.Visible := True;
end;

procedure TForm13.memein(AValue: Integer);
var
  conn: ShortString;
  berufText, text1, text2, zeile: AnsiString;
begin
  { 00566220: fills memNotizen with the current Table17 person'text1 data lines
    and (for chart modes) the marriage records of the person with the
    spouse whose number equals AValue, walking Table18 by index 'num'.
    EBP aliases as in the listing; field offsets mapped in Unit2. }
  memNotizen.Clear;                                      //0056624C-54
  berufText := '';                                      //005662CC-D4 [ebp-14]
  if gIntWert126 = 1 then
    text1 := TForm13ViewModel.NameMitBekenntnis(
      DataModule2.tblPersonen7Name.AsString,
      DataModule2.tblPersonen7Religion.AsString,
      DataModule2.tblPersonen7Vornamen.AsString)
  else
    text1 := DataModule2.tblPersonen7Name.AsString + ' ' +
      DataModule2.tblPersonen7Vornamen.AsString;
  memNotizen.Lines.Add(text1);                               //0056632F-43
  if gIntWert124 = 1 then                         //00566346-4D
  begin
    text2 := DataModule2.tblPersonen7Beruf.AsString;        //0056634F-5F
    if Trim(text2) <> '' then                          //00566362-7A
      berufText := DataModule2.tblPersonen7Beruf.AsString;   //0056637C-89
  end;
  if gIntWert125 = 1 then                         //0056638C-93
  begin
    text2 := DataModule2.tblPersonen7Hausname.AsString;     //00566395-A5
    if Trim(text2) <> '' then                          //005663A8-C0
    begin
      if berufText = '' then                            //005663C2-C6
        berufText := DataModule2.tblPersonen7Hausname.AsString  //005663C8-D5
      else
        berufText := berufText + ' ' +                      //005663DA-4E (Cat3)
          DataModule2.tblPersonen7Hausname.AsString;
    end;
  end;
  if Length(berufText) > 0 then                         //00566408-0C
    memNotizen.Lines.Add(berufText);                         //0056640E-1F
  if (Trim(DataModule2.tblPersonen7Gebjahr.AsString) <> '') or  //00566422-4D
     (Trim(DataModule2.tblPersonen7Gebort.AsString) <> '') then
  begin
    zeile := '* ' +                                  //00566480-E5 CatN 5
      DataModule2.tblPersonen7Gebtag.AsString + '.' +
      DataModule2.tblPersonen7Gebmonat.AsString + '.' +
      DataModule2.tblPersonen7Gebjahr.AsString;
    sub_00563A0C(zeile, text1);                          //005664F6
    zeile := text1 + ' ' +                               //005664FB-52 CatN 4
      DataModule2.tblPersonen7Gebort.AsString;
    memNotizen.Lines.Add(zeile);                          //00566535-43
  end
  else if (Trim(DataModule2.tblPersonen7Taufjahr.AsString) <> '') or  //00566546-71
          (Trim(DataModule2.tblPersonen7Taufort.AsString) <> '') then
  begin
    zeile := '~ ' +                                  //005665A4-59 CatN 5
      DataModule2.tblPersonen7Tauftag.AsString + '.' +
      DataModule2.tblPersonen7Taufmonat.AsString + '.' +
      DataModule2.tblPersonen7Taufjahr.AsString;
    sub_00563A0C(zeile, text1);                          //0056661A
    zeile := text1 + ' ' +                               //0056661F-25
      DataModule2.tblPersonen7Taufort.AsString;
    memNotizen.Lines.Add(zeile);                          //00566659-67
  end;
  if (Trim(DataModule2.tblPersonen7Stjahr.AsString) <> '') or  //0056666A-95
     (Trim(DataModule2.tblPersonen7Stort.AsString) <> '') then
  begin
    zeile := '+ ' +                                  //005666C8-2D CatN 5
      DataModule2.tblPersonen7Sttag.AsString + '.' +
      DataModule2.tblPersonen7Stmonat.AsString + '.' +
      DataModule2.tblPersonen7Stjahr.AsString;
    sub_00563A0C(zeile, text1);                          //0056673E
    zeile := text1 + ' ' +                               //00566743-49
      DataModule2.tblPersonen7Stort.AsString;
    memNotizen.Lines.Add(zeile);                          //0056677D-B
  end
  else if (Trim(DataModule2.tblPersonen7Begjahr.AsString) <> '') or  //00566793-BE
          (Trim(DataModule2.tblPersonen7Begort.AsString) <> '') then
  begin
    zeile := '# ' +                                  //005667F1-56 CatN 5
      DataModule2.tblPersonen7Begtag.AsString + '.' +
      DataModule2.tblPersonen7Begmonat.AsString + '.' +
      DataModule2.tblPersonen7Begjahr.AsString;
    sub_00563A0C(zeile, text1);                          //00566867
    zeile := text1 + ' ' +                               //0056686C-72
      DataModule2.tblPersonen7Begort.AsString;
    memNotizen.Lines.Add(zeile);                          //005668A6-B4
  end;                                              //005668B7
  if Pos('Vorgr', gModus) > 0 then           //005668B7-05
  begin
    if AValue > 0 then                              //0056690B-0F
    begin
      DataModule2.tblEhen4.IndexName := 'num';       //00566915-22
      DataModule2.tblEhen4.First;                    //0056692F
      if DataModule2.tblEhen4.FindKey([              //00566934-5E
            DataModule2.tblPersonen7Nummer.AsInteger]) then
      begin
        memNotizen.Lines.Add('--------');                //0056696B-7C
        while (not DataModule2.tblEhen4.Eof) and     //00566DEA-99 head/rec
              (DataModule2.tblEhen4Nummer.AsInteger =
               DataModule2.tblPersonen7Nummer.AsInteger) do
        begin
          conn := 'o-o';                            //0056699D6 (005669D6)
          if Pos('Ehe',                             //005669A0-BE
                 DataModule2.tblEhen4Verbind.AsString) > 0 then
            conn := 'oo';                           //005669C7-D3
          if conn = 'oo' then                      //005669DD-EF AStrCmp
          begin
            if (Trim(DataModule2.tblEhen4Sajahr.AsString) <> '') or  //005669F5-53
               (Trim(DataModule2.tblEhen4Saort.AsString) <> '') then
            begin
              zeile := conn + ' ' +                 //00566A53-C5 CatN 5
                DataModule2.tblEhen4Satag.AsString + '.' +
                DataModule2.tblEhen4Samonat.AsString + '.' +
                DataModule2.tblEhen4Sajahr.AsString;
              sub_00563A0C(zeile, text1);                //00566AFB
              zeile := text1 + ' ' +                    //00566B00-BA
                DataModule2.tblEhen4Saort.AsString;
              memNotizen.Lines.Add(zeile);               //00566B3A-B
            end
            else if (Trim(DataModule2.tblEhen4Hjahr.AsString) <> '') or  //00566B50-8C
                    (Trim(DataModule2.tblEhen4Hort.AsString) <> '') then
            begin
              zeile := conn + ' ' +                 //00566BAE-5 CatN 5
                DataModule2.tblEhen4Htag.AsString + '.' +
                DataModule2.tblEhen4Hmonat.AsString + '.' +
                DataModule2.tblEhen4Hjahr.AsString;
              sub_00563A0C(zeile, text1);                //00566C56
              zeile := text1 + ' ' +                    //00566C5B-C1
                DataModule2.tblEhen4Hort.AsString;
              memNotizen.Lines.Add(zeile);               //00566C95-A3
            end
            else
              memNotizen.Lines.Add(conn);               //00566CA8-FE
          end;                                     //00566CCD
          if conn = 'o-o' then                     //00566CCD-DF AStrCmp
          begin
            zeile := conn + ' ' +                   //00566CE5-C7 CatN 5
              DataModule2.tblEhen4Htag.AsString + '.' +
              DataModule2.tblEhen4Hmonat.AsString + '.' +
              DataModule2.tblEhen4Hjahr.AsString;
            sub_00563A0C(zeile, text1);                  //00566D8D
            zeile := text1 + ' ' +                      //00566D92-8
              DataModule2.tblEhen4Hort.AsString;
            memNotizen.Lines.Add(zeile);                 //00566DCC-DA
          end;
          DataModule2.tblEhen4.Next;                //00566DDD-E5
        end;                                       //00566E1F
      end;
    end;
  end;                                               //00566E1F
  if Pos('Nachgr', gModus) > 0 then           //00566E1F-33
  begin
    if AValue > 0 then                               //00566E39-3D
    begin
      DataModule2.tblEhen4.IndexName := 'num';        //00566E43-50
      DataModule2.tblEhen4.First;                     //00566E5D
      if DataModule2.tblEhen4.FindKey([               //00566E62-8C
           DataModule2.tblPersonen7Nummer.AsInteger]) then
      begin
        memNotizen.Lines.Add('--------');                 //00566E99-AA
        while (not DataModule2.tblEhen4.Eof) and      //0056743E-4D head
              (DataModule2.tblEhen4Nummer.AsInteger =
               DataModule2.tblPersonen7Nummer.AsInteger) do
        begin
          conn := 'o-o';                             //00566ECA-F4
          if Pos('Ehe',
                 DataModule2.tblEhen4Verbind.AsString) > 0 then
            conn := 'oo';                            //00566EF5-FE
          if conn = 'oo' then                       //00566F0B-1D
          begin
            if (Trim(DataModule2.tblEhen4Sajahr.AsString) <> '') or  //00566F23-81
               (Trim(DataModule2.tblEhen4Saort.AsString) <> '') then
            begin
              zeile := conn + ' (S) ' +              //00566F81-79 CatN 5
                DataModule2.tblEhen4Satag.AsString + '.' +
                DataModule2.tblEhen4Samonat.AsString + '.' +
                DataModule2.tblEhen4Sajahr.AsString;
              sub_00563A0C(zeile, text1);                //00567029
              zeile := text1 + ' ' +                    //0056702E-FA
                DataModule2.tblEhen4Saort.AsString;
              memNotizen.Lines.Add(zeile);               //00567068-76
            end
            else if (Trim(DataModule2.tblEhen4Hjahr.AsString) <> '') or  //0056707E-D6
                    (Trim(DataModule2.tblEhen4Hort.AsString) <> '') then
            begin
              if DataModule2.tblEhen4Htag.AsString = 'HK' then  //005670DC-FF
              begin
                zeile := conn + ' ' +               //00567202-9 CatN 5
                  DataModule2.tblEhen4Htag.AsString + '.' +
                  DataModule2.tblEhen4Hmonat.AsString + '.' +
                  DataModule2.tblEhen4Hjahr.AsString;
                sub_00563A0C(zeile, text1);              //005672AA
                zeile := text1 + ' ' +                  //005672AF-B5
                  DataModule2.tblEhen4Hort.AsString;
                memNotizen.Lines.Add(zeile);             //005672E9-F7
              end
              else
              begin
                zeile := conn + ' (K) ' +           //00567105-AD CatN 5
                  DataModule2.tblEhen4Htag.AsString + '.' +
                  DataModule2.tblEhen4Hmonat.AsString + '.' +
                  DataModule2.tblEhen4Hjahr.AsString;
                sub_00563A0C(zeile, text1);              //005671AD
                zeile := text1 + ' ' +                  //005671B2-B8
                  DataModule2.tblEhen4Hort.AsString;
                memNotizen.Lines.Add(zeile);             //005671EC-FA
              end;
            end
            else
              memNotizen.Lines.Add(conn);               //005672FC-31
          end;                                     //00567321
          if conn = 'o-o' then                     //00567321-33
          begin
            zeile := conn + ' ' +                   //00567339-F7 CatN 5
              DataModule2.tblEhen4Htag.AsString + '.' +
              DataModule2.tblEhen4Hmonat.AsString + '.' +
              DataModule2.tblEhen4Hjahr.AsString;
            sub_00563A0C(zeile, text1);                  //005673E1
            zeile := text1 + ' ' +                      //005673E6-EC
              DataModule2.tblEhen4Hort.AsString;
            memNotizen.Lines.Add(zeile);                 //00567420-2E
          end;
          DataModule2.tblEhen4.Next;                //00567431-39
        end;                                       //00567473
      end;
    end;
  end;
end;

procedure TForm13.zerleg(AVal1: Integer; AVal2: Integer; ACanvas: TCanvas);
var
  slotIndex, textRest, maxBreite, randAbstand, i, textBreite: Integer;
  line: AnsiString;
begin
  { 005675D8: word-wraps Lines of memNotizen into ChartSlotAnsi(0..24) slots,
    breaking at ' ', ',', '-', '.' so each segment fits
    Round(AVal1 * gNumWert132) - 5 pixel columns (measured with
    ACanvas, where line 0 gets fsBold). A line without any of the four
    separators that does not fit is skipped entirely (0056772A).
    AVal2 (ecx at entry) is dead - the compiler just saves it. Slots
    beyond the first one of an overflowing line get '#' appended when
    they come from line 0 (005678FF). Tail updates gIntWert1321/37C.
    EBP aliases: [ebp-8] line, [ebp-0C] i, [ebp-10] slotIndex, [ebp-14]
    textRest, [ebp-18] randAbstand, [ebp-1C] maxBreite, [ebp+8] ACanvas. }
  ACanvas.Font.Name := gStrWert13;               //00567602-0E
  randAbstand := 5;                                       //00567613 [ebp-18]
  gIntWert1321 := 0;                               //0056761A-1C
  maxBreite := Round(AVal1 * gNumWert132);            //00567624-34 [ebp-1C]
  slotIndex := 0;                                       //00567639 [ebp-10]
  for i := 0 to memNotizen.Lines.Count - 1 do            //0056764F-70 [ebp-0C]
  begin
    line := memNotizen.Lines[i];                         //00567677-8E [ebp-8]
    ACanvas.Font.Style := [];                       //0056768F-9D
    if i = 0 then                                   //0056769D-A3
      ACanvas.Font.Style := [fsBold];               //005676A8-B9
    if ACanvas.TextWidth(line) < maxBreite - randAbstand then //005676B9-CC
    begin
      ChartSlotAnsi(slotIndex)^ := line;                //005676CE-DB
      Inc(slotIndex);                                   //005676E0
      Continue;                                     //005676E3 -> 00567977
    end;
    if (Pos(' ', line) = 0) and                     //005676E8-2A
       (Pos(',', line) = 0) and
       (Pos('-', line) = 0) and
       (Pos('.', line) = 0) then
      Continue;                                     //0056772A -> 00567977
    // first split 00567730-7822 (no '#' marker on this segment)
    textRest := 0;                                     //00567744? implicit
    for textBreite := 1 to Length(line) - 1 do            //00567735-BA
    begin
      if line[textBreite] in [' ', ',', '-', '.'] then    //00567742-60
      begin
        if ACanvas.TextWidth(Copy(line, 1, textBreite - 1)) <  //00567762-B3
           maxBreite - randAbstand then
          textRest := textBreite;                            //0056778D
      end
      else
        Continue;
      if ACanvas.TextWidth(Copy(line, 1, textBreite - 1)) >=   //00567790-B6
         maxBreite - randAbstand then
        Break;                                      //005677B6
    end;
    ChartSlotAnsi(slotIndex)^ := Copy(line, 1, textRest);  //005677BC-D2
    if Trim(ChartSlotAnsi(slotIndex)^) <> '' then       //005677D7-F2
      Inc(slotIndex);
    line := Trim(Copy(line, textRest + 1, Length(line)));   //005677F5-89
    while Trim(line) <> '' do                       //00567962-71 -> 00567827
    begin
      if ACanvas.TextWidth(line) < maxBreite - randAbstand then    //00567827-3A
        textRest := Length(line) + 1                   //0056783C-45
      else
      begin
        for textBreite := 1 to Length(Trim(line)) - 1 do  //0056784D-68
        begin
          if line[textBreite] in [' ', ',', '-', '.'] then  //0056786A-88
          begin
            if ACanvas.TextWidth(Copy(line, 1, textBreite - 1)) <  //0056788A-B8
               maxBreite - randAbstand then
              textRest := textBreite;                          //005678B5
          end
          else
            Continue;
          if ACanvas.TextWidth(Copy(line, 1, textBreite - 1)) >= //005678B8-DE
             maxBreite - randAbstand then
            Break;                                    //005678DE
        end;
      end;
      ChartSlotAnsi(slotIndex)^ := Copy(line, 1, textRest);  //005678E4-FA
      if i = 0 then                                   //005678FF-19
        ChartSlotAnsi(slotIndex)^ :=
          ChartSlotAnsi(slotIndex)^ + '#';                //0056790F-14
      if Trim(ChartSlotAnsi(slotIndex)^) <> '' then       //0056791C-37
        Inc(slotIndex);
      line := Trim(Copy(line, textRest + 1, Length(line)));   //00567937-57
    end;                                              //00567962-77
  end;
  gIntWert1321 := slotIndex;                           //00567983-86
  if gIntWert1321 > gIntWert1322 then             //0056798B-9D
    gIntWert1322 := gIntWert1321;
end;

procedure TForm13.FormCreate(Sender: TObject);
begin
  //00570740: Anfangsmasse und Zeichenstift vorbereiten.
  gIntWert1323 := $35C;
  gIntWert1324 := $258;
  gIntWert136 := 0;
  gIntWert138 := 0;
  gIntWert135 := 0;
  gIntWert1322 := 0;
  pntGrafik.Height := $64;
  pntGrafik.Width := $64;
  pntGrafik.Color := $FFFFFF;
  pntGrafik.Canvas.Pen.Width := 1;
end;

procedure TForm13.Vorf_erm;
var
  kette24: AnsiString;    //[ebp-24] 6-Zeichen-Codeketten (root + Vater/Mutter)
  kette28: AnsiString;    //[ebp-28] '*'-Kette der gefunden (订PersNum2Str)
  nameText, textPuffer, textPuffer2, nummer6Text, pfadText: AnsiString; //[-138][-150/-154/-158/-15C/-140][-178]
  geschlechtText, puffer158, puffer15C, puffer154: AnsiString; //[-188/184/18C], [-158], [-15C], [-154]
  summeGeneration: Extended;         //[ebp-10..8] tbyte-Ebene (Summe Generation)
  wertVorGeneration: Extended;         //[ebp-20..18] tbyte (vor Generation)
  berechneterWert: Extended;      //[ebp-168]
  pufferZeigerA, pufferZeigerB, pufferZeigerC: PChar;    //00567A86 ebx / 00567A92 spaltenIndex / 00567A8B [ebp-2C]
  personenNummer: Integer;        //00567B44 ebx
  personenWert, wertVater, wertMutter: Integer;
  zeilenIndex, spaltenIndex, zwischenWert, temporaerWert: Integer;
  sv: ShortString;      //[-138] LStrToString-Puffer
begin
  { 00567A30: chart-Aufbau 'Vorgr1'/'Vorgr2': binary-BFS in den drei
    Chart-Gittern A (gChartRasterA, $198-Stride), B (019764C4) und
    C-Spiegel (015924E4): je Zeile zeilenIndex Table17.FindKey aus 6-Zeichen-
    Codes in [ebp-24]; Grid-Offsets in flat-Dwortformel: [ebx*8+X] =
    X + $198*zeilenIndex, dword-Index (X - $11AE1C4) div 4 (A) bzw. C-Spiegel
    [(X - $15924E4) div 4 + 102*zeilenIndex]. [ebp-10]/[ebp-20] sind zaeh-
    lungweise tbyte-Extended (summeGeneration/wertVorGeneration). Boundary-Test 2^zwischenWert - 1 = zeilenIndex
    (zwischenWert laeuft 1..$14), Levels size 2^(g-1); Modulo-Slot
    ebx mod 2^(gen-1) + 2^(gen-1)*gNumWert13 -> A-Zeile +$38.
    Deviations: exception-frame-LStrArrayClr entfaellt (lokale Ansi-
    Strings), Zwischenstringketten [-13C/-150...] zusammengezogen,
    word-Prefix-Char ueber PWord statt mov word, ss Gender-AStrCmp
    ueber Delphi-Vergleich, tbyte-Init/Кopie durch Extended-Zuwei-
    sung, FindKey-Struct ([ebp-148]+[ebp-144] byte) nebst [ebx*8+
    11AE285] Wword-Speicherkonstanten $4D01/'M' und $5701/'W'. }
  gIntWert136 := 0;                                    //00567A53-5A
  gIntWert138 := 0;                                    //00567A5C
  Screen.Cursor := crHourGlass;                          //00567A61-6C
  if gSuchZaehler = 1 then                              //00567A71-78
    Inc(gIntWert1311, $A);                              //00567A7A
  pufferZeigerA := PChar(@gChartRasterA) + $1A0;                    //00567A81-86
  pufferZeigerC := PChar(@gObjWert133[0]);                        //00567A8B-8B
  pufferZeigerB := PChar(@gChartRasterB) + $1A0;                    //00567A92
  for temporaerWert := 0 to 9999 do                               //00567A81-2C
  begin
    PInteger(pufferZeigerA)^ := 0;                                  //00567A99 [ebx]
    PInteger(pufferZeigerC)^ := 0;                                  //00567AA0 [eax]
    PInteger(pufferZeigerC + 4)^ := 0;
    PInteger(pufferZeigerC + 8)^ := 0;
    PInteger(pufferZeigerB)^ := 0;                                  //00567AA4 [spaltenIndex]
    PInteger(pufferZeigerA + 4)^ := 0;                              //00567AA8 [ebx+4]
    PInteger(pufferZeigerB + 4)^ := 0;                              //00567AAD [spaltenIndex+4]
    (pufferZeigerA + $13A)^ := #0;                                  //00567AB0
    (pufferZeigerB + $13A)^ := #0;                                  //00567AB7
    (pufferZeigerA + $90)^ := #0;                                   //00567ABE
    (pufferZeigerB + $90)^ := #0;                                   //00567AC5
    PInteger(pufferZeigerA + $20)^ := 0;                            //00567ACD [ebx+20]
    PInteger(pufferZeigerB + $20)^ := 0;                            //00567AD3 [spaltenIndex+20]
    PInteger(pufferZeigerA - 8)^ := 0;                              //00567AD8 [ebx-8]
    PInteger(pufferZeigerB - 8)^ := 0;                              //00567AE5 [spaltenIndex-8]
    PInteger(pufferZeigerA - 4)^ := 0;                              //00567AEA [ebx-4]
    PInteger(pufferZeigerB - 4)^ := 0;                              //00567AF7 [spaltenIndex-4]
    PInteger(pufferZeigerA + $14)^ := 0;                            //00567AFC [ebx+14]
    PInteger(pufferZeigerB + $14)^ := 0;                            //00567B01 [spaltenIndex+14]
    PInteger(pufferZeigerA + $18)^ := 0;                            //00567B06 [ebx+18]
    PInteger(pufferZeigerB + $18)^ := 0;                            //00567B0B [spaltenIndex+18]
    PInteger(pufferZeigerA + $0C)^ := 0;                            //00567B10 [ebx+0C]
    PInteger(pufferZeigerB + $0C)^ := 0;                            //00567B15 [spaltenIndex+0C]
    Inc(pufferZeigerB, $198);                                       //00567B18
    Inc(pufferZeigerC, $198);                                       //00567B1E
    Inc(pufferZeigerA, $198);                                       //00567B25
  end;
  personenNummer := DataModule2.tblPersonenNummer.AsInteger;            //00567B32-44
  gIntReserve133 := personenNummer;                               //root title for vz1/vz2
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  gIntWert132 := StrToInt(Form12.SpinEdit1.Text);      //00567B46-63
  gNumWert13 := StrToInt(Form12.SpinEdit2.Text);      //00567B68-91
  DataModule2.tblPersonen7.IndexName := '';                   //00567B92-A1
  DataModule2.tblPersonen7.First;                             //00567BA6-B3
  gIntWert1310 := 1;                                    //00567BB8-C2
  sub_005637C4(personenNummer, kette24);                             //00567BC2-C7
  summeGeneration := 0;                                               //00567BCC-E0 (tbyte)
  wertVorGeneration := 0;                                               //00567BDA-E0 (tbyte)
  zeilenIndex := 1;                                              //00567BE4
  spaltenIndex := 0;                                              //00567BE9
  gIntWert1315 := 0;                                    //00567BED
  kette28 := '';                                           //00567BF2-F5
  while (zeilenIndex < 10000) and
        (Power(2.0, gIntWert132) > zeilenIndex) do               //005681A0-C9
  begin
    sv := DataModule2.tblPersonen7IDNR.AsString;              //00567BFF-C2 [9D0]
    if Length(sv) > 28 then SetLength(sv, 28);           //00567C3F PStrNCpy 28
    ChartAShort(zeilenIndex, $98)^ := sv;                        //00567C2D-3F
    nummer6Text := Copy(kette24, 6 * (zeilenIndex - 1) + 1, 6);            //00567C44-5E
    personenWert := StrToInt(nummer6Text);                                  //00567C63-69
    if personenWert = 0 then                                        //00567C6E-70
    begin
      kette24 := kette24 + '000000000000';                   //00567C72-7F
      SetChartAFlat(102 * zeilenIndex + 3, 0);                    //00567C81 [11AE1D0]
      SetChartAFlat(102 * zeilenIndex + 7, 0);                    //00567C8A [11AE1E0]
      SetChartAFlat(102 * zeilenIndex + 8, 0);                    //00567C93 [11AE1E4]
    end
    else
    begin
      textPuffer := Copy(kette24, 6 * (zeilenIndex - 1) + 1, 6);         //00567C9F-B9 [-14C]
      personenWert := StrToInt(textPuffer);                               //00567CBE-C4
      DataModule2.tblPersonen7.FindKey([personenWert]);                  //00567CD6-EB
      personenWert := DataModule2.tblPersonen7Nummer.AsInteger;          //00567CF0
      sub_005637C4(personenWert, textPuffer);                             //00567CFF-D08?? [-150]
      textPuffer := textPuffer + '*';                                //00567D0D-18
      if Pos(textPuffer, kette28) = 0 then                       //00567D1D-2D
      begin
        sub_005637C4(personenWert, puffer154);                        //00567D44-4A [-154]
        kette28 := kette28 + puffer154 + '*';                  //00567D4F-62 CatN3
      end;
      Inc(gIntWert1315);                                //00567D67
      wertVater := DataModule2.tblPersonen7Vater.AsInteger;          //00567D70-7F [948]
      sub_005637C4(wertVater, puffer158);                         //00567D82-88 [-158]
      wertMutter := DataModule2.tblPersonen7Mutter.AsInteger;         //00567D93-A2 [94C]
      sub_005637C4(wertMutter, puffer15C);                         //00567DA5-B [-15C]
      kette24 := kette24 + puffer158 + puffer15C;                //00567DB0-BE CatN3
      SetChartAFlat(102 * zeilenIndex + 7, 0);                    //00567DC3-C5 [11AE1E0]
      if wertVater > 0 then                                     //00567DD9-DE
        SetChartAFlat(102 * zeilenIndex + 7, zeilenIndex * 2);            //00567DE2-96
      SetChartAFlat(102 * zeilenIndex + 8, 0);                    //00567DED-F0 [11AE1E4]
      if wertMutter > 0 then                                     //00567E05-A
        SetChartAFlat(102 * zeilenIndex + 8, zeilenIndex * 2 + 1);        //00567E0C-11
      SetChartAFlat(102 * zeilenIndex + 3, personenWert);                    //00567E2A [11AE1D0]
      Inc(spaltenIndex);                                          //00567E31
      if gModus = 'Vorgr1' then                   //00567E32-43
      begin
        SetChartAFlat(102 * zeilenIndex + 1, spaltenIndex);                //00567E45 [11AE1C8]
        gObjWert133[102 * (zeilenIndex - 1) + 1] := spaltenIndex; //00567E4C [1592348]
        SetChartAFlat(102 * zeilenIndex, gIntWert1310 + 2);               //00567E53-5B [11AE1C4]
        gObjWert133[102 * (zeilenIndex - 1)] := gIntWert1310 + 2; //00567E62 [1592344]
      end;
      if gModus = 'Vorgr2' then                    //00567E69-7A
      begin
        SetChartAFlat(102 * zeilenIndex, spaltenIndex);                     //00567E7C [11AE1C4]
        gObjWert133[102 * (zeilenIndex - 1)] := spaltenIndex;     //00567E83 [1592344]
        SetChartAFlat(102 * zeilenIndex + 1, gIntWert132 - gIntWert1310 + 1);  //00567E8A-96 [11AE1C8]
        gObjWert133[102 * (zeilenIndex - 1) + 1] := gIntWert132 - gIntWert1310 + 1; //00567E9D [1592348]
      end;
      berechneterWert := wertVater + summeGeneration;                                   //00567EB6-C1 [-168]
      summeGeneration := wertMutter + berechneterWert;                                   //00567EDA-63 [-10]
    end;
    if gSuchZaehler = 1 then                             //00567EF2-F9
    begin
      pfadText := gDatenPfad + '\bilder\b' + IntToStr(personenWert) + 'a.jpg';  //00567EFF-33
      if FileExists(pfadText) then                           //00567F38-45
      begin
        sv := pfadText;                                      //00567F80-FA
        if Length(sv) > 80 then SetLength(sv, 80);        //00567FA5 PStrNCpy $50
        ChartAShort(zeilenIndex, $142)^ := sv;                    //00567F9C-A5
      end;
    end;
    SetChartAFlat(102 * zeilenIndex + 5, gIntWert1310);           //00567FAA-F6 [11AE1D8]
    SetChartAFlat(102 * zeilenIndex + 2, zeilenIndex);                     //00567FB6 [11AE1CC]
    gObjWert133[102 * (zeilenIndex - 1) + 2] := zeilenIndex;     //00567FBD [159234C]
    sv := DataModule2.tblPersonen7IDNR.AsString;               //00567FC4-ED
    if Length(sv) > 28 then SetLength(sv, 28);            //00568001 28
    ChartAShort(zeilenIndex, $98)^ := sv;                         //00567FF2
    berechneterWert := gNumWert13 * Power(2.0, gIntWert1310 - 1);         //00568006-32 [-168]
    personenWert := zeilenIndex mod Round(Power(2.0, gIntWert1310 - 1));             //00568039-71
    PExtended(PChar(@gChartRasterA) + 408 * zeilenIndex + $38)^ := personenWert + berechneterWert;  //0056807D-8B
    geschlechtText := DataModule2.tblPersonen7Geschlecht.AsString;    //00568093-B7 [958]
    if UpperCase(geschlechtText) = 'M' then                      //005680BC-CC
      PWord(PChar(@gChartRasterA) + 408 * zeilenIndex + $C1)^ := $4D01;  //005680CE
    geschlechtText := DataModule2.tblPersonen7Geschlecht.AsString;    //005680D8-FC
    if UpperCase(geschlechtText) = 'W' then                      //005680F6-111
      PWord(PChar(@gChartRasterA) + 408 * zeilenIndex + $C1)^ := $5701;  //00568113
    zwischenWert := 1;                                            //0056811D
    repeat
      if Power(2.0, zwischenWert) - 1.0 = zeilenIndex then                //00568122-51
      begin
        wertVorGeneration := summeGeneration;                                         //00568153-63 (tbyte)
        if summeGeneration > 0 then                                    //00568167-73
        begin
          summeGeneration := 0;                                        //00568175-7D
          spaltenIndex := 0;                                       //00568181
          Inc(gIntWert1310);                             //00568183
        end;
        Break;                                            //00568189
      end;
      Inc(zwischenWert);                                          //0056818B
    until zwischenWert = $15;                                     //0056818C-8F
    if wertVorGeneration = 0 then Break;                                 //00568191-9D
    Inc(zeilenIndex);                                             //0056819F
  end;
  if Printer.Canvas <> gObjTextWert13 then                 //005681CF-DF
  begin
    if wertVorGeneration > 0 then                                        //005681E5-1
      ShowMessage(IntToStr(gIntWert1310 - 1) + ' Generationen / ' +
        IntToStr(Round(Length(kette28) / 7)) + ' Personen gefunden')  //005681F3-56
    else
      ShowMessage(IntToStr(gIntWert1310) + ' Generationen / ' +
        IntToStr(Round(Length(kette28) / 7)) + ' Personen gefunden');  //00568268-C4
    if wertVorGeneration > 0 then                                        //0056825B-66
      gIntWert139 := gIntWert1310 - 1                  //00568261 wait: [-28]...
    else
      gIntWert139 := gIntWert1310;                     //005682CF-D4
  end;
  if gModus = 'Vorgr1' then                        //005682D9
  begin
    zeilenIndex := 1;                                             //005682EC
    if gIntWert1310 - gIntWert139 - 1 <> 0 then        //005682F1-FD
    begin
      gIntWert138 := 0;                                 //005682FF
      while ChartAFlat(102 * zeilenIndex + 2) > 0 do              //00568344-3F
      begin
        SetChartAFlat(102 * zeilenIndex + 1, ChartAFlat(102 * zeilenIndex + 1) - gIntWert139 + gIntWert1310);  //00568308-1B
        if ChartAFlat(102 * zeilenIndex + 1) > gIntWert138 then  //00568322-32
          gIntWert138 := ChartAFlat(102 * zeilenIndex + 1);      //00568334-3E
        Inc(zeilenIndex);                                          //00568343
      end;
    end;
  end;
  if gModus = 'Vorgr2' then                        //00568351
  begin
    zeilenIndex := 1;                                             //00568364
    if gIntWert1310 - gIntWert139 - 1 <> 0 then        //00568369-75
    begin
      gIntWert138 := 0;                                 //00568377
      while (ChartAFlat(102 * zeilenIndex + 2) > 0) and
            (ChartAFlat(102 * zeilenIndex + 5) <= gIntWert139) do  //005683BC-CC
      begin
        SetChartAFlat(102 * zeilenIndex + 1, ChartAFlat(102 * zeilenIndex + 1) + gIntWert1310 - gIntWert132);  //00568380-93
        gObjWert133[102 * (zeilenIndex - 1) + 1] :=
          ChartAFlat(102 * zeilenIndex + 1);
        if ChartAFlat(102 * zeilenIndex + 1) > gIntWert138 then  //0056839A-AA
          gIntWert138 := ChartAFlat(102 * zeilenIndex + 1);      //005683AC-B6
        Inc(zeilenIndex);                                          //005683BB
      end;
    end;
  end;
  Screen.Cursor := crDefault;                             //005683CE-DC
  gObjTextWert13 := pntGrafik.Canvas;                      //005683DC-F0
  pntGrafik.Refresh;                                      //005683F0-F9
end;

procedure TForm13.btnSymmetrieClick(Sender: TObject);
begin
  //005707C0: zwischen symmetrisch / asymmetrisch umschalten.
  if gIntWert13 <> 0 then
    gIntWert13 := 0
  else
    gIntWert13 := 1;
  if gIntWert13 <> 0 then
    btnSymmetrie.Caption := 'asym.'
  else
    btnSymmetrie.Caption := 'symm.';
  pntGrafik.Refresh;
end;

procedure TForm13.btnNachRechtsClick(Sender: TObject);
begin
  { 00570838: Verschiebungen in beiden Achsen -> Graphik neu zeichnen. }
  Inc(gIntWert1312, 10);
  Inc(gChartZeilenHoehe, 10);
  pntGrafik.Refresh;
end;

procedure TForm13.sbtBoxMehrClick(Sender: TObject);
begin
  //0057082C: nur Form13 schliessen.
  Close;
end;

procedure TForm13.FormShow(Sender: TObject);
begin
  //00570294: Tabellen oeffnen, Skaliermasse setzen und je nach
  //Aufrufmodus (gModus) das Bild vorbereiten.
  gIntWert1325 := 0;
  gNumWert132 := 1.0;
  gStrWert13 := 'Arial';
  FGrafikBereit := False;
  btnSymmetrie.Visible := False;
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  DataModule2.tblEhen4.Open;
  { Relationships are built from Table1/Table17 using the current table
    cursor. Re-select the displayed record after options/filter handling so
    every chart mode starts from the same person. }
  if (Form1.AngezeigtePersonNummer > 0) and
     (Form1.AngezeigtePersonNummer <> DataModule2.tblPersonenNummer.AsInteger) then
    DataModule2.tblPersonen.FindKey([Form1.AngezeigtePersonNummer]);
  DataModule2.tblPersonenNummer.Value; //05702F3: Feldzugriff ohne Verwertung des Ergebnisses
  gIntWert133 := 0;
  gIntWert134 := 0;
  gGrafikSkala := 0.63; //Listing 7AE147AE/0A147AE14/3FFE](Extended)
  gIntWert1 := Round(gGrafikSkala * 6);
  gIntWert1312 := $14;
  gIntWert1311 := Round(gGrafikSkala * 120);
  gObjTextWert13 := pntGrafik.Canvas;
  scrVertikal.Position := 0;
  scrHorizontal.Position := 0;
  if (gModus = 'Vorgr1') or (gModus = 'Vorgr2') then
  begin
    Vorf_erm;
  end;
  if (gModus = 'Nachgr1') or (gModus = 'Nachgr2') then
  begin
    Nach_erm;
  end;
  FGrafikBereit := True;
  pntGrafik.Refresh;
end;

procedure TForm13.sbtZoomAlleClick(Sender: TObject);
begin
  //00570694: Zeichensatz waehlen (fuer Bild und Druck gleicher Stift).
  gObjTextWert13.Font.Name := 'Arial';                     //005706A6-BC
  if dlgSchrift.Execute then
    gStrWert13 := dlgSchrift.Font.Name;
  pntGrafik.Refresh;
end;

procedure TForm13.UpDown1Click;
begin
  { 005661E8: Zoom herabsetzen, aber nicht unter 1. }
  if gGrafikSkala > 1 then
    gGrafikSkala := gGrafikSkala - 0.1;
end;

procedure TForm13.sbtBoxWenigerClick(Sender: TObject);
begin
  { 005704A8: Druckvorbereitung schafft die Aufrufkontexte und
    Graphik auf dem Drucker drucken. }
  if not dlgDrucken.Execute then                        //005704B2-C2
  begin
    gNumWert132 := 1.0;                                 //0057061E-39
    gObjTextWert13 := pntGrafik.Canvas;                     //0057063C-48
    Exit;                                                 //0057064D
  end;
  gObjTextWert13 := Printer.Canvas;                        //005704C8-D2
  try                                                     //005704D7-E2
    if gModus = 'Vorgr1' then
      vr1;                                                //005704E5-FD
    if gModus = 'Vorgr2' then
      Vr2;                                                //00570502-1A
    if gModus = 'Nachgr1' then
      nr1;                                                //0057051F-37
    if gModus = 'Nachgr2' then
      nr2;                                                //0057053C-55
    Printer.BeginDoc;                                     //00570559-E2
    if gModus = 'Vorgr1' then
      vz1(Printer.Canvas);                                //00570563-85
    if gModus = 'Vorgr2' then
      vz2(Printer.Canvas);                                //0057058A-C2
    if gModus = 'Nachgr1' then
      nz1(Printer.Canvas);                                //005705B1-FA
    if gModus = 'Nachgr2' then
      nz2(Printer.Canvas);                                //005705D8-FA
  finally                                                 //00570617-38
    Printer.EndDoc;                                       //0057060C-16
  end;
end;

procedure TForm13.FormClose(sender:tobject;var action:tcloseaction);
begin
  //00570728: Form12 schliessen und Form13 unsichtbar stellen.
  { gForm12Zeiger^ ist Form12; gForm13Zeiger ist Form13. }
  FGrafikBereit := False;
  Form12.Close;
  Form13.Hide;
end;

procedure TForm13.btnNachLinksClick(Sender: TObject);
begin
  { 00570854: Vertikale Verschiebung zuruecksetzen -> Graphik neu zeichnen. }
  if gChartZeilenHoehe > 30 then
  begin
    Dec(gChartZeilenHoehe, 10);
    pntGrafik.Refresh;
  end;
  if gIntWert1311 > 60 then
  begin
    Dec(gIntWert1312, 10);
    pntGrafik.Refresh;
  end;
end;

procedure TForm13.vr1;
var
  i, row, zwischenWert, textX, textY: Integer;
  fScale: Extended;
  tmp: AnsiString;
begin
  { 00570D1C: the "Vorgeneration 1" variant of Vr2 (0056904C). Same
    skeleton - canvas/font metrics, per-row memein/zerleg fill of grid
    A, 10000-row grid C copy, horizontal layout, scrollbar setup - but
    the metric constants are swapped/shuffled: gChartXAbstand = 30 and
    gChartYAbstand = 20 (Vr2: 20/30). The bitmap scale gObjTextWert13
    gate and the printer branch (fScale = 0x4001.. mantissa C0 -> 7.0)
    are identical in shape. Registers/EBP slots as in the listing. }
  tmp := '';                                        //00570D25-2A [ebp-18]
  Screen.Cursor := crHourGlass;                     //00570D40-4B
  fScale := 1.0;                                    //00570D50-5B [ebx]
  if pntGrafik.Canvas <> gObjTextWert13 then         //00570D61-76
    fScale := 1.13;                                 //00570D78-B5
  gIntWert1313 := Round(gGrafikSkala * 45 * fScale);  //00570D8B-A0
  gIntWert1314 := 20;                              //00570DA5
  gChartXAbstand := Round(gGrafikSkala * 30 * fScale);  //00570DAF-C4
  gChartYAbstand := Round(gGrafikSkala * 20 * fScale);  //00570DC9-DE
  gIntWert1311 := Round(gGrafikSkala * 120 * fScale)  //00570DE3-FE
    + gIntWert1312;
  if gSuchZaehler = 1 then                         //00570E03-0A
    Inc(gIntWert1311, 10);                         //00570E0C
  gIntWert1316 := 0;                               //00570E13-1A
  gIntWert1322 := 0;                               //00570E1A-21
  gIntWert135 := 0;                               //00570E21-27
  gIntWert1319 := scrVertikal.Position;             //00570E28-37
  gIntWert1320 := scrHorizontal.Position;             //00570E3C-4B
  if pntGrafik.Canvas <> gObjTextWert13 then         //00570E50-65
  begin
    gIntWert1319 := 0;                             //00570E67-6E
    gIntWert1320 := 0;                             //00570E6E-75
  end;                                              //00570E75
  gObjTextWert13.Font.Name := 'Arial';               //00570E75-B2
  gObjTextWert13.Font.Size :=                     //00570E87-A6
    Round(gGrafikSkala * 9 * fScale);
  gIntWert135 := 2 - gObjTextWert13.Font.Height;   //00570EAB-ED
  if Printer.Canvas = gObjTextWert13 then            //00570EC2-D2
  begin
    fScale := 7.0;                                  //00570ED4-DF (mant. C0, exp 4001)
    gObjTextWert13.Font.Name := 'Arial';             //00570EE5-F2
    gObjTextWert13.Font.Size :=                  //00570EF7-25
      Round(gGrafikSkala * 9);
    textY := pntGrafik.Canvas.Pen.Width;             //00570F26-31 [ebp-0C]
    gObjTextWert13.Pen.Width := Round(textY * 7.0);   //00570F31-47
  end;
  if pntGrafik.Canvas <> gObjTextWert13 then         //00570F4C-61
    fScale := 1.13;                                 //00570F63-70
  gNumWert132 := fScale;
  row := 1;                                         //00570F76 [ebp-8]
  while gChartRasterA[row][2] > 0 do                //00571052-5E
  begin
    for i := 0 to 19 do                             //00570F82-B1
    begin
      ChartSlotAnsi(i)^ := '';                      //00570F91-93
      // target [ebx(11AE35C+4i) + eax*8 - $150] = row string slot
      ChartAAnsi(102 * row + 18 + i)^ := '';        //00570F98-F8
    end;
    textX := gChartRasterA[row][3];                 //00570FB1-F5 [ebp-14]
    DataModule2.tblPersonen7.FindKey([textX]);           //00570FC3-D5
    memein(gChartRasterA[row - 1][3]);              //00570FDA-E4
    zerleg(gIntWert1311, gIntWert135,            //00570FE9-FFE
      gObjTextWert13);
    ChartAAnsi(102 * row + 18)^ :=                  //00571003-10
      ChartSlotAnsi(0)^;
    for i := 0 to 18 do                             //00571015-4D edi=13
    begin
      tmp := Trim(ChartSlotAnsi(i + 1)^);           //00571024-29 [ebp-18]
      if Length(tmp) > 0 then                       //0057102E-32 (jbe)
        ChartAAnsi(102 * row + 19 + i)^ := tmp;     //00571034-41
    end;
    Inc(row);                                       //0057104F
  end;
  if gSuchZaehler = 1 then                         //00571064-6B
    gIntWert1316 := Round(                         //0057106D-C2
      (gIntWert1322 * gIntWert135 +
       gIntWert135) * 4 / 5);
  for row := 1 to 10000 do                          //00571097-C7
  begin
    zwischenWert := gObjWert133[102 * (row - 1) + 2];      //005710A8-AA
    SetChartAFlat(102 * row + 2, zwischenWert);             //005710AA-edx? [ebx]
    zwischenWert := gObjWert133[102 * (row - 1)];         //005710AC-AF [esi-8]
    SetChartAFlat(102 * row, zwischenWert);                 //005710AF-B5
    zwischenWert := gObjWert133[102 * (row - 1) + 1];     //005710B2-B5 [esi-4]
    SetChartAFlat(102 * row + 1, zwischenWert);             //005710B5-9C
  end;
  OrdneHorizontaleVorfahren;
  row := 1;                                         //005710CE [ebp-8]
  gIntWert137 := 0;                               //005710D5-D7
  while gChartRasterA[row][2] > 0 do                //005710DC-40C
  begin
    zwischenWert := gChartRasterA[row][1];                  //005710DE
    if zwischenWert > gIntWert137 then                    //005710E5-EB jle
      gIntWert137 := zwischenWert;                        //005710ED-28
    Inc(row);                                       //005710FD
  end;
  Dec(gIntWert137);                               //0057110E
  scrVertikal.LargeChange := pntGrafik.Width - 5;    //00571114-2E
  scrHorizontal.LargeChange := pntGrafik.Height - 5;   //00571135-4F
  scrVertikal.SmallChange := 20;                     //00571156-5F
  scrHorizontal.SmallChange := 20;                     //00571162-7A
  Screen.Cursor := crDefault;                       //0057117A-83
end;

procedure TForm13.sbtZoomMehrClick(Sender: TObject);
begin
  { 00572478: Druckdialog anzeigen. }
  dlgDruckerEinstellung.Execute;
end;

procedure TForm13.vz1(AValue: TCanvas); //005711D4
{ The listing keeps grid B in edi = gIntReserve134 (= gChartRasterB + 408,
  i.e. the frame pointer used by vz2) with esi = 51*row as the stride:
  [edi + esi*8 + X] = gChartRasterB[row][offset div 4], identical to the
  vz2 offset map (-190â†’d2, -198â†’d0, -194â†’d1, -18Câ†’d3, -184â†’d5,
  -17C/-178â†’d7/d8, -170/-16Câ†’d10/d11, -160/-15Câ†’d14/d15, -158â†’word16,
  -0D7â†’ShortString@193, -100â†’@152, -56â†’@322, -150â†’ptrs@72).
  Differences vs vz2: scroll offsets are zeroed first and only loaded
  when the canvases match; no 'W' drop line and no above-box connector;
  ancestor lines are orthogonal 3-segment connectors from the box's right
  edge to the left edge of each parent; the extrema are swapped:
  gIntWert138 = max (B1-33C+368) div (37C*318+114+318+348) and
  gIntWert136 = plain max of B5. EBP aliases: [ebp-8] = AValue. }
var
  row, i, child, textWeite, textX, rechteX, zaehler2: Integer;
  slotZeile, slotIndex, q1, q2: Integer;     // [ebp-10] / [ebp-0C]
  eingabeText, namenText, nameText, vornameText: AnsiString;
  sTitle: AnsiString;                  // [ebp-54]
  wasSchon: AnsiString;                // [ebp-20]
  tmpStr: AnsiString;                  // [ebp-0CC]/[ebp-0DC]
  ssID: ShortString;                   // [ebp-0A4]
  img: TImage;                         // [ebp-24]
  aRect: TRect;                        // [ebp-35]
  ratio: Extended;                     // [ebp-0B8]
  extOver: packed record Lo, Hi: Cardinal; W: Word; end; // FloatToStr build-up
  extVal: Extended absolute extOver;   // [esp push block]
begin
  { 005711D4: draws the ancestor chart columns ("Vorfahren", variant 1)
    into AValue using the grid-B copy of grid A. }
  Screen.Cursor := crHourGlass;                                     //0057120E-19
  pntGrafik.Canvas.Brush.Color := $FFFFFF;                          //0057121E-35
  if AValue = pntGrafik.Canvas then
    AValue.FillRect(Rect(0, 0, pntGrafik.Width, pntGrafik.Height)); //0057123A-60
  gIntWert1319 := 0;                                               //00571265-67
  gIntWert1320 := 0;                                               //0057126C-6E
  if pntGrafik.Canvas = AValue then begin                           //00571273-85
    gIntWert1319 := scrVertikal.Position;                           //00571287-96
    gIntWert1320 := scrHorizontal.Position;                           //0057129B-AA
  end;
  { Copy grid A -> grid B (identical to vz2's build loop). }
  row := 1;                                                         //005712AF
  if AValue <> pntGrafik.Canvas then
  begin
    gIntWert1319 := 0;
    gIntWert1320 := 0;
  end;
  while gChartRasterA[row][2] > 0 do begin                          //005712B4-:418 (jmp 005712B4 -> 0057140C)
    gChartRasterB[row][2] := gChartRasterA[row][2];                 //005712B9-C3
    gChartRasterB[row][3] := gChartRasterA[row][3];                 //005712C3-CA
    gChartRasterB[row][5] := gChartRasterA[row][5];                 //005712D1-D8
    ChartBShort(row, 193)^ := ChartAShort(row, 193)^;               //005712DF-EF (@PStrNCpy cl=$28)
    gChartRasterB[row][14] := gChartRasterA[row][14];               //005712F4-FB
    gChartRasterB[row][15] := gChartRasterA[row][15];               //00571302-:09
    gChartRasterB[row][16] := (gChartRasterB[row][16] and Longint($FFFF0000)) or (gChartRasterA[row][16] and $0000FFFF); //00571310-18 (word copy)
    ChartBShort(row, 152)^ := ChartAShort(row, 152)^;               //00571320-:30 (@PStrNCpy cl=$28)
    gChartRasterB[row][10] := gChartRasterA[row][10];               //00571335-3C
    gChartRasterB[row][11] := gChartRasterA[row][11];               //00571343-4A
    for i := 0 to 19 do                                             //00571351-6B (@CopyArray, 20 dwords, String)
      ChartBAnsi(102 * row + 18 + i)^ := ChartAAnsi(102 * row + 18 + i)^;
    gChartRasterB[row][7] := gChartRasterA[row][7];                 //00571370-77
    gChartRasterB[row][8] := gChartRasterA[row][8];                 //0057137E-85
    ChartBShort(row, 322)^ := ChartAShort(row, 322)^;               //0057138C-99 (@PStrNCpy cl=$32=50)
    gChartRasterB[row][0] := (gChartRasterA[row][0] - 3) * (gIntWert1311 + gChartXAbstand) + gIntWert1314 - gIntWert1319;
    gChartRasterB[row][1] := (gChartRasterA[row][1] - 1) * (gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316 + gChartYAbstand) + gIntWert1313 - gIntWert1320; //005713CB-:04
    Inc(row);                                                       //0057140B
  end;
  AValue.Pen.Color := 0;                                            //0057141E-26
  DataModule2.tblPersonen7.FindKey([gIntReserve133]);                     //0057142B-47
  eingabeText := DataModule2.tblPersonen7Name.AsString;                        //0057144C-66
  sub_00563868(eingabeText, nameText);                                       //00571466-:6C
  vornameText := DataModule2.tblPersonen7Vornamen.AsString;                     //00571474-8E
  sTitle := 'Vorfahren von ' + nameText + ' ' + vornameText;                  //0057144C-99 (@LStrCatN)
  AValue.TextOut(Round(gNumWert132 * 30) - gIntWert1319 - 8,     //0057149E-E1
    Round(gNumWert132 * 5) - gIntWert1320, sTitle);
  gIntWert138 := 0;                                               //005714E6-8E
  gIntWert136 := 0;                                               //005714ED-EF
  { Connect each person to known parents in the following column. }
  row := 1;                                                         //00571570
  while gChartRasterB[row][2] > 0 do begin                          //00571575-96 (jmp 00571575 -> 0057198B)
    child := gChartRasterB[row][7];                                 //005716B4-B4 (imul eax,[edi+esi*8-17C],33)
    if (gChartRasterB[row][5] < gIntWert139) and (child > 0) then begin //0057157A-95
      rechteX := gChartRasterB[row][0] + gIntWert1311;
      zaehler2 := gIntWert1322 * gIntWert135 + gIntWert135;        //005715A9-BA
      AValue.MoveTo(Round((rechteX) * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[row][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //0057159B-:05
      AValue.LineTo(Round((rechteX + gChartXAbstand / 2) * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[row][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //0057160A-82
      AValue.LineTo(Round((rechteX + gChartXAbstand / 2) * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[child][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //00571687-:07 (child = B[row][7])
      AValue.LineTo(Round(gChartRasterB[child][0] * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[child][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //0057170C-7D
    end;
    child := gChartRasterB[row][8];                                 //005718BC (imul eax,[edi+esi*8-178],33)
    if (gChartRasterB[row][5] < gIntWert139) and (child > 0) then begin //00571782-9D
      rechteX := gChartRasterB[row][0] + gIntWert1311;
      zaehler2 := gIntWert1322 * gIntWert135 + gIntWert135;        //005717B1-C2
      AValue.MoveTo(Round(rechteX * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[row][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //005717A3-0D
      AValue.LineTo(Round((rechteX + gChartXAbstand / 2) * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[row][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //00571812-8A
      AValue.LineTo(Round((rechteX + gChartXAbstand / 2) * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[child][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //0057188F-0F
      AValue.LineTo(Round(gChartRasterB[child][0] * gNumWert132),
        Round(gNumWert132 * (gChartRasterB[child][1] + (gIntWert1316 * gNumWert132 + zaehler2) / 2))); //00571914-85
    end;
    Inc(row);                                                       //0057198A
  end;
  { Extrema, person text, photo, 20 names, M/W boxes (like vz2 loop 3). }
  row := 1;                                                         //0057199C
  while gChartRasterB[row][2] > 0 do begin                          //005719A1-74 (jmp 005719A1 -> 00572274)
    if (gChartRasterB[row][1] - gIntWert1313 + gIntWert1320) div (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) > gIntWert138 then //005719A6-DD (idiv)
      gIntWert138 := (gChartRasterB[row][1] - gIntWert1313 + gIntWert1320) div (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316); //005719E5-1D (identical recompute)
    if gChartRasterB[row][5] > gIntWert136 then                   //00571A24-31
      gIntWert136 := gChartRasterB[row][5];                       //00571A33-3D
    DataModule2.tblPersonen7.FindKey([gChartRasterB[row][3]]);           //00571A42-62
    if gChartRasterB[row][3] > 0 then begin                         //00571A67-6F
      wasSchon := '';                                               //00571A75-78 (@LStrClr)
      if gIntWert12 = 1 then begin                               //00571A7D-84
        extOver.Lo := gChartRasterB[row][14];                       //00571A96
        extOver.Hi := gChartRasterB[row][15];                       //00571A8F
        extOver.W := Word(gChartRasterB[row][16] and $FFFF);        //00571A86-: (10-byte push)
        wasSchon := 'K: ' + FloatToStr(extVal);                     //00571A9D-B0
      end;
      if gIntWert122 = 1 then begin                               //00571AB5-BC
        if wasSchon = '' then
          wasSchon := 'DS: ' + IntToStr(gChartRasterB[row][3])      //00571AC4-E3
        else
          wasSchon := wasSchon + ' DS: ' + IntToStr(gChartRasterB[row][3]); //00571AE5-:07
      end;
      if gIntWert123 = 1 then                                     //00571B0C-13
        if ChartBShort(row, 152)^ > ' ' then begin                  //00571B19-2A (@PStrCmp vs ' ', jbe skip)
          if wasSchon = '' then begin                               //00571B2C-30
            ssID := 'ID: ';                                         //00571B32-3D (@PStrCpy)
            ssID := Copy(ssID + ChartBShort(row, 152)^, 1, $2C);    //00571B42-54 (@PStrNCat cl=$2C=44)
            wasSchon := ssID;                                       //00571B59-67 (@LStrFromString)
          end
          else begin                                                //00571B69-94
            tmpStr := ChartBShort(row, 152)^;                       //00571B71-81 (@LStrFromString)
            wasSchon := wasSchon + ' ID: ' + tmpStr;                //00571B69-94 (@LStrCatN)
          end;
        end;
      AValue.Font.Size := Round(gGrafikSkala * 9) - 1;             //00571B99-3
      AValue.TextOut(Round(gChartRasterB[row][0] * gNumWert132) + 2,
        Round(gChartRasterB[row][1] * gNumWert132) + AValue.Font.Height - 2,
        wasSchon);                                                  //00571BB8-:00
      AValue.Font.Size := Round(gGrafikSkala * 9);                 //00571C05-:1E
      if (gSuchZaehler = 1) and (ChartBShort(row, 322)^ > ' ') then begin //00571C23-3E (@PStrCmp ' ', jbe skip)
        img := TImage.Create(Self);                                 //00571C44-4E (AOwner in ECX)
        tmpStr := ChartBShort(row, 322)^;                           //00571C56-60 (@LStrFromString)
        img.Picture.LoadFromFile(tmpStr);                           //00571C65-74
        if img.Picture.Graphic is TJPEGImage then begin             //00571C79-93
          q1 := img.Picture.Graphic.Height;                         //00571C99-CAA ([ebp-64])
          ratio := img.Height / q1;                                 //00571CB3-B8 (fdivrp) -> [ebp-0B8]
          q2 := Round(img.Picture.Graphic.Width * ratio);           //00571CCD-D6
          img.Width := q2;                                          //00571CE3-:E8 (TControl.SetWidth)
        end;
        q1 := Round((gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5); //00571CED-:0D (shl 2, fdiv 5, 64-bit)
        q2 := Round(img.Width / img.Height
          * (gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5); //00571D44-77
        aRect := Rect(Round((gChartRasterB[row][0] + 4) * gNumWert132),   //ALeft  00571DD7-FA
          Round((gChartRasterB[row][1] + 2) * gNumWert132),               //ATop   00571DB3-D6
          Round((gChartRasterB[row][0] + q2) * gNumWert132),              //ARight 00571D7C-B2
          Round((gChartRasterB[row][1] + q1) * gNumWert132));             //ABottom 00571D2F-:3A
        img.Proportional := True;                                   //00571E01-06 (TImage.SetProportional)
        AValue.StretchDraw(aRect, img.Picture.Graphic);             //00571E0B-1D
        img.Free;                                                   //00571E22-25
      end;
      slotZeile := 0;                                                 //00571E2A-2C
      slotIndex := 0;                                                   //00571E2F-31
      repeat                                                        //00571E34-... (esi := edi here)
        AValue.Font.Style := [];                                    //00571E36-42 (byte 005723EC = 0)
        if slotIndex = 0 then                                           //00571E47-5E
          AValue.Font.Style := [fsBold];                            //00571E4D-59 (byte 005723C8 = 1)
        if slotIndex = 0 then                                           //00571E5E-62
          if RightStr(ChartBAnsi(102 * row + 18)^, 1) = '#' then begin //00571E64-8E
            ChartBAnsi(102 * row + 18)^ := Copy(ChartBAnsi(102 * row + 18)^, 1, Length(ChartBAnsi(102 * row + 18)^) - 1); //00571E90-BC (LStrCopy, len-1)
            AValue.Font.Style := [fsBold];                          //00571EC1-CD
          end;
        if slotIndex = 1 then                                           //00571ED2-D6
          if RightStr(ChartBAnsi(102 * row + 19)^, 1) = '#' then begin //00571ED8-FD
            ChartBAnsi(102 * row + 19)^ := Copy(ChartBAnsi(102 * row + 19)^, 1, Length(ChartBAnsi(102 * row + 19)^) - 1); //00571F04-30
            AValue.Font.Style := [fsBold];                          //00571F35-41
          end;
        if slotIndex = 2 then                                           //00571F46-4A
          if RightStr(ChartBAnsi(102 * row + 20)^, 1) = '#' then begin //00571F4C-71
            ChartBAnsi(102 * row + 20)^ := Copy(ChartBAnsi(102 * row + 20)^, 1, Length(ChartBAnsi(102 * row + 20)^) - 1); //00571F78-:04
            AValue.Font.Style := [fsBold];                          //00571FA9-B5
          end;
        if slotIndex = 3 then                                           //00571FBA-BE
          if RightStr(ChartBAnsi(102 * row + 21)^, 1) = '#' then begin //00571FC0-EA
            ChartBAnsi(102 * row + 21)^ := Copy(ChartBAnsi(102 * row + 21)^, 1, Length(ChartBAnsi(102 * row + 21)^) - 1); //00571FEC-18
            AValue.Font.Style := [fsBold];                          //0057201D-29
          end;
        tmpStr := TForm13ViewModel.SichtbarerNameText(ChartBAnsi(102 * row + 18 + slotIndex)^);
        textWeite := AValue.TextWidth(tmpStr); //0057202E-40
        textX := Round((gIntWert1311 * gNumWert132 - textWeite) / 2);    //00572043-61 (fsubrp) -> [ebp-14]
        if Pos(#1, ChartBAnsi(102 * row + 18 + slotIndex)^) > 0 then
          TextOutPersonenname(AValue,
            Round(gChartRasterB[row][0] * gNumWert132) + textX,
            Round((gChartRasterB[row][1] + 3 + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132),
            ChartBAnsi(102 * row + 18 + slotIndex)^, AValue.Font.Style)
        else
          AValue.TextOut(Round(gChartRasterB[row][0] * gNumWert132) + textX,
            Round((gChartRasterB[row][1] + 3 + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132),
            Trim(tmpStr));                                                //00572064-D3
        Inc(slotZeile);                                               //005720D8
        Inc(slotIndex);                                                 //005720DB
      until slotIndex = 20;                                             //005720E1-E5 (cmp $14)
      AValue.Pen.Color := 0;                                        //005720EB-F3
      AValue.Brush.Style := bsClear;                                //005720F8-:00 (SetStyle dl=1)
      if ChartBShort(row, 193)^ = 'M' then                          //00572105-1E (@AStrCmp 'M')
        AValue.Rectangle(Round(gChartRasterB[row][0] * gNumWert132),
          Round(gChartRasterB[row][1] * gNumWert132),
          Round((gChartRasterB[row][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[row][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132)); //00572124-B0
      if ChartBShort(row, 193)^ = 'W' then                          //005721B5-CB (@AStrCmp 'W')
        AValue.RoundRect(Round(gChartRasterB[row][0] * gNumWert132),
          Round(gChartRasterB[row][1] * gNumWert132),
          Round((gChartRasterB[row][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[row][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132), 15, 15); //005721D1-61
      AValue.Pen.Color := 0;                                        //00572266-6E
    end;
    Inc(row);                                                       //00572273
  end;
  scrVertikal.Max := gIntWert139 * (gIntWert1311 + gChartXAbstand) + gIntWert1314;
  scrHorizontal.Max := (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) * gIntWert138 + gIntWert1313; //005722AE-:E3
  Screen.Cursor := crDefault;                                       //005722E8-FE
end;

procedure TForm13.vz2(AValue: TCanvas); //00569504
{ Each grid-B row addressed in the listing as [esi + edi*8 - X] with
  edi = 51*row (esi = base + 408) maps to the row-local offsets:
      -190 -18C -184 -198 -194 -17C -178 -170 -16C -160 -15C -158
      -> dword  2   3   5   0   1   7   8  10  11  14  15  word16
      -0D7 -> ShortString @193, -100 -> ShortString @152,
      -56 -> ShortString @322, -150 -> AnsiString ptrs @72 (dwords 18..37).
  EBP alias: [ebp-8] = AValue (EDX), [ebp-4] = Self. }
var
  row, i, child, textWeite, textX: Integer;
  slotZeile, slotIndex, q1, q2: Integer;     // [ebp-10] / [ebp-0C]
  ratio: Extended;                     // [ebp-0B4]
  eingabeText, namenText, nameText, vornameText: AnsiString;
  sTitle: AnsiString;                  // [ebp-54]
  wasSchon: AnsiString;                // [ebp-20]
  tmpStr: AnsiString;                  // [ebp-0A4]/[ebp-0DC]
  ssID: ShortString;                   // [ebp-0A0]
  img: TImage;                         // [ebp-24]
  aRect: TRect;                        // [ebp-35]
  extOver: packed record Lo, Hi: Cardinal; W: Word; end; // FloatToStr build-up
  extVal: Extended absolute extOver;   // [esp push block]
begin
  { 00569504: draws the ancestor chart into AValue, working entirely on
    a copy of grid A in grid B (every B[row][k] below is gChartRasterB). }
  Screen.Cursor := crHourGlass;                                     //00569530-49
  gIntWert1319 := scrVertikal.Position;                             //0056954E-5D
  gIntWert1320 := scrHorizontal.Position;                             //00569562-71
  if pntGrafik.Canvas <> AValue then begin                          //00569576-88
    gIntWert1319 := 0;                                             //0056958A-91
    gIntWert1320 := 0;                                             //00569591-93
  end;
  pntGrafik.Canvas.Brush.Color := $FFFFFF;                          //00569598-AF
  pntGrafik.Canvas.FillRect(Rect(0, 0, pntGrafik.Width, pntGrafik.Height)); //005695B4-F1
  AValue.Pen.Color := 0;                                            //005695F1-F9
  DataModule2.tblPersonen7.FindKey([gIntReserve133]);                     //005695FE-621C
  eingabeText := DataModule2.tblPersonen7Name.AsString;                        //00569621-3B
  sub_00563868(eingabeText, nameText);                                       //0056963B-46
  vornameText := DataModule2.tblPersonen7Vornamen.AsString;                     //00569649-67
  sTitle := 'Vorfahren von ' + nameText + ' ' + vornameText;                  //00569621-71 (@LStrCatN)
  AValue.TextOut(Round(gNumWert132 * 30) - gIntWert1319 - 8,     //00569673-B6
    Round(gNumWert132 * 5) - gIntWert1320, sTitle);
  gIntWert138 := 0;                                               //005696BB-C4
  gIntWert136 := 0;                                               //005696C2-C4
  { Copy grid A -> grid B. }
  row := 1;                                                         //005696C9
  while gChartRasterA[row][2] > 0 do begin                          //005696CE-9832
    gChartRasterB[row][2] := gChartRasterA[row][2];                 //005696D3-D6
    gChartRasterB[row][3] := gChartRasterA[row][3];                 //005696DD-E4
    gChartRasterB[row][5] := gChartRasterA[row][5];                 //005696EB-F2
    ChartBShort(row, 193)^ := ChartAShort(row, 193)^;               //005696F9-709 (@PStrNCpy cl=$28)
    gChartRasterB[row][14] := gChartRasterA[row][14];               //0056970E-15
    gChartRasterB[row][15] := gChartRasterA[row][15];               //0056971C-23
    gChartRasterB[row][16] := (gChartRasterB[row][16] and Longint($FFFF0000)) or (gChartRasterA[row][16] and $0000FFFF); //0056972A-32 (word copy)
    ChartBShort(row, 152)^ := ChartAShort(row, 152)^;               //0056973A-74A (@PStrNCpy cl=$28)
    gChartRasterB[row][10] := gChartRasterA[row][10];               //0056974F-56
    gChartRasterB[row][11] := gChartRasterA[row][11];               //0056975D-64
    for i := 0 to 19 do                                             //0056976B-85 (@CopyArray, 20 dwords, String)
      ChartBAnsi(102 * row + 18 + i)^ := ChartAAnsi(102 * row + 18 + i)^;
    gChartRasterB[row][7] := gChartRasterA[row][7];                 //0056978A-91
    gChartRasterB[row][8] := gChartRasterA[row][8];                 //00569798-9F
    ChartBShort(row, 322)^ := ChartAShort(row, 322)^;               //005697A6-B3 (@PStrNCpy cl=$32=50)
    gChartRasterB[row][0] := (gChartRasterA[row][0] - 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314 - gIntWert1319; //005697B8-DEC
    gChartRasterB[row][1] := (gChartRasterA[row][1] - 1) * (gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316 + gChartYAbstand) + gIntWert1313 - gIntWert1320; //005697E5-981E
    Inc(row);                                                       //00569825
  end;
  { Minimum of B[row][0] over active rows. }
  textX := 100000; // $186A0                                        //00569838
  row := 1;                                                         //0056983D
  while gChartRasterB[row][2] > 0 do begin                          //00569842-6D jmp 00569862
    if (gChartRasterB[row][3] > 0) and (textX > gChartRasterB[row][0]) then //00569844-5A
      textX := gChartRasterB[row][0];                               //00569857-5A
    Inc(row);                                                       //00569861
  end;
  { Shift all x coordinates so the leftmost box sits at gIntWert1314. }
  row := 1;                                                         //0056986F
  if textX > gIntWert1314 then                                     //00569874-7A
    while gChartRasterB[row][2] > 0 do begin                        //0056987C-A7 jmp 005698A7
      if gChartRasterB[row][3] > 0 then                             //0056987E-86
        gChartRasterB[row][0] := gChartRasterB[row][0] - gIntWert1319 - textX + gIntWert1314; //00569888-9F
      Inc(row);                                                     //005698A6
    end;
  { Loop 1: connector line above every active box (center-top up), plus
    the 'W' female drop line below the box. }
  row := 1;                                                         //005698B4
  while gChartRasterB[row][2] > 0 do begin                          //005698B9-9AA1 (jmp 005698B9 -> 00569A96)
    if gChartRasterB[row][3] > 0 then begin                         //005698BE-C6
      if gChartRasterB[row][5] < gIntWert139 then                 //005698CC-D9 (jge 0056998C skips the pair)
        if (gChartRasterB[row][7] > 0) or (gChartRasterB[row][8] > 0) then begin //005698DF-F4
          AValue.MoveTo(Round((gChartRasterB[row][0] + gIntWert1311 / 2) * gNumWert132),
            Round(gChartRasterB[row][1] * gNumWert132));          //005698FA-:37
          AValue.LineTo(Round((gChartRasterB[row][0] + gIntWert1311 / 2) * gNumWert132),
            Round((gChartRasterB[row][1] - gChartYAbstand / 2) * gNumWert132)); //0056993C-87 (fsubp: B1 - half)
        end;
      if (row > 1) and (ChartBShort(row, 193)^ = 'W') then begin    //0056998C-AE (@AStrCmp 'W')
        AValue.MoveTo(Round((gChartRasterB[row][0] + gIntWert1311 / 2) * gNumWert132),
          Round((gChartRasterB[row][1] + gIntWert1322 * gIntWert135 + gIntWert135) * gNumWert132) + gIntWert1316 - 1); //005699B4-:19
        AValue.LineTo(Round((gChartRasterB[row][0] + gIntWert1311 / 2) * gNumWert132),
          Round((gChartRasterB[row][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gChartYAbstand / 2) * gNumWert132) + gIntWert1316); //00569A1E-:90
      end;
    end;
    Inc(row);                                                       //00569A95
  end;
  { Loop 2a: connector down to the B[row][7] child. }
  row := 1;                                                         //00569AA7
  while gChartRasterB[row][2] > 0 do begin                          //00569AAC-9F0E (jmp 00569AC -> 00569F03)
    child := gChartRasterB[row][7];                                 //00569B22-25
    if (gChartRasterB[row][5] < gIntWert139) and (child > 0) then begin //00569AB1-CC
      AValue.MoveTo(Round((gChartRasterB[row][0] + gIntWert1311 / 2) * gNumWert132),
        Round((gChartRasterB[row][1] - gChartYAbstand / 2) * gNumWert132)); //00569AD2-BD
      AValue.LineTo(Round((gChartRasterB[child][0] + gIntWert1311 / 2) * gNumWert132),
        Round((gChartRasterB[child][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gChartYAbstand / 2 + gIntWert1316) * gNumWert132)); //00569B22-BB
      if pntGrafik.Canvas = AValue then                             //00569BB0-C2
        AValue.LineTo(Round((gChartRasterB[child][0] + gIntWert1311 / 2) * gNumWert132),
          Round((gChartRasterB[child][1] + gIntWert1322 * gIntWert135 + gIntWert135) * gNumWert132 - 1
          + gIntWert1316 * gNumWert132))                         //00569BC8-C49
      else
        AValue.LineTo(Round((gChartRasterB[child][0] + gIntWert1311 / 2) * gNumWert132),
          Round((gChartRasterB[child][1] + gIntWert1322 * gIntWert135 + gIntWert135) * gNumWert132 - 1
          + gIntWert1316 * gNumWert132));                        //00569C53-C70 (identical, no inc)
    end;
    child := gChartRasterB[row][8];                                 //00569D4A-4D
    if (gChartRasterB[row][5] < gIntWert139) and (child > 0) then begin //00569CD9-CF4
      AValue.MoveTo(Round((gChartRasterB[row][0] + gIntWert1311 / 2) * gNumWert132),
        Round((gChartRasterB[row][1] - gChartYAbstand / 2) * gNumWert132)); //00569CFA-D45
      AValue.LineTo(Round((gChartRasterB[child][0] + gIntWert1311 / 2) * gNumWert132),
        Round((gChartRasterB[child][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gChartYAbstand / 2 + gIntWert1316) * gNumWert132)); //00569D4A-DD3
      if pntGrafik.Canvas = AValue then                             //00569DD8-EA
        AValue.LineTo(Round((gChartRasterB[child][0] + gIntWert1311 / 2) * gNumWert132),
          Round((gChartRasterB[child][1] + gIntWert1322 * gIntWert135 + gIntWert135) * gNumWert132 - 1
          + gIntWert1316 * gNumWert132))                         //00569DF0-E71 (no inc)
      else
        AValue.LineTo(Round((gChartRasterB[child][0] + gIntWert1311 / 2) * gNumWert132),
          Round((gChartRasterB[child][1] + gIntWert1322 * gIntWert135 + gIntWert135) * gNumWert132 - 1
          + gIntWert1316 * gNumWert132) + 1);                    //00569E7B-EFD (inc eax => y+1)
    end;
    Inc(row);                                                       //00569F02
  end;
  { Loop 3: tracked extrema, TextOut of the person text, photo, names,
    M/W boxes. }
  row := 1;                                                         //00569F14
  while gChartRasterB[row][2] > 0 do begin                          //00569F19-7DE (jmp 00569F19 -> 0056A7DE)
    if (gChartRasterB[row][0] - gIntWert1314 + gIntWert1319) div (gIntWert1311 + gChartYAbstand) > gIntWert136 then //00569F1E-48 (idiv)
      gIntWert136 := (gChartRasterB[row][0] - gIntWert1314 + gIntWert1319) div (gChartYAbstand + gIntWert1311); //00569F4A-71 (identical recompute)
    if gChartRasterB[row][5] > gIntWert138 then                   //00569F76-83
      gIntWert138 := gChartRasterB[row][5];                       //00569F85-8F
    DataModule2.tblPersonen7.FindKey([gChartRasterB[row][3]]);           //00569F94-B4
    if gChartRasterB[row][3] > 0 then begin                         //00569FB9-C1
      wasSchon := '';                                               //00569FC7-CA (@LStrClr)
      if gIntWert12 = 1 then begin                               //00569FCF-D6
        extOver.Lo := gChartRasterB[row][14];                       //00569FE8
        extOver.Hi := gChartRasterB[row][15];                       //00569FE1
        extOver.W := Word(gChartRasterB[row][16] and $FFFF);        //00569FD8-: (10-byte push)
        wasSchon := 'K: ' + FloatToStr(extVal);                     //00569FEF-A007
      end;
      if gIntWert122 = 1 then begin                               //0056A007-0E
        if wasSchon = '' then
          wasSchon := 'DS: ' + IntToStr(gChartRasterB[row][3])      //0056A016-35
        else
          wasSchon := wasSchon + ' DS: ' + IntToStr(gChartRasterB[row][3]); //0056A037-59
      end;
      if gIntWert123 = 1 then                                     //0056A05E-65
        if ChartBShort(row, 152)^ > ' ' then begin                  //0056A06B-7C (@PStrCmp vs ' ', jbe skip)
          if wasSchon = '' then begin                               //0056A07E-82
            ssID := 'ID: ';                                         //0056A084-8F (@PStrCpy)
            ssID := Copy(ssID + ChartBShort(row, 152)^, 1, $2C);    //0056A094-A6 (@PStrNCat cl=$2C=44)
            wasSchon := ssID;                                       //0056A0AB-B9 (@LStrFromString)
          end
          else begin                                                //0056A0BB-E6
            tmpStr := ChartBShort(row, 152)^;                       //0056A0C3-D8 (@LStrFromString)
            wasSchon := wasSchon + ' ID: ' + tmpStr;                //0056A0BB-E6 (@LStrCatN)
          end;
        end;
      AValue.Font.Size := Round(gGrafikSkala * 9) - 1;             //0056A0EB-:09
      AValue.TextOut(Round(gChartRasterB[row][0] * gNumWert132) + 2,
        Round(gChartRasterB[row][1] * gNumWert132) + AValue.Font.Height - 2,
        wasSchon);                                                  //0056A10A-52
      AValue.Font.Size := Round(gGrafikSkala * 9);                 //0056A157-70
      if (gSuchZaehler = 1) and (ChartBShort(row, 322)^ > ' ') then begin //0056A175-:90 (@PStrCmp ' ', jbe skip)
        img := TImage.Create(Self);                                 //0056A196-:A0 (AOwner in ECX)
        tmpStr := ChartBShort(row, 322)^;                           //0056A1A8-B7 (@LStrFromString)
        img.Picture.LoadFromFile(tmpStr);                           //0056A1BD-C6
        if img.Picture.Graphic is TJPEGImage then begin             //0056A1CB-:E9
          q1 := img.Picture.Graphic.Height;                         //0056A1EB-1FC ([ebp-64])
          ratio := img.Height / q1;                                 //0056A208-:0A (fdivrp) -> [ebp-0B4]
          q2 := Round(img.Picture.Graphic.Width * ratio);           //0056A21D-236
          img.Width := q2;                                          //0056A23B-:40 (TControl.SetWidth)
        end;
        q1 := Round((gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5); //0056A245-:6A (shl 2, fdiv 5, 64-bit)
        q2 := Round(img.Width / img.Height
          * (gIntWert1322 * gIntWert135 + gIntWert135) * 4 / 5); //0056A29C-A2D5
        aRect := Rect(Round((gChartRasterB[row][0] + 4) * gNumWert132),   //ALeft  0056A335-59
          Round((gChartRasterB[row][1] + 2) * gNumWert132),               //ATop   0056A311-34
          Round((gChartRasterB[row][0] + q2) * gNumWert132),              //ARight 0056A2DC-:10
          Round((gChartRasterB[row][1] + q1) * gNumWert132));             //ABottom 0056A297-:A0
        img.Proportional := True;                                   //0056A35F-64 (TImage.SetProportional)
        AValue.StretchDraw(aRect, img.Picture.Graphic);             //0056A366-7B
        img.Free;                                                   //0056A380-83
      end;
      slotZeile := 0;                                                 //0056A388-8F
      slotIndex := 0;                                                   //0056A38D-8F
      repeat                                                        //0056A392-63F
        AValue.Font.Style := [];                                    //0056A394-:A0 (byte 0056A95C = 0)
        if slotIndex = 0 then                                           //0056A3A5-BC
          AValue.Font.Style := [fsBold];                            //0056A3AB-B7 (byte 0056A904 = 1)
        if slotIndex = 0 then                                           //0056A3BC-C0
          if RightStr(ChartBAnsi(102 * row + 18)^, 1) = '#' then begin //0056A3C2-EC
            ChartBAnsi(102 * row + 18)^ := Copy(ChartBAnsi(102 * row + 18)^, 1, Length(ChartBAnsi(102 * row + 18)^) - 1); //0056A3EE-1A (LStrCopy, len-1)
            AValue.Font.Style := [fsBold];                          //0056A41F-2B
          end;
        if slotIndex = 1 then                                           //0056A430-34
          if RightStr(ChartBAnsi(102 * row + 19)^, 1) = '#' then begin //0056A436-60
            ChartBAnsi(102 * row + 19)^ := Copy(ChartBAnsi(102 * row + 19)^, 1, Length(ChartBAnsi(102 * row + 19)^) - 1); //0056A462-8E
            AValue.Font.Style := [fsBold];                          //0056A493-9F
          end;
        if slotIndex = 2 then                                           //0056A4A4-A8
          if RightStr(ChartBAnsi(102 * row + 20)^, 1) = '#' then begin //0056A4AA-D4
            ChartBAnsi(102 * row + 20)^ := Copy(ChartBAnsi(102 * row + 20)^, 1, Length(ChartBAnsi(102 * row + 20)^) - 1); //0056A4D6-:02
            AValue.Font.Style := [fsBold];                          //0056A507-13
          end;
        if slotIndex = 3 then                                           //0056A518-1C
          if RightStr(ChartBAnsi(102 * row + 21)^, 1) = '#' then begin //0056A51E-48
            ChartBAnsi(102 * row + 21)^ := Copy(ChartBAnsi(102 * row + 21)^, 1, Length(ChartBAnsi(102 * row + 21)^) - 1); //0056A54A-76
            AValue.Font.Style := [fsBold];                          //0056A57B-87
          end;
        tmpStr := TForm13ViewModel.SichtbarerNameText(ChartBAnsi(102 * row + 18 + slotIndex)^);
        textWeite := AValue.TextWidth(tmpStr); //0056A58C-A1
        textX := Round((gIntWert1311 * gNumWert132 - textWeite) / 2);    //0056A5A1-BF (fsubrp) -> [ebp-14]
        if Pos(#1, ChartBAnsi(102 * row + 18 + slotIndex)^) > 0 then
          TextOutPersonenname(AValue,
            Round(gChartRasterB[row][0] * gNumWert132) + textX,
            Round((gChartRasterB[row][1] + 3 + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132),
            ChartBAnsi(102 * row + 18 + slotIndex)^, AValue.Font.Style)
        else
          AValue.TextOut(Round(gChartRasterB[row][0] * gNumWert132) + textX,
            Round((gChartRasterB[row][1] + 3 + slotZeile * gIntWert135 + gIntWert1316) * gNumWert132),
            Trim(tmpStr));                                                //0056A5C2-31
        Inc(slotZeile);                                               //0056A636
        Inc(slotIndex);                                                 //0056A639
      until slotIndex = 20;                                             //0056A63F-43 (cmp $14)
      AValue.Pen.Color := 0;                                        //0056A649-51
      AValue.Brush.Style := bsClear;                                //0056A656-5E (SetStyle dl=1)
      if ChartBShort(row, 193)^ = 'M' then                          //0056A663-7C (@AStrCmp 'M')
        AValue.Rectangle(Round(gChartRasterB[row][0] * gNumWert132),
          Round(gChartRasterB[row][1] * gNumWert132),
          Round((gChartRasterB[row][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[row][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132)); //0056A682-:14
      if ChartBShort(row, 193)^ = 'W' then                          //0056A719-2F (@AStrCmp 'W')
        AValue.RoundRect(Round(gChartRasterB[row][0] * gNumWert132),
          Round(gChartRasterB[row][1] * gNumWert132),
          Round((gChartRasterB[row][0] + gIntWert1311) * gNumWert132),
          Round((gChartRasterB[row][1] + gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316) * gNumWert132), 15, 15); //0056A735-CB
      AValue.Pen.Color := 0;                                        //0056A7D0-D8
    end;
    Inc(row);                                                       //0056A7DD
  end;
  scrVertikal.Max := (gIntWert136 + 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314; //0056A7EF-:13
  scrHorizontal.Max := (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) * gIntWert138 + gIntWert1313; //0056A818-44
  Screen.Cursor := crDefault;                                       //0056A852-68
end;

procedure TForm13.Vr2;
var
  i, row, zwischenWert, textX, textY: Integer;
  fScale: Extended;
  tmp: AnsiString;
begin
  { 0056904C: prepares the chart canvas/font metrics ("Verkleinerung"
    fScale = 0x3FFF/0x80000000... = 1.0, or 1.13 when the drawing
    canvas differs from pntGrafik.Canvas), then walks the active rows
    of grid A filling the row-local string slots via memein/zerleg,
    copies the first 3 dwords of each grid-C row over grid A's first
    3 dwords, calls sub_00569010, finds the maximum dword[0], and
    sets the scrollbars.
    Registers used: EDX/EAX/EBX/ESI/ECX/EDI as in the listing. }
  tmp := '';                                        //00569055-57 [ebp-18]:LStrClr?$0
  Screen.Cursor := crHourGlass;                     //00569070-7B
  fScale := 1.0;                                    //00569080-8B
  if pntGrafik.Canvas <> gObjTextWert13 then         //00569094-A6
    fScale := 1.13;                                 //005690A8-B5
  gIntWert1313 := Round(gGrafikSkala * 45 * fScale);  //005690BB-D0
  gIntWert1314 := 20;                              //005690D5
  gChartXAbstand := Round(gGrafikSkala * 20 * fScale);  //005690DF-F4
  gChartYAbstand := Round(gGrafikSkala * 30 * fScale);  //005690F9-10E
  gIntWert1311 := Round(gGrafikSkala * 120 * fScale)  //00569113-2E
    + gIntWert1312;
  if gSuchZaehler = 1 then                         //00569133-3A
    Inc(gIntWert1311, 10);                         //0056913C
  gIntWert1316 := 0;                               //00569143-45
  gIntWert1322 := 0;                               //0056914A-4C
  gIntWert135 := 0;                               //00569151-53
  gIntWert1319 := 0;                               //00569158-5A
  gIntWert1320 := 0;                               //0056915F-61
  if pntGrafik.Canvas = gObjTextWert13 then          //00569166-7B
  begin
    gIntWert1319 := scrVertikal.Position;           //0056917D-8C
    gIntWert1320 := scrHorizontal.Position;           //00569191-A0
  end;
  gObjTextWert13.Font.Name := 'Arial';                //005691A5-B2
  gObjTextWert13.Font.Size :=                     //005691B7-D6
    Round(gGrafikSkala * 9 * fScale);
  gIntWert135 := 2 - gObjTextWert13.Font.Height;   //005691DB-ED
  if Printer.Canvas = gObjTextWert13 then            //005691F2-700
  begin
    fScale := 6.0;                                  //00569215-0F
    gObjTextWert13.Font.Name := 'Arial';             //0056921D-22
    gObjTextWert13.Font.Size :=                  //00569227-42
      Round(gGrafikSkala * 9);
    textY := pntGrafik.Canvas.Pen.Width;             //00569247-5E
    gObjTextWert13.Pen.Width := Round(textY * 6.0);   //00569261-77
  end;
  if pntGrafik.Canvas <> gObjTextWert13 then         //0056927C-91
    fScale := 1.13;                                 //00569293-A0
  gNumWert132 := fScale;
  row := 1;                                         //005692A6-AD
  while gChartRasterA[row][2] > 0 do                //00569382-8E
  begin
    for i := 0 to 19 do                             //005692B2-DF
    begin
      ChartSlotAnsi(i)^ := '';                      //005692C1-C3
      // target [ebx(11AE35C+4i) + eax*8 - $150] = row string slot
      ChartAAnsi(102 * row + 18 + i)^ := '';        //005692C8-D3
    end;
    textX := gChartRasterA[row][3];                 //005692E1-EC
    DataModule2.tblPersonen7.FindKey([textX]);           //005692F3-305
    memein(gChartRasterA[row - 1][3]);              //0056930A-14
    zerleg(gIntWert1311, gIntWert135,            //00569319-2E
      gObjTextWert13);
    ChartAAnsi(102 * row + 18)^ :=                  //00569333-40
      ChartSlotAnsi(0)^;
    for i := 0 to 12 do                             //00569345-7D
    begin
      tmp := Trim(ChartSlotAnsi(i + 1)^);           //00569354-59
      if Length(tmp) > 0 then                       //0056935E-62
        ChartAAnsi(102 * row + 19 + i)^ := tmp;     //00569364-71
    end;
    Inc(row);                                       //0056937F
  end;
  if gSuchZaehler = 1 then                         //00569394-9B
    gIntWert1316 := Round(                         //0056939D-C2
      (gIntWert1322 * gIntWert135 +
       gIntWert135) * 4 / 5);
  for row := 1 to 10000 do                          //005693C7-F7
  begin
    zwischenWert := gObjWert133[102 * (row - 1) + 2];     //005693D8-DA
    SetChartAFlat(102 * row + 2, zwischenWert);             //005693DA-DC
    zwischenWert := gObjWert133[102 * (row - 1)];         //005693DC-DF
    SetChartAFlat(102 * row, zwischenWert);                 //005693DF-E2
    zwischenWert := gObjWert133[102 * (row - 1) + 1];     //005693E2-E5
    SetChartAFlat(102 * row + 1, zwischenWert);             //005693E5-E8
  end;
  sub_00569010;                                     //005693F9
  row := 1;                                         //005693FE
  gIntWert137 := 0;                               //00569405-07
  while gChartRasterA[row][2] > 0 do                //00569430-3C
  begin
    zwischenWert := gChartRasterA[row][0];                  //0056940E-15
    if zwischenWert > gIntWert137 then                    //00569415-1B jle
      gIntWert137 := zwischenWert;                        //0056941D-28
    Inc(row);                                       //0056942D
  end;
  Dec(gIntWert137);                               //0056943E
  scrVertikal.LargeChange := pntGrafik.Width - 5;    //00569444-65
  scrHorizontal.LargeChange := pntGrafik.Height - 5;   //00569465-86
  scrVertikal.SmallChange := 20;                     //00569486-98
  scrHorizontal.SmallChange := 20;                     //00569498-AA
  Screen.Cursor := crDefault;                       //005694AA-B3
end;

function NachfNode(I: Integer): PNachfNode;
begin
  { node I of the BFS grid, I = 1..10000 (IDR: imul eax,esi,25 = $25
    dwords stride $94, base 01044CE8). }
  Result := @gObjWert13[I];
end;

procedure TForm13.nachf_neu(AGen: Integer);
var
  NodeI, Row, Col, Buf, LastM: Integer;     // esi, ebp-10, ebp-14, ebp-38, ebp-40
  GenIdx, I, Count, NumCh, P1, P2: Integer; // edi, ebp-0C, ebp-50, chunk num, ebp-44, ebp-48
  StartNum, MaxRow, Pers: Integer;          // ebp-8, stat edx, ebp-4C
  s, s1, s2, s3: AnsiString;
  Node: PNachfNode;
begin
  { 00564668-8F prologue: edx (AGen) -> [ebp-4], ebx = DataModule2 hook. }
  StartNum := DataModule2.tblPersonenNummer.AsInteger;                    //00564692-9F (+534)
  for I := 1 to 10000 do                                             //005646A2-F2 (esi=$2710)
    FillChar(gObjWert13[I], $94, 0);                              //dwords 0..$28 + beide ShortString-Len-Bytes
  gIntWert132 := AGen;                                             //005646F3-F8
  gChartZeilenHoehe := 80;                                               //005646FB-02 ($50)
  DataModule2.tblPersonen.IndexName := '';                                //00564705-0C
  DataModule2.tblEhen2.IndexName := 'num';                            //00564711-1E
  DataModule2.tblPersonen.FindKey([StartNum]);                            //00564723-37
  for I := 1 to 50 do                                                //0056473C-51 (esi=$32)
    gStrTextWert13[I] := '';                                          //00564746-51
  NodeI := 1; Row := 1; Col := 1; GenIdx := 1; Buf := 1;             //00564753-6B
  Node := NachfNode(NodeI);                                          //00564772-78
  Node^.Nummer := StartNum;                                          //00564775-78
  Node^.Row := Row;                                                  //0056477F-85
  Node^.Col := Col;                                                  //0056478C-92
  Node^.Ref1 := DataModule2.tblPersonenVater.AsInteger;                   //00564799-A9 (+538)
  Node^.Ref2 := DataModule2.tblPersonenMutter.AsInteger;                  //005647B0-C0 (+53C)
  Node^.Flag1 := 0;                                                  //005647C7-CC
  Node^.Order := Buf;                                                //005647D3-D9
  Node^.Flag2 := 0;                                                  //005647E0-E5
  s := Copy(UpperCase(DataModule2.tblPersonenGeschlecht.AsString), 1, 50); //005647EC-838 (+548, cl=$32)
  PShortString(@Node^.Raw[0])^ := s;                                 //0056482C-38 (@PStrNCpy)
  P1 := Buf;                                                         //0056483D-40
  Inc(NodeI); Inc(Col); Inc(Buf);                                    //00564843-47
  sub_005637C4(StartNum, s1);                                        //0056484A-57
  sub_005637C4(0, s2);                                               //0056485E-6E
  sub_005637C4(0, s3);                                               //00564871-81
  gStrTextWert13[GenIdx] := s1 + s2 + s3;                             //0056487E-90 @LStrCatN 3
  DataModule2.tblPersonen.DisableControls;                                //00564895-9A
  { Ehepartner des Starters: Table10-Cursor, Nummer = StartNum. }
  P2 := 0; { Kein Partnerknoten, solange keine Ehe gefunden wurde. }
  if DataModule2.tblEhen2.FindKey([StartNum]) then                    //0056489F-B6
    while DataModule2.tblEhen2Nummer.AsInteger = StartNum do          //00564FBA-CA (+3B4)
    begin
      Node := NachfNode(NodeI);                                      //005648D5-D8
      Node^.Nummer := DataModule2.tblEhen2Epnum.AsInteger;            //005648C8-D8 (+3B8)
      Node^.Row := Row;                                              //005648DF-E5
      Node^.Col := Col;                                              //005648EC-F2
      Node^.Ref1 := 0;                                               //005648F9-FE
      Node^.Ref2 := 0;                                               //00564905-0A
      Node^.Flag1 := 0;                                              //00564911-16
      Node^.Order := Buf;                                            //0056491D-23
      Node^.Flag2 := 1;                                              //0056492A-2D
      P2 := Buf;                                                     //00564938-3B
      if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then      //0056493E-77
        PShortString(@Node^.Raw[0])^ := AnsiString('W')              //00564974-77 (word 5701)
      else
        if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then    //00564983-B2
          PShortString(@Node^.Raw[0])^ := AnsiString('M');           //005649B9-BC (word 4D01)
      { Partnerzeile des Spouse-Knotens. }
      if (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') or                //005649C6-1E (+3D8)
         (Trim(DataModule2.tblEhen2Saort.AsString) <> '') then              //00564A03-1E (+3DC)
      begin
        s1 := 'ooS ' + DataModule2.tblEhen2Satag.AsString + '.' +           //00564A24-7E (+3D0/3D4)
              DataModule2.tblEhen2Sajahr.AsString + ' ' +                   //00564A78-83 (+3D8)
              DataModule2.tblEhen2Saort.AsString;                           //00564A8B-9C (+3DC)
        PShortString(@Node^.Raw[51])^ := Copy(s1, 1, 50);                  //00564AAC-D4 (@PStrNCpy $32)
      end
      else
        if (Trim(DataModule2.tblEhen2Hjahr.AsString) <> '') or              //00564ADE-B3 (+3C4)
           (Trim(DataModule2.tblEhen2Hort.AsString) <> '') then             //00564B1B-36 (+3C8)
        begin
          if Pos('Ehesch', DataModule2.tblEhen2Verbind.AsString) > 0 then   //00564B3C-61 (+3E4)
          begin
            s1 := 'ooK ' + DataModule2.tblEhen2Htag.AsString + '.' +        //00564B67-C1 (+3BC/3C0)
                  DataModule2.tblEhen2Hjahr.AsString + ' ' +                //00564BC1-D9 (+3C4)
                  DataModule2.tblEhen2Hort.AsString;                        //00564BCE-D9 (+3C8)
            PShortString(@Node^.Raw[51])^ := Copy(s1, 1, 50);              //00564C05-D4
          end
          else
            if Pos('and', DataModule2.tblEhen2Verbind.AsString) > 0 then    //00564C21-46
            begin
              s1 := 'o-o ' + DataModule2.tblEhen2Hjahr.AsString;            //00564C4C-70 @LStrCat3
              PShortString(@Node^.Raw[51])^ := Copy(s1, 1, 50);            //00564C75-8D
            end;
        end
        else
          if Pos('Ehesch', DataModule2.tblEhen2Verbind.AsString) > 0 then   //00564CA4-C9
            PShortString(@Node^.Raw[51])^ := AnsiString('oo');             //00564CCB-E0 (3-byte movs)
      Inc(NodeI); Inc(Col); Inc(Buf);                                      //00564CE1-E5
      sub_005637C4(DataModule2.tblEhen2Epnum.AsInteger, s1);                //00564CF9-08 (+3B8)
      gStrTextWert13[GenIdx] := gStrTextWert13[GenIdx] + s1 + '            ';  //00564CE8-D1E @LStrCatN 3
      { Kinder des Paares (Person, Spouse) -> Slot GenIdx+1. }
      DataModule2.tblPersonen.IndexName := '';                                  //00564D23-2A
      DataModule2.tblPersonen.FindKey([StartNum]);                              //00564D2F-41
      if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then       //00564D48-77
      begin
        DataModule2.tblPersonen.IndexName := 'vat';                             //00564D82-8C
        DataModule2.tblPersonen.FindKey([StartNum]);                            //00564D91-A5
        while (not DataModule2.tblPersonen.Eof) and                             //00564E37-43
              (DataModule2.tblPersonenVater.AsInteger = StartNum) do            //00564E49-59
        begin
          if DataModule2.tblPersonenMutter.AsInteger = DataModule2.tblEhen2Epnum.AsInteger then  //00564DAF-CD
          begin
            sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);          //00564DC1-DE
            sub_005637C4(P1, s2);                                          //00564DEE-02
            sub_005637C4(P2, s3);                                          //00564E0E-11
            gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //00564DC0-E28
          end;
          DataModule2.tblPersonen.Next;                                         //00564E2D-32
        end;
      end
      else
        if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then     //00564E64-93
        begin
          DataModule2.tblPersonen.IndexName := 'mut';                           //00564E9E-A8
          DataModule2.tblPersonen.FindKey([StartNum]);                          //00564EAD-C1
          while (not DataModule2.tblPersonen.Eof) and                           //00564EF4-5F
                (DataModule2.tblPersonenMutter.AsInteger = StartNum) do         //00564F61-71
          begin
            if DataModule2.tblPersonenVater.AsInteger = DataModule2.tblEhen2Epnum.AsInteger then  //00564ECB-E7
            begin
              sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);        //00564EEB-05
              sub_005637C4(P2, s2);                                        //00564F10-1E
              sub_005637C4(P1, s3);                                        //00564F24-2D
              gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //00564EEB-F38
            end;
            DataModule2.tblPersonen.Next;                                       //00564F49-4E
          end;
        end;
      DataModule2.tblPersonen.IndexName := '';                                  //00564F77-7E
      DataModule2.tblPersonen.FindKey([StartNum]);                              //00564F83-95
      DataModule2.tblEhen2.Next;                                            //00564F9C-A4
    end;
  { Kinder des Starters ohne Partner. }
  DataModule2.tblPersonen.IndexName := '';                                      //00564FD0-EA
  DataModule2.tblPersonen.FindKey([StartNum]);                                  //00564FD9-FF0
  if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then           //00564FF5-24
  begin
    DataModule2.tblPersonen.IndexName := 'vat';                                 //0056502F-39
    DataModule2.tblPersonen.FindKey([StartNum]);                                //0056503E-52
    while (not DataModule2.tblPersonen.Eof) and                                 //005650DA-E1
          (DataModule2.tblPersonenVater.AsInteger = StartNum) do                //005650E7-F7
    begin
      if DataModule2.tblPersonenMutter.AsInteger = 0 then                       //0056505C-6B
      begin
        sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);              //0056506D-87
        sub_005637C4(P1, s2);                                              //00565098-9B
        sub_005637C4(P2, s3);                                              //005650A0-AC
        gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //0056506D-C6
      end;
      DataModule2.tblPersonen.Next;                                             //005650CB-D0
    end;
  end
  else
    if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then         //00565102-31
    begin
      DataModule2.tblPersonen.IndexName := 'mut';                               //0056513C-46
      DataModule2.tblPersonen.FindKey([StartNum]);                              //0056514B-5F
      while (not DataModule2.tblPersonen.Eof) and                               //005651E7-EE
            (DataModule2.tblPersonenMutter.AsInteger = StartNum) do             //005651F0-FA
      begin
        if DataModule2.tblPersonenVater.AsInteger = 0 then                      //00565169-78
        begin
          sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);            //0056517A-94
          sub_005637C4(P2, s2);                                            //005651A5-A8
          sub_005637C4(P1, s3);                                            //005651B3-BC
          gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //0056517A-C7
        end;
        DataModule2.tblPersonen.Next;                                           //005651D8-DD
      end;
    end;
  DataModule2.tblPersonen.IndexName := '';                                      //00565206-0D
  { Generationsloop: slot GenIdx haelt die 18-Zeichen-Chunks
    [Nummer][Vater-Idx][Mutter-Idx]; Ehepartner-Chunks mit 12 Leerzeichen
    Padding landen in der eigenen Liste, Kinder-Chunks in Slot GenIdx+1 }
  Inc(GenIdx);                                                             //00565212
  while GenIdx <= AGen do                                                  //00565213-16
  begin
    Inc(Row);                                                              //0056521C-1F
    Col := 1;                                                              //0056521F-26
    s := Trim(gStrTextWert13[GenIdx]);                                      //00565226-38
    if s = '' then                                                         //00565238-3F
      Break;                                                               //-> 00565FF4
    LastM := 0;                                                            //00565251-53
    Count := Round(Length(gStrTextWert13[GenIdx]) / 18);                    //00565256-7D
    I := 1;                                                                //00565284
    while Count > 0 do                                                     //0056527B-86
    begin
      Node := NachfNode(NodeI);                                            //00565288-8B
      NumCh := StrToInt(Copy(gStrTextWert13[GenIdx], (I - 1) * 18 + 1, 6));  //0056528B-AF
      DataModule2.tblPersonen.FindKey([NumCh]);                                 //005652BA-CB
      Node^.Nummer := DataModule2.tblPersonenNummer.AsInteger;                  //005652D0-E0
      Node^.Row := Row;                                                    //005652E7-ED
      Node^.Col := Col;                                                    //005652F4-FA
      Node^.Ref1 := StrToInt(Copy(gStrTextWert13[GenIdx], (I - 1) * 18 + 7, 6));    //00565301-27
      Node^.Ref2 := StrToInt(Copy(gStrTextWert13[GenIdx], (I - 1) * 18 + 13, 6));   //0056533C-62
      Node^.Flag1 := 1;                                                    //00565377-7A
      Node^.Order := Buf;                                                  //00565385-8B
      Node^.Flag2 := 0;                                                    //00565392-97
      s := Copy(UpperCase(DataModule2.tblPersonenGeschlecht.AsString), 1, 50);  //0056539E-EA
      PShortString(@Node^.Raw[0])^ := s;                                   //005653D8-EA
      P1 := Buf;                                                           //005653EF-F2
      if Node^.Ref2 <> LastM then                                          //005653F5-FA
      begin
        Node^.Flag3 := 1;                                                  //00565404-12
        LastM := Node^.Ref2;                                               //00565415-1D
      end;
      Inc(NodeI); Inc(Col); Inc(Buf);                                      //0056541F-23
      { Ehepartner des geparsten (IndexName '')-Personen. }
      P2 := 0;
      if DataModule2.tblEhen2.FindKey([NumCh]) then                         //00565426-69
        while DataModule2.tblEhen2Nummer.AsInteger = NumCh do               //00565C72-B2
        begin
          DataModule2.tblPersonen.FindKey([DataModule2.tblEhen2Epnum.AsInteger]);  //0056547B-99
          Node := NachfNode(NodeI);                                        //005654AB-AE
          Node^.Nummer := DataModule2.tblEhen2Epnum.AsInteger;              //0056549E-A8
          Node^.Row := Row;                                                //005654B5-BB
          Node^.Col := Col;                                                //005654C2-C8
          Node^.Ref1 := 0;                                                 //005654CF-D4
          Node^.Ref2 := 0;                                                 //005654DB-E0
          Node^.Flag1 := 0;                                                //005654E7-EC
          Node^.Order := Buf;                                              //005654F3-F9
          Node^.Flag2 := 1;                                                //00565500-03
          s := Copy(UpperCase(DataModule2.tblPersonenGeschlecht.AsString), 1, 50);  //0056550E-43
          PShortString(@Node^.Raw[0])^ := s;                               //00565548-5A
          P2 := Buf;                                                       //0056555F-62
          { Partnerzeile - Datenformatierung ueber sub_00563A0C. }
          if (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') or           //00565565-B0
             (Trim(DataModule2.tblEhen2Saort.AsString) <> '') then          //005655A5-BD
          begin
            s1 := 'ooS ' + DataModule2.tblEhen2Satag.AsString + '.' +       //005655C3-28
                  DataModule2.tblEhen2Samonat.AsString + '.' +              //005655E6-28 (+3D4)
                  DataModule2.tblEhen2Sajahr.AsString;                      //00565617 (+3D8)
            sub_00563A0C(s1, s3);                                          //0056562D-3E
            s1 := s3 + ' ' + DataModule2.tblEhen2Saort.AsString;            //0056563E-68 (@LStrCatN 4)
            PShortString(@Node^.Raw[51])^ := Copy(s1, 1, 50);              //00565672-98
          end
          else
            if (Trim(DataModule2.tblEhen2Hjahr.AsString) <> '') or          //005656A4-F1
               (Trim(DataModule2.tblEhen2Hort.AsString) <> '') then         //005656E4-F1
            begin
              if Pos('Ehesch', DataModule2.tblEhen2Verbind.AsString) > 0 then  //00565702-25
              begin
                s1 := 'ooK ' + DataModule2.tblEhen2Htag.AsString + '.' +    //0056572D-C7
                      DataModule2.tblEhen2Hmonat.AsString + '.' +           //00565763-D7 (+3C0)
                      DataModule2.tblEhen2Hjahr.AsString;                   //00565781 (+3C4)
                sub_00563A0C(s1, s3);                                      //00565797-A7
                s1 := s3 + ' ' + DataModule2.tblEhen2Hort.AsString;         //005657A8-C7
                PShortString(@Node^.Raw[51])^ := Copy(s1, 1, 50);          //005657DC-ED
              end
              else
                if Pos('and', DataModule2.tblEhen2Verbind.AsString) > 0 then  //0056580E-31
                begin
                  s1 := 'o-o ' + DataModule2.tblEhen2Hjahr.AsString;        //00565839-5D @LStrCat3
                  PShortString(@Node^.Raw[51])^ := Copy(s1, 1, 50);        //00565862-78
                end;
            end
            else
              if Pos('Ehesch', DataModule2.tblEhen2Verbind.AsString) > 0 then  //00565891-D9
                PShortString(@Node^.Raw[51])^ := AnsiString('oo');           //005658CC-D5 (3-byte movs)
          Inc(NodeI); Inc(Col); Inc(Buf);                                   //005658CE-D2
          sub_005637C4(DataModule2.tblEhen2Epnum.AsInteger, s1);             //005658D9-E6
          gStrTextWert13[GenIdx] := gStrTextWert13[GenIdx] + s1 + '            ';  //005658D5-56590B
          { Kinder des Paares (Person, Spouse) -> Slot GenIdx+1. }
          DataModule2.tblPersonen.IndexName := '';                               //00565895-565917
          NumCh := StrToInt(Copy(gStrTextWert13[GenIdx], (I - 1) * 18 + 1, 6));  //0056591D-46 (chunk field 1..6 again)
          DataModule2.tblPersonen.FindKey([NumCh]);                              //0056594B-5C
          if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then    //00565968-99
          begin
            DataModule2.tblPersonen.IndexName := 'vat';                          //0056599B-A5
            DataModule2.tblPersonen.FindKey([NumCh]);                            //005659AA-EA
            while (not DataModule2.tblPersonen.Eof) and                          //00565A7C-88
                  (DataModule2.tblPersonenVater.AsInteger = NumCh) do            //00565A8E-CE
            begin
              if DataModule2.tblPersonenMutter.AsInteger = DataModule2.tblEhen2Epnum.AsInteger then  //005659F4-0F
              begin
                sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);       //00565A14-2E
                sub_005637C4(P1, s2);                                       //00565A39-42
                sub_005637C4(P2, s3);                                       //00565A54-61
                gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //00565A61-69
              end;
              DataModule2.tblPersonen.Next;                                      //00565A72-81
            end;
          end
          else
            if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then  //00565AD9-08
            begin
              DataModule2.tblPersonen.IndexName := 'mut';                        //00565B13-1D
              DataModule2.tblPersonen.FindKey([NumCh]);                          //00565B22-62
              while (not DataModule2.tblPersonen.Eof) and                        //00565BF4-5FC
                    (DataModule2.tblPersonenMutter.AsInteger = NumCh) do         //00565C02-42
              begin
                if DataModule2.tblPersonenVater.AsInteger = DataModule2.tblEhen2Epnum.AsInteger then  //00565B6C-88
                begin
                  sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);     //00565B8C-A0
                  sub_005637C4(P2, s2);                                     //00565BB1-BBF
                  sub_005637C4(P1, s3);                                     //00565BCB-D3
                  gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //00565B8C-E5
                end;
                DataModule2.tblPersonen.Next;                                    //00565BEA-F4
              end;
            end;
          DataModule2.tblPersonen.IndexName := '';                               //00565C48-4F
          DataModule2.tblEhen2.Next;                                         //00565C54-60
        end;
      { Kinder der Person ohne Partner. }
      DataModule2.tblPersonen.IndexName := '';                                   //00565CB8-CBF
      NumCh := StrToInt(Copy(gStrTextWert13[GenIdx], (I - 1) * 18 + 1, 6));  //00565CCB-E7
      DataModule2.tblPersonen.FindKey([NumCh]);                                  //00565CFA-D04
      if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then        //00565D09-3D
      begin
        DataModule2.tblPersonen.IndexName := 'vat';                              //00565D43-4D
        DataModule2.tblPersonen.FindKey([NumCh]);                                //00565D52-D82
        while (not DataModule2.tblPersonen.Eof) and                              //00565E10-21
              (DataModule2.tblPersonenVater.AsInteger = NumCh) do                //00565E27-65
        begin
          if DataModule2.tblPersonenMutter.AsInteger = 0 then                    //00565D9C-A9
          begin
            sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);           //00565DAD-DCE
            sub_005637C4(P1, s2);                                           //00565DD8-DE1
            sub_005637C4(P2, s3);                                           //00565DE6-DEF
            gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //00565DAD-E06
          end;
          DataModule2.tblPersonen.Next;                                          //00565E0B-10
        end;
      end
      else
        if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then      //00565E72-96
        begin
          DataModule2.tblPersonen.IndexName := 'mut';                            //00565EAC-B6
          DataModule2.tblPersonen.FindKey([NumCh]);                              //00565EBB-0A
          while (not DataModule2.tblPersonen.Eof) and                            //00565F7E-87
                (DataModule2.tblPersonenMutter.AsInteger = NumCh) do             //00565F8C-CA
          begin
            if DataModule2.tblPersonenVater.AsInteger = 0 then                   //00565F05-14
            begin
              sub_005637C4(DataModule2.tblPersonenNummer.AsInteger, s1);         //00565F16-2A
              sub_005637C4(P2, s2);                                         //00565F35-49
              sub_005637C4(P1, s3);                                         //00565F4F-58
              gStrTextWert13[GenIdx + 1] := gStrTextWert13[GenIdx + 1] + s1 + s2 + s3;  //00565F16-6F
            end;
            DataModule2.tblPersonen.Next;                                        //00565F74-79
          end;
        end;
      DataModule2.tblPersonen.IndexName := '';                                   //00565FD2-D9
      Inc(I); Dec(Count);                                                   //00565FDE-E4
    end;
    Inc(GenIdx);                                                            //00565FEA
  end;
  { Statistik: solange Order (D04) > 0, Row/Nummer der Knoten 1..n. }
  MaxRow := 0;                                                              //00565FF4-FD
  I := 1;                                                                   //00565FF6-FB
  Pers := 0;                                                                //00565FFD
  while gObjWert13[I].Order > 0 do                                       //00566023-2E
  begin
    if MaxRow < gObjWert13[I].Row then                                   //00566002-0E
      MaxRow := gObjWert13[I].Row;                                       //0056600B-0E
    if gObjWert13[I].Nummer > 0 then                                     //00566015-1D
      Inc(Pers);                                                            //0056601F
    Inc(I);                                                                 //00566022
  end;
  s := IntToStr(GenIdx - 1) + ' Generation(en) / ' + IntToStr(Pers) +       //00566030-72 @LStrCatN 4
       ' Personen gefunden';
  ShowMessage(s);                                                           //00566072-78
  DataModule2.tblPersonen.EnableControls;                                        //0056607D-87
end;

procedure TForm13.btnJPGClick(Sender: TObject);
var
  Jpeg: TJPEGImage;     //00570928 [ebp-8]
  row: Integer;         //005708BA eax
  bitmapBreite, bitmapHoehe: Integer;        //005708CD ebx / 005708E4 edx
  fn: AnsiString;       //00570B22 [ebp-14]
begin
  { 00570890: Graphik als JPEG-Datei speichern. Max-Ausdehnung der
    Zeilen ermitteln, grosses Bitmap erzeugen, Graphik einzeichnen,
    JPEG davon ableiten und nach SaveDialog speichern. }
  gIntWert1317 := 0;                                    //005708BE-D3
  gIntWert1318 := 0;                                    //005708C3-E7
  row := 1;                                              //005708BA
  while ChartAFlat(102 * row + 2) > 0 do                 //005708CB-0F
  begin
    bitmapBreite := ChartAFlat(102 * row);                          //005708CD-DD
    if bitmapBreite > gIntWert1317 then
      gIntWert1317 := bitmapBreite;                                //005708D4-E2
    bitmapHoehe := ChartAFlat(102 * row + 1);                      //005708E4-0F
    if bitmapHoehe > gIntWert1318 then
      gIntWert1318 := bitmapHoehe;                                //005708EB-FD
    Inc(row);                                            //00570903
  end;
  Jpeg := TJPEGImage.Create;                             //00570911-68
  gObjWert132 := TBitmap.Create;                       //00570920-B2
  gObjWert132.Width := (gIntWert1311 + gChartXAbstand) *
    gIntWert1317 + gIntWert1313;                        //00570931-4D
  gObjWert132.Height := (gIntWert1322 * gIntWert135 +
    gIntWert135 + gIntWert1316 + gChartYAbstand) *
    gIntWert1318 + gIntWert1314;                        //00570950-83
  gObjWert132.Canvas.Font.Size := Round(gGrafikSkala * 7); //00570986-A8
  gObjTextWert13 := gObjWert132.Canvas;                 //005709AD-B7
  if gModus = 'Vorgr1' then                       //005709BC-D4
  begin
    vr1;                                                 //005709CF-D9
    vz1(gObjWert132.Canvas);                           //005709D9-E7
  end;
  if gModus = 'Vorgr2' then                       //005709EC-1C
  begin
    Vr2;                                                 //005709FF-17
    vz2(gObjWert132.Canvas);                           //00570A09-28
  end;
  if gModus = 'Nachgr1' then                      //00570A1C-2D
  begin
    nr1;                                                 //00570A2F-47
    nz1(gObjWert132.Canvas);                           //00570A39-58
  end;
  if gModus = 'Nachgr2' then                      //00570A4C-5D
  begin
    nr2;                                                 //00570A5F-77
    nz2(gObjWert132.Canvas);                           //00570A69-88
  end;
  try                                                    //00570A7C-CF
    Jpeg.Performance := jpBestSpeed;                     //00570A8A-8F
    Jpeg.CompressionQuality := 90;                       //00570A94-B1 (byte $5A)
    Jpeg.Assign(gObjWert132);                          //00570A9B-19
    dlgSpeichern.FileName := '';                          //00570AA9-B2
    dlgSpeichern.DefaultExt := 'jpg';                     //00570AB7-C5
    dlgSpeichern.Filter := 'Grafik-Dateien (*.jpg)|*.jpg'; //00570ACA-E1
    dlgSpeichern.Options := [ofOverwritePrompt];          //00570ADD-EA (0x2)
    if dlgSpeichern.Execute then                          //00570AEB-F4
    begin
      fn := Trim(dlgSpeichern.FileName);                  //00570AF6-14
      if fn > '.jpg' then                                //00570B12-1C (LStrCmp + jbe)
        Jpeg.SaveToFile(dlgSpeichern.FileName);           //00570B1E-34
    end;
  finally                                                //00570B37-4C
    Jpeg.Free;                                           //00570B44-47
  end;
end;

procedure TForm13.pntGrafikPaint(Sender:TObject);
begin
  if not FGrafikBereit then
    Exit;
  { 00570C14: Retina-Dispatcher; je nach Aufrufmodus (gModus)
    zeichnen und auf pntGrafik ausgeben. }
  if gModus = 'Vorgr1' then             //00570C1A-2B
  begin
    vr1;                                       //00570C31
    vz1(pntGrafik.Canvas);                     //00570C36-44
  end;
  if gModus = 'Vorgr2' then             //00570C49-5A
  begin
    Vr2;                                       //00570C60
    vz2(pntGrafik.Canvas);                     //00570C65-73
  end;
  if gModus = 'Nachgr1' then            //00570C78-89
  begin
    nr1;                                       //00570C8F
    nz1(pntGrafik.Canvas);                     //00570C94-A2
  end;
  if gModus = 'Nachgr2' then            //00570CA7-B8
  begin
    nr2;                                       //00570CBE
    nz2(pntGrafik.Canvas);                     //00570CC3-D1
  end;
end;

procedure TForm13.btnRechtsKleinClick(Sender: TObject);
begin
  { 00572448: Zoom ein. }
  gGrafikSkala := gGrafikSkala + 0.13;
  pntGrafik.Refresh;
end;

procedure TForm13.btnLinksKleinClick(Sender: TObject);
begin
  { 00572404: Zoom aus. }
  if gGrafikSkala > 0.5 then
  begin
    gGrafikSkala := gGrafikSkala - 0.13;
    pntGrafik.Refresh;
  end;
end;

{ 00573848 Finalization (Listing L15904+):
  - Refcount-Guard [253638C] (inc, nur bei 0 initialisieren) um die
    Freigabebloecke.
  - @FinalizeArray ueber die Chart-Gitter (je 10000 Elemente, Element-
    stripper = Vorf_erm-linked ShortString-Record 'vor' @5637A0) auf
    gStrReserve134 / 01D5A7DC (Nachfahren-Gitter), gIntReserve134
    (Grid-B Rohbuffer $197664C4+... rows buffer), gStrReserve133
    (Grid-C) und gIntReserve132 (Grid-A 011AE1C4 + $198-Stride).
  - @FinalizeArray String[?] je 20 Elemente auf gStrReserve132
    (Slot-AnsiStrings 011AE2C8 + 4*I, siehe ChartSlotAnsi),
  - LStrClr auf gStrTextWert133/2BC/0061F2EC/F2E8/F2E4/F2E0.
  - @FinalizeArray je 50 AnsiString-Elemente auf gTextPufferFeld und
    gStrReserve13.
  Deviation: in der Recon sind die 408/$214-Stride-Gitter statische
  Records ohne verwaltete Felder bzw. deren Freigabe erfolgt durch
  den Delphi-RTTI/Exit-Handler; der End-Block ist deshalb leer und
  nur als Dokumentstempel erhalten. }
initialization
finalization
end.




