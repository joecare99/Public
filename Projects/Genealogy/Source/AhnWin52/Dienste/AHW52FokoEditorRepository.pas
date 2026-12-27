unit AHW52FokoEditorRepository;

{$mode objfpc}{$H+}

interface

uses DB, BufDataset, ConfiguredTenantSession;

type
  IAHW52FokoEditorRepository = interface
    ['{73F1CD99-8BA6-4F86-8D74-86C0D51E5BA1}']
    { The caller owns the active, read-only dataset returned here. }
    function OpenRows: TBufDataset;
  end;

function CreateAHW52ConfiguredFokoEditorRepository(
  const ASession: IConfiguredTenantSession): IAHW52FokoEditorRepository;

implementation

uses
  Classes, SysUtils, GenealogyDataModule;

type
  TConfiguredFokoEditorRepository = class(TInterfacedObject,
    IAHW52FokoEditorRepository)
  private
    FSession: IConfiguredTenantSession;
    function ResolveFokoFile(const Directory: string): string;
  public
    constructor Create(const ASession: IConfiguredTenantSession);
    function OpenRows: TBufDataset;
  end;

constructor TConfiguredFokoEditorRepository.Create(
  const ASession: IConfiguredTenantSession);
begin
  inherited Create;
  if ASession = nil then raise EArgumentNilException.Create('ASession');
  FSession := ASession;
end;

function TConfiguredFokoEditorRepository.ResolveFokoFile(
  const Directory: string): string;
var
  Search: TSearchRec;
  SearchResult: Integer;
begin
  Result := '';
  SearchResult := FindFirst(IncludeTrailingPathDelimiter(Directory) + '*',
    faAnyFile, Search);
  if SearchResult <> 0 then
    raise EInOutError.CreateFmt(
      'Mandantenverzeichnis kann nicht gelesen werden ("%s", Fehler %d).',
      [Directory, SearchResult]);
  try
    repeat
      if ((Search.Attr and faDirectory) = 0) and
        SameText(Search.Name, 'FOKO.DBF') then
      begin
        Result := IncludeTrailingPathDelimiter(Directory) + Search.Name;
        Break;
      end;
      SearchResult := FindNext(Search);
    until SearchResult <> 0;
  finally
    FindClose(Search);
  end;
  if Result = '' then
    raise EFOpenError.CreateFmt('FOKO-Datei fehlt im Mandanten "%s".',
      [Directory]);
end;

function TConfiguredFokoEditorRepository.OpenRows: TBufDataset;
var
  Directory, FileName: string;
begin
  if (FSession.ActiveModule = nil) or not FSession.Capabilities.CanRead then
    raise EInvalidOperation.Create('Kein lesender Mandant verfügbar.');
  Directory := FSession.ActiveDirectory;
  if (Directory = '') or not DirectoryExists(Directory) then
    raise EInvalidOperation.Create('Kein lesender Mandant verfügbar.');
  FileName := ResolveFokoFile(Directory);
  Result := TGenealogyDataModule.OpenFokoReportData(FileName) as TBufDataset;
  if not Result.Active or not Result.ReadOnly then
  begin
    Result.Free;
    raise EDatabaseError.Create(
      'Die FOKO-Datei wurde nicht schreibgeschützt geöffnet.');
  end;
end;

function CreateAHW52ConfiguredFokoEditorRepository(
  const ASession: IConfiguredTenantSession): IAHW52FokoEditorRepository;
begin
  Result := TConfiguredFokoEditorRepository.Create(ASession);
end;

end.
