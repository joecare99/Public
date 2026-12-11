unit Unit18ExportWorkflow;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  SysUtils;

type
  EUnit18ExportArgumentError = class(Exception);
  EUnit18TextWriterClosed = class(Exception);

const
  Unit18ExportHeader = 'Nr.'#9'Name'#9'geb.am'#9'in'#9'gest.am'#9'in'#9 +
    'geh.am'#9'in'#9'den/die';

type
  TUnit18ExportRow = record
    Number: Integer;
    Name: string;
    BirthDay: string;
    BirthMonth: string;
    BirthYear: string;
    BirthPlace: string;
    DeathDay: string;
    DeathMonth: string;
    DeathYear: string;
    DeathPlace: string;
    HDay: string;
    HMonth: string;
    HYear: string;
    HPlace: string;
    HName: string;
  end;

  TUnit18ExportNormalizer = procedure(InputText: AnsiString;
    var OutputText: AnsiString);

  IUnit18ExportSource = interface
    ['{648101B3-399A-4473-8B45-E837C9BD2156}']
    procedure First;
    function EOF: Boolean;
    function CurrentRow: TUnit18ExportRow;
    procedure Next;
  end;

  IUnit18ExportSourceFactory = interface
    ['{ABF3AE7E-1A29-493E-A2A0-D252715389D0}']
    function CreateSource: IUnit18ExportSource;
  end;

  IUnit18TextWriter = interface
    ['{C3A8C26B-8706-4261-928B-D056A4963EEB}']
    procedure WriteLine(const LineText: string);
    procedure Close;
  end;

  IUnit18TextWriterFactory = interface
    ['{A7C1CD34-5E6D-4258-A20B-3373BAC90639}']
    function CreateWriter(const FileName: string): IUnit18TextWriter;
  end;

  IUnit18PublishWriter = interface
    ['{9478BA13-5442-4E42-BDAA-CB0A89431D80}']
    procedure Publish;
  end;

  TUnit18TextFileWriter = class(TInterfacedObject, IUnit18TextWriter)
  private
    FFile: TextFile;
    FIsOpen: Boolean;
  public
    constructor Create(const FileName: string);
    destructor Destroy; override;
    procedure WriteLine(const LineText: string);
    procedure Close;
  end;

  TUnit18TextFileWriterFactory = class(TInterfacedObject,
    IUnit18TextWriterFactory)
  public
    function CreateWriter(const FileName: string): IUnit18TextWriter;
  end;

function FormatUnit18ExportRow(const Row: TUnit18ExportRow;
  NormalizeDeathDate: TUnit18ExportNormalizer): string;
procedure WriteUnit18ExportFile(Source: IUnit18ExportSource;
  Writer: IUnit18TextWriter; NormalizeDeathDate: TUnit18ExportNormalizer);

implementation

uses
  Classes
  {$IFDEF MSWINDOWS}, Windows{$ENDIF}
  {$IFDEF UNIX}, BaseUnix{$ENDIF};

type
  TUnit18StagedTextFileWriter = class(TInterfacedObject, IUnit18TextWriter,
    IUnit18PublishWriter)
  private
    FDestination: string;
    FTemporary: string;
    FStream: THandleStream;
    FHandle: THandle;
  public
    constructor Create(const FileName: string);
    destructor Destroy; override;
    procedure WriteLine(const LineText: string);
    procedure Close;
    procedure Publish;
  end;

constructor TUnit18TextFileWriter.Create(const FileName: string);
begin
  inherited Create;
  AssignFile(FFile, FileName);
  Rewrite(FFile);
  FIsOpen := True;
end;

destructor TUnit18TextFileWriter.Destroy;
begin
  Close;
  inherited Destroy;
end;

procedure TUnit18TextFileWriter.WriteLine(const LineText: string);
begin
  if not FIsOpen then
    raise EUnit18TextWriterClosed.Create(
      'The export text file is not open.');
  Writeln(FFile, LineText);
end;

procedure TUnit18TextFileWriter.Close;
begin
  if FIsOpen then
  begin
    CloseFile(FFile);
    FIsOpen := False;
  end;
end;

function TUnit18TextFileWriterFactory.CreateWriter(
  const FileName: string): IUnit18TextWriter;
begin
  Result := TUnit18StagedTextFileWriter.Create(FileName);
end;

constructor TUnit18StagedTextFileWriter.Create(const FileName: string);
var
  Candidate: string;
  Id: TGUID;
  {$IFDEF MSWINDOWS}
  WideName: UnicodeString;
  {$ENDIF}
begin
  inherited Create;
  FHandle := THandle(-1);
  FDestination := ExpandFileName(FileName);
  if CreateGUID(Id) <> 0 then
    raise Exception.Create('Could not generate an export temporary file name.');
  Candidate := ExtractFilePath(FDestination) + '.aw18-' + GUIDToString(Id) + '.tmp';
  {$IFDEF MSWINDOWS}
  WideName := UTF8Decode(Candidate);
  FHandle := CreateFileW(PWideChar(WideName), GENERIC_WRITE, 0, nil,
    CREATE_NEW, FILE_ATTRIBUTE_NORMAL, 0);
  if FHandle = THandle(-1) then
    RaiseLastOSError;
  {$ELSE}
  {$IFDEF UNIX}
  FHandle := fpOpen(PChar(Candidate), O_WRONLY or O_CREAT or O_EXCL, &600);
  if FHandle = THandle(-1) then
    RaiseLastOSError;
  {$ELSE}
  raise Exception.Create('Staging exports is not supported on this platform.');
  {$ENDIF}
  {$ENDIF}
  FTemporary := Candidate;
  FStream := THandleStream.Create(FHandle);
end;

destructor TUnit18StagedTextFileWriter.Destroy;
{$IFDEF MSWINDOWS}
var
  WideName: UnicodeString;
{$ENDIF}
begin
  try
    Close;
  finally
    if FTemporary <> '' then
    begin
      {$IFDEF MSWINDOWS}
      WideName := UTF8Decode(FTemporary);
      DeleteFileW(PWideChar(WideName));
      {$ELSE}
      {$IFDEF UNIX}
      fpUnlink(PChar(FTemporary));
      {$ENDIF}
      {$ENDIF}
    end;
    inherited Destroy;
  end;
end;

procedure TUnit18StagedTextFileWriter.WriteLine(const LineText: string);
var
  Data: string;
begin
  if FStream = nil then
    raise EUnit18TextWriterClosed.Create('The export text file is not open.');
  Data := LineText + LineEnding;
  FStream.WriteBuffer(Data[1], Length(Data));
end;

procedure TUnit18StagedTextFileWriter.Close;
var
  Handle: THandle;
begin
  FreeAndNil(FStream);
  if FHandle = THandle(-1) then
    Exit;
  Handle := FHandle;
  FHandle := THandle(-1);
  {$IFDEF MSWINDOWS}
  if not CloseHandle(Handle) then
    RaiseLastOSError;
  {$ELSE}
  {$IFDEF UNIX}
  if fpClose(Handle) <> 0 then
    RaiseLastOSError;
  {$ENDIF}
  {$ENDIF}
end;

procedure TUnit18StagedTextFileWriter.Publish;
{$IFDEF MSWINDOWS}
var
  SourceName, DestinationName: UnicodeString;
{$ENDIF}
begin
  if FTemporary = '' then
    raise EUnit18TextWriterClosed.Create('The export has already been published.');
  Close;
  {$IFDEF MSWINDOWS}
  SourceName := UTF8Decode(FTemporary);
  DestinationName := UTF8Decode(FDestination);
  if not MoveFileExW(PWideChar(SourceName), PWideChar(DestinationName),
    MOVEFILE_REPLACE_EXISTING) then
    RaiseLastOSError;
  {$ELSE}
  {$IFDEF UNIX}
  if fpRename(PChar(FTemporary), PChar(FDestination)) <> 0 then
    RaiseLastOSError;
  {$ELSE}
  raise Exception.Create('Publishing exports is not supported on this platform.');
  {$ENDIF}
  {$ENDIF}
  FTemporary := '';
end;

function FormatUnit18ExportRow(const Row: TUnit18ExportRow;
  NormalizeDeathDate: TUnit18ExportNormalizer): string;
var
  NumberText: string;
  DeathDateText: AnsiString;
begin
  DeathDateText := '';
  if Row.Number = 0 then
    NumberText := Format('%5s', [' '])
  else
    NumberText := Format('%5s', [IntToStr(Row.Number)]);

  if not Assigned(NormalizeDeathDate) then
    raise EUnit18ExportArgumentError.Create(
      'NormalizeDeathDate must be assigned.');
  NormalizeDeathDate(Row.DeathDay + '.' + Row.DeathMonth + '.' +
    Row.DeathYear, DeathDateText);

  Result := NumberText + #9 + Row.Name + #9 + Row.BirthDay + '.' +
    Row.BirthMonth + '.' + Row.BirthYear + #9 + Row.BirthPlace + #9 +
    DeathDateText + #9 + Row.DeathPlace + #9 + Row.HDay + '.' +
    Row.HMonth + '.' + Row.HYear + #9 + Row.HPlace + #9 + Row.HName;
end;

procedure WriteUnit18ExportFile(Source: IUnit18ExportSource;
  Writer: IUnit18TextWriter; NormalizeDeathDate: TUnit18ExportNormalizer);
var
  Row: TUnit18ExportRow;
begin
  if Source = nil then
    raise EUnit18ExportArgumentError.Create('Source must not be nil.');
  if Writer = nil then
    raise EUnit18ExportArgumentError.Create('Writer must not be nil.');

  Source.First;
  Writer.WriteLine(Unit18ExportHeader);
  Writer.WriteLine(' ');
  while not Source.EOF do
  begin
    Row := Source.CurrentRow;
    Writer.WriteLine(FormatUnit18ExportRow(Row, NormalizeDeathDate));
    Source.Next;
  end;
end;

end.
