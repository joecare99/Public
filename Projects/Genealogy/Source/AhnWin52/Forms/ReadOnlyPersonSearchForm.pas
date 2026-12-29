unit ReadOnlyPersonSearchForm;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, Forms, StdCtrls, ComCtrls, IndexedLookupContract, ReadOnlyPersonSearch,
  AHNGeschwister, ReadOnlyTenantSession, ReadOnlyPersonAddress, Menus,
  TenantSessionContracts;

type
  TReadOnlyPersonSearchForm = class(TForm)
  private
    FPeople: IReadOnlyPersonSnapshot;
    FTenantSession: IReadOnlyTenantSession;
    FPartnershipsAvailable: Boolean;
    FSourceMetadataAvailable: Boolean;
    FCandidateNumbers, FGivenNameMatches, FRelatedNumbers,
      FHistory: TTable9RecordNumbers;
    FCurrentNumber: LongInt;
    FSurname, FGivenNames: TEdit;
    FCandidates, FRelated: TListBox;
    FSearchButton, FResetButton, FOpenRelated, FBack: TButton;
    FDetail: TMemo;
    FPersonDetails, FPartnershipDetails, FSiblingDetails, FAddressDetails: TMemo;
    FSiblingsFrame: TGeschwisterFrame;
    FSelectionTab: TTabSheet;
    FStatus: TLabel;
    FActiveTenantLabel: TLabel;
    FCloseTenantItem: TMenuItem;
    FActiveTenantDirectory: string;
    FUpdatingCandidates: Boolean;
    FChangingTenant: Boolean;
    procedure Search(Sender: TObject);
    procedure ClearSearch(Sender: TObject);
    procedure SelectTenant(Sender: TObject);
    procedure CloseTenantClick(Sender: TObject);
    procedure ShowCandidate(Sender: TObject; User: Boolean);
    procedure OpenRelated(Sender: TObject);
    procedure GoBack(Sender: TObject);
    procedure RelatedSelectionChanged(Sender: TObject; User: Boolean);
    procedure RelatedKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ResetNavigation;
    procedure ClearPerson;
    procedure ShowOverview(Number: LongInt);
    procedure ShowPerson(const Person: TSearchPerson);
  protected
    function SelectTenantDirectory(out Directory: string): Boolean; virtual;
    procedure ShowTenantError(const MessageText: string); virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetPeople(const People: TSearchPeople;
      PartnershipsAvailable: Boolean = False;
      SourceMetadataAvailable: Boolean = False);
    procedure OpenTenantDirectory(const Directory: string);
    procedure CloseTenant;
    procedure SetTenantSession(const Session: IReadOnlyTenantSession);
  end;

implementation

uses
  SysUtils, Controls, ExtCtrls, LCLType, Dialogs;

function HasTextDatePart(const Year, Month, Day: string): Boolean;
var
  Value: string;
  I: SizeInt;
begin
  Value := Year + Month + Day;
  for I := 1 to Length(Value) do
    if not (Value[I] in ['0'..'9', ' ']) then Exit(True);
  Result := False;
end;

function DisplayEventDate(const Year, Month, Day: string): string;
begin
  if (Year = '') and (Month = '') and (Day = '') then Exit('');
  if HasTextDatePart(Year, Month, Day) then
    Exit(Day + '.' + Month + '.' + Year);
  if (Year <> '') and (Month = '') and (Day = '') then
    Exit(Year);
  Result := Format('%s / %s / %s (J/M/T)', [Year, Month, Day]);
end;

constructor TReadOnlyPersonSearchForm.Create(AOwner: TComponent);
var
  Panel, SearchPanel, DetailsPanel, RelatedPanel, NavigationPanel: TPanel;
  LabelControl: TLabel;
  Button: TButton;
  MainMenu: TMainMenu;
  FileMenu, OpenTenantItem: TMenuItem;
  Pages: TPageControl;
  SelectionTab, Tab: TTabSheet;

  function AddTab(const AName, ACaption: string): TTabSheet;
  begin
    Result := TTabSheet.Create(Self);
    Result.Name := AName;
    Result.PageControl := Pages;
    Result.Caption := ACaption;
  end;

  procedure AddUnavailableTab(const AName, ACaption: string);
  var
    UnavailableTab: TTabSheet;
    MessageLabel: TLabel;
  begin
    UnavailableTab := AddTab(AName, ACaption);
    MessageLabel := TLabel.Create(Self);
    MessageLabel.Name := AName + 'Unavailable';
    MessageLabel.Parent := UnavailableTab;
    MessageLabel.Align := alTop;
    MessageLabel.BorderSpacing.Around := 12;
    MessageLabel.WordWrap := True;
    MessageLabel.Caption := ACaption +
      string(' ist in der Nur-Lese-Vorschau noch nicht verfügbar.');
  end;

  function AddReadOnlyMemo(ATab: TTabSheet; const AName: string): TMemo;
  begin
    Result := TMemo.Create(Self);
    Result.Name := AName;
    Result.Parent := ATab;
    Result.Align := alClient;
    Result.BorderSpacing.Around := 12;
    Result.ReadOnly := True;
    Result.ScrollBars := ssAutoVertical;
    Result.WordWrap := True;
    Result.Clear;
  end;

begin
  inherited CreateNew(AOwner);
  Caption := 'AHNENWIN 5.2 – Personensuche (Nur-Lese-Vorschau)';
  Position := poScreenCenter;
  ClientWidth := 890;
  ClientHeight := 600;
  Constraints.MinWidth := 700;
  Constraints.MinHeight := 460;

  MainMenu := TMainMenu.Create(Self);
  FileMenu := TMenuItem.Create(MainMenu);
  FileMenu.Caption := '&Datei';
  MainMenu.Items.Add(FileMenu);
  OpenTenantItem := TMenuItem.Create(MainMenu);
  OpenTenantItem.Caption := 'Mandant öffnen/wechseln...';
  OpenTenantItem.OnClick := @SelectTenant;
  FileMenu.Add(OpenTenantItem);
  OpenTenantItem := TMenuItem.Create(MainMenu);
  OpenTenantItem.Name := 'miCreateTenant';
  OpenTenantItem.Caption := 'Mandant erstellen (noch nicht verfügbar)';
  OpenTenantItem.Enabled := False;
  FileMenu.Add(OpenTenantItem);
  FCloseTenantItem := TMenuItem.Create(MainMenu);
  FCloseTenantItem.Name := 'miCloseTenant';
  FCloseTenantItem.Caption := 'Mandant schließen';
  FCloseTenantItem.Enabled := False;
  FCloseTenantItem.OnClick := @CloseTenantClick;
  FileMenu.Add(FCloseTenantItem);
  Menu := MainMenu;

  Pages := TPageControl.Create(Self);
  Pages.Name := 'pcPreview';
  Pages.Parent := Self;
  Pages.Align := alClient;
  SelectionTab := AddTab('tabSelection', 'Auswahl');
  FSelectionTab := SelectionTab;
  AddUnavailableTab('tabEdit', 'Bearbeiten');
  Tab := AddTab('tabPersonDetails', 'Details');
  FPersonDetails := AddReadOnlyMemo(Tab, 'memPersonDetails');
  Tab := AddTab('tabPartnerships', 'Ehen u.a.');
  FPartnershipDetails := AddReadOnlyMemo(Tab, 'memPartnershipDetails');
  Tab := AddTab('tabSiblings', 'Geschwister');
  FSiblingDetails := AddReadOnlyMemo(Tab, 'memSiblingDetails');
  FSiblingsFrame := TGeschwisterFrame.Create(Self);
  FSiblingsFrame.Name := 'previewSiblingsFrame';
  FSiblingsFrame.Parent := Tab;
  FSiblingsFrame.Align := alTop;
  FSiblingsFrame.Height := 250;
  FSiblingsFrame.BorderSpacing.Around := 12;
  FSiblingsFrame.lblWert26.Align := alTop;
  FSiblingsFrame.lblWert26.AutoSize := True;
  FSiblingsFrame.lblWert26.Caption :=
    'Geschwister aus verfügbaren Elternverweisen (unvollständig)';
  FSiblingsFrame.grdGeschwister.Align := alClient;
  FSiblingsFrame.grdGeschwister.ShowHint := False;
  FSiblingsFrame.grdGeschwister.OnDblClick := nil;
  AddUnavailableTab('tabText', 'Text');
  Tab := AddTab('tabAddress', 'Adresse');
  FAddressDetails := AddReadOnlyMemo(Tab, 'memAddressDetails');
  AddUnavailableTab('tabPictures', 'Bilder');
  Pages.ActivePage := SelectionTab;

  Panel := TPanel.Create(Self);
  Panel.Name := 'pnlTenantStatus';
  Panel.Caption := '';
  Panel.Parent := SelectionTab;
  Panel.Align := alTop;
  Panel.Height := 58;
  Panel.BevelOuter := bvNone;

  FActiveTenantLabel := TLabel.Create(Self);
  FActiveTenantLabel.Name := 'lblActiveTenant';
  FActiveTenantLabel.Parent := Panel;
  FActiveTenantLabel.AutoSize := False;
  FActiveTenantLabel.SetBounds(12, 10, 850, 18);
  FActiveTenantLabel.Caption := 'Mandant: (keiner geöffnet)';

  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Panel;
  LabelControl.SetBounds(12, 32, 850, 18);
  LabelControl.Caption := 'Nur-Lese-Vorschau; weitere Bereiche sind noch nicht verfügbar.';

  SearchPanel := TPanel.Create(Self);
  SearchPanel.Name := 'pnlSelectionSearch';
  SearchPanel.Caption := '';
  SearchPanel.Parent := SelectionTab;
  SearchPanel.Align := alTop;
  SearchPanel.Height := 88;
  SearchPanel.BevelOuter := bvNone;

  FSurname := TEdit.Create(Self);
  FSurname.Name := 'edtSurname';
  FSurname.Parent := SearchPanel;
  FSurname.SetBounds(12, 32, 245, 25);
  FSurname.Clear;
  FGivenNames := TEdit.Create(Self);
  FGivenNames.Name := 'edtGivenNames';
  FGivenNames.Parent := SearchPanel;
  FGivenNames.SetBounds(269, 32, 200, 25);
  FGivenNames.Clear;
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := SearchPanel;
  LabelControl.Caption := '&Nachname oder Personen-Nr.';
  LabelControl.FocusControl := FSurname;
  LabelControl.SetBounds(12, 12, 245, 18);
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := SearchPanel;
  LabelControl.Caption := '&Vornamen';
  LabelControl.FocusControl := FGivenNames;
  LabelControl.SetBounds(269, 12, 200, 18);

  Button := TButton.Create(Self);
  Button.Name := 'btnSearch';
  Button.Parent := SearchPanel;
  Button.SetBounds(481, 30, 90, 28);
  Button.Caption := '&Suchen';
  Button.Default := True;
  Button.OnClick := @Search;
  FSearchButton := Button;
  Button := TButton.Create(Self);
  Button.Name := 'btnReset';
  Button.Parent := SearchPanel;
  Button.SetBounds(581, 30, 100, 28);
  Button.Caption := 'Z&urücksetzen';
  Button.OnClick := @ClearSearch;
  FResetButton := Button;

  FStatus := TLabel.Create(Self);
  FStatus.Name := 'lblStatus';
  FStatus.Parent := SearchPanel;
  FStatus.SetBounds(12, 66, 660, 18);
  FStatus.Caption := 'Bitte wählen Sie unter Datei einen Mandanten aus.';
  DetailsPanel := TPanel.Create(Self);
  DetailsPanel.Parent := SelectionTab;
  DetailsPanel.Align := alBottom;
  DetailsPanel.Height := 270;
  DetailsPanel.BevelOuter := bvNone;

  RelatedPanel := TPanel.Create(Self);
  RelatedPanel.Parent := DetailsPanel;
  RelatedPanel.Align := alRight;
  RelatedPanel.Width := 300;
  RelatedPanel.BevelOuter := bvNone;
  RelatedPanel.BorderSpacing.Around := 12;

  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := RelatedPanel;
  LabelControl.Align := alTop;
  LabelControl.Caption := 'Verknüpfte Personen';

  NavigationPanel := TPanel.Create(Self);
  NavigationPanel.Parent := RelatedPanel;
  NavigationPanel.Align := alBottom;
  NavigationPanel.Height := 34;
  NavigationPanel.BevelOuter := bvNone;
  FOpenRelated := TButton.Create(Self);
  FOpenRelated.Name := 'btnOpenRelated';
  FOpenRelated.Parent := NavigationPanel;
  FOpenRelated.SetBounds(0, 4, 94, 28);
  FOpenRelated.Caption := 'Ö&ffnen';
  FOpenRelated.OnClick := @OpenRelated;
  FOpenRelated.Enabled := False;
  FBack := TButton.Create(Self);
  FBack.Name := 'btnBack';
  FBack.Parent := NavigationPanel;
  FBack.SetBounds(103, 4, 94, 28);
  FBack.Caption := 'Z&urück';
  FBack.OnClick := @GoBack;
  FBack.Enabled := False;

  FRelated := TListBox.Create(Self);
  FRelated.Name := 'lstRelated';
  FRelated.Parent := RelatedPanel;
  FRelated.Align := alClient;
  FRelated.OnSelectionChange := @RelatedSelectionChanged;
  FRelated.OnDblClick := @OpenRelated;
  FRelated.OnKeyDown := @RelatedKeyDown;

  FDetail := TMemo.Create(Self);
  FDetail.Name := 'memDetail';
  FDetail.Parent := DetailsPanel;
  FDetail.Align := alClient;
  FDetail.ReadOnly := True;
  FDetail.ScrollBars := ssAutoVertical;
  FDetail.WordWrap := True;
  FDetail.BorderSpacing.Around := 12;
  FDetail.Clear;
  FCandidates := TListBox.Create(Self);
  FCandidates.Name := 'lstCandidates';
  FCandidates.Parent := SelectionTab;
  FCandidates.Align := alClient;
  FCandidates.BorderSpacing.Around := 12;
  FCandidates.OnSelectionChange := @ShowCandidate;
  FSurname.Enabled := False;
  FGivenNames.Enabled := False;
  FSearchButton.Enabled := False;
  FResetButton.Enabled := False;
  FCandidates.Enabled := False;
  FRelated.Enabled := False;
end;

destructor TReadOnlyPersonSearchForm.Destroy;
begin
  FTenantSession := nil;
  inherited Destroy;
end;

procedure TReadOnlyPersonSearchForm.SetTenantSession(
  const Session: IReadOnlyTenantSession);
begin
  if FChangingTenant then
    raise EReadOnlyPersonSearch.Create('Ein Mandantenwechsel läuft bereits.');
  if FActiveTenantDirectory <> '' then
    raise EReadOnlyPersonSearch.Create(
      'Die Mandantensitzung kann bei geöffnetem Mandanten nicht ersetzt werden.');
  FChangingTenant := True;
  try
    FTenantSession := Session;
  finally
    FChangingTenant := False;
  end;
end;

procedure TReadOnlyPersonSearchForm.SetPeople(const People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean);
var
  NewPeople: IReadOnlyPersonSnapshot;
begin
  if FChangingTenant then
    raise EReadOnlyPersonSearch.Create('Ein Mandantenwechsel läuft bereits.');
  FChangingTenant := True;
  try
    NewPeople := TReadOnlyPersonSearch.Create(People);
    if FTenantSession <> nil then
      FTenantSession.Reset;
    FPeople := NewPeople;
    FPartnershipsAvailable := PartnershipsAvailable;
    FSourceMetadataAvailable := SourceMetadataAvailable;
    FActiveTenantDirectory := '';
    FActiveTenantLabel.Caption := 'Mandant: (keiner geöffnet)';
    FCloseTenantItem.Enabled := False;
    FSurname.Enabled := True;
    FGivenNames.Enabled := True;
    FSearchButton.Enabled := True;
    FResetButton.Enabled := True;
    FCandidates.Enabled := True;
    FRelated.Enabled := True;
    ClearSearch(nil);
  finally
    FChangingTenant := False;
  end;
end;

procedure TReadOnlyPersonSearchForm.OpenTenantDirectory(const Directory: string);
var
  NewDirectory: string;
  Snapshot: TReadOnlyTenantSnapshot;
begin
  if FChangingTenant then
    raise EReadOnlyPersonSearch.Create('Ein Mandantenwechsel läuft bereits.');
  if Trim(Directory) = '' then
    raise EReadOnlyPersonSearch.Create('Mandantenverzeichnis fehlt.');
  FChangingTenant := True;
  try
    NewDirectory := ExpandFileName(Directory);
    if FTenantSession = nil then
      FTenantSession := CreateReadOnlyTenantSession;
    if not FTenantSession.Capabilities.CanSwitch then
      raise EReadOnlyPersonSearch.Create(
        'Die Mandantensitzung unterstützt keinen sicheren Wechsel.');
    try
      Snapshot := FTenantSession.Open(NewDirectory);
    except
      on E: EReadOnlyPersonSearch do raise;
      on E: Exception do
        raise EReadOnlyPersonSearch.Create(E.Message);
    end;
    if Snapshot.People = nil then
      raise EReadOnlyPersonSearch.Create(
        'Die Mandantensitzung lieferte keine Personenauswahl.');
    FPeople := Snapshot.People;
    FPartnershipsAvailable := Snapshot.PartnershipsAvailable;
    FSourceMetadataAvailable := Snapshot.SourceMetadataAvailable;
    FSurname.Enabled := True;
    FGivenNames.Enabled := True;
    FSearchButton.Enabled := True;
    FResetButton.Enabled := True;
    FCandidates.Enabled := True;
    FRelated.Enabled := True;
    FActiveTenantDirectory := FTenantSession.ActiveDirectory;
    FActiveTenantLabel.Caption :=
      UTF8String('Mandant: ' + FActiveTenantDirectory);
    FCloseTenantItem.Enabled := True;
    ClearSearch(nil);
  finally
    FChangingTenant := False;
  end;
end;

procedure TReadOnlyPersonSearchForm.CloseTenant;
begin
  if FChangingTenant then
    raise EReadOnlyPersonSearch.Create('Ein Mandantenwechsel läuft bereits.');
  if FActiveTenantDirectory = '' then Exit;
  FChangingTenant := True;
  try
    if FTenantSession <> nil then
      FTenantSession.Reset;
    ClearSearch(nil);
    FPeople := nil;
    FPartnershipsAvailable := False;
    FSourceMetadataAvailable := False;
    FActiveTenantDirectory := '';
    FActiveTenantLabel.Caption := 'Mandant: (keiner geöffnet)';
    FCloseTenantItem.Enabled := False;
    FSurname.Enabled := False;
    FGivenNames.Enabled := False;
    FSearchButton.Enabled := False;
    FResetButton.Enabled := False;
    FCandidates.Enabled := False;
    FRelated.Enabled := False;
    FStatus.Caption := 'Bitte wählen Sie unter Datei einen Mandanten aus.';
  finally
    FChangingTenant := False;
  end;
end;

function TReadOnlyPersonSearchForm.SelectTenantDirectory(
  out Directory: string): Boolean;
var
  Dialog: TSelectDirectoryDialog;
begin
  Directory := '';
  Dialog := TSelectDirectoryDialog.Create(Self);
  try
    Dialog.Title := 'Mandantenverzeichnis öffnen';
    if DirectoryExists(FActiveTenantDirectory) then
      Dialog.InitialDir := FActiveTenantDirectory;
    Result := Dialog.Execute;
    if Result then
      Directory := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

procedure TReadOnlyPersonSearchForm.SelectTenant(Sender: TObject);
var
  Directory: string;
begin
  try
    if SelectTenantDirectory(Directory) then
      OpenTenantDirectory(Directory);
  except
    on E: Exception do
      ShowTenantError(string('Der Mandant konnte nicht geöffnet werden: ') +
        E.Message);
  end;
end;

procedure TReadOnlyPersonSearchForm.ShowTenantError(const MessageText: string);
begin
  MessageDlg(MessageText, mtError, [mbOK], 0);
end;

procedure TReadOnlyPersonSearchForm.CloseTenantClick(Sender: TObject);
begin
  try
    CloseTenant;
  except
    on E: Exception do
      ShowTenantError('Der Mandant konnte nicht geschlossen werden: ' + E.Message);
  end;
end;

procedure TReadOnlyPersonSearchForm.ClearSearch(Sender: TObject);
begin
  FSurname.Clear;
  FGivenNames.Clear;
  FGivenNameMatches := nil;
  FCandidateNumbers := nil;
  FCandidates.Clear;
  ResetNavigation;
  ClearPerson;
  FStatus.Caption := 'Suche nach Personen-Nr. oder Namensanfang.';
  if FSurname.CanFocus then
    ActiveControl := FSurname;
end;

procedure TReadOnlyPersonSearchForm.Search(Sender: TObject);
var
  Number: LongInt;
  Person: TSearchPerson;
  Key, GivenKey: string;
begin
  if FSelectionTab.PageControl.ActivePage <> FSelectionTab then Exit;
  FGivenNameMatches := nil;
  FCandidateNumbers := nil;
  FCandidates.Clear;
  ResetNavigation;
  ClearPerson;
  FStatus.Caption := '';
  Key := Trim(FSurname.Text);
  GivenKey := Trim(FGivenNames.Text);
  if (Key = '') and (GivenKey = '') then
  begin
    FStatus.Caption := 'Bitte Namen oder Personen-Nr. eingeben.';
    Exit;
  end;
  if FPeople = nil then Exit;
  try
    if Key = '' then
    begin
      FGivenNameMatches := FPeople.FindPreviewGivenNameMatches(GivenKey);
      if Length(FGivenNameMatches) > 0 then
        Number := FGivenNameMatches[0]
      else
        Number := 0;
    end
    else if TryStrToInt(Key, Number) then
    begin
      if not FPeople.TryGetPerson(Number, Person) then Number := 0;
    end
    else
      Number := FPeople.FindPreviewPerson(Key, GivenKey);
  except
    on E: EReadOnlyPersonSearch do
    begin
      FStatus.Caption := E.Message;
      Exit;
    end;
  end;
  if (Number = 0) or not FPeople.TryGetPerson(Number, Person) then
    FStatus.Caption := 'Keine Person gefunden.'
  else
  begin
    ShowOverview(Number);
    ShowPerson(Person);
    if Length(FGivenNameMatches) > 0 then
      FStatus.Caption := 'Vornamensuche: passende Personen.'
    else
      FStatus.Caption := 'Person ausgewählt; weitere Personen in der Liste.';
  end;
end;

procedure TReadOnlyPersonSearchForm.ShowOverview(Number: LongInt);
var
  I, Selected: Integer;
  MatchIndex, StartIndex, Count: SizeInt;
  Person: TSearchPerson;
  BirthDate: string;
  Numbers: TTable9RecordNumbers;
begin
  if Length(FGivenNameMatches) > 0 then
  begin
    MatchIndex := 0;
    while (MatchIndex < Length(FGivenNameMatches)) and
      (FGivenNameMatches[MatchIndex] <> Number) do Inc(MatchIndex);
    if MatchIndex = Length(FGivenNameMatches) then
    begin
      FUpdatingCandidates := True;
      try
        FCandidates.ItemIndex := -1;
      finally
        FUpdatingCandidates := False;
      end;
      FStatus.Caption := 'Verknüpfte Person außerhalb der Vornamensuche.';
      Exit;
    end;
    Count := Length(FGivenNameMatches);
    if Count > 20 then Count := 20;
    StartIndex := MatchIndex - 10;
    if StartIndex < 0 then StartIndex := 0;
    if StartIndex > Length(FGivenNameMatches) - Count then
      StartIndex := Length(FGivenNameMatches) - Count;
    Numbers := Copy(FGivenNameMatches, StartIndex, Count);
    FStatus.Caption := 'Vornamensuche: passende Personen.';
  end
  else
    Numbers := FPeople.GetOverview(Number);
  FUpdatingCandidates := True;
  FCandidates.Items.BeginUpdate;
  try
    FCandidateNumbers := Numbers;
    FCandidates.Clear;
    Selected := -1;
    for I := 0 to High(FCandidateNumbers) do
    begin
      if not FPeople.TryGetPerson(FCandidateNumbers[I], Person) then
        raise EInvalidLookupResult.Create('Unknown person in overview.');
      if HasTextDatePart(Person.BirthYear, Person.BirthMonth, Person.BirthDay) then
        BirthDate := DisplayEventDate(Person.BirthYear, Person.BirthMonth, Person.BirthDay)
      else
        BirthDate := Person.BirthYear;
      FCandidates.Items.Add(Format('%d – %s, %s (%s)',
        [Person.Number, Person.Surname, Person.GivenNames, BirthDate]));
      if Person.Number = Number then Selected := I;
    end;
    FCandidates.ItemIndex := Selected;
    if Selected > 5 then FCandidates.TopIndex := Selected - 5
    else FCandidates.TopIndex := 0;
  finally
    FCandidates.Items.EndUpdate;
    FUpdatingCandidates := False;
  end;
end;

procedure TReadOnlyPersonSearchForm.ShowCandidate(Sender: TObject; User: Boolean);
var
  Index: Integer;
  Person: TSearchPerson;
begin
  if User then ;
  if FUpdatingCandidates then Exit;
  Index := FCandidates.ItemIndex;
  if (Index >= 0) and (Index < Length(FCandidateNumbers)) and
     FPeople.TryGetPerson(FCandidateNumbers[Index], Person) then
  begin
    ResetNavigation;
    ShowOverview(Person.Number);
    ShowPerson(Person);
  end
  else
  begin
    ResetNavigation;
    ClearPerson;
  end;
end;

procedure TReadOnlyPersonSearchForm.ResetNavigation;
begin
  FHistory := nil;
  FBack.Enabled := False;
end;

procedure TReadOnlyPersonSearchForm.ClearPerson;
var
  I: Integer;
begin
  FCurrentNumber := 0;
  FRelatedNumbers := nil;
  FRelated.Clear;
  FOpenRelated.Enabled := False;
  FDetail.Clear;
  FPersonDetails.Clear;
  FPartnershipDetails.Clear;
  FSiblingDetails.Clear;
  FAddressDetails.Clear;
  for I := 0 to FSiblingsFrame.grdGeschwister.ColCount - 1 do
    FSiblingsFrame.grdGeschwister.Cells[I, 0] := '';
  FSiblingsFrame.grdGeschwister.RowCount := 1;
end;

procedure TReadOnlyPersonSearchForm.RelatedSelectionChanged(Sender: TObject; User: Boolean);
begin
  if User then ;
  FOpenRelated.Enabled := (FRelated.ItemIndex >= 0) and
    (FRelated.ItemIndex < Length(FRelatedNumbers));
end;

procedure TReadOnlyPersonSearchForm.RelatedKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    OpenRelated(Sender);
  end;
end;

procedure TReadOnlyPersonSearchForm.OpenRelated(Sender: TObject);
var
  Index: Integer;
  Person: TSearchPerson;
begin
  Index := FRelated.ItemIndex;
  if (FCurrentNumber = 0) or (Index < 0) or (Index >= Length(FRelatedNumbers)) or
     not FPeople.TryGetPerson(FRelatedNumbers[Index], Person) then Exit;
  SetLength(FHistory, Length(FHistory) + 1);
  FHistory[High(FHistory)] := FCurrentNumber;
  ShowOverview(Person.Number);
  ShowPerson(Person);
  FBack.Enabled := True;
  ActiveControl := FRelated;
end;

procedure TReadOnlyPersonSearchForm.GoBack(Sender: TObject);
var
  Person: TSearchPerson;
begin
  if Length(FHistory) = 0 then Exit;
  if not FPeople.TryGetPerson(FHistory[High(FHistory)], Person) then Exit;
  SetLength(FHistory, Length(FHistory) - 1);
  ShowOverview(Person.Number);
  ShowPerson(Person);
  FBack.Enabled := Length(FHistory) > 0;
  if not FBack.Enabled then ActiveControl := FCandidates;
end;

procedure TReadOnlyPersonSearchForm.ShowPerson(const Person: TSearchPerson);
const
  PlaceSeparator: string = ' – ';
var
  Partnership: TSearchPartnership;
  Children, Siblings: TSearchFamilyMembers;
  ListedPartners: array of LongInt;
  ListedPartnerCount: SizeInt;
  ActiveDetail: TMemo;
  PersonHeading: string;
  Sibling: TSearchFamilyMember;
  SiblingPerson: TSearchPerson;
  SiblingRow: Integer;

  function PersonReference(const Entry: TSearchPerson): string;
  var
    NameText: string;
  begin
    NameText := Trim(Entry.Surname + ' ' + Entry.GivenNames);
    if NameText = '' then NameText := '(ohne Namen)';
    Result := Format('%s (Nr. %d)', [NameText, Entry.Number]);
  end;

  procedure AddValue(const LabelText, Value: string);
  begin
    if Value <> '' then
    begin
      FDetail.Lines.Add(LabelText + ': ' + Value);
      ActiveDetail.Lines.Add(LabelText + ': ' + Value);
    end;
  end;

  procedure AddRelated(const Role: string; const Relative: TSearchPerson);
  begin
    SetLength(FRelatedNumbers, Length(FRelatedNumbers) + 1);
    FRelatedNumbers[High(FRelatedNumbers)] := Relative.Number;
    FRelated.Items.Add(Role + ': ' + PersonReference(Relative));
  end;

  procedure AddEvent(const LabelText, Year, Month, Day, Place: string);
  var
    DateText: string;
  begin
    DateText := DisplayEventDate(Year, Month, Day);
    if Place <> '' then
    begin
      if DateText <> '' then DateText := DateText + PlaceSeparator;
      DateText := DateText + Place;
    end;
    AddValue(LabelText, DateText);
  end;

  procedure AddParent(const LabelText: string; Number: LongInt;
    FieldUnavailable: Boolean);
  var
    Parent: TSearchPerson;
  begin
    if FieldUnavailable then
      AddValue(LabelText, 'Feld nicht vorhanden')
    else if Number = 0 then
      AddValue(LabelText, 'nicht eingetragen')
    else if Number < 0 then
      AddValue(LabelText, Format('ungültige Personen-Nr. (%d)', [Number]))
    else if Number = Person.Number then
      AddValue(LabelText, Format('ungültiger Selbstverweis (Nr. %d)', [Number]))
    else if not FPeople.TryGetPerson(Number, Parent) then
      AddValue(LabelText, Format('Person nicht gefunden (Nr. %d)', [Number]))
    else
    begin
      AddValue(LabelText, PersonReference(Parent));
      AddRelated(LabelText, Parent);
    end;
  end;

  procedure AddPartnership(const Link: TSearchPartnership);
  var
    Partner: TSearchPerson;
    Value, KindText: string;
    I: SizeInt;
  begin
    if Link.PartnerNumber = Person.Number then
      Value := Format('ungültiger Selbstverweis (Nr. %d)', [Link.PartnerNumber])
    else if Link.PartnerNumber <= 0 then
      Value := Format('keine gültige Partner-Nr. (%d)', [Link.PartnerNumber])
    else if FPeople.TryGetPerson(Link.PartnerNumber, Partner) then
    begin
      Value := PersonReference(Partner);
      I := 0;
      while (I < ListedPartnerCount) and (ListedPartners[I] <> Partner.Number) do Inc(I);
      if I = ListedPartnerCount then
      begin
        ListedPartners[I] := Partner.Number;
        Inc(ListedPartnerCount);
        AddRelated('Partner', Partner);
      end;
    end
    else
      Value := Format('Person nicht gefunden (Nr. %d)', [Link.PartnerNumber]);
    KindText := Link.Kind;
    if KindText = '' then KindText := 'Verbindung';
    AddValue(KindText, Value);
    AddEvent('  Heirat', Link.Year, Link.Month, Link.Day, Link.Place);
    AddValue('  Heiratstext', Link.Ceremony);
    AddValue('  Heiratsquelle (Titel)', Link.MarriageSource);
    if FSourceMetadataAvailable and (Link.MarriageSourceMatchCount = 1) then
    begin
      AddValue('    Kürzel', Link.MarriageSourceAbbreviation);
      AddValue('    Quellereignis', Link.MarriageSourceEvent);
      AddValue('    Zeitraum', Trim(Link.MarriageSourceFrom + string(' – ') +
        Link.MarriageSourceTo));
      AddValue('    Standort', Link.MarriageSourceLocation);
      AddValue('    Repository', Link.MarriageSourceRepository);
      AddValue('    Bestand', Link.MarriageSourceShelf);
      AddValue('    Medium', Link.MarriageSourceMedia);
    end
    else if FSourceMetadataAvailable and (Link.MarriageSourceMatchCount > 1) then
      if Link.SourceMetadataByLocale then
        AddValue('    Hinweis', Format('Quellentitel nicht eindeutig (%d Treffer)',
          [Link.MarriageSourceMatchCount]))
      else
        AddValue('    Hinweis', Format('%d passende Quellentitel; Locale-Position nicht verifiziert',
          [Link.MarriageSourceMatchCount]));
    AddEvent('  Standesamt', Link.CivilYear, Link.CivilMonth, Link.CivilDay,
      Link.CivilPlace);
    AddValue('  Standesamtstext', Link.CivilCeremony);
    AddValue('  Standesamtsquelle (Titel)', Link.CivilSource);
    if FSourceMetadataAvailable and (Link.CivilSourceMatchCount = 1) then
    begin
      AddValue('    Kürzel', Link.CivilSourceAbbreviation);
      AddValue('    Quellereignis', Link.CivilSourceEvent);
      AddValue('    Zeitraum', Trim(Link.CivilSourceFrom + string(' – ') +
        Link.CivilSourceTo));
      AddValue('    Standort', Link.CivilSourceLocation);
      AddValue('    Repository', Link.CivilSourceRepository);
      AddValue('    Bestand', Link.CivilSourceShelf);
      AddValue('    Medium', Link.CivilSourceMedia);
    end
    else if FSourceMetadataAvailable and (Link.CivilSourceMatchCount > 1) then
      if Link.SourceMetadataByLocale then
        AddValue('    Hinweis', Format('Quellentitel nicht eindeutig (%d Treffer)',
          [Link.CivilSourceMatchCount]))
      else
        AddValue('    Hinweis', Format('%d passende Quellentitel; Locale-Position nicht verifiziert',
          [Link.CivilSourceMatchCount]));
    AddEvent('  Trennung', Link.SeparationYear, Link.SeparationMonth,
      Link.SeparationDay, Link.SeparationPlace);
    AddValue('  Trennungsquelle (Titel)', Link.SeparationSource);
    if FSourceMetadataAvailable and (Link.SeparationSourceMatchCount = 1) then
    begin
      AddValue('    Kürzel', Link.SeparationSourceAbbreviation);
      AddValue('    Quellereignis', Link.SeparationSourceEvent);
      AddValue('    Zeitraum', Trim(Link.SeparationSourceFrom + string(' – ') +
        Link.SeparationSourceTo));
      AddValue('    Standort', Link.SeparationSourceLocation);
      AddValue('    Repository', Link.SeparationSourceRepository);
      AddValue('    Bestand', Link.SeparationSourceShelf);
      AddValue('    Medium', Link.SeparationSourceMedia);
    end
    else if FSourceMetadataAvailable and (Link.SeparationSourceMatchCount > 1) then
      if Link.SourceMetadataByLocale then
        AddValue('    Hinweis', Format('Quellentitel nicht eindeutig (%d Treffer)',
          [Link.SeparationSourceMatchCount]))
      else
        AddValue('    Hinweis', Format('%d passende Quellentitel; Locale-Position nicht verifiziert',
          [Link.SeparationSourceMatchCount]));
    if (Link.PartnerNumber > 0) and (Link.PartnerNumber <> Person.Number) and
       FPeople.TryGetPerson(Link.PartnerNumber, Partner) then
      if Link.ReverseReferenceCount = 0 then
        AddValue('  Hinweis', 'keine passende Gegenzeile beim Partner gefunden')
      else if Link.ReverseReferenceCount > 1 then
        AddValue('  Hinweis', Format('%d passende Gegenzeilen beim Partner; Zuordnung mehrdeutig',
          [Link.ReverseReferenceCount]));
  end;

  procedure AddFamily(const Heading: string; const Members: TSearchFamilyMembers;
    ShowSharedParents: Boolean);
  var
    Member: TSearchFamilyMember;
    Relative: TSearchPerson;
    Value: string;
  begin
    if Length(Members) = 0 then Exit;
    FDetail.Lines.Add(Heading + ':');
    ActiveDetail.Lines.Add(Heading + ':');
    for Member in Members do
      if FPeople.TryGetPerson(Member.Number, Relative) then
      begin
        Value := PersonReference(Relative);
        if ShowSharedParents then
        begin
          if Member.SharedFather and Member.SharedMother then
            Value := Value + PlaceSeparator + 'gemeinsamer Vater und gemeinsame Mutter'
          else if Member.SharedFather then
            Value := Value + PlaceSeparator + 'gemeinsamer Vater'
          else
            Value := Value + PlaceSeparator + 'gemeinsame Mutter';
        end;
        FDetail.Lines.Add('  ' + Value);
        ActiveDetail.Lines.Add('  ' + Value);
        if ShowSharedParents then AddRelated('Geschwister', Relative)
        else AddRelated('Kind', Relative);
      end;
  end;

begin
  ClearPerson;
  FCurrentNumber := Person.Number;
  FAddressDetails.Lines.Add('Personenadresse (nur Lesen)');
  FAddressDetails.Lines.Add('');
  AppendReadOnlyAddress(Person.Address, FAddressDetails.Lines);
  ListedPartners := nil;
  SetLength(ListedPartners, Length(Person.Partnerships));
  ListedPartnerCount := 0;
  FRelated.Items.BeginUpdate;
  FDetail.Lines.BeginUpdate;
  try
    PersonHeading := Format('Nr. %d – %s, %s',
      [Person.Number, Person.Surname, Person.GivenNames]);
    FDetail.Lines.Add(PersonHeading);
    FPersonDetails.Lines.Add(PersonHeading);
    FPartnershipDetails.Lines.Add(PersonHeading);
    FSiblingDetails.Lines.Add(PersonHeading);
    ActiveDetail := FPersonDetails;
    AddEvent('Geburt', Person.BirthYear, Person.BirthMonth, Person.BirthDay,
      Person.BirthPlace);
    AddEvent('Taufe', Person.BaptismYear, Person.BaptismMonth, Person.BaptismDay,
      Person.BaptismPlace);
    AddValue('Beruf', Person.Occupation);
    AddValue('Lebensort', Person.Residence);
    AddEvent('Tod', Person.DeathYear, Person.DeathMonth, Person.DeathDay,
      Person.DeathPlace);
    AddEvent('Bestattung', Person.BurialYear, Person.BurialMonth, Person.BurialDay,
      Person.BurialPlace);
    AddParent('Vater', Person.FatherNumber, Person.FatherFieldUnavailable);
    AddParent('Mutter', Person.MotherNumber, Person.MotherFieldUnavailable);
    ActiveDetail := FPartnershipDetails;
    if FPartnershipsAvailable then
    begin
      if Length(Person.Partnerships) = 0 then
      begin
        FDetail.Lines.Add('Keine Verbindungen eingetragen.');
        FPartnershipDetails.Lines.Add('Keine Verbindungen eingetragen.');
      end
      else
        for Partnership in Person.Partnerships do AddPartnership(Partnership);
    end
    else
      FPartnershipDetails.Lines.Add('Verbindungsdaten (MRG.DB) nicht verfügbar.');
    FPeople.GetFamily(Person.Number, Children, Siblings);
    AddFamily('Kinder', Children, False);
    ActiveDetail := FSiblingDetails;
    AddFamily('Geschwister', Siblings, True);
    SiblingRow := 0;
    for Sibling in Siblings do
      if FPeople.TryGetPerson(Sibling.Number, SiblingPerson) then
      begin
        FSiblingsFrame.grdGeschwister.RowCount := SiblingRow + 1;
        FSiblingsFrame.grdGeschwister.Cells[0, SiblingRow] := IntToStr(Sibling.Number);
        FSiblingsFrame.grdGeschwister.Cells[1, SiblingRow] :=
          Trim(SiblingPerson.Surname + ' ' + SiblingPerson.GivenNames);
        if SiblingPerson.BirthYear <> '' then
          FSiblingsFrame.grdGeschwister.Cells[2, SiblingRow] := '* ' + SiblingPerson.BirthYear
        else if SiblingPerson.BaptismYear <> '' then
          FSiblingsFrame.grdGeschwister.Cells[2, SiblingRow] := '~ ' + SiblingPerson.BaptismYear;
        if SiblingPerson.DeathYear <> '' then
          FSiblingsFrame.grdGeschwister.Cells[3, SiblingRow] := '+ ' + SiblingPerson.DeathYear
        else if SiblingPerson.BurialYear <> '' then
          FSiblingsFrame.grdGeschwister.Cells[3, SiblingRow] := '# ' + SiblingPerson.BurialYear;
        Inc(SiblingRow);
      end;
    if Length(Siblings) = 0 then
      FSiblingDetails.Lines.Add(
        'Keine Geschwister aus verfügbaren Elternverweisen ermittelt.');
  finally
    FDetail.Lines.EndUpdate;
    FRelated.Items.EndUpdate;
  end;
  FDetail.SelStart := 0;
end;

end.
