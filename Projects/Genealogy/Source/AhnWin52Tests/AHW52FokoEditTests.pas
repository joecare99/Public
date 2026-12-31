unit AHW52FokoEditTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52FokoEdit = class(TTestCase)
  published
    procedure TestHauptfensterFokoDateiEditieren;
    procedure TestConfiguredRepositoryDeletesFokoRow;
    procedure TestConfiguredFokoRepositoryRejectsReadOnlyDeletion;
    procedure TestFormDeletesCurrentFokoRowAfterConfirmation;
  end;

implementation

uses
  Classes, SysUtils, DB, BufDataset, Forms, Menus, AHNHauptfenster,
  AHNFokoBearbeiten, AHNFokoDaten, AHNDatenmodul, ConfiguredTenantSession,
  AHW52FokoEditorRepository, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder
  {$IFDEF UNIX}, BaseUnix{$ENDIF};

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;
  TByteHeader = array[0..31] of Byte;

  TTestHauptfenster = class(TAHNHauptfenster)
  public
    FokoAngezeigt: Boolean;
    FokoEintraege: Integer;
    FokoStatus: string;
    FokoReadOnly: Boolean;
    FokoLoeschenAktiv: Boolean;
    FokoHinweis: string;
  protected
    procedure ZeigeFokoBearbeiten(AForm: TForm21); override;
    procedure ZeigeFokoHinweis(const AText: string); override;
  end;

  TTestFokoForm = class(TForm21)
  public
    LoeschenAntwort: Boolean;
    FrageLoeschenAufgerufen: Boolean;
    Fehlermeldung: string;
  protected
    function FrageZeileLoeschen: Boolean; override;
    procedure FehlerMelden(const AText: string); override;
  end;

const
  PersonFieldNames: array[0..43] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Rufname',
    'Geschlecht', 'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr',
    'Gebort', 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat',
    'Lebensort', 'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelle', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Alter');
  PersonFieldWidths: array[0..43] of Byte = (
    4, 4, 4, 15, 15, 20, 1, 2, 20, 2, 2, 4, 20, 2, 2, 4, 20, 20, 20,
    2, 2, 4, 20, 20, 2, 2, 4, 20, 20, 20, 20, 20, 20, 1, 20, 10, 2, 20,
    30, 30, 10, 30, 30, 10);
  MarriageFieldNames: array[0..22] of string = (
    'Numr', 'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz',
    'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag',
    'Schmonat', 'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indj', 'Indm');
  MarriageFieldWidths: array[0..22] of Byte = (
    4, 4, 4, 2, 2, 4, 40, 120, 2, 2, 4, 40, 120, 20, 2, 2, 4, 40,
    150, 150, 150, 4, 2);
  PlaceFieldNames: array[0..12] of string =
    ('Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
     'Abk', 'Lg', 'Bg', 'Maid');
  PlaceFieldWidths: array[0..12] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);
  FokoFieldNames: array[0..13] of ShortString = (
    'GV', 'MNR', 'NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT',
    'TER', 'MK', 'VON', 'BIS', 'ZTRL', 'KORRDAT', 'STD');
  FokoFieldSizes: array[0..13] of Byte = (
    3, 4, 32, 2, 3, 6, 24, 3, 2, 4, 4, 1, 8, 1);

procedure TTestHauptfenster.ZeigeFokoBearbeiten(AForm: TForm21);
begin
  FokoAngezeigt := True;
  FokoEintraege := AForm.EintraegeAnzahl;
  FokoStatus := AForm.lblStatus.Caption;
  FokoReadOnly := AForm.dbgFoko.ReadOnly and
    (AForm.dbgFoko.DataSource <> nil) and
    (AForm.dbgFoko.DataSource.DataSet <> nil) and
    not AForm.dbgFoko.DataSource.DataSet.CanModify;
  FokoLoeschenAktiv := AForm.mnuZeileLoeschen.Enabled;
end;

procedure TTestHauptfenster.ZeigeFokoHinweis(const AText: string);
begin
  FokoHinweis := AText;
end;

function TTestFokoForm.FrageZeileLoeschen: Boolean;
begin
  FrageLoeschenAufgerufen := True;
  Result := LoeschenAntwort;
end;

procedure TTestFokoForm.FehlerMelden(const AText: string);
begin
  Fehlermeldung := AText;
end;

procedure WriteSyntheticTable(const AFileName, ATableName: string;
  const AFieldNames: array of string; const AFieldTypes: array of Byte;
  const AFieldWidths: array of Byte; APrimaryIndex: Integer;
  const ARows: TSyntheticRows);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, J, RecordSize: SizeInt;
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to High(AFieldNames) do
    Inc(RecordSize, AFieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := Length(AFieldNames);
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + Length(AFieldNames) * 2 + 4 +
    Length(AFieldNames) * 4;
  Move(ATableName[1], Template[TableNameOffset], Length(ATableName));
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to High(AFieldNames) do
  begin
    Template[$78 + I * 2] := AFieldTypes[I];
    Template[$79 + I * 2] := AFieldWidths[I];
    Move(AFieldNames[I][1], Template[FieldNamesOffset],
      Length(AFieldNames[I]));
    Inc(FieldNamesOffset, Length(AFieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, Length(AFieldNames) * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := Byte(AFieldWidths[APrimaryIndex] + 6);
  IndexTemplate[1] := Byte((AFieldWidths[APrimaryIndex] + 6) shr 8);
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := AFieldTypes[APrimaryIndex];
  IndexTemplate[$59] := AFieldWidths[APrimaryIndex];

  SetLength(Fields, Length(AFieldNames));
  for I := 0 to High(AFieldNames) do
  begin
    Fields[I].Name := AFieldNames[I];
    Fields[I].TypeCode := AFieldTypes[I];
    Fields[I].Length := AFieldWidths[I];
  end;
  SetLength(Rows, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    SetLength(Rows[I], Length(AFieldNames));
    for J := 0 to High(AFieldNames) do
      if J < Length(ARows[I]) then
        Rows[I][J] := UTF8Decode(ARows[I][J])
      else
        Rows[I][J] := '';
  end;
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields,
    APrimaryIndex, Rows);

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(AFileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

function MakePerson(ANummer: Integer; const AName, AVorname,
  AGebjahr: string): TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
  Result[0] := IntToStr(ANummer);
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := AName;
  Result[4] := AVorname;
  Result[5] := AVorname;
  Result[6] := 'M';
  Result[7] := 'rk';
  Result[11] := AGebjahr;
  Result[15] := AGebjahr;
  Result[33] := 'j';
  Result[34] := AName;
  Result[37] := 'Hof';
  Result[43] := '30';
end;

procedure CreateSyntheticTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic FOKO tenant.');
  for I := 0 to High(PersonTypes) do PersonTypes[I] := $01;
  PersonTypes[0] := $04;
  PersonTypes[1] := $04;
  PersonTypes[2] := $04;
  for I := 0 to High(MarriageTypes) do MarriageTypes[I] := $01;
  MarriageTypes[0] := $16;
  MarriageTypes[1] := $04;
  MarriageTypes[2] := $04;
  for I := 0 to High(PlaceTypes) do PlaceTypes[I] := $01;

  PersonRows := nil;
  SetLength(PersonRows, 2);
  PersonRows[0] := MakePerson(10, 'Muster', 'Max', '1900');
  PersonRows[1] := MakePerson(20, 'Beispiel', 'Anna', '1901');

  MarriageRows := nil;
  SetLength(MarriageRows, 1);
  Row := nil;
  SetLength(Row, 23);
  Row[1] := '10';
  Row[2] := '20';
  Row[5] := '1925';
  Row[13] := 'Ehes';
  MarriageRows[0] := Row;

  PlaceRows := nil;
  SetLength(PlaceRows, 1);
  Row := nil;
  SetLength(Row, 13);
  Row[0] := 'Bonn';
  Row[1] := '53111';
  Row[2] := 'Deutschland';
  PlaceRows[0] := Row;

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticFokoPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticFokoMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticFokoPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths,
    0, PlaceRows);
end;

procedure WriteLittleEndian(Stream: TStream; Value: Cardinal;
  ByteCount: Byte);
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

procedure WriteFokoRecord(Stream: TStream;
  const Values: array of RawByteString);
var
  FieldIndex: Integer;
  Padding: RawByteString;
  Value: RawByteString;
  DeletedFlag: Byte;
begin
  DeletedFlag := Ord(' ');
  Stream.WriteBuffer(DeletedFlag, SizeOf(DeletedFlag));
  for FieldIndex := Low(FokoFieldSizes) to High(FokoFieldSizes) do
  begin
    Value := Values[FieldIndex];
    if Length(Value) > FokoFieldSizes[FieldIndex] then
      raise Exception.CreateFmt('Synthetic FOKO field "%s" is too long.',
        [FokoFieldNames[FieldIndex]]);
    if Value <> '' then
      Stream.WriteBuffer(Value[1], Length(Value));
    Padding := StringOfChar(' ', FokoFieldSizes[FieldIndex] - Length(Value));
    if Padding <> '' then
      Stream.WriteBuffer(Padding[1], Length(Padding));
  end;
end;

procedure WriteSyntheticFokoDbf(const AFileName: string;
  ARecordCount: Integer);
var
  Header: array[0..31] of Byte;
  Descriptor: array[0..31] of Byte;
  Stream: TFileStream;
  FieldIndex, CharacterIndex: Integer;
  HeaderLength, RecordLength: Cardinal;
  EndOfFields, EndOfFileMarker: Byte;
  Values: array[0..13] of RawByteString;
begin
  HeaderLength := 32 + 14 * 32 + 1;
  RecordLength := 1;
  for FieldIndex := Low(FokoFieldSizes) to High(FokoFieldSizes) do
    Inc(RecordLength, FokoFieldSizes[FieldIndex]);

  Header[0] := 0;
  FillChar(Header, SizeOf(Header), 0);
  Header[0] := $03;
  Header[1] := 126;
  Header[2] := 12;
  Header[3] := 8;
  Header[29] := 1;

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    Stream.WriteBuffer(Header, SizeOf(Header));
    WriteLittleEndian(Stream, ARecordCount, 4);
    Stream.Position := 8;
    WriteLittleEndian(Stream, HeaderLength, 2);
    WriteLittleEndian(Stream, RecordLength, 2);
    Stream.Position := 32;
    for FieldIndex := Low(FokoFieldNames) to High(FokoFieldNames) do
    begin
      Descriptor[0] := 0;
      FillChar(Descriptor, SizeOf(Descriptor), 0);
      for CharacterIndex := 1 to Length(FokoFieldNames[FieldIndex]) do
        Descriptor[CharacterIndex - 1] :=
          Ord(FokoFieldNames[FieldIndex][CharacterIndex]);
      Descriptor[11] := Ord('C');
      Descriptor[16] := FokoFieldSizes[FieldIndex];
      Stream.WriteBuffer(Descriptor, SizeOf(Descriptor));
    end;
    EndOfFields := $0D;
    Stream.WriteBuffer(EndOfFields, SizeOf(EndOfFields));
    if ARecordCount > 0 then
    begin
      Values[0] := 'DE'; Values[1] := '0001'; Values[2] := 'Musterverein';
      Values[3] := '01'; Values[4] := 'DE'; Values[5] := '53111';
      Values[6] := 'Bonn'; Values[7] := '01'; Values[8] := 'A';
      Values[9] := '1900'; Values[10] := '1950'; Values[11] := '1';
      Values[12] := '20261208'; Values[13] := 'A';
      WriteFokoRecord(Stream, Values);
    end;
    if ARecordCount > 1 then
    begin
      Values[0] := 'CH'; Values[1] := '0002'; Values[2] := 'Beispielverein';
      Values[3] := '02'; Values[4] := 'CH'; Values[5] := '8000';
      Values[6] := 'Zuerich'; Values[7] := '02'; Values[8] := 'B';
      Values[9] := '1901'; Values[10] := '1960'; Values[11] := '2';
      Values[12] := '20261208'; Values[13] := 'B';
      WriteFokoRecord(Stream, Values);
    end;
    EndOfFileMarker := $1A;
    Stream.WriteBuffer(EndOfFileMarker, SizeOf(EndOfFileMarker));
  finally
    Stream.Free;
  end;
end;

procedure RemoveSyntheticTenant(const ARoot, ATenant: string);
var
  Search: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ATenant) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') and
         ((Search.Attr and faDirectory) = 0) then
      begin
        {$IFDEF WINDOWS}
        FileSetAttr(IncludeTrailingPathDelimiter(ATenant) + Search.Name,
          Search.Attr and not Ord(SysUtils.faReadOnly));
        {$ENDIF}
        DeleteFile(IncludeTrailingPathDelimiter(ATenant) + Search.Name);
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(ExcludeTrailingPathDelimiter(ATenant));
  RemoveDir(ExcludeTrailingPathDelimiter(ARoot));
end;

function ReadFokoDeletionFlag(const AFileName: string;
  ARecordNumber: Integer): Char;
var
  Stream: TFileStream;
  Header: TByteHeader;
  HeaderLength, RecordLength: Word;
  Flag: Byte;
begin
  Header := Default(TByteHeader);
  Flag := 0;
  Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    Stream.ReadBuffer(Header, SizeOf(Header));
    HeaderLength := Word(Header[8]) or (Word(Header[9]) shl 8);
    RecordLength := Word(Header[10]) or (Word(Header[11]) shl 8);
    Stream.Position := Int64(HeaderLength) +
      Int64(ARecordNumber - 1) * Int64(RecordLength);
    Stream.ReadBuffer(Flag, 1);
    Result := Chr(Flag);
  finally
    Stream.Free;
  end;
end;

procedure SetFokoFileReadOnly(const AFileName: string; AReadOnly: Boolean);
{$IFDEF WINDOWS}
var
  Attributes: Integer;
{$ENDIF}
begin
  {$IFDEF WINDOWS}
  Attributes := FileGetAttr(AFileName);
  if Attributes < 0 then
    raise Exception.Create('Could not read file attributes.');
  if AReadOnly then
    Attributes := Attributes or SysUtils.faReadOnly
  else
    Attributes := Attributes and not SysUtils.faReadOnly;
  if FileSetAttr(AFileName, Attributes) <> 0 then
    raise Exception.Create('Could not set file attributes.');
  {$ELSE}
  if AReadOnly then
  begin
    if fpChmod(PChar(AFileName), &444) <> 0 then
      raise Exception.Create('Could not set file mode.');
  end
  else if fpChmod(PChar(AFileName), &644) <> 0 then
    raise Exception.Create('Could not restore file mode.');
  {$ENDIF}
end;

procedure TTestAHW52FokoEdit.TestConfiguredRepositoryDeletesFokoRow;
var
  Root, Tenant, FokoDatei: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Repository: IAHW52FokoEditorRepository;
  Rows: TBufDataset;
  RecordNumberField: TField;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FokoDelete-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  FokoDatei := IncludeTrailingPathDelimiter(Tenant) + 'FOKO.DBF';
  WriteSyntheticFokoDbf(FokoDatei, 2);
  Owner := TComponent.Create(nil);
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Repository := CreateAHW52ConfiguredFokoEditorRepository(Session);
    AssertTrue('Writable FOKO file enables deletion.',
      Repository.CanDelete);
    Rows := Repository.OpenRows;
    try
      AssertEquals(2, Rows.RecordCount);
      RecordNumberField := Rows.FindField(FokoRecordNumberField);
      AssertNotNull('Editor rows must expose the internal record number.',
        RecordNumberField);
      AssertFalse('The internal record number must stay hidden.',
        RecordNumberField.Visible);
      AssertEquals(1, RecordNumberField.AsInteger);
      Repository.DeleteRow(RecordNumberField.AsInteger);
    finally
      Rows.Free;
    end;
    Rows := Repository.OpenRows;
    try
      AssertEquals(1, Rows.RecordCount);
      AssertEquals('Beispielverein', Rows.FieldByName('NAME').AsString);
      AssertEquals(2,
        Rows.FieldByName(FokoRecordNumberField).AsInteger);
    finally
      Rows.Free;
    end;
  finally
    Repository := nil;
    Session := nil;
    Owner.Free;
  end;
  try
    AssertEquals('*', ReadFokoDeletionFlag(FokoDatei, 1));
    AssertEquals(' ', ReadFokoDeletionFlag(FokoDatei, 2));
  finally
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FokoEdit.TestConfiguredFokoRepositoryRejectsReadOnlyDeletion;
var
  Root, Tenant, FokoDatei: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Repository: IAHW52FokoEditorRepository;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FokoReadOnly-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  FokoDatei := IncludeTrailingPathDelimiter(Tenant) + 'FOKO.DBF';
  WriteSyntheticFokoDbf(FokoDatei, 2);
  Owner := TComponent.Create(nil);
  try
    SetFokoFileReadOnly(FokoDatei, True);
    try
      Session := PrepareConfiguredTenantSession(Owner, Tenant);
      Repository := CreateAHW52ConfiguredFokoEditorRepository(Session);
      AssertFalse('A read-only FOKO file disables deletion.',
        Repository.CanDelete);
      Rejected := False;
      try
        Repository.DeleteRow(1);
      except
        on E: EInvalidOperation do Rejected := True;
      end;
      AssertTrue('Deleting from a read-only FOKO file must be rejected.',
        Rejected);
    finally
      Repository := nil;
      Session := nil;
      SetFokoFileReadOnly(FokoDatei, False);
    end;
  finally
    Owner.Free;
  end;
  try
    AssertEquals(' ', ReadFokoDeletionFlag(FokoDatei, 1));
    AssertEquals(' ', ReadFokoDeletionFlag(FokoDatei, 2));
  finally
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FokoEdit.TestFormDeletesCurrentFokoRowAfterConfirmation;
var
  Root, Tenant, FokoDatei: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Repository: IAHW52FokoEditorRepository;
  Form: TTestFokoForm;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FokoFormDelete-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  FokoDatei := IncludeTrailingPathDelimiter(Tenant) + 'FOKO.DBF';
  WriteSyntheticFokoDbf(FokoDatei, 2);
  Owner := TComponent.Create(nil);
  Form := nil;
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Repository := CreateAHW52ConfiguredFokoEditorRepository(Session);
    Form := TTestFokoForm.Create(nil);
    Form.SetRepository(Repository);
    AssertEquals(2, Form.EintraegeAnzahl);
    AssertEquals('2 Einträge.', Form.lblStatus.Caption);
    AssertTrue(Form.mnuZeileLoeschen.Enabled);

    Form.LoeschenAntwort := False;
    Form.mnuZeileLoeschenClick(nil);
    AssertTrue(Form.FrageLoeschenAufgerufen);
    AssertEquals(2, Form.EintraegeAnzahl);
    AssertEquals(' ', ReadFokoDeletionFlag(FokoDatei, 1));

    Form.FrageLoeschenAufgerufen := False;
    Form.SortiereListe(fsName);
    AssertEquals('Beispielverein',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
    Form.LoeschenAntwort := True;
    Form.mnuZeileLoeschenClick(nil);
    AssertTrue(Form.FrageLoeschenAufgerufen);
    AssertEquals(1, Form.EintraegeAnzahl);
    AssertEquals('1 Eintrag.', Form.lblStatus.Caption);
    AssertEquals('Musterverein',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
    AssertEquals('', Form.Fehlermeldung);
  finally
    Form.Free;
    Repository := nil;
    Session := nil;
    Owner.Free;
  end;
  try
    AssertEquals(' ', ReadFokoDeletionFlag(FokoDatei, 1));
    AssertEquals('*', ReadFokoDeletionFlag(FokoDatei, 2));
  finally
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FokoEdit.TestHauptfensterFokoDateiEditieren;
var
  Root, Tenant, FokoDatei: string;
  Main: TTestHauptfenster;
  Item: TMenuItem;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FokoEdit-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  FokoDatei := IncludeTrailingPathDelimiter(Tenant) + 'FOKO.DBF';
  WriteSyntheticFokoDbf(FokoDatei, 2);
  Main := nil;
  try
    Main := TTestHauptfenster.Create(nil);
    Item := Main.FindComponent('FOKODateieditieren1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('FOKO-Datei editieren', Item.Caption);
    AssertEquals('Datenaustausch1', Item.Parent.Name);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse(Item.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue(Item.Enabled);
    Item.OnClick(Item);
    AssertTrue(Main.FokoAngezeigt);
    AssertEquals(2, Main.FokoEintraege);
    AssertEquals('2 Einträge.', Main.FokoStatus);
    AssertTrue(Main.FokoReadOnly);
    AssertTrue(Main.FokoLoeschenAktiv);
    AssertEquals('', Main.FokoHinweis);

    Main.FokoAngezeigt := False;
    Main.FokoHinweis := '';
    WriteSyntheticFokoDbf(FokoDatei, 1);
    Item.OnClick(Item);
    AssertFalse(Main.FokoAngezeigt);
    AssertEquals('Nichts zum Editieren gefunden.', Main.FokoHinweis);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52FokoEdit);
end.
