unit AHNVerwandtschaftsgrafik;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  SysUtils, Classes, ExtCtrls, Buttons, Dialogs, StdCtrls, Forms, Controls, Graphics,
  AHNGrafikDatenQuelle, AHNFaecherModell;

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
    FGrafikDaten: TGrafikDatenQuelle;
    FFaecher: TFaecherPersonen;
    FFaecherGenerationen: Integer;
    function GrafikDaten: TGrafikDatenQuelle;
    procedure ZeigeGrafikvorschau;
    procedure ZeichneNachfahren(ACanvas: TCanvas; AVertikal: Boolean);
    procedure ZeichneVorfahren(ACanvas: TCanvas; AVertikal: Boolean);
    procedure ZeichneGrafikCanvas(ACanvas: TCanvas; AVorfahren, AVertikal: Boolean);
    procedure BereiteGrafikLayout(AVorfahren, AVertikal: Boolean);
    function ZeichneGrafik(ACanvas: TCanvas): Boolean;
    function ZeichneExportGrafik(ACanvas: TCanvas): Boolean;
  public
    destructor Destroy; override;
    procedure SetzeGrafikDaten(AQuelle: TGrafikDatenQuelle);
  end;

var
  Form13: TForm13;

implementation

uses
{$IFnDEF FPC}
  jpeg,
{$ELSE}
{$ENDIF}
  AHNGrafikoptionen, AHNGlobals, AHNGrafikTextQuelle,
  AHNGrafikLayoutSitzung, AHNGrafikErmittlungSitzung,
  AHNVerwandtschaftsPruefung, AHNVerwandtschaftsRaster,
  AHNGrafikPersonenQuelle, AHNGrafikZeichnenSitzung, AHNGrafikAltzustand,
  AHNGrafikKomposition,
  AHNVorfahrenGrafikQuelle,
  AHNGrafikSpiegelSitzung, AHNVorfahrenSpiegelQuelle,
  AHNNachfahrenSpiegelQuelle,
  AHNNachfahrenGrafikQuelle,
  AHNGrafikVorbereitungModell, AHNGrafikExportDienst,
  Printers, Types, AHNHauptfenster, AHNDruckvorschau,
  AHNFaecherQuelle, AHNFaecherZeichnen;
{$R ..\Forms\Verwandtschaftsgrafik.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

destructor TForm13.Destroy;
begin
  FGrafikDaten.Free;
  inherited Destroy;
end;

procedure TForm13.SetzeGrafikDaten(AQuelle: TGrafikDatenQuelle);
begin
  if FGrafikDaten = AQuelle then Exit;
  FGrafikDaten.Free;
  FGrafikDaten := AQuelle;
end;

function TForm13.GrafikDaten: TGrafikDatenQuelle;
begin
  if FGrafikDaten = nil then
    FGrafikDaten := ErzeugeGrafikDatenAusGlobalemDatenmodul;
  Result := FGrafikDaten;
end;

procedure TForm13.BereiteGrafikLayout(AVorfahren, AVertikal: Boolean);
var
  Quelle: TGrafikTextQuelle;
  Zustand: TGrafikLayoutZustand;
  Schritt: Integer;
begin
  Screen.Cursor := crHourGlass;
  try
    Zustand := LeseGrafikLayoutAltzustand;
    Quelle := GrafikDaten.NeueTextQuelle;
    try
      BereiteGrafikSitzungVor(gObjTextWert13, pntGrafik.Canvas, Printer.Canvas,
        Quelle, AVorfahren, AVertikal, pntGrafik.Canvas = gObjTextWert13,
        scrVertikal.Position, scrHorizontal.Position, Zustand);
    finally
      SchreibeGrafikLayoutAltzustand(Zustand, AVorfahren);
      Quelle.Free;
    end;
    scrVertikal.LargeChange := pntGrafik.Width - 5;
    scrHorizontal.LargeChange := pntGrafik.Height - 5;
    if AVorfahren then Schritt := 20 else Schritt := 10;
    scrVertikal.SmallChange := Schritt;
    scrHorizontal.SmallChange := Schritt;
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TForm13.nr2;
begin
  BereiteGrafikLayout(False, True);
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
begin
  ZeichneGrafikCanvas(ACanvas, False, AVertikal);
end;

procedure TForm13.ZeichneGrafikCanvas(ACanvas: TCanvas;
  AVorfahren, AVertikal: Boolean);
var
  Quelle: TGrafikPersonenQuelle;
  Zustand: TGrafikZeichnenZustand;
  ScrollGrenzen: TGrafikScrollGrenzen;
  Vorschau: Boolean;
begin
  Screen.Cursor := crHourGlass;
  try
    Zustand := LeseGrafikZeichnenAltzustand;
    Vorschau := pntGrafik.Canvas = ACanvas;
    pntGrafik.Canvas.Brush.Color := clWhite;
    if not AVorfahren or AVertikal or Vorschau then
      pntGrafik.Canvas.FillRect(Rect(0, 0, pntGrafik.Width, pntGrafik.Height));
    Zustand.Masse.ScrollX := 0;
    Zustand.Masse.ScrollY := 0;
    if Vorschau then
    begin
      Zustand.Masse.ScrollX := scrVertikal.Position;
      Zustand.Masse.ScrollY := scrHorizontal.Position;
    end;
    try
      Quelle := GrafikDaten.NeuePersonenQuelle;
      try
        ZeichneGrafikSitzung(ACanvas, Quelle, AVorfahren, AVertikal, Vorschau,
          Zustand, ScrollGrenzen);
      finally
        Quelle.Free;
      end;
    finally
      SchreibeGrafikZeichnenAltzustand(Zustand, AVorfahren);
    end;
    scrVertikal.Max := ScrollGrenzen.X;
    scrHorizontal.Max := ScrollGrenzen.Y;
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
begin
  BereiteGrafikLayout(False, False);
end;

procedure TForm13.Nach_erm;
var
  Quelle: TNachfahrenGrafikQuelle;
  Zustand: TGrafikErmittlungZustand;
begin
  Screen.Cursor := crHourGlass;
  try
    Zustand := LeseGrafikErmittlungAltzustand;
    Zustand.Layout.Zeichnen.Proband := GrafikDaten.AktuellePerson;
    Zustand.WunschGenerationen := StrToInt(Form12.SpinEdit1.Text);
    if Zustand.Jahresfilter > 1 then
      Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;
    Quelle := GrafikDaten.NeueNachfahrenQuelle(gDatenPfad);
    try
      try
        ErmittleNachfahrenInSitzung(pntGrafik.Canvas, Quelle, Zustand);
      finally
        SchreibeGrafikErmittlungAltzustand(Zustand, False);
      end;
    finally
      Quelle.Free;
    end;
    if not Zustand.Gefunden then
    begin
      ShowMessage('Keine Nachfahren gefunden.');
      Exit;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  ShowMessage(IntToStr(Zustand.Layout.Zeichnen.Generationen) + ' Generationen / ' +
    IntToStr(Zustand.Layout.Zeichnen.Anzahl - 1) + ' Personen gefunden');
  gObjTextWert13 := pntGrafik.Canvas;
end;

procedure TForm13.Proband1Click(ARoot, AOther: Integer);
begin
  { 005729E4. The original pushed the Sender object argument
    into an extra stack slot, which is ignored by the body. }
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;   //005729F0
  Form1.aus1.Click;                                   //005729F7-1E
  if GrafikDaten.PersonenAnzahl >= 2 then
  begin
    if GrafikDaten.SindBlutsverwandt(ARoot, AOther) then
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
  curNum, ziel: Integer;
  s, s2: AnsiString;
  Person: TVerwandtschaftAnzeigePerson;
begin
  { 0057249C. Compares the ancestors of the current person (Table1)
    and the person whose number is in gIntWert14 (asked for by the
    caller / input dialog), showing both captions and the result
    message. The final verdict is stored in gIntWert1326. }
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;   //005724C8-E2
  Form1.aus1.Click;                                    //005724E7-F6
  Person := GrafikDaten.AktuelleVerwandtschaftsperson;
  curNum := Person.Nummer;
  s := FormatiereVerwandtschaftsperson(Person);
  ziel := gIntWert14;
  if ziel = 0 then
    Exit;
  if not GrafikDaten.SucheVerwandtschaftsperson(ziel, Person) then
  begin
    ShowMessage('Datensatz-Nummer nicht vorhanden');
    Exit;
  end;
  if ziel = curNum then
  begin
    MessageDlg('Die beiden Personen sind identisch.', mtInformation, [mbOK], 0);
    Exit;
  end;
  gIntWert1326 := 0;
  Screen.Cursor := crHourGlass;
  try
    Proband1Click(curNum, ziel);
    if not GrafikDaten.SucheVerwandtschaftsperson(ziel, Person) then Exit;
    s2 := FormatiereVerwandtschaftsperson(Person);
  finally
    Screen.Cursor := crDefault;
  end;
  gModus := '';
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
  Quelle: TVorfahrenSpiegelQuelle;
  Zustand: TGrafikSpiegelZustand;
  Symmetrie: Boolean;
begin
  Quelle := GrafikDaten.NeueVorfahrenSpiegelQuelle;
  Screen.Cursor := crHourGlass;
  try
    Zustand := LeseGrafikSpiegelAltzustand;
    Symmetrie := ErmittleVorfahrenSpiegelInSitzung(Quelle, Zustand,
      GrafikDaten.AktuellePerson, AGens, AShift);
  finally
    Screen.Cursor := crDefault;
    Quelle.Free;
  end;
  if Symmetrie then btnSymmetrie.Visible := True;
end;

procedure TForm13.FormCreate(Sender: TObject);
begin
  InitialisiereGrafikAltzustand;
  pntGrafik.Height := $64;
  pntGrafik.Width := $64;
  pntGrafik.Color := $FFFFFF;
  pntGrafik.Canvas.Pen.Width := 1;
end;

procedure TForm13.Vorf_erm;
var
  Quelle: TVorfahrenGrafikQuelle;
  Zustand: TGrafikErmittlungZustand;
  AnzeigeAktualisieren: Boolean;
begin
  Screen.Cursor := crHourGlass;
  try
    Zustand := LeseGrafikErmittlungAltzustand;
    Zustand.Layout.Zeichnen.Proband := GrafikDaten.AktuellePerson;
    Zustand.WunschGenerationen := StrToInt(Form12.SpinEdit1.Text);
    Zustand.Verschiebung := StrToInt(Form12.SpinEdit2.Text);
    AnzeigeAktualisieren := Printer.Canvas <> gObjTextWert13;
    Quelle := GrafikDaten.NeueVorfahrenQuelle(gDatenPfad);
    try
      try
        ErmittleVorfahrenInSitzung(Quelle, AnzeigeAktualisieren, Zustand);
      finally
        SchreibeGrafikErmittlungAltzustand(Zustand, True);
      end;
    finally
      Quelle.Free;
    end;
    if AnzeigeAktualisieren then
      ShowMessage(IntToStr(Zustand.Layout.Zeichnen.Generationen) +
        ' Generationen / ' + IntToStr(Zustand.Verschiedene) + ' Personen gefunden');
  finally
    Screen.Cursor := crDefault;
  end;
  gObjTextWert13 := pntGrafik.Canvas;
  pntGrafik.Refresh;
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
var
  Quelle: TFaecherQuelle;
  IstFaecher: Boolean;
begin
  //00570294: Tabellen oeffnen, Skaliermasse setzen und je nach
  //Aufrufmodus (gModus) das Bild vorbereiten.
  BereiteGrafikAltzustandVor;
  FGrafikBereit := False;
  IstFaecher := gModus = 'VorgrFaecher';
  lblZoom.Visible := not IstFaecher;
  btnLinksKlein.Visible := not IstFaecher;
  btnRechtsKlein.Visible := not IstFaecher;
  lblBoxbreite.Visible := not IstFaecher;
  btnNachLinks.Visible := not IstFaecher;
  btnNachRechts.Visible := not IstFaecher;
  lblLinienbreite.Visible := not IstFaecher;
  btnLinksGross.Visible := not IstFaecher;
  btnRechtsGross.Visible := not IstFaecher;
  scrVertikal.Visible := not IstFaecher;
  scrHorizontal.Visible := not IstFaecher;
  btnJPG.Visible := IstFaecher;
  sbtBoxWeniger.Visible := IstFaecher;
  btnSymmetrie.Visible := False;
  GrafikDaten.BereiteVor(Form1.AngezeigtePersonNummer);
  StarteGrafikAltzustand;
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
  if IstFaecher then
  begin
    FFaecherGenerationen := Form12.SpinEdit1.Value;
    Quelle := GrafikDaten.NeueFaecherQuelle;
    try
      FFaecher := ErmittleFaecher(Quelle, GrafikDaten.AktuellePerson,
        FFaecherGenerationen);
    finally
      Quelle.Free;
    end;
  end
  else
    SetLength(FFaecher, 0);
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

function TForm13.ZeichneGrafik(ACanvas: TCanvas): Boolean;
begin
  Result := True;
  if gModus = 'VorgrFaecher' then
  begin
    if ACanvas = pntGrafik.Canvas then
      ZeichneFaecher(ACanvas, pntGrafik.Width, pntGrafik.Height,
        FFaecher, FFaecherGenerationen, gStrWert13)
    else
      ZeichneFaecher(ACanvas, FaecherExportBreite, FaecherExportHoehe,
        FFaecher, FFaecherGenerationen, gStrWert13);
  end
  else if gModus = 'Vorgr1' then
  begin
    vr1;
    vz1(ACanvas);
  end
  else if gModus = 'Vorgr2' then
  begin
    Vr2;
    vz2(ACanvas);
  end
  else if gModus = 'Nachgr1' then
  begin
    nr1;
    nz1(ACanvas);
  end
  else if gModus = 'Nachgr2' then
  begin
    nr2;
    nz2(ACanvas);
  end
  else Result := False;
end;

function TForm13.ZeichneExportGrafik(ACanvas: TCanvas): Boolean;
var
  AlterCanvas: TCanvas;
begin
  AlterCanvas := gObjTextWert13;
  try
    gObjTextWert13 := ACanvas;
    if (gModus = 'VorgrFaecher') and (ACanvas is TMetafileCanvas) then
    begin
      ZeichneFaecherAlsDIB(ACanvas, FFaecher, FFaecherGenerationen, gStrWert13);
      Result := True;
    end
    else
      Result := ZeichneGrafik(ACanvas);
  finally
    gObjTextWert13 := AlterCanvas;
  end;
end;

procedure TForm13.ZeigeGrafikvorschau;
var
  Grafik: TMetafile;
  AlterModus: string;
begin
  if DruckvorschauForm.Visible then
    raise Exception.Create('Die Druckvorschau ist bereits geoeffnet.');
  AlterModus := gModus;
  try
    if gModus = 'VorgrFaecher' then
      Grafik := ErzeugeGrafikMetadateiMitGroesse(ZeichneExportGrafik,
        FaecherExportBreite, FaecherExportHoehe)
    else
      Grafik := ErzeugeGrafikMetadatei(ZeichneExportGrafik);
    try
      DruckvorschauForm.BereiteGrafikVorschauVor(Grafik, Caption);
      DruckvorschauForm.ShowModal;
    finally
      Grafik.Free;
    end;
  finally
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

procedure TForm13.vr1;
begin
  BereiteGrafikLayout(True, False);
end;

procedure TForm13.sbtZoomMehrClick(Sender: TObject);
begin
  { 00572478: Druckdialog anzeigen. }
  dlgDruckerEinstellung.Execute;
end;

procedure TForm13.ZeichneVorfahren(ACanvas: TCanvas; AVertikal: Boolean);
begin
  ZeichneGrafikCanvas(ACanvas, True, AVertikal);
end;

procedure TForm13.vz1(AValue: TCanvas);
begin
  ZeichneVorfahren(AValue, False);
end;

procedure TForm13.vz2(AValue: TCanvas);
begin
  ZeichneVorfahren(AValue, True);
end;

procedure TForm13.Vr2;
begin
  BereiteGrafikLayout(True, True);
end;

procedure TForm13.nachf_neu(AGen: Integer);
var
  Quelle: TNachfahrenSpiegelQuelle;
  Zustand: TGrafikSpiegelZustand;
  Generationen, Personen: Integer;
begin
  Zustand := LeseGrafikSpiegelAltzustand;
  Quelle := GrafikDaten.NeueNachfahrenSpiegelQuelle;
  try
    try
      ErmittleNachfahrenSpiegelInSitzung(Quelle, Zustand,
        GrafikDaten.AktuellePerson, AGen, Generationen, Personen);
    finally
      SchreibeGrafikSpiegelAltzustand(Zustand);
    end;
  finally
    Quelle.Free;
  end;
  ShowMessage(IntToStr(Generationen) + ' Generation(en) / ' +
    IntToStr(Personen) + ' Personen gefunden');
end;

procedure TForm13.btnJPGClick(Sender: TObject);
var
  Jpeg: TJPEGImage;
  Zustand: TGrafikZeichnenZustand;
  BitmapMasse: TGrafikBitmapMasse;
  Dateiname: AnsiString;
begin
  if gModus = 'VorgrFaecher' then
  begin
    BitmapMasse.Breite := FaecherExportBreite;
    BitmapMasse.Hoehe := FaecherExportHoehe;
    Zustand.GrafikSkala := 1;
  end
  else
  begin
    Zustand := LeseGrafikZeichnenAltzustand;
    BitmapMasse := BerechneGrafikBitmapMasse(Zustand.RasterA^, Zustand.Masse);
    SchreibeGrafikBitmapAltzustand(BitmapMasse);
  end;
  try
    Jpeg := ErzeugeGrafikJpeg(BitmapMasse.Breite, BitmapMasse.Hoehe,
      Zustand.GrafikSkala, ZeichneExportGrafik);
    try
      dlgSpeichern.FileName := '';
      dlgSpeichern.DefaultExt := 'jpg';
      dlgSpeichern.Filter := 'Grafik-Dateien (*.jpg)|*.jpg';
      dlgSpeichern.Options := [ofOverwritePrompt];
      if dlgSpeichern.Execute then
      begin
        Dateiname := Trim(dlgSpeichern.FileName);
        if Dateiname > '.jpg' then Jpeg.SaveToFile(dlgSpeichern.FileName);
      end;
    finally
      Jpeg.Free;
    end;
  finally
    pntGrafik.Invalidate;
  end;
end;

procedure TForm13.pntGrafikPaint(Sender:TObject);
begin
  if FGrafikBereit then ZeichneGrafik(pntGrafik.Canvas);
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




