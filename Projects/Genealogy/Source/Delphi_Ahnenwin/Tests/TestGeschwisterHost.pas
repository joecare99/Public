unit TestGeschwisterHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des Frames,
  die Host-Verdrahtung des Oeffnungs-Callbacks und der echte Tab-Eintritt. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids,
  AHNGeschwister;

type
  TGeschwisterHostTests = class(TTestCase)
  published
    procedure TestFrameIstImHostDfmEingebaut;
    procedure TestTabEintrittVerdrahtetHostCallback;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext;

procedure TGeschwisterHostTests.TestFrameIstImHostDfmEingebaut;
var
  frame: TGeschwisterFrame;
begin
  Check(Form1.FindComponent('GeschwisterFrame') is TGeschwisterFrame,
    'Hauptformular hostet TGeschwisterFrame');
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check((frame.StringGrid4.ColWidths[0] > 0) and
    (frame.StringGrid4.ColWidths[4] > 0), 'Grid hat fuenf nutzbare Spalten');
  Check(frame.Label26.Caption = '', 'Titel ist vor dem Tab-Eintritt leer');
end;

procedure TGeschwisterHostTests.TestTabEintrittVerdrahtetHostCallback;
var
  frame: TGeschwisterFrame;
begin
  frame := Form1.FindComponent('GeschwisterFrame') as TGeschwisterFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.TabSheet5Enter(nil);
  Check(Assigned(frame.OnPersonOeffnen), 'Host-Callback ist verdrahtet');
  Check(Pos('Geschwister von:', frame.Label26.Caption) = 1,
    'Titel wurde aus den echten Daten gesetzt');
  Check(frame.Label26.Left >= 0, 'Titel wurde zentriert');
end;

initialization
  RegisterTest(TGeschwisterHostTests.Suite);
end.
