unit AHW52CodeComboTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52CodeCombo = class(TTestCase)
  published
    procedure TestDescriptionsCoverReferenceCodes;
    procedure TestFramesUseTwoColumnCodeCombos;
    procedure TestCodeComboColumnsAndEditableText;
    procedure TestMainWindowIsNotLockedByCodeComboAutoSizing;
  end;

implementation

uses
  Classes, SysUtils, StdCtrls, DBCtrls, Forms, AHNCodeCombo,
  AHNHauptfenster, AHNBearbeiten, AHNDetails,
  AHNEhe;

procedure TTestAHW52CodeCombo.TestDescriptionsCoverReferenceCodes;
var
  Combo: TGeschlechtComboBox;
  CodeText, Description: string;
begin
  AssertEquals('evangelisch', BekenntnisBeschreibung('ev'));
  AssertEquals('römisch-katholisch', BekenntnisBeschreibung('rk'));
  AssertEquals('Zeugen Jehovas', BekenntnisBeschreibung('zj'));
  AssertEquals('ev', BekenntnisKuerzel('Evangelisch'));
  AssertEquals('rk', BekenntnisKuerzel('römisch-katholisch'));

  Combo := TGeschlechtComboBox.Create(nil);
  try
    Combo.EintraegeAktualisieren;
    Combo.SpaltenErmitteln(Combo.Items.IndexOf('m'), CodeText, Description);
    AssertEquals('m', CodeText);
    AssertEquals('männlich', Description);
    Combo.SpaltenErmitteln(Combo.Items.IndexOf('w'), CodeText, Description);
    AssertEquals('weiblich', Description);
    Combo.SpaltenErmitteln(Combo.Items.IndexOf('d'), CodeText, Description);
    AssertEquals('divers', Description);
    Combo.SpaltenErmitteln(Combo.Items.IndexOf(''), CodeText, Description);
    AssertEquals('( )', CodeText);
    AssertEquals('unbekannt', Description);
  finally
    Combo.Free;
  end;
end;

procedure TTestAHW52CodeCombo.TestFramesUseTwoColumnCodeCombos;

  procedure CheckCombo(C: TDBComboBox; AClass: TClass;
    const AField: string);
  begin
    AssertTrue(C.Name + ' should be ' + AClass.ClassName,
      C.InheritsFrom(AClass));
    AssertEquals(C.Name + ' style', Ord(csOwnerDrawEditableFixed),
      Ord(C.Style));
    AssertTrue(C.Name + ' draw handler', Assigned(C.OnDrawItem));
    AssertEquals(C.Name + ' data field', AField, C.DataField);
    AssertTrue(C.Name + ' dropdown width', C.ItemWidth >= C.Width);
  end;

var
  Main: TAHNHauptfenster;
begin
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    CheckCombo(Main.BearbeitenFrame.dbeGeschlecht, TGeschlechtComboBox,
      'Geschlecht');
    CheckCombo(Main.BearbeitenFrame.dbeGebtag, TDatumTagComboBox, 'Gebtag');
    CheckCombo(Main.BearbeitenFrame.dbeTauftag, TDatumTagComboBox, 'Tauftag');
    CheckCombo(Main.BearbeitenFrame.dbeSttag, TDatumTagComboBox, 'Sttag');
    CheckCombo(Main.BearbeitenFrame.dbeBegtag, TDatumTagComboBox, 'Begtag');
    CheckCombo(Main.BearbeitenFrame.dbcReligion, TReligionComboBox,
      'Religion');
    CheckCombo(Main.BearbeitenFrame.dbcKistat, TAdoptionComboBox, 'Kistat');
    AssertTrue('Religion items should be filled.',
      Main.BearbeitenFrame.dbcReligion.Items.IndexOf('ev') >= 0);
    AssertTrue('Day items should be filled.',
      Main.BearbeitenFrame.dbeGebtag.Items.IndexOf('ca') >= 0);
    AssertTrue('Adoption items should include VM.',
      Main.BearbeitenFrame.dbcKistat.Items.IndexOf('VM') >= 0);

    CheckCombo(Main.DetailsFrame.dbeGeschlecht, TGeschlechtComboBox,
      'Geschlecht');
    CheckCombo(Main.DetailsFrame.dbcReligion, TReligionComboBox,
      'Religion');
    CheckCombo(Main.DetailsFrame.dbeGebtag, TDatumTagComboBox, 'Gebtag');
    CheckCombo(Main.DetailsFrame.dbeTauftag, TDatumTagComboBox,
      'Tauftag');
    CheckCombo(Main.DetailsFrame.dbeSttag, TDatumTagComboBox, 'Sttag');
    CheckCombo(Main.DetailsFrame.dbeBegtag, TDatumTagComboBox, 'Begtag');

    CheckCombo(Main.EheFrame.dbeHtag, TDatumTagComboBox, 'Htag');
    CheckCombo(Main.EheFrame.dbeSatag, TDatumTagComboBox, 'Satag');
    CheckCombo(Main.EheFrame.dbeSchtag, TDatumTagComboBox, 'Schtag');
  finally
    Main.Free;
  end;
end;

procedure TTestAHW52CodeCombo.TestCodeComboColumnsAndEditableText;
var
  Combo: TCodeComboBox;
  CodeText, Description: string;

  procedure CheckDatumTag(ACombo: TDatumTagComboBox; const ACode,
    AExpected: string);
  begin
    ACombo.SpaltenErmitteln(ACombo.Items.IndexOf(ACode), CodeText, Description);
    AssertEquals(ACode, CodeText);
    AssertEquals(AExpected, Description);
  end;

  procedure CheckAdoption(ACombo: TAdoptionComboBox; const ACode,
    AExpectedCode, AExpectedDescription: string);
  begin
    ACombo.SpaltenErmitteln(ACombo.Items.IndexOf(ACode), CodeText, Description);
    AssertEquals(AExpectedCode, CodeText);
    AssertEquals(AExpectedDescription, Description);
  end;

begin
  Application.Initialize;
  Combo := TReligionComboBox.Create(nil);
  try
    Combo.EintraegeAktualisieren;
    AssertEquals(28, Combo.Items.Count);
    Combo.SpaltenErmitteln(Combo.Items.IndexOf('ev'), CodeText, Description);
    AssertEquals('ev', CodeText);
    AssertEquals('evangelisch', Description);
    Combo.SpaltenErmitteln(Combo.Items.IndexOf('rk'), CodeText, Description);
    AssertEquals('rk', CodeText);
    AssertEquals('römisch-katholisch', Description);
  finally
    Combo.Free;
  end;

  Combo := TDatumTagComboBox.Create(nil);
  try
    Combo.EintraegeAktualisieren;
    AssertEquals(7, Combo.Items.Count);
    CheckDatumTag(TDatumTagComboBox(Combo), 'vo', 'vor');
    CheckDatumTag(TDatumTagComboBox(Combo), 'na', 'nach');
    CheckDatumTag(TDatumTagComboBox(Combo), 'ab', 'ab');
    CheckDatumTag(TDatumTagComboBox(Combo), 'ca', 'ungefähr');
    CheckDatumTag(TDatumTagComboBox(Combo), 'um', 'ungefähr');
    CheckDatumTag(TDatumTagComboBox(Combo), 'gs', 'geschätzt');
    CheckDatumTag(TDatumTagComboBox(Combo), 'er', 'errechnet');
    Combo.Text := '23';
    AssertEquals('23', Combo.Text);
    Combo.Text := 'gs';
    AssertEquals('gs', Combo.Text);
  finally
    Combo.Free;
  end;

  Combo := TAdoptionComboBox.Create(nil);
  try
    Combo.EintraegeAktualisieren;
    AssertEquals(4, Combo.Items.Count);
    CheckAdoption(TAdoptionComboBox(Combo), 'V', 'V', 'Vater');
    CheckAdoption(TAdoptionComboBox(Combo), 'M', 'M', 'Mutter');
    CheckAdoption(TAdoptionComboBox(Combo), 'VM', 'VM', 'Vater und Mutter');
    CheckAdoption(TAdoptionComboBox(Combo), '', '( )',
      'keine Adoption erfasst');
  finally
    Combo.Free;
  end;
end;

procedure TTestAHW52CodeCombo.TestMainWindowIsNotLockedByCodeComboAutoSizing;
var
  Main: TAHNHauptfenster;
  Report: string;
begin
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Report := Main.AutoSizeDelayedReport;
    AssertFalse('Main window auto sizing must not stay locked: ' + Report,
      Pos('FAutoSizingLockCount', Report) > 0);
    Main.Show;
    AssertTrue('Main window must be showable.', Main.Showing);
  finally
    Main.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52CodeCombo);

end.
