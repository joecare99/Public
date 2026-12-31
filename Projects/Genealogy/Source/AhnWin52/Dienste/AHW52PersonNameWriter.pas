unit AHW52PersonNameWriter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, ConfiguredTenantSession;

type
  EPersonNameWrite = class(Exception);
  EPersonNameConflict = class(EPersonNameWrite);

  IAHW52PersonNameWriter = interface
    ['{1D994E42-5839-4EE5-B0EB-59AA86EE3347}']
    function IsForSession(const ASession: IConfiguredTenantSession): Boolean;
    procedure Save(ANumber: LongInt; const AExpectedName, AExpectedGiven,
      AName, AGiven: string);
  end;

function CreatePersonNameWriter(
  const ASession: IConfiguredTenantSession): IAHW52PersonNameWriter;

implementation

uses
  DB, SQLDB, LazUTF8, DBParadoxConnection, DBParadoxComparator,
  DBParadoxIntl850Comparator, DBParadoxIntlDriversComparator,
  DBParadoxDBWinUS0Comparator, DBParadoxAsciiComparator,
  AHNDatenmodul;

type
  TPersonNameWriter = class(TInterfacedObject, IAHW52PersonNameWriter)
  private
    FSession: IConfiguredTenantSession;
  public
    constructor Create(const ASession: IConfiguredTenantSession);
    function IsForSession(const ASession: IConfiguredTenantSession): Boolean;
    procedure Save(ANumber: LongInt; const AExpectedName, AExpectedGiven,
      AName, AGiven: string);
  end;

constructor TPersonNameWriter.Create(const ASession: IConfiguredTenantSession);
begin
  inherited Create;
  if ASession = nil then
    raise EArgumentNilException.Create('ASession');
  FSession := ASession;
end;

function TPersonNameWriter.IsForSession(
  const ASession: IConfiguredTenantSession): Boolean;
begin
  Result := (ASession <> nil) and (FSession = ASession);
end;

function CheckedTableName(const AName: string): string;
var
  I: SizeInt;
begin
  if AName = '' then
    raise EPersonNameWrite.Create('Der Personen-Tabellenname fehlt.');
  for I := 1 to Length(AName) do
    if not (AName[I] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) then
      raise EPersonNameWrite.Create('Der Personen-Tabellenname ist ungültig.');
  Result := AName;
end;

procedure ValidateText(const AValue: string);
begin
  if (Pos(#0, AValue) <> 0) or
    ((AValue <> '') and
    (FindInvalidUTF8Codepoint(PChar(AValue), Length(AValue)) <> -1)) then
    raise EPersonNameWrite.Create('Der Name enthält ungültige Zeichen.');
end;

function ReadText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EPersonNameWrite.Create('Das Personenfeld ist kein Textfeld.');
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EPersonNameWrite.Create('Die Zeichenkodierung ist nicht verfügbar.');
end;

procedure TPersonNameWriter.Save(ANumber: LongInt;
  const AExpectedName, AExpectedGiven, AName, AGiven: string);
var
  Module: TDataModule2;
  Directory, TableName, OriginalFailure: string;
  Connection: TDBParadoxConnection;
  Comparators: TDBParadoxComparatorFactory;
  Transaction: TSQLTransaction;
  UpdateQuery, Lookup: TSQLQuery;
begin
  if ANumber <= 0 then
    raise EPersonNameWrite.Create('Die Personennummer ist ungültig.');
  ValidateText(AExpectedName);
  ValidateText(AExpectedGiven);
  ValidateText(AName);
  ValidateText(AGiven);
  Module := FSession.ActiveModule;
  Directory := FSession.ActiveDirectory;
  if (Module = nil) or (Directory = '') or not FSession.Capabilities.CanRead then
    raise EPersonNameWrite.Create('Der Mandant ist nicht mehr verfügbar.');
  TableName := CheckedTableName(Module.Table17.TableName);

  Connection := TDBParadoxConnection.Create(nil);
  Comparators := nil;
  Transaction := TSQLTransaction.Create(nil);
  UpdateQuery := TSQLQuery.Create(nil);
  Lookup := TSQLQuery.Create(nil);
  try
    Comparators := TDBParadoxComparatorFactory.Create;
    Comparators.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Comparators.RegisterComparatorForSortOrder('intl',
      TDBParadoxIntlComparator.Create);
    Comparators.RegisterComparatorForSortOrder('ANSIINTL',
      TDBParadoxAnsiIntlComparator.Create);
    Comparators.RegisterComparatorForSortOrder('DBWINUS0',
      TDBParadoxDBWinUS0Comparator.Create);
    Comparators.RegisterComparatorForSortOrder('ascii',
      TDBParadoxAsciiComparator.Create);
    Connection.SetSecondaryComparatorFactory(Comparators);
    Connection.DatabaseName := Directory;
    Connection.MemoReadCodePage := 850;
    Connection.StrictAlphaCodePageWrites := True;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    UpdateQuery.SQLConnection := Connection;
    UpdateQuery.SQLTransaction := Transaction;
    Lookup.SQLConnection := Connection;
    Lookup.SQLTransaction := Transaction;
    Lookup.ReadOnly := True;
    Connection.Connected := True;
    try
      Transaction.StartTransaction;
      UpdateQuery.SQL.Text := 'UPDATE ' + TableName +
        ' SET Name = :name, Vornamen = :given WHERE Nummer = :nummer';
      UpdateQuery.ParamByName('name').AsUnicodeString := UTF8Decode(AName);
      UpdateQuery.ParamByName('given').AsUnicodeString := UTF8Decode(AGiven);
      UpdateQuery.ParamByName('nummer').AsInteger := ANumber;
      UpdateQuery.Prepare;
      Lookup.SQL.Text := 'SELECT Nummer, Name, Vornamen FROM ' + TableName +
        ' WHERE Nummer = :nummer';
      Lookup.ParamByName('nummer').AsInteger := ANumber;
      Lookup.Open;
      if Lookup.IsEmpty or
        (ReadText(Lookup.FieldByName('Name')) <> AExpectedName) or
        (ReadText(Lookup.FieldByName('Vornamen')) <> AExpectedGiven) then
        raise EPersonNameConflict.Create(
          'Die Person wurde zwischenzeitlich geändert oder entfernt.');
      Lookup.Close;
      if (FSession.ActiveModule <> Module) or
        (FSession.ActiveDirectory <> Directory) then
        raise EPersonNameWrite.Create('Der Mandant ist nicht mehr verfügbar.');
      UpdateQuery.ExecSQL;
      if UpdateQuery.RowsAffected <> 1 then
        raise EPersonNameConflict.Create('Die Person konnte nicht eindeutig geändert werden.');
      Transaction.Commit;
    except
      on E: Exception do
      begin
        OriginalFailure := E.ClassName + ': ' + E.Message;
        try
          if Lookup.Active then Lookup.Close;
          if Transaction.Active then Transaction.Rollback;
        except
          on R: Exception do
            raise EPersonNameWrite.CreateFmt(
              'Personenänderung fehlgeschlagen (%s); Rücksetzen ebenfalls (%s).',
              [OriginalFailure, R.ClassName + ': ' + R.Message]);
        end;
        raise;
      end;
    end;
  finally
    Lookup.Free;
    UpdateQuery.Free;
    Transaction.Free;
    Connection.Free;
    Comparators.Free;
  end;
end;

function CreatePersonNameWriter(
  const ASession: IConfiguredTenantSession): IAHW52PersonNameWriter;
begin
  Result := TPersonNameWriter.Create(ASession);
end;

end.
