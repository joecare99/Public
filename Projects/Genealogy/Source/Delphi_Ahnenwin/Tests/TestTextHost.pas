unit TestTextHost;

{ W3-Fortsetzung: Host-Gate im AHNGoldenTests-Rumpf.

  TForm1 und DataModule2 stammen aus ihren echten DFMs auf einer frischen
  Temp-Kopie der M12-Fixture. Geprueft werden der DFM-Einbau des Text-Frames,
  der adresskompatible DBMemo1-Alias, die vom Host injizierte Datenbindung,
  der echte Tab-Eintritt, und die vollstaendige Sendeseite der Kette
  (Schritt 5). Der Host wird dabei nie als Besitzer des ViewModels behandelt. }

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
    procedure TestAdressWrapperIstVerdrahtet;
    procedure TestSpeicherKetteErreichtHostHandler;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNTextVM, AHNTextSignale;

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
  { Schritt 5: der Host besitzt nur seine Titel-Liste; das VM abonniert sie
    und der View abonniert die Aktionsliste des VMs. }
  Check(Assigned(Form1.TextTitelEreignisse),
    'Host besitzt eine Abonnentenliste fuer Titel-Rohdaten');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
end;

procedure TTextHostTests.TestTabEintrittSetztTitel;
var
  frame: TTextFrame;
  erwartet: string;
begin
  frame := Form1.FindComponent('TextFrame') as TTextFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Form1.TabSheet6Enter(nil);
  erwartet := TTextViewModel.Titel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString, DataModule2.Table1Gebjahr.AsString,
    DataModule2.Table1Taufjahr.AsString, DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Begjahr.AsString);
  CheckEquals(erwartet, frame.Label21.Caption,
    'Titel ueber die Kette aus den echten Daten und der Originalregel');
end;

procedure TTextHostTests.TestAdressWrapperIstVerdrahtet;
var
  frame: TTextFrame;
  titel: TTextTitelEreignis;
  textHandler: TTextTextEreignis;
begin
  frame := Form1.FindComponent('TextFrame') as TTextFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if not Assigned(frame.VM) then
    Exit;
  titel := frame.VM.TitelEingetroffen;
  textHandler := frame.ViewTitelAusfuehren;
  Check(Form1.TextTitelEreignisse.Enthaelt(TMethod(titel).Code,
    TMethod(titel).Data), 'Das VM steht in der Host-Titelliste');
  Check(frame.VM.AktionTexte.Enthaelt(TMethod(textHandler).Code,
    TMethod(textHandler).Data),
    'Der View steht in der Titel-Aktionsliste des VMs');
end;

procedure TTextHostTests.TestSpeicherKetteErreichtHostHandler;
var
  frame: TTextFrame;
  erwartet: TTextMemoExitEreignis;
begin
  frame := Form1.FindComponent('TextFrame') as TTextFrame;
  Check(Assigned(frame), 'Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
  if not Assigned(frame.VM) then
    Exit;
  { Der Host registriert seinen Speicherver auf der Aktionsliste des VMs;
    der direkte Callback TextFrame.OnMemoExit gibt es nicht mehr. }
  erwartet := Form1.TextMemoVerlassen;
  Check(frame.VM.AktionMemoExits.Enthaelt(TMethod(erwartet).Code,
    TMethod(erwartet).Data), 'TextMemoVerlassen ist der Host-Abonnent');
  Check(TMethod(erwartet).Data = Form1,
    'Der Handler gehoert zur Form1-Instanz');
  { Live-Probe: der Exit des Memos traegt den Speicherver aus. }
  frame.VM.AktionMemoExits.Abonnieren(MemoExitZaehler);
  try
    frame.MemoExitEreignisse.Melden(frame.DBMemo1);
    Check(FExitAnzahl = 1, 'Speicherver wurde ueber die Kette ausgeloest');
  finally
    frame.VM.AktionMemoExits.Abbestellen(MemoExitZaehler);
  end;
end;

initialization
  RegisterTest(TTextHostTests.Suite);
end.
