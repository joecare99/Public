unit TestKalender;

{ E1-Paarlauf 2026-12-09: Der Gregorianische Kalender wurde auf dem
  Original 20 Prozent zu klein dargestellt. Das IDR-Listing
  D:\Projekte\GitHub\IDR\bin\Projects_AhnenWin\Unit6.pas zeigt bei
  005CDB00/005CDB05 "mov ecx,280 (640); mov edx,320 (800)" vor dem
  Aufruf von TWinControl.ScaleBy, also den Faktor 800/640 = 1,25.
  Die Rekonstruktion hatte die Argumente vertauscht (640/800 = 0,8).
  Das gleiche Muster fand sich im Revolutionskalender: Original
  005CF100/005CF107 = ScaleBy(Screen.Width, 640), Rekonstruktion
  ScaleBy(640, Screen.Width) (bei 2560 Pixeln Faktor 1/4 statt 4).

  Der Gate prueft sowohl die zur Laufzeit entstehende Clientgroesse als
  auch den Quellaufruf; der historische Adresskommentar bleibt erhalten. }

interface

uses
  TestFramework, Classes, Forms, SysUtils, AHNGregorianischerKalender,
  AHNRevolutionskalender;

type
  TKalenderTests = class(TTestCase)
  published
    procedure TestGregorianischerKalenderSkalierung;
    procedure TestGregorianischerKalenderSkalieraufruf;
    procedure TestRevolutionskalenderSkalierung;
    procedure TestRevolutionskalenderSkalieraufruf;
  end;

implementation

procedure TKalenderTests.TestGregorianischerKalenderSkalierung;
var
  f: TForm6;
  expectedW, expectedH: Integer;
begin
  Application.Initialize;
  f := TForm6.Create(nil);
  try
    if (Screen.Width > 640) and (Screen.Height > 480) then
    begin
      expectedW := 751;  // Round(601 * 800 / 640)
      expectedH := 549;  // Round(439 * 800 / 640)
    end
    else
    begin
      expectedW := 601;
      expectedH := 439;
    end;
    Check(f.ClientWidth = expectedW,
      'ClientWidth entspricht der Original-Skalierung 800/640: ' +
      IntToStr(f.ClientWidth) + ' statt ' + IntToStr(expectedW));
    Check(f.ClientHeight = expectedH,
      'ClientHeight entspricht der Original-Skalierung 800/640: ' +
      IntToStr(f.ClientHeight) + ' statt ' + IntToStr(expectedH));
  finally
    f.Free;
  end;
end;

procedure TKalenderTests.TestGregorianischerKalenderSkalieraufruf;
var
  lines: TStringList;
  src: string;
  i: Integer;
  foundUp, foundInverted, foundAdresse: Boolean;
begin
  lines := TStringList.Create;
  try
    src := ExtractFilePath(ParamStr(0)) + '..\Units\AHNGregorianischerKalender.pas';
    Check(FileExists(src), 'Quelldatei vorhanden: ' + src);
    if not FileExists(src) then
      Exit;
    lines.LoadFromFile(src);
    foundUp := False;
    foundInverted := False;
    foundAdresse := False;
    for i := 0 to lines.Count - 1 do
    begin
      if Pos('ScaleBy(800, 640);', lines[i]) > 0 then
        foundUp := True;
      if Pos('ScaleBy(640, 800);', lines[i]) > 0 then
        foundInverted := True;
      if Pos('005CDACC', lines[i]) > 0 then
        foundAdresse := True;
    end;
    Check(foundUp, 'ScaleBy(800, 640) ist transkribiert');
    Check(not foundInverted, 'invertiertes ScaleBy(640, 800) ist entfernt');
    Check(foundAdresse, 'historischer Adresskommentar 005CDACC bleibt erhalten');
  finally
    lines.Free;
  end;
end;

procedure TKalenderTests.TestRevolutionskalenderSkalierung;
var
  f: TForm7;
  expectedW, expectedH: Integer;
begin
  Application.Initialize;
  f := TForm7.Create(nil);
  try
    if (Screen.Width > 640) and (Screen.Height > 480) then
    begin
      expectedW := Round(385 * Screen.Width / 640);
      expectedH := Round(217 * Screen.Width / 640);
    end
    else
    begin
      expectedW := 385;
      expectedH := 217;
    end;
    Check(f.ClientWidth = expectedW,
      'ClientWidth entspricht ScaleBy(Screen.Width, 640): ' +
      IntToStr(f.ClientWidth) + ' statt ' + IntToStr(expectedW));
    Check(f.ClientHeight = expectedH,
      'ClientHeight entspricht ScaleBy(Screen.Width, 640): ' +
      IntToStr(f.ClientHeight) + ' statt ' + IntToStr(expectedH));
  finally
    f.Free;
  end;
end;

procedure TKalenderTests.TestRevolutionskalenderSkalieraufruf;
var
  lines: TStringList;
  src: string;
  i: Integer;
  foundUp, foundInverted, foundAdresse: Boolean;
begin
  lines := TStringList.Create;
  try
    src := ExtractFilePath(ParamStr(0)) + '..\Units\AHNRevolutionskalender.pas';
    Check(FileExists(src), 'Quelldatei vorhanden: ' + src);
    if not FileExists(src) then
      Exit;
    lines.LoadFromFile(src);
    foundUp := False;
    foundInverted := False;
    foundAdresse := False;
    for i := 0 to lines.Count - 1 do
    begin
      if Pos('ScaleBy(Screen.Width, 640);', lines[i]) > 0 then
        foundUp := True;
      if Pos('ScaleBy(640, Screen.Width);', lines[i]) > 0 then
        foundInverted := True;
      if Pos('005CF0D0', lines[i]) > 0 then
        foundAdresse := True;
    end;
    Check(foundUp, 'ScaleBy(Screen.Width, 640) ist transkribiert');
    Check(not foundInverted, 'invertiertes ScaleBy(640, Screen.Width) ist entfernt');
    Check(foundAdresse, 'historischer Adresskommentar 005CF0D0 bleibt erhalten');
  finally
    lines.Free;
  end;
end;

initialization
  RegisterTest(TKalenderTests.Suite);
end.
