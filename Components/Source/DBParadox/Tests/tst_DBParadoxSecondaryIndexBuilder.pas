unit tst_DBParadoxSecondaryIndexBuilder;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, Classes, DBParadoxBlockCipher, DBParadoxSecondaryIndexBuilder,
  DBParadoxComparator, DBParadoxIntl850Comparator,
  DBParadoxSecondaryKeyComparator,
  DBParadoxRecordEncoder,
  DBParadoxDBWinUS0Comparator,
  DBParadoxSecondaryFamilyAdapter,
  DBParadoxSecondaryIndexValidator, fpcunit, testregistry;

type
  TTestDBParadoxSecondaryIndexBuilder = class(TTestCase)
  private
    function EmptyX02Template: TBytes;
    function EmptyY02Template: TBytes;
    function EmptyXgTemplate(CaseInsensitive: Boolean): TBytes;
    function EmptyYgTemplate: TBytes;
    function Key(const Group, Suffix: AnsiString): TBytes;
    function SingleFieldKey(const Group: AnsiString; ID: Cardinal): TBytes;
    function MakeRecord(const AKey: TBytes;
      DataBlockNumber: Integer): TDBParadoxSecondaryRecord;
    procedure BuildMixedMultiBlockFixture(CaseInsensitive: Boolean;
      out DataTemplate, IndexTemplate: TBytes;
      out Built: TDBParadoxBuiltSecondaryIndex; RecordCount: Integer = 200);
  published
    procedure BuildsStableCaseInsensitiveCompositeIndex;
    procedure PreservesCaseOnCaseSensitiveIndex;
    procedure BuildsMultipleSecondaryDataBlocks;
    procedure ChecksWideSecondaryDataCapacity;
    procedure ChecksSecondaryIndexTreeDepthBoundary;
    procedure RejectsNonAsciiCaseFoldingAndInvalidKeys;
    procedure RebuildsBdeEmptyRootBlockTemplates;
    procedure WritesEncryptedSecondaryDataAndIndexBlocks;
    procedure DiscoversTemplatesAndFieldNamesFromPopulatedIndexes;
    procedure RejectsMismatchedDiscoveredIndexMetadata;
    procedure MapsDiscoveredXgAndClassicIndexesToTableFields;
    procedure CharacterizesRepeatedAlphaKeyRoles;
    procedure DiscoversRepeatedPrimaryKeyFieldWithComparator;
    procedure CharacterizesMixedNumericAlphaPrimaryKeys;
    procedure ChecksMixedMultiBlockBoundaries;
    procedure RejectsDamagedMixedMultiBlockTree;
    procedure ChecksMixedMultiLevelTree;
    procedure RejectsDamagedMixedMultiLevelTree;
    procedure RebuildsClassicX02Y02Templates;
    procedure RejectsMismatchedSecondaryFileTypes;
    procedure RejectsNonIncrementalTypeThreeFourPair;
    procedure ValidatesGeneratedSecondaryTree;
    procedure RejectsBrokenSecondaryBlockLinks;
    procedure RejectsInvalidSecondaryTreeReferences;
    procedure RejectsIncorrectSecondarySubtreeCounts;
    procedure RejectsOutOfOrderSecondaryKeys;
    procedure SortOrderSelectsComparatorForBuildingAndValidation;
    procedure Intl850SortsCompositeKeysWithoutChangingBytes;
    procedure Intl850SortsTextAndNumericSegments;
    procedure Intl850ValidatesMultiBlockTrees;
  end;

implementation

type
  TTestByteComparator = class(TInterfacedObject, IComparator)
  private
    FReverse: Boolean;
  public
    constructor Create(AReverse: Boolean);
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

constructor TTestByteComparator.Create(AReverse: Boolean);
begin
  inherited Create;
  FReverse := AReverse;
end;

function TTestByteComparator.Compare(const ALeft, ARight: RawByteString;
  ACaseInsensitive: Boolean): ShortInt;
var
  Left, Right: RawByteString;
begin
  Left := ALeft;
  Right := ARight;
  if ACaseInsensitive then
  begin
    Left := UpperCase(Left);
    Right := UpperCase(Right);
  end;
  if Left < Right then Result := -1
  else if Left > Right then Result := 1
  else Result := 0;
  if FReverse then Result := -Result;
end;

function TTestByteComparator.GetEncoding: Word;
begin
  Result := 850;
end;

function TTestByteComparator.GetCompName: string;
begin
  Result := 'test-byte';
end;

procedure WriteUInt16LE(var Data: TBytes; Offset: SizeInt; Value: Word); forward;
procedure WriteAscii(var Data: TBytes; var Offset: SizeInt;
  const Value: AnsiString); forward;

procedure TTestDBParadoxSecondaryIndexBuilder.
  SortOrderSelectsComparatorForBuildingAndValidation;
var
  DataTemplate, IndexTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Factory: TDBParadoxComparatorFactory;
  Offset: SizeInt;
  I: Integer;
begin
  SetLength(Records, 2);
  Records[0] := MakeRecord(Key('a', 'x'), 1);
  Records[1] := MakeRecord(Key('b', 'x'), 1);
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('forward',
      TTestByteComparator.Create(False));
    Factory.RegisterComparatorForSortOrder('reverse',
      TTestByteComparator.Create(True));
    for I := 0 to 1 do
    begin
      DataTemplate := EmptyXgTemplate(False);
      IndexTemplate := EmptyYgTemplate;
      Offset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
      Inc(Offset, Length('GroupKey') + 1 + Length('Suffix') + 1 +
        Length('Blk Num') + 1 + 3 * SizeOf(Word));
      FillChar(DataTemplate[Offset], 32, 0);
      if I = 0 then WriteAscii(DataTemplate, Offset, 'forward')
      else WriteAscii(DataTemplate, Offset, 'reverse');
      WriteAscii(DataTemplate, Offset, 'GrpSynthetic');
      Built := BuildDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
        IndexTemplate, 1, Records, Factory);
      if I = 0 then CheckEquals(Ord('a'), Built.DataFile[$800 + 6])
      else CheckEquals(Ord('b'), Built.DataFile[$800 + 6]);
      ValidateDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
        IndexTemplate, Built.DataFile, Built.IndexFile, 1, 1, Factory);
    end;
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  Intl850SortsCompositeKeysWithoutChangingBytes;
var
  DataTemplate, IndexTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Factory: TDBParadoxComparatorFactory;
  Offset: SizeInt;
  Rejected: Boolean;

  procedure CheckKey(AIndex: Integer; const AKey: TBytes);
  begin
    CheckTrue(CompareByte(Built.DataFile[$800 + 6 + AIndex * 30],
      AKey[0], Length(AKey)) = 0);
  end;

begin
  DataTemplate := EmptyXgTemplate(True);
  IndexTemplate := EmptyYgTemplate;
  Offset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  Inc(Offset, Length('GroupKey') + 1 + Length('Suffix') + 1 +
    Length('Blk Num') + 1 + 3 * SizeOf(Word));
  FillChar(DataTemplate[Offset], 32, 0);
  WriteAscii(DataTemplate, Offset, 'intl850');
  WriteAscii(DataTemplate, Offset, 'GrpSynthetic');
  SetLength(Records, 5);
  Records[0] := MakeRecord(Key('Koln', 'x'), 1);
  Records[1] := MakeRecord(Key(RawByteString('K' + #$94 + 'ln'), 'x'), 1);
  Records[2] := MakeRecord(Key('Koblenz', 'x'), 1);
  Records[3] := MakeRecord(Key('A', 'z'), 1);
  Records[4] := MakeRecord(Key('a', 'a'), 1);
  Rejected := False;
  try
    Built := BuildDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      1, Records);
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do Rejected := True;
  end;
  CheckTrue(Rejected, 'The normal writer must still reject intl850.');
  Factory := TDBParadoxComparatorFactory.Create;
  try
  Factory.RegisterComparatorForSortOrder('intl850',
    TDBParadoxIntl850Comparator.Create);
  Built := BuildDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
    IndexTemplate, 1, Records, Factory);
  CheckKey(0, Key('a', 'a'));
  CheckKey(1, Key('A', 'z'));
  CheckKey(2, Key('Koblenz', 'x'));
  CheckKey(3, Key(RawByteString('K' + #$94 + 'ln'), 'x'));
  CheckKey(4, Key('Koln', 'x'));
  ValidateDBParadoxSecondaryIndexFilesWithComparators(DataTemplate, IndexTemplate,
    Built.DataFile, Built.IndexFile, 1, 1, Factory);
  Records[0].Key[1] := 0;
  Records[0].Key[2] := Ord('x');
  Rejected := False;
  try
    Built := BuildDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
      IndexTemplate, 1, Records, Factory);
  except
    on E: EDBParadoxSecondaryKeyError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Malformed alpha padding must be rejected.');
  Rejected := False;
  try
    Built := BuildDBParadoxSecondaryIndexFilesWithComparators(EmptyXgTemplate(True),
      IndexTemplate, 1, Records, Factory);
  except
    on E: EDBParadoxComparatorNotFound do Rejected := True;
  end;
  CheckTrue(Rejected, 'A comparator must not be used for a different sort order.');
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  Intl850SortsTextAndNumericSegments;
var
  DataTemplate, IndexTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Factory: TDBParadoxComparatorFactory;
  Offset: SizeInt;
begin
  DataTemplate := EmptyXgTemplate(True);
  WriteUInt16LE(DataTemplate, 0, 26);
  DataTemplate[$7A] := $04;
  DataTemplate[$7B] := 4;
  IndexTemplate := EmptyYgTemplate;
  WriteUInt16LE(IndexTemplate, 0, 30);
  IndexTemplate[$5A] := $04;
  IndexTemplate[$5B] := 4;
  Offset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  Inc(Offset, Length('GroupKey') + 1 + Length('Suffix') + 1 +
    Length('Blk Num') + 1 + 3 * SizeOf(Word));
  FillChar(DataTemplate[Offset], 32, 0);
  WriteAscii(DataTemplate, Offset, 'intl850');
  WriteAscii(DataTemplate, Offset, 'GrpSynthetic');
  SetLength(Records, 3);
  Records[0] := MakeRecord(SingleFieldKey('a', 0), 1);
  Records[0].Key[20] := $80; Records[0].Key[23] := 2;
  Records[1] := MakeRecord(SingleFieldKey('A', 0), 1);
  Records[1].Key[20] := $80; Records[1].Key[23] := 1;
  Records[2] := MakeRecord(SingleFieldKey('b', 0), 1);
  Records[2].Key[20] := $80; Records[2].Key[23] := 0;
  Factory := TDBParadoxComparatorFactory.Create;
  try
  Factory.RegisterComparatorForSortOrder('intl850',
    TDBParadoxIntl850Comparator.Create);
  Built := BuildDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
    IndexTemplate, 1, Records, Factory);
  CheckEquals(0, CompareByte(Built.DataFile[$800 + 6],
    Records[1].Key[0], Length(Records[1].Key)));
  CheckEquals(0, CompareByte(Built.DataFile[$800 + 6 + 26],
    Records[0].Key[0], Length(Records[0].Key)));
  CheckEquals(0, CompareByte(Built.DataFile[$800 + 6 + 52],
    Records[2].Key[0], Length(Records[2].Key)));
  ValidateDBParadoxSecondaryIndexFilesWithComparators(DataTemplate, IndexTemplate,
    Built.DataFile, Built.IndexFile, 1, 1, Factory);
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  Intl850ValidatesMultiBlockTrees;
var
  DataTemplate, IndexTemplate, Damaged, FirstKey: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Factory: TDBParadoxComparatorFactory;
  Offset, I: SizeInt;
  Group: RawByteString;
  Rejected: Boolean;
begin
  DataTemplate := EmptyXgTemplate(True);
  IndexTemplate := EmptyYgTemplate;
  Offset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  Inc(Offset, Length('GroupKey') + 1 + Length('Suffix') + 1 +
    Length('Blk Num') + 1 + 3 * SizeOf(Word));
  FillChar(DataTemplate[Offset], 32, 0);
  WriteAscii(DataTemplate, Offset, 'intl850');
  WriteAscii(DataTemplate, Offset, 'GrpSynthetic');
  SetLength(Records, 200);
  for I := 0 to High(Records) do
  begin
    case I mod 3 of
      0: Group := 'Koln';
      1: Group := RawByteString('K' + #$94 + 'ln');
    else
      Group := 'Koblenz';
    end;
    Records[I] := MakeRecord(Key(Group, Format('%.6d', [199 - I])), 1);
  end;
  Factory := TDBParadoxComparatorFactory.Create;
  try
  Factory.RegisterComparatorForSortOrder('intl850',
    TDBParadoxIntl850Comparator.Create);
  Built := BuildDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
    IndexTemplate, 1, Records, Factory);
  CheckTrue(Built.DataFile[$0C] > 1, 'Expected multiple XG data blocks.');
  ValidateDBParadoxSecondaryIndexFilesWithComparators(DataTemplate, IndexTemplate,
    Built.DataFile, Built.IndexFile, 1, 1, Factory);
  Rejected := False;
  try
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 1);
  except
    on E: EDBParadoxSecondaryIndexValidationError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Bytewise validation must not accept this collation order.');
  Damaged := Copy(Built.DataFile, 0, Length(Built.DataFile));
  FirstKey := Copy(Damaged, $800 + 6, 28);
  Move(Damaged[$800 + 6 + 30], Damaged[$800 + 6], 28);
  Move(FirstKey[0], Damaged[$800 + 6 + 30], 28);
  Rejected := False;
  try
    ValidateDBParadoxSecondaryIndexFilesWithComparators(DataTemplate, IndexTemplate,
      Damaged, Built.IndexFile, 1, 1, Factory);
  except
    on E: EDBParadoxSecondaryIndexValidationError do Rejected := True;
  end;
  CheckTrue(Rejected, 'An out-of-order XG block must be rejected.');
  Damaged := Copy(Built.IndexFile, 0, Length(Built.IndexFile));
  Damaged[$800 + 6] := Ord('X');
  Rejected := False;
  try
    ValidateDBParadoxSecondaryIndexFilesWithComparators(DataTemplate, IndexTemplate,
      Built.DataFile, Damaged, 1, 1, Factory);
  except
    on E: EDBParadoxSecondaryIndexValidationError do Rejected := True;
  end;
  CheckTrue(Rejected, 'An incorrect YG boundary must be rejected.');
  finally
    Factory.Free;
  end;
end;

procedure WriteUInt16LE(var Data: TBytes; Offset: SizeInt; Value: Word);
begin
  Data[Offset] := Byte(Value);
  Data[Offset + 1] := Byte(Value shr 8);
end;

procedure WriteUInt32LE(var Data: TBytes; Offset: SizeInt; Value: Cardinal);
begin
  Data[Offset] := Byte(Value);
  Data[Offset + 1] := Byte(Value shr 8);
  Data[Offset + 2] := Byte(Value shr 16);
  Data[Offset + 3] := Byte(Value shr 24);
end;

procedure WriteAscii(var Data: TBytes; var Offset: SizeInt;
  const Value: AnsiString);
begin
  if Length(Value) > 0 then
    Move(Value[1], Data[Offset], Length(Value));
  Inc(Offset, Length(Value) + 1);
end;

procedure WriteEmptyRootBlock(var Data: TBytes; RecordSize: Word);
var
  Offset: SizeInt;
begin
  SetLength(Data, $1000);
  WriteUInt16LE(Data, $0A, 1);
  WriteUInt16LE(Data, $0C, 1);
  WriteUInt16LE(Data, $0E, 1);
  WriteUInt16LE(Data, $10, 1);
  Offset := $800;
  WriteUInt16LE(Data, Offset, 0);
  WriteUInt16LE(Data, Offset + 2, 0);
  WriteUInt16LE(Data, Offset + 4, Word(-SmallInt(RecordSize)));
end;

function TTestDBParadoxSecondaryIndexBuilder.EmptyXgTemplate(
  CaseInsensitive: Boolean): TBytes;
var
  NamesOffset, FieldMapEnd: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 30);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 8;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 3);
  WriteUInt16LE(Result, $23, 2);
  Result[$2F] := 0;
  Result[$39] := $0C;
  if CaseInsensitive then
    Result[$55] := 1;
  Result[$78] := $01;
  Result[$79] := 20;
  Result[$7A] := $01;
  Result[$7B] := 8;
  Result[$7C] := $03;
  Result[$7D] := 2;
  NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  WriteAscii(Result, NamesOffset, 'GroupKey');
  WriteAscii(Result, NamesOffset, 'Suffix');
  WriteAscii(Result, NamesOffset, 'Blk Num');
  FieldMapEnd := NamesOffset + 3 * SizeOf(Word);
  WriteAscii(Result, FieldMapEnd, 'DBWINUS0');
  WriteAscii(Result, FieldMapEnd, 'GrpSynthetic');
end;

function TTestDBParadoxSecondaryIndexBuilder.EmptyX02Template: TBytes;
var
  NamesOffset, FieldMapEnd: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 26);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 5;
  Result[5] := 2;
  Result[$15] := 1;
  WriteUInt16LE(Result, $21, 3);
  WriteUInt16LE(Result, $23, 2);
  Result[$2F] := 0;
  Result[$39] := $0C;
  Result[$78] := $01;
  Result[$79] := 20;
  Result[$7A] := $04;
  Result[$7B] := 4;
  Result[$7C] := $03;
  Result[$7D] := 2;
  NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  WriteAscii(Result, NamesOffset, 'GroupKey');
  WriteAscii(Result, NamesOffset, 'Sec Key');
  WriteAscii(Result, NamesOffset, 'Hint');
  FieldMapEnd := NamesOffset + 3 * SizeOf(Word);
  WriteAscii(Result, FieldMapEnd, 'DBWINUS0');
  WriteAscii(Result, FieldMapEnd, 'GroupKey');
end;

function TTestDBParadoxSecondaryIndexBuilder.EmptyY02Template: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 30);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 4;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 2);
  Result[$58] := $01;
  Result[$59] := 20;
  Result[$5A] := $04;
  Result[$5B] := 4;
end;

function TTestDBParadoxSecondaryIndexBuilder.EmptyYgTemplate: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 34);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 7;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 2);
  Result[$58] := $01;
  Result[$59] := 20;
  Result[$5A] := $01;
  Result[$5B] := 8;
end;

function TTestDBParadoxSecondaryIndexBuilder.Key(const Group,
  Suffix: AnsiString): TBytes;
var
  Index: SizeInt;
begin
  Result := nil;
  SetLength(Result, 28);
  for Index := 1 to Length(Group) do
    Result[Index - 1] := Byte(Group[Index]);
  for Index := 1 to Length(Suffix) do
    Result[20 + Index - 1] := Byte(Suffix[Index]);
end;

function TTestDBParadoxSecondaryIndexBuilder.SingleFieldKey(
  const Group: AnsiString; ID: Cardinal): TBytes;
var
  Index: SizeInt;
begin
  Result := nil;
  SetLength(Result, 24);
  for Index := 1 to Length(Group) do
    Result[Index - 1] := Byte(Group[Index]);
  WriteUInt32LE(Result, 20, ID);
end;

function TTestDBParadoxSecondaryIndexBuilder.MakeRecord(
  const AKey: TBytes; DataBlockNumber: Integer): TDBParadoxSecondaryRecord;
begin
  Result.Key := Copy(AKey, 0, Length(AKey));
  Result.DataBlockNumber := DataBlockNumber;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.BuildMixedMultiBlockFixture(
  CaseInsensitive: Boolean; out DataTemplate, IndexTemplate: TBytes;
  out Built: TDBParadoxBuiltSecondaryIndex; RecordCount: Integer);
var
  NamesOffset: SizeInt;
  Index, Value: Integer;
  Records: TDBParadoxSecondaryRecords;
begin
  DataTemplate := EmptyXgTemplate(CaseInsensitive);
  WriteUInt16LE(DataTemplate, 0, 14);
  WriteUInt16LE(DataTemplate, $21, 4);
  WriteUInt16LE(DataTemplate, $23, 3);
  DataTemplate[$78] := $04; DataTemplate[$79] := 4;
  DataTemplate[$7A] := $01; DataTemplate[$7B] := 4;
  DataTemplate[$7C] := $16; DataTemplate[$7D] := 4;
  DataTemplate[$7E] := $03; DataTemplate[$7F] := 2;
  NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261;
  FillChar(DataTemplate[$80], Length(DataTemplate) - $80, 0);
  WriteAscii(DataTemplate, NamesOffset, 'Reference');
  WriteAscii(DataTemplate, NamesOffset, 'Text');
  WriteAscii(DataTemplate, NamesOffset, 'ID');
  WriteAscii(DataTemplate, NamesOffset, 'Blk Num');
  Inc(NamesOffset, 4 * SizeOf(Word));
  WriteAscii(DataTemplate, NamesOffset, 'DBWINUS0');
  WriteAscii(DataTemplate, NamesOffset, 'Mixed');
  IndexTemplate := EmptyYgTemplate;
  WriteUInt16LE(IndexTemplate, 0, 18);
  WriteUInt16LE(IndexTemplate, $21, 3);
  IndexTemplate[$58] := $04; IndexTemplate[$59] := 4;
  IndexTemplate[$5A] := $01; IndexTemplate[$5B] := 4;
  IndexTemplate[$5C] := $16; IndexTemplate[$5D] := 4;
  SetLength(Records, RecordCount);
  for Index := 0 to High(Records) do
  begin
    Value := RecordCount - 1 - Index;
    Records[Index].Key := [$80,0,Byte(Value shr 8),Byte(Value and $FF),
      Ord('a'),Ord('b'),$20,0, $80,0,Byte((Value + 256) shr 8),
      Byte(Value and $FF)];
    Records[Index].DataBlockNumber := 1;
  end;
  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.ChecksMixedMultiLevelTree;
const
  TotalRecords = 10623;
  XgBlocks = 114;
  PerXgBlock = 94;
  EntriesPerLeaf = 57;
var
  DataTemplate, IndexTemplate, Expected: TBytes;
  Built: TDBParadoxBuiltSecondaryIndex;
  Mode, Block, DataOffset, LeafOffset, EntryOffset, RootOffset,
    FirstValue, LastValue, Count, Leaf, I: Integer;

  procedure CheckKey(const Actual: TBytes; Offset, Value: Integer);
  begin
    Expected := [$80,0,Byte(Value shr 8),Byte(Value and $FF),
      Ord('a'),Ord('b'),$20,0, $80,0,Byte((Value + 256) shr 8),
      Byte(Value and $FF)];
    if Mode = 1 then
    begin
      Expected[4] := Ord('A');
      Expected[5] := Ord('B');
    end;
    CheckTrue(CompareMem(@Expected[0], @Actual[Offset], 12),
      'The entire mixed tree boundary must match its expected bytes.');
  end;

  procedure CheckEntry(Offset, Value, Reference, DeclaredCount: Integer);
  begin
    CheckKey(Built.IndexFile, Offset, Value);
    CheckEquals($80 or (Reference shr 8), Integer(Built.IndexFile[Offset + 12]));
    CheckEquals(Reference and $FF, Integer(Built.IndexFile[Offset + 13]));
    CheckEquals($80 or (DeclaredCount shr 8),
      Integer(Built.IndexFile[Offset + 14]));
    CheckEquals(DeclaredCount and $FF, Integer(Built.IndexFile[Offset + 15]));
    CheckEquals($80, Integer(Built.IndexFile[Offset + 16]));
    CheckEquals(0, Integer(Built.IndexFile[Offset + 17]));
  end;

begin
  for Mode := 0 to 1 do
  begin
    BuildMixedMultiBlockFixture(Mode = 1, DataTemplate, IndexTemplate,
      Built, TotalRecords);
    CheckEquals($800 + XgBlocks * $800, Length(Built.DataFile));
    CheckEquals(XgBlocks, Integer(Built.DataFile[$0C]));
    CheckEquals(0, Integer(Built.DataFile[$0D]));
    CheckEquals($800 + 3 * $800, Length(Built.IndexFile));
    CheckEquals(3, Integer(Built.IndexFile[$0C]));
    CheckEquals(0, Integer(Built.IndexFile[$0D]));
    CheckEquals(3, Integer(Built.IndexFile[$1E]));
    CheckEquals(0, Integer(Built.IndexFile[$1F]));
    CheckEquals(2, Integer(Built.IndexFile[$20]));
    CheckEquals(116, Integer(Built.IndexFile[6]));
    for I := 7 to 9 do CheckEquals(0, Integer(Built.IndexFile[I]));
    for Block := 0 to XgBlocks - 1 do
    begin
      FirstValue := Block * PerXgBlock;
      Count := PerXgBlock;
      if Block = XgBlocks - 1 then Count := 1;
      LastValue := FirstValue + Count - 1;
      DataOffset := $800 + Block * $800;
      CheckEquals((Count - 1) * 14,
        Integer(Built.DataFile[DataOffset + 4]) +
        (Integer(Built.DataFile[DataOffset + 5]) shl 8));
      CheckKey(Built.DataFile, DataOffset + 6, FirstValue);
      CheckKey(Built.DataFile, DataOffset + 6 + (Count - 1) * 14, LastValue);
      Leaf := Block div EntriesPerLeaf;
      I := Block mod EntriesPerLeaf;
      LeafOffset := $800 + Leaf * $800;
      EntryOffset := LeafOffset + 6 + I * 18;
      CheckEntry(EntryOffset, FirstValue, Block + 1, Count);
    end;
    for Leaf := 0 to 1 do
    begin
      LeafOffset := $800 + Leaf * $800;
      CheckEquals(Leaf + 2, Integer(Built.IndexFile[LeafOffset]));
      CheckEquals(Leaf, Integer(Built.IndexFile[LeafOffset + 2]));
      CheckEquals((EntriesPerLeaf - 1) * 18,
        Integer(Built.IndexFile[LeafOffset + 4]) +
        (Integer(Built.IndexFile[LeafOffset + 5]) shl 8));
    end;
    RootOffset := $800 + 2 * $800;
    CheckEquals(0, Integer(Built.IndexFile[RootOffset]));
    CheckEquals(2, Integer(Built.IndexFile[RootOffset + 2]));
    CheckEquals(18, Integer(Built.IndexFile[RootOffset + 4]) +
      (Integer(Built.IndexFile[RootOffset + 5]) shl 8));
    CheckEntry(RootOffset + 6, 0, 1, 5358);
    CheckEntry(RootOffset + 24, 5358, 2, 5265);
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 1);
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.RejectsDamagedMixedMultiLevelTree;
const
  TotalRecords = 10623;
  Leaf1 = $800 + 6;
  Leaf2 = $1000 + 6;
  Root1 = $1800 + 6;
  Root2 = Root1 + 18;
var
  DataTemplate, IndexTemplate, DataFile, IndexFile: TBytes;
  Built: TDBParadoxBuiltSecondaryIndex;
  Mode, Damage: Integer;
  ExpectedMessage: string;
  Rejected: Boolean;

  procedure SetShort(Offset, Value: Integer);
  begin
    IndexFile[Offset] := $80 or Byte(Value shr 8);
    IndexFile[Offset + 1] := Byte(Value and $FF);
  end;

begin
  for Mode := 0 to 1 do
  begin
    BuildMixedMultiBlockFixture(Mode = 1, DataTemplate, IndexTemplate,
      Built, TotalRecords);
    for Damage := 0 to 13 do
    begin
      DataFile := Copy(Built.DataFile, 0, Length(Built.DataFile));
      IndexFile := Copy(Built.IndexFile, 0, Length(Built.IndexFile));
      case Damage of
        0: begin
          SetShort(Root2 + 12, 1);
          ExpectedMessage := 'more than once';
        end;
        1: begin
          WriteUInt16LE(IndexFile, $1800 + 4, 0);
          WriteUInt32LE(IndexFile, 6, 115);
          ExpectedMessage := 'unreachable from the root';
        end;
        2: begin
          SetShort(Root2 + 12, 4);
          ExpectedMessage := 'nonexistent block';
        end;
        3: begin
          IndexFile[Root2 + 11] := IndexFile[Root2 + 11] xor 1;
          ExpectedMessage := 'incorrect boundary key';
        end;
        4: begin
          SetShort(Root2 + 14, 5266);
          ExpectedMessage := 'incorrect boundary key or record count';
        end;
        5: begin
          SetShort(Leaf2 + 12, 1);
          ExpectedMessage := 'more than once';
        end;
        6: begin
          IndexFile[Leaf2 + 11] := IndexFile[Leaf2 + 11] xor 1;
          ExpectedMessage := 'incorrect boundary key';
        end;
        7: begin
          SetShort(Leaf2 + 14, 95);
          ExpectedMessage := 'incorrect boundary key or record count';
        end;
        8: begin
          WriteUInt16LE(IndexFile, $800 + 4, 55 * 18);
          WriteUInt32LE(IndexFile, 6, 115);
          SetShort(Root1 + 14, 5264);
          ExpectedMessage := 'does not reference XG block 57';
        end;
        9: begin
          SetLength(IndexFile, Length(IndexFile) - 1);
          ExpectedMessage := 'file length';
        end;
        10: begin
          SetShort(Root2 + 12, 3);
          ExpectedMessage := 'contains a cycle';
        end;
        11: begin
          SetShort(Leaf2 + 12, 0);
          ExpectedMessage := 'must be positive';
        end;
        12: begin
          SetShort(Leaf2 + 12, 115);
          ExpectedMessage := 'nonexistent XG block';
        end;
        13: begin
          SetLength(DataFile, Length(DataFile) - 1);
          ExpectedMessage := 'file length';
        end;
      end;
      Rejected := False;
      try
        ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
          DataFile, IndexFile, 1, 1);
      except
        on E: EDBParadoxSecondaryIndexValidationError do
        begin
          Rejected := True;
          CheckTrue(Pos(ExpectedMessage, E.Message) > 0,
            'Unexpected refusal: ' + E.Message);
        end;
      end;
      CheckTrue(Rejected, 'The damaged multilevel tree must be refused.');
    end;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.ChecksMixedMultiBlockBoundaries;
const
  Counts: array[0..2] of Integer = (94, 94, 12);
  First: array[0..2] of Byte = (0, 94, 188);
  Last: array[0..2] of Byte = (93, 187, 199);
var
  DataTemplate, IndexTemplate, Expected: TBytes;
  Built: TDBParadoxBuiltSecondaryIndex;
  Mode, Block, DataOffset, YgOffset: Integer;

  procedure CheckKey(const Actual: TBytes; Offset: Integer; Number: Byte);
  begin
    if Mode = 0 then
      Expected := [$80,0,0,Number, Ord('a'),Ord('b'),$20,0, $80,0,1,Number]
    else
      Expected := [$80,0,0,Number, Ord('A'),Ord('B'),$20,0, $80,0,1,Number];
    CheckTrue(CompareMem(@Expected[0], @Actual[Offset], 12),
      'The entire mixed boundary key must match the independent expectation.');
  end;

begin
  for Mode := 0 to 1 do
  begin
    BuildMixedMultiBlockFixture(Mode = 1, DataTemplate, IndexTemplate, Built);
    CheckEquals($800 + 3 * $800, Length(Built.DataFile));
    CheckEquals(3, Integer(Built.DataFile[$0C]));
    CheckEquals($1000, Length(Built.IndexFile));
    CheckEquals(1, Integer(Built.IndexFile[$0C]));
    CheckEquals(1, Integer(Built.IndexFile[$20]));
    CheckEquals(3, Integer(Built.IndexFile[6]));
    for Block := 0 to 2 do
    begin
      DataOffset := $800 + Block * $800;
      YgOffset := $800 + 6 + Block * 18;
      CheckEquals((Counts[Block] - 1) * 14,
        Integer(Built.DataFile[DataOffset + 4]) +
        (Integer(Built.DataFile[DataOffset + 5]) shl 8));
      CheckKey(Built.DataFile, DataOffset + 6, First[Block]);
      CheckKey(Built.DataFile, DataOffset + 6 + (Counts[Block] - 1) * 14,
        Last[Block]);
      CheckKey(Built.IndexFile, YgOffset, First[Block]);
      CheckEquals($80, Integer(Built.IndexFile[YgOffset + 12]));
      CheckEquals(Block + 1, Integer(Built.IndexFile[YgOffset + 13]));
      CheckEquals($80, Integer(Built.IndexFile[YgOffset + 14]));
      CheckEquals(Counts[Block], Integer(Built.IndexFile[YgOffset + 15]));
      CheckEquals($80, Integer(Built.IndexFile[YgOffset + 16]));
      CheckEquals(0, Integer(Built.IndexFile[YgOffset + 17]));
    end;
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 1);
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.RejectsDamagedMixedMultiBlockTree;
var
  DataTemplate, IndexTemplate, DataFile, IndexFile: TBytes;
  Built: TDBParadoxBuiltSecondaryIndex;
  Mode, Damage: Integer;
  ExpectedMessage: string;
  Rejected: Boolean;
const
  Entry1 = $800 + 6;
  Entry2 = Entry1 + 18;
begin
  for Mode := 0 to 1 do
  begin
    BuildMixedMultiBlockFixture(Mode = 1, DataTemplate, IndexTemplate, Built);
    for Damage := 0 to 5 do
    begin
      DataFile := Copy(Built.DataFile, 0, Length(Built.DataFile));
      IndexFile := Copy(Built.IndexFile, 0, Length(Built.IndexFile));
      case Damage of
        0: begin
          IndexFile[Entry2 + 13] := 1;
          ExpectedMessage := 'more than once';
        end;
        1: begin
          WriteUInt16LE(IndexFile, $800 + 4, 18);
          WriteUInt32LE(IndexFile, 6, 2);
          ExpectedMessage := 'does not reference XG block 3';
        end;
        2: begin
          IndexFile[Entry2 + 11] := IndexFile[Entry2 + 11] xor 1;
          ExpectedMessage := 'incorrect boundary key';
        end;
        3: begin
          Inc(IndexFile[Entry2 + 15]);
          ExpectedMessage := 'incorrect boundary key or record count';
        end;
        4: begin
          SetLength(IndexFile, Length(IndexFile) - 1);
          ExpectedMessage := 'file length';
        end;
        5: begin
          IndexFile[Entry2 + 13] := 0;
          ExpectedMessage := 'must be positive';
        end;
      end;
      Rejected := False;
      try
        ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
          DataFile, IndexFile, 1, 1);
      except
        on E: EDBParadoxSecondaryIndexValidationError do
        begin
          Rejected := True;
          CheckTrue(Pos(ExpectedMessage, E.Message) > 0,
            'Unexpected refusal: ' + E.Message);
        end;
      end;
      CheckTrue(Rejected, 'The damaged multiblock tree must be refused.');
    end;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  BuildsStableCaseInsensitiveCompositeIndex;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  BlockOffset, RecordOffset: SizeInt;
begin
  SetLength(Records, 5);
  Records[0] := MakeRecord(Key('Alpha', 'B'), 1);
  Records[1] := MakeRecord(Key('Alpha', 'A'), 2);
  Records[2] := MakeRecord(Key('Alpha', 'A'), 3);
  Records[3] := MakeRecord(Key('alpha', 'A'), 4);
  Records[4] := MakeRecord(Key('Beta', 'A'), 5);

  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(True), EmptyYgTemplate, 1, Records);

  CheckEquals($1000, Length(Built.DataFile));
  CheckEquals(5, LongInt(Built.DataFile[6]));
  CheckEquals(1, Built.DataFile[$0C]);
  CheckEquals(1, Built.DataFile[$2F]);
  CheckEquals($1000, Length(Built.IndexFile));
  CheckEquals(1, LongInt(Built.IndexFile[6]));
  CheckEquals(1, Built.IndexFile[$1E]);
  CheckEquals(1, Built.IndexFile[$20]);

  BlockOffset := $800;
  CheckEquals(0, Built.DataFile[BlockOffset]);
  CheckEquals(0, Built.DataFile[BlockOffset + 1]);
  CheckEquals(120, Built.DataFile[BlockOffset + 4]);
  RecordOffset := BlockOffset + 6;
  CheckEquals(Ord('A'), Built.DataFile[RecordOffset]);
  CheckEquals(Ord('A'), Built.DataFile[RecordOffset + 20]);
  CheckEquals($80, Built.DataFile[RecordOffset + 28]);
  CheckEquals(2, Built.DataFile[RecordOffset + 29]);
  RecordOffset := RecordOffset + 30;
  CheckEquals(3, Built.DataFile[RecordOffset + 29]);
  RecordOffset := RecordOffset + 30;
  CheckEquals(4, Built.DataFile[RecordOffset + 29]);
  RecordOffset := RecordOffset + 30;
  CheckEquals(Ord('B'), Built.DataFile[RecordOffset + 20]);
  CheckEquals(Ord('B'), Built.DataFile[RecordOffset + 30]);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  PreservesCaseOnCaseSensitiveIndex;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  BlockOffset: SizeInt;
begin
  SetLength(Records, 2);
  Records[0] := MakeRecord(Key('alpha', 'A'), 1);
  Records[1] := MakeRecord(Key('Alpha', 'A'), 2);

  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);

  BlockOffset := $800 + 6;
  CheckEquals(Ord('A'), Built.DataFile[BlockOffset]);
  CheckEquals(Ord('l'), Built.DataFile[BlockOffset + 1]);
  BlockOffset := BlockOffset + 30;
  CheckEquals(Ord('a'), Built.DataFile[BlockOffset]);
  CheckEquals(Ord('l'), Built.DataFile[BlockOffset + 1]);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  BuildsMultipleSecondaryDataBlocks;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Index, BlockOffset, RecordOffset, RecordsInBlock: SizeInt;
  BlockNumber1Count, BlockNumber2Count: SizeInt;
begin
  SetLength(Records, 75);
  for Index := 0 to High(Records) do
    Records[Index] := MakeRecord(
      Key('Group' + Format('%.2d', [Index mod 5]),
        Chr(Ord('A') + Index mod 3)), Index div 62 + 1);

  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);

  CheckEquals(75, LongInt(Built.DataFile[6]));
  CheckEquals(2, Built.DataFile[$0A]);
  CheckEquals($1800, Length(Built.DataFile));
  CheckEquals(2, Built.DataFile[$800]);
  CheckEquals(0, Built.DataFile[$802]);
  CheckEquals(0, Built.DataFile[$803]);
  CheckEquals(10, Built.DataFile[$804]);
  CheckEquals(5, Built.DataFile[$805]);
  CheckEquals(0, Built.DataFile[$1000]);
  CheckEquals(1, Built.DataFile[$1002]);
  CheckEquals(0, Built.DataFile[$1003]);
  CheckEquals($84, Built.DataFile[$1004]);
  CheckEquals(3, Built.DataFile[$1005]);

  BlockNumber1Count := 0;
  BlockNumber2Count := 0;
  for Index := 0 to 1 do
  begin
    BlockOffset := $800 + Index * $800;
    RecordsInBlock := SmallInt(
      Word(Built.DataFile[BlockOffset + 4]) or
      (Word(Built.DataFile[BlockOffset + 5]) shl 8)) div 30 + 1;
    RecordOffset := BlockOffset + 6;
    while RecordsInBlock > 0 do
    begin
      CheckEquals($80, Built.DataFile[RecordOffset + 28]);
      case Built.DataFile[RecordOffset + 29] of
        1: Inc(BlockNumber1Count);
        2: Inc(BlockNumber2Count);
      else
        Fail('Secondary record references an unexpected table data block.');
      end;
      Inc(RecordOffset, 30);
      Dec(RecordsInBlock);
    end;
  end;
  CheckEquals(62, BlockNumber1Count);
  CheckEquals(13, BlockNumber2Count);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  ChecksSecondaryIndexTreeDepthBoundary;
const
  RecordsPerSecondaryDataBlock = 44;
  SecondaryIndexLeafCapacity = 60;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Index: SizeInt;
begin
  Records := nil;
  SetLength(Records, RecordsPerSecondaryDataBlock *
    SecondaryIndexLeafCapacity);
  for Index := 0 to High(Records) do
    Records[Index] := MakeRecord(
      Key('Group' + Format('%.2d', [Index mod 5]), 'A'),
      Index div 62 + 1);

  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);
  CheckEquals(60, Built.DataFile[$0A]);
  CheckEquals(1, Built.IndexFile[$0C]);
  CheckEquals(1, Built.IndexFile[$20]);

  SetLength(Records, Length(Records) + 1);
  Index := High(Records);
  Records[Index] := MakeRecord(
    Key('Group' + Format('%.2d', [Index mod 5]), 'A'),
    Index div 62 + 1);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);
  CheckEquals(61, Built.DataFile[$0A]);
  CheckEquals(3, Built.IndexFile[$0C]);
  CheckEquals(2, Built.IndexFile[$20]);
  CheckEquals(63, Built.IndexFile[6] + (Built.IndexFile[7] shl 8));
  ValidateDBParadoxSecondaryIndexFiles(EmptyXgTemplate(False),
    EmptyYgTemplate, Built.DataFile, Built.IndexFile, 1, 43);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  ChecksWideSecondaryDataCapacity;
const
  FirstFieldLength = 40;
  SecondFieldLength = 16;
  KeyLength = FirstFieldLength + SecondFieldLength;
  SecondaryRecordSize = KeyLength + 2;
var
  DataTemplate, IndexTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Index: SizeInt;
  GroupName: AnsiString;
begin
  DataTemplate := EmptyXgTemplate(False);
  DataTemplate[0] := SecondaryRecordSize;
  DataTemplate[1] := 0;
  DataTemplate[$79] := FirstFieldLength;
  DataTemplate[$7B] := SecondFieldLength;
  IndexTemplate := EmptyYgTemplate;
  IndexTemplate[0] := KeyLength + 6;
  IndexTemplate[1] := 0;
  IndexTemplate[$59] := FirstFieldLength;
  IndexTemplate[$5B] := SecondFieldLength;

  Records := nil;
  SetLength(Records, 45);
  for Index := 0 to High(Records) do
  begin
    Records[Index].Key := nil;
    SetLength(Records[Index].Key, KeyLength);
    GroupName := AnsiString(Format('Group%.2d', [Index mod 5]));
    Move(GroupName[1], Records[Index].Key[0], Length(GroupName));
    Records[Index].Key[FirstFieldLength] :=
      Byte(Ord('A') + Index mod 3);
    Records[Index].DataBlockNumber := Index div 62 + 1;
  end;

  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  CheckEquals(3, Built.DataFile[$0A]);
  CheckEquals($800 + 3 * $800, Length(Built.DataFile));
  CheckEquals(1, Built.IndexFile[$0C]);
  CheckEquals(1, Built.IndexFile[$20]);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsNonAsciiCaseFoldingAndInvalidKeys;
var
  Records: TDBParadoxSecondaryRecords;
  InvalidTemplate, IndexTemplate: TBytes;
begin
  SetLength(Records, 1);
  Records[0] := MakeRecord(Key('Älpha', 'A'), 1);
  try
    BuildDBParadoxSecondaryIndexFiles(
      EmptyXgTemplate(True), EmptyYgTemplate, 1, Records);
    Fail('Expected unmeasured non-ASCII case folding to be rejected.');
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do ;
  end;

  Records[0] := MakeRecord(Key('Alpha', 'A'), 1);
  SetLength(Records[0].Key, 27);
  try
    BuildDBParadoxSecondaryIndexFiles(
      EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);
    Fail('Expected a malformed key width to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexBuildError do ;
  end;

  InvalidTemplate := EmptyXgTemplate(False);
  InvalidTemplate[$55] := 2;
  IndexTemplate := EmptyYgTemplate;
  Records[0] := MakeRecord(Key('Alpha', 'A'), 1);
  try
    BuildDBParadoxSecondaryIndexFiles(
      InvalidTemplate, IndexTemplate, 1, Records);
    Fail('Expected an unknown XG option to be rejected.');
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do ;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RebuildsBdeEmptyRootBlockTemplates;
var
  Records: TDBParadoxSecondaryRecords;
  DataTemplate, IndexTemplate: TBytes;
  Built: TDBParadoxBuiltSecondaryIndex;
begin
  SetLength(Records, 2);
  Records[0] := MakeRecord(Key('Alpha', 'A'), 1);
  Records[1] := MakeRecord(Key('Beta', 'A'), 1);
  DataTemplate := EmptyXgTemplate(False);
  IndexTemplate := EmptyYgTemplate;
  WriteEmptyRootBlock(DataTemplate, 30);
  WriteEmptyRootBlock(IndexTemplate, 34);

  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  CheckEquals($1000, Length(Built.DataFile));
  CheckEquals($1000, Length(Built.IndexFile));
  CheckEquals(2, LongInt(Built.DataFile[6]));
  CheckEquals(1, LongInt(Built.IndexFile[6]));

  DataTemplate[$800 + 4] := 0;
  DataTemplate[$800 + 5] := 0;
  try
    BuildDBParadoxSecondaryIndexFiles(
      DataTemplate, IndexTemplate, 1, Records);
    Fail('Expected a nonempty XG root block to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexBuildError do ;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  WritesEncryptedSecondaryDataAndIndexBlocks;
const
  EncryptionKey: Cardinal = $37A75081;
var
  XgTemplate, YgTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Block: TBytes;
  procedure EncryptTemplate(var Template: TBytes);
  begin
    Template[$25] := 0;
    Template[$26] := $FF;
    Template[$27] := 0;
    Template[$28] := $FF;
    Template[$5C] := Byte(EncryptionKey and $FF);
    Template[$5D] := Byte((EncryptionKey shr 8) and $FF);
    Template[$5E] := Byte((EncryptionKey shr 16) and $FF);
    Template[$5F] := Byte((EncryptionKey shr 24) and $FF);
  end;
begin
  XgTemplate := EmptyXgTemplate(True);
  YgTemplate := EmptyYgTemplate;
  EncryptTemplate(XgTemplate);
  EncryptTemplate(YgTemplate);
  SetLength(Records, 2);
  Records[0] := MakeRecord(Key('Alpha', 'B'), 1);
  Records[1] := MakeRecord(Key('Beta', 'A'), 2);

  Built := BuildDBParadoxSecondaryIndexFiles(
    XgTemplate, YgTemplate, 1, Records);

  SetLength(Block, 2 * 1024);
  Move(Built.DataFile[$800], Block[0], Length(Block));
  TBlockCipher.DecryptDatabaseBlock(Block, EncryptionKey, 1);
  CheckEquals(30, Block[4] + (Block[5] shl 8));
  CheckEquals(Ord('A'), Block[6]);
  CheckEquals($FF, Built.IndexFile[$26]);
  CheckEquals($81, Built.IndexFile[$5C]);
  Move(Built.IndexFile[$800], Block[0], Length(Block));
  TBlockCipher.DecryptDatabaseBlock(Block, EncryptionKey, 1);
  CheckEquals(0, Block[4] + (Block[5] shl 8));
  CheckEquals(Ord('A'), Block[6]);
  CheckEquals($FF00FF00, Built.DataFile[$25] +
    (Built.DataFile[$26] shl 8) + (Built.DataFile[$27] shl 16) +
    (Built.DataFile[$28] shl 24));
  ValidateDBParadoxSecondaryIndexFiles(XgTemplate, YgTemplate,
    Built.DataFile, Built.IndexFile, 1, 2);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  DiscoversTemplatesAndFieldNamesFromPopulatedIndexes;
var
  Records: TDBParadoxSecondaryRecords;
  Built, Rebuilt: TDBParadoxBuiltSecondaryIndex;
  EmptyData, EmptyIndex: TBytes;
  KeyFields: TDBParadoxSecondaryIndexFields;
begin
  SetLength(Records, 2);
  Records[0] := MakeRecord(Key('Alpha', 'B'), 1);
  Records[1] := MakeRecord(Key('Beta', 'A'), 2);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(True), EmptyYgTemplate, 1, Records);

  DiscoverDBParadoxSecondaryIndexTemplates(
    Built.DataFile, Built.IndexFile, EmptyData, EmptyIndex, KeyFields);
  CheckEquals(2, Length(KeyFields));
  CheckEquals('GroupKey', KeyFields[0].Name);
  CheckEquals(Ord($01), KeyFields[0].TypeCode);
  CheckEquals(20, KeyFields[0].FieldLength);
  CheckEquals('Suffix', KeyFields[1].Name);
  CheckEquals(8, KeyFields[1].FieldLength);
  Rebuilt := BuildDBParadoxSecondaryIndexFiles(
    EmptyData, EmptyIndex, 2, Records);
  CheckEquals(2, Rebuilt.DataFile[$2F]);

  Records[0] := MakeRecord(SingleFieldKey('Alpha', 1), 1);
  Records[1] := MakeRecord(SingleFieldKey('Beta', 2), 2);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyX02Template, EmptyY02Template, 1, Records);
  DiscoverDBParadoxSecondaryIndexTemplates(
    Built.DataFile, Built.IndexFile, EmptyData, EmptyIndex, KeyFields);
  CheckEquals(2, Length(KeyFields));
  CheckEquals('GroupKey', KeyFields[0].Name);
  CheckEquals('Sec Key', KeyFields[1].Name);
  Rebuilt := BuildDBParadoxSecondaryIndexFiles(
    EmptyData, EmptyIndex, 2, Records);
  CheckEquals(2, Rebuilt.DataFile[$2F]);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsMismatchedDiscoveredIndexMetadata;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  EmptyData, EmptyIndex: TBytes;
  KeyFields: TDBParadoxSecondaryIndexFields;
begin
  SetLength(Records, 1);
  Records[0] := MakeRecord(Key('Alpha', 'A'), 1);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(True), EmptyYgTemplate, 1, Records);
  Built.IndexFile[$59] := Built.IndexFile[$59] + 1;

  try
    DiscoverDBParadoxSecondaryIndexTemplates(
      Built.DataFile, Built.IndexFile, EmptyData, EmptyIndex, KeyFields);
    Fail('Expected mismatched XG/YG field metadata to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexBuildError do ;
  end;
  CheckEquals(0, Length(EmptyData));
  CheckEquals(0, Length(EmptyIndex));
  CheckEquals(0, Length(KeyFields));
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  MapsDiscoveredXgAndClassicIndexesToTableFields;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Fields: TDBParadoxRecordFields;
  Discovered: TDBParadoxSecondaryFamilyIndex;
begin
  SetLength(Fields, 3);
  Fields[0].Name := 'ID';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey';
  Fields[1].TypeCode := $01;
  Fields[1].Length := 20;
  Fields[2].Name := 'Suffix';
  Fields[2].TypeCode := $01;
  Fields[2].Length := 8;
  SetLength(Fields, 4);
  Fields[3].Name := 'Sec Key';
  Fields[3].TypeCode := $04;
  Fields[3].Length := 4;

  SetLength(Records, 2);
  Records[0] := MakeRecord(Key('Alpha', 'B'), 1);
  Records[1] := MakeRecord(Key('Beta', 'A'), 2);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(True), EmptyYgTemplate, 1, Records);
  DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
    '.XG0', '.YG0', Fields, 1, 2, 0, Discovered);
  CheckEquals(2, Length(Discovered.KeyFieldIndexes));
  CheckEquals(1, Discovered.KeyFieldIndexes[0]);
  CheckEquals(2, Discovered.KeyFieldIndexes[1]);

  Fields[2].Name := 'SuffixOther';
  try
    DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
      '.XG0', '.YG0', Fields, 1, 2, 0, Discovered);
    Fail('Expected unknown index field to be rejected.');
  except
    on E: EDBParadoxSecondaryFamilyValidationError do ;
  end;
  CheckEquals(0, Length(Discovered.KeyFieldIndexes));

  Fields[2].Name := 'Suffix';
  Records[0] := MakeRecord(SingleFieldKey('Alpha', 1), 1);
  Records[1] := MakeRecord(SingleFieldKey('Beta', 2), 2);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyX02Template, EmptyY02Template, 1, Records);
  DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
    '.X02', '.Y02', Fields, 1, 2, 0, Discovered);
  CheckEquals(2, Length(Discovered.KeyFieldIndexes));
  CheckEquals(1, Discovered.KeyFieldIndexes[0]);
  CheckEquals(3, Discovered.KeyFieldIndexes[1]);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  DiscoversRepeatedPrimaryKeyFieldWithComparator;
const
  Place: AnsiString = 'Bonn';
var
  DataTemplate, IndexTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Fields: TDBParadoxRecordFields;
  Discovered: TDBParadoxSecondaryFamilyIndex;
  NamesOffset: SizeInt;
  Factory: TDBParadoxComparatorFactory;
begin
  DataTemplate := EmptyXgTemplate(True);
  WriteUInt16LE(DataTemplate, 0, 42);
  DataTemplate[$7B] := 20;
  NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  FillChar(DataTemplate[NamesOffset], Length(DataTemplate) - NamesOffset, 0);
  WriteAscii(DataTemplate, NamesOffset, 'Ort');
  WriteAscii(DataTemplate, NamesOffset, 'Ort');
  WriteAscii(DataTemplate, NamesOffset, 'Blk Num');
  Inc(NamesOffset, 3 * SizeOf(Word));
  WriteAscii(DataTemplate, NamesOffset, 'DBWINUS0');
  WriteAscii(DataTemplate, NamesOffset, 'Ort_');
  IndexTemplate := EmptyYgTemplate;
  WriteUInt16LE(IndexTemplate, 0, 46);
  IndexTemplate[$5B] := 20;
  SetLength(Records, 1);
  SetLength(Records[0].Key, 40);
  FillChar(Records[0].Key[0], 40, 0);
  Move(Place[1], Records[0].Key[0], Length(Place));
  Move(Place[1], Records[0].Key[20], Length(Place));
  Records[0].DataBlockNumber := 1;
  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  SetLength(Fields, 1);
  Fields[0].Name := 'Ort';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 20;
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('DBWINUS0',
      TDBParadoxDBWinUS0Comparator.Create);
    DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
      '.XG0', '.YG0', Fields, 1, 1, 0, Discovered, Factory, 0);
    CheckEquals(2, Length(Discovered.KeyFieldIndexes));
    CheckEquals(0, Discovered.KeyFieldIndexes[0]);
    CheckEquals(0, Discovered.KeyFieldIndexes[1]);
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  CharacterizesMixedNumericAlphaPrimaryKeys;
var
  DataTemplate, IndexTemplate, Expected, Original: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  NamesOffset, I, Mode, Sample: SizeInt;
  Rejected: Boolean;
begin
  DataTemplate := EmptyXgTemplate(False);
  WriteUInt16LE(DataTemplate, 0, 14);
  DataTemplate[$78] := $04; DataTemplate[$79] := 4;
  DataTemplate[$7A] := $01; DataTemplate[$7B] := 4;
  DataTemplate[$7C] := $16; DataTemplate[$7D] := 4;
  DataTemplate[$7E] := $03; DataTemplate[$7F] := 2;
  WriteUInt16LE(DataTemplate, $21, 4);
  WriteUInt16LE(DataTemplate, $23, 3);
  NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261;
  FillChar(DataTemplate[$80], Length(DataTemplate) - $80, 0);
  WriteAscii(DataTemplate, NamesOffset, 'Reference');
  WriteAscii(DataTemplate, NamesOffset, 'Text');
  WriteAscii(DataTemplate, NamesOffset, 'ID');
  WriteAscii(DataTemplate, NamesOffset, 'Blk Num');
  Inc(NamesOffset, 4 * SizeOf(Word));
  WriteAscii(DataTemplate, NamesOffset, 'DBWINUS0');
  WriteAscii(DataTemplate, NamesOffset, 'Mixed');
  IndexTemplate := EmptyYgTemplate;
  WriteUInt16LE(IndexTemplate, 0, 18);
  WriteUInt16LE(IndexTemplate, $21, 3);
  IndexTemplate[$58] := $04; IndexTemplate[$59] := 4;
  IndexTemplate[$5A] := $01; IndexTemplate[$5B] := 4;
  IndexTemplate[$5C] := $16; IndexTemplate[$5D] := 4;
  SetLength(Records, 1);
  for Mode := 0 to 1 do
  begin
    DataTemplate[$55] := Mode;
    for Sample := 0 to 2 do
    begin
      case Sample of
        0: Records[0].Key := [$80,$61,$E4,$01, 0,0,0,0, $80,$61,$E4,$02];
        1: Records[0].Key := [$80,$61,$E4,$01, Ord('a'),Ord('b'),$20,0,
          $80,$61,$E4,$02];
      else
        Records[0].Key := [$80,$61,$E4,$01, $E4,0,0,0, $80,$61,$E4,$02];
      end;
      Records[0].DataBlockNumber := 1;
      if (Mode = 1) and (Sample = 2) then
      begin
        Rejected := False;
        try
          BuildDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate, 1, Records);
        except
          on E: EDBParadoxUnsupportedSecondaryIndexFeature do Rejected := True;
        end;
        CheckTrue(Rejected, 'Non-ASCII case folding must be refused.');
        Continue;
      end;
      case Sample of
        0: Expected := [$80,$61,$E4,$01, 0,0,0,0, $80,$61,$E4,$02];
        1: if Mode = 0 then
            Expected := [$80,$61,$E4,$01, Ord('a'),Ord('b'),$20,0,
              $80,$61,$E4,$02]
          else
            Expected := [$80,$61,$E4,$01, Ord('A'),Ord('B'),$20,0,
              $80,$61,$E4,$02];
      else
        Expected := [$80,$61,$E4,$01, $E4,0,0,0, $80,$61,$E4,$02];
      end;
      Original := Copy(Records[0].Key, 0, 12);
      Built := BuildDBParadoxSecondaryIndexFiles(
        DataTemplate, IndexTemplate, 1, Records);
      for I := 0 to 11 do
      begin
        CheckEquals(Integer(Expected[I]), Integer(Built.DataFile[$806 + I]));
        CheckEquals(Integer(Expected[I]), Integer(Built.IndexFile[$806 + I]));
        CheckEquals(Integer(Original[I]), Integer(Records[0].Key[I]));
      end;
    end;
    NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261 +
      Length('Reference') + 1 + Length('Text') + 1 + Length('ID') + 1 +
      Length('Blk Num') + 1 + 4 * SizeOf(Word);
    FillChar(DataTemplate[NamesOffset], Length(DataTemplate) - NamesOffset, 0);
    WriteAscii(DataTemplate, NamesOffset, 'intl');
    WriteAscii(DataTemplate, NamesOffset, 'Mixed');
    Rejected := False;
    try
      BuildDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate, 1, Records);
    except
      on E: EDBParadoxUnsupportedSecondaryIndexFeature do
        Rejected := Pos('intl', E.Message) > 0;
    end;
    CheckTrue(Rejected, 'The intl template must be refused in both modes.');
    NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261 +
      Length('Reference') + 1 + Length('Text') + 1 + Length('ID') + 1 +
      Length('Blk Num') + 1 + 4 * SizeOf(Word);
    FillChar(DataTemplate[NamesOffset], Length(DataTemplate) - NamesOffset, 0);
    WriteAscii(DataTemplate, NamesOffset, 'DBWINUS0');
    WriteAscii(DataTemplate, NamesOffset, 'Mixed');
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  CharacterizesRepeatedAlphaKeyRoles;
const
  Values: array[0..2] of AnsiString = ('', 'Bonn', 'Bonn ');
  FoldedValues: array[0..2] of AnsiString = ('', 'BONN', 'BONN ');
var
  DataTemplate, IndexTemplate, ExpectedFolded, ExpectedRoles: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Fields: TDBParadoxRecordFields;
  Discovered: TDBParadoxSecondaryFamilyIndex;
  NamesOffset, Index, ByteIndex: SizeInt;
  Rejected: Boolean;
begin
  DataTemplate := EmptyXgTemplate(True);
  WriteUInt16LE(DataTemplate, 0, 42);
  DataTemplate[$7B] := 20;
  NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  FillChar(DataTemplate[NamesOffset], Length(DataTemplate) - NamesOffset, 0);
  WriteAscii(DataTemplate, NamesOffset, 'Ort');
  WriteAscii(DataTemplate, NamesOffset, 'Ort');
  WriteAscii(DataTemplate, NamesOffset, 'Blk Num');
  Inc(NamesOffset, 3 * SizeOf(Word));
  WriteAscii(DataTemplate, NamesOffset, 'DBWINUS0');
  WriteAscii(DataTemplate, NamesOffset, 'Ort_');
  IndexTemplate := EmptyYgTemplate;
  WriteUInt16LE(IndexTemplate, 0, 46);
  IndexTemplate[$5B] := 20;
  SetLength(Records, 1);
  SetLength(ExpectedFolded, 40);
  SetLength(ExpectedRoles, 40);
  for Index := Low(Values) to High(Values) do
  begin
    SetLength(Records[0].Key, 40);
    FillChar(Records[0].Key[0], 40, 0);
    FillChar(ExpectedFolded[0], 40, 0);
    FillChar(ExpectedRoles[0], 40, 0);
    if Length(Values[Index]) > 0 then
    begin
      Move(Values[Index][1], Records[0].Key[0], Length(Values[Index]));
      Move(Values[Index][1], Records[0].Key[20], Length(Values[Index]));
      Move(FoldedValues[Index][1], ExpectedFolded[0], Length(FoldedValues[Index]));
      Move(FoldedValues[Index][1], ExpectedFolded[20], Length(FoldedValues[Index]));
      Move(FoldedValues[Index][1], ExpectedRoles[0], Length(FoldedValues[Index]));
      Move(Values[Index][1], ExpectedRoles[20], Length(Values[Index]));
    end;
    Records[0].DataBlockNumber := 1;
    Built := BuildDBParadoxSecondaryIndexFiles(
      DataTemplate, IndexTemplate, 1, Records);
    for ByteIndex := 0 to 39 do
      CheckEquals(Integer(ExpectedFolded[ByteIndex]),
        Integer(Built.DataFile[$806 + ByteIndex]));
    if Index > 0 then
      CheckTrue(CompareMem(@ExpectedFolded[0], @ExpectedRoles[0], 40) = False,
        'The hypothetical primary component must retain its original case.');
  end;

  SetLength(Fields, 1);
  Fields[0].Name := 'Ort';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 20;
  Rejected := False;
  try
    DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
      '.XG0', '.YG0', Fields, 1, 1, 0, Discovered);
  except
    on E: EDBParadoxSecondaryFamilyValidationError do
      Rejected := Pos('repeats', LowerCase(E.Message)) > 0;
  end;
  CheckTrue(Rejected, 'Repeated mappings must remain rejected.');
  CheckEquals(0, Length(Discovered.KeyFieldIndexes));

  SetLength(Fields, 2);
  Fields[1] := Fields[0];
  Fields[1].Name := 'ORT';
  Rejected := False;
  try
    DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
      '.XG0', '.YG0', Fields, 1, 1, 0, Discovered);
  except
    on E: EDBParadoxSecondaryFamilyValidationError do
      Rejected := Pos('ambiguous', LowerCase(E.Message)) > 0;
  end;
  CheckTrue(Rejected, 'Ambiguous table fields must remain rejected.');
  CheckEquals(0, Length(Discovered.KeyFieldIndexes));

  DataTemplate[$55] := 0;
  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  for ByteIndex := 0 to 39 do
    CheckEquals(Integer(Records[0].Key[ByteIndex]),
      Integer(Built.DataFile[$806 + ByteIndex]));
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RebuildsClassicX02Y02Templates;
var
  Records: TDBParadoxSecondaryRecords;
  DataTemplate, IndexTemplate: TBytes;
  Built: TDBParadoxBuiltSecondaryIndex;
  BlockOffset, RecordOffset: SizeInt;
begin
  SetLength(Records, 4);
  Records[0] := MakeRecord(SingleFieldKey('Alpha', 1), 1);
  Records[1] := MakeRecord(SingleFieldKey('Alpha', 2), 1);
  Records[2] := MakeRecord(SingleFieldKey('alpha', 3), 1);
  Records[3] := MakeRecord(SingleFieldKey('Beta', 5), 1);
  DataTemplate := EmptyX02Template;
  IndexTemplate := EmptyY02Template;
  WriteEmptyRootBlock(DataTemplate, 26);
  WriteEmptyRootBlock(IndexTemplate, 30);

  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);

  CheckEquals(5, Built.DataFile[4]);
  CheckEquals(4, Built.IndexFile[4]);
  CheckEquals($1000, Length(Built.DataFile));
  CheckEquals($1000, Length(Built.IndexFile));
  CheckEquals(4, LongInt(Built.DataFile[6]));
  CheckEquals(1, Built.DataFile[$0C]);
  CheckEquals(1, Built.DataFile[$2F]);
  CheckEquals(1, LongInt(Built.IndexFile[6]));
  CheckEquals(1, Built.IndexFile[$1E]);
  CheckEquals(1, Built.IndexFile[$20]);

  BlockOffset := $800;
  CheckEquals(0, Built.DataFile[BlockOffset]);
  CheckEquals(0, Built.DataFile[BlockOffset + 1]);
  CheckEquals(78, Built.DataFile[BlockOffset + 4]);
  RecordOffset := BlockOffset + 6;
  CheckEquals(Ord('A'), Built.DataFile[RecordOffset]);
  CheckEquals(1, Built.DataFile[RecordOffset + 20]);
  RecordOffset := RecordOffset + 26;
  CheckEquals(2, Built.DataFile[RecordOffset + 20]);
  RecordOffset := RecordOffset + 26;
  CheckEquals(Ord('B'), Built.DataFile[RecordOffset]);
  CheckEquals(5, Built.DataFile[RecordOffset + 20]);
  RecordOffset := RecordOffset + 26;
  CheckEquals(Ord('a'), Built.DataFile[RecordOffset]);
  CheckEquals(3, Built.DataFile[RecordOffset + 20]);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsMismatchedSecondaryFileTypes;
var
  Records: TDBParadoxSecondaryRecords;
  DataTemplate, IndexTemplate: TBytes;
begin
  SetLength(Records, 1);
  Records[0] := MakeRecord(SingleFieldKey('Alpha', 1), 1);
  try
    BuildDBParadoxSecondaryIndexFiles(
      EmptyX02Template, EmptyYgTemplate, 1, Records);
    Fail('Expected an unsupported X02/YG file-type pair to be rejected.');
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do ;
  end;

  DataTemplate := EmptyX02Template;
  IndexTemplate := EmptyY02Template;
  DataTemplate[$55] := 1;
  try
    BuildDBParadoxSecondaryIndexFiles(
      DataTemplate, IndexTemplate, 1, Records);
    Fail('Expected an unmeasured classic-index option to be rejected.');
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do ;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsNonIncrementalTypeThreeFourPair;
var
  Records: TDBParadoxSecondaryRecords;
  DataTemplate, IndexTemplate: TBytes;
begin
  SetLength(Records, 1);
  Records[0] := MakeRecord(SingleFieldKey('Alpha', 1), 1);
  DataTemplate := EmptyX02Template;
  DataTemplate[4] := 3;
  IndexTemplate := EmptyY02Template;

  try
    BuildDBParadoxSecondaryIndexFiles(
      DataTemplate, IndexTemplate, 1, Records);
    Fail('Expected the unverified type-3/type-4 index pair to be rejected.');
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do
      Check(Pos('3/4', E.Message) > 0,
        'The rejection should identify the unsupported 3/4 pair.');
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  ValidatesGeneratedSecondaryTree;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Index: SizeInt;
begin
  SetLength(Records, 75);
  for Index := 0 to High(Records) do
    Records[Index] := MakeRecord(
      Key('Group' + Format('%.2d', [Index mod 5]),
        Chr(Ord('A') + Index mod 3)), Index div 62 + 1);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);
  ValidateDBParadoxSecondaryIndexFiles(EmptyXgTemplate(False),
    EmptyYgTemplate, Built.DataFile, Built.IndexFile, 1, 2);
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsBrokenSecondaryBlockLinks;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Index: SizeInt;
begin
  SetLength(Records, 75);
  for Index := 0 to High(Records) do
    Records[Index] := MakeRecord(
      Key('Group' + Format('%.2d', [Index mod 5]),
        Chr(Ord('A') + Index mod 3)), Index div 62 + 1);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);
  Built.DataFile[$800] := 0;
  Built.DataFile[$801] := 0;
  try
    ValidateDBParadoxSecondaryIndexFiles(EmptyXgTemplate(False),
      EmptyYgTemplate, Built.DataFile, Built.IndexFile, 1, 2);
    Fail('Expected a broken XG block link to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexValidationError do ;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsInvalidSecondaryTreeReferences;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  DataTemplate, IndexTemplate: TBytes;
begin
  SetLength(Records, 1);
  Records[0] := MakeRecord(Key('Alpha', 'A'), 2);
  DataTemplate := EmptyXgTemplate(False);
  IndexTemplate := EmptyYgTemplate;
  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  try
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 1);
    Fail('Expected a nonexistent source DB block to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexValidationError do ;
  end;

  Records[0] := MakeRecord(Key('Alpha', 'A'), 1);
  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  Built.IndexFile[$800 + 6 + 28 + 1] := 2;
  try
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 1);
    Fail('Expected a nonexistent XG block reference to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexValidationError do ;
  end;

  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  Built.IndexFile[$1E] := 0;
  Built.IndexFile[$1F] := 0;
  try
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 1);
    Fail('Expected an invalid YG root block to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexValidationError do ;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsIncorrectSecondarySubtreeCounts;
const
  RecordsPerSecondaryDataBlock = 44;
  SecondaryIndexLeafCapacity = 60;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Index, RootOffset: SizeInt;
begin
  SetLength(Records, RecordsPerSecondaryDataBlock *
    SecondaryIndexLeafCapacity + 1);
  for Index := 0 to High(Records) do
    Records[Index] := MakeRecord(
      Key('Group' + Format('%.2d', [Index mod 5]), 'A'),
      Index div 62 + 1);
  Built := BuildDBParadoxSecondaryIndexFiles(
    EmptyXgTemplate(False), EmptyYgTemplate, 1, Records);
  RootOffset := $800 +
    ((Built.IndexFile[$1E] or (Built.IndexFile[$1F] shl 8)) - 1) * $800;
  Built.IndexFile[RootOffset + 6 + 28 + 3] :=
    Built.IndexFile[RootOffset + 6 + 28 + 3] xor 1;
  try
    ValidateDBParadoxSecondaryIndexFiles(EmptyXgTemplate(False),
      EmptyYgTemplate, Built.DataFile, Built.IndexFile, 1, 43);
    Fail('Expected an incorrect YG subtree record count to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexValidationError do ;
  end;
end;

procedure TTestDBParadoxSecondaryIndexBuilder.
  RejectsOutOfOrderSecondaryKeys;
var
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  DataTemplate, IndexTemplate: TBytes;
  Index: SizeInt;
begin
  SetLength(Records, 75);
  for Index := 0 to High(Records) do
    Records[Index] := MakeRecord(
      Key('Group' + Format('%.2d', [Index mod 5]),
        Chr(Ord('A') + Index mod 3)), Index div 62 + 1);
  DataTemplate := EmptyXgTemplate(False);
  IndexTemplate := EmptyYgTemplate;
  Built := BuildDBParadoxSecondaryIndexFiles(
    DataTemplate, IndexTemplate, 1, Records);
  Built.IndexFile[$800 + 6 + 34] := Ord('0');
  try
    ValidateDBParadoxSecondaryIndexFiles(DataTemplate, IndexTemplate,
      Built.DataFile, Built.IndexFile, 1, 2);
    Fail('Expected an out-of-order YG key to be rejected.');
  except
    on E: EDBParadoxSecondaryIndexValidationError do
      Check(Pos('key order', E.Message) > 0,
        'The rejection should identify invalid key order.');
  end;
end;

initialization
  RegisterTest(TTestDBParadoxSecondaryIndexBuilder);

end.
