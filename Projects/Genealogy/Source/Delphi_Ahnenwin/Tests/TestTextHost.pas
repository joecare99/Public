unit TestTextHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des Text-Frames,
  der adresskompatible DBMemo1-Alias, die vom Host injizierte Datenbindung,
  der Tab-Eintritt und die Wrapper-Kette des echten Memo-Exits. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, DBCtrls,
  AHNText;

type
  TTextHostTests = class(TTestCase)
  private
    FExitAnzahl: Integer;
    procedure MemoExitZaehler(Sender: TObject);
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittSetztTitel;
    procedure TestAdressWrapperErreichtFrame;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext;

procedure TTextHostTests.MemoExitZaehler(Sender: TObject);
begin
  Inc(FExitAnzahl);
end;

procedure TTextHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TTextFrame;
begin
  Check(Form1.FindComponent('TextFrame') is TTextFrame,
    'Hauptformular hostet TTextFrame');
  frame := Form1.FindComponent('TextFrame') as TTextFrame;
  Check(frame.Label21.Caption = '', 'Titel ist vor dem Tab-Eintritt leer');
  Check(Form1.DBMemo1 = frame.DBMemo1, 'DBMemo1-Alias zeigt auf das Frame-Memo');
  Check(frame.DBMemo1.DataSource = DataModule2.DataSource1,
    'Host hat DataSource1 injiziert');
  Check(frame.DBMemo1.DataField = 'Kommentar',
    'Host hat das Datenfeld Kommentar injiziert');
  Check(Assigned(frame.OnMemoExit), 'Host-Speicherpfad ist verdrahtet');
end;

procedure TTextHostTests.TestTabEintrittSetztTitel;
var
  frame: TTextFrame;
begin
  frame := Form1.FindComponent('TextFrame') as TTextFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.TabSheet6Enter(nil);
  Check(Pos('Text zu:', frame.Label21.Caption) = 1,
    'Titel wurde aus den echten Daten gesetzt');
end;

procedure TTextHostTests.TestAdressWrapperErreichtFrame;
var
  frame: TTextFrame;
  alt: TTextMemoExitEvent;
begin
  frame := Form1.FindComponent('TextFrame') as TTextFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  alt := frame.OnMemoExit;
  frame.OnMemoExit := MemoExitZaehler;
  try
    FExitAnzahl := 0;
    Form1.DBMemo1Exit(nil);
    Check(FExitAnzahl = 1,
      'Der Adress-Wrapper DBMemo1Exit erreicht den Frame-Exit');
  finally
    frame.OnMemoExit := alt;
  end;
end;

initialization
  RegisterTest(TTextHostTests.Suite);
end.
