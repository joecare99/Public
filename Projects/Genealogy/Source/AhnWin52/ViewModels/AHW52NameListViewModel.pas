unit AHW52NameListViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses Classes, AHW52NameListContracts, AHW52ChangeEvents;

type
  IAHW52NameListViewModel = interface
    ['{F2B56315-957C-43E3-9A69-A8BAEA280180}']
    procedure Refresh;
    function Names: TAHW52Names;
    procedure SelectName(const AName: string);
    function SelectedName: string;
    function CanRename: Boolean;
    procedure RenameSelected(const ANewName: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

function CreateAHW52NameListViewModel(
  const ARepository: IAHW52NameListRepository): IAHW52NameListViewModel;

implementation

uses SysUtils;

type
  TNameListViewModel = class(TInterfacedObject, IAHW52NameListViewModel)
  private
    FRepository: IAHW52NameListRepository;
    FNames: TAHW52Names;
    FSelectedName: string;
    FChanges: TAHW52ChangeEvents;
    procedure RepositoryChanged(Sender: TObject);
  public
    constructor Create(const ARepository: IAHW52NameListRepository);
    destructor Destroy; override;
    procedure Refresh;
    function Names: TAHW52Names;
    procedure SelectName(const AName: string);
    function SelectedName: string;
    function CanRename: Boolean;
    procedure RenameSelected(const ANewName: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

constructor TNameListViewModel.Create(const ARepository: IAHW52NameListRepository);
begin
  inherited Create;
  if ARepository = nil then raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
  FChanges := TAHW52ChangeEvents.Create;
  FRepository.SubscribeChanged(@RepositoryChanged);
end;

destructor TNameListViewModel.Destroy;
begin
  if FRepository <> nil then FRepository.UnsubscribeChanged(@RepositoryChanged);
  FChanges.Free;
  inherited Destroy;
end;

procedure TNameListViewModel.RepositoryChanged(Sender: TObject);
begin
  FChanges.Notify(Self);
end;

procedure TNameListViewModel.SubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Subscribe(AHandler);
end;

procedure TNameListViewModel.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Unsubscribe(AHandler);
end;

procedure TNameListViewModel.Refresh;
var Previous: string;
begin
  Previous := FSelectedName;
  FNames := nil;
  FSelectedName := '';
  FNames := FRepository.ReadNames;
  SelectName(Previous);
end;

function TNameListViewModel.Names: TAHW52Names;
begin
  Result := Copy(FNames, 0, Length(FNames));
end;

procedure TNameListViewModel.SelectName(const AName: string);
var I: Integer;
begin
  FSelectedName := '';
  if AName = '' then Exit;
  for I := 0 to High(FNames) do
    if FNames[I] = AName then
    begin
      FSelectedName := AName;
      Exit;
    end;
end;

function TNameListViewModel.SelectedName: string;
begin
  Result := FSelectedName;
end;

function TNameListViewModel.CanRename: Boolean;
begin
  Result := FRepository.CanRename;
end;

procedure TNameListViewModel.RenameSelected(const ANewName: string);
begin
  if FSelectedName = '' then
    raise EInvalidOperation.Create('Kein Name ausgewählt.');
  FRepository.RenameName(FSelectedName, ANewName);
end;

function CreateAHW52NameListViewModel(
  const ARepository: IAHW52NameListRepository): IAHW52NameListViewModel;
begin
  Result := TNameListViewModel.Create(ARepository);
end;

end.
