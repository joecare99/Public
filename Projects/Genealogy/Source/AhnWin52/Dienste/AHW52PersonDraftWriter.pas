unit AHW52PersonDraftWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess, AHNPersonenDaten;

type
  EPersonDraftWrite = class(EDataModuleWriteUnavailable);
  EPersonDraftConflict = class(EPersonDraftWrite);

{ Schreibt den Entwurf in einer eigenen Transaktion. Die neue Personennummer
  wird erst hier vergeben. Personen- und Beziehungsaenderungen werden bei
  jedem Fehler gemeinsam zurueckgerollt. Namens- und Quellenlisten werden
  nicht beruehrt. }
function CommitPersonDraft(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName, AReservationTableName: string;
  ABezugspersonNummer: LongInt; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht: string;
  AVaterNummer, AMutterNummer, APartnerNummer: Integer;
  const ADaten: TPersonenEntwurfDaten): LongInt;

implementation

uses
  Classes, SysUtils, DB, LazUTF8, DBParadoxConnection;

const
  MarriageDetailNames: array[0..17] of string =
    ('Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz', 'Satag', 'Samonat',
     'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag', 'Schmonat',
     'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu');
  MarriageVerbindung = 'Eheschliessung';

type
  TPersonFieldValue = record
    Name: string;
    TextValue: string;
    IntValue: Integer;
    IsInteger: Boolean;
  end;
  TPersonFieldValues = array of TPersonFieldValue;

function CheckedTableName(const AName, ADescription: string): string;
var
  I: SizeInt;
begin
  if Trim(AName) = '' then
    raise EPersonDraftWrite.Create(ADescription + ' fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EPersonDraftWrite.Create(ADescription + string(' ist ungültig.'));
  Result := AName;
end;

procedure ValidateText(const AValue, ADescription: string);
begin
  if (Pos(#0, AValue) <> 0) or
    ((AValue <> '') and
     (FindInvalidUTF8Codepoint(PChar(AValue), Length(AValue)) <> -1)) then
    raise EPersonDraftWrite.Create(ADescription + string(' enthält ungültige Zeichen.'));
end;

function ReadFieldText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EPersonDraftWrite.CreateFmt('Das Feld %s ist kein Textfeld.',
      [AField.FieldName]);
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EPersonDraftWrite.CreateFmt(
        'Die Zeichenkodierung des Feldes %s ist nicht verfügbar.',
        [AField.FieldName]);
end;

function CreatePersonValues(const ADaten: TPersonenEntwurfDaten;
  ANumber: Integer): TPersonFieldValues;
  procedure AddInt(const AName: string; AValue: Integer);
  var
    Index: Integer;
  begin
    Index := Length(Result);
    SetLength(Result, Index + 1);
    Result[Index].Name := AName;
    Result[Index].IntValue := AValue;
    Result[Index].IsInteger := True;
  end;
  procedure AddText(const AName, AValue: string);
  var
    Index: Integer;
  begin
    Index := Length(Result);
    SetLength(Result, Index + 1);
    Result[Index].Name := AName;
    Result[Index].TextValue := AValue;
    Result[Index].IsInteger := False;
  end;
begin
  Result := nil;
  AddInt('Nummer', ANumber);
  AddInt('Vater', ADaten.Vater);
  AddInt('Mutter', ADaten.Mutter);
  AddText('Name', ADaten.Name);
  AddText('Vornamen', ADaten.Vornamen);
  AddText('Geschlecht', ADaten.Geschlecht);
  AddText('Religion', ADaten.Religion);
  AddText('Beruf', ADaten.Beruf);
  AddText('Gebtag', ADaten.Gebtag);
  AddText('Gebmonat', ADaten.Gebmonat);
  AddText('Gebjahr', ADaten.Gebjahr);
  AddText('Gebort', ADaten.Gebort);
  AddText('Tauftag', ADaten.Tauftag);
  AddText('Taufmonat', ADaten.Taufmonat);
  AddText('Taufjahr', ADaten.Taufjahr);
  AddText('Taufort', ADaten.Taufort);
  AddText('Taufpat', ADaten.Taufpat);
  AddText('Lebensort', ADaten.Lebensort);
  AddText('Sttag', ADaten.Sttag);
  AddText('Stmonat', ADaten.Stmonat);
  AddText('Stjahr', ADaten.Stjahr);
  AddText('Stort', ADaten.Stort);
  AddText('Todesurs', ADaten.Todesurs);
  AddText('Begtag', ADaten.Begtag);
  AddText('Begmonat', ADaten.Begmonat);
  AddText('Begjahr', ADaten.Begjahr);
  AddText('Begort', ADaten.Begort);
  AddText('Quelleg', ADaten.Quelleg);
  AddText('Quellet', ADaten.Quellet);
  AddText('Quelles', ADaten.Quelles);
  AddText('Quelleb', ADaten.Quelleb);
  AddText('Quelle', ADaten.Quelle);
  AddText('Lebt', ADaten.Lebt);
  AddText('Namex', ADaten.Namex);
  AddText('IDNR', ADaten.IDNR);
  AddText('Kistat', ADaten.Kistat);
  AddText('Hausname', ADaten.Hausname);
  AddText('Rufname', ADaten.Rufname);
  AddText('Kommentar', ADaten.Kommentar);
end;

function FindPersonValue(const AValues: array of TPersonFieldValue;
  const AName: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(AValues) do
    if SameText(AValues[I].Name, AName) then Exit(I);
  Result := -1;
end;

procedure InsertPersonRow(AQuery: TSQLQuery; const ATableName: string;
  const ASchemaFieldNames: TStrings;
  const AValues: array of TPersonFieldValue);
var
  Columns, Parameters: string;
  Included: array of Integer;
  I, ValueIndex: Integer;
  FieldName: string;
begin
  Included := nil;
  SetLength(Included, 0);
  Columns := '';
  Parameters := '';
  for I := 0 to ASchemaFieldNames.Count - 1 do
  begin
    FieldName := ASchemaFieldNames[I];
    if SameText(FieldName, 'Bild') then Continue;
    ValueIndex := FindPersonValue(AValues, FieldName);
    if ValueIndex < 0 then Continue;
    if Columns <> '' then Columns := Columns + ', ';
    Columns := Columns + FieldName;
    if Parameters <> '' then Parameters := Parameters + ', ';
    Parameters := Parameters + ':' + FieldName;
    SetLength(Included, Length(Included) + 1);
    Included[High(Included)] := ValueIndex;
  end;
  if Pos('Nummer', Columns) = 0 then
    raise EPersonDraftWrite.Create(
      'Die Personentabelle enthält kein Feld Nummer.');
  if (Pos('Name', Columns) = 0) and (Pos('Vornamen', Columns) = 0) then
    raise EPersonDraftWrite.Create(
      'Die Personentabelle enthält weder Name noch Vornamen.');
  AQuery.SQL.Text := 'INSERT INTO ' + ATableName + ' (' + Columns +
    ') VALUES (' + Parameters + ')';
  for I := 0 to High(Included) do
  begin
    ValueIndex := Included[I];
    if AValues[ValueIndex].IsInteger then
      AQuery.ParamByName(AValues[ValueIndex].Name).AsInteger :=
        AValues[ValueIndex].IntValue
    else
      AQuery.ParamByName(AValues[ValueIndex].Name).AsUnicodeString :=
        UTF8Decode(AValues[ValueIndex].TextValue);
  end;
  AQuery.ExecSQL;
  if AQuery.RowsAffected <> 1 then
    raise EPersonDraftWrite.Create(
      'Die neue Person konnte nicht eindeutig angelegt werden.');
end;

procedure InsertMarriageRow(AQuery: TSQLQuery; const ATableName: string;
  AOwner, APartner: Integer);
var
  Columns, Parameters: string;
  I: Integer;
begin
  Columns := 'Nummer, Epnum';
  Parameters := ':Nummer, :Epnum';
  for I := Low(MarriageDetailNames) to High(MarriageDetailNames) do
  begin
    Columns := Columns + ', ' + MarriageDetailNames[I];
    Parameters := Parameters + ', :' + MarriageDetailNames[I];
  end;
  AQuery.SQL.Text := 'INSERT INTO ' + ATableName + ' (' + Columns +
    ') VALUES (' + Parameters + ')';
  AQuery.ParamByName('Nummer').AsInteger := AOwner;
  AQuery.ParamByName('Epnum').AsInteger := APartner;
  for I := Low(MarriageDetailNames) to High(MarriageDetailNames) do
    if MarriageDetailNames[I] = 'Verbind' then
      AQuery.ParamByName(MarriageDetailNames[I]).AsUnicodeString :=
        UTF8Decode(MarriageVerbindung)
    else
      AQuery.ParamByName(MarriageDetailNames[I]).AsUnicodeString := '';
  AQuery.ExecSQL;
  if AQuery.RowsAffected <> 1 then
    raise EPersonDraftWrite.Create(
      'Die Partnerverbindung konnte nicht eindeutig angelegt werden.');
end;

procedure EnsureMarriageSchema(AQuery: TSQLQuery; const ATableName: string);
var
  I: Integer;
begin
  AQuery.SQL.Text := 'SELECT * FROM ' + ATableName;
  AQuery.Open;
  try
    if (AQuery.FindField('Nummer') = nil) or
       (AQuery.FindField('Epnum') = nil) or
       (AQuery.FindField('Verbind') = nil) then
      raise EPersonDraftWrite.Create(
        'Die Beziehungstabelle enthält nicht die erwarteten Felder.');
    for I := Low(MarriageDetailNames) to High(MarriageDetailNames) do
      if AQuery.FindField(MarriageDetailNames[I]) = nil then
        raise EPersonDraftWrite.CreateFmt(
          'Die Beziehungstabelle enthält das Feld %s nicht.',
          [MarriageDetailNames[I]]);
  finally
    AQuery.Close;
  end;
end;

procedure RollbackQuietly(ATransaction: TSQLTransaction);
begin
  try
    if (ATransaction <> nil) and ATransaction.Active then
      ATransaction.Rollback;
  except
    on E: Exception do ;
  end;
end;

function CommitPersonDraftSplit(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName, AReservationTableName: string;
  ABezugspersonNummer: LongInt; ABeziehung: TNeuePersonBeziehung;
  const ADaten: TPersonenEntwurfDaten; ANewNumber: Integer;
  const ASchemaFieldNames: TStrings; AHasReservedNumber,
  AMustUpdateCurrent: Boolean; const AUpdateField: string;
  ACurrentVater, ACurrentMutter: Integer): LongInt;
var
  Transaction: TSQLTransaction;
  Query, UpdateQuery: TSQLQuery;
  Values: TPersonFieldValues;
  ReservationDeleted: Boolean;

  procedure CompensatePerson;
  var
    CompTransaction: TSQLTransaction;
    CompQuery: TSQLQuery;
    OldValue: Integer;
  begin
    CompTransaction := TSQLTransaction.Create(nil);
    CompQuery := TSQLQuery.Create(nil);
    try
      CompTransaction.Options := [stoExplicitStart];
      CompTransaction.SQLConnection := AConnection;
      CompQuery.SQLConnection := AConnection;
      CompQuery.SQLTransaction := CompTransaction;
      CompQuery.ReadOnly := False;
      CompTransaction.StartTransaction;
      try
        CompQuery.SQL.Text := 'DELETE FROM ' + APersonTableName +
          ' WHERE Nummer = :nummer';
        CompQuery.ParamByName('nummer').AsInteger := ANewNumber;
        CompQuery.ExecSQL;
        if AMustUpdateCurrent then
        begin
          if SameText(AUpdateField, 'Vater') then
            OldValue := ACurrentVater
          else
            OldValue := ACurrentMutter;
          CompQuery.SQL.Text := 'UPDATE ' + APersonTableName + ' SET ' +
            AUpdateField + ' = :alt WHERE Nummer = :bezug';
          CompQuery.ParamByName('alt').AsInteger := OldValue;
          CompQuery.ParamByName('bezug').AsInteger := ABezugspersonNummer;
          CompQuery.ExecSQL;
          if CompQuery.RowsAffected <> 1 then
            raise EPersonDraftConflict.Create(
              'Die Bezugsperson konnte nicht zurueckgesetzt werden.');
        end;
        CompTransaction.Commit;
      except
        RollbackQuietly(CompTransaction);
        raise;
      end;
    finally
      CompQuery.Free;
      CompTransaction.Free;
    end;
  end;

  procedure RestoreReservation;
  var
    ResTransaction: TSQLTransaction;
    ResQuery: TSQLQuery;
  begin
    if not ReservationDeleted then Exit;
    ResTransaction := TSQLTransaction.Create(nil);
    ResQuery := TSQLQuery.Create(nil);
    try
      ResTransaction.Options := [stoExplicitStart];
      ResTransaction.SQLConnection := AConnection;
      ResQuery.SQLConnection := AConnection;
      ResQuery.SQLTransaction := ResTransaction;
      ResQuery.ReadOnly := False;
      ResTransaction.StartTransaction;
      try
        ResQuery.SQL.Text := 'INSERT INTO ' + AReservationTableName +
          ' (Num) VALUES (:nummer)';
        ResQuery.ParamByName('nummer').AsInteger := ANewNumber;
        ResQuery.ExecSQL;
        if ResQuery.RowsAffected <> 1 then
          raise EPersonDraftWrite.Create(
            'Die Reservierung konnte nicht wiederhergestellt werden.');
        ResTransaction.Commit;
      except
        RollbackQuietly(ResTransaction);
        raise;
      end;
    finally
      ResQuery.Free;
      ResTransaction.Free;
    end;
  end;

begin
  Result := ANewNumber;
  Values := CreatePersonValues(ADaten, ANewNumber);
  ReservationDeleted := False;

  { DBParadox veröffentlicht pro Transaktion genau eine Tabelle. Deshalb
    werden Person, Reservierung und Beziehung in getrennten Transaktionen
    geschrieben; Fehler in späteren Schritten werden durch Kompensation
    der bereits geschriebenen Schritte rueckgaengig gemacht. }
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
      InsertPersonRow(Query, APersonTableName, ASchemaFieldNames, Values);
      if AMustUpdateCurrent then
      begin
        Query.SQL.Text := 'UPDATE ' + APersonTableName + ' SET ' +
          AUpdateField + ' = :neue WHERE Nummer = :bezug';
        Query.ParamByName('neue').AsInteger := ANewNumber;
        Query.ParamByName('bezug').AsInteger := ABezugspersonNummer;
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EPersonDraftConflict.Create(
            'Die Bezugsperson konnte nicht eindeutig aktualisiert werden.');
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

  if AHasReservedNumber then
  begin
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    try
      try
        Transaction.Options := [stoExplicitStart];
        Transaction.SQLConnection := AConnection;
        Query.SQLConnection := AConnection;
        Query.SQLTransaction := Transaction;
        Query.ReadOnly := False;
        try
          Transaction.StartTransaction;
          Query.SQL.Text := 'DELETE FROM ' + AReservationTableName +
            ' WHERE Num = :nummer';
          Query.ParamByName('nummer').AsInteger := ANewNumber;
          Query.ExecSQL;
          Transaction.Commit;
          ReservationDeleted := True;
        except
          RollbackQuietly(Transaction);
          raise;
        end;
      except
        on E: Exception do
        begin
          try
            CompensatePerson;
          except
            on R: Exception do
              raise EPersonDraftWrite.CreateFmt(
                'Personenentwurf konnte nicht gespeichert werden (%s); ' +
                'Ruecksetzen ebenfalls fehlgeschlagen (%s).',
                [E.ClassName + ': ' + E.Message, R.ClassName + ': ' + R.Message]);
          end;
          raise;
        end;
      end;
    finally
      Query.Free;
      Transaction.Free;
    end;
  end;

  if ABeziehung in [npbPartnerMann, npbPartnerFrau, npbPartner] then
  begin
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    UpdateQuery := TSQLQuery.Create(nil);
    try
      try
        Transaction.Options := [stoExplicitStart];
        Transaction.SQLConnection := AConnection;
        Query.SQLConnection := AConnection;
        Query.SQLTransaction := Transaction;
        Query.ReadOnly := True;
        UpdateQuery.SQLConnection := AConnection;
        UpdateQuery.SQLTransaction := Transaction;
        UpdateQuery.ReadOnly := False;
        try
          Transaction.StartTransaction;
          EnsureMarriageSchema(Query, AMarriageTableName);
          if ABezugspersonNummer < ANewNumber then
          begin
            InsertMarriageRow(UpdateQuery, AMarriageTableName,
              ABezugspersonNummer, ANewNumber);
            InsertMarriageRow(UpdateQuery, AMarriageTableName,
              ANewNumber, ABezugspersonNummer);
          end
          else
          begin
            InsertMarriageRow(UpdateQuery, AMarriageTableName,
              ANewNumber, ABezugspersonNummer);
            InsertMarriageRow(UpdateQuery, AMarriageTableName,
              ABezugspersonNummer, ANewNumber);
          end;
          Transaction.Commit;
        except
          RollbackQuietly(Transaction);
          raise;
        end;
      except
        on E: Exception do
        begin
          try
            CompensatePerson;
            RestoreReservation;
          except
            on R: Exception do
              raise EPersonDraftWrite.CreateFmt(
                'Personenentwurf konnte nicht gespeichert werden (%s); ' +
                'Ruecksetzen ebenfalls fehlgeschlagen (%s).',
                [E.ClassName + ': ' + E.Message, R.ClassName + ': ' + R.Message]);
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
end;

function CommitPersonDraft(AConnection: TSQLConnection;
  const APersonTableName, AMarriageTableName, AReservationTableName: string;
  ABezugspersonNummer: LongInt; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht: string;
  AVaterNummer, AMutterNummer, APartnerNummer: Integer;
  const ADaten: TPersonenEntwurfDaten): LongInt;
var
  Transaction: TSQLTransaction;
  PersonQuery, PersonInsert, MarriageQuery, MarriageInsert,
    ReservationQuery: TSQLQuery;
  PersonTable, MarriageTable, ReservationTable, OriginalFailure: string;
  Data: TPersonenEntwurfDaten;
  Values: TPersonFieldValues;
  SchemaFieldNames: TStringList;
  ExistingNumbers: array of Integer;
  I: Integer;
  CurrentFound, CurrentDuplicate: Boolean;
  CurrentVater, CurrentMutter, MaxNumber, NewNumber: Integer;
  CurrentGeschlecht: string;
  Gender: string;
  Reserved, HasReservedNumber: Boolean;
  Partner: Integer;
  MustUpdateCurrent: Boolean;
  UpdateField: string;
begin
  if AConnection = nil then
    raise EPersonDraftWrite.Create('Die Datenbankverbindung fehlt.');
  if (AVaterNummer = AVaterNummer) and (AMutterNummer = AMutterNummer) then ;
  if (ABeziehung <> npbAllgemein) and (ABezugspersonNummer <= 0) then
    raise EPersonDraftWrite.Create('Die Bezugsperson ist ungültig.');
  PersonTable := CheckedTableName(APersonTableName, 'Der Personen-Tabellenname');
  if ABeziehung in [npbPartnerMann, npbPartnerFrau, npbPartner] then
    MarriageTable := CheckedTableName(AMarriageTableName,
      'Der Beziehungs-Tabellenname')
  else
    MarriageTable := '';
  if Trim(AReservationTableName) <> '' then
    ReservationTable := CheckedTableName(AReservationTableName,
      'Der Reservierungs-Tabellenname')
  else
    ReservationTable := '';

  Data := ADaten;
  ValidateText(Data.Name, 'Der Name');
  ValidateText(Data.Vornamen, 'Die Vornamen');
  ValidateText(Data.Geschlecht, 'Das Geschlecht');
  if (Trim(Data.Name) = '') and (Trim(Data.Vornamen) = '') then
    raise EPersonDraftWrite.Create('Bitte mindestens Name oder Vornamen eingeben.');

  Transaction := TSQLTransaction.Create(nil);
  PersonQuery := TSQLQuery.Create(nil);
  PersonInsert := TSQLQuery.Create(nil);
  MarriageQuery := TSQLQuery.Create(nil);
  MarriageInsert := TSQLQuery.Create(nil);
  ReservationQuery := TSQLQuery.Create(nil);
  SchemaFieldNames := TStringList.Create;
  try
    Transaction.Options := [stoExplicitStart];
    Transaction.SQLConnection := AConnection;
    PersonQuery.SQLConnection := AConnection;
    PersonQuery.SQLTransaction := Transaction;
    PersonQuery.ReadOnly := True;
    PersonInsert.SQLConnection := AConnection;
    PersonInsert.SQLTransaction := Transaction;
    PersonInsert.ReadOnly := False;
    MarriageQuery.SQLConnection := AConnection;
    MarriageQuery.SQLTransaction := Transaction;
    MarriageQuery.ReadOnly := True;
    MarriageInsert.SQLConnection := AConnection;
    MarriageInsert.SQLTransaction := Transaction;
    MarriageInsert.ReadOnly := False;
    ReservationQuery.SQLConnection := AConnection;
    ReservationQuery.SQLTransaction := Transaction;
    ReservationQuery.ReadOnly := False;
    try
      Transaction.StartTransaction;

      PersonQuery.SQL.Text := 'SELECT * FROM ' + PersonTable;
      PersonQuery.Open;
      if (PersonQuery.FindField('Nummer') = nil) or
         (PersonQuery.FindField('Vater') = nil) or
         (PersonQuery.FindField('Mutter') = nil) or
         (PersonQuery.FindField('Geschlecht') = nil) then
        raise EPersonDraftWrite.Create(
          'Die Personentabelle enthält nicht die erwarteten Felder.');
      CurrentFound := False;
      CurrentDuplicate := False;
      CurrentVater := 0;
      CurrentMutter := 0;
      CurrentGeschlecht := '';
      MaxNumber := 0;
      for I := 0 to PersonQuery.FieldCount - 1 do
        SchemaFieldNames.Add(PersonQuery.Fields[I].FieldName);
      ExistingNumbers := nil;
      SetLength(ExistingNumbers, 0);
      while not PersonQuery.EOF do
      begin
        if PersonQuery.FieldByName('Nummer').AsInteger > MaxNumber then
          MaxNumber := PersonQuery.FieldByName('Nummer').AsInteger;
        SetLength(ExistingNumbers, Length(ExistingNumbers) + 1);
        ExistingNumbers[High(ExistingNumbers)] :=
          PersonQuery.FieldByName('Nummer').AsInteger;
        if PersonQuery.FieldByName('Nummer').AsInteger = ABezugspersonNummer then
        begin
          if CurrentFound then
            CurrentDuplicate := True
          else
          begin
            CurrentFound := True;
            CurrentVater := PersonQuery.FieldByName('Vater').AsInteger;
            CurrentMutter := PersonQuery.FieldByName('Mutter').AsInteger;
            CurrentGeschlecht :=
              UpperCase(Trim(ReadFieldText(PersonQuery.FieldByName('Geschlecht'))));
          end;
        end;
        PersonQuery.Next;
      end;
      PersonQuery.Close;
      if CurrentGeschlecht = '' then
        CurrentGeschlecht := UpperCase(Trim(ABezugspersonGeschlecht));
      if ABeziehung <> npbAllgemein then
      begin
        if CurrentDuplicate then
          raise EPersonDraftConflict.Create(
            'Die Bezugsperson ist nicht eindeutig vorhanden.');
        if not CurrentFound then
          raise EPersonDraftConflict.Create(
            'Die Bezugsperson konnte beim Bestätigen nicht gefunden werden.');
      end;

      { Beziehungsregeln vor dem ersten Schreibschritt pruefen. }
      MustUpdateCurrent := False;
      UpdateField := '';
      Partner := APartnerNummer;
      case ABeziehung of
        npbAllgemein:
          begin
            Data.Vater := 0;
            Data.Mutter := 0;
          end;
        npbVater:
          begin
            if CurrentVater > 0 then
              raise EPersonDraftConflict.Create(
                'Die Elternstelle ist bereits belegt und wird nicht überschrieben.');
            MustUpdateCurrent := True;
            UpdateField := 'Vater';
          end;
        npbMutter:
          begin
            if CurrentMutter > 0 then
              raise EPersonDraftConflict.Create(
                'Die Elternstelle ist bereits belegt und wird nicht überschrieben.');
            MustUpdateCurrent := True;
            UpdateField := 'Mutter';
          end;
        npbGeschwister:
          begin
            if (CurrentVater <= 0) and (CurrentMutter <= 0) then
              raise EPersonDraftConflict.Create(
                'Ein Geschwisterentwurf braucht mindestens einen bekannten Elternteil.');
            Data.Vater := CurrentVater;
            Data.Mutter := CurrentMutter;
          end;
        npbKind:
          begin
            Gender := CurrentGeschlecht;
            if (Gender <> 'M') and (Gender <> 'W') and (Gender <> 'D') then
              raise EPersonDraftConflict.Create(
                'Für die Beziehung Kind muss das Geschlecht der Bezugsperson bekannt sein.');
            if (Partner > 0) and (Partner = ABezugspersonNummer) then
              raise EPersonDraftWrite.Create(
                'Die Bezugsperson kann nicht zugleich Partner des Kindes sein.');
            if Partner > 0 then
            begin
              Reserved := False;
              for I := 0 to High(ExistingNumbers) do
                if ExistingNumbers[I] = Partner then
                begin
                  Reserved := True;
                  Break;
                end;
              if not Reserved then
                raise EPersonDraftConflict.Create(
                  'Der zweite Elternteil konnte nicht gefunden werden.');
            end;
            if Gender = 'M' then
            begin
              Data.Vater := ABezugspersonNummer;
              Data.Mutter := Partner;
            end
            else
            begin
              Data.Mutter := ABezugspersonNummer;
              Data.Vater := Partner;
            end;
          end;
        npbPartnerMann, npbPartnerFrau, npbPartner:
          begin
            if MarriageTable = '' then
              raise EPersonDraftWrite.Create('Der Beziehungs-Tabellenname fehlt.');
          end;
      end;

      { Freie Nummer erst jetzt, innerhalb der Transaktion, bestimmen. }
      NewNumber := 0;
      HasReservedNumber := False;
      if ReservationTable <> '' then
      begin
        ReservationQuery.SQL.Text := 'SELECT * FROM ' + ReservationTable;
        ReservationQuery.Open;
        try
          if ReservationQuery.FindField('Num') = nil then
            raise EPersonDraftWrite.Create(
              'Die Reservierungstabelle enthält kein Feld Num.');
          ReservationQuery.First;
          while not ReservationQuery.EOF do
          begin
            if ReservationQuery.FieldByName('Num').AsInteger > 0 then
            begin
              NewNumber := ReservationQuery.FieldByName('Num').AsInteger;
              HasReservedNumber := True;
              Break;
            end;
            ReservationQuery.Next;
          end;
        finally
          ReservationQuery.Close;
        end;
      end;
      if NewNumber <= 0 then
      begin
        if MaxNumber < 0 then NewNumber := 1 else NewNumber := MaxNumber + 1;
      end;
      while True do
      begin
        Reserved := False;
        for I := 0 to High(ExistingNumbers) do
          if ExistingNumbers[I] = NewNumber then
          begin
            Reserved := True;
            Break;
          end;
        if not Reserved then Break;
        Inc(NewNumber);
      end;
      if NewNumber <= 0 then
        raise EPersonDraftWrite.Create('Es konnte keine freie Personennummer ermittelt werden.');

      if AConnection is TDBParadoxConnection then
      begin
        Transaction.Rollback;
        Result := CommitPersonDraftSplit(AConnection, PersonTable,
          MarriageTable, ReservationTable, ABezugspersonNummer, ABeziehung,
          Data, NewNumber, SchemaFieldNames, HasReservedNumber,
          MustUpdateCurrent, UpdateField, CurrentVater, CurrentMutter);
        Exit;
      end;

      if HasReservedNumber then
      begin
        { Die tatsaechlich verwendete Reservierungszeile entfernen; eine
          eventuell vorhandene andere Zeile bleibt unangetastet. }
        ReservationQuery.SQL.Text := 'DELETE FROM ' + ReservationTable +
          ' WHERE Num = :nummer';
        ReservationQuery.ParamByName('nummer').AsInteger := NewNumber;
        ReservationQuery.ExecSQL;
      end;

      Values := CreatePersonValues(Data, NewNumber);
      InsertPersonRow(PersonInsert, PersonTable, SchemaFieldNames, Values);

      if MustUpdateCurrent then
      begin
        PersonInsert.SQL.Text := 'UPDATE ' + PersonTable + ' SET ' +
          UpdateField + ' = :neue WHERE Nummer = :bezug';
        PersonInsert.ParamByName('neue').AsInteger := NewNumber;
        PersonInsert.ParamByName('bezug').AsInteger := ABezugspersonNummer;
        PersonInsert.ExecSQL;
        if PersonInsert.RowsAffected <> 1 then
          raise EPersonDraftConflict.Create(
            'Die Bezugsperson konnte nicht eindeutig aktualisiert werden.');
      end;

      if ABeziehung in [npbPartnerMann, npbPartnerFrau, npbPartner] then
      begin
        EnsureMarriageSchema(MarriageQuery, MarriageTable);
        { Der Datensatz mit der kleineren Personennummer ist der Hauptsatz;
          der Ruecksatz wird fuer Legacy-/Kompatibilitaetszwecke mitgeschrieben. }
        if ABezugspersonNummer < NewNumber then
        begin
          InsertMarriageRow(MarriageInsert, MarriageTable,
            ABezugspersonNummer, NewNumber);
          InsertMarriageRow(MarriageInsert, MarriageTable,
            NewNumber, ABezugspersonNummer);
        end
        else
        begin
          InsertMarriageRow(MarriageInsert, MarriageTable,
            NewNumber, ABezugspersonNummer);
          InsertMarriageRow(MarriageInsert, MarriageTable,
            ABezugspersonNummer, NewNumber);
        end;
      end;

      Transaction.Commit;
      Result := NewNumber;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if PersonQuery.Active then PersonQuery.Close;
          if MarriageQuery.Active then MarriageQuery.Close;
          if ReservationQuery.Active then ReservationQuery.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EPersonDraftWrite.CreateFmt(
              'Personenentwurf konnte nicht gespeichert werden (%s); ' +
              'Rücksetzen ebenfalls fehlgeschlagen (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    SchemaFieldNames.Free;
    ReservationQuery.Free;
    MarriageInsert.Free;
    MarriageQuery.Free;
    PersonInsert.Free;
    PersonQuery.Free;
    Transaction.Free;
  end;
end;

end.
