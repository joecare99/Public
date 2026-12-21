unit TestBild;

{-------------------------------------------------------------------------------
  TestBild - DUnit cases for the picture service and the picture preparation
  of the display ViewModel (B4.3).

  All cases use a fresh throw-away directory below TEMP. No form, no BDE,
  no productive data and no user-chosen import/export folder is touched.
  The historical file-name peculiarities (Chr(61) on insert, the 'z' reset
  on search, JPG before BMP) are covered explicitly.
-------------------------------------------------------------------------------}

interface

uses
  TestFramework, SysUtils, Classes, Windows, Graphics, JPEG,
  AHNBildService, AHNAnzeigeVM;

type
  TBildTests = class(TTestCase)
  private
    FVerzeichnis: string;
    FOrdner: string;
    procedure ErzeugeDatei(const AName: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestOrdnerUndDateiName;
    procedure TestSucheErstesJpg;
    procedure TestSucheSpringtZumNaechsten;
    procedure TestSucheKeinJpgLaesstKandidat;
    procedure TestSucheAbAktuellemZeichen;
    procedure TestSucheBmpNachJpg;
    procedure TestFreierBuchstabeHistorisch;
    procedure TestFreierBuchstabeOhneDateien;
    procedure TestArchivName;
    procedure TestLoescheBild;
    procedure TestListeDateienOhneVerzeichniswechsel;
    procedure TestBilderUebernehmen;
    procedure TestEinzelBmpUebernehmen;
    procedure TestBildArtVorrangJpg;
    procedure TestBildArtNurBmp;
    procedure TestVmBildVorhanden;
    procedure TestVmBildFehlt;
    procedure TestVmMehrereBilder;
  end;

implementation

procedure TBildTests.SetUp;
begin
  inherited;
  FVerzeichnis := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHNWin_Bilder_' + IntToStr(GetTickCount) + '\';
  FOrdner := FVerzeichnis + 'bilder\';
  if not ForceDirectories(FOrdner) then
    raise Exception.Create('Kann Testordner nicht anlegen: ' + FOrdner);
end;

procedure TBildTests.TearDown;
var
  S: TSearchRec;
begin
  if SysUtils.FindFirst(FOrdner + '*.*', faAnyFile, S) = 0 then
  begin
    repeat
      if (S.Name <> '.') and (S.Name <> '..') then
        SysUtils.DeleteFile(FOrdner + S.Name);
    until SysUtils.FindNext(S) <> 0;
    SysUtils.FindClose(S);
  end;
  RemoveDir(FOrdner);
  RemoveDir(FVerzeichnis);
  inherited;
end;

procedure TBildTests.ErzeugeDatei(const AName: string);
var
  S: TFileStream;
begin
  S := TFileStream.Create(FOrdner + AName, fmCreate);
  try
    { Eine leere Datei genuegt: geprueft wird nur der Name. }
  finally
    S.Free;
  end;
end;

procedure TBildTests.TestOrdnerUndDateiName;
begin
  CheckEquals(FOrdner, TBildService.BildOrdner(FVerzeichnis));
  CheckEquals(FOrdner + 'b7a.jpg',
    TBildService.BildDatei(FVerzeichnis, 7, 'a', '.jpg'));
end;

procedure TBildTests.TestSucheErstesJpg;
var
  idx: Integer;
begin
  ErzeugeDatei('b7a.jpg');
  ErzeugeDatei('b7c.jpg');
  idx := Ord('a');
  CheckEquals(FOrdner + 'b7a.jpg',
    TBildService.FindeBild(FVerzeichnis, 7, idx, '.jpg'));
  CheckEquals(Ord('a'), idx);
end;

procedure TBildTests.TestSucheSpringtZumNaechsten;
var
  idx: Integer;
begin
  ErzeugeDatei('b7c.jpg');
  idx := Ord('a');
  CheckEquals(FOrdner + 'b7c.jpg',
    TBildService.FindeBild(FVerzeichnis, 7, idx, '.jpg'));
  CheckEquals(Ord('c'), idx);
end;

procedure TBildTests.TestSucheKeinJpgLaesstKandidat;
var
  idx: Integer;
begin
  idx := Ord('a');
  CheckEquals(FOrdner + 'b7y.jpg',
    TBildService.FindeBild(FVerzeichnis, 7, idx, '.jpg'));
  CheckEquals(Ord('a'), idx, 'nach z wird der Zaehler zurueckgesetzt');
end;

procedure TBildTests.TestSucheAbAktuellemZeichen;
var
  idx: Integer;
begin
  ErzeugeDatei('b7e.jpg');
  idx := Ord('d');
  CheckEquals(FOrdner + 'b7e.jpg',
    TBildService.FindeBild(FVerzeichnis, 7, idx, '.jpg'));
  CheckEquals(Ord('e'), idx);
end;

procedure TBildTests.TestSucheBmpNachJpg;
var
  idx: Integer;
  jpg, bmp: string;
begin
  ErzeugeDatei('b7c.jpg');
  ErzeugeDatei('b7e.bmp');
  idx := Ord('a');
  jpg := TBildService.FindeBild(FVerzeichnis, 7, idx, '.jpg');
  CheckEquals(Ord('c'), idx);
  bmp := TBildService.FindeBild(FVerzeichnis, 7, idx, '.bmp');
  CheckEquals(FOrdner + 'b7c.jpg', jpg);
  CheckEquals(FOrdner + 'b7e.bmp', bmp);
  CheckEquals(Ord('e'), idx);
end;

procedure TBildTests.TestFreierBuchstabeHistorisch;
var
  i: Integer;
begin
  { Das Original zaehlt ab Chr(61) - nicht ab 'a'. Das bleibt so. }
  ErzeugeDatei('b1=.jpg');
  i := TBildService.FreierBuchstabe(FVerzeichnis, 1, '.jpg');
  { Das Delphi-9-FileExists behandelt '>' und '?' als Wildcards und
    findet damit die vorhandene '='-Datei; der erste freie Platz ist '@'. }
  CheckEquals(3, i);
  CheckEquals(FOrdner + 'b1@.jpg',
    TBildService.BildDatei(FVerzeichnis, 1, Chr(i + 61), '.jpg'));
end;

procedure TBildTests.TestFreierBuchstabeOhneDateien;
begin
  CheckEquals(0, TBildService.FreierBuchstabe(FVerzeichnis, 1, '.jpg'));
  CheckEquals(FOrdner + 'b1=.jpg',
    TBildService.BildDatei(FVerzeichnis, 1, Chr(0 + 61), '.jpg'));
end;

procedure TBildTests.TestArchivName;
begin
  CheckEquals('_1A.JPG', TBildService.ArchivName('B1A.JPG'));
end;

procedure TBildTests.TestLoescheBild;
begin
  ErzeugeDatei('b7a.jpg');
  Check(TBildService.LoescheBild(FOrdner + 'b7a.jpg'));
  CheckFalse(FileExists(FOrdner + 'b7a.jpg'));
  CheckFalse(TBildService.LoescheBild(FOrdner + 'b7a.jpg'));
end;

procedure TBildTests.TestListeDateienOhneVerzeichniswechsel;
var
  Daten: TStringList;
  Arbeitspfad, Unterordner: string;
begin
  Arbeitspfad := GetCurrentDir;
  Unterordner := FOrdner + '_qOrdner';
  ErzeugeDatei('_q2.txt');
  ErzeugeDatei('_q1.txt');
  ErzeugeDatei('b7a.jpg');
  Check(CreateDir(Unterordner));
  Daten := TStringList.Create;
  try
    TBildService.ListeDateien(FOrdner, '_q*.*', Daten);
    CheckEquals(Arbeitspfad, GetCurrentDir);
    CheckEquals(2, Daten.Count);
    CheckEquals('_q1.txt', Daten[0]);
    CheckEquals('_q2.txt', Daten[1]);
    TBildService.ListeDateien(FOrdner, '*.bmp', Daten);
    CheckEquals(0, Daten.Count);
  finally
    Daten.Free;
    RemoveDir(Unterordner);
  end;
end;

procedure TBildTests.TestBilderUebernehmen;
var
  Bitmap: TBitmap;
  Jpg: TJPEGImage;
  Text: TStringList;
begin
  Bitmap := TBitmap.Create;
  Text := TStringList.Create;
  Jpg := TJPEGImage.Create;
  try
    Bitmap.Width := 3;
    Bitmap.Height := 2;
    Bitmap.SaveToFile(FOrdner + 'foto.bmp');
    Text.Text := 'kopiert';
    Text.SaveToFile(FOrdner + 'original.JPG');
    Text.SaveToFile(FOrdner + 'ignoriert.txt');
    TBildService.UebernehmeBilder(FOrdner, FVerzeichnis);
    Check(FileExists(FVerzeichnis + 'fotoba.jpg'));
    Jpg.LoadFromFile(FVerzeichnis + 'fotoba.jpg');
    CheckEquals(3, Jpg.Width);
    CheckEquals(2, Jpg.Height);
    Text.LoadFromFile(FVerzeichnis + 'original.jpg');
    CheckEquals('kopiert', Trim(Text.Text));
    CheckFalse(FileExists(FVerzeichnis + 'ignoriert.txt'));
    TBildService.UebernehmeBilder(FOrdner, FOrdner);
    Text.LoadFromFile(FOrdner + 'original.JPG');
    CheckEquals('kopiert', Trim(Text.Text), 'Quelle und Ziel gleich');
  finally
    Jpg.Free;
    Text.Free;
    Bitmap.Free;
    SysUtils.DeleteFile(FVerzeichnis + 'fotoba.jpg');
    SysUtils.DeleteFile(FVerzeichnis + 'original.jpg');
  end;
end;

procedure TBildTests.TestEinzelBmpUebernehmen;
var
  Bitmap: TBitmap;
  Jpg: TJPEGImage;
begin
  Bitmap := TBitmap.Create;
  Jpg := TJPEGImage.Create;
  try
    Bitmap.Width := 4;
    Bitmap.Height := 3;
    Bitmap.SaveToFile(FOrdner + 'ABC123.BMP');
    TBildService.UebernehmeEinzelBmp(UpperCase(FOrdner + 'ABC123.BMP'), FOrdner);
    Check(FileExists(FOrdner + '123.BMPjpg'), 'historischer Zielname');
    Jpg.LoadFromFile(FOrdner + '123.BMPjpg');
    CheckEquals(4, Jpg.Width);
    CheckEquals(3, Jpg.Height);
  finally
    Jpg.Free;
    Bitmap.Free;
  end;
end;

procedure TBildTests.TestBildArtVorrangJpg;
begin
  ErzeugeDatei('b7a.jpg');
  ErzeugeDatei('b7a.bmp');
  Check(baJpg = TBildService.BildArt(FOrdner + 'b7a.jpg', FOrdner + 'b7a.bmp'));
end;

procedure TBildTests.TestBildArtNurBmp;
begin
  ErzeugeDatei('b7a.bmp');
  Check(baBmp = TBildService.BildArt(FOrdner + 'b7a.jpg', FOrdner + 'b7a.bmp'));
end;

procedure TBildTests.TestVmBildVorhanden;
var
  idx: Integer;
  jpg, bmp: string;
begin
  ErzeugeDatei('b8a.jpg');
  Check(baJpg = TAnzeigeViewModel.PersonenbildArt(
    FVerzeichnis, 8, idx, jpg, bmp));
  CheckEquals(FOrdner + 'b8a.jpg', jpg);
  CheckEquals(FOrdner + 'b8y.bmp', bmp, 'BMP-Kandidat bleibt der letzte gepruefte Name');
  CheckEquals(Ord('a'), idx);
end;

procedure TBildTests.TestVmBildFehlt;
var
  idx: Integer;
  jpg, bmp: string;
begin
  Check(baKeine = TAnzeigeViewModel.PersonenbildArt(
    FVerzeichnis, 8, idx, jpg, bmp));
  CheckEquals(FOrdner + 'b8y.jpg', jpg);
  CheckEquals(FOrdner + 'b8y.bmp', bmp);
  CheckEquals(Ord('a'), idx);
end;

procedure TBildTests.TestVmMehrereBilder;
var
  idx: Integer;
  jpg, bmp: string;
begin
  ErzeugeDatei('b8b.jpg');
  ErzeugeDatei('b8d.jpg');
  Check(baJpg = TAnzeigeViewModel.PersonenbildArt(
    FVerzeichnis, 8, idx, jpg, bmp));
  CheckEquals(FOrdner + 'b8b.jpg', jpg);
  CheckEquals(FOrdner + 'b8y.bmp', bmp);
  CheckEquals(Ord('a'), idx, 'BMP-Suche setzt bei z zurueck');
end;

initialization
  RegisterTest(TBildTests.Suite);
end.
