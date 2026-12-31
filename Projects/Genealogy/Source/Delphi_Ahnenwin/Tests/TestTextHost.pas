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
    procedure TestFormKeyPressUebergibtEnterAnControl;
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
  Check(Form1.TextFrame.dbmKommentar = frame.dbmKommentar, 'Offset-Alias fuer Reports/Export');
  Check(frame.dbmKommentar.DataSource = frame.dscKommentar);
  Check(frame.dscKommentar.DataSet = DataModule2.tblPersonen);
  CheckEquals('Kommentar', frame.dbmKommentar.DataField);
  Check(frame.dbmKommentar.Field = DataModule2.tblPersonenKommentar);
end;

procedure TTextHostTests.TestTabEintrittSetztTitel;
var
  erwartet: string;
begin
  Form1.tabTextEnter(nil);
  erwartet := TTextViewModel.Titel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString, DataModule2.tblPersonenGebjahr.AsString,
    DataModule2.tblPersonenTaufjahr.AsString, DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenBegjahr.AsString);
  CheckEquals(erwartet, Form1.TextFrame.lblTextTitel.Caption,
    'Titel aus den echten BDE-Daten');
end;

procedure TTextHostTests.TestFormKeyPressUebergibtEnterAnControl;
var
  Key: Char;
begin
  Key := #13;
  Form1.FormKeyPress(Form1, Key);
  CheckEquals(#13, Key, 'Enter wird nicht abgefangen oder neu gepostet');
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
  if DataModule2.tblPersonen.State = dsEdit then
    DataModule2.tblPersonen.Cancel; { vorherige Golden-Faelle teilen diese Kopie }
  Check(DataModule2.tblPersonen.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  Check(not DataModule2.tblPersonen.IsEmpty, 'Fixture enthaelt eine Person');
  vorher := DataModule2.tblPersonen.BeforePost;
  erreicht := False;
  DataModule2.tblPersonen.Edit;
  try
    { Erzwingt den bestehenden Post-Zweig von speich1. BeforePost bricht
      vor jeder Schreiboperation und vor dem folgenden Delete ab. }
    DataModule2.tblPersonenName.Clear;
    DataModule2.tblPersonenVornamen.Clear;
    DataModule2.tblPersonen.BeforePost := StoppePosting;
    try
      if ALegacyEinstieg then
        Form1.DBMemo1Exit(Form1.TextFrame.dbmKommentar)
      else
        Form1.TextFrame.dbmKommentar.OnExit(Form1.TextFrame.dbmKommentar);
    except
      on E: EPostingProbe do
        erreicht := True;
    end;
    Check(erreicht, 'Der echte speich1-Handler muss Post aufrufen');
  finally
    DataModule2.tblPersonen.BeforePost := vorher;
    DataModule2.tblPersonen.Cancel;
  end;
end;

procedure TTextHostTests.TestKommentarExitErreichtSpeicherpfad;
begin
  PruefeOriginalSpeicherpfad(False);
end;

procedure TTextHostTests.TestLegacyWrapperErreichtSpeicherpfad;
begin
  { Auch der normale Browse-Fall muss ohne Ausnahme zurueckkehren. }
  if DataModule2.tblPersonen.State = dsEdit then
    DataModule2.tblPersonen.Cancel;
  Check(DataModule2.tblPersonen.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  Form1.DBMemo1Exit(Form1.TextFrame.dbmKommentar);
  PruefeOriginalSpeicherpfad(True);
end;

initialization
  RegisterTest(TTextHostTests.Suite);
end.
