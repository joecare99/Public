unit AHNFamiliengrafik;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNFamiliengrafik (formerly Unit11) - TForm11, the family chart of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit11.pas and the original resource
  Source\Projects_AhnenWin\Form11.dfm.

  The chart is drawn into the paint box by the method "zeichnen"; the
  printer output uses the same method with the printer canvas.

  The globals of this unit are the printer metrics that FormCreate reads
  from the device context:

    gIntWert113  HORZRES / 10       (pixels per millimetre, horizontal)
    gIntWert114  VERTRES            (vertical resolution)
    gIntWert115  LOGPIXELSX / 10    (horizontal, second reading)
    gIntWert116  LOGPIXELSY         (vertical, device units)
    gIntWert117  gIntWert114 / gIntWert113
    gIntWert118  gIntWert116 / gIntWert115

  Method addresses (original binary):
    005C7068  Fgr               (the family graph, finished)
    005C95E4  zeichnen          (the drawing, still open)
    005CB270  PaintBox1Paint
    005CB2A0  FormCreate
    005CB41C  SpeedButton1Click   (Fertig)
    005CB428  SpeedButton2Click   (print)
    005CB488  Button1Click        (um 5 Jahre verl.)
    005CB49C  FormActivate
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, Graphics,
  Printers, Dialogs, Windows, StrUtils, DB;

type
  TForm11 = class(TForm)
  private
    FPersonen: TDataSet;
    FPersonen6: TDataSet;
    FEhen: TDataSet;
    FEhen2: TDataSet;
  published
    panSteuerung: TPanel; //2F0
    scbGrafik: TScrollBox; //2F4
    pntGrafik: TPaintBox; //2F8
    sbtFertig: TSpeedButton; //300
    sbtDrucken: TSpeedButton; //304
    btnJahreVerlaengern: TButton; //308
    procedure sbtDruckenClick(Sender: TObject); //005CB428
    procedure sbtFertigClick(Sender: TObject); //005CB41C
    procedure FormActivate(Sender: TObject); //005CB49C
    procedure btnJahreVerlaengernClick(Sender: TObject); //005CB488
    procedure Fgr(ANummer, AMinimum: Integer; AScale: Double; AFlag, AY, AMax: Integer); //005C7068
    procedure pntGrafikPaint(Sender: TObject); //005CB270
    procedure zeichnen(ACanvas: TCanvas; ADruck: Boolean = False); //005C95E4
    procedure FormCreate(Sender: TObject); //005CB2A0
  public
    procedure BindeDaten(APersonen, APersonen6, AEhen, AEhen2: TDataSet);
  end;

var
  Form11: TForm11;

implementation

uses
  AHNGlobals, AHNHelpers, AHNViewModel, AHNFamiliengrafikVM, AHNHauptfenster, AHNDatenmodul, AHNDruckvorschau;

{$R ..\Forms\Familiengrafik.DFM}

// 005CB270
procedure TForm11.pntGrafikPaint(Sender: TObject);
begin
  { While the chart is drawn for the printer, the paint box keeps its own
    background; the listing compares the canvas of the paint box with the
    canvas that is currently being drawn on. }
  if pntGrafik.Canvas = gObjWert11 then
    pntGrafik.Color := clBtnFace;
  zeichnen(gObjWert11);
end;

// 005CB2A0
procedure TForm11.FormCreate(Sender: TObject);
begin
  { The printer metrics are read from the device context of the default
    printer:
      4 = HORZRES  (horizontal resolution)
      8 = VERTRES  (vertical resolution)
      6 = LOGPIXELSX
      10 = LOGPIXELSY }
  gIntWert113 := GetDeviceCaps(Printer.Handle, HORZRES) div 10;
  gIntWert114 := GetDeviceCaps(Printer.Handle, VERTRES);
  gIntWert115 := GetDeviceCaps(Printer.Handle, LOGPIXELSX) div 10;
  gIntWert116 := GetDeviceCaps(Printer.Handle, LOGPIXELSY);

  { The original divides without a guard. That crashes when the machine
    has no usable printer, because HORZRES and LOGPIXELSX are then zero.
    The guard keeps the reconstruction usable and does not change the
    result on a machine with a printer. }
  if gIntWert113 <> 0 then
    gIntWert117 := gIntWert114 div gIntWert113
  else
    gIntWert117 := 0;
  if gIntWert115 <> 0 then
    gIntWert118 := gIntWert116 div gIntWert115
  else
    gIntWert118 := 0;

  { The chart is drawn on the canvas of the paint box. }
  gObjWert11 := pntGrafik.Canvas;

  { The form is scaled to the size of the main form. The two globals
    gIntWert152 and gIntWert153 hold the screen dimensions of the
    main form at the time of the last scaling - TForm1.FormCreate stores
    Screen.Height and Screen.Width in them. They are only valid once the
    main form has been created, so the scaling is skipped while they are
    still zero; the original would divide by zero in that case. }
  Scaled := True;
  if (gIntWert152 <> 0) and (gIntWert153 <> 0) then
    if (Screen.Height <> gIntWert152) or (Screen.Width <> gIntWert153) then
    begin
      { The height is scaled to the client height of the main form, the
        remaining space is taken from the top of the form. }
      Height := (Screen.Height * Form1.ClientHeight) div gIntWert152 +
                Form1.Top - ClientHeight;
      Width := (Screen.Width * Form1.ClientWidth) div gIntWert153 +
               Form1.Left - ClientWidth;
      ScaleBy(gIntWert153, Screen.Width);
    end;

  gIntWert112 := 0;
end;

// 005CB41C
procedure TForm11.sbtFertigClick(Sender: TObject);
begin
  { "Fertig" - the chart window is closed. }
  Close;
end;

// 005CB428
procedure TForm11.sbtDruckenClick(Sender: TObject);
var
  Grafik: TMetafile;
  GrafikCanvas: TMetafileCanvas;
  AlterCanvas: TCanvas;
  AlterModus: string;
begin
  if DruckvorschauForm.Visible then
    raise Exception.Create('Die Druckvorschau ist bereits geoeffnet.');
  AlterCanvas := gObjWert11;
  AlterModus := gModus;
  Grafik := TMetafile.Create;
  try
    Grafik.Width := 32760;
    Grafik.Height := 32760;
    GrafikCanvas := TMetafileCanvas.Create(Grafik, 0);
    try
      gObjWert11 := GrafikCanvas;
      zeichnen(GrafikCanvas, True);
    finally
      gObjWert11 := AlterCanvas;
      GrafikCanvas.Free;
    end;
    DruckvorschauForm.BereiteGrafikVorschauVor(Grafik, Caption);
    DruckvorschauForm.ShowModal;
  finally
    Grafik.Free;
    gObjWert11 := AlterCanvas;
    gModus := AlterModus;
    pntGrafik.Invalidate;
  end;
end;

// 005CB488
procedure TForm11.btnJahreVerlaengernClick(Sender: TObject);
begin
  { "um 5 Jahre verlangern" - the counter of the displayed generations is
    increased and the chart is drawn again. }
  Inc(gIntWert112);
  pntGrafik.Invalidate;
end;

procedure TForm11.BindeDaten(APersonen, APersonen6, AEhen, AEhen2: TDataSet);
begin
  FPersonen := APersonen;
  FPersonen6 := APersonen6;
  FEhen := AEhen;
  FEhen2 := AEhen2;
end;

// 005CB49C
procedure TForm11.FormActivate(Sender: TObject);
begin
  if FPersonen = nil then
    BindeDaten(DataModule2.PersonenDataSet, DataModule2.Personen6DataSet,
      DataModule2.EhenDataSet, DataModule2.Ehen2DataSet);
  { The generation counter is reset when the window is opened. }
  gIntWert112 := 0;
end;

{ Die X-Koordinate eines Jahres. Das Original rechnet
  (Jahr - Minimum) * Massstab mit fild/fmul/@ROUND, addiert 14 und
  den als Integer gelesenen Single-Slot gNumWert112 als 64-Bit-Wert
  (005C71D2..005C71FA und die zahlreichen Wiederholungen). }
function fgrX(AYear, AMinimum: Integer; AScale: Double): Int64;
begin
  Result := TForm11ViewModel.JahrX(AYear, AMinimum,
    Trunc(gNumWert112), AScale);
end;

{ Der pixel-Koordinatenpunkt einer Jahreszahl: X = Round(x*Skala),
  Y = AY +/- Round(Offset*Skala). 005C7200..005C722A (MoveTo,
  Offset oberhalb) bzw. 005C7275..005C729F (LineTo, unterhalb). }
procedure fgrPoint(AYear, AMinimum: Integer; AScale: Double;
  AY: Integer; AOffset: Single; AAbove: Boolean; var X, Y: Integer);
begin
  X := Round(fgrX(AYear, AMinimum, AScale) * gNumWert11);
  Y := TForm11ViewModel.PunktY(AY, AOffset, AAbove, gNumWert11);
end;

{ Textausgabe einer Personen-Zeile. Das Original wiederholt den
  Block 005C732E..005C73A2 (bzw. 005C7436..005C74AA, 005C750C..005C7580)
  mit dem konstanten Offset 5 (5C958C). }
procedure fgrTextOut(const AText, AYear: AnsiString;
  AMinimum: Integer; AScale: Double; AY: Integer);
var
  px, py: Integer;
begin
  fgrPoint(StrToInt(AYear), AMinimum, AScale, AY, 5, False, px, py);
  gObjWert11.TextOut(px, py, AText);
end;

{ Verbindungslinie zu einem Jahrespunkt: die X-Koordinate ist
  fgrX (inkl. +14 und gNumWert112), die Y-Koordinate liegt AOffset
  ueber bzw. unter der Personenlinie AY (005C7D78/005C7E9C/005C7FD3). }
procedure fgrLineToAt(AYear, AMinimum: Integer; AScale: Double;
  AY: Integer; AOffset: Single; AAbove: Boolean);
var
  X, Y: Integer;
begin
  fgrPoint(AYear, AMinimum, AScale, AY, AOffset, AAbove, X, Y);
  gObjWert11.LineTo(X, Y);
end;

procedure fgrMoveToAt(AYear, AMinimum: Integer; AScale: Double;
  AY: Integer; AOffset: Single; AAbove: Boolean);
var
  X, Y: Integer;
begin
  fgrPoint(AYear, AMinimum, AScale, AY, AOffset, AAbove, X, Y);
  gObjWert11.MoveTo(X, Y);
end;

{ '...' an Stelle eines fehlenden Ehe-Eintrags: wie fgrX, aber mit
  +19 statt +14 und 7 Pixel oberhalb der Linie (005C8153..005C81CE,
  Konstante 5C95B8 = 7). }
procedure fgrDots(const AYear: AnsiString; AMinimum: Integer;
  AScale: Double; AY: Integer);
var
  X, Y: Integer;
begin
  X := Round((Round((StrToInt(AYear) - AMinimum) * AScale) + 19 +
    Trunc(gNumWert112)) * gNumWert11);
  Y := AY - Round(7 * gNumWert11);
  gObjWert11.TextOut(X, Y, '...');
end;

{ Der rote senkrechte Strich mit der Beschriftung 'ooS ' (Sajahr,
  005C83B5..005C8556) bzw. 'ooK ' (Hjahr, 005C8A92..005C8C33): 10
  Pixel ueber der Linie beginnen, auf AY enden, Text 15 Pixel
  ueber AY und 5 Pixel rechts vom Jahrespunkt. }
procedure fgrMarriageMark(const AYear, APrefix: AnsiString;
  AMinimum: Integer; AScale: Double; AY: Integer);
var
  X, Y: Integer;
begin
  gObjWert11.Pen.Color := $FF;
  fgrMoveToAt(StrToInt(AYear), AMinimum, AScale, AY, 10, True);  //005C843D
  fgrLineToAt(StrToInt(AYear), AMinimum, AScale, AY, 0, False);  //005C84A5
  X := Round((Round((StrToInt(AYear) - AMinimum) * AScale) + 14 +
    5 + Trunc(gNumWert112)) * gNumWert11);                  //005C850E
  Y := AY - Round(15 * gNumWert11);                           //005C854E
  gObjWert11.TextOut(X, Y, APrefix + AYear);                  //005C8556
  gObjWert11.Pen.Color := $FF0000;                            //005C8568
end;

{ Die gestrichelte Verbindung vom Ehe-Jahr zu Geburt/Sterben der
  Person (005C859E..005C8A5C und 005C8C4A..005C9134). Zwei
  sich ausschliessende Faelle: keine Geburts-/Taufdaten -> vom
  Ehe-Jahr zum Sterbe- oder Beginnjahr; Sterbe-/Beginnjahr leer
  -> vom Geburts- oder Taufjahr zum Ehe-Jahr. }
procedure fgrMarriageLine(APersonen6: TDataSet; const AYear: AnsiString;
  AMinimum: Integer; AScale: Double; AY: Integer);
var
  geburtsJahr, taufJahr, sterbeJahr, bestattungsJahr: AnsiString;
begin
  geburtsJahr := Trim(APersonen6.FieldByName('Gebjahr').AsString);
  taufJahr := Trim(APersonen6.FieldByName('Taufjahr').AsString);
  sterbeJahr := Trim(APersonen6.FieldByName('Stjahr').AsString);
  bestattungsJahr := Trim(APersonen6.FieldByName('Begjahr').AsString);
  if (geburtsJahr = '') and (taufJahr = '') then
  begin
    if (sterbeJahr <> '') or (bestattungsJahr <> '') then
    begin
      fgrMoveToAt(StrToInt(AYear), AMinimum, AScale, AY, 0, False);
      gObjWert11.Pen.Style := psDashDot;  //dl=3 (005C869F/005C8D7C)
      if sterbeJahr <> '' then
        fgrLineToAt(StrToInt(sterbeJahr), AMinimum, AScale, AY, 0, False)
      else
        fgrLineToAt(StrToInt(bestattungsJahr), AMinimum, AScale, AY, 0, False);
      gObjWert11.Pen.Style := psSolid;     //xor edx,edx (005C87DD)
    end;
  end
  else if (sterbeJahr = '') and (bestattungsJahr = '') then
  begin
    //005C8941/005C901E: das Original testet ein weiteres Mal das
    //Begjahr (8D8), das hier bereits leer ist - toter Test;
    //der MoveTo nimmt Gebjahr bzw. Taufjahr.
    if geburtsJahr <> '' then
      fgrMoveToAt(StrToInt(geburtsJahr), AMinimum, AScale, AY, 0, False)
    else
      fgrMoveToAt(StrToInt(taufJahr), AMinimum, AScale, AY, 0, False);
    gObjWert11.Pen.Style := psDashDot;     //dl=3 (005C89E0)
    fgrLineToAt(StrToInt(AYear), AMinimum, AScale, AY, 0, False);
    gObjWert11.Pen.Style := psSolid;       //xor edx,edx (005C8A57)
  end;
end;

// 005C7068
procedure TForm11.Fgr(ANummer, AMinimum: Integer; AScale: Double;
  AFlag, AY, AMax: Integer);
var
  praefixText, ausgabeText: AnsiString;           //[ebp-8]/[ebp-10]..[-80]
  px, py: Integer;                   //Pixel-Koordinaten
  gefundenesJahr: AnsiString;             //Gebjahr als Text
  vm: TForm11ViewModel;                   //ViewModel der Grafik
begin
  if FPersonen = nil then
    BindeDaten(DataModule2.PersonenDataSet, DataModule2.Personen6DataSet,
      DataModule2.EhenDataSet, DataModule2.Ehen2DataSet);
  { (005C7068) Rekursive Zeichnung einer Person in der Familien-Grafik.
    ANummer (EDX) ist die Person, AMinimum (ECX) das Startjahr, AScale
    (qword [ebp+8]) der Massstab, AFlag ([ebp+10]) kennzeichnet
    nichteheliche Verbindungen, AY ([ebp+14]) die Y-Linie und AMax
    ([ebp+18]) die obere Jahresgrenze. }
  //005C706B-005C7097: 88 verwaltete Slots [ebp-4]..[ebp-224],
  //Self nach EDI (spaeter nicht benutzt), ANummer nach [ebp-4],
  //AY nach ESI, DataModule2 nach EBX; SEH-Frame (Handler 5C94F6).
  try
    //005C709A-005C7116: Filter wie in geschachtelt1Click, wenn
    //gJahresFilter > 1; zusaetzlich DBText-Farbe $FFFF.
    if gJahresFilter > 1 then
    begin
      vm := TForm11ViewModel.Create(gJahresFilter);
      try
        FPersonen6.Filter := vm.FilterText;         //005C70DA/005C70EC
      finally
        vm.Free;
      end;
      FPersonen6.Filtered := True;                 //005C70FE
      Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;                        //005C7116 (+7B4)
    end;
    //005C711B-005C7136: optionaler Praefix fuer uneheliche Kinder.
    praefixText := '';                                           //005C711E
    if AFlag = 1 then
      praefixText := 'nichtehelich: ';                            //005C7131
    //005C7136-005C7171: Indizes zuruecksetzen und an den Anfang.
    DataModule2.Sortiere(FPersonen6, soStandard);                    //005C7140
    FPersonen6.First;                              //005C714D
    DataModule2.Sortiere(FEhen2, soEheName);                 //005C715F ([ebx+0A4])
    FEhen2.First;                             //005C716C
    //005C7171-005C718F: Person suchen; nicht gefunden -> codeseitig
    //zum Abschluss (005C832E).
    //005C718F: nicht gefunden -> 005C832E (spaeterer Zweig, Teil 2).
    if DataModule2.Suche(FPersonen6, [ANummer]) then          //005C7188
    begin
      //005C7195-005C71B4: Geburtsjahr der Person (89C).
      gefundenesJahr := Trim(FPersonen6.FieldByName('Gebjahr').AsString); //005C71B0 (nur Test)
      if gefundenesJahr <> '' then
      begin
        //005C71BA-005C729F: der StrToInt bekommt den ROhen Feldwert
        //(die 005C71BA liest das Feld erneut), nicht das getrimmte
        //Ergebnis - deshalb hier AsString direkt verwenden.
        gefundenesJahr := FPersonen6.FieldByName('Gebjahr').AsString;     //005C71C7
        //Von (Jahr-Minimum)*Skala + 14 + Offset eine senkrechte
        //Linie mit drei Pixel Abstand ober-/unterhalb.
        fgrPoint(StrToInt(gefundenesJahr), AMinimum, AScale, AY, 3, True, px, py); //005C722A
        gObjWert11.MoveTo(px, py);
        fgrPoint(StrToInt(gefundenesJahr), AMinimum, AScale, AY, 3, False, px, py); //005C729F
        gObjWert11.LineTo(px, py);
      //005C72A4-005C73A7: mit Sterbejahr (8C4) wird die Zeile
      //'Name Vorname (Geb - Gest)' (@LStrCatN 9) bei Offset 5
      //unterhalb der Linie ausgegeben.
      gefundenesJahr := FPersonen6.FieldByName('Gebjahr').AsString;
      if Trim(FPersonen6.FieldByName('Stjahr').AsString) <> '' then
      begin
        ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
          FPersonen6.FieldByName('Vornamen').AsString + ' (' + gefundenesJahr +
          ' - ' + FPersonen6.FieldByName('Stjahr').AsString + ')';    //005C7329 (@LStrCatN 9)
        fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);    //005C73A2
      end
      //005C73AC-005C74AF: ohne Sterbe-, aber mit Beginnjahr (8D8)
      //dieselbe Zeile mit dem Beginnjahr als zweitem Datum.
      else if Trim(FPersonen6.FieldByName('Begjahr').AsString) <> '' then
      begin
        ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
          FPersonen6.FieldByName('Vornamen').AsString + ' (' + gefundenesJahr +
          ' - ' + FPersonen6.FieldByName('Begjahr').AsString + ')'; //005C7431 (@LStrCatN 9)
        fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);    //005C74AA
      end
      //005C74B4-005C7580: ohne beide Jahre nur '(Geb - )'
      //(@LStrCatN 7, Konstante 5C9598 = '- )').
      else
      begin
        ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
          FPersonen6.FieldByName('Vornamen').AsString + ' (' + gefundenesJahr +
          ' - )';                                             //005C7507 (@LStrCatN 7)
        fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);    //005C7580
      end;
      //005C7585-005C75E7: Ankerpunkt auf der Jahreslinie fuer die
      //spateren Verbindungslinien (MoveTo ohne Y-Offset).
      px := Round(fgrX(StrToInt(gefundenesJahr), AMinimum, AScale) * gNumWert11);
      gObjWert11.MoveTo(px, AY);
      end
    //005C75EC-005C7AD8: kein Geburtsjahr, aber Taufjahr (8AC) -
    //gleiche Senkrechte und Textzeilen, nur mit Taufdaten.
    else if Trim(FPersonen6.FieldByName('Taufjahr').AsString) <> '' then
    begin
      gefundenesJahr := FPersonen6.FieldByName('Taufjahr').AsString;      //005C7636
      fgrPoint(StrToInt(gefundenesJahr), AMinimum, AScale, AY, 3, True, px, py); //005C7693
      gObjWert11.MoveTo(px, py);
      fgrPoint(StrToInt(gefundenesJahr), AMinimum, AScale, AY, 3, False, px, py); //005C770E
      gObjWert11.LineTo(px, py);
      if Trim(FPersonen6.FieldByName('Stjahr').AsString) <> '' then
      begin
        ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
          FPersonen6.FieldByName('Vornamen').AsString + ' (' + gefundenesJahr +
          ' - ' + FPersonen6.FieldByName('Stjahr').AsString + ')';    //005C77B9 (@LStrCatN 9)
        fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);    //005C783B
      end
      else if Trim(FPersonen6.FieldByName('Begjahr').AsString) <> '' then
      begin
        ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
          FPersonen6.FieldByName('Vornamen').AsString + ' (' + gefundenesJahr +
          ' - ' + FPersonen6.FieldByName('Begjahr').AsString + ')'; //005C78EB (@LStrCatN 9)
        fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);    //005C796D
      end
      else
      begin
        //005C7977-005C7A66: '(Tauf - )' mit @LStrCatN(8),
        //Konstante 5C9598 = '- )'.
        ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
          FPersonen6.FieldByName('Vornamen').AsString + ' (' + gefundenesJahr +
          ' - )';                                             //005C79E4 (@LStrCatN 8)
        fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);    //005C7A66
      end;
      //005C7A6B-005C7ACE: Ankerpunkt der Tauf-Linie.
      px := Round(fgrX(StrToInt(gefundenesJahr), AMinimum, AScale) * gNumWert11);
      gObjWert11.MoveTo(px, AY);
    end
    //005C7AD8-005C7BAD: weder Geburt noch Taufe, aber ein
    //gemerkter Vergleichsjahr-Wert in gStrWert11 -> nur Name,
    //TextPosition an dessen Jahr.
    else if Trim(gStrWert11) <> '' then
    begin
      gefundenesJahr := gStrWert11;                             //005C7AE3
      ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
        FPersonen6.FieldByName('Vornamen').AsString;                  //005C7B3A (@LStrCatN 4)
      fgrTextOut(ausgabeText, gefundenesJahr, AMinimum, AScale, AY);      //005C7BA8
    end
    //005C7BB2-005C7C3D: ganz ohne Jahr steht der Name am
    //globalen Offset gNumWert112 + 14 (als Integer gelesen).
    else
    begin
      ausgabeText := praefixText + FPersonen6.FieldByName('Name').AsString + ' ' +
        FPersonen6.FieldByName('Vornamen').AsString;                  //005C7BF7 (@LStrCatN 4)
      px := Round((Trunc(gNumWert112) + 14) * gNumWert11); //005C7C2B
      py := AY + Round(5 * gNumWert11);                    //005C7C0F
      gObjWert11.TextOut(px, py, ausgabeText);                    //005C7C38
    end;
    //005C7C3D-005C807D: die Verbindungslinien zum Sterbe- bzw.
    //Beginnjahr. Der Original-Kaskaden-Test (005C7C68/005C7C95/
    //005C7CC6) laeuft auf: (Stjahr<>'') und (Gebjahr<>'' oder
    //Taufjahr<>''), sonst Begjahr<>'', sonst nur der Sonderfall
    //Geburt/Taufe mit 'Lebt=j' und '...' (siehe unten).
    if (Trim(FPersonen6.FieldByName('Stjahr').AsString) <> '') and
       ((Trim(FPersonen6.FieldByName('Gebjahr').AsString) <> '') or
        (Trim(FPersonen6.FieldByName('Taufjahr').AsString) <> '')) then
    begin
      //005C7D78: Linie auf AY am Sterbejahr.
      fgrLineToAt(StrToInt(FPersonen6.FieldByName('Stjahr').AsString),
        AMinimum, AScale, AY, 0, False);
      //005C7E9C: MoveTo drei Pixel ueber AY.
      fgrMoveToAt(StrToInt(FPersonen6.FieldByName('Stjahr').AsString),
        AMinimum, AScale, AY, 3, True);
      //005C7FD3: LineTo drei Pixel unter AY; danach geht es direkt
      //zu 005C832E (Pen.Color-Pruefung).
      fgrLineToAt(StrToInt(FPersonen6.FieldByName('Stjahr').AsString),
        AMinimum, AScale, AY, 3, False);
    end
    else if Trim(FPersonen6.FieldByName('Begjahr').AsString) <> '' then
    begin
      //005C7E01/005C7F38/005C8073: dieselben drei Linien am
      //Beginnjahr (8D8), wenn kein Sterbejahr vorhanden ist.
      fgrLineToAt(StrToInt(FPersonen6.FieldByName('Begjahr').AsString),
        AMinimum, AScale, AY, 0, False);
      fgrMoveToAt(StrToInt(FPersonen6.FieldByName('Begjahr').AsString),
        AMinimum, AScale, AY, 3, True);
      fgrLineToAt(StrToInt(FPersonen6.FieldByName('Begjahr').AsString),
        AMinimum, AScale, AY, 3, False);
    end
    //005C807D-005C832E: mit Geburts- (89C) oder Taufjahr (8AC),
    //wenn keine der obigen Linien gezogen wurde.
    else if Trim(FPersonen6.FieldByName('Gebjahr').AsString) <> '' then
    begin
      //005C80AE/005C80C1: 'Lebt' (8F4) = 'j' -> Linie zum
      //obersten Jahr AMax ([ebp+18]) auf der Personenlinie.
      if FPersonen6.FieldByName('Lebt').AsString = 'j' then
        fgrLineToAt(AMax, AMinimum, AScale, AY, 0, False)  //005C811B
      else
      begin
        //005C8125/005C8146: FindKey in Table10 ('nm') mit der
        //Personennummer (874); bei Treffer kein '...'.
        if not DataModule2.Suche(FEhen2, [FPersonen6.FieldByName('Nummer').AsInteger]) then
          fgrDots(FPersonen6.FieldByName('Gebjahr').AsString,
            AMinimum, AScale, AY);                          //005C81CE
      end;
    end
    else if Trim(FPersonen6.FieldByName('Taufjahr').AsString) <> '' then
    begin
      //005C8209/005C822C: identischer Sonderfall mit Taufjahr.
      if FPersonen6.FieldByName('Lebt').AsString = 'j' then
        fgrLineToAt(AMax, AMinimum, AScale, AY, 0, False)  //005C8276
      else
      begin
        if not DataModule2.Suche(FEhen2, [FPersonen6.FieldByName('Nummer').AsInteger]) then
          fgrDots(FPersonen6.FieldByName('Taufjahr').AsString,
            AMinimum, AScale, AY);                          //005C8329
      end;
    end;
    //005C832E-005C8384: nur zeichnen, wenn der Stift weder schwarz
    //(0) noch rot ($FF) ist, und wenn die Person in Table10 ('nm')
    //einen Eintrag hat. Die Schleife 005C91B1 laeuft ueber alle
    //Eintraege mit derselben Nummer (3B4).
    if (gObjWert11.Pen.Color <> 0) and
       (gObjWert11.Pen.Color <> $FF) and
       DataModule2.Suche(FEhen2, [ANummer]) then
    begin
      while FEhen2.FieldByName('Nummer').AsInteger = ANummer do
      begin
        //005C8384-005C8A5C: Eheschliessung (Sajahr, 3D8).
        if Trim(FEhen2.FieldByName('Sajahr').AsString) <> '' then
        begin
          fgrMarriageMark(FEhen2.FieldByName('Sajahr').AsString,
            'ooS ', AMinimum, AScale, AY);                        //005C8556
          fgrMarriageLine(FPersonen6, FEhen2.FieldByName('Sajahr').AsString,
            AMinimum, AScale, AY);                                //005C8A5C
        end
        //005C8A61-005C9139: Trauung (Hjahr, 3C4) - identische
        //Zeichnung mit 'ooK ' statt 'ooS '.
        else if Trim(FEhen2.FieldByName('Hjahr').AsString) <> '' then
        begin
          fgrMarriageMark(FEhen2.FieldByName('Hjahr').AsString,
            'ooK ', AMinimum, AScale, AY);                        //005C8C33
          fgrMarriageLine(FPersonen6, FEhen2.FieldByName('Hjahr').AsString,
            AMinimum, AScale, AY);                                //005C9134
        end;
        //005C9139-005C91B1: nach einem gezeichneten Ehe-Eintrag
        //(Sajahr oder Hjahr) wird die Schleife verlassen, sonst
        //naechster satz und Pruefung auf EOF.
        if (Trim(FEhen2.FieldByName('Sajahr').AsString) <> '') or
           (Trim(FEhen2.FieldByName('Hjahr').AsString) <> '') then
          Break;                                                  //005C9164/9191
        FEhen2.Next;                                 //005C919B
        if FEhen2.Eof then
          Break;                                                  //005C91AF
      end;
    end;
    //005C91C7-005C94AE: zweiter Durchlauf, genau dann wenn der
    //Stift schwarz ist (Color=0, test/jne -> 005C94AE). Hier
    //werden nur die roten Senkrechten ohne 'ooS'/'ooK'-Text und
    //ohne gestrichelte Verbindung gezeichnet.
    if (gObjWert11.Pen.Color = 0) and
       DataModule2.Suche(FEhen2, [ANummer]) then
    begin
      while FEhen2.FieldByName('Nummer').AsInteger = ANummer do
      begin
        if Trim(FEhen2.FieldByName('Sajahr').AsString) <> '' then
        begin
          gObjWert11.Pen.Color := $FF;                         //005C9243
          fgrMoveToAt(StrToInt(FEhen2.FieldByName('Sajahr').AsString),
            AMinimum, AScale, AY, 10, True);                      //005C92BE
          fgrLineToAt(StrToInt(FEhen2.FieldByName('Sajahr').AsString),
            AMinimum, AScale, AY, 0, False);                      //005C9326
          gObjWert11.Pen.Color := $FF0000;                     //005C9338
        end
        else if Trim(FEhen2.FieldByName('Hjahr').AsString) <> '' then
        begin
          gObjWert11.Pen.Color := $FF;                         //005C9380
          fgrMoveToAt(StrToInt(FEhen2.FieldByName('Hjahr').AsString),
            AMinimum, AScale, AY, 10, True);                      //005C93FB
          fgrLineToAt(StrToInt(FEhen2.FieldByName('Hjahr').AsString),
            AMinimum, AScale, AY, 0, False);                      //005C9463
          gObjWert11.Pen.Color := $FF0000;                     //005C9475
        end;
        FEhen2.Next;                                 //005C9482
        if FEhen2.Eof then
          Break;                                                  //005C9496
      end;
    end;
  end;
  finally
    //005C94AE-005C9503: Frame-Abbau. Der Finally-Koerper
    //005C94BB-005C94F5 raeumt nur verwaltete Slots
    //(@LStrArrayClr([ebp-2C4],64) / ([ebp-134],42) /
    //([ebp-28],3) / ([ebp-14],4)) - keine sichtbare Wirkung,
    //daher gemaess KONVENTION leerer finally. Handler 005C94F6
    //-> @HandleFinally, Resume 005C94FB -> 005C94BB,
    //Epilog 005C94FD-005C9503 (ret 14 = 6 Argumente).
  end;
end;

// 005C95E4
procedure TForm11.zeichnen(ACanvas: TCanvas; ADruck: Boolean);
var
  scaleX: Double;                    //[ebp-18]/[ebp-14] Double (fmul qword)
  yearEnd, minimum: Integer;         //[ebp-10]/[ebp-0C]
  y, e, aktuellesJahr, spaltenIndex: Integer;       //EDI / [ebp-28] / temporaere Zaehler
  partnerNummer, kindNummer: Integer;
  titelText, geburtsText, sterbeText: AnsiString; //[ebp-1C]/[ebp-20]/[ebp-24]
  ausgabeText: AnsiString;                  //[ebp-3C]/[ebp-40]/... Temp-Strings
  jahrAchse: Integer;                       //ESI (Jahresachse)
begin
  if FPersonen = nil then
    BindeDaten(DataModule2.PersonenDataSet, DataModule2.Personen6DataSet,
      DataModule2.EhenDataSet, DataModule2.Ehen2DataSet);
  { (005C95E4) Zeichnet die Familien-Grafik in den uebergebenen Canvas -
    derselbe Code wird fuer pntGrafik und den Drucker verwendet. Der
    Massstab haengt davon ab, ob gedruckt wird; die Jahre kommen aus
    Table1 (Person), Table9 (Sterbe-/Beginnjahr) und den beiden
    StringGrids von Form1. }
  //005C95E7-005C9607: mov ecx,41 = 65 -> 131 Slots [ebp-4]..[ebp-208],
  //push ebx/esi/edi; ACanvas (EDX) nach [ebp-8], Self nach [ebp-4].
  //SEH-Frame (push 5CB199), Handler 5CB199 -> @HandleFinally.
  try
    //005C960A-005C9614: Form11.Caption := 'Familien-Grafik' (5CB1B0).
    Form11.Caption := 'Familien-Grafik';
    //005C9619-005C9639: das Original setzt nur das UNTERE DWord des
    //Double-Slots 2536898 auf 0 (005C961B), das obere DWord steht bei
    //005C9621 auf 3FF00000 - der Double ist damit 1.0, nicht 0.0.
    //Nur beim Drucken wird der vollstaendige Double neu berechnet.
    //gIntWert11 := 1, gNumWert113 := 30 (1E), gNumWert112 := 0.
    gNumWert11 := 1;
    gIntWert11 := 1;
    gNumWert113 := 30;
    gNumWert112 := 0;
    ACanvas.Pen.Width := 1;                            //005C9647
    //005C964C-005C96A3: nur beim Drucken anderer Massstab (200 = 0C8).
    if ADruck or (Printer.Canvas = ACanvas) then
    begin
      //Original liest den Single-Slot [25368A0] hier als Integer
      //(add edx,edx) - an dieser Stelle ist er immer 0.
      e := gIntWert114 - 200 - 2 * Trunc(gNumWert112); //005C9663
      gNumWert11 := e / Self.Width;                 //005C967D
      gNumWert113 := 40;                             //005C9684 (28)
      gNumWert112 := 40;                             //005C968E (28)
      ACanvas.Pen.Width := 2;                          //005C96A3
    end;
    if not ADruck and (ACanvas = pntGrafik.Canvas) then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := pntGrafik.Color;
      ACanvas.FillRect(pntGrafik.ClientRect);
    end;
    //005C96E6-005C972B: roter Stift, dnnen Strich, Arial 10 fett.
    ACanvas.Pen.Color := $FF0000;                      //005C96F1
    //005C96FC: xor edx,edx -> TPenStyle 0 = psSolid (nicht psClear).
    ACanvas.Pen.Style := psSolid;                      //005C96FE
    ACanvas.Brush.Style := bsSolid;                    //005C970B
    ACanvas.Font.Name := 'Arial';                      //005C971B (5CB1C8)
    ACanvas.Font.Size := 10;                           //005C972B
    ACanvas.Font.Style := [fsBold];                    //005C973C (Byte 01 @5CB1D0)
    y := Round(gNumWert113 * gNumWert11) + 5;    //005C9754 -> EDI
    //005C9757-005C98E4: Ueberschrift 'Familien-Grafik zu <Name> <Vorname>'
    //mit optionalem Rufnamen und Hausnamen (@LStrCatN 4 bzw. 3).
    titelText := 'Familien-Grafik zu ' +                  //005C97E7 (5CB1DC)
              FPersonen.FieldByName('Name').AsString + ' ' +  //005C976E (540)
              FPersonen.FieldByName('Vornamen').AsString;     //005C978B (544)
    //005C97BE: [550] ist Table1Beruf (nicht Rufname [600]) - der
    //Originalcode haengt den Beruf an die Ueberschrift.
    if Trim(FPersonen.FieldByName('Beruf').AsString) <> '' then  //005C97BE (550)
      titelText := titelText + ', ' + FPersonen.FieldByName('Beruf').AsString; //005C97EC
    if Trim(FPersonen.FieldByName('Hausname').AsString) <> '' then //005C9815 (5C8)
      titelText := titelText + ', ' + FPersonen.FieldByName('Hausname').AsString; //005C983F
    ACanvas.TextOut(Round((gNumWert112 + 20) * gNumWert11), y,
                    titelText);                           //005C9868
    ACanvas.Font.Size := 8;                            //005C9878
    ACanvas.Font.Style := [];                          //005C9889 (Byte 00 @5CB208)
    //005C988E-005C98CC: Y-Position der Jahresachse; beim Drucken wird
    //y selbst skaliert, sonst um (gNumWert113 + 2) verschoben.
    if ADruck or (Printer.Canvas = ACanvas) then
      y := Round(y * gNumWert11)                    //005C98AE
    else
      y := Round((y + gNumWert113 + 2) * gNumWert11); //005C98CC
    //005C98CE-005C99BE: Geburtsjahr (55C, sonst Taufjahr 56C) und
    //Sterbejahr (8C4, sonst Beginnjahr 8D8) der aktuellen Person.
    if Trim(FPersonen.FieldByName('Gebjahr').AsString) <> '' then //005C98EE
      geburtsText := Trim(FPersonen.FieldByName('Gebjahr').AsString) //005C9906
    else
      geburtsText := Trim(FPersonen.FieldByName('Taufjahr').AsString); //005C9943
    if Trim(FPersonen6.FieldByName('Stjahr').AsString) <> '' then //005C996A
      sterbeText := Trim(FPersonen6.FieldByName('Stjahr').AsString)  //005C997E
    else
      sterbeText := Trim(FPersonen6.FieldByName('Begjahr').AsString); //005C99BB
    //005C99BE-005C9B38: Grid 1 - die letzten 4 Zeichen der Spalten 4
    //und 3 erweitern Sterbe-/Geburtsjahr (nur wenn Sr. 3 nicht leer).
    spaltenIndex := 0;
    while Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(spaltenIndex, partnerNummer) do
    begin
      if RightStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[4, spaltenIndex], 4) > sterbeText then
        sterbeText := RightStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[4, spaltenIndex], 4); //005C9A32
      if (RightStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[3, spaltenIndex], 4) < geburtsText) and
         (Trim(RightStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[3, spaltenIndex], 4)) <> '') then
        geburtsText := RightStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[3, spaltenIndex], 4); //005C9AFA
      Inc(spaltenIndex);                                         //005C9AFF
    end;
    //005C9B3E-005C9CC4: Grid 2 (Form1 [374]) - identische Pruefung.
    spaltenIndex := 0;
    while Form1.KinderZustand.Sprungdaten.Nummer(spaltenIndex, kindNummer) do
    begin
      if RightStr(Form1.BearbeitenFrame.grdKinder.Cells[4, spaltenIndex], 4) > sterbeText then
        sterbeText := RightStr(Form1.BearbeitenFrame.grdKinder.Cells[4, spaltenIndex], 4); //005C9BBE
      if (RightStr(Form1.BearbeitenFrame.grdKinder.Cells[3, spaltenIndex], 4) < geburtsText) and
         (Trim(RightStr(Form1.BearbeitenFrame.grdKinder.Cells[3, spaltenIndex], 4)) <> '') then
        geburtsText := RightStr(Form1.BearbeitenFrame.grdKinder.Cells[3, spaltenIndex], 4); //005C9C86
      Inc(spaltenIndex);                                         //005C9C8B
    end;
    //005C9CCA-005C9CF5: ohne Geburtsjahr keine Darstellung (Original
    //springt direkt in den Frame-Abbau 005CB141).
    if (Trim(geburtsText) = '') then
    begin
      ShowMessage('Mangels Daten keine Darstellung m' + #246 + 'glich.'); //005C9CE6
      Form11.Close;                                     //005C9CF0
    end
    else
    begin
      //005C9CFA-005C9DD1: oberes Jahr der Achse. Bei 'j' in
      //Table9Lebt (8F4) oder fehlendem Sterbejahr wird das aktuelle
      //Jahr bzw. Geburtsjahr + 100 genommen, sonst auf das naechste
      //Jahrzehnt gerundet. gIntWert112 steuert eine 5-Jahres-Erweiterung.
      if (sterbeText <= '2000') and (Trim(sterbeText) = '') then
      begin
        if FPersonen6.FieldByName('Lebt').AsString = 'j' then   //005C9D59 (5CB258)
          yearEnd := StrToInt(Copy(DateToStr(Now), 7, 4)) //005C9D99
        else
          yearEnd := StrToInt(geburtsText) + 100;            //005C9DA5 (64)
      end
      else
        yearEnd := Round(((StrToInt(sterbeText) + 10) div 10) * 10); //005C9DD1
      aktuellesJahr := StrToInt(Copy(DateToStr(Now), 7, 4));  //005C9E12
      if aktuellesJahr >= gIntWert112 * 5 + yearEnd then    //005C9E20
        Inc(yearEnd, gIntWert112 * 5)                 //005C9E2A
      else
        gIntWert112 := 0;                             //005C9E31
      //005C9E36-005C9E56: unteres Jahr auf Jahrzehnt abrunden.
      minimum := Round((StrToInt(geburtsText) div 10) * 10); //005C9E56
      scaleX := (Self.Width - 41) / (yearEnd - minimum); //005C9E85 (/004)
      //005C9E80-005C9EC0: Grundlinie der Jahresachse.
      ACanvas.MoveTo(Round((gNumWert112 + 20) * gNumWert11),
                     y);                                //005C9EA0
      ACanvas.LineTo(Round((gNumWert112 + 14 +
                    (yearEnd - minimum) * scaleX) * gNumWert11),
                     y);                                //005C9EF5
      //005C9F02-005CA07A: alle 10 Jahre ein Strich mit Jahreszahl.
      jahrAchse := minimum;
      while jahrAchse <= yearEnd do
      begin
        if (jahrAchse mod 10) = 0 then
        begin
          ACanvas.MoveTo(Round((gNumWert112 + 14 +
                        (jahrAchse - minimum) * scaleX) * gNumWert11),
                        y - Round(3 * gNumWert11));  //005C9F7F (5CB25C=3)
          ACanvas.LineTo(Round((gNumWert112 + 14 +
                        (jahrAchse - minimum) * scaleX) * gNumWert11),
                        y + Round(3 * gNumWert11));  //005C9FE6
          ACanvas.TextOut(Round((gNumWert112 + 14 +
                        (jahrAchse - minimum) * scaleX) * gNumWert11 -
                        15 * gNumWert11),             //005CA064 (5CB264=15)
                        y + Round(5 * gNumWert11),   //005CA010 (5CB260=5)
                        IntToStr(jahrAchse));                   //005CA06F
        end;
        Inc(jahrAchse);                                        //005CA074
      end;
      //005CA07C-005CA0E1: Stift schwarz, Y verschieben, erste Fgr-Aufruf
      //(Parameter: Nummer, minimum, scaleX, 0, y, yearEnd).
      ACanvas.Pen.Color := 0;                           //005CA084
      y := y + Round(gNumWert113 * gNumWert11);    //005CA0A1
      ACanvas.Font.Style := [fsBold];                   //005CA0B0
      Fgr(FPersonen.FieldByName('Nummer').AsInteger, minimum, scaleX, 0, y,
          yearEnd);                                     //005CA0DC
      ACanvas.Font.Style := [];                         //005CA0ED
      ACanvas.Pen.Color := $FF0000;                     //005CA0FD
      //005CA102-005CA1D4: Ehepartner aus Grid 2 - jedes Paar mit
      //leerer Spalte 5 bekommt eine eigene Fgr-Zeile (flag = 1).
      spaltenIndex := 0;
      while Form1.KinderZustand.Sprungdaten.Nummer(spaltenIndex, kindNummer) do
      begin
        if Trim(Form1.BearbeitenFrame.grdKinder.Cells[5, spaltenIndex]) = '' then
        begin
          y := y + Round(gNumWert113 * gNumWert11); //005CA154
          Fgr(kindNummer, minimum,
              scaleX, 1, y, yearEnd);                    //005CA196
        end;
        Inc(spaltenIndex);                                        //005CA19B
      end;
      //005CA1DA-005CAE65: Hauptloop ueber Grid 1 - eine Fgr-Zeile
      //pro Person, dann die Ehe-Verbindungen aus Table5.
      spaltenIndex := 0;
      while Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(spaltenIndex, partnerNummer) do
      begin
        ACanvas.Pen.Color := $FF;                         //005CA1EC
        y := y + Round((gNumWert113 + 10) * gNumWert11); //005CA218
        ACanvas.Font.Style := [fsBold];                  //005CA226
        Fgr(partnerNummer, minimum,
            scaleX, 0, y, yearEnd);                      //005CA26B
        ACanvas.Font.Style := [];                        //005CA27C
        //005CA281-005CAD40: Table5 [80] von vorn; nur Saetze mit
        //Epnum [414] = aktueller Personennummer zeichnen eine
        //Verbindungslinie und eine Jahreszahl.
        FEhen.First;                        //005CA28E
        while not FEhen.EOF do
        begin
          gStrWert11 := '';                           //005CA29D
          jahrAchse := partnerNummer; //005CA2CD (ESI)
          if FEhen.FieldByName('Epnum').AsInteger = jahrAchse then  //005CA2E3
          begin
            //005CA2E9-005CA803: Sajahr [434] vorhanden -> Linie von
            //Jahreszahl -10 bis Grundlinie, Text mit den ersten drei
            //Zeichen aus Grid-Spalte 5.
            if Trim(FEhen.FieldByName('Sajahr').AsString) <> '' then
            begin
              gStrWert11 := FEhen.FieldByName('Sajahr').AsString; //005CA342
              ACanvas.MoveTo(Round((gNumWert112 + 14 +
                    (StrToInt(gStrWert11) - minimum) * scaleX) *
                    gNumWert11),
                    y - Round(10 * gNumWert11));       //005CA3CA (5CB268=10)
              ACanvas.LineTo(Round((gNumWert112 + 14 +
                    (StrToInt(gStrWert11) - minimum) * scaleX) *
                    gNumWert11), y);                   //005CA43F
              ausgabeText := LeftStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[5, spaltenIndex], 3) +
                      ' ' + FEhen.FieldByName('Sajahr').AsString; //005CA4AE (@LStrCatN 3)
              ACanvas.TextOut(Round((gNumWert112 + 19 +
                    (StrToInt(FEhen.FieldByName('Sajahr').AsString) -
                     minimum) * scaleX) * gNumWert11),
                    y - Round(15 * gNumWert11), ausgabeText); //005CA543
              ACanvas.Pen.Style := psSolid;              //005CA7F9
            end
            else
            begin
              //005CA803-005CAD18: kein Sajahr -> Hjahr [420].
              if Trim(FEhen.FieldByName('Hjahr').AsString) <> '' then
              begin
                gStrWert11 := FEhen.FieldByName('Hjahr').AsString; //005CA85C
                ACanvas.MoveTo(Round((gNumWert112 + 14 +
                      (StrToInt(gStrWert11) - minimum) * scaleX) *
                      gNumWert11),
                      y - Round(10 * gNumWert11));       //005CA8E4
                ACanvas.LineTo(Round((gNumWert112 + 14 +
                      (StrToInt(gStrWert11) - minimum) * scaleX) *
                      gNumWert11), y);                   //005CA959
                ausgabeText := LeftStr(Form1.BearbeitenFrame.grdVerbindungen.Cells[5, spaltenIndex], 3) +
                        ' ' + FEhen.FieldByName('Hjahr').AsString; //005CA9C8
                ACanvas.TextOut(Round((gNumWert112 + 19 +
                      (StrToInt(FEhen.FieldByName('Hjahr').AsString) -
                       minimum) * scaleX) * gNumWert11),
                      y - Round(15 * gNumWert11), ausgabeText); //005CAA5D
                ACanvas.Pen.Style := psSolid;               //005CAD13
              end;
            end;
          end;
          FEhen.Next;                       //005CAD27
        end;
        //005CAD5C-005CAE65: roemische Generation aus Grid 2 - nur
        //Eintraege, deren Spalte 5 mit roem(spaltenIndex+1) uebereinstimmt,
        //bekommen eine weitere Fgr-Zeile (flag = 0).
        ACanvas.Pen.Color := $FF0000;                      //005CAD67
        jahrAchse := 0;
        while Form1.KinderZustand.Sprungdaten.Nummer(jahrAchse, kindNummer) do
        begin
          RoemischeZahl(spaltenIndex + 1, ausgabeText);                     //005CAE09
          if Trim(Form1.BearbeitenFrame.grdKinder.Cells[5, jahrAchse]) = ausgabeText then
          begin
            y := y + Round(gNumWert113 * gNumWert11); //005CADE1
            Fgr(kindNummer,
                minimum, scaleX, 0, y, yearEnd);           //005CAE21
          end;
          Inc(jahrAchse);                                         //005CAE26
        end;
        Inc(spaltenIndex);                                          //005CAE65
      end;
      //005CAEA4-005CB11E: nur beim Drucken - zusaetzliche Grundlinie,
      //Jahresstriche und ein Rahmen um den gezeichneten Bereich.
      if ADruck or (Printer.Canvas = ACanvas) then
      begin
        //Original: shl eax,2 auf den Single-Slot (Integer-Arithmetik).
        y := y + 4 * Trunc(gNumWert113);                 //005CAEBF
        ACanvas.MoveTo(Round((gNumWert112 + 20) * gNumWert11),
                       y);                                 //005CAEE1
        ACanvas.LineTo(Round((gNumWert112 + 14 +
                      (yearEnd - minimum) * scaleX) * gNumWert11),
                      y);                                  //005CAF36
        jahrAchse := minimum;
        while jahrAchse <= yearEnd do
        begin
          if (jahrAchse mod 10) = 0 then
          begin
            ACanvas.MoveTo(Round((gNumWert112 + 14 +
                          (jahrAchse - minimum) * scaleX) * gNumWert11),
                          y - Round(3 * gNumWert11));    //005CAFC0
            ACanvas.LineTo(Round((gNumWert112 + 14 +
                          (jahrAchse - minimum) * scaleX) * gNumWert11),
                          y + Round(3 * gNumWert11));    //005CB027
            ACanvas.TextOut(Round((gNumWert112 + 14 +
                          (jahrAchse - minimum) * scaleX) * gNumWert11 -
                          15 * gNumWert11),
                          y + Round(5 * gNumWert11),
                          IntToStr(jahrAchse));                    //005CB0B0
          end;
          Inc(jahrAchse);                                         //005CB0B5
        end;
        ACanvas.Pen.Color := 0;                            //005CB0C5
        //005CB0CA-005CB119: Rectangle(X1,Y1,X2,Y2) - X1 ist der
        //skalierte Nullpunkt, Y1 nur die skalierte Schrittweite,
        //X2 die Formbreite + 19 und Y2 die unskalierte Unterkante.
        ACanvas.Rectangle(Round(gNumWert112 * gNumWert11),
                          Round(gNumWert113 * gNumWert11),
                          Round((Self.Width + 19) * gNumWert11),
                          y + 4 * Trunc(gNumWert113));   //005CB119
      end;
      //005CB11E-005CB13A: pntGrafik.Height := Round(50*scale) + y
      //(5CB26C = 50:Single) - die Zeichenflaeche waechst mit dem Baum.
      if not ADruck then
        pntGrafik.Height := Round(50 * gNumWert11) + y;   //005CB131
    end;
  finally
    //005CB141-005CB1A6: Frame abbauen (xor eax / 3x pop /
    //mov fs:[eax],edx), Resume-Push 5CB1A0. Der Finally-Koerper
    //005CB14E-005CB193 raeumt nur verwaltete Slots:
    //@LStrArrayClr([ebp-208],43), ([ebp-0F0],20),
    //@LStrClr([ebp-6C]), @LStrClr([ebp-70]),
    //@LStrArrayClr([ebp-68],12), @LStrArrayClr([ebp-24],3) -
    //reines SEH-Aufraeumen, kommentarbewehrter leerer finally
    //(KONVENTION). Handler 5CB199 -> @HandleFinally,
    //Rueckweg 5CB19E -> 005CB14E, Epilog 005CB1A0-005CB1A6.
  end;
end;

end.
