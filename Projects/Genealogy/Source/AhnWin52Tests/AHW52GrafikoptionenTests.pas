unit AHW52GrafikoptionenTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TGrafikoptionenTests = class(TTestCase)
  published
    procedure SichtbarkeitWieDelphi;
    procedure MarkierungenUndGrenzen;
    procedure FaecherGrenzenUndAbbruch;
  end;

implementation

uses
  Forms, Controls, AHNGrafikoptionen;

procedure TGrafikoptionenTests.SichtbarkeitWieDelphi;
var
  Form: TForm12;
begin
  Application.Initialize;
  Form := TForm12.Create(nil);
  try
    Form.Konfigurieren(gmVorfahrenHorizontal);
    Form.FormShow(nil);
    AssertTrue(Form.chkBilder.Visible);
    AssertTrue(Form.chkKekule.Visible);
    AssertTrue(Form.spnKekule.Visible);
    AssertFalse(Form.chkLeereBoxen.Visible);

    Form.Konfigurieren(gmNachfahrenVertikal);
    Form.FormShow(nil);
    AssertTrue(Form.chkBilder.Visible);
    AssertFalse(Form.chkKekule.Visible);
    AssertFalse(Form.lblKekule.Visible);
    AssertFalse(Form.spnKekule.Visible);

    Form.Konfigurieren(gmFaecher);
    Form.FormShow(nil);
    AssertEquals(6, Form.spnGenerationen.Value);
    AssertFalse(Form.chkBilder.Visible);
    AssertFalse(Form.chkKekule.Visible);
    AssertFalse(Form.panMarkieren.Visible);
  finally
    Form.Free;
  end;
end;

procedure TGrafikoptionenTests.MarkierungenUndGrenzen;
var
  Form: TForm12;
  Fehler: string;
begin
  Application.Initialize;
  Form := TForm12.Create(nil);
  try
    Form.Konfigurieren(gmVorfahrenVertikal);
    Form.radAlleClick(nil);
    AssertTrue(Form.chkBilder.Checked and Form.chkKekule.Checked and
      Form.chkDatensatzNr.Checked and Form.chkID.Checked and
      Form.chkBeruf.Checked and Form.chkHofname.Checked and
      Form.chkBekenntnis.Checked and Form.chkLeereBoxen.Checked);
    Form.spnGenerationen.Value := 14;
    Form.spnKekule.Value := 25;
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertEquals('', Fehler);
    AssertEquals(14, Form.Ergebnis.Generationen);
    AssertEquals(25, Form.Ergebnis.KekuleStart);
    AssertTrue(Form.Ergebnis.Bilder and Form.Ergebnis.Kekule and
      Form.Ergebnis.LeereBoxen);
    Form.spnGenerationen.Value := 15;
    AssertFalse(Form.Uebernehmen(Fehler));
    AssertTrue(Fehler <> '');
    AssertEquals(14, Form.Ergebnis.Generationen);
    Form.Konfigurieren(gmNachfahrenHorizontal);
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertEquals(15, Form.Ergebnis.Generationen);
    Form.radKeineClick(nil);
    AssertFalse(Form.chkBilder.Checked or Form.chkKekule.Checked or
      Form.chkDatensatzNr.Checked or Form.chkID.Checked or
      Form.chkBeruf.Checked or Form.chkHofname.Checked or
      Form.chkBekenntnis.Checked or Form.chkLeereBoxen.Checked);
  finally
    Form.Free;
  end;
end;

procedure TGrafikoptionenTests.FaecherGrenzenUndAbbruch;
var
  Form: TForm12;
  Fehler: string;
begin
  Application.Initialize;
  Form := TForm12.Create(nil);
  try
    Form.Konfigurieren(gmFaecher);
    Form.radAlleClick(nil);
    Form.spnGenerationen.Value := 8;
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertFalse(Form.Ergebnis.Bilder or Form.Ergebnis.Kekule or
      Form.Ergebnis.DatensatzNr or Form.Ergebnis.ID or
      Form.Ergebnis.Beruf or Form.Ergebnis.Hofname or
      Form.Ergebnis.Bekenntnis or Form.Ergebnis.LeereBoxen);
    Form.spnGenerationen.Value := 9;
    AssertFalse(Form.Uebernehmen(Fehler));
    AssertTrue(Fehler <> '');
    AssertEquals(8, Form.Ergebnis.Generationen);
    Form.sbtAbbruchClick(nil);
    AssertEquals(mrCancel, Form.ModalResult);
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TGrafikoptionenTests);

end.
