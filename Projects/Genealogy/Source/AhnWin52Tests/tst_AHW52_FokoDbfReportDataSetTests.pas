unit tst_AHW52_FokoDbfReportDataSetTests;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses
  fpcunit, testregistry, Classes, SysUtils, DB, AHNDatenmodul, AHNFokoDaten;

type
  TTestAHW52FokoDbfReportDataSet = class(TTestCase)
  private
    procedure WriteSyntheticDbf(const AFileName: string; ACodePage: Byte;
      ARecordCount: Integer; AFieldCount: Integer = 14);
    function NewSyntheticDbfName: string;
  published
    procedure TestConvertsCp437AndLeavesSourceUnchanged;
    procedure TestEditorDataSetIncludesHiddenRecordNumber;
    procedure TestDeleteMarksRowAndRejectsInvalidRequests;
    procedure TestRejectsUnsupportedCodePage;
    procedure TestRejectsUnsupportedSchema;
    procedure TestAcceptsEmptyTableAsReadOnly;
    procedure TestMissingFileRaisesExplicitError;
  end;

implementation

const
  FieldNames: array[0..13] of ShortString = (
    'GV', 'MNR', 'NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT',
    'TER', 'MK', 'VON', 'BIS', 'ZTRL', 'KORRDAT', 'STD');
  FieldSizes: array[0..13] of Byte = (
    3, 4, 32, 2, 3, 6, 24, 3, 2, 4, 4, 1, 8, 1);
  DbHeaderSize = 32;
  DbFieldDescriptorSize = 32;

procedure WriteLittleEndian(Stream: TStream; Value: Cardinal; ByteCount: Byte);
var
  Bytes: array[0..3] of Byte;
  Index: Integer;
begin
  for Index := 0 to ByteCount - 1 do
  begin
    Bytes[Index] := Value and $FF;
    Value := Value shr 8;
  end;
  Stream.WriteBuffer(Bytes, ByteCount);
end;

procedure WriteRecord(Stream: TStream;
  const Values: array of RawByteString);
var
  FieldIndex: Integer;
  Padding: RawByteString;
  Value: RawByteString;
  DeletedFlag: Byte;
begin
  DeletedFlag := Ord(' ');
  Stream.WriteBuffer(DeletedFlag, SizeOf(DeletedFlag));
  for FieldIndex := Low(FieldSizes) to High(FieldSizes) do
  begin
    Value := Values[FieldIndex];
    if Length(Value) > FieldSizes[FieldIndex] then
      raise Exception.CreateFmt('Synthetic field "%s" exceeds its DBF width.',
        [FieldNames[FieldIndex]]);
    if Value <> '' then
      Stream.WriteBuffer(Value[1], Length(Value));
    Padding := StringOfChar(' ', FieldSizes[FieldIndex] - Length(Value));
    if Padding <> '' then
      Stream.WriteBuffer(Padding[1], Length(Padding));
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.WriteSyntheticDbf(
  const AFileName: string; ACodePage: Byte; ARecordCount: Integer;
  AFieldCount: Integer);
var
  Header: array[0..DbHeaderSize - 1] of Byte;
  Descriptor: array[0..DbFieldDescriptorSize - 1] of Byte;
  Stream: TFileStream;
  FieldIndex, CharacterIndex: Integer;
  HeaderLength, RecordLength: Cardinal;
  EndOfFields: Byte;
  EndOfFileMarker: Byte;
  Values: array[0..13] of RawByteString;
begin
  HeaderLength := DbHeaderSize + AFieldCount *
    DbFieldDescriptorSize + 1;
  RecordLength := 1;
  for FieldIndex := Low(FieldSizes) to AFieldCount - 1 do
    Inc(RecordLength, FieldSizes[FieldIndex]);

  Header[0] := 0;
  FillChar(Header, SizeOf(Header), 0);
  Header[0] := $03;
  Header[1] := 126;
  Header[2] := 12;
  Header[3] := 8;
  Header[29] := ACodePage;

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    Stream.WriteBuffer(Header, SizeOf(Header));
    WriteLittleEndian(Stream, ARecordCount, 4);
    Stream.Position := 8;
    WriteLittleEndian(Stream, HeaderLength, 2);
    WriteLittleEndian(Stream, RecordLength, 2);
    Stream.Position := DbHeaderSize;

    for FieldIndex := Low(FieldNames) to AFieldCount - 1 do
    begin
      Descriptor[0] := 0;
      FillChar(Descriptor, SizeOf(Descriptor), 0);
      for CharacterIndex := 1 to Length(FieldNames[FieldIndex]) do
        Descriptor[CharacterIndex - 1] :=
          Ord(FieldNames[FieldIndex][CharacterIndex]);
      Descriptor[11] := Ord('C');
      Descriptor[16] := FieldSizes[FieldIndex];
      Stream.WriteBuffer(Descriptor, SizeOf(Descriptor));
    end;
    EndOfFields := $0D;
    Stream.WriteBuffer(EndOfFields, SizeOf(EndOfFields));

    if ARecordCount > 0 then
    begin
      Values[0] := 'DE';
      Values[1] := '0001';
      Values[2] := 'M' + #$81 + 'ller ' + #$8E + 'nne';
      Values[3] := '01';
      Values[4] := 'DE';
      Values[5] := '12345';
      Values[6] := 'K' + #$94 + 'ln';
      Values[7] := '01';
      Values[8] := 'A';
      Values[9] := 'vo.r';
      Values[10] := '1950';
      Values[11] := '1';
      Values[12] := '20261208';
      Values[13] := 'A';
      WriteRecord(Stream, Values);
    end;

    if ARecordCount > 1 then
    begin
      Values[0] := 'CH';
      Values[1] := '0002';
      Values[2] := 'Beispiel';
      Values[3] := '02';
      Values[4] := 'CH';
      Values[5] := '8000';
      Values[6] := 'Z' + #$81 + 'rich';
      Values[7] := '02';
      Values[8] := 'B';
      Values[9] := '1900';
      Values[10] := '2000';
      Values[11] := '2';
      Values[12] := '20261208';
      Values[13] := 'B';
      WriteRecord(Stream, Values);
    end;

    EndOfFileMarker := $1A;
    Stream.WriteBuffer(EndOfFileMarker, SizeOf(EndOfFileMarker));
  finally
    Stream.Free;
  end;
end;

function TTestAHW52FokoDbfReportDataSet.NewSyntheticDbfName: string;
var
  TempDirectory: string;
  Id: TGUID;
begin
  if CreateGUID(Id) <> 0 then
    raise Exception.Create('Unable to allocate a unique synthetic DBF path.');
  TempDirectory := IncludeTrailingPathDelimiter(GetTempDir) +
    'AhnWin52-FokoDbf-' + GUIDToString(Id);
  if not ForceDirectories(TempDirectory) then
    raise Exception.CreateFmt('Unable to create temporary directory "%s".',
      [TempDirectory]);
  Result := IncludeTrailingPathDelimiter(TempDirectory) + 'FOKO.DBF';
end;

procedure TTestAHW52FokoDbfReportDataSet.TestConvertsCp437AndLeavesSourceUnchanged;
var
  DataSet: TDataSet;
  FileName: string;
  Stream: TFileStream;
  BeforeRead, AfterRead: RawByteString;
  DirectoryName: string;
  Search: TSearchRec;
  SearchResult, FileCount: Integer;
begin
  FileName := NewSyntheticDbfName;
  DataSet := nil;
  try
    WriteSyntheticDbf(FileName, $0F, 2);
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      BeforeRead := '';
      SetLength(BeforeRead, Stream.Size);
      Stream.ReadBuffer(BeforeRead[1], Length(BeforeRead));
    finally
      Stream.Free;
    end;

    DataSet := TDataModule2.OpenFokoReportData(FileName);
    AssertTrue('The report snapshot should be active.', DataSet.Active);
    AssertEquals('Table20', DataSet.Name);
    AssertFalse('The report snapshot must not be editable.', DataSet.CanModify);
    AssertEquals(2, DataSet.RecordCount);
    AssertEquals('The DataModule must expose report text as UTF-8.',
      CP_UTF8, TStringField(DataSet.FieldByName('NAME')).CodePage);
    AssertEquals('Müller Änne', DataSet.FieldByName('NAME').AsString);
    AssertEquals('Köln', DataSet.FieldByName('ORT').AsString);
    AssertEquals('vo.r', DataSet.FieldByName('VON').AsString);
    DataSet.Next;
    AssertEquals('Beispiel', DataSet.FieldByName('NAME').AsString);
    AssertEquals('Zürich', DataSet.FieldByName('ORT').AsString);

    try
      DataSet.Edit;
      Fail('The report snapshot must reject edit mode.');
    except
      on E: EDatabaseError do ;
    end;

    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      AfterRead := '';
      SetLength(AfterRead, Stream.Size);
      Stream.ReadBuffer(AfterRead[1], Length(AfterRead));
    finally
      Stream.Free;
    end;
    AssertEquals('Read-only access must leave the DBF bytes unchanged.',
      BeforeRead, AfterRead);
    FileCount := 0;
    SearchResult := FindFirst(
      IncludeTrailingPathDelimiter(ExtractFileDir(FileName)) + '*',
      faAnyFile, Search);
    try
      while SearchResult = 0 do
      begin
        if (Search.Name <> '.') and (Search.Name <> '..') then
        begin
          Inc(FileCount);
          AssertEquals('Read-only access must not create sidecars.',
            ExtractFileName(FileName), Search.Name);
        end;
        SearchResult := FindNext(Search);
      end;
    finally
      FindClose(Search);
    end;
    AssertEquals('The isolated source folder should contain only the DBF.',
      1, FileCount);
  finally
    DataSet.Free;
    DirectoryName := ExtractFileDir(FileName);
    DeleteFile(FileName);
    DeleteFile(ChangeFileExt(FileName, '.MDX'));
    DeleteFile(ChangeFileExt(FileName, '.DBT'));
    RemoveDir(DirectoryName);
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.TestEditorDataSetIncludesHiddenRecordNumber;
var
  DataSet: TDataSet;
  FileName: string;
  DirectoryName: string;
begin
  FileName := NewSyntheticDbfName;
  DataSet := nil;
  try
    WriteSyntheticDbf(FileName, $0F, 2);
    DataSet := TDataModule2.OpenFokoEditorData(FileName);
    try
      AssertEquals(2, DataSet.RecordCount);
      AssertFalse('The physical record number field must stay hidden.',
        DataSet.FieldByName(FokoRecordNumberField).Visible);
      AssertEquals(1,
        DataSet.FieldByName(FokoRecordNumberField).AsInteger);
      DataSet.Next;
      AssertEquals(2,
        DataSet.FieldByName(FokoRecordNumberField).AsInteger);
    finally
      DataSet.Free;
    end;
  finally
    DirectoryName := ExtractFileDir(FileName);
    DeleteFile(FileName);
    DeleteFile(ChangeFileExt(FileName, '.MDX'));
    DeleteFile(ChangeFileExt(FileName, '.DBT'));
    RemoveDir(DirectoryName);
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.TestDeleteMarksRowAndRejectsInvalidRequests;
var
  DataSet: TDataSet;
  FileName: string;
  DirectoryName: string;
  Rejected: Boolean;
begin
  FileName := NewSyntheticDbfName;
  DataSet := nil;
  try
    WriteSyntheticDbf(FileName, $0F, 2);
    TDataModule2.DeleteFokoRow(FileName, 1);
    DataSet := TDataModule2.OpenFokoReportData(FileName);
    try
      AssertEquals(1, DataSet.RecordCount);
      AssertEquals('Beispiel', DataSet.FieldByName('NAME').AsString);
    finally
      DataSet.Free;
      DataSet := nil;
    end;

    Rejected := False;
    try
      TDataModule2.DeleteFokoRow(FileName, 1);
    except
      on E: EFokoDbfDataSetError do Rejected := True;
    end;
    AssertTrue('Deleting an already deleted row must be rejected.', Rejected);

    Rejected := False;
    try
      TDataModule2.DeleteFokoRow(FileName, 3);
    except
      on E: EFokoDbfDataSetError do Rejected := True;
    end;
    AssertTrue('Deleting an out-of-range row must be rejected.', Rejected);
  finally
    DirectoryName := ExtractFileDir(FileName);
    DeleteFile(FileName);
    DeleteFile(ChangeFileExt(FileName, '.MDX'));
    DeleteFile(ChangeFileExt(FileName, '.DBT'));
    RemoveDir(DirectoryName);
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.TestRejectsUnsupportedCodePage;
var
  DataSet: TDataSet;
  FileName: string;
begin
  FileName := NewSyntheticDbfName;
  DataSet := nil;
  try
    WriteSyntheticDbf(FileName, 0, 0);
    try
      DataSet := TDataModule2.OpenFokoReportData(FileName);
      Fail('A DBF without the expected CP437 language ID must be rejected.');
    except
      on E: EFokoDbfDataSetError do
        AssertTrue(Pos('expected CP437', E.Message) > 0);
    end;
  finally
    DataSet.Free;
    DeleteFile(FileName);
    RemoveDir(ExtractFileDir(FileName));
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.TestRejectsUnsupportedSchema;
var
  DataSet: TDataSet;
  FileName: string;
  Rejected: Boolean;
begin
  FileName := NewSyntheticDbfName;
  DataSet := nil;
  Rejected := False;
  try
    WriteSyntheticDbf(FileName, $0F, 0, 13);
    try
      DataSet := TDataModule2.OpenFokoReportData(FileName);
    except
      on E: EFokoDbfDataSetError do
        Rejected := Pos('expected 14', E.Message) > 0;
    end;
    AssertTrue('A DBF with an incomplete schema must be rejected.', Rejected);
  finally
    DataSet.Free;
    DeleteFile(FileName);
    RemoveDir(ExtractFileDir(FileName));
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.TestAcceptsEmptyTableAsReadOnly;
var
  DataSet: TDataSet;
  FileName: string;
begin
  FileName := NewSyntheticDbfName;
  DataSet := nil;
  try
    WriteSyntheticDbf(FileName, $0F, 0);
    DataSet := TDataModule2.OpenFokoReportData(FileName);
    AssertTrue(DataSet.Active);
    AssertEquals(0, DataSet.RecordCount);
    AssertFalse(DataSet.CanModify);
  finally
    DataSet.Free;
    DeleteFile(FileName);
    RemoveDir(ExtractFileDir(FileName));
  end;
end;

procedure TTestAHW52FokoDbfReportDataSet.TestMissingFileRaisesExplicitError;
var
  FileName: string;
  Raised: Boolean;
begin
  FileName := IncludeTrailingPathDelimiter(GetTempDir) +
    'AhnWin52-missing-foko.dbf';
  Raised := False;
  try
    TDataModule2.OpenFokoReportData(FileName);
  except
    on E: EFokoDbfDataSetError do
      Raised := Pos('FOKO DBF file not found', E.Message) > 0;
  end;
  AssertTrue('A missing DBF must fail with its path-specific error.', Raised);
end;

initialization
  RegisterTest(TTestAHW52FokoDbfReportDataSet);

end.
