unit AHW52OrtslisteViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses Classes, GenealogyDataModuleAccess, AHW52OrtslisteContracts,
  AHW52ChangeEvents;

type
  IAHW52OrtslisteViewModel = interface
    ['{B7C2D4E6-9A1B-4C3D-8E5F-6A7B8C9D0E12}']
    procedure Refresh;
    function Orte: TAHW52OrtslisteItems;
    procedure SelectOrt(const AOrt: string);
    function SelectedOrt: string;
    function CanEdit: Boolean;
    function LeseOrtsdetails(const AOrt: string;
      out ADetails: TAHW52OrtDetails): Boolean;
    procedure SpeichereOrt(const AAlterName, ANeuerName: string;
      const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

function CreateAHW52OrtslisteViewModel(
  const ARepository: IAHW52OrtslisteRepository;
  AAktuellePersonNummer: LongInt = 0): IAHW52OrtslisteViewModel;

implementation

uses SysUtils;

type
  TOrtslisteViewModel = class(TInterfacedObject, IAHW52OrtslisteViewModel)
  private
    FRepository: IAHW52OrtslisteRepository;
    FOrte: TAHW52OrtslisteItems;
    FSelectedOrt: string;
    FAktuellePersonNummer: LongInt;
    FChanges: TAHW52ChangeEvents;
    procedure RepositoryChanged(Sender: TObject);
  public
    constructor Create(const ARepository: IAHW52OrtslisteRepository;
      AAktuellePersonNummer: LongInt);
    destructor Destroy; override;
    procedure Refresh;
    function Orte: TAHW52OrtslisteItems;
    procedure SelectOrt(const AOrt: string);
    function SelectedOrt: string;
    function CanEdit: Boolean;
    function LeseOrtsdetails(const AOrt: string;
      out ADetails: TAHW52OrtDetails): Boolean;
    procedure SpeichereOrt(const AAlterName, ANeuerName: string;
      const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

constructor TOrtslisteViewModel.Create(
  const ARepository: IAHW52OrtslisteRepository;
  AAktuellePersonNummer: LongInt);
begin
  inherited Create;
  if ARepository = nil then raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
  FAktuellePersonNummer := AAktuellePersonNummer;
  FChanges := TAHW52ChangeEvents.Create;
  FRepository.SubscribeChanged(@RepositoryChanged);
end;

destructor TOrtslisteViewModel.Destroy;
begin
  if FRepository <> nil then
    FRepository.UnsubscribeChanged(@RepositoryChanged);
  FChanges.Free;
  inherited Destroy;
end;

procedure TOrtslisteViewModel.RepositoryChanged(Sender: TObject);
begin
  FChanges.Notify(Self);
end;

procedure TOrtslisteViewModel.Refresh;
var
  Previous: string;
begin
  Previous := FSelectedOrt;
  FOrte := nil;
  FSelectedOrt := '';
  FOrte := FRepository.ReadOrte;
  SelectOrt(Previous);
end;

function TOrtslisteViewModel.Orte: TAHW52OrtslisteItems;
begin
  Result := Copy(FOrte, 0, Length(FOrte));
end;

procedure TOrtslisteViewModel.SelectOrt(const AOrt: string);
var
  I: Integer;
begin
  FSelectedOrt := '';
  if AOrt = '' then Exit;
  for I := 0 to High(FOrte) do
    if FOrte[I] = AOrt then
    begin
      FSelectedOrt := AOrt;
      Exit;
    end;
end;

function TOrtslisteViewModel.SelectedOrt: string;
begin
  Result := FSelectedOrt;
end;

function TOrtslisteViewModel.CanEdit: Boolean;
begin
  Result := FRepository.CanEdit;
end;

function TOrtslisteViewModel.LeseOrtsdetails(const AOrt: string;
  out ADetails: TAHW52OrtDetails): Boolean;
begin
  Result := FRepository.LeseOrtsdetails(AOrt, ADetails);
end;

procedure TOrtslisteViewModel.SpeichereOrt(const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean);
begin
  FRepository.SpeichereOrt(AAlterName, ANeuerName, ADetails, AAlleVorkommen,
    FAktuellePersonNummer);
end;

procedure TOrtslisteViewModel.SubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Subscribe(AHandler);
end;

procedure TOrtslisteViewModel.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Unsubscribe(AHandler);
end;

function CreateAHW52OrtslisteViewModel(
  const ARepository: IAHW52OrtslisteRepository;
  AAktuellePersonNummer: LongInt): IAHW52OrtslisteViewModel;
begin
  Result := TOrtslisteViewModel.Create(ARepository, AAktuellePersonNummer);
end;

end.
