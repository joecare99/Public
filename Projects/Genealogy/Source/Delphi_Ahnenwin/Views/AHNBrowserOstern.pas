unit AHNBrowserOstern;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNBrowserOstern (formerly Unit10) - TForm10, the browser that shows the computed Easter date.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit10.pas and the original resource
  Source\Projects_AhnenWin\Form10.dfm.

  The form shows the result of the Easter calculation in a web browser. The
  buttons of the browser control are driven through ExecWB:

    OLECMDID_SAVEAS    = 4   (save the page)
    OLECMDID_PRINTPREVIEW = 6 (print preview)

  The year can be changed with the two arrow buttons and in the edit field;
  the allowed range is 1582 .. 2499.

  Method addresses (original binary):
    0055A124  BitBtn1Click       (print preview)
    0055A138  BitBtn2Click       (save the page)
    0055A160  SpeedButton1Click  (Fertig)
    0055A1AC  SpeedButton2Click  (print preview)
    0055A1C0  SpeedButton3Click  (save the page)
    0055A1D4  SpeedButton4Click  (the style sheet generator)
    0055A4B8  SpeedButton5Click
    0055A4C8  Browser            (still open)
    0055A54C  rechnen            (the Easter calculation, still open)
    0055AEF8  FormShow
    0055B000  Edit1Change
    0055B0E4  Button2Click       (previous year)
    0055B1CC  Button1Click       (next year)
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, SHDocVw, Dialogs, Forms,
  Controls, Graphics, Windows, Variants, ComObj;

type
  TForm10 = class(TForm)
  public
    procedure BereiteNamenstageVor;
    procedure BereiteFamilienblattHTMLVor;
  published
    wbBrowser: TWebBrowser; //2F0
    panSteuerung: TPanel; //2F4
    dlgDrucken: TPrintDialog; //2F8
    dlgSpeichern: TSaveDialog; //2FC
    sbtFertig: TSpeedButton; //300
    sbtDrucken: TSpeedButton; //304
    sbtZurueck: TSpeedButton; //308
    sbtVor: TSpeedButton; //30C
    dlgSchrift: TFontDialog; //310
    dlgOeffnen: TOpenDialog; //314
    sbtAlle: TSpeedButton; //318
    edtURL: TEdit; //31C
    btnZurueck: TButton; //320
    btnVor: TButton; //324
    procedure Browser(AUrl: AnsiString); //0055A4C8
    procedure rechnen(AJahr: AnsiString); //0055A54C
    procedure FormShow(Sender: TObject); //0055AEF8
    procedure btnVorClick(Sender: TObject); //0055B1CC
    procedure btnZurueckClick(Sender: TObject); //0055B0E4
    procedure edtURLChange(Sender: TObject); //0055B000
    procedure sbtAlleClick(Sender: TObject); //0055A4B8
    procedure sbtFertigClick(Sender: TObject); //0055A160
    procedure BitBtn2Click(Sender: TObject); //0055A138
    procedure BitBtn1Click(Sender: TObject); //0055A124
    procedure sbtVorClick(Sender: TObject); //0055A1D4
    procedure sbtZurueckClick(Sender: TObject); //0055A1C0
    procedure sbtDruckenClick(Sender: TObject); //0055A1AC
  end;

var
  Form10: TForm10;

implementation

uses
  AHNGlobals, AHNHelpers, AHNViewModel, AHNBrowserOsternVM, AHNHauptfenster,
  AHNFamilienblattBilder, AHNProgrammAusgabe, AHNDatenmodul;

{$R ..\Forms\BrowserOstern.DFM}

procedure TForm10.BereiteNamenstageVor;
begin
  Caption := 'Christliche Namenstage';
  edtURL.Visible := False;
  btnZurueck.Visible := False;
  btnVor.Visible := False;
  sbtZurueck.Visible := False;
  sbtVor.Visible := False;
  sbtAlle.Visible := False;
end;

procedure TForm10.BereiteFamilienblattHTMLVor;
begin
  edtURL.Visible := False;                          //005F554A (31C)
  btnVor.Visible := False;                          //005F555E (324)
  btnZurueck.Visible := False;                      //005F5572 (320)
  sbtZurueck.Visible := True;                       //005F5586 (308)
  sbtVor.Visible := True;                           //005F559A (30C)
  sbtAlle.Visible := False;                         //005F55AE (318)
end;

// 0055A124
procedure TForm10.BitBtn1Click(Sender: TObject);
begin
  { The print preview of the browser is shown. }
  wbBrowser.ExecWB(OLECMDID_PRINTPREVIEW, 0);
end;

// 0055A138
procedure TForm10.BitBtn2Click(Sender: TObject);
begin
  { The page is saved. The file name is asked for first. }
  if dlgSpeichern.Execute then
    wbBrowser.ExecWB(OLECMDID_SAVEAS, 0);
end;

// 0055A160
procedure TForm10.sbtFertigClick(Sender: TObject);
begin
  { "Fertig" - the browser window is closed and restored to its normal
    size. When the main form is in the "large" mode, the colour of its
    status area is reset. }
  Close;
  Width := 800;
  Height := 600;
  if gJahresFilter > 1 then
    Form1.BearbeitenFrame.dbtNummer.Color := clYellow;
end;

// 0055A1AC
procedure TForm10.sbtDruckenClick(Sender: TObject);
begin
  { The print preview of the browser is shown. }
  wbBrowser.ExecWB(OLECMDID_PRINTPREVIEW, 0);
end;

// 0055A1C0
procedure TForm10.sbtZurueckClick(Sender: TObject);
begin
  { The page is saved. }
  wbBrowser.ExecWB(OLECMDID_SAVEAS, 0);
end;

// 0055A1D4
procedure TForm10.sbtVorClick(Sender: TObject);
var
  StyleFile, CorrFile: TextFile;
  Line, FontName, FontSize: string;
  HasFamily, HasSize: Boolean;
begin
  { The style sheet of the page is regenerated from the chosen font. The
    original file "style.css" is read, the rules for the font family and
    the font size are replaced, and the result is written back - first into
    a temporary file "corr.css", which then replaces "style.css". }
  if dlgSchrift.Execute then
  begin
    HasFamily := False;
    HasSize := False;

    FontName := Trim(dlgSchrift.Font.Name);
    if Length(FontName) > 0 then
      Font.Name := FontName;

    if dlgSchrift.Font.Size > 0 then
    begin
      FontSize := IntToStr(dlgSchrift.Font.Size);
      Font.Size := dlgSchrift.Font.Size;
    end;

    { B3.4: the style sheet is user data in the data directory, not a file
      in the process working directory or the read-only installation. }
    AssignFile(StyleFile, gDatenPfad + 'style.css');
    Reset(StyleFile);
    AssignFile(CorrFile, gDatenPfad + 'corr.css');
    Rewrite(CorrFile);
    while not Eof(StyleFile) do
    begin
      ReadLn(StyleFile, Line);
      if (not HasFamily) and (Pos('font-family', Line) > 0) then
      begin
        Line := 'font-family: ' + FontName + ';';
        HasFamily := True;
      end;
      if (not HasSize) and (Pos('font-size', Line) > 0) then
      begin
        Line := 'font-size: ' + FontSize + 'pt;';
        HasSize := True;
      end;
      WriteLn(CorrFile, Line);
    end;
    CloseFile(StyleFile);
    CloseFile(CorrFile);
    SysUtils.DeleteFile(gDatenPfad + 'style.css');
    SysUtils.RenameFile(gDatenPfad + 'corr.css', gDatenPfad + 'style.css');
  end;
  wbBrowser.Refresh;
end;

// 0055A4B8
procedure TForm10.sbtAlleClick(Sender: TObject);
begin
  { The list of the person is shown. }
  Form32.BindeDaten(DataModule2.AusgabeZeilenDataSet);
  Form32.Show;
end;

// 0055AEF8
procedure TForm10.FormShow(Sender: TObject);
var
  Year, Month, Day: Word;
begin
  { For the Easter calculation the window is enlarged and the year is set
    to the current one; the calculation is then started. }
  if gModus = 'Oster' then
  begin
    edtURL.Visible := True;
    btnVor.Visible := True;
    btnZurueck.Visible := True;
    Width := 425;
    Height := 680;
    Refresh;
    DecodeDate(Now, Year, Month, Day);
    edtURL.Text := IntToStr(Year);
    rechnen(IntToStr(Year));
  end;
end;

// 0055B000
procedure TForm10.edtURLChange(Sender: TObject);
begin
  { The year was typed in. Only years between 1581 and 2500 are accepted. }
  if (Trim(edtURL.Text) > '1581') and (Trim(edtURL.Text) < '2501') then
    rechnen(Trim(edtURL.Text));
end;

// 0055B0E4
procedure TForm10.btnZurueckClick(Sender: TObject);
begin
  { The "<" button shows the previous year. The earliest year is 1582. }
  if Trim(edtURL.Text) > '1582' then
    edtURL.Text := IntToStr(StrToInt(edtURL.Text) - 1);
  edtURL.Refresh;
end;

// 0055B1CC
procedure TForm10.btnVorClick(Sender: TObject);
begin
  { The ">" button shows the next year. The latest year is 2500. }
  if Trim(edtURL.Text) < '2500' then
    edtURL.Text := IntToStr(StrToInt(edtURL.Text) + 1);
  edtURL.Refresh;
end;

// 0055A4C8
procedure TForm10.Browser(AUrl: AnsiString);
var
  WideUrl: WideString;   // ebp-8
begin
  { The address is handed to the web browser. The three EmptyParam pushes
    of the listing are the Flags, the target frame name and the post data
    of TWebBrowser.Navigate. }
  WideUrl := AUrl;
  wbBrowser.Navigate(WideUrl, EmptyParam, EmptyParam, EmptyParam, EmptyParam);
end;

// 0055A54C
procedure TForm10.rechnen(AJahr: AnsiString);
var
  Datei: TextFile;             // ebp-1FC
  Jahr: string;                // ebp-2C - the copy of the parameter
  N: Integer;                  // ebx - the year as a number
  Tag: Double;                 // ebp-28 - the day that is walked over the Sundays
begin
  { The browser part of the window is hidden while the file is written. }
  sbtAlle.Visible := False;

  { B3.4: the generated XML is shown from gDatenPfad (see Browser call at
    the end), so it must be written to the same directory. }
  AssignFile(Datei, gDatenPfad + 'ostern.xml');
  Rewrite(Datei);
  WriteLn(Datei, '<?xml version="1.0" encoding="ISO-8859-1"?>');
  WriteLn(Datei, '<?xml-StyleSheet type="text/css" href="style.css" ?>');
  WriteLn(Datei, ProgrammHTMLKommentar);
  WriteLn(Datei, '<tb>');

  Jahr := AJahr;
  { The calculation runs only for the years 1582 .. 2499; everything else
    leads to the message of the original. }
  if (Jahr > '1581') and (Jahr < '2500') then
  begin
    WriteLn(Datei, '<ues>Sonntage vor und nach Ostern ' + Jahr + '</ues>');
    WriteLn(Datei, '<strich></strich>');
    WriteLn(Datei, '<emp15>');

    N := StrToInt(Jahr);

    { The Gauß Easter calculation of the original. The intermediates are
      named after their use in the listing. }
    { Die GauSS-Rechnung steckt jetzt im ViewModel (testbar ohne Form). }
    Tag := TForm10ViewModel.ErsterSonntag(N);

    WriteLn(Datei, '<tbliste>');
    for N := 1 to 18 do
    begin
      { Die 18 Namen kommen jetzt aus dem ViewModel (testbar). Ostern und
        Pfingsten werden im Original mit <uesu> hervorgehoben. }
      if TForm10ViewModel.SonntagsName(N) = 'Ostern' then
        WriteLn(Datei, '<uesu>')
      else if TForm10ViewModel.SonntagsName(N) = 'Pfingsten' then
        WriteLn(Datei, '<uesu>');

      WriteLn(Datei, '<tbl><tab>' + TForm10ViewModel.SonntagsName(N) + '</tab>');
      WriteLn(Datei, '<tab><rb>' + FormatDateTime('dd.mm.yyyy', Tag) + '</rb></tab></tbl>');

      if TForm10ViewModel.SonntagsName(N) = 'Ostern' then
        WriteLn(Datei, '</uesu>')
      else if TForm10ViewModel.SonntagsName(N) = 'Pfingsten' then
        WriteLn(Datei, '</uesu>');

      Tag := Tag + 7.0;
    end;
    WriteLn(Datei, '</tbliste>');
    WriteLn(Datei, '</emp15>');
    WriteLn(Datei, '</tb>');
    CloseFile(Datei);

    Caption := 'Osterberechnung';
    sbtVor.Visible := False;
    sbtAlle.Visible := False;
    { The year field gets the focus and the file is shown in the browser. }
    edtURL.SetFocus;
    Browser(gDatenPfad + 'ostern.xml');
  end
  else
    MessageDlg('Das Jahr mu' + #223 + ' gr' + #246 + #223 + 'er als 1581 sein.',
               mtInformation, [mbOK], 0);
end;

end.
