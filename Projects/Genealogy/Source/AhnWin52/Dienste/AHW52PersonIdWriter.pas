unit AHW52PersonIdWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SQLDB, GenealogyDataModuleAccess, AHNListenFortschrittVertrag;

{ Schreibt die Personen-IDs nach der uebergebenen Regel in einer eigenen
  Transaktion. Alle Zeilen werden gemeinsam aktualisiert oder bei einem
  Fehler gemeinsam zurueckgesetzt. }
procedure AktualisierePersonenIDs(AConnection: TSQLConnection;
  const APersonTableName: string; AAktion: TIDNummernAktion;
  AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);

implementation

uses
  SysUtils, DB, LazUTF8;

type
  TIDNummernLeser = class
  private
    FID: string;
    FNummer: string;
  public
    constructor Create(const AID, ANummer: string);
    function Lesen(AFeld: TIDNummernFeld): string;
  end;

  TIDPersonRow = record
    Nummer: Integer;
    ID: string;
  end;
  TIDPersonRows = array of TIDPersonRow;

constructor TIDNummernLeser.Create(const AID, ANummer: string);
begin
  inherited Create;
  FID := AID;
  FNummer := ANummer;
end;

function TIDNummernLeser.Lesen(AFeld: TIDNummernFeld): string;
begin
  case AFeld of
    idfID: Result := FID;
    idfNummer: Result := FNummer;
  else
    Result := '';
  end;
end;

function CheckedTableName(const AName: string): string;
var
  I: SizeInt;
begin
  if Trim(AName) = '' then
    raise EDataModuleWriteRequestInvalid.Create(
      'Der Personen-Tabellenname fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EDataModuleWriteRequestInvalid.Create(
        'Der Personen-Tabellenname ist ungültig.');
  Result := AName;
end;

function ReadFieldText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EDataModuleWriteUnavailable.CreateFmt(
      'Das Feld %s ist kein Textfeld.', [AField.FieldName]);
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EDataModuleWriteUnavailable.CreateFmt(
        'Die Zeichenkodierung des Feldes %s ist nicht verfügbar.',
        [AField.FieldName]);
end;

procedure ValidateID(const AValue: string; AFieldSize: Integer);
begin
  if Pos(#0, AValue) <> 0 then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die neue ID enthält ein Nullzeichen.');
  if (AValue <> '') and
     (FindInvalidUTF8Codepoint(PChar(AValue), Length(AValue)) <> -1) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die neue ID enthält ungültiges UTF-8.');
  if (AFieldSize > 0) and (UTF8Length(AValue) > AFieldSize) then
    raise EDataModuleWriteRequestInvalid.CreateFmt(
      'Die neue ID überschreitet die Feldlänge von %d Zeichen.',
      [AFieldSize]);
end;

procedure SortRowsByNumber(var ARows: TIDPersonRows);
var
  I, J: Integer;
  Temp: TIDPersonRow;
begin
  for I := 1 to High(ARows) do
  begin
    Temp := ARows[I];
    J := I - 1;
    while (J >= 0) and (ARows[J].Nummer > Temp.Nummer) do
    begin
      ARows[J + 1] := ARows[J];
      Dec(J);
    end;
    ARows[J + 1] := Temp;
  end;
end;

procedure AktualisierePersonenIDs(AConnection: TSQLConnection;
  const APersonTableName: string; AAktion: TIDNummernAktion;
  AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
var
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  TableName, OriginalFailure, NewID: string;
  Rows: TIDPersonRows;
  RowCount, FieldSize, I: Integer;
  NumberField, IDField: TField;
  Leser: TIDNummernLeser;
begin
  if AConnection = nil then
    raise EDataModuleWriteUnavailable.Create(
      'Die Datenbankverbindung fehlt.');
  if not AConnection.Connected then
    raise EDataModuleWriteUnavailable.Create(
      'Die Datenbankverbindung ist nicht geöffnet.');
  if not Assigned(ARegel) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Die ID-Nummernregel fehlt.');
  TableName := CheckedTableName(APersonTableName);

  Rows := nil;
  RowCount := 0;
  FieldSize := 0;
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
      Query.SQL.Text := 'SELECT Nummer, IDNR FROM ' + TableName;
      Query.Open;
      NumberField := Query.FindField('Nummer');
      IDField := Query.FindField('IDNR');
      if NumberField = nil then
        raise EDataModuleWriteUnavailable.Create(
          'Die Personentabelle enthält kein Feld Nummer.');
      if not (NumberField.DataType in [ftSmallint, ftInteger, ftWord,
        ftLargeint, ftAutoInc]) then
        raise EDataModuleWriteUnavailable.Create(
          'Das Personenfeld Nummer ist keine Ganzzahl.');
      if IDField = nil then
        raise EDataModuleWriteUnavailable.Create(
          'Die Personentabelle enthält kein Feld IDNR.');
      if not (IDField is TStringField) then
        raise EDataModuleWriteUnavailable.Create(
          'Das Personenfeld IDNR ist kein Textfeld.');
      FieldSize := IDField.Size;
      while not Query.EOF do
      begin
        if NumberField.IsNull then
          raise EDataModuleWriteUnavailable.Create(
            'Eine Person hat keine Nummer.');
        if RowCount = Length(Rows) then
          SetLength(Rows, RowCount * 2 + 16);
        Rows[RowCount].Nummer := NumberField.AsInteger;
        Rows[RowCount].ID := ReadFieldText(IDField);
        Inc(RowCount);
        Query.Next;
      end;
      Query.Close;
      SetLength(Rows, RowCount);
      SortRowsByNumber(Rows);

      Query.SQL.Text := 'UPDATE ' + TableName +
        ' SET IDNR = :idnr WHERE Nummer = :nummer';
      for I := 0 to RowCount - 1 do
      begin
        if Assigned(AFortschritt) then AFortschritt(I + 1);
        Leser := TIDNummernLeser.Create(Rows[I].ID,
          IntToStr(Rows[I].Nummer));
        try
          NewID := ARegel(AAktion, @Leser.Lesen);
        finally
          Leser.Free;
        end;
        ValidateID(NewID, FieldSize);
        Query.ParamByName('idnr').AsUnicodeString := UTF8Decode(NewID);
        Query.ParamByName('nummer').AsInteger := Rows[I].Nummer;
        Query.ExecSQL;
        if Query.RowsAffected <> 1 then
          raise EDataModuleWriteUnavailable.Create(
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
              'ID-Änderung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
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

end.
