unit AHW52DerivedListContracts;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses Classes;

type
  TAHW52DerivedListKind = (dlSurname, dlProfession, dlHouseName);
  TAHW52DerivedListItems = array of string;

  IAHW52DerivedListRepository = interface
    ['{C450BF95-301D-4D45-9E74-CF1A1C93A1BB}']
    function ReadItems: TAHW52DerivedListItems;
    function CanRename: Boolean;
    procedure RenameItem(const AOldValue, ANewValue: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

  IAHW52DerivedListViewModel = interface
    ['{164EF83A-5AE8-445A-A3B9-0DA07114E1E2}']
    procedure Refresh;
    function Items: TAHW52DerivedListItems;
    procedure SelectItem(const AValue: string);
    function SelectedItem: string;
    function CanRename: Boolean;
    procedure RenameSelected(const ANewValue: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

function CreateAHW52DerivedListViewModel(
  const ARepository: IAHW52DerivedListRepository): IAHW52DerivedListViewModel;

implementation

uses SysUtils, AHW52ChangeEvents;

type
  TDerivedListViewModel = class(TInterfacedObject, IAHW52DerivedListViewModel)
  private
    FRepository: IAHW52DerivedListRepository;
    FItems: TAHW52DerivedListItems;
    FSelectedItem: string;
    FChanges: TAHW52ChangeEvents;
    procedure RepositoryChanged(Sender: TObject);
  public
    constructor Create(const ARepository: IAHW52DerivedListRepository);
    destructor Destroy; override;
    procedure Refresh;
    function Items: TAHW52DerivedListItems;
    procedure SelectItem(const AValue: string);
    function SelectedItem: string;
    function CanRename: Boolean;
    procedure RenameSelected(const ANewValue: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

constructor TDerivedListViewModel.Create(
  const ARepository: IAHW52DerivedListRepository);
begin
  inherited Create;
  if ARepository = nil then
    raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
  FChanges := TAHW52ChangeEvents.Create;
  FRepository.SubscribeChanged(@RepositoryChanged);
end;

destructor TDerivedListViewModel.Destroy;
begin
  FRepository.UnsubscribeChanged(@RepositoryChanged);
  FChanges.Free;
  inherited Destroy;
end;

procedure TDerivedListViewModel.RepositoryChanged(Sender: TObject);
begin
  FChanges.Notify(Self);
end;

procedure TDerivedListViewModel.Refresh;
var Previous: string;
begin
  Previous := FSelectedItem;
  FItems := nil;
  FSelectedItem := '';
  FItems := FRepository.ReadItems;
  SelectItem(Previous);
end;

function TDerivedListViewModel.Items: TAHW52DerivedListItems;
begin
  Result := Copy(FItems, 0, Length(FItems));
end;

procedure TDerivedListViewModel.SelectItem(const AValue: string);
var I: Integer;
begin
  FSelectedItem := '';
  if AValue = '' then Exit;
  for I := 0 to High(FItems) do
    if FItems[I] = AValue then
    begin
      FSelectedItem := AValue;
      Exit;
    end;
end;

function TDerivedListViewModel.SelectedItem: string;
begin
  Result := FSelectedItem;
end;

function TDerivedListViewModel.CanRename: Boolean;
begin
  Result := FRepository.CanRename;
end;

procedure TDerivedListViewModel.RenameSelected(const ANewValue: string);
begin
  if FSelectedItem = '' then
    raise EInvalidOperation.Create('Kein Eintrag ausgewählt.');
  FRepository.RenameItem(FSelectedItem, ANewValue);
end;

procedure TDerivedListViewModel.SubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Subscribe(AHandler);
end;

procedure TDerivedListViewModel.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Unsubscribe(AHandler);
end;

function CreateAHW52DerivedListViewModel(
  const ARepository: IAHW52DerivedListRepository): IAHW52DerivedListViewModel;
begin
  Result := TDerivedListViewModel.Create(ARepository);
end;

end.
