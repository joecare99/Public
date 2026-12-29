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

implementation

uses
  DB, dbf, LConvEncoding, AHW52BufDataset;
type
  TFokoFieldSpec = record
    Name: ShortString;
    Size: Byte;
  end;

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

function CreateFokoDbfReportDataSet(const AFileName: string): TBufDataset;
var
  dbfTable: TDbf;
  field: TField;
  fieldIndex: Integer;
  fileName: string;
begin
  if Trim(AFileName) = '' then
    raise EArgumentException.Create('A FOKO DBF file name is required.');
  fileName := ExpandFileName(AFileName);
  if not SameText(ExtractFileExt(fileName), '.DBF') then
    raise EArgumentException.CreateFmt(
      'A FOKO report source must be a DBF file: "%s".', [fileName]);
  if not FileExists(fileName) then
    raise EFokoDbfDataSetError.CreateFmt(
      'FOKO DBF file not found: "%s".', [fileName]);

  Result := TAHW52BufDataset.Create(nil);
  try
    Result.Name := 'Table20';
    dbfTable := TDbf.Create(nil);
    try
      dbfTable.FilePath := IncludeTrailingPathDelimiter(
        ExtractFilePath(fileName));
      dbfTable.TableName := ExtractFileName(fileName);
      dbfTable.OpenMode := omNormal;
      dbfTable.Exclusive := False;
      dbfTable.ReadOnly := True;
      dbfTable.ShowDeleted := False;
      dbfTable.Open;
      if dbfTable.CodePage <> 437 then
        raise EFokoDbfDataSetError.CreateFmt(
          'FOKO DBF code page %d is unsupported; expected CP437.',
          [dbfTable.CodePage]);
      if dbfTable.FieldDefs.Count <> Length(FokoFields) then
        raise EFokoDbfDataSetError.CreateFmt(
          'FOKO DBF schema has %d fields; expected %d.',
          [dbfTable.FieldDefs.Count, Length(FokoFields)]);

      for fieldIndex := Low(FokoFields) to High(FokoFields) do
      begin
        field := dbfTable.FindField(FokoFields[fieldIndex].Name);
        if (field = nil) or (field.DataType <> ftString) or
          (field.Size <> FokoFields[fieldIndex].Size) then
          raise EFokoDbfDataSetError.CreateFmt(
            'FOKO DBF field "%s" does not match the supported character schema.',
            [FokoFields[fieldIndex].Name]);
        Result.FieldDefs.Add(FokoFields[fieldIndex].Name, ftString,
          field.Size * 3, 0, False, False, fieldIndex + 1, CP_UTF8);
      end;

      Result.CreateDataset;
      Result.Open;
      dbfTable.First;
      while not dbfTable.EOF do
      begin
        Result.Append;
        for fieldIndex := Low(FokoFields) to High(FokoFields) do
          Result.FieldByName(FokoFields[fieldIndex].Name).AsString :=
            CP437ToUTF8(dbfTable.FieldByName(
              FokoFields[fieldIndex].Name).AsString);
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

end.
