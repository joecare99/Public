unit AHW52SourceRegistryWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, DBParadoxComparator;

function EnsureSourceTitle(AConnection: TSQLConnection;
  const ADirectory, ATableName, ATitle: string;
  AComparators: TDBParadoxComparatorFactory): Boolean;

implementation

uses
  Classes, SysUtils, DB, LazUTF8, GenealogyDataModuleAccess,
  DBParadoxFamilySnapshot, DBParadoxFileReader, DBParadoxRecordEncoder,
  DBParadoxSecondaryFamilyAdapter, DBParadoxSecondaryIndexBuilder;

function EnsureSourceTitle(AConnection: TSQLConnection;
  const ADirectory, ATableName, ATitle: string;
  AComparators: TDBParadoxComparatorFactory): Boolean;
var
  Transaction: TSQLTransaction;
  Query, InsertQuery: TSQLQuery;
  Snapshot: TDBParadoxFamilySnapshot;
  Fields: TDBParadoxFileFields;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  IndexFields: TDBParadoxSecondaryIndexFields;
  EncodingFields: TDBParadoxRecordFields;
  EncodingValues: TDBParadoxRecordValues;
  Comparator: IComparator;
  Encoded: TBytes;
  Title, SortOrder, OriginalFailure: string;
  CaseInsensitive: Boolean;
  I, TitleIndex, Matches: Integer;

  function EncodedText(const AValue: string): RawByteString;
  var
    N: SizeInt;
  begin
    EncodingValues[0] := UTF8Decode(AValue);
    Encoded := EncodeDBParadoxRecord(EncodingFields, EncodingValues, nil,
      Comparator.GetEncoding);
    N := 0;
    while (N < Length(Encoded)) and (Encoded[N] <> 0) do Inc(N);
    Result := '';
    SetLength(Result, N);
    if N > 0 then Move(Encoded[0], Result[1], N);
  end;

  function CountTitles(AExactOnly: Boolean): Integer;
  var
    Field: TField;
    Value: string;
    Key: RawByteString;
  begin
    Result := 0;
    Query.SQL.Text := 'SELECT * FROM ' + ATableName;
    Query.Open;
    try
      Field := Query.FieldByName('Titel');
      if not (Field is TStringField) then
        raise EDataModuleWriteUnavailable.Create(
          'Der Quellentitel ist kein Textfeld.');
      if not AExactOnly then Key := EncodedText(Title);
      while not Query.EOF do
      begin
        if not Field.IsNull then
        begin
          Value := Field.AsUTF8String;
          if (AExactOnly and (Value = Title)) or
            (not AExactOnly and
             (Comparator.Compare(EncodedText(Value), Key,
               CaseInsensitive) = 0)) then
            Inc(Result);
        end;
        Query.Next;
      end;
    finally
      Query.Close;
    end;
  end;

begin
  Result := False;
  Title := Trim(ATitle);
  if Title = '' then Exit;
  if (AConnection = nil) or (AComparators = nil) or
    (ExtractFileName(ATableName) <> ATableName) or (ATableName = '') then
    raise EDataModuleWriteUnavailable.Create('Die Quellentabelle ist ungültig.');
  for I := 1 to Length(ATableName) do
    if not (ATableName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EDataModuleWriteUnavailable.Create('Der Tabellenname ist ungültig.');
  if (Pos(#0, Title) <> 0) or
    (FindInvalidUTF8Codepoint(PChar(Title), Length(Title)) <> -1) then
    raise EDataModuleWriteUnavailable.Create('Der Quellentitel enthält ungültige Zeichen.');

  EncodingFields := nil;
  EncodingValues := nil;
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  InsertQuery := TSQLQuery.Create(nil);
  Snapshot := nil;
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := True;
    InsertQuery.SQLConnection := AConnection;
    InsertQuery.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;
      if CountTitles(True) > 0 then
      begin
        Transaction.Rollback;
        Exit;
      end;
      Snapshot := TDBParadoxFamilySnapshot.Capture(
        IncludeTrailingPathDelimiter(ADirectory) + ATableName, AComparators);
      Fields := Snapshot.CopyFields;
      Indexes := Snapshot.CopySecondaryIndexes;
      TitleIndex := -1;
      for I := 0 to High(Fields) do
        if SameText(Fields[I].Name, 'Titel') then
        begin
          if TitleIndex >= 0 then
            raise EDataModuleWriteUnavailable.Create('Das Quellenfeld Titel ist mehrdeutig.');
          TitleIndex := I;
        end;
      if (TitleIndex < 0) or (Fields[TitleIndex].FieldType <> $01) then
        raise EDataModuleWriteUnavailable.Create('Das Quellenfeld Titel fehlt.');
      Matches := 0;
      for I := 0 to High(Indexes) do
        if (Length(Indexes[I].KeyFieldIndexes) > 0) and
          (Indexes[I].KeyFieldIndexes[0] = TitleIndex) then
        begin
          Inc(Matches);
          ReadDBParadoxSecondaryIndexDefinition(Indexes[I].DataTemplate,
            IndexFields, SortOrder, CaseInsensitive);
        end;
      if Matches <> 1 then
        raise EDataModuleWriteUnavailable.Create(
          'Der Quellenindex für Titel ist nicht eindeutig verfügbar.');
      Comparator := AComparators.GetComparatorForSortOrder(SortOrder);
      SetLength(EncodingFields, 1);
      SetLength(EncodingValues, 1);
      EncodingFields[0].Name := 'Titel';
      EncodingFields[0].TypeCode := $01;
      EncodingFields[0].Length := Fields[TitleIndex].FieldLength;
      if CountTitles(False) > 0 then
      begin
        Transaction.Rollback;
        Exit;
      end;
      InsertQuery.SQL.Text := 'INSERT INTO ' + ATableName + ' (Titel) VALUES (:title)';
      InsertQuery.ParamByName('title').AsUnicodeString := UTF8Decode(Title);
      InsertQuery.ExecSQL;
      if InsertQuery.RowsAffected <> 1 then
        raise EDataModuleWriteUnavailable.Create(
          'Der Quellentitel konnte nicht eindeutig gespeichert werden.');
      I := CountTitles(False);
      if I > 1 then
      begin
        Transaction.Rollback;
        Exit;
      end;
      if I <> 1 then
        raise EDataModuleWriteUnavailable.Create(
          'Der neue Quellentitel konnte nicht überprüft werden.');
      Transaction.Commit;
      Result := True;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Query.Active then Query.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EDataModuleWriteUnavailable.CreateFmt(
              'Quellentitel konnte nicht gespeichert werden (%s); Rücksetzen ebenfalls fehlgeschlagen (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    Snapshot.Free;
    InsertQuery.Free;
    Query.Free;
    Transaction.Free;
  end;
end;

end.
