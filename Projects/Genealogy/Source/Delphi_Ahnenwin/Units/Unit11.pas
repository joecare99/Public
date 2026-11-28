unit Unit11;

{-------------------------------------------------------------------------------
  Unit11 - TForm11, the family chart of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit11.pas and the original resource
  Source\Projects_AhnenWin\Form11.dfm.

  The chart is drawn into the paint box by the method "zeichnen"; the
  printer output uses the same method with the printer canvas.

  The globals of this unit are the printer metrics that FormCreate reads
  from the device context:

    gvar_025368B0  HORZRES / 10       (pixels per millimetre, horizontal)
    gvar_025368B4  VERTRES            (vertical resolution)
    gvar_025368B8  LOGPIXELSX / 10    (horizontal, second reading)
    gvar_025368BC  LOGPIXELSY         (vertical, device units)
    gvar_025368C0  gvar_025368B4 / gvar_025368B0
    gvar_025368C4  gvar_025368BC / gvar_025368B8

  Method addresses (original binary):
    005C7068  Fgr               (the family graph, still open)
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
  Printers, Dialogs, Windows, StrUtils;

type
  TForm11 = class(TForm)
  published
    Panel1: TPanel; //2F0
    ScrollBox1: TScrollBox; //2F4
    PaintBox1: TPaintBox; //2F8
    PrintDialog1: TPrintDialog; //2FC
    SpeedButton1: TSpeedButton; //300
    SpeedButton2: TSpeedButton; //304
    Button1: TButton; //308
    procedure SpeedButton2Click(Sender: TObject); //005CB428
    procedure SpeedButton1Click(Sender: TObject); //005CB41C
    procedure FormActivate(Sender: TObject); //005CB49C
    procedure Button1Click(Sender: TObject); //005CB488
    procedure Fgr(ANummer, AMinimum: Integer; AScale: Double; AFlag, AY, AMax: Integer); //005C7068
    procedure PaintBox1Paint(Sender: TObject); //005CB270
    procedure zeichnen(ACanvas: TCanvas); //005C95E4
    procedure FormCreate(Sender: TObject); //005CB2A0
  end;

var
  Form11: TForm11;

implementation

uses
  AHNGlobals, Unit1, Unit2;

{$R ..\Forms\Form11.DFM}

// 005CB270
procedure TForm11.PaintBox1Paint(Sender: TObject);
begin
  { While the chart is drawn for the printer, the paint box keeps its own
    background; the listing compares the canvas of the paint box with the
    canvas that is currently being drawn on. }
  if PaintBox1.Canvas = gvar_02536894 then
    PaintBox1.Color := clBtnFace;
  zeichnen(gvar_02536894);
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
  gvar_025368B0 := GetDeviceCaps(Printer.Handle, HORZRES) div 10;
  gvar_025368B4 := GetDeviceCaps(Printer.Handle, VERTRES);
  gvar_025368B8 := GetDeviceCaps(Printer.Handle, LOGPIXELSX) div 10;
  gvar_025368BC := GetDeviceCaps(Printer.Handle, LOGPIXELSY);

  { The original divides without a guard. That crashes when the machine
    has no usable printer, because HORZRES and LOGPIXELSX are then zero.
    The guard keeps the reconstruction usable and does not change the
    result on a machine with a printer. }
  if gvar_025368B0 <> 0 then
    gvar_025368C0 := gvar_025368B4 div gvar_025368B0
  else
    gvar_025368C0 := 0;
  if gvar_025368B8 <> 0 then
    gvar_025368C4 := gvar_025368BC div gvar_025368B8
  else
    gvar_025368C4 := 0;

  { The chart is drawn on the canvas of the paint box. }
  gvar_02536894 := PaintBox1.Canvas;

  { The form is scaled to the size of the main form. The two globals
    gvar_02536BA8 and gvar_02536BAC hold the screen dimensions of the
    main form at the time of the last scaling - TForm1.FormCreate stores
    Screen.Height and Screen.Width in them. They are only valid once the
    main form has been created, so the scaling is skipped while they are
    still zero; the original would divide by zero in that case. }
  Scaled := True;
  if (gvar_02536BA8 <> 0) and (gvar_02536BAC <> 0) then
    if (Screen.Height <> gvar_02536BA8) or (Screen.Width <> gvar_02536BAC) then
    begin
      { The height is scaled to the client height of the main form, the
        remaining space is taken from the top of the form. }
      Height := (Screen.Height * Form1.ClientHeight) div gvar_02536BA8 +
                Form1.Top - ClientHeight;
      Width := (Screen.Width * Form1.ClientWidth) div gvar_02536BAC +
               Form1.Left - ClientWidth;
      ScaleBy(gvar_02536BAC, Screen.Width);
    end;

  gvar_025368A8 := 0;
end;

// 005CB41C
procedure TForm11.SpeedButton1Click(Sender: TObject);
begin
  { "Fertig" - the chart window is closed. }
  Close;
end;

// 005CB428
procedure TForm11.SpeedButton2Click(Sender: TObject);
begin
  { The print button prints the chart on the printer. The chart is drawn
    by the same method that draws it on the screen, only with the canvas
    of the printer instead of the canvas of the paint box. }
  if PrintDialog1.Execute then
  begin
    gvar_02536894 := Printer.Canvas;
    Printer.BeginDoc;
    zeichnen(gvar_02536894);
    Printer.EndDoc;
  end;
  gvar_02536894 := PaintBox1.Canvas;
  PaintBox1.Refresh;
end;

// 005CB488
procedure TForm11.Button1Click(Sender: TObject);
begin
  { "um 5 Jahre verlangern" - the counter of the displayed generations is
    increased and the chart is drawn again. }
  Inc(gvar_025368A8);
  zeichnen(gvar_02536894);
end;

// 005CB49C
procedure TForm11.FormActivate(Sender: TObject);
begin
  { The generation counter is reset when the window is opened. }
  gvar_025368A8 := 0;
end;

// 005C7068
procedure TForm11.Fgr(ANummer, AMinimum: Integer; AScale: Double;
  AFlag, AY, AMax: Integer);
begin
  { TODO: Listing fehlt noch - Originaladresse siehe Deklaration. }
end;

// 005C95E4
procedure TForm11.zeichnen(ACanvas: TCanvas);
var
  scaleX: Double;                    //[ebp-18]/[ebp-14] Double (fmul qword)
  yearEnd, minimum: Integer;         //[ebp-10]/[ebp-0C]
  y, e, curYear, idx: Integer;       //EDI / [ebp-28] / temporaere Zaehler
  sTitle, sBirth, sDeath: AnsiString; //[ebp-1C]/[ebp-20]/[ebp-24]
  sTmp: AnsiString;                  //[ebp-3C]/[ebp-40]/... Temp-Strings
  yr: Integer;                       //ESI (Jahresachse)
begin
  { (005C95E4) Zeichnet die Familien-Grafik in den uebergebenen Canvas -
    derselbe Code wird fuer PaintBox1 und den Drucker verwendet. Der
    Massstab haengt davon ab, ob gedruckt wird; die Jahre kommen aus
    Table1 (Person), Table9 (Sterbe-/Beginnjahr) und den beiden
    StringGrids von Form1. }
  //005C95E7-005C9607: mov ecx,41 = 65 -> 131 Slots [ebp-4]..[ebp-208],
  //push ebx/esi/edi; ACanvas (EDX) nach [ebp-8], Self nach [ebp-4].
  //SEH-Frame (push 5CB199), Handler 5CB199 -> @HandleFinally.
  try
    //005C960A-005C9614: Form11.Caption := 'Familien-Grafik' (5CB1B0).
    Form11.Caption := 'Familien-Grafik';
    //005C9619-005C9639: gvar_02536898 := 0 (Double), gvar_0253689C := 1,
    //gvar_025368A4 := 30 (1E), gvar_025368A0 := 0.
    gvar_02536898 := 0;
    gvar_0253689C := 1;
    gvar_025368A4 := 30;
    gvar_025368A0 := 0;
    ACanvas.Pen.Width := 1;                            //005C9647
    //005C964C-005C96A3: nur beim Drucken anderer Massstab (200 = 0C8).
    if Printer.Canvas = ACanvas then
    begin
      //Original liest den Single-Slot [25368A0] hier als Integer
      //(add edx,edx) - an dieser Stelle ist er immer 0.
      e := gvar_025368B4 - 200 - 2 * Trunc(gvar_025368A0); //005C9663
      gvar_02536898 := e / Self.Width;                 //005C967D
      gvar_025368A4 := 40;                             //005C9684 (28)
      gvar_025368A0 := 40;                             //005C968E (28)
      ACanvas.Pen.Width := 2;                          //005C96A3
    end;
    //005C96A8-005C96E6: Hintergrund der PaintBox mit bsClear leeren.
    ACanvas.Brush.Style := bsClear;                    //005C96B0
    PaintBox1.Canvas.FillRect(Rect(0, 0, Self.Width, Self.Height)); //005C96E1
    //005C96E6-005C972B: roter Stift, dnnen Strich, Arial 10 fett.
    ACanvas.Pen.Color := $FF0000;                      //005C96F1
    ACanvas.Pen.Style := psClear;                      //005C96FE
    ACanvas.Brush.Style := bsSolid;                    //005C970B
    ACanvas.Font.Name := 'Arial';                      //005C971B (5CB1C8)
    ACanvas.Font.Size := 10;                           //005C972B
    ACanvas.Font.Style := [fsBold];                    //005C973C (Byte 01 @5CB1D0)
    y := Round(gvar_025368A4 * gvar_02536898) + 5;    //005C9754 -> EDI
    //005C9757-005C98E4: Ueberschrift 'Familien-Grafik zu <Name> <Vorname>'
    //mit optionalem Rufnamen und Hausnamen (@LStrCatN 4 bzw. 3).
    sTitle := 'Familien-Grafik zu ' +                  //005C97E7 (5CB1DC)
              DataModule2.Table1Name.AsString + ' ' +  //005C976E (540)
              DataModule2.Table1Vornamen.AsString;     //005C978B (544)
    //005C97BE: [550] ist Table1Beruf (nicht Rufname [600]) - der
    //Originalcode haengt den Beruf an die Ueberschrift.
    if Trim(DataModule2.Table1Beruf.AsString) <> '' then  //005C97BE (550)
      sTitle := sTitle + ', ' + DataModule2.Table1Beruf.AsString; //005C97EC
    if Trim(DataModule2.Table1Hausname.AsString) <> '' then //005C9815 (5C8)
      sTitle := sTitle + ', ' + DataModule2.Table1Hausname.AsString; //005C983F
    ACanvas.TextOut(Round((gvar_025368A0 + 20) * gvar_02536898), y,
                    sTitle);                           //005C9868
    ACanvas.Font.Size := 8;                            //005C9878
    ACanvas.Font.Style := [];                          //005C9889 (Byte 00 @5CB208)
    //005C988E-005C98CC: Y-Position der Jahresachse; beim Drucken wird
    //y selbst skaliert, sonst um (gvar_025368A4 + 2) verschoben.
    if Printer.Canvas = ACanvas then
      y := Round(y * gvar_02536898)                    //005C98AE
    else
      y := Round((y + gvar_025368A4 + 2) * gvar_02536898); //005C98CC
    //005C98CE-005C99BE: Geburtsjahr (55C, sonst Taufjahr 56C) und
    //Sterbejahr (8C4, sonst Beginnjahr 8D8) der aktuellen Person.
    if Trim(DataModule2.Table1Gebjahr.AsString) <> '' then //005C98EE
      sBirth := Trim(DataModule2.Table1Gebjahr.AsString) //005C9906
    else
      sBirth := Trim(DataModule2.Table1Taufjahr.AsString); //005C9943
    if Trim(DataModule2.Table9Stjahr.AsString) <> '' then //005C996A
      sDeath := Trim(DataModule2.Table9Stjahr.AsString)  //005C997E
    else
      sDeath := Trim(DataModule2.Table9Begjahr.AsString); //005C99BB
    //005C99BE-005C9B38: Grid 1 - die letzten 4 Zeichen der Spalten 4
    //und 3 erweitern Sterbe-/Geburtsjahr (nur wenn Sr. 3 nicht leer).
    idx := 0;
    while Trim(Form1.StringGrid1.Cells[1, idx]) <> '' do
    begin
      if RightStr(Form1.StringGrid1.Cells[4, idx], 4) > sDeath then
        sDeath := RightStr(Form1.StringGrid1.Cells[4, idx], 4); //005C9A32
      if (RightStr(Form1.StringGrid1.Cells[3, idx], 4) < sBirth) and
         (Trim(RightStr(Form1.StringGrid1.Cells[3, idx], 4)) <> '') then
        sBirth := RightStr(Form1.StringGrid1.Cells[3, idx], 4); //005C9AFA
      Inc(idx);                                         //005C9AFF
    end;
    //005C9B3E-005C9CC4: Grid 2 (Form1 [374]) - identische Pruefung.
    idx := 0;
    while Trim(Form1.StringGrid2.Cells[1, idx]) <> '' do
    begin
      if RightStr(Form1.StringGrid2.Cells[4, idx], 4) > sDeath then
        sDeath := RightStr(Form1.StringGrid2.Cells[4, idx], 4); //005C9BBE
      if (RightStr(Form1.StringGrid2.Cells[3, idx], 4) < sBirth) and
         (Trim(RightStr(Form1.StringGrid2.Cells[3, idx], 4)) <> '') then
        sBirth := RightStr(Form1.StringGrid2.Cells[3, idx], 4); //005C9C86
      Inc(idx);                                         //005C9C8B
    end;
    //005C9CCA-005C9CF5: ohne Geburtsjahr keine Darstellung (Original
    //springt direkt in den Frame-Abbau 005CB141).
    if (Trim(sBirth) = '') then
    begin
      ShowMessage('Mangels Daten keine Darstellung m' + #246 + 'glich.'); //005C9CE6
      Form11.Close;                                     //005C9CF0
    end
    else
    begin
      //005C9CFA-005C9DD1: oberes Jahr der Achse. Bei 'j' in
      //Table9Lebt (8F4) oder fehlendem Sterbejahr wird das aktuelle
      //Jahr bzw. Geburtsjahr + 100 genommen, sonst auf das naechste
      //Jahrzehnt gerundet. gvar_025368A8 steuert eine 5-Jahres-Erweiterung.
      if (sDeath <= '2000') and (Trim(sDeath) = '') then
      begin
        if DataModule2.Table9Lebt.AsString = 'j' then   //005C9D59 (5CB258)
          yearEnd := StrToInt(Copy(DateToStr(Now), 7, 4)) //005C9D99
        else
          yearEnd := StrToInt(sBirth) + 100;            //005C9DA5 (64)
      end
      else
        yearEnd := Round(((StrToInt(sDeath) + 10) div 10) * 10); //005C9DD1
      curYear := StrToInt(Copy(DateToStr(Now), 7, 4));  //005C9E12
      if curYear >= gvar_025368A8 * 5 + yearEnd then    //005C9E20
        Inc(yearEnd, gvar_025368A8 * 5)                 //005C9E2A
      else
        gvar_025368A8 := 0;                             //005C9E31
      //005C9E36-005C9E56: unteres Jahr auf Jahrzehnt abrunden.
      minimum := Round((StrToInt(sBirth) div 10) * 10); //005C9E56
      scaleX := (Self.Width - 41) / (yearEnd - minimum); //005C9E85 (/004)
      //005C9E80-005C9EC0: Grundlinie der Jahresachse.
      ACanvas.MoveTo(Round((gvar_025368A0 + 20) * gvar_02536898),
                     y);                                //005C9EA0
      ACanvas.LineTo(Round((gvar_025368A0 + 14 +
                    (yearEnd - minimum) * scaleX) * gvar_02536898),
                     y);                                //005C9EF5
      //005C9F02-005CA07A: alle 10 Jahre ein Strich mit Jahreszahl.
      yr := minimum;
      while yr <= yearEnd do
      begin
        if (yr mod 10) = 0 then
        begin
          ACanvas.MoveTo(Round((gvar_025368A0 + 14 +
                        (yr - minimum) * scaleX) * gvar_02536898),
                        y - Round(3 * gvar_02536898));  //005C9F7F (5CB25C=3)
          ACanvas.LineTo(Round((gvar_025368A0 + 14 +
                        (yr - minimum) * scaleX) * gvar_02536898),
                        y + Round(3 * gvar_02536898));  //005C9FE6
          ACanvas.TextOut(Round((gvar_025368A0 + 14 +
                        (yr - minimum) * scaleX) * gvar_02536898 -
                        15 * gvar_02536898),             //005CA064 (5CB264=15)
                        y + Round(5 * gvar_02536898),   //005CA010 (5CB260=5)
                        IntToStr(yr));                   //005CA06F
        end;
        Inc(yr);                                        //005CA074
      end;
      //005CA07C-005CA0E1: Stift schwarz, Y verschieben, erste Fgr-Aufruf
      //(Parameter: Nummer, minimum, scaleX, 0, y, yearEnd).
      ACanvas.Pen.Color := 0;                           //005CA084
      y := y + Round(gvar_025368A4 * gvar_02536898);    //005CA0A1
      ACanvas.Font.Style := [fsBold];                   //005CA0B0
      Fgr(DataModule2.Table1Nummer.AsInteger, minimum, scaleX, 0, y,
          yearEnd);                                     //005CA0DC
      ACanvas.Font.Style := [];                         //005CA0ED
      ACanvas.Pen.Color := $FF0000;                     //005CA0FD
      //005CA102-005CA1D4: Ehepartner aus Grid 2 - jedes Paar mit
      //leerer Spalte 5 bekommt eine eigene Fgr-Zeile (flag = 1).
      idx := 0;
      while Trim(Form1.StringGrid2.Cells[1, idx]) <> '' do
      begin
        if Trim(Form1.StringGrid2.Cells[5, idx]) = '' then
        begin
          y := y + Round(gvar_025368A4 * gvar_02536898); //005CA154
          Fgr(StrToInt(Form1.StringGrid2.Cells[1, idx]), minimum,
              scaleX, 1, y, yearEnd);                    //005CA196
        end;
        Inc(idx);                                        //005CA19B
      end;
      //005CA1DA-005CAE65: Hauptloop ueber Grid 1 - eine Fgr-Zeile
      //pro Person, dann die Ehe-Verbindungen aus Table5.
      idx := 0;
      while Trim(Form1.StringGrid1.Cells[1, idx]) <> '' do
      begin
        ACanvas.Pen.Color := $FF;                         //005CA1EC
        y := y + Round((gvar_025368A4 + 10) * gvar_02536898); //005CA218
        ACanvas.Font.Style := [fsBold];                  //005CA226
        Fgr(StrToInt(Form1.StringGrid1.Cells[1, idx]), minimum,
            scaleX, 0, y, yearEnd);                      //005CA26B
        ACanvas.Font.Style := [];                        //005CA27C
        //005CA281-005CAD40: Table5 [80] von vorn; nur Saetze mit
        //Epnum [414] = aktueller Personennummer zeichnen eine
        //Verbindungslinie und eine Jahreszahl.
        DataModule2.Table5.First;                        //005CA28E
        while not DataModule2.Table5.EOF do
        begin
          gvar_025368AC := '';                           //005CA29D
          yr := StrToInt(Form1.StringGrid1.Cells[1, idx]); //005CA2CD (ESI)
          if DataModule2.Table5Epnum.AsInteger = yr then  //005CA2E3
          begin
            //005CA2E9-005CA803: Sajahr [434] vorhanden -> Linie von
            //Jahreszahl -10 bis Grundlinie, Text mit den ersten drei
            //Zeichen aus Grid-Spalte 5.
            if Trim(DataModule2.Table5Sajahr.AsString) <> '' then
            begin
              gvar_025368AC := DataModule2.Table5Sajahr.AsString; //005CA342
              ACanvas.MoveTo(Round((gvar_025368A0 + 14 +
                    (StrToInt(gvar_025368AC) - minimum) * scaleX) *
                    gvar_02536898),
                    y - Round(10 * gvar_02536898));       //005CA3CA (5CB268=10)
              ACanvas.LineTo(Round((gvar_025368A0 + 14 +
                    (StrToInt(gvar_025368AC) - minimum) * scaleX) *
                    gvar_02536898), y);                   //005CA43F
              sTmp := LeftStr(Form1.StringGrid1.Cells[5, idx], 3) +
                      ' ' + DataModule2.Table5Sajahr.AsString; //005CA4AE (@LStrCatN 3)
              ACanvas.TextOut(Round((gvar_025368A0 + 19 +
                    (StrToInt(DataModule2.Table5Sajahr.AsString) -
                     minimum) * scaleX) * gvar_02536898),
                    y - Round(15 * gvar_02536898), sTmp); //005CA543
              ACanvas.Pen.Style := psSolid;              //005CA7F9
            end
            else
            begin
              //005CA803-005CAD18: kein Sajahr -> Hjahr [420].
              if Trim(DataModule2.Table5Hjahr.AsString) <> '' then
              begin
                gvar_025368AC := DataModule2.Table5Hjahr.AsString; //005CA85C
                ACanvas.MoveTo(Round((gvar_025368A0 + 14 +
                      (StrToInt(gvar_025368AC) - minimum) * scaleX) *
                      gvar_02536898),
                      y - Round(10 * gvar_02536898));       //005CA8E4
                ACanvas.LineTo(Round((gvar_025368A0 + 14 +
                      (StrToInt(gvar_025368AC) - minimum) * scaleX) *
                      gvar_02536898), y);                   //005CA959
                sTmp := LeftStr(Form1.StringGrid1.Cells[5, idx], 3) +
                        ' ' + DataModule2.Table5Hjahr.AsString; //005CA9C8
                ACanvas.TextOut(Round((gvar_025368A0 + 19 +
                      (StrToInt(DataModule2.Table5Hjahr.AsString) -
                       minimum) * scaleX) * gvar_02536898),
                      y - Round(15 * gvar_02536898), sTmp); //005CAA5D
                ACanvas.Pen.Style := psSolid;               //005CAD13
              end;
            end;
          end;
          DataModule2.Table5.Next;                       //005CAD27
        end;
        //005CAD5C-005CAE65: roemische Generation aus Grid 2 - nur
        //Eintraege, deren Spalte 5 mit roem(idx+1) uebereinstimmt,
        //bekommen eine weitere Fgr-Zeile (flag = 0).
        ACanvas.Pen.Color := $FF0000;                      //005CAD67
        yr := 0;
        while Trim(Form1.StringGrid2.Cells[1, yr]) <> '' do
        begin
          Form1.roem(idx + 1, sTmp);                       //005CAE09
          if Trim(Form1.StringGrid2.Cells[5, yr]) = sTmp then
          begin
            y := y + Round(gvar_025368A4 * gvar_02536898); //005CADE1
            Fgr(StrToInt(Form1.StringGrid2.Cells[1, yr]),
                minimum, scaleX, 0, y, yearEnd);           //005CAE21
          end;
          Inc(yr);                                         //005CAE26
        end;
        Inc(idx);                                          //005CAE65
      end;
      //005CAEA4-005CB11E: nur beim Drucken - zusaetzliche Grundlinie,
      //Jahresstriche und ein Rahmen um den gezeichneten Bereich.
      if Printer.Canvas = ACanvas then
      begin
        //Original: shl eax,2 auf den Single-Slot (Integer-Arithmetik).
        y := y + 4 * Trunc(gvar_025368A4);                 //005CAEBF
        ACanvas.MoveTo(Round((gvar_025368A0 + 20) * gvar_02536898),
                       y);                                 //005CAEE1
        ACanvas.LineTo(Round((gvar_025368A0 + 14 +
                      (yearEnd - minimum) * scaleX) * gvar_02536898),
                      y);                                  //005CAF36
        yr := minimum;
        while yr <= yearEnd do
        begin
          if (yr mod 10) = 0 then
          begin
            ACanvas.MoveTo(Round((gvar_025368A0 + 14 +
                          (yr - minimum) * scaleX) * gvar_02536898),
                          y - Round(3 * gvar_02536898));    //005CAFC0
            ACanvas.LineTo(Round((gvar_025368A0 + 14 +
                          (yr - minimum) * scaleX) * gvar_02536898),
                          y + Round(3 * gvar_02536898));    //005CB027
            ACanvas.TextOut(Round((gvar_025368A0 + 14 +
                          (yr - minimum) * scaleX) * gvar_02536898 -
                          15 * gvar_02536898),
                          y + Round(5 * gvar_02536898),
                          IntToStr(yr));                    //005CB0B0
          end;
          Inc(yr);                                         //005CB0B5
        end;
        ACanvas.Pen.Color := 0;                            //005CB0C5
        //005CB0CA-005CB119: Rectangle(X1,Y1,X2,Y2) - X1 ist der
        //skalierte Nullpunkt, Y1 nur die skalierte Schrittweite,
        //X2 die Formbreite + 19 und Y2 die unskalierte Unterkante.
        ACanvas.Rectangle(Round(gvar_025368A0 * gvar_02536898),
                          Round(gvar_025368A4 * gvar_02536898),
                          Round((Self.Width + 19) * gvar_02536898),
                          y + 4 * Trunc(gvar_025368A4));   //005CB119
      end;
      //005CB11E-005CB13A: PaintBox1.Height := Round(50*scale) + y
      //(5CB26C = 50:Single) - die Zeichenflaeche waechst mit dem Baum.
      PaintBox1.Height := Round(50 * gvar_02536898) + y;   //005CB131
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
