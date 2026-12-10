unit TestSucheHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des Such-Frames,
  die injizierte DataSource9, der adresskompatible DBGrid2-Alias, der echte
  Tab-Eintritt und die Wrapper-Verdrahtung des Such-Doppelklicks. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids, DBGrids,
  AHNSuche;

type
  TSucheHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittIstVerdrahtet;
    procedure TestAdressWrapperIstVerdrahtet;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNSucheVM, AHNSucheSignale;

procedure TSucheHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TSucheFrame;
begin
  Check(Form1.FindComponent('SucheFrame') is TSucheFrame,
    'Hauptformular hostet TSucheFrame');
  frame := Form1.FindComponent('SucheFrame') as TSucheFrame;
  Check(Form1.DBGrid2 = frame.DBGrid2, 'DBGrid2-Alias zeigt auf das Frame-Grid');
  Check(frame.DBGrid2.DataSource = DataModule2.DataSource9,
    'Host hat DataSource9 injiziert');
  Check(Assigned(frame.OnGridDblClick), 'Host-Doppelklickpfad ist verdrahtet');
  Check(Form1.TabSheet7.TabVisible = False, 'Tab bleibt unsichtbar');
  Check(Form1.TabSheet7.ShowHint, 'Hint-Anzeige des Tabs unveraendert');
  { W3-Zielarchitektur Schritt 1: der Host meldet nur ein Ereignis, das
    ViewModel meldet die Aktion, der View fuehrt sie aus. }
  Check(Assigned(Form1.OnSucheZustand), 'Host meldet Zustandsaenderungen');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if Assigned(frame.VM) then
  begin
    Check(TMethod(Form1.OnSucheZustand).Data = frame.VM,
      'Das Zustandsereignis gehoert zum ViewModel');
    Check(TMethod(frame.VM.OnAktion).Data = frame,
      'Die Aktionsmeldung gehoert zum View');
  end;
end;

procedure TSucheHostTests.TestTabEintrittIstVerdrahtet;
var
  erwartet: TNotifyEvent;
  tatsaechlich: TNotifyEvent;
begin
  { Der Original-Handler ruft DBGrid2.SetFocus auf; das ist auf einem
    unsichtbaren Tab im Golden-Rumpf nicht ausfuehrbar. Geprueft wird daher
    die echte DFM-Verdrahtung und der unveraenderte Indexname. }
  erwartet := Form1.TabSheet7Enter;
  tatsaechlich := Form1.TabSheet7.OnEnter;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code,
    'TabSheet7Enter ist der echte OnEnter-Handler');
  Check(TMethod(tatsaechlich).Data = Form1,
    'OnEnter gehoert zur Form1-Instanz');
  CheckEquals('namgeb', TSucheViewModel.IndexName, 'Indexname unveraendert');
end;

procedure TSucheHostTests.TestAdressWrapperIstVerdrahtet;
var
  erwartet: TNotifyEvent;
  tatsaechlich: TNotifyEvent;
begin
  erwartet := Form1.DBGrid2DblClick;
  tatsaechlich := Form1.SucheFrame.OnGridDblClick;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code,
    'DBGrid2DblClick ist der Host-Callback');
  Check(TMethod(tatsaechlich).Data = Form1,
    'Der Callback gehoert zur Form1-Instanz');
end;

initialization
  RegisterTest(TSucheHostTests.Suite);
end.
