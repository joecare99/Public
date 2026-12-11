unit AHNGregorianischerKalender;

{-------------------------------------------------------------------------------
  AHNGregorianischerKalender (formerly Unit6) - TForm6, the Gregorian calendar of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit6.pas and the original resource
  Source\Projects_AhnenWin\Form6.dfm.

  The calendar shows the three months of a quarter in three string grids and
  lets the year be changed with the two arrow buttons.

  The year is limited to the range 1581 .. 2499 (the listing compares with
  $62D and $9C3); the Gregorian calendar only starts in 1582, and the
  program supports the year 2499 as the last one.

  Method addresses (original binary):
    005CDACC  FormCreate
    005CDBE0  gridleeren
    005CDC40  Kal            (the calendar computation, still open)
    005CE104  FormShow
    005CE10C  Button1Click    (next year)
    005CE200  Button2Click    (previous year)
    005CE2F4  Edit1Change
    005CE484  BitBtn1Click
    005CE490  FormKeyDown
    005CE4A8  Edit1KeyDown
    005CE4C0  FormActivate
    005CE4C4  FormClose
    005CE4D4  SpeedButton1Click (print)
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Grids, Forms, Controls,
  Dialogs, Windows;

type
  TForm6 = class(TForm)
  published
    Shape1: TShape; //2F0
    StringGrid1: TStringGrid; //2F4
    StringGrid2: TStringGrid; //2F8
    StringGrid3: TStringGrid; //2FC
    Edit1: TEdit; //300
    Button1: TButton; //304
    Button2: TButton; //308
    BitBtn1: TBitBtn; //30C
    Edit2: TEdit; //310
    Edit3: TEdit; //314
    Edit4: TEdit; //318
    Edit5: TEdit; //31C
    Edit6: TEdit; //320
    Edit7: TEdit; //324
    Edit8: TEdit; //328
    Edit9: TEdit; //32C
    Edit10: TEdit; //330
    Edit11: TEdit; //334
    Edit12: TEdit; //338
    Edit13: TEdit; //33C
    SpeedButton1: TSpeedButton; //340
    procedure Edit1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005CE4A8
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005CE490
    procedure BitBtn1Click(Sender: TObject); //005CE484
    procedure SpeedButton1Click(Sender: TObject); //005CE4D4
    procedure FormClose(sender:tobject;var action:tcloseaction); //005CE4C4
    procedure FormActivate(Sender: TObject); //005CE4C0
    procedure Edit1Change(Sender: TObject); //005CE2F4
    procedure Kal; //005CDC40
    procedure gridleeren; //005CDBE0
    procedure FormCreate(Sender: TObject); //005CDACC
    procedure Button2Click(Sender: TObject); //005CE200
    procedure Button1Click(Sender: TObject); //005CE10C
    procedure FormShow(Sender: TObject); //005CE104
  end;

var
  Form6: TForm6;

implementation

uses
  AHNGlobals, AHNHelpers;

{$R ..\Forms\GregorianischerKalender.DFM}

{ The year that is currently shown. }
const
  MIN_YEAR = 1581;   // $62D
  MAX_YEAR = 2499;   // $9C3

{ The wording of the three message boxes of the original is not recoverable:
  the IDR output does not annotate the string constants of the binary. The
  messages below state the same limits as the original. }

// 005CDACC
procedure TForm6.FormCreate(Sender: TObject);
var
  Factor1, Factor2: Double;
begin
  { Original 005CDB00/005CDB05: mov ecx,280 (640); mov edx,320 (800);
    TWinControl.ScaleBy(M, D) therefore scales UP by 800/640 = 1.25 on a
    screen larger than 640 x 480. The former 640/800 inversion made the
    whole calendar form and its grids 20 percent too small. }
  if Screen.Width > 640 then
    if Screen.Height > 480 then
      ScaleBy(800, 640);

  { The row height and the column width of the three month grids are
    computed from the height of the character (18) and the width of the
    character (23) of the standard font, multiplied by the zoom factor.
    The listing stores the two factors as the double values 1.0. }
  Factor1 := 1.0;
  Factor2 := 1.0;
  StringGrid1.DefaultRowHeight := Round(18 * Factor1);
  StringGrid1.DefaultColWidth := Round(23 * Factor2);
  StringGrid2.DefaultRowHeight := Round(18 * Factor1);
  StringGrid2.DefaultColWidth := Round(23 * Factor2);
  StringGrid3.DefaultRowHeight := Round(18 * Factor1);
  StringGrid3.DefaultColWidth := Round(23 * Factor2);
end;

// 005CDBE0
procedure TForm6.gridleeren;
var
  RowIndex, ColIndex: Integer;
begin
  { Clear exactly the visible DFM grid dimensions (28 columns x 7 rows).
    The disassembly's counters address row 7 and skip column 0, which can
    leave stale date cells when changing years. }
  for RowIndex := 0 to StringGrid1.RowCount - 1 do
    for ColIndex := 0 to StringGrid1.ColCount - 1 do
    begin
      StringGrid1.Cells[ColIndex, RowIndex] := '';
      StringGrid2.Cells[ColIndex, RowIndex] := '';
      StringGrid3.Cells[ColIndex, RowIndex] := '';
    end;
end;

// 005CE104
procedure TForm6.FormShow(Sender: TObject);
begin
  { The calendar is calculated when the window is shown. }
  Kal;
end;

// 005CE10C
procedure TForm6.Button1Click(Sender: TObject);
begin
  { The ">" button shows the next year. When the year would exceed the
    upper limit, a message is shown and the year stays. }
  if StrToInt(Edit1.Text) < MAX_YEAR then
  begin
    Edit1.Text := IntToStr(gIntWert6 + 1);
    Kal;
  end
  else
  begin
    Application.MessageBox(PChar('Das Jahr darf hoechstens ' + IntToStr(MAX_YEAR) + ' sein.'),
                           PChar('Gregorianischer Kalender'), MB_OK);
    Edit1.Text := IntToStr(gIntWert6);
  end;
end;

// 005CE200
procedure TForm6.Button2Click(Sender: TObject);
begin
  { The "<" button shows the previous year. When the year would fall below
    the lower limit, a message is shown and the year stays. }
  if StrToInt(Edit1.Text) > MIN_YEAR then
  begin
    Edit1.Text := IntToStr(gIntWert6 - 1);
    Kal;
  end
  else
  begin
    Application.MessageBox(PChar('Das Jahr darf fruehestens ' + IntToStr(MIN_YEAR) + ' sein.'),
                           PChar('Gregorianischer Kalender'), MB_OK);
    Edit1.Text := IntToStr(gIntWert6);
  end;
end;

// 005CE2F4
procedure TForm6.Edit1Change(Sender: TObject);
begin
  { The year was typed in. Only four digits are accepted, and the year has
    to lie between 1581 and 2499; otherwise a message is shown and the
    field is reset to the year that is currently shown. }
  if Length(Edit1.Text) = 4 then
  begin
    if (StrToInt(Edit1.Text) > MIN_YEAR) and (StrToInt(Edit1.Text) < MAX_YEAR + 1) then
      Kal
    else
    begin
      if StrToInt(Edit1.Text) < MIN_YEAR then
        Application.MessageBox(PChar('Das Jahr muss mindestens ' + IntToStr(MIN_YEAR) + ' sein.'),
                               PChar('Gregorianischer Kalender'), MB_OK);
      if StrToInt(Edit1.Text) > MAX_YEAR then
        Application.MessageBox(PChar('Das Jahr darf hoechstens ' + IntToStr(MAX_YEAR) + ' sein.'),
                               PChar('Gregorianischer Kalender'), MB_OK);
      Edit1.Text := IntToStr(gIntWert6);
    end;
  end;
end;

// 005CE484
procedure TForm6.BitBtn1Click(Sender: TObject);
begin
  { The close button closes the calendar. }
  Close;
end;

// 005CE490
procedure TForm6.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  { The escape key closes the calendar. }
  if Key = VK_ESCAPE then
    Close;
end;

// 005CE4A8
procedure TForm6.Edit1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  { The escape key closes the calendar. }
  if Key = VK_ESCAPE then
    Close;
end;

// 005CE4C0
procedure TForm6.FormActivate(Sender: TObject);
begin
  { The listing is empty - the method exists because the DFM binds
    OnActivate. }
end;

// 005CE4C4
procedure TForm6.FormClose(sender:tobject;var action:tcloseaction);
begin
  { The window is minimised when it is closed. }
  WindowState := wsMinimized;
end;

// 005CE4D4
procedure TForm6.SpeedButton1Click(Sender: TObject);
begin
  { The print button hides the controls that must not appear on the print
    out, prints the form and shows them again. }
  Button1.Visible := False;
  Button2.Visible := False;
  BitBtn1.Visible := False;
  SpeedButton1.Visible := False;
  Print;
  Button1.Visible := True;
  Button2.Visible := True;
  BitBtn1.Visible := True;
  SpeedButton1.Visible := True;
end;

// 005CDC40
procedure TForm6.Kal;
var
  Year: Word;      // ebp-2 - the year that is shown
  Month: Word;     // ebp-4
  Day_: Word;      // ebp-6
  Tag: Double;     // ebp-10 - the day that is walked through the year
  Spalte, GridZeile: Integer;
  Wochentage: array[0..6] of string;
begin
  gridleeren;

  { The year: when the field is empty it gets the year of today, otherwise
    the year of the field is taken over into the global variable. }
  DecodeDate(Now, Year, Month, Day_);
  if Edit1.Text = '' then
    Edit1.Text := IntToStr(Year)
  else
    gIntWert6 := StrToInt(Edit1.Text);
  Year := gIntWert6;

  { Weekday labels occupy column zero. Date cells use [week column, weekday
    row], matching the original TStringGrid.SetCells argument order. }
  Wochentage[0] := 'So'; Wochentage[1] := 'Mo'; Wochentage[2] := 'Di';
  Wochentage[3] := 'Mi'; Wochentage[4] := 'Do'; Wochentage[5] := 'Fr';
  Wochentage[6] := 'Sa';
  for Spalte := 0 to 6 do
  begin
    StringGrid1.Cells[0, Spalte] := Wochentage[Spalte];
    StringGrid2.Cells[0, Spalte] := Wochentage[Spalte];
    StringGrid3.Cells[0, Spalte] := Wochentage[Spalte];
  end;

  { Begin at January 1st (the original sets Month to 1 at 005CDEEA).
    Each grid has 28 horizontal week columns and seven weekday rows; the
    original counters reset to column 1 at each four-month grid boundary. }
  Tag := StrToDate('01.01.' + IntToStr(gIntWert6));
  Year := gIntWert6;
  Month := 1;

  { Grid 1 - January to April. The loop runs while the month is smaller
    than 5; the inner break leaves when the month is greater than 4. }
  while Month < 5 do
  begin
    DecodeDate(Tag, Year, Month, Day_);
    if Month > 4 then
      Break;
    GregorianKalenderPosition(Year, Month, Day_, Spalte, GridZeile);
    StringGrid1.Cells[Spalte, GridZeile] := IntToStr(Day_);
    Tag := Tag + 1.0;
  end;

  { Grid 2 - May to August. The outer loop runs while the month lies
    between 5 and 8 (the listing compares with 4 and 9); the inner break
    leaves when the month is greater than 8. }
  while (Month > 4) and (Month < 9) do
  begin
    DecodeDate(Tag, Year, Month, Day_);
    if Month > 8 then
      Break;
    GregorianKalenderPosition(Year, Month, Day_, Spalte, GridZeile);
    StringGrid2.Cells[Spalte, GridZeile] := IntToStr(Day_);
    Tag := Tag + 1.0;
  end;

  { Grid 3 - September to December. The loop runs while the month is
    greater than 8; the inner break also leaves at the month 1, which is
    the wrap of the year. }
  while Month > 8 do
  begin
    DecodeDate(Tag, Year, Month, Day_);
    //005CDFFF: cmp [ebp-4],1; je - der Jahreswechsel bricht die Schleife
    //unabhaengig von der vorherigen Monatspruefung ab.
    if Month = 1 then
      Break;
    GregorianKalenderPosition(Year, Month, Day_, Spalte, GridZeile);
    StringGrid3.Cells[Spalte, GridZeile] := IntToStr(Day_);
    Tag := Tag + 1.0;
  end;
end;

end.
