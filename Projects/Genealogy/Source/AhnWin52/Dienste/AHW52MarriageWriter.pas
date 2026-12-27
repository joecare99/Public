unit AHW52MarriageWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess;

type
  EMarriageWrite = class(EDataModuleWriteUnavailable);
  EMarriageConflict = class(EMarriageWrite);

procedure SaveMarriageDetails(AConnection: TSQLConnection;
  const ATableName: string; ARecordNumber, APersonNumber,
  APartnerNumber: LongInt; const AExpected, ADetails: TMarriageDetails);

implementation

uses
  SysUtils, DB, LazUTF8;

const
  DetailNames: array[0..17] of string =
    ('Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz', 'Satag', 'Samonat',
     'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag', 'Schmonat',
     'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu');

type
  TDetailValues = array[0..17] of string;

function DetailValues(const ADetails: TMarriageDetails): TDetailValues;
begin
  Result[0] := ADetails.Htag;
  Result[1] := ADetails.Hmonat;
  Result[2] := ADetails.Hjahr;
  Result[3] := ADetails.Hort;
  Result[4] := ADetails.Trauz;
  Result[5] := ADetails.Satag;
  Result[6] := ADetails.Samonat;
  Result[7] := ADetails.Sajahr;
  Result[8] := ADetails.Saort;
  Result[9] := ADetails.Satrauz;
  Result[10] := ADetails.Verbind;
  Result[11] := ADetails.Schtag;
  Result[12] := ADetails.Schmonat;
  Result[13] := ADetails.Schjahr;
  Result[14] := ADetails.Schort;
  Result[15] := ADetails.Hqu;
  Result[16] := ADetails.Saqu;
  Result[17] := ADetails.Schqu;
end;

function FieldText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EMarriageWrite.CreateFmt('Das Feld %s ist kein Textfeld.',
      [AField.FieldName]);
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EMarriageWrite.Create('Die Zeichenkodierung ist nicht verfügbar.');
end;

procedure SaveMarriageDetails(AConnection: TSQLConnection;
  const ATableName: string; ARecordNumber, APersonNumber,
  APartnerNumber: LongInt; const AExpected, ADetails: TMarriageDetails);
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  Expected, Values: TDetailValues;
  I, ForwardCount, ReverseCount, ReverseNumber: Integer;
  TableName, Columns, Parameters, Assignments, OriginalFailure: string;
begin
  if (AConnection = nil) or (ARecordNumber <= 0) or (APersonNumber <= 0) or
    (APartnerNumber <= 0) or (APersonNumber = APartnerNumber) then
    raise EMarriageWrite.Create('Die Beziehung ist ungültig.');
  TableName := ATableName;
  if TableName = '' then
    raise EMarriageWrite.Create('Der Tabellenname fehlt.');
  for I := 1 to Length(TableName) do
    if not (TableName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EMarriageWrite.Create('Der Tabellenname ist ungültig.');
  Expected := DetailValues(AExpected);
  Values := DetailValues(ADetails);
  for I := Low(Values) to High(Values) do
    if (Pos(#0, Values[I]) <> 0) or
      ((Values[I] <> '') and
       (FindInvalidUTF8Codepoint(PChar(Values[I]), Length(Values[I])) <> -1)) then
      raise EMarriageWrite.Create('Die Beziehung enthält ungültige Zeichen.');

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
      Query.SQL.Text := 'SELECT * FROM ' + TableName;
      Query.Open;
      ForwardCount := 0;
      ReverseCount := 0;
      ReverseNumber := 0;
      while not Query.EOF do
      begin
        if (Query.FieldByName('Nummer').AsInteger = APersonNumber) and
          (Query.FieldByName('Epnum').AsInteger = APartnerNumber) then
        begin
          Inc(ForwardCount);
          if Query.FieldByName('Numr').AsInteger <> ARecordNumber then
            raise EMarriageConflict.Create('Die Beziehung wurde geändert.');
          for I := Low(DetailNames) to High(DetailNames) do
            if FieldText(Query.FieldByName(DetailNames[I])) <> Expected[I] then
              raise EMarriageConflict.Create('Die Beziehung wurde zwischenzeitlich geändert.');
        end
        else if (Query.FieldByName('Nummer').AsInteger = APartnerNumber) and
          (Query.FieldByName('Epnum').AsInteger = APersonNumber) then
        begin
          Inc(ReverseCount);
          ReverseNumber := Query.FieldByName('Numr').AsInteger;
        end;
        Query.Next;
      end;
      Query.Close;
      if (ForwardCount <> 1) or (ReverseCount > 1) or
        ((ReverseCount = 1) and (ReverseNumber <= 0)) then
        raise EMarriageConflict.Create('Die Beziehung ist nicht eindeutig.');

      Columns := 'Nummer, Epnum';
      Parameters := ':owner, :partner';
      Assignments := '';
      for I := Low(DetailNames) to High(DetailNames) do
      begin
        Columns := Columns + ', ' + DetailNames[I];
        Parameters := Parameters + ', :' + DetailNames[I];
        if Assignments <> '' then Assignments := Assignments + ', ';
        Assignments := Assignments + DetailNames[I] + ' = :' + DetailNames[I];
      end;
      UpdateQuery.SQL.Text := 'UPDATE ' + TableName + ' SET ' + Assignments +
        ' WHERE Numr = :recordnumber';
      for I := Low(DetailNames) to High(DetailNames) do
        UpdateQuery.ParamByName(DetailNames[I]).AsUnicodeString :=
          UTF8Decode(Values[I]);
      UpdateQuery.ParamByName('recordnumber').AsInteger := ARecordNumber;
      UpdateQuery.ExecSQL;
      if UpdateQuery.RowsAffected <> 1 then
        raise EMarriageConflict.Create('Die Beziehung konnte nicht eindeutig gespeichert werden.');
      if ReverseCount = 1 then
      begin
        UpdateQuery.ParamByName('recordnumber').AsInteger := ReverseNumber;
        UpdateQuery.ExecSQL;
        if UpdateQuery.RowsAffected <> 1 then
          raise EMarriageConflict.Create('Die Gegenbeziehung konnte nicht eindeutig gespeichert werden.');
      end
      else
      begin
        UpdateQuery.SQL.Text := 'INSERT INTO ' + TableName + ' (' + Columns +
          ') VALUES (' + Parameters + ')';
        UpdateQuery.ParamByName('owner').AsInteger := APartnerNumber;
        UpdateQuery.ParamByName('partner').AsInteger := APersonNumber;
        for I := Low(DetailNames) to High(DetailNames) do
          UpdateQuery.ParamByName(DetailNames[I]).AsUnicodeString :=
            UTF8Decode(Values[I]);
        UpdateQuery.ExecSQL;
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
            raise EMarriageWrite.CreateFmt(
              'Beziehungsänderung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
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

end.
