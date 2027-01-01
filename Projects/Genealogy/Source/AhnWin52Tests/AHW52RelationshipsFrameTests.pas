unit AHW52RelationshipsFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHNEhe, fpcunit, testregistry;

type
  TTestAHW52RelationshipsFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsRelationshipsFrameAndPreservesBindings;
    procedure TestDayFieldsAllowModifiersAndNumbers;
  end;

implementation

uses
  Classes, DB, BufDataset, DBCtrls, Menus, StdCtrls, Forms,
  AHNHauptfenster, AHW52BufDataset;
type
  TDayComboProbe = class(TDBComboBox)
  public
    procedure EnterText(const AValue: string; ASelect: Boolean);
  end;

procedure TDayComboProbe.EnterText(const AValue: string; ASelect: Boolean);
begin
  if ASelect then
  begin
    ItemIndex := Items.IndexOf(AValue);
    Select;
  end
  else
    Text := AValue;
  Change;
  Application.ProcessMessages;
  EditingDone;
end;

procedure TTestAHW52RelationshipsFrame.TestDayFieldsAllowModifiersAndNumbers;
const
  Codes: array[0..6] of string = ('vo', 'na', 'ab', 'ca', 'um', 'gs', 'er');
var
  Main: TAHNHauptfenster;
  Data: TBufDataset;
  Source: TDataSource;
  Fields: array[0..2] of TDBComboBox;
  I, J: Integer;
begin
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  Data := TAHW52BufDataset.Create(nil);
  Source := TDataSource.Create(nil);
  try
    for I := 0 to 2 do
      case I of
        0: Data.FieldDefs.Add('Htag', ftString, 2);
        1: Data.FieldDefs.Add('Satag', ftString, 2);
        2: Data.FieldDefs.Add('Schtag', ftString, 2);
      end;
    Data.CreateDataset;
    Data.Append;
    Data.Post;
    Source.DataSet := Data;
    Fields[0] := Main.EheFrame.dbeHtag;
    Fields[1] := Main.EheFrame.dbeSatag;
    Fields[2] := Main.EheFrame.dbeSchtag;
    for I := 0 to High(Fields) do
    begin
      Fields[I].DataSource := Source;
      AssertEquals(Ord(csOwnerDrawEditableFixed), Ord(Fields[I].Style));
      for J := 0 to High(Codes) do
        AssertTrue(Fields[I].Name + ': ' + Codes[J],
          Fields[I].Items.IndexOf(Codes[J]) >= 0);
      TDayComboProbe(Fields[I]).EnterText('gs', True);
      Data.CheckBrowseMode;
      AssertEquals('gs', Data.FieldByName(Fields[I].DataField).AsString);
      TDayComboProbe(Fields[I]).EnterText('23', False);
      Data.CheckBrowseMode;
      AssertEquals('23', Data.FieldByName(Fields[I].DataField).AsString);
    end;
  finally
    Main.Free;
    Source.Free;
    Data.Free;
  end;
end;

procedure TTestAHW52RelationshipsFrame.
  TestMainFormStreamsRelationshipsFrameAndPreservesBindings;
var
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    AssertTrue('TabSheet4 should stream its production relationships frame.',
      Assigned(mainForm.EheFrame));
    AssertTrue('The relationships frame should be parented by TabSheet4.',
      mainForm.EheFrame.Parent = mainForm.Tabs[3]);
    AssertEquals('The relationships tab caption should remain unchanged.',
      'Ehen u.a.', mainForm.Tabs[3].Caption);
    AssertEquals('The relationships tab image index should remain unchanged.',
      3, mainForm.Tabs[3].ImageIndex);
    AssertEquals('The frame should own the original 38 tab controls.',
      42, mainForm.EheFrame.ComponentCount);
    AssertTrue('The frame should own the reference relationship DataSource.',
      mainForm.EheFrame.FindComponent('dscEhe') is TDataSource);
    AssertTrue('The DB fields should be bound to the frame DataSource.',
      mainForm.EheFrame.dbeHtag.DataSource = mainForm.EheFrame.dscEhe);
    AssertTrue('The family-name virtual field has its person DataSource.',
      mainForm.EheFrame.dbeFamilienname.DataSource =
        mainForm.EheFrame.dscFamilienname);
    AssertTrue('The family-name overflow indicator is streamed.',
      mainForm.EheFrame.dbeFamilienname.Warnungsrahmen =
        mainForm.EheFrame.shpFamiliennameWarnung);
    AssertEquals('The spouse grid should retain its original horizontal position.',
      55, mainForm.EheFrame.grdPartner.Left);
    AssertEquals('The spouse grid should retain its original width.',
      531, mainForm.EheFrame.grdPartner.Width);
    AssertEquals('The church marriage day should retain its field binding.',
      'Htag', mainForm.EheFrame.dbeHtag.DataField);
    AssertEquals('The church marriage month should retain its field binding.',
      'Hmonat', mainForm.EheFrame.dbeHmonat.DataField);
    AssertEquals('The church marriage year should retain its field binding.',
      'Hjahr', mainForm.EheFrame.dbeHjahr.DataField);
    AssertEquals('The church witnesses should retain their field binding.',
      'Trauz', mainForm.EheFrame.dbeTrauz.DataField);
    AssertEquals('The civil marriage day should retain its field binding.',
      'Satag', mainForm.EheFrame.dbeSatag.DataField);
    AssertEquals('The civil marriage month should retain its field binding.',
      'Samonat', mainForm.EheFrame.dbeSamonat.DataField);
    AssertEquals('The civil marriage year should retain its field binding.',
      'Sajahr', mainForm.EheFrame.dbeSajahr.DataField);
    AssertEquals('The civil witnesses should retain their field binding.',
      'Satrauz', mainForm.EheFrame.dbeSatrauz.DataField);
    AssertTrue('The church witness field should expose reference actions.',
      (mainForm.EheFrame.dbeTrauz.PopupMenu <> nil) and
      Assigned(mainForm.EheFrame.dbeTrauz.OnPersonenReferenzAktion));
    AssertTrue('The civil witness field should expose reference actions.',
      (mainForm.EheFrame.dbeSatrauz.PopupMenu <> nil) and
      Assigned(mainForm.EheFrame.dbeSatrauz.OnPersonenReferenzAktion));
    AssertEquals('The witness menu should offer choose, create, jump and remove.',
      5, mainForm.EheFrame.dbeTrauz.PopupMenu.Items.Count);
    AssertEquals('The relationship type should retain its field binding.',
      'Verbind', mainForm.EheFrame.dbcVerbind.DataField);
    AssertEquals('The separation day should retain its field binding.',
      'Schtag', mainForm.EheFrame.dbeSchtag.DataField);
    AssertEquals('The separation month should retain its field binding.',
      'Schmonat', mainForm.EheFrame.dbeSchmonat.DataField);
    AssertEquals('The separation year should retain its field binding.',
      'Schjahr', mainForm.EheFrame.dbeSchjahr.DataField);
    AssertEquals('MM', mainForm.EheFrame.dbeHmonat.TextHint);
    AssertEquals('MM', mainForm.EheFrame.dbeSamonat.TextHint);
    AssertEquals('MM', mainForm.EheFrame.dbeSchmonat.TextHint);
    AssertEquals('JJJJ', mainForm.EheFrame.dbeHjahr.TextHint);
    AssertEquals('JJJJ', mainForm.EheFrame.dbeSajahr.TextHint);
    AssertEquals('JJJJ', mainForm.EheFrame.dbeSchjahr.TextHint);
    AssertEquals('Trauzeugen eingeben', mainForm.EheFrame.dbeTrauz.TextHint);
    AssertEquals('Trauzeugen eingeben', mainForm.EheFrame.dbeSatrauz.TextHint);
    AssertEquals('Kirchlichen Heiratsort eingeben',
      mainForm.EheFrame.cmbWert20.TextHint);
    AssertEquals('Standesamtort eingeben',
      mainForm.EheFrame.cmbWert21.TextHint);
    AssertEquals('Scheidungsort eingeben',
      mainForm.EheFrame.cmbWert22.TextHint);
    AssertTrue('The spouse-grid click event should belong to the frame.',
      mainForm.EheFrame.grdPartner.OnClick =
        @mainForm.EheFrame.grdPartnerClick);
    AssertTrue('The church-marriage year exit event should belong to the frame.',
      mainForm.EheFrame.dbeHjahr.OnExit =
        @mainForm.EheFrame.HjahrExit);
    AssertTrue('The civil-marriage year exit event should belong to the frame.',
      mainForm.EheFrame.dbeSajahr.OnExit =
        @mainForm.EheFrame.SajahrExit);
    AssertTrue('The separation-year exit event should belong to the frame.',
      mainForm.EheFrame.dbeSchjahr.OnExit =
        @mainForm.EheFrame.SchjahrExit);
    AssertTrue('The relationship-type exit event should belong to the frame.',
      mainForm.EheFrame.dbcVerbind.OnExit =
        @mainForm.EheFrame.VerbindExit);
    AssertTrue('The church-marriage date combo should retain its exit event.',
      mainForm.EheFrame.cmbWert20.OnExit =
        @mainForm.EheFrame.HeiratsortExit);
    AssertTrue('The civil-marriage date combo should retain its exit event.',
      mainForm.EheFrame.cmbWert21.OnExit =
        @mainForm.EheFrame.StandesamtortExit);
    AssertTrue('The separation date combo should retain its exit event.',
      mainForm.EheFrame.cmbWert22.OnExit =
        @mainForm.EheFrame.ScheidungsortExit);
    AssertTrue('The church-witness combo should retain its exit event.',
      mainForm.EheFrame.cmbWert23.OnExit =
        @mainForm.EheFrame.HeiratsquelleExit);
    AssertTrue('The civil-witness combo should retain its exit event.',
      mainForm.EheFrame.cmbWert24.OnExit =
        @mainForm.EheFrame.StandesamtsquelleExit);
    AssertTrue('The separation-source combo should retain its exit event.',
      mainForm.EheFrame.cmbWert25.OnExit =
        @mainForm.EheFrame.ScheidungsquelleExit);
    AssertTrue('Tab enter should dispatch through the relationships frame.',
      mainForm.Tabs[3].OnEnter =
        @mainForm.EheFrame.TabSheet4Enter);
    AssertTrue('Tab exit should dispatch through the relationships frame.',
      mainForm.Tabs[3].OnExit =
        @mainForm.EheFrame.TabSheet4Exit);
    AssertTrue('Tab show should dispatch through the relationships frame.',
      mainForm.Tabs[3].OnShow =
        @mainForm.EheFrame.TabSheet4Show);
  finally
    mainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52RelationshipsFrame);

end.
