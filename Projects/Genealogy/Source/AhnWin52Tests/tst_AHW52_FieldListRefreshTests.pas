unit tst_AHW52_FieldListRefreshTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52FieldListRefresh = class(TTestCase)
  published
    procedure TestPositiveValuesPopulateListsAndClearStaleItems;
    procedure TestEmptyDatasetsProduceEmptyLists;
    procedure TestInvalidIntegerValuePropagatesInOrder;
  end;

implementation

uses
  BufDataset, Classes, Controls, DB, Forms, StdCtrls, SysUtils, AHNOFBParameter, AHW52BufDataset;
type
  TSyntheticValuesDataSet = class(TAHW52BufDataset)
  protected
    procedure LoadBlobIntoBuffer(FieldDef: TFieldDef;
      ABlobBuf: PBufBlobField); override;
  end;

procedure TSyntheticValuesDataSet.LoadBlobIntoBuffer(FieldDef: TFieldDef;
  ABlobBuf: PBufBlobField);
begin
  if ABlobBuf = nil then
    raise Exception.Create('The synthetic blob buffer is missing.');
  raise Exception.CreateFmt('Blob field %s is unsupported in this fixture.',
    [FieldDef.Name]);
end;

function CreateSyntheticValues: TSyntheticValuesDataSet;
begin
  Result := TSyntheticValuesDataSet.Create(nil);
  Result.FieldDefs.Add('VALUE', ftString, 20);
  Result.CreateDataset;
end;

procedure AddListBox(FieldListForm: TForm24; var ListBox: TListBox);
begin
  ListBox := TListBox.Create(FieldListForm);
  ListBox.Parent := FieldListForm;
end;

function CreateFieldListForm: TForm24;
begin
  Result := TForm24.CreateNew(nil);
  AddListBox(Result, Result.lstWert1);
  AddListBox(Result, Result.lstWert2);
  AddListBox(Result, Result.lstWert3);
  AddListBox(Result, Result.lstWert4);
  AddListBox(Result, Result.lstWert5);
  AddListBox(Result, Result.lstWert6);
end;

procedure SeedAllLists(FieldListForm: TForm24);
begin
  FieldListForm.lstWert1.Items.Add('stale');
  FieldListForm.lstWert2.Items.Add('stale');
  FieldListForm.lstWert3.Items.Add('stale');
  FieldListForm.lstWert4.Items.Add('stale');
  FieldListForm.lstWert5.Items.Add('stale');
  FieldListForm.lstWert6.Items.Add('stale');
end;

procedure TTestAHW52FieldListRefresh.
  TestPositiveValuesPopulateListsAndClearStaleItems;
var
  fieldListForm: TForm24;
  nameDataSet: TSyntheticValuesDataSet;
  locationDataSet: TSyntheticValuesDataSet;
  houseNameDataSet: TSyntheticValuesDataSet;
begin
  fieldListForm := CreateFieldListForm;
  nameDataSet := CreateSyntheticValues;
  locationDataSet := CreateSyntheticValues;
  houseNameDataSet := CreateSyntheticValues;
  try
    SeedAllLists(fieldListForm);
    nameDataSet.AppendRecord(['3']);
    nameDataSet.AppendRecord(['0']);
    nameDataSet.AppendRecord(['-2']);
    nameDataSet.AppendRecord(['25']);
    locationDataSet.AppendRecord(['1']);
    locationDataSet.AppendRecord(['44']);
    houseNameDataSet.AppendRecord(['0']);
    houseNameDataSet.AppendRecord(['7']);

    RefreshFieldLists(fieldListForm,
      nameDataSet, nameDataSet.FieldByName('VALUE'),
      locationDataSet, locationDataSet.FieldByName('VALUE'),
      houseNameDataSet, houseNameDataSet.FieldByName('VALUE'));

    AssertEquals(2, fieldListForm.lstWert1.Items.Count);
    AssertEquals('3', fieldListForm.lstWert1.Items[0]);
    AssertEquals('25', fieldListForm.lstWert1.Items[1]);
    AssertEquals(2, fieldListForm.lstWert2.Items.Count);
    AssertEquals('1', fieldListForm.lstWert2.Items[0]);
    AssertEquals('44', fieldListForm.lstWert2.Items[1]);
    AssertEquals(0, fieldListForm.lstWert3.Items.Count);
    AssertEquals(0, fieldListForm.lstWert4.Items.Count);
    AssertEquals(1, fieldListForm.lstWert5.Items.Count);
    AssertEquals('7', fieldListForm.lstWert5.Items[0]);
    AssertEquals(0, fieldListForm.lstWert6.Items.Count);
    AssertTrue(nameDataSet.EOF);
    AssertTrue(locationDataSet.EOF);
    AssertTrue(houseNameDataSet.EOF);
  finally
    fieldListForm.Free;
    nameDataSet.Free;
    locationDataSet.Free;
    houseNameDataSet.Free;
  end;
end;

procedure TTestAHW52FieldListRefresh.TestEmptyDatasetsProduceEmptyLists;
var
  fieldListForm: TForm24;
  nameDataSet: TSyntheticValuesDataSet;
  locationDataSet: TSyntheticValuesDataSet;
  houseNameDataSet: TSyntheticValuesDataSet;
begin
  fieldListForm := CreateFieldListForm;
  nameDataSet := CreateSyntheticValues;
  locationDataSet := CreateSyntheticValues;
  houseNameDataSet := CreateSyntheticValues;
  try
    SeedAllLists(fieldListForm);

    RefreshFieldLists(fieldListForm,
      nameDataSet, nameDataSet.FieldByName('VALUE'),
      locationDataSet, locationDataSet.FieldByName('VALUE'),
      houseNameDataSet, houseNameDataSet.FieldByName('VALUE'));

    AssertEquals(0, fieldListForm.lstWert1.Items.Count);
    AssertEquals(0, fieldListForm.lstWert2.Items.Count);
    AssertEquals(0, fieldListForm.lstWert3.Items.Count);
    AssertEquals(0, fieldListForm.lstWert4.Items.Count);
    AssertEquals(0, fieldListForm.lstWert5.Items.Count);
    AssertEquals(0, fieldListForm.lstWert6.Items.Count);
    AssertTrue(nameDataSet.EOF);
    AssertTrue(locationDataSet.EOF);
    AssertTrue(houseNameDataSet.EOF);
  finally
    fieldListForm.Free;
    nameDataSet.Free;
    locationDataSet.Free;
    houseNameDataSet.Free;
  end;
end;

procedure TTestAHW52FieldListRefresh.TestInvalidIntegerValuePropagatesInOrder;
var
  fieldListForm: TForm24;
  nameDataSet: TSyntheticValuesDataSet;
  locationDataSet: TSyntheticValuesDataSet;
  houseNameDataSet: TSyntheticValuesDataSet;
  conversionRejected: Boolean;
begin
  fieldListForm := CreateFieldListForm;
  nameDataSet := CreateSyntheticValues;
  locationDataSet := CreateSyntheticValues;
  houseNameDataSet := CreateSyntheticValues;
  try
    SeedAllLists(fieldListForm);
    nameDataSet.AppendRecord(['not-an-integer']);
    locationDataSet.Close;
    houseNameDataSet.Close;
    conversionRejected := False;

    try
      RefreshFieldLists(fieldListForm,
        nameDataSet, nameDataSet.FieldByName('VALUE'),
        locationDataSet, locationDataSet.FieldByName('VALUE'),
        houseNameDataSet, houseNameDataSet.FieldByName('VALUE'));
    except
      on E: EConvertError do
        conversionRejected := True;
    end;

    AssertTrue('Invalid integer conversion must propagate.', conversionRejected);
    AssertTrue('lstWert1 should have been cleared.',
      fieldListForm.lstWert1.Items.Count = 0);
    AssertTrue('lstWert2 should have been cleared.',
      fieldListForm.lstWert2.Items.Count = 0);
    AssertTrue('lstWert3 should have been cleared.',
      fieldListForm.lstWert3.Items.Count = 0);
    AssertTrue('lstWert4 should have been cleared.',
      fieldListForm.lstWert4.Items.Count = 0);
    AssertTrue('lstWert5 should have been cleared.',
      fieldListForm.lstWert5.Items.Count = 0);
    AssertTrue('lstWert6 should have been cleared.',
      fieldListForm.lstWert6.Items.Count = 0);
    AssertTrue('Failed conversion should leave the source row current.',
      not nameDataSet.EOF);
    AssertTrue('Later datasets must not be opened after the first failure.',
      not locationDataSet.Active and not houseNameDataSet.Active);
  finally
    fieldListForm.Free;
    nameDataSet.Free;
    locationDataSet.Free;
    houseNameDataSet.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52FieldListRefresh);

end.
