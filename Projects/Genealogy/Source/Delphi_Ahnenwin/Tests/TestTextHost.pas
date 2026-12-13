unit TestTextHost;

interface

uses
  TestFramework, DB;

type
  TTextHostTests = class(TTestCase)
  private
    procedure StoppePosting(ADataSet: TDataSet);
    procedure PruefeOriginalSpeicherpfad(ALegacyEinstieg: Boolean);
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittSetztTitel;
    procedure TestKommentarExitErreichtSpeicherpfad;
    procedure TestLegacyWrapperErreichtSpeicherpfad;
  end;

implementation

uses
  SysUtils, AHNDatenmodul, AHNHauptfenster, AHNText, AHNTextVM;

type
  EPostingProbe = class(Exception);

procedure TTextHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TTextFrame;
begin
  Check(Form1.FindComponent('TextFrame') is TTextFrame);
  frame := Form1.TextFrame;
  CheckEquals('', frame.lblTextTitel.Caption, 'Vor Tab-Eintritt');
  Check(Form1.DBMemo1 = frame.dbmKommentar, 'Offset-Alias fuer Reports/Export');
  Check(frame.dbmKommentar.DataSource = frame.dscKommentar);
  Check(frame.dscKommentar.DataSet = DataModule2.Table1);
  CheckEquals('Kommentar', frame.dbmKommentar.DataField);
  Check(frame.dbmKommentar.Field = DataModule2.Table1Kommentar);
end;

procedure TTextHostTests.TestTabEintrittSetztTitel;
var
  erwartet: string;
begin
  Form1.TabSheet6Enter(nil);
  erwartet := TTextViewModel.Titel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString, DataModule2.Table1Gebjahr.AsString,
    DataModule2.Table1Taufjahr.AsString, DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Begjahr.AsString);
  CheckEquals(erwartet, Form1.TextFrame.lblTextTitel.Caption,
    'Titel aus den echten BDE-Daten');
end;

procedure TTextHostTests.StoppePosting(ADataSet: TDataSet);
begin
  raise EPostingProbe.Create('speich1 erreicht, kein BDE-Schreibzugriff');
end;

procedure TTextHostTests.PruefeOriginalSpeicherpfad(ALegacyEinstieg: Boolean);
var
  vorher: TDataSetNotifyEvent;
  erreicht: Boolean;
begin
  if DataModule2.Table1.State = dsEdit then
    DataModule2.Table1.Cancel; { vorherige Golden-Faelle teilen diese Kopie }
  Check(DataModule2.Table1.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  Check(not DataModule2.Table1.IsEmpty, 'Fixture enthaelt eine Person');
  vorher := DataModule2.Table1.BeforePost;
  erreicht := False;
  DataModule2.Table1.Edit;
  try
    { Erzwingt den bestehenden Post-Zweig von speich1. BeforePost bricht
      vor jeder Schreiboperation und vor dem folgenden Delete ab. }
    DataModule2.Table1Name.Clear;
    DataModule2.Table1Vornamen.Clear;
    DataModule2.Table1.BeforePost := StoppePosting;
    try
      if ALegacyEinstieg then
        Form1.DBMemo1Exit(Form1.DBMemo1)
      else
        Form1.TextFrame.dbmKommentar.OnExit(Form1.TextFrame.dbmKommentar);
    except
      on E: EPostingProbe do
        erreicht := True;
    end;
    Check(erreicht, 'Der echte speich1-Handler muss Post aufrufen');
  finally
    DataModule2.Table1.BeforePost := vorher;
    DataModule2.Table1.Cancel;
  end;
end;

procedure TTextHostTests.TestKommentarExitErreichtSpeicherpfad;
begin
  PruefeOriginalSpeicherpfad(False);
end;

procedure TTextHostTests.TestLegacyWrapperErreichtSpeicherpfad;
begin
  { Auch der normale Browse-Fall muss ohne Ausnahme zurueckkehren. }
  if DataModule2.Table1.State = dsEdit then
    DataModule2.Table1.Cancel;
  Check(DataModule2.Table1.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  Form1.DBMemo1Exit(Form1.DBMemo1);
  PruefeOriginalSpeicherpfad(True);
end;

initialization
  RegisterTest(TTextHostTests.Suite);
end.
