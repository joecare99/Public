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
  SysUtils, StrUtils, Classes, ExtCtrls, Buttons, Dialogs, StdCtrls, Forms, Controls, Grids, DB, Graphics, AHNDialogDienst;

type
  TForm13 = class(TForm)
  published
    panSteuerung: TPanel; //2F0
    sbtZoomWeniger: TSpeedButton; //2F4
    sbtZoomAlle: TSpeedButton; //2F8
    sbtBoxWeniger: TSpeedButton; //2FC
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
    sbtPDF: TSpeedButton; //358
    procedure nr2; //0056CB30
    procedure nz1(ACanvas: TCanvas); //0056D6B4, ACanvas in EDX
    procedure nz2(ACanvas: TCanvas); //0056EB10, ACanvas in EDX
    procedure scrVertikalChange(Sender: TObject); //00572484
    procedure scrHorizontalChange(Sender: TObject); //00572490
    procedure nr1; //0056C0D4
    procedure Nach_erm; //0056A970
    procedure Proband1Click(ARoot, AOther: Integer); //005729E4, Register code; original pushes Sender additionally
    procedure btnLinksGrossClick(Sender: TObject); //00573120
    procedure sbtPDFClick(Sender: TObject); //00573450
    procedure Verwandtschaft1Click(Sender: TObject); //0057249C
    procedure btnRechtsGrossClick(Sender: TObject); //005730D4
    procedure Vorf_erm1(AGens, AShift: Integer); //00563CF8, AGens in EDX, AShift in ECX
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
    procedure ZeigeGrafikvorschau;
    procedure ZeichneNachfahren(ACanvas: TCanvas; AVertikal: Boolean);
  end;

var
  Form13: TForm13;

implementation

uses
  AHNGrafikoptionen, AHNDatenmodul, AHNGlobals, AHNHelpers, AHNViewModel, AHNVerwandtschaftsgrafikVM, AHNVerwandtschaftsLayout, AHNVerwandtschaftsFormat, AHNVerwandtschaftsTextDienst, AHNGrafikTextumbruchDienst, AHNGrafikTextVorbereitung, AHNVerwandtschaftsLinienDienst, AHNVerwandtschaftsPruefDienst, AHNGrafikTextZeichner, AHNVerwandtschaftsRaster, AHNVerwandtschaftsPersonZeichner, AHNVerwandtschaftsKinderDienst, AHNNachfahrenZeichnen, AHNVorfahrenZeichnen, AHNGrafikPersonenDaten, AHNVorfahrenGrafikModell, AHNVorfahrenGrafikDaten, AHNVorfahrenSpiegelModell, AHNVorfahrenSpiegelDaten, AHNNachfahrenSpiegelModell, AHNNachfahrenSpiegelDaten, AHNNachfahrenGrafikModell, AHNNachfahrenGrafikDaten, Math, Printers, jpeg, Types, AHNHauptfenster, AHNDruckvorschau;
{$R ..\Forms\Verwandtschaftsgrafik.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure BereiteNachfahrenTexte(AVertikal: Boolean;
  out AVerarbeiteteListe: AnsiString);
var
  Quelle: TBDEGrafikTextQuelle;
  Optionen: TGrafikTextVorbereitungsOptionen;
begin
  Optionen.Modus := gModus;
  Optionen.Schrift := gStrWert13;
  Optionen.Religion := gIntWert126 = 1;
  Optionen.Beruf := gIntWert124 = 1;
  Optionen.Hausname := gIntWert125 = 1;
  Optionen.Breite := gIntWert1311;
  Optionen.Folgezeilen := 0;
  Optionen.Skala := gNumWert132;
  Quelle := TBDEGrafikTextQuelle.Create(DataModule2);
  try
    BereiteNachfahrenTexteVor(gChartRasterA, gArrWert13, gArrWert132,
      AVertikal, Quelle, gObjTextWert13, Optionen, gChartTextSlots,
      gIntWert1321, gIntWert1322, AVerarbeiteteListe);
  finally
    Quelle.Free;
  end;
end;

procedure TForm13.nr2;
var
  anzahl: Integer;
  verarbeiteteListe: AnsiString;
begin
  { 0056CB30: Nachfahren-Graph 'Nachgr2' vorbereiten (nr2). Same grid-A
    zeile layout as nr1 (anchor edi = 011AE35C = zeile 1 start, so
    [edi + 408*zeile + K] = zeile 'zeile' at in-zeile offset K). Differences to
    nr1: 011AE33C/011AE340 swapped, 61F114 gets *30 as well, x1/y1 are
    preloaded from gArrWert13/0252C718, duplicate Nummer warnings
    go to the text buffer, and the alignment works on father/mother pairs
    (d7/d8) before calling sub_0056CAD4. Stack locals: [ebp-38] =
    current generation, [ebp-3C] = position within the generation,
    [ebp-40] = marker list, [ebp-44] = verarbeiteteListe list,
    [ebp-34] = last matched zeile, verarbeiteteZeile = the verarbeiteteListe zeile register
    (kept across both alignment phases, 0 on entry). }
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

  BereiteNachfahrenTexte(True, verarbeiteteListe);

  if gSuchZaehler = 1 then                                          //0056D0F6-D
    gIntWert1316 := Round(((gIntWert1322 * gIntWert135) +        //0056D0FF-10
      gIntWert135) * 4 / 5);

  OrdneHistorischeNachfahrenVertikal(gChartRasterA, gArrWert13, gArrWert132,
    gIntWert139, gIntWert1315, verarbeiteteListe, gIntWert137, gIntWert138);
  scrVertikal.LargeChange := pntGrafik.Width - 5;                    //0056D58C-91
  scrHorizontal.LargeChange := pntGrafik.Height - 5;                   //0056D5AD-C7
  scrVertikal.SmallChange := 10;                                     //0056D5D1
  scrHorizontal.SmallChange := 10;                                     //0056D5E3
  Screen.Cursor := crDefault;                                       //0056D5F2
end;

procedure TForm13.nz1(ACanvas: TCanvas);
begin
  ZeichneNachfahren(ACanvas, False);
end;

procedure TForm13.nz2(ACanvas: TCanvas);
begin
  ZeichneNachfahren(ACanvas, True);
end;

procedure TForm13.ZeichneNachfahren(ACanvas: TCanvas; AVertikal: Boolean);
var
  Optionen: TNachfahrenZeichenOptionen;
  Quelle: TBDEGrafikPersonenQuelle;
begin
  Screen.Cursor := crHourGlass;
  try
    pntGrafik.Canvas.Brush.Color := clWhite;
    pntGrafik.Canvas.FillRect(Rect(0, 0, pntGrafik.Width, pntGrafik.Height));
    gIntWert1319 := 0;
    gIntWert1320 := 0;
    if pntGrafik.Canvas = ACanvas then
    begin
      gIntWert1319 := scrVertikal.Position;
      gIntWert1320 := scrHorizontal.Position;
    end;
    Optionen.RasterMasse.BoxBreite := gIntWert1311;
    Optionen.RasterMasse.Textzeilen := gIntWert1322;
    Optionen.RasterMasse.Zeilenhoehe := gIntWert135;
    Optionen.RasterMasse.AbstandX := gChartXAbstand;
    Optionen.RasterMasse.AbstandY := gChartYAbstand;
    Optionen.RasterMasse.Einzug := gIntWert1316;
    Optionen.RasterMasse.RandX := gIntWert1314;
    Optionen.RasterMasse.RandY := gIntWert1313;
    Optionen.RasterMasse.ScrollX := gIntWert1319;
    Optionen.RasterMasse.ScrollY := gIntWert1320;
    Optionen.GrafikSkala := gGrafikSkala;
    Optionen.Skala := gNumWert132;
    Optionen.Anzahl := gIntWert1315;
    Optionen.MitNummer := gIntWert122 = 1;
    Optionen.MitID := gIntWert123 = 1;
    Optionen.MitBild := gSuchZaehler = 1;
    Optionen.Vertikal := AVertikal;
    Quelle := TBDEGrafikPersonenQuelle.Create(DataModule2);
    try
      ZeichneNachfahrenGrafik(ACanvas, gChartRasterA, gChartRasterB, Quelle,
        Optionen, gIntWert137, gIntWert136, gIntWert138);
    finally
      Quelle.Free;
    end;
    scrVertikal.Max := (gIntWert136 + 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314;
    scrHorizontal.Max := (gIntWert1322 * gIntWert135 + gChartYAbstand +
      gIntWert135 + gIntWert1316) * gIntWert138 + gIntWert1313;
  finally
    Screen.Cursor := crDefault;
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
  anzahl: Integer;
  verarbeiteteListe: AnsiString;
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

  BereiteNachfahrenTexte(False, verarbeiteteListe);

  if gSuchZaehler = 1 then                                          //0056C438-F
    gIntWert1316 := Round(((gIntWert1322 * gIntWert135) +        //0056C441-E
      gIntWert135) * 4 / 5);

  OrdneHistorischeNachfahrenHorizontal(gChartRasterA, gIntWert139,
    gIntWert1315, gIntWert137, gIntWert138);
  scrVertikal.LargeChange := pntGrafik.Width - 5;                    //0056CA2A-48
  scrHorizontal.LargeChange := pntGrafik.Height - 5;                   //0056CA4B-6C
  scrVertikal.SmallChange := 10;                                     //0056CA6C-B
  scrHorizontal.SmallChange := 10;                                     //0056CA7E
  Screen.Cursor := crDefault;                                       //0056CA90-9C
end;

procedure TForm13.Nach_erm;
var
  Quelle: TBDENachfahrenGrafikQuelle;
  Optionen: TNachfahrenGrafikOptionen;
  Ergebnis: TNachfahrenGrafikErgebnis;

begin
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

  InitialisiereNachfahrenRaster(gChartRasterA, gChartRasterB);

  { 0056AB24-AD64: locate the starting person; the filter on
    Geburt/taufjahr is only applied when more than the merely present }
  Optionen.Proband := DataModule2.tblPersonenNummer.AsInteger;
  gIntReserve133 := Optionen.Proband;
  gIntWert132 := StrToInt(Form12.SpinEdit1.Text);                  //0056AB34-51
  if gJahresFilter > 1 then                                         //0056AB56-5E
    Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;                                    //0056ABC0-D2
  Quelle := TBDENachfahrenGrafikQuelle.Create(DataModule2, gDatenPfad);
  try
  if not Quelle.PruefeStart(Optionen.Proband, gJahresFilter) then
  begin
    ShowMessage('Keine Nachfahren gefunden.');                       //0056AC8B-90
    Exit;
  end;
  pntGrafik.Canvas.Font.Name := 'Arial';                             //0056AC9A-B1
  pntGrafik.Canvas.Font.Size := Round(gGrafikSkala * 9);            //0056ACB6-DB (5C02C: 9)
  gIntWert135 := -pntGrafik.Canvas.Font.Height + 2;                //0056ACE0-D07 (fild/ROUND identity)
  gIntWert1313 := Round(gGrafikSkala * 45);                        //0056AD0C-1D
  gIntWert1314 := Round(gGrafikSkala * 20);                        //0056AD22-33
  gChartXAbstand := Round(gGrafikSkala * 20);                        //0056AD38-49
  gChartYAbstand := Round(gGrafikSkala * 30);                        //0056AD4E-5F
  Optionen.Generationen := gIntWert132;
  Optionen.Modus := gModus;
  Optionen.MitBild := gSuchZaehler = 1;
  ErmittleNachfahrenGrafik(gChartRasterA, gChartTextSlots, Quelle, Optionen, Ergebnis);
  gIntWert1310 := Ergebnis.Generation;
  gIntWert1315 := Ergebnis.NaechsteZeile;
  gIntWert136 := Ergebnis.MaxSpalte;
  finally
    Quelle.Free;
    Screen.Cursor := crDefault;
  end;

  { Phase 3 (0056BE5E-BF24): tail bookkeeping }
  gIntWert139 := SchliesseNachfahrenRasterAb(gChartRasterA,
    gArrWert13, gArrWert132);
  ShowMessage(IntToStr(gIntWert139) + ' Generationen / ' +        //0056BEC3-F0
    IntToStr(gIntWert1315 - 1) + ' Personen gefunden');
  gObjTextWert13 := pntGrafik.Canvas;                                 //0056BF15-24
end;

procedure TForm13.Proband1Click(ARoot, AOther: Integer);
begin
  { 005729E4. The original pushed the Sender object argument
    into an extra stack slot, which is ignored by the body. }
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;   //005729F0
  Form1.aus1.Click;                                   //005729F7-1E
  if DataModule2.tblPersonen.RecordCount >= 2 then         //00572A21-36
  begin
    if SindBlutsverwandt(DataModule2, ARoot, AOther) then
      gIntWert1326 := 1;
  end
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

procedure TForm13.sbtPDFClick(Sender: TObject);
begin
  ZeigeGrafikvorschau;
end;

procedure TForm13.Verwandtschaft1Click(Sender: TObject);
var
  curNum, eli: Integer;
  s, s2: AnsiString;
begin
  { 0057249C. Compares the ancestors of the current person (Table1)
    and the person whose number is in gIntWert14 (asked for by the
    caller / input dialog), showing both captions and the result
    message. The final verdict is stored in gIntWert1326. }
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
  Quelle: TBDEVorfahrenSpiegelQuelle;
  Symmetrie: Boolean;
begin
  Quelle := TBDEVorfahrenSpiegelQuelle.Create(DataModule2);
  Screen.Cursor := crHourGlass;
  try
    Symmetrie := ErmittleVorfahrenspiegel(Quelle, gPersonenSpiegel,
      DataModule2.tblPersonenNummer.AsInteger, AGens, AShift);
  finally
    Screen.Cursor := crDefault;
    Quelle.Free;
  end;
  if Symmetrie then btnSymmetrie.Visible := True;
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
  Quelle: TBDEVorfahrenGrafikQuelle;
  Optionen: TVorfahrenGrafikOptionen;
  Ergebnis: TVorfahrenGrafikErgebnis;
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
  try
  if gSuchZaehler = 1 then                              //00567A71-78
    Inc(gIntWert1311, $A);                              //00567A7A
  Optionen.Proband := DataModule2.tblPersonenNummer.AsInteger;
  gIntReserve133 := Optionen.Proband;
  gIntWert132 := StrToInt(Form12.SpinEdit1.Text);      //00567B46-63
  gNumWert13 := StrToInt(Form12.SpinEdit2.Text);      //00567B68-91
  Optionen.Generationen := gIntWert132;
  Optionen.Verschiebung := gNumWert13;
  Optionen.Modus := gModus;
  Optionen.MitBild := gSuchZaehler = 1;
  Quelle := TBDEVorfahrenGrafikQuelle.Create(DataModule2, gDatenPfad);
  try
    ErmittleVorfahrenGrafik(gChartRasterA, gChartRasterB, gObjWert133,
      Quelle, Optionen, Ergebnis);
  finally
    Quelle.Free;
  end;
  gIntWert1310 := Ergebnis.Generation;
  gIntWert1315 := Ergebnis.Anzahl;
  if Printer.Canvas <> gObjTextWert13 then                 //005681CF-DF
  begin
    if Ergebnis.LetzteGenerationHatEltern then
      ShowMessage(IntToStr(gIntWert1310 - 1) + ' Generationen / ' +
        IntToStr(Ergebnis.Verschiedene) + ' Personen gefunden')
    else
      ShowMessage(IntToStr(gIntWert1310) + ' Generationen / ' +
        IntToStr(Ergebnis.Verschiedene) + ' Personen gefunden');
    if Ergebnis.LetzteGenerationHatEltern then
      gIntWert139 := gIntWert1310 - 1                  //00568261 wait: [-28]...
    else
      gIntWert139 := gIntWert1310;                     //005682CF-D4
  end;
  NormalisiereVorfahrenErmittlung(gChartRasterA, gObjWert133, gModus,
    gIntWert1310, gIntWert139, gIntWert132, gIntWert138);
  finally
    Screen.Cursor := crDefault;
  end;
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
  ZeigeGrafikvorschau;
end;

procedure TForm13.ZeigeGrafikvorschau;
var
  Grafik: TMetafile;
  GrafikCanvas: TMetafileCanvas;
  AlterCanvas: TCanvas;
  AlterModus: string;
begin
  if DruckvorschauForm.Visible then
    raise Exception.Create('Die Druckvorschau ist bereits geoeffnet.');
  AlterCanvas := gObjTextWert13;
  AlterModus := gModus;
  Grafik := TMetafile.Create;
  try
    Grafik.Width := 32760;
    Grafik.Height := 32760;
    GrafikCanvas := TMetafileCanvas.Create(Grafik, 0);
    try
      gObjTextWert13 := GrafikCanvas;
      if gModus = 'Vorgr1' then
      begin
        vr1;
        vz1(GrafikCanvas);
      end
      else if gModus = 'Vorgr2' then
      begin
        Vr2;
        vz2(GrafikCanvas);
      end
      else if gModus = 'Nachgr1' then
      begin
        nr1;
        nz1(GrafikCanvas);
      end
      else if gModus = 'Nachgr2' then
      begin
        nr2;
        nz2(GrafikCanvas);
      end
      else
        raise Exception.Create('Unbekannter Grafikmodus.');
    finally
      gObjTextWert13 := AlterCanvas;
      GrafikCanvas.Free;
    end;
    DruckvorschauForm.BereiteGrafikVorschauVor(Grafik, Caption);
    DruckvorschauForm.ShowModal;
  finally
    Grafik.Free;
    gObjTextWert13 := AlterCanvas;
    gModus := AlterModus;
    pntGrafik.Invalidate;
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

procedure BereiteVorfahrenTexte(AFolgezeilen: Integer);
var
  Quelle: TBDEGrafikTextQuelle;
  Optionen: TGrafikTextVorbereitungsOptionen;
begin
  Optionen.Modus := gModus;
  Optionen.Schrift := gStrWert13;
  Optionen.Religion := gIntWert126 = 1;
  Optionen.Beruf := gIntWert124 = 1;
  Optionen.Hausname := gIntWert125 = 1;
  Optionen.Breite := gIntWert1311;
  Optionen.Folgezeilen := AFolgezeilen;
  Optionen.Skala := gNumWert132;
  Quelle := TBDEGrafikTextQuelle.Create(DataModule2);
  try
    BereiteVorfahrenTexteVor(gChartRasterA, Quelle, gObjTextWert13,
      Optionen, gChartTextSlots, gIntWert1321, gIntWert1322);
  finally
    Quelle.Free;
  end;
end;

procedure TForm13.vr1;
var
  textY: Integer;
  fScale: Extended;
begin
  { 00570D1C: the "Vorgeneration 1" variant of Vr2 (0056904C). Same
    skeleton - canvas/font metrics, per-row memein/zerleg fill of grid
    A, 10000-row grid C copy, horizontal layout, scrollbar setup - but
    the metric constants are swapped/shuffled: gChartXAbstand = 30 and
    gChartYAbstand = 20 (Vr2: 20/30). The bitmap scale gObjTextWert13
    gate and the printer branch (fScale = 0x4001.. mantissa C0 -> 7.0)
    are identical in shape. Registers/EBP slots as in the listing. }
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
  BereiteVorfahrenTexte(19);

  if gSuchZaehler = 1 then                         //00571064-6B
    gIntWert1316 := Round(                         //0057106D-C2
      (gIntWert1322 * gIntWert135 +
       gIntWert135) * 4 / 5);
  UebertrageVorfahrenKoordinaten(gChartRasterA, gObjWert133);
  OrdneHorizontaleVorfahren(gChartRasterA);
  gIntWert137 := VorfahrenRasterMaximum(gChartRasterA, 1);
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

procedure ZeichneVorfahrenAuf(ACanvas: TCanvas;
  const AMasse: TGrafikRasterMasse; AVertikal, AVorschau: Boolean);
var
  Optionen: TVorfahrenZeichenOptionen;
  Quelle: TBDEGrafikPersonenQuelle;
begin
  Optionen.Personen.RasterMasse := AMasse;
  Optionen.Personen.GrafikSkala := gGrafikSkala;
  Optionen.Personen.Skala := gNumWert132;
  Optionen.Personen.MitKekule := gIntWert12 = 1;
  Optionen.Personen.MitNummer := gIntWert122 = 1;
  Optionen.Personen.MitID := gIntWert123 = 1;
  Optionen.Personen.MitBild := gSuchZaehler = 1;
  Optionen.Personen.Vertikal := AVertikal;
  Optionen.Proband := gIntReserve133;
  Optionen.Generationen := gIntWert139;
  Optionen.Vorschau := AVorschau;
  Quelle := TBDEGrafikPersonenQuelle.Create(DataModule2);
  try
    ZeichneVorfahrenGrafik(ACanvas, gChartRasterA, gChartRasterB, Quelle,
      Optionen, gIntWert136, gIntWert138);
  finally
    Quelle.Free;
  end;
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
  RasterMasse: TGrafikRasterMasse;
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
  if AValue <> pntGrafik.Canvas then
  begin
    gIntWert1319 := 0;
    gIntWert1320 := 0;
  end;
  RasterMasse.BoxBreite := gIntWert1311;
  RasterMasse.Textzeilen := gIntWert1322;
  RasterMasse.Zeilenhoehe := gIntWert135;
  RasterMasse.AbstandX := gChartXAbstand;
  RasterMasse.AbstandY := gChartYAbstand;
  RasterMasse.Einzug := gIntWert1316;
  RasterMasse.RandX := gIntWert1314;
  RasterMasse.RandY := gIntWert1313;
  RasterMasse.ScrollX := gIntWert1319;
  RasterMasse.ScrollY := gIntWert1320;
  ZeichneVorfahrenAuf(AValue, RasterMasse, False, AValue = pntGrafik.Canvas);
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
  RasterMasse: TGrafikRasterMasse;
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
  RasterMasse.BoxBreite := gIntWert1311;
  RasterMasse.Textzeilen := gIntWert1322;
  RasterMasse.Zeilenhoehe := gIntWert135;
  RasterMasse.AbstandX := gChartXAbstand;
  RasterMasse.AbstandY := gChartYAbstand;
  RasterMasse.Einzug := gIntWert1316;
  RasterMasse.RandX := gIntWert1314;
  RasterMasse.RandY := gIntWert1313;
  RasterMasse.ScrollX := gIntWert1319;
  RasterMasse.ScrollY := gIntWert1320;
  ZeichneVorfahrenAuf(AValue, RasterMasse, True, AValue = pntGrafik.Canvas);
  scrVertikal.Max := (gIntWert136 + 1) * (gIntWert1311 + gChartXAbstand) + gIntWert1314; //0056A7EF-:13
  scrHorizontal.Max := (gIntWert1322 * gIntWert135 + gChartYAbstand + gIntWert135 + gIntWert1316) * gIntWert138 + gIntWert1313; //0056A818-44
  Screen.Cursor := crDefault;                                       //0056A852-68
end;

procedure TForm13.Vr2;
var
  textY: Integer;
  fScale: Extended;
begin
  { 0056904C: prepares the chart canvas/font metrics ("Verkleinerung"
    fScale = 0x3FFF/0x80000000... = 1.0, or 1.13 when the drawing
    canvas differs from pntGrafik.Canvas), then walks the active rows
    of grid A filling the row-local string slots via memein/zerleg,
    copies the first 3 dwords of each grid-C row over grid A's first
    3 dwords, calls sub_00569010, finds the maximum dword[0], and
    sets the scrollbars.
    Registers used: EDX/EAX/EBX/ESI/ECX/EDI as in the listing. }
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
  BereiteVorfahrenTexte(13);

  if gSuchZaehler = 1 then                         //00569394-9B
    gIntWert1316 := Round(                         //0056939D-C2
      (gIntWert1322 * gIntWert135 +
       gIntWert135) * 4 / 5);
  UebertrageVorfahrenKoordinaten(gChartRasterA, gObjWert133);
  NormalisiereHorizontaleVorfahren(gChartRasterA);                                     //005693F9
  gIntWert137 := VorfahrenRasterMaximum(gChartRasterA, 0);
  scrVertikal.LargeChange := pntGrafik.Width - 5;    //00569444-65
  scrHorizontal.LargeChange := pntGrafik.Height - 5;   //00569465-86
  scrVertikal.SmallChange := 20;                     //00569486-98
  scrHorizontal.SmallChange := 20;                     //00569498-AA
  Screen.Cursor := crDefault;                       //005694AA-B3
end;

procedure TForm13.nachf_neu(AGen: Integer);
var
  Quelle: TBDENachfahrenSpiegelQuelle;
  Generationen, Personen: Integer;
begin
  gIntWert132 := AGen;
  gChartZeilenHoehe := 80;
  Quelle := TBDENachfahrenSpiegelQuelle.Create(DataModule2);
  try
    ErmittleNachfahrenspiegel(Quelle, gObjWert13, gStrTextWert13,
      DataModule2.tblPersonenNummer.AsInteger, AGen, Generationen, Personen);
  finally
    Quelle.Free;
  end;
  ShowMessage(IntToStr(Generationen) + ' Generation(en) / ' +
    IntToStr(Personen) + ' Personen gefunden');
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




