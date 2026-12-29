unit AHW52CredentialStore;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

const
  AHW52CredentialTarget = 'AhnWin52Backup/ParadoxDatabasePassword';
  AHW52SecretSchema = 'org.ahnwin52.Credentials';

type
  EAHW52CredentialStore = class(Exception);

  IAHW52CredentialStore = interface
    ['{F7A76FC0-E6AD-4C63-9CBF-DF65286F1B40}']
    procedure SavePassword(const Password: TBytes);
    function LoadPassword(out Password: TBytes): Boolean;
    procedure DeletePassword;
  end;

  TAHW52PasswordSetupResult = (psSaved, psEmpty, psMismatch);

procedure ClearCredentialBytes(var Bytes: TBytes);
function SaveConfirmedPassword(const Store: IAHW52CredentialStore;
  var Password, Confirmation: TBytes): TAHW52PasswordSetupResult;
function CreateAHW52CredentialStore: IAHW52CredentialStore;
{$IFDEF WINDOWS}
function CreateWindowsCredentialStore(
  const Target: UnicodeString): IAHW52CredentialStore;
{$ENDIF}
{$IFDEF LINUX}
function CreateSecretServiceCredentialStore(
  const Target: UTF8String): IAHW52CredentialStore;
{$ENDIF}

implementation

{$IFDEF WINDOWS}
uses
  Windows;
{$ENDIF}
{$IFDEF LINUX}
uses
  DynLibs;
{$ENDIF}

procedure ClearCredentialBytes(var Bytes: TBytes);
begin
  if Length(Bytes) > 0 then
    FillChar(Bytes[0], Length(Bytes), 0);
  Bytes := nil;
end;

procedure ValidatePassword(const Password: TBytes);
var
  Index: SizeInt;
begin
  if Length(Password) = 0 then
    raise EAHW52CredentialStore.Create('Das Kennwort darf nicht leer sein.');
  for Index := 0 to High(Password) do
    if Password[Index] = 0 then
      raise EAHW52CredentialStore.Create(
        'Das Kennwort darf kein Nullzeichen enthalten.');
end;

function SaveConfirmedPassword(const Store: IAHW52CredentialStore;
  var Password, Confirmation: TBytes): TAHW52PasswordSetupResult;
var
  Index: SizeInt;
  Difference: Byte;
begin
  try
    if Length(Password) = 0 then
      Exit(psEmpty);
    if Length(Password) <> Length(Confirmation) then
      Exit(psMismatch);
    Difference := 0;
    for Index := 0 to High(Password) do
      Difference := Difference or (Password[Index] xor Confirmation[Index]);
    if Difference <> 0 then
      Exit(psMismatch);
    if Store = nil then
      raise EAHW52CredentialStore.Create(
        'Der System-Schluesselbund ist nicht verfuegbar.');
    Store.SavePassword(Password);
    Result := psSaved;
  finally
    ClearCredentialBytes(Password);
    ClearCredentialBytes(Confirmation);
  end;
end;

{$IFDEF WINDOWS}
const
  CredentialTypeGeneric = 1;
  CredentialPersistLocalMachine = 2;
  MaximumCredentialBlobSize = 5 * 512;
  ErrorCredentialNotFound = 1168;

type
  PCredentialW = ^TCredentialW;
  TCredentialW = record
    Flags: DWORD;
    CredentialType: DWORD;
    TargetName: PWideChar;
    Comment: PWideChar;
    LastWritten: TFileTime;
    CredentialBlobSize: DWORD;
    CredentialBlob: PByte;
    Persist: DWORD;
    AttributeCount: DWORD;
    Attributes: Pointer;
    TargetAlias: PWideChar;
    UserName: PWideChar;
  end;

  TWideBuffer = array of WideChar;

  TWindowsCredentialStore = class(TInterfacedObject, IAHW52CredentialStore)
  private
    FTarget: UnicodeString;
  public
    constructor Create(const Target: UnicodeString);
    procedure SavePassword(const Password: TBytes);
    function LoadPassword(out Password: TBytes): Boolean;
    procedure DeletePassword;
  end;

function CredWriteW(const Credential: TCredentialW; Flags: DWORD): BOOL;
  stdcall; external 'Advapi32.dll' name 'CredWriteW';
function CredReadW(TargetName: PWideChar; CredentialType, Flags: DWORD;
  out Credential: PCredentialW): BOOL;
  stdcall; external 'Advapi32.dll' name 'CredReadW';
function CredDeleteW(TargetName: PWideChar; CredentialType, Flags: DWORD): BOOL;
  stdcall; external 'Advapi32.dll' name 'CredDeleteW';
procedure CredFree(Buffer: Pointer);
  stdcall; external 'Advapi32.dll' name 'CredFree';

constructor TWindowsCredentialStore.Create(const Target: UnicodeString);
begin
  inherited Create;
  if Target = '' then
    raise EAHW52CredentialStore.Create('Der Credential-Name ist leer.');
  FTarget := Target;
end;

procedure TWindowsCredentialStore.SavePassword(const Password: TBytes);
var
  Credential: TCredentialW;
  WidePassword: TWideBuffer;
  WideCount: SizeUInt;
  ErrorCode: DWORD;
begin
  ValidatePassword(Password);
  WidePassword := nil;
  Credential := Default(TCredentialW);
  WideCount := UTF8ToUnicode(nil, 0, PChar(@Password[0]), Length(Password));
  if (WideCount <= 1) or
    ((WideCount - 1) * SizeOf(WideChar) > MaximumCredentialBlobSize) then
    raise EAHW52CredentialStore.Create(
      'Das Kennwort ueberschreitet die Groesse des Windows-Schluesselbunds.');
  SetLength(WidePassword, WideCount);
  try
    UTF8ToUnicode(@WidePassword[0], WideCount, PChar(@Password[0]),
      Length(Password));
    FillChar(Credential, SizeOf(Credential), 0);
    Credential.CredentialType := CredentialTypeGeneric;
    Credential.TargetName := PWideChar(FTarget);
    Credential.CredentialBlobSize := (WideCount - 1) * SizeOf(WideChar);
    Credential.CredentialBlob := PByte(@WidePassword[0]);
    Credential.Persist := CredentialPersistLocalMachine;
    if not CredWriteW(Credential, 0) then
    begin
      ErrorCode := GetLastError;
      raise EAHW52CredentialStore.CreateFmt(
        'Windows-Anmeldeinformationen konnten nicht gespeichert werden (%d).',
        [ErrorCode]);
    end;
  finally
    if Length(WidePassword) > 0 then
      FillChar(WidePassword[0], Length(WidePassword) * SizeOf(WideChar), 0);
  end;
end;

function TWindowsCredentialStore.LoadPassword(out Password: TBytes): Boolean;
var
  Credential: PCredentialW;
  ByteCount: SizeUInt;
  ErrorCode: DWORD;
begin
  Password := nil;
  Credential := nil;
  if not CredReadW(PWideChar(FTarget), CredentialTypeGeneric, 0, Credential) then
  begin
    ErrorCode := GetLastError;
    if ErrorCode = ErrorCredentialNotFound then
      Exit(False);
    raise EAHW52CredentialStore.CreateFmt(
      'Windows-Anmeldeinformationen konnten nicht gelesen werden (%d).',
      [ErrorCode]);
  end;
  try
    if (Credential^.CredentialBlobSize = 0) or
      (Credential^.CredentialBlobSize > MaximumCredentialBlobSize) or
      ((Credential^.CredentialBlobSize mod SizeOf(WideChar)) <> 0) or
      (Credential^.CredentialBlob = nil) then
      raise EAHW52CredentialStore.Create(
        'Das gespeicherte Windows-Kennwort hat ein ungueltiges Format.');
    ByteCount := UnicodeToUTF8(nil, 0, PWideChar(Credential^.CredentialBlob),
      Credential^.CredentialBlobSize div SizeOf(WideChar));
    SetLength(Password, ByteCount);
    UnicodeToUTF8(PChar(@Password[0]), ByteCount,
      PWideChar(Credential^.CredentialBlob),
      Credential^.CredentialBlobSize div SizeOf(WideChar));
    SetLength(Password, ByteCount - 1);
    try
      ValidatePassword(Password);
    except
      ClearCredentialBytes(Password);
      raise;
    end;
    Result := True;
  finally
    if (Credential^.CredentialBlob <> nil) and
      (Credential^.CredentialBlobSize <= MaximumCredentialBlobSize) then
      FillChar(Credential^.CredentialBlob^, Credential^.CredentialBlobSize, 0);
    CredFree(Credential);
  end;
end;

procedure TWindowsCredentialStore.DeletePassword;
var
  ErrorCode: DWORD;
begin
  if CredDeleteW(PWideChar(FTarget), CredentialTypeGeneric, 0) then
    Exit;
  ErrorCode := GetLastError;
  if ErrorCode <> ErrorCredentialNotFound then
    raise EAHW52CredentialStore.CreateFmt(
      'Windows-Anmeldeinformationen konnten nicht entfernt werden (%d).',
      [ErrorCode]);
end;

function CreateWindowsCredentialStore(
  const Target: UnicodeString): IAHW52CredentialStore;
begin
  Result := TWindowsCredentialStore.Create(Target);
end;
{$ENDIF}

{$IFDEF LINUX}
type
  TGHashTableNew = function(HashFunction, EqualFunction: Pointer): Pointer; cdecl;
  TGHashTableInsert = function(Table, Key, Value: Pointer): LongInt; cdecl;
  TGHashTableUnref = procedure(Table: Pointer); cdecl;
  TGErrorFree = procedure(Error: Pointer); cdecl;
  TSecretSchemaNew = function(Name: PChar; Flags: LongInt;
    Attributes: Pointer): Pointer; cdecl;
  TSecretSchemaUnref = procedure(Schema: Pointer); cdecl;
  TSecretStore = function(Schema, Attributes: Pointer; Collection, LabelText,
    Password: PChar; Cancellable: Pointer; Error: PPointer): LongInt; cdecl;
  TSecretLookup = function(Schema, Attributes, Cancellable: Pointer;
    Error: PPointer): PChar; cdecl;
  TSecretClear = function(Schema, Attributes, Cancellable: Pointer;
    Error: PPointer): LongInt; cdecl;
  TSecretPasswordFree = procedure(Password: PChar); cdecl;

  TSecretServiceCredentialStore = class(TInterfacedObject, IAHW52CredentialStore)
  private
    FTarget: UTF8String;
    FGLib, FSecret: TLibHandle;
    FHash, FEqual, FSchema: Pointer;
    FHashNew: TGHashTableNew;
    FHashInsert: TGHashTableInsert;
    FHashUnref: TGHashTableUnref;
    FErrorFree: TGErrorFree;
    FSchemaNew: TSecretSchemaNew;
    FSchemaUnref: TSecretSchemaUnref;
    FStore: TSecretStore;
    FLookup: TSecretLookup;
    FClear: TSecretClear;
    FPasswordFree: TSecretPasswordFree;
    function NewAttributes: Pointer;
  public
    constructor Create(const Target: UTF8String);
    destructor Destroy; override;
    procedure SavePassword(const Password: TBytes);
    function LoadPassword(out Password: TBytes): Boolean;
    procedure DeletePassword;
  end;

function RequireLibrarySymbol(LibraryHandle: TLibHandle;
  const Name: string): Pointer;
begin
  Result := GetProcedureAddress(LibraryHandle, Name);
  if Result = nil then
    raise EAHW52CredentialStore.Create(
      'Die Linux-Schluesselbundbibliothek ist nicht vollstaendig.');
end;

constructor TSecretServiceCredentialStore.Create(const Target: UTF8String);
var
  SchemaAttributes: Pointer;
begin
  inherited Create;
  if Target = '' then
    raise EAHW52CredentialStore.Create('Der Credential-Name ist leer.');
  FTarget := Target;
  FGLib := LoadLibrary('libglib-2.0.so.0');
  FSecret := LoadLibrary('libsecret-1.so.0');
  if (FGLib = NilHandle) or (FSecret = NilHandle) then
    raise EAHW52CredentialStore.Create(
      'libsecret und ein Linux-Secret-Service-Schluesselbund werden benoetigt.');
  FHash := RequireLibrarySymbol(FGLib, 'g_str_hash');
  FEqual := RequireLibrarySymbol(FGLib, 'g_str_equal');
  FHashNew := TGHashTableNew(RequireLibrarySymbol(FGLib, 'g_hash_table_new'));
  FHashInsert := TGHashTableInsert(RequireLibrarySymbol(FGLib,
    'g_hash_table_insert'));
  FHashUnref := TGHashTableUnref(RequireLibrarySymbol(FGLib,
    'g_hash_table_unref'));
  FErrorFree := TGErrorFree(RequireLibrarySymbol(FGLib, 'g_error_free'));
  FSchemaNew := TSecretSchemaNew(RequireLibrarySymbol(FSecret,
    'secret_schema_newv'));
  FSchemaUnref := TSecretSchemaUnref(RequireLibrarySymbol(FSecret,
    'secret_schema_unref'));
  FStore := TSecretStore(RequireLibrarySymbol(FSecret,
    'secret_password_storev_sync'));
  FLookup := TSecretLookup(RequireLibrarySymbol(FSecret,
    'secret_password_lookupv_sync'));
  FClear := TSecretClear(RequireLibrarySymbol(FSecret,
    'secret_password_clearv_sync'));
  FPasswordFree := TSecretPasswordFree(RequireLibrarySymbol(FSecret,
    'secret_password_free'));
  SchemaAttributes := FHashNew(FHash, FEqual);
  if SchemaAttributes = nil then
    raise EAHW52CredentialStore.Create(
      'Der Linux-Schluesselbund konnte nicht initialisiert werden.');
  try
    FHashInsert(SchemaAttributes, PChar('target'), nil);
    FSchema := FSchemaNew(PChar(AHW52SecretSchema), 0, SchemaAttributes);
    if FSchema = nil then
      raise EAHW52CredentialStore.Create(
        'Das Linux-Schluesselbundschema konnte nicht erstellt werden.');
  finally
    FHashUnref(SchemaAttributes);
  end;
end;

destructor TSecretServiceCredentialStore.Destroy;
begin
  if (FSchema <> nil) and Assigned(FSchemaUnref) then
    FSchemaUnref(FSchema);
  if FSecret <> NilHandle then
    UnloadLibrary(FSecret);
  if FGLib <> NilHandle then
    UnloadLibrary(FGLib);
  inherited Destroy;
end;

function TSecretServiceCredentialStore.NewAttributes: Pointer;
begin
  Result := FHashNew(FHash, FEqual);
  if Result = nil then
    raise EAHW52CredentialStore.Create(
      'Der Linux-Schluesselbund konnte nicht initialisiert werden.');
  FHashInsert(Result, PChar('target'), PChar(FTarget));
end;

procedure TSecretServiceCredentialStore.SavePassword(const Password: TBytes);
var
  Attributes, Error: Pointer;
  Buffer: TBytes;
  Saved: LongInt;
begin
  ValidatePassword(Password);
  Buffer := nil;
  Attributes := NewAttributes;
  Error := nil;
  try
    SetLength(Buffer, Length(Password) + 1);
    Move(Password[0], Buffer[0], Length(Password));
    Buffer[High(Buffer)] := 0;
    Saved := FStore(FSchema, Attributes, nil, 'AhnWin52 Paradox',
      PChar(@Buffer[0]), nil, @Error);
    if (Saved = 0) or (Error <> nil) then
      raise EAHW52CredentialStore.Create(
        'Der Linux-Schluesselbund ist nicht verfuegbar oder gesperrt.');
  finally
    ClearCredentialBytes(Buffer);
    if Error <> nil then
      FErrorFree(Error);
    FHashUnref(Attributes);
  end;
end;

function TSecretServiceCredentialStore.LoadPassword(
  out Password: TBytes): Boolean;
var
  Attributes, Error: Pointer;
  Secret: PChar;
  Count: SizeInt;
begin
  Password := nil;
  Attributes := NewAttributes;
  Error := nil;
  Secret := nil;
  try
    Secret := FLookup(FSchema, Attributes, nil, @Error);
    if Error <> nil then
      raise EAHW52CredentialStore.Create(
        'Der Linux-Schluesselbund ist nicht verfuegbar oder gesperrt.');
    if Secret = nil then
      Exit(False);
    Count := StrLen(Secret);
    SetLength(Password, Count);
    if Count > 0 then
      Move(Secret^, Password[0], Count);
    try
      ValidatePassword(Password);
    except
      ClearCredentialBytes(Password);
      raise;
    end;
    Result := True;
  finally
    if Secret <> nil then
      FPasswordFree(Secret);
    if Error <> nil then
      FErrorFree(Error);
    FHashUnref(Attributes);
  end;
end;

procedure TSecretServiceCredentialStore.DeletePassword;
var
  Attributes, Error: Pointer;
begin
  Attributes := NewAttributes;
  Error := nil;
  try
    FClear(FSchema, Attributes, nil, @Error);
    if Error <> nil then
      raise EAHW52CredentialStore.Create(
        'Der Linux-Schluesselbund ist nicht verfuegbar oder gesperrt.');
  finally
    if Error <> nil then
      FErrorFree(Error);
    FHashUnref(Attributes);
  end;
end;

function CreateSecretServiceCredentialStore(
  const Target: UTF8String): IAHW52CredentialStore;
begin
  Result := TSecretServiceCredentialStore.Create(Target);
end;
{$ENDIF}

function CreateAHW52CredentialStore: IAHW52CredentialStore;
begin
  {$IFDEF WINDOWS}
  Result := CreateWindowsCredentialStore(AHW52CredentialTarget);
  {$ELSE}
  {$IFDEF LINUX}
  Result := CreateSecretServiceCredentialStore(AHW52CredentialTarget);
  {$ELSE}
  raise EAHW52CredentialStore.Create(
    'Auf dieser Plattform ist kein sicherer Schluesselbund konfiguriert.');
  {$ENDIF}
  {$ENDIF}
end;

end.
