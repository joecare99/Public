unit TestFamilienblatt;

{ E1-Paarlauf 2026-12-09 (Familienblatt HTML):
  Original und Rekonstruktion erzeugten auf frischen Kopien von
  AHNENWIN_Test2 unterschiedliche fambl.htm-Dateien (1100 vs. 1180 Byte).
  Das Original (IDR Unit1.pas 005F5A6E..005F5AD0) ruft ucase auch im
  CheckBox9=false-Zweig und haengt kein zusaetzliches Leerzeichen an;
  005F60AF und 005F661E gaten Taufpaten (CheckBox4) und Kommentar
  (CheckBox3). Die Rekonstruktion hatte beides weggelassen.

  Der Gate prueft den Quelltext und die erhaltenen Adresskommentare;
  der Paarlauf selbst ist in docs/Restplan.md Schritt 8 dokumentiert. }

interface

uses
  TestFramework, Classes, SysUtils;

type
  TFamilienblattTests = class(TTestCase)
  published
    procedure TestFamilienblattHtmlOriginaltreue;
  end;

implementation

procedure TFamilienblattTests.TestFamilienblattHtmlOriginaltreue;
var
  lines: TStringList;
  src: string;
  i: Integer;
  ucaseAzwei, doppeltesLeerzeichen, cb3, cb4: Boolean;
  addr1, addr2, addr3: Boolean;
begin
  lines := TStringList.Create;
  try
    src := ExtractFilePath(ParamStr(0)) + '..\Units\AHNHauptfenster.pas';
    Check(FileExists(src), 'Quelldatei vorhanden: ' + src);
    if not FileExists(src) then
      Exit;
    lines.LoadFromFile(src);
    ucaseAzwei := False;
    doppeltesLeerzeichen := False;
    cb3 := False;
    cb4 := False;
    addr1 := False;
    addr2 := False;
    addr3 := False;
    for i := 0 to lines.Count - 1 do
    begin
      if Pos('nameText := UmlautObercase(DataModule2.tblPersonenName.AsString)', lines[i]) > 0 then
        ucaseAzwei := True;
      if Pos('DataModule2.tblPersonenVornamen.AsString + '' '' + zusatzText + ''</B><HR>''', lines[i]) > 0 then
        doppeltesLeerzeichen := True;
      if Pos('Form17.chkTexte.Checked', lines[i]) > 0 then
        cb3 := True;
      if Pos('Form17.chkTaufpaten.Checked', lines[i]) > 0 then
        cb4 := True;
      if Pos('005F5A94', lines[i]) > 0 then addr1 := True;
      if Pos('005F60AF', lines[i]) > 0 then addr2 := True;
      if Pos('005F661E', lines[i]) > 0 then addr3 := True;
    end;
    Check(ucaseAzwei, 'ucase wird auch ohne CheckBox9 aufgerufen');
    Check(not doppeltesLeerzeichen, 'kein doppeltes Leerzeichen in der Namenszeile');
    Check(cb3, 'Kommentarzeilen sind an CheckBox3 (Text(e)) gebunden');
    Check(cb4, 'Taufpaten-Zeile ist an CheckBox4 gebunden');
    Check(addr1 and addr2 and addr3,
      'historische Adresskommentare 005F5A94/005F60AF/005F661E bleiben erhalten');
  finally
    lines.Free;
  end;
end;

initialization
  RegisterTest(TFamilienblattTests.Suite);
end.
