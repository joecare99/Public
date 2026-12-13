unit TestAdresseHost;

interface

uses
  TestFramework, DB;

type
  TAdresseHostTests = class(TTestCase)
  private
    procedure StoppePosting(ADataSet: TDataSet);
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittSetztTitel;
    procedure TestOrtExitErreichtAdressfeld;
  end;

implementation

uses
  SysUtils, AHNAdresse, AHNAdresseVM, AHNDatenmodul, AHNHauptfenster;

type
  EAdressPostingProbe = class(Exception);

procedure TAdresseHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAdresseFrame;
begin
  Check(Form1.FindComponent('AdresseFrame') is TAdresseFrame);
  frame := Form1.AdresseFrame;
  Check(Form1.DBEdit1 = frame.dbeTelefon, 'Offset-Alias Telefon');
  Check(Form1.ComboBox26 = frame.cmbAdressort, 'Offset-Alias Adressort');
  Check(frame.dscAdresse.DataSet = DataModule2.Table1);
  Check(frame.dbeAnschrift1.Field = DataModule2.Table1Adr1);
  Check(frame.dbeAnschrift2.Field = DataModule2.Table1Adr2);
  Check(frame.dbePostleitzahl.Field = DataModule2.Table1PLZ);
  Check(frame.dbeAdresszusatz.Field = DataModule2.Table1Adrzus);
  Check(frame.dbeTelefon.Field = DataModule2.Table1Tel);
  Check(frame.dbeEmail.Field = DataModule2.Table1Ema);
  Check(frame.dbeWebAdresse.Field = DataModule2.Table1Ur);
end;

procedure TAdresseHostTests.TestTabEintrittSetztTitel;
var
  erwartet: string;
begin
  Form1.TabSheet8Enter(nil);
  erwartet := TAdresseViewModel.Titel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString);
  CheckEquals(erwartet, Form1.AdresseFrame.lblAdresseTitel.Caption);
end;

procedure TAdresseHostTests.StoppePosting(ADataSet: TDataSet);
begin
  raise EAdressPostingProbe.Create('Adressort vor Post pruefen');
end;

procedure TAdresseHostTests.TestOrtExitErreichtAdressfeld;
const
  ProbeOrt = 'Testort';
var
  table: TDataSet;
  vorher: TDataSetNotifyEvent;
  alterOrtText, alterOrt: string;
  alterSatz: Integer;
  erreicht: Boolean;
begin
  table := DataModule2.Table1;
  if table.State = dsEdit then
    table.Cancel;
  Check(table.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  alterSatz := DataModule2.Table1Nummer.AsInteger;
  alterOrtText := Form1.AdresseFrame.cmbAdressort.Text;
  vorher := table.BeforePost;
  try
    Check(table.Locate('Nummer', 1, []), 'Person 1 in M12');
    alterOrt := DataModule2.Table1Ort.AsString;
    Check(alterOrt <> ProbeOrt, 'Probe unterscheidet sich von den Fixture-Daten');
    { Der Legacy-Handler funktioniert fuer mehrere Felder. Fuer die
      unveraenderte Adresse muessen auch seine anderen Combos synchron sein. }
    Form1.anzeigen;
    Form1.ComboBox4.Text := DataModule2.Table1Name.AsString;
    Form1.ComboBox10.Text := DataModule2.Table1Name.AsString;
    Form1.ComboBox6.Text := DataModule2.Table1Gebort.AsString;
    Form1.ComboBox7.Text := DataModule2.Table1Taufort.AsString;
    Form1.ComboBox8.Text := DataModule2.Table1Stort.AsString;
    Form1.ComboBox9.Text := DataModule2.Table1Begort.AsString;
    Form1.ComboBox16.Text := Form1.ComboBox6.Text;
    Form1.ComboBox17.Text := Form1.ComboBox7.Text;
    Form1.ComboBox18.Text := Form1.ComboBox8.Text;
    Form1.ComboBox19.Text := Form1.ComboBox9.Text;
    Form1.AdresseFrame.cmbAdressort.Text := alterOrt;
    table.BeforePost := StoppePosting;
    Form1.AdresseFrame.cmbAdressort.OnExit(Form1.AdresseFrame.cmbAdressort);

    Form1.AdresseFrame.cmbAdressort.Text := ProbeOrt;
    erreicht := False;
    try
      Form1.AdresseFrame.cmbAdressort.OnExit(Form1.AdresseFrame.cmbAdressort);
    except
      on E: EAdressPostingProbe do erreicht := True;
    end;
    Check(erreicht, 'Legacy-Handler hat Post erreicht');
    CheckEquals(ProbeOrt, DataModule2.Table1Ort.AsString, 'Richtiges Ortsfeld');
    table.Cancel;
    CheckEquals(alterOrt, DataModule2.Table1Ort.AsString, 'Nicht gespeichert');
  finally
    table.Cancel;
    table.BeforePost := vorher;
    table.Locate('Nummer', alterSatz, []);
    Form1.anzeigen;
    Form1.AdresseFrame.cmbAdressort.Text := alterOrtText;
  end;
end;

initialization
  RegisterTest(TAdresseHostTests.Suite);
end.
