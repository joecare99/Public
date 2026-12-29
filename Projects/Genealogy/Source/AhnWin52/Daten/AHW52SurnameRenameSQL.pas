unit AHW52SurnameRenameSQL;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses SQLDB;

procedure RenameSurnames(AConnection: TSQLConnection;
  const APersonTable, AOldName, ANewName: string;
  out AChangesCommitted: Boolean);
procedure RenamePersonListValues(AConnection: TSQLConnection;
  const APersonTable, AFieldName, AOldValue, ANewValue: string;
  out AChangesCommitted: Boolean);

implementation

uses SysUtils, DB, LazUTF8, GenealogyDataModuleAccess;

type
  TPersonNumbers = array of LongInt;

function CheckedTableName(const AName: string): string;
var I: Integer;
begin
  if AName = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der Tabellenname fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EDataModuleWriteRequestInvalid.Create('Ungültiger Tabellenname.');
  Result := AName;
end;

function ReadUTF8Field(AField: TField): string;
var I: SizeInt;
begin
  if AField.IsNull then Exit('');
  if AField.DataType in [ftWideString, ftFixedWideChar] then
    Result := Trim(UTF8Encode(AField.AsWideString))
  else if AField.DataType in [ftString, ftFixedChar] then
  begin
    Result := Trim(AField.AsString);
    if (AField is TStringField) and (TStringField(AField).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          raise EDatabaseError.Create('Die Kodierung des Namensfeldes ist nicht verfügbar.');
  end
  else
    raise EDatabaseError.Create('Das Namensfeld ist kein Textfeld.');
  if (Result <> '') and
    (FindInvalidUTF8Codepoint(PChar(Result), Length(Result)) <> -1) then
    raise EDatabaseError.Create('Das Namensfeld enthält ungültiges UTF-8.');
end;

procedure ValidateName(const AName: string);
begin
  if Pos(#0, AName) <> 0 then
    raise EDataModuleWriteRequestInvalid.Create('Der Name enthält ein Nullzeichen.');
  if (AName <> '') and
    (FindInvalidUTF8Codepoint(PChar(AName), Length(AName)) <> -1) then
    raise EDataModuleWriteRequestInvalid.Create('Der Name enthält ungültiges UTF-8.');
end;

procedure RenameSurnames(AConnection: TSQLConnection;
  const APersonTable, AOldName, ANewName: string;
  out AChangesCommitted: Boolean);
begin
  RenamePersonListValues(AConnection, APersonTable, 'Name', AOldName,
    ANewName, AChangesCommitted);
end;

procedure RenamePersonListValues(AConnection: TSQLConnection;
  const APersonTable, AFieldName, AOldValue, ANewValue: string;
  out AChangesCommitted: Boolean);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  PersonTable, OriginalFailure: string;
  Numbers: TPersonNumbers;
  I: SizeInt;
  NumberField, NameField: TField;

  procedure Rollback;
  begin
    if Query.Active then Query.Close;
    if Transaction.Active then Transaction.Rollback;
  end;

begin
  AChangesCommitted := False;
  if (AConnection = nil) or not AConnection.Connected then
    raise EDataModuleWriteUnavailable.Create('Keine schreibende Verbindung verfügbar.');
  if Assigned(AConnection.Transaction) and AConnection.Transaction.Active then
    raise EDataModuleTransactionUnavailable.Create(
      'Eine aktive Transaktion kann nicht für das Umbenennen übernommen werden.');
  if not ((AFieldName = 'Name') or (AFieldName = 'Beruf') or
    (AFieldName = 'Hausname')) then
    raise EDataModuleWriteRequestInvalid.Create('Ungültiges Personenfeld.');
  if Trim(AOldValue) = '' then
    raise EDataModuleWriteRequestInvalid.Create('Der bisherige Name ist leer.');
  ValidateName(AOldValue);
  ValidateName(ANewValue);
  PersonTable := CheckedTableName(APersonTable);
  if AOldValue = ANewValue then Exit;

  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.Database := AConnection;
    Query.Database := AConnection;
    Query.Transaction := Transaction;
    try
      Transaction.StartTransaction;
      Query.SQL.Text := 'SELECT * FROM ' + PersonTable;
      Query.Open;
      NumberField := Query.FieldByName('Nummer');
      if not (NumberField.DataType in [ftSmallint, ftInteger, ftWord,
        ftLargeint, ftAutoInc]) then
        raise EDatabaseError.Create('Das Personenfeld Nummer ist keine Ganzzahl.');
      NameField := Query.FieldByName(AFieldName);
      if not (NameField.DataType in
        [ftString, ftFixedChar, ftWideString, ftFixedWideChar]) then
        raise EDatabaseError.Create('Das Namensfeld ist kein Textfeld.');
      if (NameField.Size > 0) and (UTF8Length(ANewValue) > NameField.Size) then
        raise EDataModuleWriteRequestInvalid.Create('Der neue Name ist zu lang.');
      Numbers := nil;
      Query.First;
      while not Query.EOF do
      begin
        if ReadUTF8Field(NameField) = AOldValue then
        begin
          if NumberField.IsNull then
            raise EDatabaseError.Create('Eine passende Person hat keine Nummer.');
          if (NumberField.AsLargeInt < Low(LongInt)) or
             (NumberField.AsLargeInt > High(LongInt)) then
            raise EDatabaseError.Create('Die Personennummer liegt außerhalb des Wertebereichs.');
          I := Length(Numbers);
          SetLength(Numbers, I + 1);
          Numbers[I] := NumberField.AsInteger;
        end;
        Query.Next;
      end;
      Query.Close;
      Query.SQL.Text := 'UPDATE ' + PersonTable +
        ' SET ' + AFieldName + ' = :name WHERE Nummer = :nummer';
      for I := 0 to High(Numbers) do
      begin
        Query.Params.ParamByName('name').AsString := ANewValue;
        Query.Params.ParamByName('nummer').AsInteger := Numbers[I];
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EDatabaseError.Create('Eine Person konnte nicht eindeutig geändert werden.');
      end;
      Transaction.Commit;
      AChangesCommitted := Length(Numbers) > 0;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try Rollback;
        except
          on R: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Personenänderung fehlgeschlagen (%s); Rollback ebenfalls (%s).',
              [OriginalFailure, R.Message]);
        end;
        raise;
      end;
    end;

  finally
    Query.Free;
    Transaction.Free;
  end;
end;

end.
