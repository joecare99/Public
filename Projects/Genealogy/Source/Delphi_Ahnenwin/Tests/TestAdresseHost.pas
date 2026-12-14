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
  Check(Form1.AdresseFrame.dbeTelefon = frame.dbeTelefon, 'Offset-Alias Telefon');
  Check(Form1.AdresseFrame.cmbAdressort = frame.cmbAdressort, 'Offset-Alias Adressort');
  Check(frame.dscAdresse.DataSet = DataModule2.tblPersonen);
  Check(frame.dbeAnschrift1.Field = DataModule2.tblPersonenAdr1);
  Check(frame.dbeAnschrift2.Field = DataModule2.tblPersonenAdr2);
  Check(frame.dbePostleitzahl.Field = DataModule2.tblPersonenPLZ);
  Check(frame.dbeAdresszusatz.Field = DataModule2.tblPersonenAdrzus);
  Check(frame.dbeTelefon.Field = DataModule2.tblPersonenTel);
  Check(frame.dbeEmail.Field = DataModule2.tblPersonenEma);
  Check(frame.dbeWebAdresse.Field = DataModule2.tblPersonenUr);
end;

procedure TAdresseHostTests.TestTabEintrittSetztTitel;
var
  erwartet: string;
begin
  Form1.tabAdresseEnter(nil);
  erwartet := TAdresseViewModel.Titel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString);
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
  table := DataModule2.tblPersonen;
  if table.State = dsEdit then
    table.Cancel;
  Check(table.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  alterSatz := DataModule2.tblPersonenNummer.AsInteger;
  alterOrtText := Form1.AdresseFrame.cmbAdressort.Text;
  vorher := table.BeforePost;
  try
    Check(table.Locate('Nummer', 1, []), 'Person 1 in M12');
    alterOrt := DataModule2.tblPersonenOrt.AsString;
    Check(alterOrt <> ProbeOrt, 'Probe unterscheidet sich von den Fixture-Daten');
    { Der Legacy-Handler funktioniert fuer mehrere Felder. Fuer die
      unveraenderte Adresse muessen auch seine anderen Combos synchron sein. }
    Form1.anzeigen;
    Form1.BearbeitenFrame.cmbWert4.Text := DataModule2.tblPersonenName.AsString;
    Form1.DetailsFrame.cmbWert10.Text := DataModule2.tblPersonenName.AsString;
    Form1.BearbeitenFrame.cmbWert6.Text := DataModule2.tblPersonenGebort.AsString;
    Form1.BearbeitenFrame.cmbWert7.Text := DataModule2.tblPersonenTaufort.AsString;
    Form1.BearbeitenFrame.cmbWert8.Text := DataModule2.tblPersonenStort.AsString;
    Form1.BearbeitenFrame.cmbWert9.Text := DataModule2.tblPersonenBegort.AsString;
    Form1.DetailsFrame.cmbWert16.Text := Form1.BearbeitenFrame.cmbWert6.Text;
    Form1.DetailsFrame.cmbWert17.Text := Form1.BearbeitenFrame.cmbWert7.Text;
    Form1.DetailsFrame.cmbWert18.Text := Form1.BearbeitenFrame.cmbWert8.Text;
    Form1.DetailsFrame.cmbWert19.Text := Form1.BearbeitenFrame.cmbWert9.Text;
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
    CheckEquals(ProbeOrt, DataModule2.tblPersonenOrt.AsString, 'Richtiges Ortsfeld');
    table.Cancel;
    CheckEquals(alterOrt, DataModule2.tblPersonenOrt.AsString, 'Nicht gespeichert');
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
