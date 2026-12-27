unit AHW52RelationshipsFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHW52RelationshipsFrame, fpcunit, testregistry;

type
  TTestAHW52RelationshipsFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsRelationshipsFrameAndPreservesBindings;
    procedure TestDayFieldsAllowModifiersAndNumbers;
  end;

implementation

uses
  Classes, DB, BufDataset, DBCtrls, StdCtrls, Forms, frmAhnenWinMain;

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
  Main: TForm1;
  Data: TBufDataset;
  Source: TDataSource;
  Fields: array[0..2] of TDBComboBox;
  I, J: Integer;
begin
  Application.Initialize;
  Main := TForm1.Create(nil);
  Data := TBufDataset.Create(nil);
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
    Fields[0] := Main.RelationshipsFrame.DBEdit35;
    Fields[1] := Main.RelationshipsFrame.DBEdit39;
    Fields[2] := Main.RelationshipsFrame.DBEdit61;
    for I := 0 to High(Fields) do
    begin
      Fields[I].DataSource := Source;
      AssertEquals(Ord(csDropDown), Ord(Fields[I].Style));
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
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('TabSheet4 should stream its production relationships frame.',
      Assigned(mainForm.RelationshipsFrame));
    AssertTrue('The relationships frame should be parented by TabSheet4.',
      mainForm.RelationshipsFrame.Parent = mainForm.TabSheet4);
    AssertEquals('The relationships tab caption should remain unchanged.',
      'Ehen u.a.', mainForm.TabSheet4.Caption);
    AssertEquals('The relationships tab image index should remain unchanged.',
      3, mainForm.TabSheet4.ImageIndex);
    AssertEquals('The frame should own the original 37 tab controls.',
      37, mainForm.RelationshipsFrame.ComponentCount);
    AssertEquals('The spouse grid should retain its original horizontal position.',
      55, mainForm.RelationshipsFrame.StringGrid3.Left);
    AssertEquals('The spouse grid should retain its original width.',
      531, mainForm.RelationshipsFrame.StringGrid3.Width);
    AssertEquals('The church marriage day should retain its field binding.',
      'Htag', mainForm.RelationshipsFrame.DBEdit35.DataField);
    AssertEquals('The church marriage month should retain its field binding.',
      'Hmonat', mainForm.RelationshipsFrame.DBEdit36.DataField);
    AssertEquals('The church marriage year should retain its field binding.',
      'Hjahr', mainForm.RelationshipsFrame.DBEdit37.DataField);
    AssertEquals('The church witnesses should retain their field binding.',
      'Trauz', mainForm.RelationshipsFrame.DBEdit38.DataField);
    AssertEquals('The civil marriage day should retain its field binding.',
      'Satag', mainForm.RelationshipsFrame.DBEdit39.DataField);
    AssertEquals('The civil marriage month should retain its field binding.',
      'Samonat', mainForm.RelationshipsFrame.DBEdit41.DataField);
    AssertEquals('The civil marriage year should retain its field binding.',
      'Sajahr', mainForm.RelationshipsFrame.DBEdit45.DataField);
    AssertEquals('The civil witnesses should retain their field binding.',
      'Satrauz', mainForm.RelationshipsFrame.DBEdit46.DataField);
    AssertEquals('The relationship type should retain its field binding.',
      'Verbind', mainForm.RelationshipsFrame.DBComboBox1.DataField);
    AssertEquals('The separation day should retain its field binding.',
      'Schtag', mainForm.RelationshipsFrame.DBEdit61.DataField);
    AssertEquals('The separation month should retain its field binding.',
      'Schmonat', mainForm.RelationshipsFrame.DBEdit62.DataField);
    AssertEquals('The separation year should retain its field binding.',
      'Schjahr', mainForm.RelationshipsFrame.DBEdit63.DataField);
    AssertEquals('MM', mainForm.RelationshipsFrame.DBEdit36.TextHint);
    AssertEquals('MM', mainForm.RelationshipsFrame.DBEdit41.TextHint);
    AssertEquals('MM', mainForm.RelationshipsFrame.DBEdit62.TextHint);
    AssertEquals('JJJJ', mainForm.RelationshipsFrame.DBEdit37.TextHint);
    AssertEquals('JJJJ', mainForm.RelationshipsFrame.DBEdit45.TextHint);
    AssertEquals('JJJJ', mainForm.RelationshipsFrame.DBEdit63.TextHint);
    AssertEquals('Trauzeugen eingeben', mainForm.RelationshipsFrame.DBEdit38.TextHint);
    AssertEquals('Trauzeugen eingeben', mainForm.RelationshipsFrame.DBEdit46.TextHint);
    AssertTrue('The spouse-grid click event should belong to the frame.',
      mainForm.RelationshipsFrame.StringGrid3.OnClick =
        @mainForm.RelationshipsFrame.StringGrid3Click);
    AssertTrue('The church-marriage year exit event should belong to the frame.',
      mainForm.RelationshipsFrame.DBEdit37.OnExit =
        @mainForm.RelationshipsFrame.DBEdit37Exit);
    AssertTrue('The civil-marriage year exit event should belong to the frame.',
      mainForm.RelationshipsFrame.DBEdit45.OnExit =
        @mainForm.RelationshipsFrame.DBEdit45Exit);
    AssertTrue('The separation-year exit event should belong to the frame.',
      mainForm.RelationshipsFrame.DBEdit63.OnExit =
        @mainForm.RelationshipsFrame.DBEdit63Exit);
    AssertTrue('The relationship-type exit event should belong to the frame.',
      mainForm.RelationshipsFrame.DBComboBox1.OnExit =
        @mainForm.RelationshipsFrame.DBComboBox1Exit);
    AssertTrue('The church-marriage date combo should retain its exit event.',
      mainForm.RelationshipsFrame.ComboBox20.OnExit =
        @mainForm.RelationshipsFrame.ComboBox20Exit);
    AssertTrue('The civil-marriage date combo should retain its exit event.',
      mainForm.RelationshipsFrame.ComboBox21.OnExit =
        @mainForm.RelationshipsFrame.ComboBox20Exit);
    AssertTrue('The separation date combo should retain its exit event.',
      mainForm.RelationshipsFrame.ComboBox22.OnExit =
        @mainForm.RelationshipsFrame.ComboBox20Exit);
    AssertTrue('The church-witness combo should retain its exit event.',
      mainForm.RelationshipsFrame.ComboBox23.OnExit =
        @mainForm.RelationshipsFrame.ComboBox11Exit);
    AssertTrue('The civil-witness combo should retain its exit event.',
      mainForm.RelationshipsFrame.ComboBox24.OnExit =
        @mainForm.RelationshipsFrame.ComboBox11Exit);
    AssertTrue('The separation-source combo should retain its exit event.',
      mainForm.RelationshipsFrame.ComboBox25.OnExit =
        @mainForm.RelationshipsFrame.ComboBox11Exit);
    AssertTrue('Tab enter should dispatch through the relationships frame.',
      mainForm.TabSheet4.OnEnter =
        @mainForm.RelationshipsFrame.TabSheet4Enter);
    AssertTrue('Tab exit should dispatch through the relationships frame.',
      mainForm.TabSheet4.OnExit =
        @mainForm.RelationshipsFrame.TabSheet4Exit);
    AssertTrue('Tab show should dispatch through the relationships frame.',
      mainForm.TabSheet4.OnShow =
        @mainForm.RelationshipsFrame.TabSheet4Show);
  finally
    mainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52RelationshipsFrame);

end.
