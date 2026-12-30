unit AHW52OrtWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess;

type
  EOrtWrite = class(EDataModuleWriteUnavailable);

{ Speichert einen Ort in LOC.db und schreibt die Ortsverweise in AWD.DB und
  MRG.DB um. Die Referenz arbeitet mit BDE-Cursorn und einzelnen Post-Aufrufen;
  hier werden die betroffenen Tabellen nacheinander in getrennten DBParadox-
  Transaktionen geschrieben. Schlaegt ein spaeterer Schritt fehl, werden die
  bereits geschriebenen Schritte kompensiert.

  - ANeuerName wird ueber den fallfaltenden ort_-Vergleich in LOC.db gesucht.
    Existiert der Ort, werden leere Felder ergaenzt; bei derselben Zeile
    (AAlterName und ANeuerName bezeichnen denselben Datensatz) werden die
    uebergebenen Werte uebernommen. Fehlt der Ort, wird er mit ANeuerName
    angelegt.
  - AAlleVorkommen = False entspricht "aendern im aktuellen Datensatz":
    Verweise auf AAlterName werden in der Person AAktuellePersonNummer und in
    allen Ehen auf ANeuerName umgeschrieben; der alte LOC-Eintrag bleibt.
  - AAlleVorkommen = True entspricht "alle Vorkommen aendern": zusaetzlich
    werden alle Personen umgeschrieben und der alte LOC-Eintrag geloescht. }
procedure SpeichereOrtDetails(AConnection: TSQLConnection;
  const APlaceTable, APersonTable, AMarriageTable: string;
  const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
  AAktuellePersonNummer: LongInt);

implementation

uses
  SysUtils, DB, LazUTF8;

const
  DetailFieldNames: array[0..11] of string =
    ('PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
     'Abk', 'Lg', 'Bg', 'Maid');
  DetailParamNames: array[0..11] of string =
    ('plz', 'land', 'regbez', 'gov', 'bland', 'gde', 'pfr', 'lkr',
     'abk', 'lg', 'bg', 'maid');
  PersonPlaceFields: array[0..3] of string =
    ('Gebort', 'Taufort', 'Stort', 'Begort');
  MarriagePlaceFields: array[0..2] of string =
    ('Saort', 'Hort', 'Schort');

  InsertPlaceSQL =
    'INSERT INTO %s (Ort, PLZ, Land, RegBez, Gov, Bland, Gde, Pfr, Lkr, ' +
    'Abk, Lg, Bg, Maid) VALUES (:ort, :plz, :land, :regbez, :gov, :bland, ' +
    ':gde, :pfr, :lkr, :abk, :lg, :bg, :maid)';
  UpdatePlaceSQL =
    'UPDATE %s SET PLZ = :plz, Land = :land, RegBez = :regbez, Gov = :gov, ' +
    'Bland = :bland, Gde = :gde, Pfr = :pfr, Lkr = :lkr, Abk = :abk, ' +
    'Lg = :lg, Bg = :bg, Maid = :maid WHERE Ort = :ort';
  DeletePlaceSQL = 'DELETE FROM %s WHERE Ort = :ort';

type
  TDetailValues = array[0..11] of string;

  TPlaceRow = record
    Ort: string;
    Details: TDetailValues;
  end;
  TPlaceRows = array of TPlaceRow;

  TPlaceCompensation = record
    Inserted: Boolean;
    InsertedKey: string;
    Updated: Boolean;
    UpdatedKey: string;
    UpdatedOldDetails: TDetailValues;
    Deleted: Boolean;
    DeletedRow: TPlaceRow;
  end;

  TFieldChange = record
    Key: LongInt;
    FieldName: string;
    OldValue: string;
  end;
  TFieldChanges = array of TFieldChange;

  TPersonPlaceRow = record
    Number: LongInt;
    Values: array[0..3] of string;
  end;
  TPersonPlaceRows = array of TPersonPlaceRow;

  TMarriagePlaceRow = record
    Numr: LongInt;
    Values: array[0..2] of string;
  end;
  TMarriagePlaceRows = array of TMarriagePlaceRow;

function DetailsToValues(const ADetails: TAHW52OrtDetails): TDetailValues;
begin
  Result[0] := ADetails.PLZ;
  Result[1] := ADetails.Land;
  Result[2] := ADetails.RegBez;
  Result[3] := ADetails.Gov;
  Result[4] := ADetails.Bland;
  Result[5] := ADetails.Gde;
  Result[6] := ADetails.Pfr;
  Result[7] := ADetails.Lkr;
  Result[8] := ADetails.Abk;
  Result[9] := ADetails.Lg;
  Result[10] := ADetails.Bg;
  Result[11] := ADetails.Maid;
end;

function CheckedTableName(const AName, ADescription: string): string;
var
  I: SizeInt;
begin
  if Trim(AName) = '' then
    raise EOrtWrite.Create(ADescription + ' fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EOrtWrite.Create(ADescription + string(' ist ungültig.'));
  Result := AName;
end;

procedure ValidateText(const AValue, ADescription: string);
begin
  if Pos(#0, AValue) <> 0 then
    raise EDataModuleWriteRequestInvalid.Create(
      ADescription + string(' enthält ein Nullzeichen.'));
  if (AValue <> '') and
     (FindInvalidUTF8Codepoint(PChar(AValue), Length(AValue)) <> -1) then
    raise EDataModuleWriteRequestInvalid.Create(
      ADescription + string(' enthält ungültiges UTF-8.'));
end;

procedure ValidateAlphaValue(const AValue, ADescription: string;
  AMaxLength: SizeInt);
begin
  ValidateText(AValue, ADescription);
  if (AValue <> '') and (AValue[Length(AValue)] = ' ') then
    raise EDataModuleWriteRequestInvalid.Create(
      ADescription + ' darf nicht mit einem Leerzeichen enden.');
  if (AMaxLength > 0) and (UTF8Length(AValue) > AMaxLength) then
    raise EDataModuleWriteRequestInvalid.CreateFmt(
      '%s überschreitet die Feldlänge von %d Zeichen.',
      [ADescription, AMaxLength]);
end;

function RequireField(AQuery: TDataSet; const AName: string): TField;
begin
  Result := AQuery.FindField(AName);
  if Result = nil then
    raise EOrtWrite.CreateFmt(
      'Die Tabelle enthält das Feld %s nicht.', [AName]);
end;

function ReadFieldText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EOrtWrite.CreateFmt('Das Feld %s ist kein Textfeld.',
      [AField.FieldName]);
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EOrtWrite.CreateFmt(
        'Die Zeichenkodierung des Feldes %s ist nicht verfügbar.',
        [AField.FieldName]);
end;

function ReadFieldInt(AField: TField): LongInt;
begin
  if not (AField.DataType in [ftSmallint, ftInteger, ftWord, ftLargeInt,
    ftAutoInc]) then
    raise EOrtWrite.CreateFmt('Das Feld %s ist keine Ganzzahl.',
      [AField.FieldName]);
  if AField.IsNull then Exit(0);
  Result := AField.AsInteger;
end;

{ Vergleich entsprechend dem fallfaltenden ascii-Comparator (CP437): nur
  ASCII-Buchstaben werden gefaltet, Nicht-ASCII-Bytes bleiben unveraendert. }
function AsciiSameKey(const ALeft, ARight: string): Boolean;
var
  I, CommonLength: SizeInt;
  L, R: Byte;
begin
  CommonLength := Length(ALeft);
  if Length(ARight) < CommonLength then CommonLength := Length(ARight);
  for I := 1 to CommonLength do
  begin
    L := Ord(ALeft[I]);
    R := Ord(ARight[I]);
    if (L >= Ord('a')) and (L <= Ord('z')) then Dec(L, Ord('a') - Ord('A'));
    if (R >= Ord('a')) and (R <= Ord('z')) then Dec(R, Ord('a') - Ord('A'));
    if L <> R then Exit(False);
  end;
  Result := Length(ALeft) = Length(ARight);
end;

procedure BindPlaceParams(AQuery: TSQLQuery; const APlaceName: string;
  const AValues: TDetailValues);
var
  I: Integer;
begin
  AQuery.ParamByName('ort').AsUnicodeString := UTF8Decode(APlaceName);
  for I := 0 to High(DetailParamNames) do
    AQuery.ParamByName(DetailParamNames[I]).AsUnicodeString :=
      UTF8Decode(AValues[I]);
end;

procedure ReadPlaceRows(AQuery: TSQLQuery; out ARows: TPlaceRows);
var
  Row: TPlaceRow;
  I: Integer;
begin
  ARows := nil;
  Row := Default(TPlaceRow);
  AQuery.First;
  while not AQuery.EOF do
  begin
    Row.Ort := ReadFieldText(RequireField(AQuery, 'Ort'));
    for I := 0 to High(DetailFieldNames) do
      Row.Details[I] := ReadFieldText(
        RequireField(AQuery, DetailFieldNames[I]));
    SetLength(ARows, Length(ARows) + 1);
    ARows[High(ARows)] := Row;
    AQuery.Next;
  end;
end;

procedure WritePlaceChanges(AConnection: TSQLConnection;
  const APlaceTable, AAlterName, ANeuerName: string;
  const AValues: TDetailValues; AAlleVorkommen: Boolean;
  out ACompensation: TPlaceCompensation);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Rows: TPlaceRows;
  NewIndex, OldIndex, I: Integer;
  NewTrim, OldTrim, OriginalFailure, Value: string;
  HasChanges: Boolean;
begin
  ACompensation := Default(TPlaceCompensation);
  Rows := nil;
  NewTrim := Trim(ANeuerName);
  OldTrim := Trim(AAlterName);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;
      Query.SQL.Text := 'SELECT * FROM ' + APlaceTable;
      Query.Open;
      ValidateAlphaValue(ANeuerName, 'Der neue Ortsname',
        RequireField(Query, 'Ort').Size);
      for I := 0 to High(DetailFieldNames) do
        ValidateAlphaValue(AValues[I], 'Das Feld ' + DetailFieldNames[I],
          RequireField(Query, DetailFieldNames[I]).Size);
      ReadPlaceRows(Query, Rows);
      Query.Close;

      NewIndex := -1;
      OldIndex := -1;
      for I := 0 to High(Rows) do
      begin
        if (NewIndex < 0) and AsciiSameKey(Rows[I].Ort, NewTrim) then
          NewIndex := I;
        if (OldIndex < 0) and AsciiSameKey(Rows[I].Ort, OldTrim) then
          OldIndex := I;
      end;

      if NewIndex >= 0 then
      begin
        HasChanges := False;
        for I := 0 to High(DetailFieldNames) do
          if (NewIndex = OldIndex) or
             (Trim(Rows[NewIndex].Details[I]) = '') then
          begin
            if Rows[NewIndex].Details[I] <> AValues[I] then
              HasChanges := True;
          end;
        if HasChanges then
        begin
          Query.SQL.Text := Format(UpdatePlaceSQL, [APlaceTable]);
          for I := 0 to High(DetailFieldNames) do
          begin
            if (NewIndex = OldIndex) or
               (Trim(Rows[NewIndex].Details[I]) = '') then
              Value := AValues[I]
            else
              Value := Rows[NewIndex].Details[I];
            Query.ParamByName(DetailParamNames[I]).AsUnicodeString :=
              UTF8Decode(Value);
          end;
          Query.ParamByName('ort').AsUnicodeString :=
            UTF8Decode(Rows[NewIndex].Ort);
          Query.ExecSQL;
          if Query.RowsAffected <> 1 then
            raise EOrtWrite.Create(
              'Der Ort konnte nicht eindeutig geändert werden.');
          ACompensation.Updated := True;
          ACompensation.UpdatedKey := Rows[NewIndex].Ort;
          ACompensation.UpdatedOldDetails := Rows[NewIndex].Details;
        end;
      end
      else
      begin
        Query.SQL.Text := Format(InsertPlaceSQL, [APlaceTable]);
        BindPlaceParams(Query, ANeuerName, AValues);
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EOrtWrite.Create('Der Ort konnte nicht angelegt werden.');
        ACompensation.Inserted := True;
        ACompensation.InsertedKey := ANeuerName;
      end;

      if AAlleVorkommen and (NewTrim <> OldTrim) and
         (OldIndex >= 0) and (OldIndex <> NewIndex) then
      begin
        Query.SQL.Text := Format(DeletePlaceSQL, [APlaceTable]);
        Query.ParamByName('ort').AsUnicodeString :=
          UTF8Decode(Rows[OldIndex].Ort);
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EOrtWrite.Create(
            'Der bisherige Ort konnte nicht eindeutig gelöscht werden.');
        ACompensation.Deleted := True;
        ACompensation.DeletedRow := Rows[OldIndex];
      end;

      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Query.Active then Query.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Ortsänderung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure RestorePlaceChanges(AConnection: TSQLConnection;
  const APlaceTable: string; const ACompensation: TPlaceCompensation);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  I: Integer;
  OriginalFailure: string;
begin
  if not (ACompensation.Inserted or ACompensation.Updated or
    ACompensation.Deleted) then Exit;
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;
      if ACompensation.Deleted then
      begin
        Query.SQL.Text := Format(InsertPlaceSQL, [APlaceTable]);
        BindPlaceParams(Query, ACompensation.DeletedRow.Ort,
          ACompensation.DeletedRow.Details);
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EOrtWrite.Create(
            'Der gelöschte Ort konnte nicht wiederhergestellt werden.');
      end;
      if ACompensation.Updated then
      begin
        Query.SQL.Text := Format(UpdatePlaceSQL, [APlaceTable]);
        for I := 0 to High(DetailFieldNames) do
          Query.ParamByName(DetailParamNames[I]).AsUnicodeString :=
            UTF8Decode(ACompensation.UpdatedOldDetails[I]);
        Query.ParamByName('ort').AsUnicodeString :=
          UTF8Decode(ACompensation.UpdatedKey);
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EOrtWrite.Create(
            'Der geänderte Ort konnte nicht wiederhergestellt werden.');
      end;
      if ACompensation.Inserted then
      begin
        Query.SQL.Text := Format(DeletePlaceSQL, [APlaceTable]);
        Query.ParamByName('ort').AsUnicodeString :=
          UTF8Decode(ACompensation.InsertedKey);
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EOrtWrite.Create(
            'Der angelegte Ort konnte nicht entfernt werden.');
      end;
      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Query.Active then Query.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Orts-Wiederherstellung fehlgeschlagen (%s); ' +
              'Rücksetzen ebenfalls (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure ReadPersonPlaceRows(AQuery: TSQLQuery; out ARows: TPersonPlaceRows);
var
  Row: TPersonPlaceRow;
  I: Integer;
begin
  ARows := nil;
  Row := Default(TPersonPlaceRow);
  AQuery.First;
  while not AQuery.EOF do
  begin
    Row.Number := ReadFieldInt(RequireField(AQuery, 'Nummer'));
    for I := 0 to High(PersonPlaceFields) do
      Row.Values[I] := ReadFieldText(
        RequireField(AQuery, PersonPlaceFields[I]));
    SetLength(ARows, Length(ARows) + 1);
    ARows[High(ARows)] := Row;
    AQuery.Next;
  end;
end;

procedure UpdatePersonPlaces(AConnection: TSQLConnection;
  const APersonTable, AAlterName, ANeuerName: string;
  AAlleVorkommen: Boolean; ACurrentNumber: LongInt;
  out AChanges: TFieldChanges);
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  Rows: TPersonPlaceRows;
  Changes: TFieldChanges;
  RowIndex, FieldIndex: Integer;
  OldTrim, OriginalFailure: string;
begin
  AChanges := nil;
  Changes := nil;
  Rows := nil;
  OldTrim := Trim(AAlterName);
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
      Query.SQL.Text := 'SELECT Nummer, Gebort, Taufort, Stort, Begort FROM ' +
        APersonTable;
      Query.Open;
      ReadPersonPlaceRows(Query, Rows);
      Query.Close;
      for RowIndex := 0 to High(Rows) do
      begin
        if (not AAlleVorkommen) and
           ((ACurrentNumber <= 0) or
            (Rows[RowIndex].Number <> ACurrentNumber)) then
          Continue;
        for FieldIndex := 0 to High(PersonPlaceFields) do
        begin
          if Trim(Rows[RowIndex].Values[FieldIndex]) <> OldTrim then
            Continue;
          if Rows[RowIndex].Values[FieldIndex] = ANeuerName then
            Continue;
          UpdateQuery.SQL.Text := 'UPDATE ' + APersonTable + ' SET ' +
            PersonPlaceFields[FieldIndex] + ' = :wert WHERE Nummer = :nummer';
          UpdateQuery.ParamByName('wert').AsUnicodeString :=
            UTF8Decode(ANeuerName);
          UpdateQuery.ParamByName('nummer').AsInteger :=
            Rows[RowIndex].Number;
          UpdateQuery.ExecSQL;
          if UpdateQuery.RowsAffected <> 1 then
            raise EOrtWrite.Create(
              'Eine Person konnte nicht eindeutig geändert werden.');
          SetLength(Changes, Length(Changes) + 1);
          Changes[High(Changes)].Key := Rows[RowIndex].Number;
          Changes[High(Changes)].FieldName := PersonPlaceFields[FieldIndex];
          Changes[High(Changes)].OldValue :=
            Rows[RowIndex].Values[FieldIndex];
        end;
      end;
      Transaction.Commit;
      AChanges := Changes;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Query.Active then Query.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Personen-Ortsänderung fehlgeschlagen (%s); ' +
              'Rücksetzen ebenfalls (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    UpdateQuery.Free;
    Query.Free;
    Transaction.Free;
  end;
end;

procedure ReadMarriagePlaceRows(AQuery: TSQLQuery;
  out ARows: TMarriagePlaceRows);
var
  Row: TMarriagePlaceRow;
  I: Integer;
begin
  ARows := nil;
  Row := Default(TMarriagePlaceRow);
  AQuery.First;
  while not AQuery.EOF do
  begin
    Row.Numr := ReadFieldInt(RequireField(AQuery, 'Numr'));
    for I := 0 to High(MarriagePlaceFields) do
      Row.Values[I] := ReadFieldText(
        RequireField(AQuery, MarriagePlaceFields[I]));
    SetLength(ARows, Length(ARows) + 1);
    ARows[High(ARows)] := Row;
    AQuery.Next;
  end;
end;

procedure UpdateMarriagePlaces(AConnection: TSQLConnection;
  const AMarriageTable, AAlterName, ANeuerName: string;
  out AChanges: TFieldChanges);
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  Rows: TMarriagePlaceRows;
  Changes: TFieldChanges;
  RowIndex, FieldIndex: Integer;
  OldTrim, OriginalFailure: string;
begin
  AChanges := nil;
  Changes := nil;
  Rows := nil;
  OldTrim := Trim(AAlterName);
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
      Query.SQL.Text := 'SELECT Numr, Saort, Hort, Schort FROM ' +
        AMarriageTable;
      Query.Open;
      ReadMarriagePlaceRows(Query, Rows);
      Query.Close;
      for RowIndex := 0 to High(Rows) do
      begin
        for FieldIndex := 0 to High(MarriagePlaceFields) do
        begin
          if Trim(Rows[RowIndex].Values[FieldIndex]) <> OldTrim then
            Continue;
          if Rows[RowIndex].Values[FieldIndex] = ANeuerName then
            Continue;
          UpdateQuery.SQL.Text := 'UPDATE ' + AMarriageTable + ' SET ' +
            MarriagePlaceFields[FieldIndex] + ' = :wert WHERE Numr = :numr';
          UpdateQuery.ParamByName('wert').AsUnicodeString :=
            UTF8Decode(ANeuerName);
          UpdateQuery.ParamByName('numr').AsInteger := Rows[RowIndex].Numr;
          UpdateQuery.ExecSQL;
          if UpdateQuery.RowsAffected <> 1 then
            raise EOrtWrite.Create(
              'Eine Ehe konnte nicht eindeutig geändert werden.');
          SetLength(Changes, Length(Changes) + 1);
          Changes[High(Changes)].Key := Rows[RowIndex].Numr;
          Changes[High(Changes)].FieldName := MarriagePlaceFields[FieldIndex];
          Changes[High(Changes)].OldValue :=
            Rows[RowIndex].Values[FieldIndex];
        end;
      end;
      Transaction.Commit;
      AChanges := Changes;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Query.Active then Query.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Ehe-Ortsänderung fehlgeschlagen (%s); ' +
              'Rücksetzen ebenfalls (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    UpdateQuery.Free;
    Query.Free;
    Transaction.Free;
  end;
end;

procedure RestoreFieldChanges(AConnection: TSQLConnection;
  const ATableName, AKeyField: string; const AChanges: TFieldChanges);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  I: Integer;
  OriginalFailure: string;
begin
  if Length(AChanges) = 0 then Exit;
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    try
      Transaction.StartTransaction;
      for I := 0 to High(AChanges) do
      begin
        Query.SQL.Text := 'UPDATE ' + ATableName + ' SET ' +
          AChanges[I].FieldName + ' = :wert WHERE ' + AKeyField + ' = :key';
        Query.ParamByName('wert').AsUnicodeString :=
          UTF8Decode(AChanges[I].OldValue);
        Query.ParamByName('key').AsInteger := AChanges[I].Key;
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EOrtWrite.Create(
            'Ein Ortsverweis konnte nicht wiederhergestellt werden.');
      end;
      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Query.Active then Query.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EDataModuleTransactionRollbackFailure.CreateFmt(
              'Ortsverweis-Wiederherstellung fehlgeschlagen (%s); ' +
              'Rücksetzen ebenfalls (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure Compensate(AConnection: TSQLConnection;
  const APlaceTable: string; const APlaceCompensation: TPlaceCompensation;
  const APersonTable, APersonKeyField: string;
  const APersonChanges: TFieldChanges; const AOriginalFailure: string);
var
  CompensationFailure: string;
begin
  CompensationFailure := '';
  if Length(APersonChanges) > 0 then
  begin
    try
      RestoreFieldChanges(AConnection, APersonTable, APersonKeyField,
        APersonChanges);
    except
      on R: Exception do
        CompensationFailure := R.ClassName + ': ' + R.Message;
    end;
  end;
  try
    RestorePlaceChanges(AConnection, APlaceTable, APlaceCompensation);
  except
    on R: Exception do
    begin
      if CompensationFailure <> '' then
        CompensationFailure := CompensationFailure + '; ';
      CompensationFailure := CompensationFailure + R.ClassName + ': ' +
        R.Message;
    end;
  end;
  if CompensationFailure <> '' then
    raise EDataModuleTransactionRollbackFailure.CreateFmt(
      'Ortsänderung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
      [AOriginalFailure, CompensationFailure]);
end;

procedure SpeichereOrtDetails(AConnection: TSQLConnection;
  const APlaceTable, APersonTable, AMarriageTable: string;
  const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
  AAktuellePersonNummer: LongInt);
var
  PlaceTable, PersonTable, MarriageTable: string;
  Values: TDetailValues;
  PlaceCompensation: TPlaceCompensation;
  PersonChanges, MarriageChanges: TFieldChanges;
  OriginalFailure: string;
  I: Integer;
begin
  if AConnection = nil then
    raise EOrtWrite.Create('Die Datenbankverbindung fehlt.');
  if not AConnection.Connected then
    raise EOrtWrite.Create('Die Datenbankverbindung ist nicht geöffnet.');
  PlaceTable := CheckedTableName(APlaceTable, 'Der Orts-Tabellenname');
  PersonTable := CheckedTableName(APersonTable, 'Der Personen-Tabellenname');
  if AMarriageTable <> '' then
    MarriageTable := CheckedTableName(AMarriageTable,
      'Der Beziehungs-Tabellenname')
  else
    MarriageTable := '';
  ValidateText(AAlterName, 'Der bisherige Ortsname');
  ValidateText(ANeuerName, 'Der neue Ortsname');
  if Trim(AAlterName) = '' then
    raise EDataModuleWriteRequestInvalid.Create(
      'Der bisherige Ortsname ist leer.');
  if Trim(ANeuerName) = '' then
    raise EDataModuleWriteRequestInvalid.Create(
      'Der neue Ortsname ist leer.');
  ValidateAlphaValue(ANeuerName, 'Der neue Ortsname', 0);
  Values := DetailsToValues(ADetails);
  for I := 0 to High(Values) do
    ValidateAlphaValue(Values[I], 'Das Feld ' + DetailFieldNames[I], 0);

  PlaceCompensation := Default(TPlaceCompensation);
  PersonChanges := nil;
  MarriageChanges := nil;

  WritePlaceChanges(AConnection, PlaceTable, AAlterName, ANeuerName, Values,
    AAlleVorkommen, PlaceCompensation);

  try
    UpdatePersonPlaces(AConnection, PersonTable, AAlterName, ANeuerName,
      AAlleVorkommen, AAktuellePersonNummer, PersonChanges);
  except
    on E: Exception do
    begin
      OriginalFailure := E.ClassName + ': ' + E.Message;
      Compensate(AConnection, PlaceTable, PlaceCompensation, '', '', nil,
        OriginalFailure);
      raise;
    end;
  end;

  if MarriageTable = '' then Exit;
  try
    UpdateMarriagePlaces(AConnection, MarriageTable, AAlterName, ANeuerName,
      MarriageChanges);
  except
    on E: Exception do
    begin
      OriginalFailure := E.ClassName + ': ' + E.Message;
      Compensate(AConnection, PlaceTable, PlaceCompensation, PersonTable,
        'Nummer', PersonChanges, OriginalFailure);
      raise;
    end;
  end;
end;

end.
