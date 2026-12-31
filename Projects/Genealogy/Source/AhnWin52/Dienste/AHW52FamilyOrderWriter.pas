unit AHW52FamilyOrderWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess, AHNListenFortschrittVertrag,
  AHNFamilienVerknuepfungVertrag;

type
  EFamilyOrderWrite = class(EDataModuleWriteUnavailable);

{ Sortiert Ehen nach dem mh-Index und Kinder nach vato/muto und vergibt die
  Indexfelder Indm, Indj und Indt. Die Werte werden vor dem Schreiben
  berechnet; DBParadox schreibt MRG und AWD in getrennten Transaktionen,
  wobei eine bereits geschriebene MRG-Aenderung bei einem AWD-Fehler
  kompensiert wird. }
procedure OrdneEhenUndKinder(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);

implementation

uses
  SysUtils, Math, DB, LazUTF8;

type
  TMarriageOrderRow = record
    Numr, Nummer: Integer;
    Htag, Hmonat, Hjahr, Satag, Samonat, Sajahr: string;
    OldIndm, NewIndm: string;
  end;
  TMarriageOrderRows = array of TMarriageOrderRow;

  TPersonOrderRow = record
    Nummer, Vater, Mutter: Integer;
    Gebtag, Gebmonat, Gebjahr, Tauftag, Taufmonat, Taufjahr: string;
    OldIndj, OldIndt, NewIndj, NewIndt: string;
  end;
  TPersonOrderRows = array of TPersonOrderRow;

  TPersonSortMode = (psmVater, psmMutter);

function CheckedTableName(const AName, ADescription: string): string;
var
  I: SizeInt;
begin
  if Trim(AName) = '' then
    raise EFamilyOrderWrite.Create(ADescription + ' fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EFamilyOrderWrite.Create(ADescription + string(' ist ungültig.'));
  Result := AName;
end;

function ReadFieldText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EFamilyOrderWrite.CreateFmt('Das Feld %s ist kein Textfeld.',
      [AField.FieldName]);
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EFamilyOrderWrite.CreateFmt(
        'Die Zeichenkodierung des Feldes %s ist nicht verfügbar.',
        [AField.FieldName]);
end;

function ReadFieldInt(AField: TField): Integer;
begin
  if AField = nil then
    raise EFamilyOrderWrite.Create('Ein Pflichtfeld fehlt.');
  if not (AField.DataType in [ftSmallint, ftInteger, ftWord, ftLargeInt,
    ftAutoInc]) then
    raise EFamilyOrderWrite.CreateFmt(
      'Das Feld %s ist keine Ganzzahl.', [AField.FieldName]);
  if AField.IsNull then Exit(0);
  Result := AField.AsInteger;
end;

procedure RequireField(AQuery: TDataSet; const AName: string;
  out AField: TField);
begin
  AField := AQuery.FindField(AName);
  if AField = nil then
    raise EFamilyOrderWrite.CreateFmt(
      'Die Tabelle enthält das Feld %s nicht.', [AName]);
end;

procedure ValidateOrderValue(const AValue, ADescription: string;
  AFieldSize: Integer);
begin
  if Pos(#0, AValue) <> 0 then
    raise EDataModuleWriteRequestInvalid.Create(
      ADescription + string(' enthält ein Nullzeichen.'));
  if (AValue <> '') and
     (FindInvalidUTF8Codepoint(PChar(AValue), Length(AValue)) <> -1) then
    raise EDataModuleWriteRequestInvalid.Create(
      ADescription + string(' enthält ungültiges UTF-8.'));
  if (AFieldSize > 0) and (UTF8Length(AValue) > AFieldSize) then
    raise EDataModuleWriteRequestInvalid.CreateFmt(
      '%s überschreitet die Feldlänge von %d Zeichen.',
      [ADescription, AFieldSize]);
end;

function CompareIndexText(const ALeft, ARight: string): Integer;
begin
  Result := CompareStr(TrimRight(ALeft), TrimRight(ARight));
end;

function CompareMarriageRows(const ALeft, ARight: TMarriageOrderRow): Integer;
begin
  if ALeft.Nummer <> ARight.Nummer then
    Exit(CompareValue(ALeft.Nummer, ARight.Nummer));
  Result := CompareIndexText(ALeft.Hjahr, ARight.Hjahr);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Hmonat, ARight.Hmonat);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Htag, ARight.Htag);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Sajahr, ARight.Sajahr);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Samonat, ARight.Samonat);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Satag, ARight.Satag);
  if Result <> 0 then Exit;
  Result := CompareValue(ALeft.Numr, ARight.Numr);
end;

function ComparePersonRows(const ALeft, ARight: TPersonOrderRow;
  AMode: TPersonSortMode): Integer;
begin
  if AMode = psmVater then
  begin
    if ALeft.Vater <> ARight.Vater then
      Exit(CompareValue(ALeft.Vater, ARight.Vater));
  end
  else if ALeft.Mutter <> ARight.Mutter then
    Exit(CompareValue(ALeft.Mutter, ARight.Mutter));
  Result := CompareIndexText(ALeft.Gebjahr, ARight.Gebjahr);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Gebmonat, ARight.Gebmonat);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Gebtag, ARight.Gebtag);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Taufjahr, ARight.Taufjahr);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Taufmonat, ARight.Taufmonat);
  if Result <> 0 then Exit;
  Result := CompareIndexText(ALeft.Tauftag, ARight.Tauftag);
  if Result <> 0 then Exit;
  Result := CompareValue(ALeft.Nummer, ARight.Nummer);
end;

procedure SortMarriages(var ARows: TMarriageOrderRows; ALeft, ARight: Integer);
var
  I, J: Integer;
  Pivot, Temp: TMarriageOrderRow;
begin
  if ALeft >= ARight then Exit;
  I := ALeft;
  J := ARight;
  Pivot := ARows[(ALeft + ARight) div 2];
  repeat
    while CompareMarriageRows(ARows[I], Pivot) < 0 do Inc(I);
    while CompareMarriageRows(ARows[J], Pivot) > 0 do Dec(J);
    if I <= J then
    begin
      Temp := ARows[I];
      ARows[I] := ARows[J];
      ARows[J] := Temp;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if ALeft < J then SortMarriages(ARows, ALeft, J);
  if I < ARight then SortMarriages(ARows, I, ARight);
end;

procedure SortPersons(var ARows: TPersonOrderRows; ALeft, ARight: Integer;
  AMode: TPersonSortMode);
var
  I, J: Integer;
  Pivot, Temp: TPersonOrderRow;
begin
  if ALeft >= ARight then Exit;
  I := ALeft;
  J := ARight;
  Pivot := ARows[(ALeft + ARight) div 2];
  repeat
    while ComparePersonRows(ARows[I], Pivot, AMode) < 0 do Inc(I);
    while ComparePersonRows(ARows[J], Pivot, AMode) > 0 do Dec(J);
    if I <= J then
    begin
      Temp := ARows[I];
      ARows[I] := ARows[J];
      ARows[J] := Temp;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if ALeft < J then SortPersons(ARows, ALeft, J, AMode);
  if I < ARight then SortPersons(ARows, I, ARight, AMode);
end;

procedure ReadMarriageRows(AConnection: TSQLConnection;
  const ATableName: string; out ARows: TMarriageOrderRows;
  out AIndmSize: Integer);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Row: TMarriageOrderRow;
  Count: Integer;
  NumrField, NummerField, HtagField, HmonatField, HjahrField,
    SatagField, SamonatField, SajahrField, IndmField: TField;
begin
  ARows := nil;
  AIndmSize := 0;
  Count := 0;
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
      Query.SQL.Text := 'SELECT Numr, Nummer, Htag, Hmonat, Hjahr, Satag, ' +
        'Samonat, Sajahr, Indm FROM ' + ATableName;
      Query.Open;
      RequireField(Query, 'Numr', NumrField);
      RequireField(Query, 'Nummer', NummerField);
      RequireField(Query, 'Htag', HtagField);
      RequireField(Query, 'Hmonat', HmonatField);
      RequireField(Query, 'Hjahr', HjahrField);
      RequireField(Query, 'Satag', SatagField);
      RequireField(Query, 'Samonat', SamonatField);
      RequireField(Query, 'Sajahr', SajahrField);
      RequireField(Query, 'Indm', IndmField);
      AIndmSize := IndmField.Size;
      while not Query.EOF do
      begin
        if Count = Length(ARows) then
          SetLength(ARows, Count * 2 + 16);
        Row.Numr := ReadFieldInt(NumrField);
        Row.Nummer := ReadFieldInt(NummerField);
        Row.Htag := ReadFieldText(HtagField);
        Row.Hmonat := ReadFieldText(HmonatField);
        Row.Hjahr := ReadFieldText(HjahrField);
        Row.Satag := ReadFieldText(SatagField);
        Row.Samonat := ReadFieldText(SamonatField);
        Row.Sajahr := ReadFieldText(SajahrField);
        Row.OldIndm := ReadFieldText(IndmField);
        Row.NewIndm := Row.OldIndm;
        ARows[Count] := Row;
        Inc(Count);
        Query.Next;
      end;
      Query.Close;
      Transaction.Commit;
    except
      if Query.Active then Query.Close;
      if Transaction.Active then Transaction.Rollback;
      raise;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
  SetLength(ARows, Count);
end;

procedure ReadPersonRows(AConnection: TSQLConnection;
  const ATableName: string; out ARows: TPersonOrderRows;
  out AIndjSize, AIndtSize: Integer);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Row: TPersonOrderRow;
  Count: Integer;
  NummerField, VaterField, MutterField, GebtagField, GebmonatField,
    GebjahrField, TauftagField, TaufmonatField, TaufjahrField,
    IndjField, IndtField: TField;
begin
  ARows := nil;
  AIndjSize := 0;
  AIndtSize := 0;
  Count := 0;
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
      Query.SQL.Text := 'SELECT Nummer, Vater, Mutter, Gebtag, Gebmonat, ' +
        'Gebjahr, Tauftag, Taufmonat, Taufjahr, Indj, Indt FROM ' + ATableName;
      Query.Open;
      RequireField(Query, 'Nummer', NummerField);
      RequireField(Query, 'Vater', VaterField);
      RequireField(Query, 'Mutter', MutterField);
      RequireField(Query, 'Gebtag', GebtagField);
      RequireField(Query, 'Gebmonat', GebmonatField);
      RequireField(Query, 'Gebjahr', GebjahrField);
      RequireField(Query, 'Tauftag', TauftagField);
      RequireField(Query, 'Taufmonat', TaufmonatField);
      RequireField(Query, 'Taufjahr', TaufjahrField);
      RequireField(Query, 'Indj', IndjField);
      RequireField(Query, 'Indt', IndtField);
      AIndjSize := IndjField.Size;
      AIndtSize := IndtField.Size;
      while not Query.EOF do
      begin
        if Count = Length(ARows) then
          SetLength(ARows, Count * 2 + 16);
        Row.Nummer := ReadFieldInt(NummerField);
        Row.Vater := ReadFieldInt(VaterField);
        Row.Mutter := ReadFieldInt(MutterField);
        Row.Gebtag := ReadFieldText(GebtagField);
        Row.Gebmonat := ReadFieldText(GebmonatField);
        Row.Gebjahr := ReadFieldText(GebjahrField);
        Row.Tauftag := ReadFieldText(TauftagField);
        Row.Taufmonat := ReadFieldText(TaufmonatField);
        Row.Taufjahr := ReadFieldText(TaufjahrField);
        Row.OldIndj := ReadFieldText(IndjField);
        Row.OldIndt := ReadFieldText(IndtField);
        Row.NewIndj := Row.OldIndj;
        Row.NewIndt := Row.OldIndt;
        ARows[Count] := Row;
        Inc(Count);
        Query.Next;
      end;
      Query.Close;
      Transaction.Commit;
    except
      if Query.Active then Query.Close;
      if Transaction.Active then Transaction.Rollback;
      raise;
    end;
  finally
    Query.Free;
    Transaction.Free;
  end;
  SetLength(ARows, Count);
end;

procedure WriteMarriageRows(AConnection: TSQLConnection;
  const ATableName: string; const ARows: TMarriageOrderRows);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  OriginalFailure: string;
  I: Integer;
begin
  if Length(ARows) = 0 then Exit;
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
      Query.SQL.Text := 'UPDATE ' + ATableName +
        ' SET Indm = :indm WHERE Numr = :numr';
      for I := 0 to High(ARows) do
      begin
        Query.ParamByName('indm').AsUnicodeString :=
          UTF8Decode(ARows[I].NewIndm);
        Query.ParamByName('numr').AsInteger := ARows[I].Numr;
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EFamilyOrderWrite.Create(
            'Eine Ehe konnte nicht eindeutig geändert werden.');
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
              'Ehen-Sortierung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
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

procedure RestoreMarriageRows(AConnection: TSQLConnection;
  const ATableName: string; const ARows: TMarriageOrderRows);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  OriginalFailure: string;
  I: Integer;
begin
  if Length(ARows) = 0 then Exit;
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
      Query.SQL.Text := 'UPDATE ' + ATableName +
        ' SET Indm = :indm WHERE Numr = :numr';
      for I := 0 to High(ARows) do
      begin
        Query.ParamByName('indm').AsUnicodeString :=
          UTF8Decode(ARows[I].OldIndm);
        Query.ParamByName('numr').AsInteger := ARows[I].Numr;
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EFamilyOrderWrite.Create(
            'Eine Ehe konnte nicht wiederhergestellt werden.');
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
              'Ehen-Wiederherstellung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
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

procedure WritePersonRows(AConnection: TSQLConnection;
  const ATableName: string; const ARows: TPersonOrderRows);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  OriginalFailure: string;
  I: Integer;
begin
  if Length(ARows) = 0 then Exit;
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
      Query.SQL.Text := 'UPDATE ' + ATableName +
        ' SET Indj = :indj, Indt = :indt WHERE Nummer = :nummer';
      for I := 0 to High(ARows) do
      begin
        Query.ParamByName('indj').AsUnicodeString :=
          UTF8Decode(ARows[I].NewIndj);
        Query.ParamByName('indt').AsUnicodeString :=
          UTF8Decode(ARows[I].NewIndt);
        Query.ParamByName('nummer').AsInteger := ARows[I].Nummer;
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EFamilyOrderWrite.Create(
            'Eine Person konnte nicht eindeutig geändert werden.');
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
              'Personen-Sortierung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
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

procedure OrdneEhenUndKinder(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName: string;
  AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);
var
  PersonTable, MarriageTable: string;
  Marriages: TMarriageOrderRows;
  Persons: TPersonOrderRows;
  IndmSize, IndjSize, IndtSize: Integer;
  Laufnummer, I: Integer;

  procedure Fortschritt;
  begin
    if Assigned(AFortschritt) then AFortschritt(Laufnummer);
    Inc(Laufnummer);
  end;

begin
  if AConnection = nil then
    raise EFamilyOrderWrite.Create('Die Datenbankverbindung fehlt.');
  if not AConnection.Connected then
    raise EFamilyOrderWrite.Create('Die Datenbankverbindung ist nicht geöffnet.');
  if not Assigned(ARegeln.Beginne) or not Assigned(ARegeln.NaechsteNummer) or
     not Assigned(ARegeln.Indexjahr) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die Familiennummerierungsregeln fehlen.');
  PersonTable := CheckedTableName(APersonTableName,
    'Der Personen-Tabellenname');
  MarriageTable := CheckedTableName(AMarriageTableName,
    'Der Beziehungs-Tabellenname');

  ReadMarriageRows(AConnection, MarriageTable, Marriages, IndmSize);
  ReadPersonRows(AConnection, PersonTable, Persons, IndjSize, IndtSize);

  SortMarriages(Marriages, 0, High(Marriages));
  Laufnummer := 1;
  if Length(Marriages) > 0 then
    ARegeln.Beginne(Marriages[0].Nummer)
  else
    ARegeln.Beginne(0);
  for I := 0 to High(Marriages) do
  begin
    Fortschritt;
    Marriages[I].NewIndm := ARegeln.NaechsteNummer(Marriages[I].Nummer);
    ValidateOrderValue(Marriages[I].NewIndm, 'Indm', IndmSize);
  end;

  SortPersons(Persons, 0, High(Persons), psmVater);
  if Length(Persons) > 0 then
    ARegeln.Beginne(Persons[0].Vater)
  else
    ARegeln.Beginne(0);
  for I := 0 to High(Persons) do
  begin
    Fortschritt;
    Persons[I].NewIndj := ARegeln.Indexjahr(Persons[I].Gebjahr,
      Persons[I].Taufjahr);
    Persons[I].NewIndt := ARegeln.NaechsteNummer(Persons[I].Vater);
    ValidateOrderValue(Persons[I].NewIndj, 'Indj', IndjSize);
    ValidateOrderValue(Persons[I].NewIndt, 'Indt', IndtSize);
  end;

  SortPersons(Persons, 0, High(Persons), psmMutter);
  if Length(Persons) > 0 then
    ARegeln.Beginne(Persons[0].Mutter)
  else
    ARegeln.Beginne(0);
  for I := 0 to High(Persons) do
  begin
    Fortschritt;
    if Persons[I].Vater = 0 then
    begin
      Persons[I].NewIndj := ARegeln.Indexjahr(Persons[I].Gebjahr,
        Persons[I].Taufjahr);
      Persons[I].NewIndt := ARegeln.NaechsteNummer(Persons[I].Mutter);
      ValidateOrderValue(Persons[I].NewIndj, 'Indj', IndjSize);
      ValidateOrderValue(Persons[I].NewIndt, 'Indt', IndtSize);
    end;
  end;

  WriteMarriageRows(AConnection, MarriageTable, Marriages);
  try
    WritePersonRows(AConnection, PersonTable, Persons);
  except
    on E: Exception do
    begin
      if Length(Marriages) > 0 then
      try
        RestoreMarriageRows(AConnection, MarriageTable, Marriages);
      except
        on R: Exception do
          raise EDataModuleTransactionRollbackFailure.CreateFmt(
            'Ehen/Kinder sortieren fehlgeschlagen (%s); ' +
            'Rücksetzen der Ehen ebenfalls fehlgeschlagen (%s).',
            [E.ClassName + ': ' + E.Message,
             R.ClassName + ': ' + R.Message]);
      end;
      raise;
    end;
  end;
end;

end.
