unit AHW52FamilyRelationWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess, AHNFamilienVerknuepfungVertrag;

type
  EFamilyRelationWrite = class(EDataModuleWriteUnavailable);
  EFamilyRelationConflict = class(EFamilyRelationWrite);

procedure UnlinkFamilyRelation(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);

procedure DeletePersonWithRelations(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  APersonNumber: LongInt);

procedure LinkFamilyRelation(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  ABezug, AZiel: LongInt; AArt: TFamilienVerknuepfung);

procedure ClearBiologicalParents(AConnection: TSQLConnection;
  const APersonTableName: string; AChild: LongInt);

implementation

uses
  Classes, SysUtils, DB, DBParadoxConnection;

function CheckedTableName(const AName, ADescription: string): string;
var
  I: SizeInt;
begin
  if Trim(AName) = '' then
    raise EFamilyRelationWrite.Create(ADescription + ' fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EFamilyRelationWrite.Create(ADescription + string(' ist ungültig.'));
  Result := AName;
end;

procedure RollbackOrRaise(AQuery: TSQLQuery; ATransaction: TSQLTransaction;
  const AOriginal: string);
var
  RollbackFailure: string;
begin
  RollbackFailure := '';
  try
    if AQuery.Active then AQuery.Close;
    if ATransaction.Active then ATransaction.Rollback;
  except
    on E: Exception do RollbackFailure := E.ClassName + ': ' + E.Message;
  end;
  if RollbackFailure <> '' then
    raise EFamilyRelationWrite.CreateFmt(
      'Beziehungsänderung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
      [AOriginal, RollbackFailure]);
end;

procedure UnlinkFamilyRelation(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  PersonTable, MarriageTable, UpdateField, OriginalFailure: string;
  DeleteNumbers: array of Integer;
  ClearRows: array of record
    Number: Integer;
    ClearFather, ClearMother: Boolean;
  end;
  I: Integer;
begin
  DeleteNumbers := nil;
  ClearRows := nil;
  if AConnection = nil then
    raise EFamilyRelationWrite.Create('Die Datenbankverbindung fehlt.');
  if (ABezug <= 0) or (AZiel <= 0) or (ABezug = AZiel) then
    raise EFamilyRelationWrite.Create('Die Familienbeziehung ist ungültig.');
  PersonTable := CheckedTableName(APersonTableName,
    'Der Personen-Tabellenname');
  if AArt = fmPartner then
    MarriageTable := CheckedTableName(AMarriageTableName,
      'Der Beziehungs-Tabellenname')
  else
    MarriageTable := '';

  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  UpdateQuery := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := True;
    UpdateQuery.SQLConnection := AConnection;
    UpdateQuery.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;

      if AArt = fmPartner then
      begin
        Query.SQL.Text := 'SELECT * FROM ' + MarriageTable;
        Query.Open;
        if (Query.FindField('Numr') = nil) or
           (Query.FindField('Nummer') = nil) or
           (Query.FindField('Epnum') = nil) then
          raise EFamilyRelationWrite.Create(
            'Die Beziehungstabelle enthält nicht die erwarteten Felder.');
        SetLength(DeleteNumbers, 0);
        while not Query.EOF do
        begin
          if ((Query.FieldByName('Nummer').AsInteger = ABezug) and
              (Query.FieldByName('Epnum').AsInteger = AZiel)) or
             ((Query.FieldByName('Nummer').AsInteger = AZiel) and
              (Query.FieldByName('Epnum').AsInteger = ABezug)) then
          begin
            SetLength(DeleteNumbers, Length(DeleteNumbers) + 1);
            DeleteNumbers[High(DeleteNumbers)] :=
              Query.FieldByName('Numr').AsInteger;
          end;
          Query.Next;
        end;
        Query.Close;
        if Length(DeleteNumbers) = 0 then
          raise EFamilyRelationConflict.Create(
            'Die Verbindung besteht nicht mehr.');
        for I := 0 to High(DeleteNumbers) do
        begin
          UpdateQuery.SQL.Text := 'DELETE FROM ' + MarriageTable +
            ' WHERE Numr = :nummer';
          UpdateQuery.ParamByName('nummer').AsInteger := DeleteNumbers[I];
          UpdateQuery.ExecSQL;
          if UpdateQuery.RowsAffected <> 1 then
            raise EFamilyRelationConflict.Create(
              'Die Verbindung konnte nicht eindeutig entfernt werden.');
        end;
      end
      else
      begin
        Query.SQL.Text := 'SELECT * FROM ' + PersonTable;
        Query.Open;
        if (Query.FindField('Nummer') = nil) or
           (Query.FindField('Vater') = nil) or
           (Query.FindField('Mutter') = nil) then
          raise EFamilyRelationWrite.Create(
            'Die Personentabelle enthält nicht die erwarteten Felder.');
        SetLength(ClearRows, 0);
        while not Query.EOF do
        begin
          if AArt = fmKindBiologisch then
          begin
            if Query.FieldByName('Nummer').AsInteger = AZiel then
            begin
              if Query.FieldByName('Vater').AsInteger = ABezug then
              begin
                SetLength(ClearRows, Length(ClearRows) + 1);
                ClearRows[High(ClearRows)].Number := AZiel;
                ClearRows[High(ClearRows)].ClearFather := True;
                ClearRows[High(ClearRows)].ClearMother := False;
              end
              else if Query.FieldByName('Mutter').AsInteger = ABezug then
              begin
                SetLength(ClearRows, Length(ClearRows) + 1);
                ClearRows[High(ClearRows)].Number := AZiel;
                ClearRows[High(ClearRows)].ClearFather := False;
                ClearRows[High(ClearRows)].ClearMother := True;
              end;
            end;
          end
          else if Query.FieldByName('Nummer').AsInteger = ABezug then
          begin
            if AArt = fmVater then
            begin
              if Query.FieldByName('Vater').AsInteger = AZiel then
              begin
                SetLength(ClearRows, Length(ClearRows) + 1);
                ClearRows[High(ClearRows)].Number := ABezug;
                ClearRows[High(ClearRows)].ClearFather := True;
                ClearRows[High(ClearRows)].ClearMother := False;
              end;
            end
            else if Query.FieldByName('Mutter').AsInteger = AZiel then
            begin
              SetLength(ClearRows, Length(ClearRows) + 1);
              ClearRows[High(ClearRows)].Number := ABezug;
              ClearRows[High(ClearRows)].ClearFather := False;
              ClearRows[High(ClearRows)].ClearMother := True;
            end;
          end;
          Query.Next;
        end;
        Query.Close;
        if Length(ClearRows) = 0 then
          raise EFamilyRelationConflict.Create(
            'Die Elternbeziehung besteht nicht mehr.');
        for I := 0 to High(ClearRows) do
        begin
          UpdateField := '';
          if ClearRows[I].ClearFather and ClearRows[I].ClearMother then
            UpdateField := 'Vater = 0, Mutter = 0'
          else if ClearRows[I].ClearFather then
            UpdateField := 'Vater = 0'
          else if ClearRows[I].ClearMother then
            UpdateField := 'Mutter = 0';
          if UpdateField = '' then Continue;
          UpdateQuery.SQL.Text := 'UPDATE ' + PersonTable + ' SET ' +
            UpdateField + ' WHERE Nummer = :nummer';
          UpdateQuery.ParamByName('nummer').AsInteger := ClearRows[I].Number;
          UpdateQuery.ExecSQL;
          if UpdateQuery.RowsAffected <> 1 then
            raise EFamilyRelationConflict.Create(
              'Die Elternbeziehung konnte nicht eindeutig entfernt werden.');
        end;
      end;

      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        RollbackOrRaise(Query, Transaction, OriginalFailure);
        raise;
      end;
    end;
  finally
    UpdateQuery.Free;
    Query.Free;
    Transaction.Free;
  end;
end;

type
  TClearParentRow = record
    Number: Integer;
    ClearFather, ClearMother: Boolean;
  end;
  TClearParentRows = array of TClearParentRow;
  TDeleteNumbers = array of Integer;

  TFamilyFieldValue = record
    Name: string;
    TextValue: string;
    IntValue: Integer;
    IsInteger: Boolean;
  end;
  TFamilyRowBackup = array of TFamilyFieldValue;
  TMarriageRowBackups = array of TFamilyRowBackup;

procedure RollbackQuietly(ATransaction: TSQLTransaction);
begin
  try
    if (ATransaction <> nil) and ATransaction.Active then
      ATransaction.Rollback;
  except
    on E: Exception do ;
  end;
end;

procedure PlanDeletePerson(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string; APersonNumber: LongInt;
  out AClearRows: TClearParentRows; out ADeleteNumbers: TDeleteNumbers;
  out AMarriageBackups: TMarriageRowBackups);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  FieldNames: array of string;
  FieldIsInteger: array of Boolean;
  Backup: TFamilyRowBackup;
  Row: TClearParentRow;
  PersonFound: Boolean;
  OriginalFailure: string;
  I: Integer;
begin
  AClearRows := nil;
  ADeleteNumbers := nil;
  AMarriageBackups := nil;
  FieldNames := nil;
  FieldIsInteger := nil;
  Backup := nil;
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := True;
    try
      Transaction.StartTransaction;

      Query.SQL.Text := 'SELECT * FROM ' + APersonTableName;
      Query.Open;
      if (Query.FindField('Nummer') = nil) or
         (Query.FindField('Vater') = nil) or
         (Query.FindField('Mutter') = nil) then
        raise EFamilyRelationWrite.Create(
          'Die Personentabelle enthält nicht die erwarteten Felder.');
      PersonFound := False;
      SetLength(AClearRows, 0);
      while not Query.EOF do
      begin
        if Query.FieldByName('Nummer').AsInteger = APersonNumber then
          PersonFound := True
        else if (Query.FieldByName('Vater').AsInteger = APersonNumber) or
                (Query.FieldByName('Mutter').AsInteger = APersonNumber) then
        begin
          Row.Number := Query.FieldByName('Nummer').AsInteger;
          Row.ClearFather :=
            Query.FieldByName('Vater').AsInteger = APersonNumber;
          Row.ClearMother :=
            Query.FieldByName('Mutter').AsInteger = APersonNumber;
          SetLength(AClearRows, Length(AClearRows) + 1);
          AClearRows[High(AClearRows)] := Row;
        end;
        Query.Next;
      end;
      Query.Close;
      if not PersonFound then
        raise EFamilyRelationConflict.Create(
          'Die Person wurde nicht gefunden.');

      if AMarriageTableName <> '' then
      begin
        Query.SQL.Text := 'SELECT * FROM ' + AMarriageTableName;
        Query.Open;
        try
          if (Query.FindField('Numr') = nil) or
             (Query.FindField('Nummer') = nil) or
             (Query.FindField('Epnum') = nil) then
            raise EFamilyRelationWrite.Create(
              'Die Beziehungstabelle enthält nicht die erwarteten Felder.');
          SetLength(FieldNames, 0);
          SetLength(FieldIsInteger, 0);
          for I := 0 to Query.FieldCount - 1 do
          begin
            if SameText(Query.Fields[I].FieldName, 'Numr') then Continue;
            SetLength(FieldNames, Length(FieldNames) + 1);
            FieldNames[High(FieldNames)] := Query.Fields[I].FieldName;
            SetLength(FieldIsInteger, Length(FieldIsInteger) + 1);
            FieldIsInteger[High(FieldIsInteger)] :=
              Query.Fields[I].DataType in
                [ftSmallint, ftInteger, ftWord, ftLargeint, ftAutoInc];
          end;
          while not Query.EOF do
          begin
            if (Query.FieldByName('Nummer').AsInteger = APersonNumber) or
               (Query.FieldByName('Epnum').AsInteger = APersonNumber) then
            begin
              SetLength(ADeleteNumbers, Length(ADeleteNumbers) + 1);
              ADeleteNumbers[High(ADeleteNumbers)] :=
                Query.FieldByName('Numr').AsInteger;
              SetLength(Backup, Length(FieldNames));
              for I := 0 to High(FieldNames) do
              begin
                Backup[I].Name := FieldNames[I];
                Backup[I].IsInteger := FieldIsInteger[I];
                if FieldIsInteger[I] then
                  Backup[I].IntValue :=
                    Query.FieldByName(FieldNames[I]).AsInteger
                else if Query.FieldByName(FieldNames[I]).IsNull then
                  Backup[I].TextValue := ''
                else
                  Backup[I].TextValue :=
                    Query.FieldByName(FieldNames[I]).AsUTF8String;
              end;
              SetLength(AMarriageBackups, Length(AMarriageBackups) + 1);
              AMarriageBackups[High(AMarriageBackups)] := Backup;
            end;
            Query.Next;
          end;
        finally
          Query.Close;
        end;
      end;

      Transaction.Rollback;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        RollbackOrRaise(Query, Transaction, OriginalFailure);
        raise;
      end;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure ClearChildParents(AQuery: TSQLQuery;
  const APersonTableName: string; const AClearRows: TClearParentRows);
var
  I: Integer;
begin
  for I := 0 to High(AClearRows) do
  begin
    if AClearRows[I].ClearFather and AClearRows[I].ClearMother then
    begin
      AQuery.SQL.Text := 'UPDATE ' + APersonTableName +
        ' SET Vater = :vater, Mutter = :mutter WHERE Nummer = :nummer';
      AQuery.ParamByName('vater').AsInteger := 0;
      AQuery.ParamByName('mutter').AsInteger := 0;
    end
    else if AClearRows[I].ClearFather then
    begin
      AQuery.SQL.Text := 'UPDATE ' + APersonTableName +
        ' SET Vater = :vater WHERE Nummer = :nummer';
      AQuery.ParamByName('vater').AsInteger := 0;
    end
    else if AClearRows[I].ClearMother then
    begin
      AQuery.SQL.Text := 'UPDATE ' + APersonTableName +
        ' SET Mutter = :mutter WHERE Nummer = :nummer';
      AQuery.ParamByName('mutter').AsInteger := 0;
    end
    else
      Continue;
    AQuery.ParamByName('nummer').AsInteger := AClearRows[I].Number;
    AQuery.ExecSQL;
    if AQuery.RowsAffected <> 1 then
      raise EFamilyRelationConflict.Create(
        'Die Elternbeziehung konnte nicht eindeutig entfernt werden.');
  end;
end;

procedure DeleteMarriageRows(AQuery: TSQLQuery;
  const AMarriageTableName: string; const ADeleteNumbers: TDeleteNumbers);
var
  I: Integer;
begin
  for I := 0 to High(ADeleteNumbers) do
  begin
    AQuery.SQL.Text := 'DELETE FROM ' + AMarriageTableName +
      ' WHERE Numr = :nummer';
    AQuery.ParamByName('nummer').AsInteger := ADeleteNumbers[I];
    AQuery.ExecSQL;
    if AQuery.RowsAffected <> 1 then
      raise EFamilyRelationConflict.Create(
        'Die Verbindung konnte nicht eindeutig entfernt werden.');
  end;
end;

procedure DeletePersonRow(AQuery: TSQLQuery; const APersonTableName: string;
  APersonNumber: LongInt);
begin
  AQuery.SQL.Text := 'DELETE FROM ' + APersonTableName +
    ' WHERE Nummer = :nummer';
  AQuery.ParamByName('nummer').AsInteger := APersonNumber;
  AQuery.ExecSQL;
  if AQuery.RowsAffected <> 1 then
    raise EFamilyRelationConflict.Create(
      'Die Person konnte nicht eindeutig gelöscht werden.');
end;

procedure RestoreMarriageRows(AConnection: TSQLConnection;
  const AMarriageTableName: string;
  const AMarriageBackups: TMarriageRowBackups);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Columns, Parameters: string;
  I, J: Integer;
begin
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := False;
    try
      Transaction.StartTransaction;
      for I := 0 to High(AMarriageBackups) do
      begin
        if Length(AMarriageBackups[I]) = 0 then
          raise EFamilyRelationWrite.Create(
            'Die Sicherung der Beziehung ist unvollständig.');
        Columns := '';
        Parameters := '';
        for J := 0 to High(AMarriageBackups[I]) do
        begin
          if Columns <> '' then Columns := Columns + ', ';
          Columns := Columns + AMarriageBackups[I][J].Name;
          if Parameters <> '' then Parameters := Parameters + ', ';
          Parameters := Parameters + ':' + AMarriageBackups[I][J].Name;
        end;
        Query.SQL.Text := 'INSERT INTO ' + AMarriageTableName + ' (' +
          Columns + ') VALUES (' + Parameters + ')';
        for J := 0 to High(AMarriageBackups[I]) do
          if AMarriageBackups[I][J].IsInteger then
            Query.ParamByName(AMarriageBackups[I][J].Name).AsInteger :=
              AMarriageBackups[I][J].IntValue
          else
            Query.ParamByName(AMarriageBackups[I][J].Name).AsUnicodeString :=
              UTF8Decode(AMarriageBackups[I][J].TextValue);
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EFamilyRelationWrite.Create(
            'Die gelöschte Verbindung konnte nicht wiederhergestellt werden.');
      end;
      Transaction.Commit;
    except
      RollbackQuietly(Transaction);
      raise;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure DeletePersonWithRelationsSplit(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string; APersonNumber: LongInt;
  const AClearRows: TClearParentRows; const ADeleteNumbers: TDeleteNumbers;
  const AMarriageBackups: TMarriageRowBackups);
var
  Transaction: TSQLTransaction;
  UpdateQuery: TSQLQuery;
  OriginalFailure: string;
begin
  { DBParadox veröffentlicht pro Transaktion genau eine Tabelle. Deshalb
    werden die Beziehungszeilen und die Personenänderungen in getrennten
    Transaktionen geschrieben. Schlägt der Personenschritt fehl, werden die
    bereits gelöschten Beziehungszeilen kompensiert; DBParadox vergibt dabei
    für den Autoincrement-Schlüssel Numr neue Werte, die Beziehungsinhalte
    (Nummer/Epnum und Details) bleiben erhalten. }
  if (AMarriageTableName <> '') and (Length(ADeleteNumbers) > 0) then
  begin
    Transaction := TSQLTransaction.Create(nil);
    UpdateQuery := TSQLQuery.Create(nil);
    try
      Transaction.Options := [stoExplicitStart];
      Transaction.SQLConnection := AConnection;
      UpdateQuery.SQLConnection := AConnection;
      UpdateQuery.SQLTransaction := Transaction;
      UpdateQuery.ReadOnly := False;
      try
        Transaction.StartTransaction;
        DeleteMarriageRows(UpdateQuery, AMarriageTableName, ADeleteNumbers);
        Transaction.Commit;
      except
        on E: Exception do
        begin
          OriginalFailure := E.ClassName + ': ' + E.Message;
          RollbackOrRaise(UpdateQuery, Transaction, OriginalFailure);
          raise;
        end;
      end;
    finally
      UpdateQuery.Free;
      Transaction.Free;
    end;
  end;

  Transaction := TSQLTransaction.Create(nil);
  UpdateQuery := TSQLQuery.Create(nil);
  try
    try
      Transaction.Options := [stoExplicitStart];
      Transaction.SQLConnection := AConnection;
      UpdateQuery.SQLConnection := AConnection;
      UpdateQuery.SQLTransaction := Transaction;
      UpdateQuery.ReadOnly := False;
      try
        Transaction.StartTransaction;
        ClearChildParents(UpdateQuery, APersonTableName, AClearRows);
        DeletePersonRow(UpdateQuery, APersonTableName, APersonNumber);
        Transaction.Commit;
      except
        RollbackQuietly(Transaction);
        raise;
      end;
    except
      on E: Exception do
      begin
        if (AMarriageTableName <> '') and (Length(ADeleteNumbers) > 0) then
        begin
          try
            RestoreMarriageRows(AConnection, AMarriageTableName,
              AMarriageBackups);
          except
            on R: Exception do
              raise EFamilyRelationWrite.CreateFmt(
                'Die Person konnte nicht gelöscht werden (%s); ' +
                'Rücksetzen der Beziehungen ebenfalls fehlgeschlagen (%s).',
                [E.ClassName + ': ' + E.Message,
                 R.ClassName + ': ' + R.Message]);
          end;
        end;
        raise;
      end;
    end;
  finally
    UpdateQuery.Free;
    Transaction.Free;
  end;
end;

procedure DeletePersonWithRelations(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  APersonNumber: LongInt);
var
  Transaction: TSQLTransaction;
  UpdateQuery: TSQLQuery;
  PersonTable, MarriageTable, OriginalFailure: string;
  DeleteNumbers: TDeleteNumbers;
  ClearRows: TClearParentRows;
  MarriageBackups: TMarriageRowBackups;
begin
  if AConnection = nil then
    raise EFamilyRelationWrite.Create('Die Datenbankverbindung fehlt.');
  if APersonNumber <= 0 then
    raise EFamilyRelationWrite.Create('Die Personennummer ist ungültig.');
  PersonTable := CheckedTableName(APersonTableName,
    'Der Personen-Tabellenname');
  if Trim(AMarriageTableName) <> '' then
    MarriageTable := CheckedTableName(AMarriageTableName,
      'Der Beziehungs-Tabellenname')
  else
    MarriageTable := '';

  PlanDeletePerson(AConnection, PersonTable, MarriageTable, APersonNumber,
    ClearRows, DeleteNumbers, MarriageBackups);

  if AConnection is TDBParadoxConnection then
  begin
    DeletePersonWithRelationsSplit(AConnection, PersonTable, MarriageTable,
      APersonNumber, ClearRows, DeleteNumbers, MarriageBackups);
    Exit;
  end;

  { Verbindungen, die mehrere Tabellen in einer Transaktion schreiben können,
    behalten den atomaren Einzeltransaktionspfad. }
  Transaction := TSQLTransaction.Create(nil);
  UpdateQuery := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    UpdateQuery.SQLConnection := AConnection;
    UpdateQuery.SQLTransaction := Transaction;
    UpdateQuery.ReadOnly := False;
    try
      Transaction.StartTransaction;
      ClearChildParents(UpdateQuery, PersonTable, ClearRows);
      DeleteMarriageRows(UpdateQuery, MarriageTable, DeleteNumbers);
      DeletePersonRow(UpdateQuery, PersonTable, APersonNumber);
      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        RollbackOrRaise(UpdateQuery, Transaction, OriginalFailure);
        raise;
      end;
    end;
  finally
    UpdateQuery.Free;
    Transaction.Free;
  end;
end;

type
  TLinkPersonRow = record
    Number, Father, Mother: LongInt;
    Gender: string;
  end;

procedure LinkFamilyRelation(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  ABezug, AZiel: LongInt; AArt: TFamilienVerknuepfung);
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  PersonTable, MarriageTable, OriginalFailure: string;
  Rows: array of TLinkPersonRow;
  BezugRow, ZielRow: TLinkPersonRow;
  BezugFound, ZielFound: Boolean;
  SchemaFields: TStringList;
  I, J, NewNumber, NewFieldOwner: LongInt;
  FieldName: string;

  function FindRow(ANumber: LongInt): Integer;
  var
    K: Integer;
  begin
    for K := 0 to High(Rows) do
      if Rows[K].Number = ANumber then Exit(K);
    Result := -1;
  end;

  function FuehrtZuKreis(AParent, AChild: LongInt): Boolean;
  var
    Offen, Besucht: array of LongInt;
    Count, Current, Index: Integer;

    procedure Push(ANumber: LongInt);
    begin
      if ANumber <= 0 then Exit;
      SetLength(Offen, Length(Offen) + 1);
      Offen[High(Offen)] := ANumber;
    end;

    function WasVisited(ANumber: LongInt): Boolean;
    var
      M: Integer;
    begin
      for M := 0 to High(Besucht) do
        if Besucht[M] = ANumber then Exit(True);
      Result := False;
    end;

  begin
    Result := False;
    Offen := nil;
    Besucht := nil;
    SetLength(Offen, 0);
    SetLength(Besucht, 0);
    Push(AParent);
    while Length(Offen) > 0 do
    begin
      Count := Length(Offen);
      Current := Offen[Count - 1];
      SetLength(Offen, Count - 1);
      if Current = AChild then Exit(True);
      if WasVisited(Current) then Continue;
      SetLength(Besucht, Length(Besucht) + 1);
      Besucht[High(Besucht)] := Current;
      Index := FindRow(Current);
      if Index >= 0 then
      begin
        Push(Rows[Index].Father);
        Push(Rows[Index].Mother);
      end;
    end;
  end;

  function ParentFieldForChild(const AParentGender: string;
    AChildFather, AChildMother: LongInt): string;
  begin
    if AChildFather = AChildFather then ;
    if AParentGender = 'M' then
      Result := 'Vater'
    else if AParentGender = 'W' then
      Result := 'Mutter'
    else if AChildMother <= 0 then
      Result := 'Mutter'
    else
      Result := 'Vater';
  end;

begin
  if AConnection = nil then
    raise EFamilyRelationWrite.Create('Die Datenbankverbindung fehlt.');
  if (ABezug <= 0) or (AZiel <= 0) or (ABezug = AZiel) or
    (AArt = fvKeine) then
    raise EFamilyRelationWrite.Create(
      'Bitte eine andere vorhandene Person auswählen.');
  PersonTable := CheckedTableName(APersonTableName,
    'Der Personen-Tabellenname');
  if AArt = fvPartner then
    MarriageTable := CheckedTableName(AMarriageTableName,
      'Der Beziehungs-Tabellenname')
  else
    MarriageTable := '';

  Rows := nil;
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  UpdateQuery := TSQLQuery.Create(nil);
  SchemaFields := TStringList.Create;
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := True;
    UpdateQuery.SQLConnection := AConnection;
    UpdateQuery.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;

      Query.SQL.Text := 'SELECT * FROM ' + PersonTable;
      Query.Open;
      if (Query.FindField('Nummer') = nil) or
         (Query.FindField('Vater') = nil) or
         (Query.FindField('Mutter') = nil) or
         (Query.FindField('Geschlecht') = nil) then
        raise EFamilyRelationWrite.Create(
          'Die Personentabelle enthält nicht die erwarteten Felder.');
      SetLength(Rows, 0);
      while not Query.EOF do
      begin
        SetLength(Rows, Length(Rows) + 1);
        Rows[High(Rows)].Number := Query.FieldByName('Nummer').AsInteger;
        Rows[High(Rows)].Father := Query.FieldByName('Vater').AsInteger;
        Rows[High(Rows)].Mother := Query.FieldByName('Mutter').AsInteger;
        if Query.FieldByName('Geschlecht').IsNull then
          Rows[High(Rows)].Gender := ''
        else
          Rows[High(Rows)].Gender := UpperCase(Trim(
            Query.FieldByName('Geschlecht').AsString));
        Query.Next;
      end;
      Query.Close;

      BezugFound := False;
      ZielFound := False;
      BezugRow := Default(TLinkPersonRow);
      ZielRow := Default(TLinkPersonRow);
      for I := 0 to High(Rows) do
      begin
        if Rows[I].Number = ABezug then
        begin
          BezugFound := True;
          BezugRow := Rows[I];
        end;
        if Rows[I].Number = AZiel then
        begin
          ZielFound := True;
          ZielRow := Rows[I];
        end;
      end;
      if not BezugFound then
        raise EFamilyRelationConflict.Create(
          'Die Bezugsperson wurde nicht gefunden.');
      if not ZielFound then
        raise EFamilyRelationConflict.Create(
          'Die ausgewählte Person wurde nicht gefunden.');

      if AArt = fvPartner then
      begin
        Query.SQL.Text := 'SELECT * FROM ' + MarriageTable;
        Query.Open;
        if (Query.FindField('Nummer') = nil) or
           (Query.FindField('Epnum') = nil) then
          raise EFamilyRelationWrite.Create(
            'Die Beziehungstabelle enthält nicht die erwarteten Felder.');
        while not Query.EOF do
        begin
          if ((Query.FieldByName('Nummer').AsInteger = ABezug) and
              (Query.FieldByName('Epnum').AsInteger = AZiel)) or
             ((Query.FieldByName('Nummer').AsInteger = AZiel) and
              (Query.FieldByName('Epnum').AsInteger = ABezug)) then
            raise EFamilyRelationConflict.Create(
              'Die Verbindung besteht bereits.');
          Query.Next;
        end;
        Query.Close;

        Query.SQL.Text := 'SELECT * FROM ' + MarriageTable;
        Query.Open;
        if (Query.FindField('Verbind') = nil) then
          raise EFamilyRelationWrite.Create(
            'Die Beziehungstabelle enthält kein Feld Verbind.');
        SchemaFields.Clear;
        for I := 0 to Query.FieldCount - 1 do
          if not SameText(Query.Fields[I].FieldName, 'Numr') then
            SchemaFields.Add(Query.Fields[I].FieldName);
        Query.Close;

        { Hauptsatz mit der kleineren Personennummer zuerst, Ruecksatz fuer
          Legacy-/Kompatibilitaetszwecke. Alle vorhandenen Spalten werden
          belegt, damit DBParadox-Inserts dieselbe Zeilenform wie die
          uebrigen Schreibpfade erzeugen. }
        for J := 0 to 1 do
        begin
          if ABezug < AZiel then
          begin
            if J = 0 then
            begin
              NewNumber := ABezug;
              NewFieldOwner := AZiel;
            end
            else
            begin
              NewNumber := AZiel;
              NewFieldOwner := ABezug;
            end;
          end
          else
          begin
            if J = 0 then
            begin
              NewNumber := AZiel;
              NewFieldOwner := ABezug;
            end
            else
            begin
              NewNumber := ABezug;
              NewFieldOwner := AZiel;
            end;
          end;
          UpdateQuery.SQL.Text := 'INSERT INTO ' + MarriageTable + ' (';
          for I := 0 to SchemaFields.Count - 1 do
          begin
            if I > 0 then UpdateQuery.SQL.Text := UpdateQuery.SQL.Text + ', ';
            UpdateQuery.SQL.Text := UpdateQuery.SQL.Text + SchemaFields[I];
          end;
          UpdateQuery.SQL.Text := UpdateQuery.SQL.Text + ') VALUES (';
          for I := 0 to SchemaFields.Count - 1 do
          begin
            if I > 0 then UpdateQuery.SQL.Text := UpdateQuery.SQL.Text + ', ';
            UpdateQuery.SQL.Text := UpdateQuery.SQL.Text + ':' +
              SchemaFields[I];
          end;
          UpdateQuery.SQL.Text := UpdateQuery.SQL.Text + ')';
          for I := 0 to SchemaFields.Count - 1 do
          begin
            if SameText(SchemaFields[I], 'Nummer') then
              UpdateQuery.ParamByName(SchemaFields[I]).AsInteger := NewNumber
            else if SameText(SchemaFields[I], 'Epnum') then
              UpdateQuery.ParamByName(SchemaFields[I]).AsInteger :=
                NewFieldOwner
            else if SameText(SchemaFields[I], 'Verbind') then
              UpdateQuery.ParamByName(SchemaFields[I]).AsString :=
                'Eheschliessung'
            else
              UpdateQuery.ParamByName(SchemaFields[I]).AsString := '';
          end;
          UpdateQuery.ExecSQL;
          if UpdateQuery.RowsAffected <> 1 then
            raise EFamilyRelationConflict.Create(
              'Die Verbindung konnte nicht eindeutig angelegt werden.');
        end;
      end
      else
      begin
        if AArt = fvVater then
        begin
          if FuehrtZuKreis(AZiel, ABezug) then
            raise EFamilyRelationConflict.Create(
              'Diese Verbindung würde einen Eltern-Kind-Kreis erzeugen.');
          if (BezugRow.Father = ABezug) or (BezugRow.Mother = ABezug) then
            raise EFamilyRelationConflict.Create(
              'Diese Person ist bereits als Bezugsperson eingetragen.');
          if BezugRow.Father > 0 then
            raise EFamilyRelationConflict.Create(
              'Die Elternstelle ist bereits belegt und wird nicht überschrieben.');
          if BezugRow.Mother = AZiel then
            raise EFamilyRelationConflict.Create(
              'Diese Person ist bereits als anderer Elternteil eingetragen.');
          FieldName := 'Vater';
          NewNumber := AZiel;
          NewFieldOwner := ABezug;
        end
        else if AArt = fvMutter then
        begin
          if FuehrtZuKreis(AZiel, ABezug) then
            raise EFamilyRelationConflict.Create(
              'Diese Verbindung würde einen Eltern-Kind-Kreis erzeugen.');
          if (BezugRow.Father = ABezug) or (BezugRow.Mother = ABezug) then
            raise EFamilyRelationConflict.Create(
              'Diese Person ist bereits als Bezugsperson eingetragen.');
          if BezugRow.Mother > 0 then
            raise EFamilyRelationConflict.Create(
              'Die Elternstelle ist bereits belegt und wird nicht überschrieben.');
          if BezugRow.Father = AZiel then
            raise EFamilyRelationConflict.Create(
              'Diese Person ist bereits als anderer Elternteil eingetragen.');
          FieldName := 'Mutter';
          NewNumber := AZiel;
          NewFieldOwner := ABezug;
        end
        else
        begin
          if (BezugRow.Gender <> 'M') and (BezugRow.Gender <> 'W') and
             (BezugRow.Gender <> 'D') then
            raise EFamilyRelationConflict.Create(
              'Für die Beziehung Kind muss das Geschlecht der Bezugsperson bekannt sein.');
          if FuehrtZuKreis(ABezug, AZiel) then
            raise EFamilyRelationConflict.Create(
              'Diese Verbindung würde einen Eltern-Kind-Kreis erzeugen.');
          if (ZielRow.Father = ABezug) or (ZielRow.Mother = ABezug) then
            raise EFamilyRelationConflict.Create(
              'Diese Person ist bereits als Bezugsperson eingetragen.');
          FieldName := ParentFieldForChild(BezugRow.Gender,
            ZielRow.Father, ZielRow.Mother);
          if FieldName = 'Vater' then
          begin
            if ZielRow.Father > 0 then
              raise EFamilyRelationConflict.Create(
                'Die Elternstelle ist bereits belegt und wird nicht überschrieben.');
            if ZielRow.Mother = ABezug then
              raise EFamilyRelationConflict.Create(
                'Diese Person ist bereits als anderer Elternteil eingetragen.');
          end
          else
          begin
            if ZielRow.Mother > 0 then
              raise EFamilyRelationConflict.Create(
                'Die Elternstelle ist bereits belegt und wird nicht überschrieben.');
            if ZielRow.Father = ABezug then
              raise EFamilyRelationConflict.Create(
                'Diese Person ist bereits als anderer Elternteil eingetragen.');
          end;
          NewNumber := ABezug;
          NewFieldOwner := AZiel;
        end;

        UpdateQuery.SQL.Text := 'UPDATE ' + PersonTable + ' SET ' +
          FieldName + ' = :wert WHERE Nummer = :nummer';
        UpdateQuery.ParamByName('wert').AsInteger := NewNumber;
        UpdateQuery.ParamByName('nummer').AsInteger := NewFieldOwner;
        UpdateQuery.ExecSQL;
        if UpdateQuery.RowsAffected <> 1 then
          raise EFamilyRelationConflict.Create(
            'Die Familienbeziehung konnte nicht eindeutig gespeichert werden.');
      end;

      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        RollbackOrRaise(Query, Transaction, OriginalFailure);
        raise;
      end;
    end;
  finally
    SchemaFields.Free;
    UpdateQuery.Free;
    Query.Free;
    Transaction.Free;
  end;
end;

procedure ClearBiologicalParents(AConnection: TSQLConnection;
  const APersonTableName: string; AChild: LongInt);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  PersonTable, OriginalFailure: string;
begin
  if AConnection = nil then
    raise EFamilyRelationWrite.Create('Die Datenbankverbindung fehlt.');
  if AChild <= 0 then
    raise EFamilyRelationWrite.Create('Die Kindpersonennummer ist ungǬltig.');
  PersonTable := CheckedTableName(APersonTableName,
    'Der Personen-Tabellenname');
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;
      Query.SQL.Text := 'UPDATE ' + PersonTable +
        ' SET Vater = :vater, Mutter = :mutter WHERE Nummer = :nummer';
      Query.ParamByName('vater').AsInteger := 0;
      Query.ParamByName('mutter').AsInteger := 0;
      Query.ParamByName('nummer').AsInteger := AChild;
      Query.ExecSQL;
      if Query.RowsAffected <> 1 then
        raise EFamilyRelationConflict.Create(
          'Die Kindperson wurde nicht gefunden.');
      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        RollbackOrRaise(Query, Transaction, OriginalFailure);
        raise;
      end;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

end.
