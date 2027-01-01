unit AHW52GrafikoptionenTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TGrafikoptionenTests = class(TTestCase)
  published
    procedure StreamtReferenzKomponenten;
    procedure SichtbarkeitWieDelphi;
    procedure MarkierungenUndGrenzen;
    procedure FaecherGrenzenUndAbbruch;
    procedure LayoutSteuerung;
  end;

implementation

uses
  Forms, Controls, AHNGrafikoptionen;

procedure TGrafikoptionenTests.StreamtReferenzKomponenten;
const
  ReferenceNames: array[0..14] of string = (
    'lblAnzahlGenerationen', 'lblBeginnmitKekNr', 'sbtFertig', 'sbtAbbruch',
    'chkBilder', 'chkKekul233Nr', 'chkDatensatzNr', 'chkID', 'chkBeruf',
    'chkHofname', 'chkBekenntnis', 'panAllemarkieren', 'radAllemarkieren',
    'radMarkierungenl246schen', 'SpinEdit1');
var
  Form: TForm12;
  Name: string;
begin
  Application.Initialize;
  Form := TForm12.Create(nil);
  try
    for Name in ReferenceNames do
      AssertNotNull(Name, Form.FindComponent(Name));
    AssertNotNull('SpinEdit2', Form.FindComponent('SpinEdit2'));
    AssertNotNull('chkLeereBoxenzeichnen', Form.FindComponent('chkLeereBoxenzeichnen'));
  finally
    Form.Free;
  end;
end;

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
    AssertTrue(Form.chkKekul233Nr.Visible);
    AssertTrue(Form.SpinEdit2.Visible);
    AssertFalse(Form.chkLeereBoxenzeichnen.Visible);

    Form.Konfigurieren(gmNachfahrenVertikal);
    Form.FormShow(nil);
    AssertTrue(Form.chkZentriert.Visible);
    AssertTrue(Form.cmbHalbspalten.Visible);
    AssertTrue(Form.chkBilder.Visible);
    AssertFalse(Form.chkKekul233Nr.Visible);
    AssertFalse(Form.lblBeginnmitKekNr.Visible);
    AssertFalse(Form.SpinEdit2.Visible);

    Form.Konfigurieren(gmFaecher);
    Form.FormShow(nil);
    AssertEquals(6, Form.SpinEdit1.Value);
    AssertFalse(Form.chkBilder.Visible);
    AssertFalse(Form.chkKekul233Nr.Visible);
    AssertFalse(Form.panAllemarkieren.Visible);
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
    Form.radAllemarkierenClick(nil);
    AssertTrue(Form.chkBilder.Checked and Form.chkKekul233Nr.Checked and
      Form.chkDatensatzNr.Checked and Form.chkID.Checked and
      Form.chkBeruf.Checked and Form.chkHofname.Checked and
      Form.chkBekenntnis.Checked and Form.chkLeereBoxenzeichnen.Checked);
    Form.SpinEdit1.Value := 14;
    Form.SpinEdit2.Value := 25;
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertEquals('', Fehler);
    AssertEquals(14, Form.Ergebnis.Generationen);
    AssertEquals(25, Form.Ergebnis.KekuleStart);
    AssertTrue(Form.Ergebnis.Bilder and Form.Ergebnis.Kekule and
      Form.Ergebnis.LeereBoxen);
    Form.SpinEdit1.Value := 15;
    AssertFalse(Form.Uebernehmen(Fehler));
    AssertTrue(Fehler <> '');
    AssertEquals(14, Form.Ergebnis.Generationen);
    Form.Konfigurieren(gmNachfahrenHorizontal);
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertEquals(15, Form.Ergebnis.Generationen);
    Form.radMarkierungenl246schenClick(nil);
    AssertFalse(Form.chkBilder.Checked or Form.chkKekul233Nr.Checked or
      Form.chkDatensatzNr.Checked or Form.chkID.Checked or
      Form.chkBeruf.Checked or Form.chkHofname.Checked or
      Form.chkBekenntnis.Checked or Form.chkLeereBoxenzeichnen.Checked);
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
    Form.radAllemarkierenClick(nil);
    Form.SpinEdit1.Value := 8;
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertFalse(Form.Ergebnis.Bilder or Form.Ergebnis.Kekule or
      Form.Ergebnis.DatensatzNr or Form.Ergebnis.ID or
      Form.Ergebnis.Beruf or Form.Ergebnis.Hofname or
      Form.Ergebnis.Bekenntnis or Form.Ergebnis.LeereBoxen);
    Form.SpinEdit1.Value := 9;
    AssertFalse(Form.Uebernehmen(Fehler));
    AssertTrue(Fehler <> '');
    AssertEquals(8, Form.Ergebnis.Generationen);
    Form.sbtAbbruchClick(nil);
    AssertEquals(mrCancel, Form.ModalResult);
  finally
    Form.Free;
  end;
end;

procedure TGrafikoptionenTests.LayoutSteuerung;
var
  Form: TForm12;
  Fehler: string;
  AltZentriert, AltNachfahrenZentriert: Boolean;
  AltHalbspalten, AltNachfahrenHalbspalten: Integer;
begin
  Application.Initialize;
  AltZentriert := gGrafikVorfahrenZentriert;
  AltHalbspalten := gGrafikVorfahrenLueckenHalbspalten;
  AltNachfahrenZentriert := gGrafikNachfahrenZentriert;
  AltNachfahrenHalbspalten := gGrafikNachfahrenLueckenHalbspalten;
  Form := TForm12.Create(nil);
  try
    gGrafikVorfahrenZentriert := False;
    gGrafikVorfahrenLueckenHalbspalten := 1;
    Form.Konfigurieren(gmVorfahrenVertikal);
    Form.FormShow(nil);
    AssertTrue(Form.chkZentriert.Visible);
    AssertTrue(Form.lblHalbspalten.Visible);
    AssertTrue(Form.cmbHalbspalten.Visible);
    AssertFalse(Form.chkZentriert.Checked);
    AssertEquals(1, Form.cmbHalbspalten.ItemIndex);
    AssertTrue(Form.cmbHalbspalten.Enabled);
    Form.chkZentriert.Checked := True;
    Form.chkZentriertClick(nil);
    AssertFalse(Form.cmbHalbspalten.Enabled);
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertTrue(Form.Ergebnis.Zentriert);
    AssertEquals(1, Form.Ergebnis.Halbspalten);
    AssertTrue(gGrafikVorfahrenZentriert);
    AssertEquals(1, gGrafikVorfahrenLueckenHalbspalten);
    Form.Konfigurieren(gmVorfahrenHorizontal);
    Form.FormShow(nil);
    AssertFalse(Form.chkZentriert.Visible);
    AssertFalse(Form.cmbHalbspalten.Visible);
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertFalse(Form.Ergebnis.Zentriert);
    AssertEquals(0, Form.Ergebnis.Halbspalten);
    gGrafikNachfahrenZentriert := False;
    gGrafikNachfahrenLueckenHalbspalten := 2;
    Form.Konfigurieren(gmNachfahrenHorizontal);
    Form.FormShow(nil);
    AssertTrue(Form.chkZentriert.Visible);
    AssertFalse(Form.chkZentriert.Checked);
    AssertEquals(2, Form.cmbHalbspalten.ItemIndex);
    Form.chkZentriert.Checked := True;
    AssertTrue(Form.Uebernehmen(Fehler));
    AssertTrue(Form.Ergebnis.Zentriert);
    AssertEquals(2, Form.Ergebnis.Halbspalten);
    AssertTrue(gGrafikNachfahrenZentriert);
    AssertEquals(2, gGrafikNachfahrenLueckenHalbspalten);
  finally
    Form.Free;
    gGrafikVorfahrenZentriert := AltZentriert;
    gGrafikVorfahrenLueckenHalbspalten := AltHalbspalten;
    gGrafikNachfahrenZentriert := AltNachfahrenZentriert;
    gGrafikNachfahrenLueckenHalbspalten := AltNachfahrenHalbspalten;
  end;
end;

initialization
  RegisterTest(TGrafikoptionenTests);

end.
