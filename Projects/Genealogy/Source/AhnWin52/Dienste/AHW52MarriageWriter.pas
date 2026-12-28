unit AHW52MarriageWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess;

type
  EMarriageWrite = class(EDataModuleWriteUnavailable);
  EMarriageConflict = class(EMarriageWrite);

{ Speichert die Beziehungsdetails fuer das Personenpaar. Der Datensatz mit
  der kleineren Personennummer ist immer der Hauptsatz; der Ruecksatz wird
  fuer Legacy-/Kompatibilitaetszwecke mitgeschrieben. Beide Datensaetze
  werden in derselben Transaktion aktualisiert oder angelegt. }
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

function RowMatchesDetails(AQuery: TSQLQuery;
  const AExpected: TDetailValues): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := Low(DetailNames) to High(DetailNames) do
    if FieldText(AQuery.FieldByName(DetailNames[I])) <> AExpected[I] then
      Exit(False);
end;

procedure SaveMarriageDetails(AConnection: TSQLConnection;
  const ATableName: string; ARecordNumber, APersonNumber,
  APartnerNumber: LongInt; const AExpected, ADetails: TMarriageDetails);
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  Expected, Values: TDetailValues;
  I, ForwardCount, ReverseCount, ReverseNumber: Integer;
  MainOwner, MirrorOwner, MainNumber, MirrorNumber, SelectedRowNumber: Integer;
  SelectedIsMain, SelectedIsMirror, MainExists, MirrorExists: Boolean;
  TableName, Columns, Parameters, Assignments, OriginalFailure: string;
begin
  if (AConnection = nil) or (APersonNumber <= 0) or (APartnerNumber <= 0) or
    (APersonNumber = APartnerNumber) then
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

  { Der Datensatz mit der kleineren 1. Personennummer ist immer der
    Hauptsatz. Der Ruecksatz bleibt als Spiegel fuer Legacy-Zugriffe erhalten. }
  if APersonNumber < APartnerNumber then
  begin
    MainOwner := APersonNumber;
    MirrorOwner := APartnerNumber;
  end
  else
  begin
    MainOwner := APartnerNumber;
    MirrorOwner := APersonNumber;
  end;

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
      MainNumber := 0;
      MirrorNumber := 0;
      SelectedRowNumber := 0;
      SelectedIsMain := False;
      SelectedIsMirror := False;
      while not Query.EOF do
      begin
        if (Query.FieldByName('Nummer').AsInteger = MainOwner) and
          (Query.FieldByName('Epnum').AsInteger = MirrorOwner) then
        begin
          Inc(ForwardCount);
          if ForwardCount = 1 then
            MainNumber := Query.FieldByName('Numr').AsInteger;
        end
        else if (Query.FieldByName('Nummer').AsInteger = MirrorOwner) and
          (Query.FieldByName('Epnum').AsInteger = MainOwner) then
        begin
          Inc(ReverseCount);
          if ReverseCount = 1 then
            MirrorNumber := Query.FieldByName('Numr').AsInteger;
        end;
        if (ARecordNumber > 0) and
          (Query.FieldByName('Numr').AsInteger = ARecordNumber) then
        begin
          SelectedRowNumber := Query.FieldByName('Numr').AsInteger;
          SelectedIsMain :=
            (Query.FieldByName('Nummer').AsInteger = MainOwner) and
            (Query.FieldByName('Epnum').AsInteger = MirrorOwner);
          SelectedIsMirror :=
            (Query.FieldByName('Nummer').AsInteger = MirrorOwner) and
            (Query.FieldByName('Epnum').AsInteger = MainOwner);
          if not RowMatchesDetails(Query, Expected) then
            raise EMarriageConflict.Create(
              'Die Beziehung wurde zwischenzeitlich geändert.');
        end;
        Query.Next;
      end;
      Query.Close;

      if (ForwardCount > 1) or (ReverseCount > 1) then
        raise EMarriageConflict.Create(
          'Die Beziehung ist mehrfach vorhanden und kann nicht eindeutig gespiegelt werden.');
      if (ForwardCount = 1) and (MainNumber <= 0) then
        raise EMarriageConflict.Create('Die Beziehung ist nicht eindeutig.');
      if (ReverseCount = 1) and (MirrorNumber <= 0) then
        raise EMarriageConflict.Create('Die Gegenbeziehung ist nicht eindeutig.');

      MainExists := ForwardCount = 1;
      MirrorExists := ReverseCount = 1;

      if ARecordNumber > 0 then
      begin
        if (SelectedRowNumber <= 0) or
          (not SelectedIsMain and not SelectedIsMirror) then
          raise EMarriageConflict.Create('Die Beziehung wurde geändert.');
      end
      else
      begin
        if MainExists or MirrorExists then
          raise EMarriageConflict.Create('Die Verbindung besteht bereits.');
      end;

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

      if MainExists then
      begin
        UpdateQuery.SQL.Text := 'UPDATE ' + TableName + ' SET ' + Assignments +
          ' WHERE Numr = :recordnumber';
        for I := Low(DetailNames) to High(DetailNames) do
          UpdateQuery.ParamByName(DetailNames[I]).AsUnicodeString :=
            UTF8Decode(Values[I]);
        UpdateQuery.ParamByName('recordnumber').AsInteger := MainNumber;
        UpdateQuery.ExecSQL;
        if UpdateQuery.RowsAffected <> 1 then
          raise EMarriageConflict.Create(
            'Die Beziehung konnte nicht eindeutig gespeichert werden.');
      end
      else
      begin
        UpdateQuery.SQL.Text := 'INSERT INTO ' + TableName + ' (' + Columns +
          ') VALUES (' + Parameters + ')';
        UpdateQuery.ParamByName('owner').AsInteger := MainOwner;
        UpdateQuery.ParamByName('partner').AsInteger := MirrorOwner;
        for I := Low(DetailNames) to High(DetailNames) do
          UpdateQuery.ParamByName(DetailNames[I]).AsUnicodeString :=
            UTF8Decode(Values[I]);
        UpdateQuery.ExecSQL;
        if UpdateQuery.RowsAffected <> 1 then
          raise EMarriageConflict.Create(
            'Der Hauptsatz der Beziehung konnte nicht angelegt werden.');
      end;

      if MirrorExists then
      begin
        UpdateQuery.SQL.Text := 'UPDATE ' + TableName + ' SET ' + Assignments +
          ' WHERE Numr = :recordnumber';
        for I := Low(DetailNames) to High(DetailNames) do
          UpdateQuery.ParamByName(DetailNames[I]).AsUnicodeString :=
            UTF8Decode(Values[I]);
        UpdateQuery.ParamByName('recordnumber').AsInteger := MirrorNumber;
        UpdateQuery.ExecSQL;
        if UpdateQuery.RowsAffected <> 1 then
          raise EMarriageConflict.Create(
            'Die Gegenbeziehung konnte nicht eindeutig gespeichert werden.');
      end
      else
      begin
        UpdateQuery.SQL.Text := 'INSERT INTO ' + TableName + ' (' + Columns +
          ') VALUES (' + Parameters + ')';
        UpdateQuery.ParamByName('owner').AsInteger := MirrorOwner;
        UpdateQuery.ParamByName('partner').AsInteger := MainOwner;
        for I := Low(DetailNames) to High(DetailNames) do
          UpdateQuery.ParamByName(DetailNames[I]).AsUnicodeString :=
            UTF8Decode(Values[I]);
        UpdateQuery.ExecSQL;
        if UpdateQuery.RowsAffected <> 1 then
          raise EMarriageConflict.Create(
            'Der Ruecksatz der Beziehung konnte nicht angelegt werden.');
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
