program PxlibWritePrimitiveProbe;

{$mode objfpc}{$H+}

uses
  SysUtils, ctypes, pxlib;

function C_fopen(FileName, Mode: PChar): Pointer; cdecl; external 'msvcrt.dll' name 'fopen';
function C_fclose(Stream: Pointer): cint; cdecl; external 'msvcrt.dll' name 'fclose';

type
  TFieldValues = array[0..1] of pxval_t;
  PFieldValues = array[0..1] of Ppxval_t;

procedure RequireSuccess(Condition: Boolean; const MessageText: string);
begin
  if not Condition then
    raise Exception.Create(MessageText);
end;

procedure ValidateArtificialTarget(const Operation, TablePath: string);
var
  TempDirectory: string;
  FixturePrefix: string;
  ExpectedDirectory: string;
  FullPath: string;
begin
  TempDirectory := GetEnvironmentVariable('TEMP');
  RequireSuccess(TempDirectory <> '', 'TEMP is not set.');
  TempDirectory := IncludeTrailingPathDelimiter(ExpandFileName(TempDirectory));
  FixturePrefix := TempDirectory + 'AhnWin52-PxlibWrite-';
  FullPath := ExpandFileName(TablePath);
  RequireSuccess(CompareText(Copy(FullPath, 1, Length(FixturePrefix)),
    FixturePrefix) = 0,
    'Write probes accept only tables under a fresh AhnWin52-PxlibWrite-* TEMP directory.');
  RequireSuccess(SameText(ExtractFileName(FullPath), 'Table.db'),
    'Write probes accept only the artificial Table.db file.');

  if SameText(Operation, 'insert') then
    ExpectedDirectory := 'Insert'
  else if SameText(Operation, 'update') then
    ExpectedDirectory := 'Update'
  else if SameText(Operation, 'delete') then
    ExpectedDirectory := 'Delete'
  else
    raise Exception.CreateFmt('Unknown operation: %s', [Operation]);

  RequireSuccess(SameText(ExtractFileName(ExtractFileDir(FullPath)),
    ExpectedDirectory),
    'The operation must match its dedicated fixture subdirectory.');
end;

procedure RunProbe(const Operation, TablePath, LibraryPath: string);
var
  Stream: Pointer;
  Document: Ppxdoc_t;
  Values: TFieldValues;
  ValuePointers: PFieldValues;
  TextValue: AnsiString;
  Field: Ppxfield_t;
  ResultCode: cint;
  ExpectedRecords: cint;
  Opened: Boolean;
  Booted: Boolean;
begin
  ValidateArtificialTarget(Operation, TablePath);
  Stream := nil;
  Document := nil;
  Opened := False;
  Booted := False;
  Loadpxlib(LibraryPath);
  try
    RequireSuccess(Assigned(PX_insert_record) and
      Assigned(PX_update_record) and Assigned(PX_delete_record),
      'The configured pxlib DLL lacks one or more record-write exports.');
    PX_boot();
    Booted := True;

    Stream := C_fopen(PChar(TablePath), 'rb+');
    RequireSuccess(Stream <> nil, 'Could not open the artificial table rb+.');
    Document := PX_new();
    RequireSuccess(Document <> nil, 'PX_new returned nil.');
    RequireSuccess(PX_open_fp(Document, PFILE(Stream)) = 0,
      'PX_open_fp could not open the artificial table.');
    Opened := True;

    RequireSuccess(PX_get_num_fields(Document) = 2,
      'The fixture must have exactly two fields.');
    Field := PX_get_field(Document, 0);
    RequireSuccess((Field <> nil) and (Field^.px_ftype = pxfLong) and
      (StrPas(Field^.px_fname) = 'ID'),
      'The first field is not the expected Paradox long ID field.');
    Field := PX_get_field(Document, 1);
    RequireSuccess((Field <> nil) and (Field^.px_ftype = pxfAlpha) and
      (StrPas(Field^.px_fname) = 'Value'),
      'The second field is not the expected Paradox alpha Value field.');

    FillChar(Values, SizeOf(Values), 0);
    ValuePointers[0] := @Values[0];
    ValuePointers[1] := @Values[1];
    Values[0]._type := pxfLong;
    Values[0].isnull := 0;
    Values[1]._type := pxfAlpha;
    Values[1].isnull := 0;

    if SameText(Operation, 'insert') then
    begin
      ExpectedRecords := 2;
      RequireSuccess(PX_get_num_records(Document) = ExpectedRecords,
        'Insert fixture must start with two records.');
      Values[0].value.lval := 3;
      TextValue := 'Inserted';
      Values[1].value.str.val := PChar(TextValue);
      Values[1].value.str.len := Length(TextValue);
      ResultCode := PX_insert_record(Document, @ValuePointers[0]);
      RequireSuccess(ResultCode >= 0,
        'PX_insert_record returned an error.');
      WriteLn('INSERT_RETURN_RECNO=', ResultCode);
    end
    else if SameText(Operation, 'update') then
    begin
      ExpectedRecords := 2;
      RequireSuccess(PX_get_num_records(Document) = ExpectedRecords,
        'Update fixture must start with two records.');
      Values[0].value.lval := 1;
      TextValue := 'Updated';
      Values[1].value.str.val := PChar(TextValue);
      Values[1].value.str.len := Length(TextValue);
      ResultCode := PX_update_record(Document, @ValuePointers[0], 0);
      RequireSuccess(ResultCode >= 0,
        'PX_update_record returned an error for record 0.');
      WriteLn('UPDATE_RETURN=', ResultCode);
    end
    else if SameText(Operation, 'delete') then
    begin
      ExpectedRecords := 2;
      RequireSuccess(PX_get_num_records(Document) = ExpectedRecords,
        'Delete fixture must start with two records.');
      ResultCode := PX_delete_record(Document, 1);
      RequireSuccess(ResultCode >= 0,
        'PX_delete_record returned an error for record 1.');
      WriteLn('DELETE_RETURN=', ResultCode);
    end
    else
      raise Exception.CreateFmt('Unknown operation: %s', [Operation]);

    PX_close(Document);
    Opened := False;
    RequireSuccess(C_fclose(Stream) = 0,
      'Could not close the writable artificial table stream.');
    Stream := nil;
    PX_delete(Document);
    Document := nil;
    PX_shutdown();
    Booted := False;
    WriteLn('RESULT=', UpperCase(Operation), '_WRITE_RETURNED');
  finally
    if Opened and (Document <> nil) then
      PX_close(Document);
    if Stream <> nil then
      C_fclose(Stream);
    if Document <> nil then
      PX_delete(Document);
    if Booted then
      PX_shutdown();
    Freepxlib;
  end;
end;

begin
  try
    if ParamCount <> 3 then
      raise Exception.Create(
        'Usage: PxlibWritePrimitiveProbe <insert|update|delete> <table.db> <pxlib.dll>');
    RunProbe(ParamStr(1), ParamStr(2), ParamStr(3));
  except
    on E: Exception do
    begin
      WriteLn('ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
