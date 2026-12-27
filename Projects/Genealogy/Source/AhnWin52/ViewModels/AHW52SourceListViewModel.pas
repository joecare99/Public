unit AHW52SourceListViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52SourceListContracts;

type
  IAHW52SourceListViewModel = interface
    ['{574C8B32-481D-47B6-AEB5-A75B2FD48815}']
    procedure Refresh;
    function Titles: TAHW52SourceTitles;
    procedure SelectTitle(const ATitle: string);
    function SelectedTitle: string;
  end;

function CreateAHW52SourceListViewModel(
  const ARepository: IAHW52SourceListRepository): IAHW52SourceListViewModel;

implementation

uses
  SysUtils;

type
  TAHW52SourceListViewModel = class(TInterfacedObject, IAHW52SourceListViewModel)
  private
    FRepository: IAHW52SourceListRepository;
    FTitles: TAHW52SourceTitles;
    FSelectedTitle: string;
  public
    constructor Create(const ARepository: IAHW52SourceListRepository);
    procedure Refresh;
    function Titles: TAHW52SourceTitles;
    procedure SelectTitle(const ATitle: string);
    function SelectedTitle: string;
  end;

constructor TAHW52SourceListViewModel.Create(
  const ARepository: IAHW52SourceListRepository);
begin
  inherited Create;
  if ARepository = nil then
    raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
end;

procedure TAHW52SourceListViewModel.Refresh;
var
  PreviousSelection: string;
begin
  PreviousSelection := FSelectedTitle;
  FTitles := nil;
  FSelectedTitle := '';
  FTitles := FRepository.ReadSourceTitles;
  SelectTitle(PreviousSelection);
end;

function TAHW52SourceListViewModel.Titles: TAHW52SourceTitles;
begin
  Result := Copy(FTitles, 0, Length(FTitles));
end;

procedure TAHW52SourceListViewModel.SelectTitle(const ATitle: string);
var
  I: Integer;
begin
  FSelectedTitle := '';
  if ATitle = '' then Exit;
  for I := 0 to High(FTitles) do
    if FTitles[I] = ATitle then
    begin
      FSelectedTitle := FTitles[I];
      Exit;
    end;
end;

function TAHW52SourceListViewModel.SelectedTitle: string;
begin
  Result := FSelectedTitle;
end;

function CreateAHW52SourceListViewModel(
  const ARepository: IAHW52SourceListRepository): IAHW52SourceListViewModel;
begin
  Result := TAHW52SourceListViewModel.Create(ARepository);
end;

end.
