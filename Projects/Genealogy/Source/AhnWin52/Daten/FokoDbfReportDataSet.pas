unit FokoDbfReportDataSet;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  SysUtils, BufDataset;

type
  EFokoDbfDataSetError = class(Exception);

function CreateFokoDbfReportDataSet(const AFileName: string): TBufDataset;
function CreateFokoDbfEditorDataSet(const AFileName: string): TBufDataset;
procedure DeleteFokoDbfRow(const AFileName: string;
  ARecordNumber: Integer);

implementation

uses
  Classes, DB, dbf, LConvEncoding, AHW52BufDataset, AHNFokoDaten;
type
  TFokoFieldSpec = record
    Name: ShortString;
    Size: Byte;
  end;
  TByteHeader = array[0..31] of Byte;

const
  FokoFields: array[0..13] of TFokoFieldSpec = (
    (Name: 'GV'; Size: 3),
    (Name: 'MNR'; Size: 4),
    (Name: 'NAME'; Size: 32),
    (Name: 'BEKENN'; Size: 2),
    (Name: 'STAAT'; Size: 3),
    (Name: 'PLZ_KZ'; Size: 6),
    (Name: 'ORT'; Size: 24),
    (Name: 'TER'; Size: 3),
    (Name: 'MK'; Size: 2),
    (Name: 'VON'; Size: 4),
    (Name: 'BIS'; Size: 4),
    (Name: 'ZTRL'; Size: 1),
    (Name: 'KORRDAT'; Size: 8),
    (Name: 'STD'; Size: 1));

function ExpandFokoFileName(const AFileName: string): string;
begin
  if Trim(AFileName) = '' then
    raise EArgumentException.Create('A FOKO DBF file name is required.');
  Result := ExpandFileName(AFileName);
  if not SameText(ExtractFileExt(Result), '.DBF') then
    raise EArgumentException.CreateFmt(
      'A FOKO report source must be a DBF file: "%s".', [Result]);
  if not FileExists(Result) then
    raise EFokoDbfDataSetError.CreateFmt(
      'FOKO DBF file not found: "%s".', [Result]);
end;

procedure OpenFokoDbfTable(const AFileName: string; ADbfTable: TDbf);
begin
  ADbfTable.FilePath := IncludeTrailingPathDelimiter(
    ExtractFilePath(AFileName));
  ADbfTable.TableName := ExtractFileName(AFileName);
  ADbfTable.OpenMode := omNormal;
  ADbfTable.Exclusive := False;
  ADbfTable.ReadOnly := True;
  ADbfTable.ShowDeleted := False;
  ADbfTable.Open;
end;

procedure ValidateFokoDbfTable(ADbfTable: TDbf);
var
  field: TField;
  fieldIndex: Integer;
begin
  if ADbfTable.CodePage <> 437 then
    raise EFokoDbfDataSetError.CreateFmt(
      'FOKO DBF code page %d is unsupported; expected CP437.',
      [ADbfTable.CodePage]);
  if ADbfTable.FieldDefs.Count <> Length(FokoFields) then
    raise EFokoDbfDataSetError.CreateFmt(
      'FOKO DBF schema has %d fields; expected %d.',
      [ADbfTable.FieldDefs.Count, Length(FokoFields)]);
  for fieldIndex := Low(FokoFields) to High(FokoFields) do
  begin
    field := ADbfTable.FindField(FokoFields[fieldIndex].Name);
    if (field = nil) or (field.DataType <> ftString) or
      (field.Size <> FokoFields[fieldIndex].Size) then
      raise EFokoDbfDataSetError.CreateFmt(
        'FOKO DBF field "%s" does not match the supported character schema.',
        [FokoFields[fieldIndex].Name]);
  end;
end;

function LoadFokoDbf(const AFileName: string;
  AIncludeRecordNumber: Boolean): TBufDataset;
var
  dbfTable: TDbf;
  field: TField;
  fieldIndex: Integer;
  fileName: string;
begin
  fileName := ExpandFokoFileName(AFileName);
  Result := TAHW52BufDataset.Create(nil);
  try
    Result.Name := 'Table20';
    dbfTable := TDbf.Create(nil);
    try
      OpenFokoDbfTable(fileName, dbfTable);
      ValidateFokoDbfTable(dbfTable);
      for fieldIndex := Low(FokoFields) to High(FokoFields) do
      begin
        field := dbfTable.FindField(FokoFields[fieldIndex].Name);
        Result.FieldDefs.Add(FokoFields[fieldIndex].Name, ftString,
          field.Size * 3, 0, False, False, fieldIndex + 1, CP_UTF8);
      end;
      if AIncludeRecordNumber then
        Result.FieldDefs.Add(FokoRecordNumberField, ftInteger, 0, 0,
          False, False, Length(FokoFields) + 1, 0);

      Result.CreateDataset;
      Result.Open;
      if AIncludeRecordNumber then
      begin
        field := Result.FindField(FokoRecordNumberField);
        if field <> nil then field.Visible := False;
      end;
      dbfTable.First;
      while not dbfTable.EOF do
      begin
        Result.Append;
        for fieldIndex := Low(FokoFields) to High(FokoFields) do
          Result.FieldByName(FokoFields[fieldIndex].Name).AsString :=
            CP437ToUTF8(dbfTable.FieldByName(
              FokoFields[fieldIndex].Name).AsString);
        if AIncludeRecordNumber then
          Result.FieldByName(FokoRecordNumberField).AsInteger :=
            dbfTable.PhysicalRecNo;
        Result.Post;
        dbfTable.Next;
      end;
      Result.First;
      Result.ReadOnly := True;
    finally
      dbfTable.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

function CreateFokoDbfReportDataSet(const AFileName: string): TBufDataset;
begin
  Result := LoadFokoDbf(AFileName, False);
end;

function CreateFokoDbfEditorDataSet(const AFileName: string): TBufDataset;
begin
  Result := LoadFokoDbf(AFileName, True);
end;

procedure DeleteFokoDbfRow(const AFileName: string;
  ARecordNumber: Integer);
var
  fileName: string;
  dbfTable: TDbf;
  stream: TFileStream;
  header: TByteHeader;
  headerLength, recordLength: Word;
  recordCount: Cardinal;
  offset: Int64;
  flag: Byte;
begin
  header := Default(TByteHeader);
  flag := 0;
  fileName := ExpandFokoFileName(AFileName);
  if ARecordNumber < 1 then
    raise EArgumentOutOfRangeException.Create(
      'A FOKO record number must be positive.');

  dbfTable := TDbf.Create(nil);
  try
    OpenFokoDbfTable(fileName, dbfTable);
    ValidateFokoDbfTable(dbfTable);
  finally
    dbfTable.Free;
  end;

  stream := TFileStream.Create(fileName, fmOpenReadWrite or fmShareDenyWrite);
  try
    if stream.Size < SizeOf(header) then
      raise EFokoDbfDataSetError.Create(
        'FOKO DBF file is shorter than its header.');
    stream.ReadBuffer(header, SizeOf(header));
    headerLength := Word(header[8]) or (Word(header[9]) shl 8);
    recordLength := Word(header[10]) or (Word(header[11]) shl 8);
    recordCount := Cardinal(header[4]) or (Cardinal(header[5]) shl 8) or
      (Cardinal(header[6]) shl 16) or (Cardinal(header[7]) shl 24);
    if (headerLength < 33) or (recordLength < 1) then
      raise EFokoDbfDataSetError.Create(
        'FOKO DBF header contains an invalid record layout.');
    if (recordCount > 0) and
       (Int64(ARecordNumber) > Int64(recordCount)) then
      raise EFokoDbfDataSetError.CreateFmt(
        'FOKO record %d is outside the DBF record count %d.',
        [ARecordNumber, recordCount]);
    offset := Int64(headerLength) +
      Int64(ARecordNumber - 1) * Int64(recordLength);
    if (offset < Int64(headerLength)) or
       (offset + Int64(recordLength) > stream.Size) then
      raise EFokoDbfDataSetError.CreateFmt(
        'FOKO record %d is outside the DBF file.', [ARecordNumber]);
    stream.Position := offset;
    stream.ReadBuffer(flag, 1);
    if flag = Ord('*') then
      raise EFokoDbfDataSetError.CreateFmt(
        'FOKO record %d is already deleted.', [ARecordNumber]);
    if flag <> Ord(' ') then
      raise EFokoDbfDataSetError.CreateFmt(
        'FOKO record %d has an invalid deletion flag.', [ARecordNumber]);
    stream.Position := offset;
    flag := Ord('*');
    stream.WriteBuffer(flag, 1);
  finally
    stream.Free;
  end;
end;

end.
