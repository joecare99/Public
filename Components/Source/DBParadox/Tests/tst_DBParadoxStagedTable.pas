unit tst_DBParadoxStagedTable;

{$mode objfpc}{$H+}

interface

uses
  DBParadoxRecordEncoder, DBParadoxStagedTable, DBParadoxTableFileBuilder,
  fpcunit, SysUtils, testregistry;

type
  TTestDBParadoxStagedTable = class(TTestCase)
  private
    function Fields: TDBParadoxRecordFields;
    function ExistingRows: TDBParadoxTableRows;
    function LongKey(Value: LongInt): TBytes;
    procedure AssertStagedWriteRejected(Table: TDBParadoxStagedTable;
      const Values: TDBParadoxRecordValues);
  published
    procedure StagesInsertUpdateDeleteAndReportsRowsAffected;
    procedure StagesExplicitCodePageWithoutLoss;
    procedure StagesAlphaPrimaryKeyWithRegisteredComparator;
    procedure RollbackRestoresOriginalRows;
    procedure FailedWritesDoNotChangeStagedRows;
    procedure AutoIncrementPrimaryKeysAreGeneratedAndNotReused;
    procedure AutoIncrementCounterRespectsSupportedRange;
    procedure RejectsExplicitAutoIncrementPrimaryKeys;
    procedure RejectsDuplicateInitialKeysAndUnsupportedFields;
  end;

implementation

uses
  DBParadoxComparator, DBParadoxIntl850Comparator;

function TTestDBParadoxStagedTable.Fields: TDBParadoxRecordFields;
begin
  Result := nil;
  SetLength(Result, 2);
  Result[0].Name := 'ID';
  Result[0].TypeCode := $04;
  Result[0].Length := 4;
  Result[1].Name := 'Name';
  Result[1].TypeCode := $01;
  Result[1].Length := 12;
end;

function TTestDBParadoxStagedTable.ExistingRows: TDBParadoxTableRows;
begin
  Result := nil;
  SetLength(Result, 2);
  Result[0] := ['1', 'One'];
  Result[1] := ['2', 'Two'];
end;

function TTestDBParadoxStagedTable.LongKey(Value: LongInt): TBytes;
var
  Encoded: TBytes;
begin
  Result := nil;
  Encoded := EncodeDBParadoxRecord(Fields, [IntToStr(Value), '']);
  SetLength(Result, 4);
  Move(Encoded[0], Result[0], Length(Result));
end;

procedure TTestDBParadoxStagedTable.AssertStagedWriteRejected(
  Table: TDBParadoxStagedTable; const Values: TDBParadoxRecordValues);
var
  BeforeRows, AfterRows: TDBParadoxTableRows;
begin
  BeforeRows := Table.Rows;
  try
    Table.Insert(Values);
    Fail('Expected an invalid staged write to be rejected.');
  except
    on E: EDBParadoxStagedTableError do ;
  end;
  AfterRows := Table.Rows;
  CheckEquals(Length(BeforeRows), Length(AfterRows));
  CheckEquals(BeforeRows[0][0], AfterRows[0][0]);
  CheckEquals(BeforeRows[0][1], AfterRows[0][1]);
end;

procedure TTestDBParadoxStagedTable.
  StagesExplicitCodePageWithoutLoss;
var
  Table: TDBParadoxStagedTable;
  Rows: TDBParadoxTableRows;
  Name: UnicodeString;
begin
  Name := UnicodeString('M') + WideChar($00FC) + 'ller';
  Rows := [['1', Name]];
  Table := TDBParadoxStagedTable.Create('Synthetic.DB', Fields, 0,
    Rows, 0, 850);
  try
    CheckEquals(1, Table.Insert(['2', WideChar($00E4)]));
    try
      Table.UpdateByPrimaryKey(LongKey(1), ['1', WideChar($20AC)]);
      Fail('Unrepresentable text must not change the staged row.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    Rows := Table.Rows;
    CheckTrue(Rows[0][1] = Name);
    CheckTrue(Rows[1][1] = WideChar($00E4));
    Table.Rollback;
    Rows := Table.Rows;
    CheckEquals(1, Length(Rows));
    CheckTrue(Rows[0][1] = Name);
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.StagesAlphaPrimaryKeyWithRegisteredComparator;
var
  AlphaFields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Table: TDBParadoxStagedTable;
  Factory: TDBParadoxComparatorFactory;
  KeyBytes: TBytes;
  KeyValue: UnicodeString;
begin
  AlphaFields := Fields;
  AlphaFields[0].TypeCode := $01;
  AlphaFields[0].Length := 8;
  Rows := [['Kulmbach', 'One'], ['Koln', 'Two']];
  KeyValue := UnicodeString('K') + WideChar($00F6) + 'ln';
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Table := TDBParadoxStagedTable.Create('SyntheticAlpha.DB', AlphaFields,
      0, Rows, 0, 850, Factory, 'intl850');
    try
      CheckEquals(1, Table.Insert([KeyValue, 'Three']));
      KeyBytes := EncodeDBParadoxRecord([AlphaFields[0]], [KeyValue], nil, 850);
      CheckEquals(1, Table.UpdateByPrimaryKey(KeyBytes,
        [KeyValue, 'Changed']));
      CheckEquals('Changed', Table.Rows[2][1]);
      CheckEquals(1, Table.DeleteByPrimaryKey(KeyBytes));
      CheckEquals(2, Table.RowCount);
      try
        Table.Insert(['Koln', 'Duplicate']);
        Fail('Duplicate alpha primary keys must be rejected.');
      except
        on E: EDBParadoxStagedTableError do ;
      end;
    finally
      Table.Free;
    end;
  finally
    Factory.Free;
  end;
  try
    Table := TDBParadoxStagedTable.Create('SyntheticAlpha.DB', AlphaFields,
      0, Rows, 0, 850);
    Table.Free;
    Fail('An alpha primary key with an explicit code page needs a comparator.');
  except
    on E: EDBParadoxStagedTableError do ;
  end;
end;

procedure TTestDBParadoxStagedTable.
  StagesInsertUpdateDeleteAndReportsRowsAffected;
var
  Table: TDBParadoxStagedTable;
  Rows: TDBParadoxTableRows;
begin
  Table := TDBParadoxStagedTable.Create(
    'Synthetic.DB', Fields, 0, ExistingRows);
  try
    CheckEquals(1, Table.Insert(['3', 'Three']));
    CheckEquals(0, Table.UpdateByPrimaryKey(LongKey(99), ['99', 'Missing']));
    CheckEquals(1, Table.UpdateByPrimaryKey(LongKey(2), ['2', 'Updated']));
    CheckEquals(1, Table.DeleteByPrimaryKey(LongKey(1)));
    CheckEquals(0, Table.DeleteByPrimaryKey(LongKey(1)));
    CheckEquals(2, Table.RowCount);

    Rows := Table.Rows;
    CheckEquals('2', Rows[0][0]);
    CheckEquals('Updated', Rows[0][1]);
    CheckEquals('3', Rows[1][0]);
    CheckEquals('Three', Rows[1][1]);

    Rows[0][1] := 'Caller mutation';
    CheckEquals('Updated', Table.Rows[0][1]);
    Table.Commit;
    CheckEquals(Ord(dpstCommitted), Ord(Table.State));
    try
      Table.Insert(['4', 'After commit']);
      Fail('A committed staged table must reject further writes.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.RollbackRestoresOriginalRows;
var
  Table: TDBParadoxStagedTable;
  Rows: TDBParadoxTableRows;
begin
  Table := TDBParadoxStagedTable.Create(
    'Synthetic.DB', Fields, 0, ExistingRows);
  try
    Table.Insert(['3', 'Three']);
    Table.UpdateByPrimaryKey(LongKey(2), ['2', 'Updated']);
    Table.DeleteByPrimaryKey(LongKey(1));
    Table.Rollback;
    CheckEquals(Ord(dpstRolledBack), Ord(Table.State));
    Rows := Table.Rows;
    CheckEquals(2, Length(Rows));
    CheckEquals('1', Rows[0][0]);
    CheckEquals('One', Rows[0][1]);
    CheckEquals('2', Rows[1][0]);
    CheckEquals('Two', Rows[1][1]);
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.FailedWritesDoNotChangeStagedRows;
var
  Table: TDBParadoxStagedTable;
begin
  Table := TDBParadoxStagedTable.Create(
    'Synthetic.DB', Fields, 0, ExistingRows);
  try
    AssertStagedWriteRejected(Table, ['1', 'Duplicate']);
    AssertStagedWriteRejected(Table, ['3', 'This name is too long']);
    CheckEquals(1, Table.Insert(['3', 'Non-ASCII-ä']));
    CheckEquals(3, Table.RowCount);
    CheckEquals(1, Table.DeleteByPrimaryKey(LongKey(3)));
    AssertStagedWriteRejected(Table, ['3', 'Embedded'#0'NUL']);
    try
      Table.UpdateByPrimaryKey(LongKey(2), ['3', 'Duplicate key']);
      Fail('Updating to an existing primary key must be rejected.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    CheckEquals('2', Table.Rows[1][0]);
    CheckEquals('Two', Table.Rows[1][1]);
    try
      Table.UpdateByPrimaryKey(LongKey(99), ['100', 'Name too long here']);
      Fail('Invalid update values must be rejected for absent keys too.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    try
      Table.DeleteByPrimaryKey([0, 0, 0, 0]);
      Fail('A NULL primary key must be rejected.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    try
      Table.DeleteByPrimaryKey([1, 2]);
      Fail('A malformed primary key width must be rejected.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    try
      Table.UpdateByPrimaryKey(LongKey(2), ['4', 'Changed key']);
      Fail('Primary-key updates must be rejected.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    CheckEquals('2', Table.Rows[1][0]);
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.
  AutoIncrementPrimaryKeysAreGeneratedAndNotReused;
var
  AutoFields: TDBParadoxRecordFields;
  ExistingAutoRows: TDBParadoxTableRows;
  Table: TDBParadoxStagedTable;
  Rows: TDBParadoxTableRows;
  EncodedRow, AutoKey: TBytes;
begin
  AutoFields := Fields;
  AutoFields[0].TypeCode := $16;
  ExistingAutoRows := [['1', 'One'], ['2', 'Two']];
  Table := TDBParadoxStagedTable.Create(
    'SyntheticAuto.DB', AutoFields, 0, ExistingAutoRows, 10);
  try
    CheckEquals(1, Table.Insert(['', 'Three']));
    Rows := Table.Rows;
    CheckEquals(3, Length(Rows));
    CheckEquals('11', Rows[2][0]);
    EncodedRow := EncodeDBParadoxRecord(AutoFields, ['11', '']);
    SetLength(AutoKey, 4);
    Move(EncodedRow[0], AutoKey[0], Length(AutoKey));
    CheckTrue(Table.UpdateByPrimaryKey(AutoKey, ['11', 'Changed']) = 1,
      'A non-key field on an autoincrement row should be updateable.');
    Rows := Table.Rows;
    CheckEquals('Changed', Rows[2][1]);
    CheckTrue(Table.DeleteByPrimaryKey(AutoKey) = 1,
      'The generated autoincrement key should be deletable.');
    CheckEquals(1, Table.Insert(['', 'Four']));
    Rows := Table.Rows;
    CheckEquals(3, Length(Rows));
    CheckEquals('12', Rows[2][0]);
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.AutoIncrementCounterRespectsSupportedRange;
var
  AutoFields: TDBParadoxRecordFields;
  Table: TDBParadoxStagedTable;
begin
  AutoFields := Fields;
  AutoFields[0].TypeCode := $16;
  Table := TDBParadoxStagedTable.Create(
    'SyntheticAuto.DB', AutoFields, 0, ExistingRows, High(LongInt) - 1);
  try
    CheckEquals(1, Table.Insert(['', 'Last']));
    CheckTrue(Table.Rows[2][0] = '2147483647',
      'The last supported key should be generated.');
    CheckEquals(Int64(High(LongInt)), Int64(Table.LastAutoIncrementValue));
    try
      Table.Insert(['', 'Overflow']);
      Fail('Exhausted autoincrement must be rejected.');
    except
      on E: EDBParadoxStagedTableError do ;
    end;
    CheckEquals(3, Table.RowCount);
    CheckEquals(Int64(High(LongInt)), Int64(Table.LastAutoIncrementValue));
  finally
    Table.Free;
  end;
  try
    Table := TDBParadoxStagedTable.Create(
      'SyntheticAuto.DB', AutoFields, 0, ExistingRows, Cardinal(High(LongInt)) + 1);
    Table.Free;
    Fail('An out-of-range autoincrement counter must be rejected.');
  except
    on E: EDBParadoxStagedTableError do ;
  end;
  Table := TDBParadoxStagedTable.Create(
    'Synthetic.DB', Fields, 0, ExistingRows, High(Cardinal));
  try
    CheckEquals(Int64(High(Cardinal)), Int64(Table.LastAutoIncrementValue));
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.
  RejectsExplicitAutoIncrementPrimaryKeys;
var
  AutoFields: TDBParadoxRecordFields;
  ExistingAutoRows: TDBParadoxTableRows;
  Table: TDBParadoxStagedTable;
  Rejected: Boolean;
begin
  AutoFields := Fields;
  AutoFields[0].TypeCode := $16;
  ExistingAutoRows := [['1', 'One']];
  Table := TDBParadoxStagedTable.Create(
    'SyntheticAuto.DB', AutoFields, 0, ExistingAutoRows, 1);
  try
    Rejected := False;
    try
      Table.Insert(['2', 'Explicit']);
    except
      on E: EDBParadoxStagedTableError do Rejected := True;
    end;
    CheckTrue(Rejected,
      'An inserted row must not choose its autoincrement key.');
    CheckEquals(1, Table.RowCount);
  finally
    Table.Free;
  end;
end;

procedure TTestDBParadoxStagedTable.
  RejectsDuplicateInitialKeysAndUnsupportedFields;
var
  DuplicateRows, InvalidRows: TDBParadoxTableRows;
  InvalidFields: TDBParadoxRecordFields;
  Table: TDBParadoxStagedTable;
begin
  DuplicateRows := ExistingRows;
  DuplicateRows[1][0] := '1';
  try
    Table := TDBParadoxStagedTable.Create(
      'Synthetic.DB', Fields, 0, DuplicateRows);
    Table.Free;
    Fail('Duplicate source primary keys must be rejected.');
  except
    on E: EDBParadoxStagedTableError do ;
  end;

  InvalidRows := ExistingRows;
  InvalidFields := Fields;
  InvalidFields[1].TypeCode := $03;
  try
    Table := TDBParadoxStagedTable.Create(
      'Synthetic.DB', InvalidFields, 0, InvalidRows);
    Table.Free;
    Fail('Unsupported field types must be rejected.');
  except
    on E: EDBParadoxStagedTableError do ;
  end;
end;

initialization
  RegisterTest(TTestDBParadoxStagedTable);

end.
