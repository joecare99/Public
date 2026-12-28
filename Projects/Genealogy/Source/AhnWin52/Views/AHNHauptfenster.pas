unit AHNHauptfenster;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Graphics, Forms, Controls, Menus, StdCtrls, ComCtrls,
  Dialogs, ExtCtrls, DB, LMessages, AHNDatenmodul, ConfiguredTenantSession,
  TenantSessionContracts, AHW52PersonNameWriter,
  AHNAuswahl, AHNBearbeiten, AHNDetails,
  AHNEhe, AHNGeschwister, AHNBilderGalerie,
  AHNText, AHNAdresse;

type
  TAHNHauptfenster = class(TForm)
  private
    FActiveSession: IConfiguredTenantSession;
    FActiveModule: TDataModule2;
    FPersonNameWriter: IAHW52PersonNameWriter;
    FRelationshipDataSource: TDataSource;
    FPageControl: TPageControl;
    FTenantLabel: TLabel;
    FSwitchItem, FCloseItem, FNameListItem, FSourceListItem,
      FProfessionItem, FHouseNameItem, FVetternItem, FBasenItem: TMenuItem;
    FAuswahlFrame: TAuswahlFrame;
    FBearbeitenFrame: TBearbeitenFrame;
    FDetailsFrame: TDetailsFrame;
    FEheFrame: TEheFrame;
    FGeschwisterFrame: TGeschwisterFrame;
    FTextFrame: TTextFrame;
    FAdresseFrame: TAdresseFrame;
    FBilderGalerieFrame: TBilderGalerieFrame;
    FTabs: array[0..7] of TTabSheet;
    FTabCount: Integer;
    procedure BuildInterface;
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormShortCut(var Msg: TLMKey; var Handled: Boolean);
    function TabForDigit(AKey: Word): TTabSheet;
    procedure ActivateTab(ATab: TTabSheet);
    procedure SwitchTenantClick(Sender: TObject);
    procedure CloseTenantClick(Sender: TObject);
    procedure NameListClick(Sender: TObject);
    procedure SourceListClick(Sender: TObject);
    procedure ProfessionListClick(Sender: TObject);
    procedure HouseNameListClick(Sender: TObject);
    procedure VetternClick(Sender: TObject);
    procedure BasenClick(Sender: TObject);
    procedure GregorianischerKalender1Click(Sender: TObject);
    procedure FrzRevolutionskalender1Click(Sender: TObject);
    procedure Osterberechnung1Click(Sender: TObject);
    procedure ChristlicheNamenstage1Click(Sender: TObject);
    procedure ExitClick(Sender: TObject);
    function AddTab(const ACaption, AName: string): TTabSheet;
    procedure BindFrames(ASource: TDataSource; AModule: TDataModule2);
    procedure UnbindFrames;
    procedure DetachTenant;
    procedure UpdateTenantDisplay;
    procedure ApplyWindowTitle(const ATitle: string);
    procedure EditSelectedPersonName(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SwitchTenant(const Directory: string);
    procedure CloseTenant;
    procedure SaveSelectedPersonName(ANumber: LongInt;
      const AExpectedName, AExpectedGiven, AName, AGiven: string);
    function ActiveDirectory: string;
  end;

var
  Hauptfenster: TAHNHauptfenster;

implementation

uses
  AHW52PicturesViewModel, AHW52ConfiguredRelationshipsRepository,
  AHNNamensliste, AHW52NameListViewModel,
  AHW52ConfiguredNameListRepository,
  AHNQuellenliste, AHW52SourceListViewModel,
  AHW52ConfiguredSourceListRepository,
  AHW52DerivedListForm, AHW52DerivedListContracts,
  AHW52ConfiguredDerivedListRepository,
  GenealogyDataModuleAccess, AHW52TenantCaption,
  AHNGregorianischerKalender, AHNRevolutionskalender, GregorianCalendarViewModel,
  AHW52NameDaysForm, AHW52NameDaySource, AHNBrowserOstern;

function TAHNHauptfenster.AddTab(const ACaption, AName: string): TTabSheet;
begin
  Result := TTabSheet.Create(Self);
  Result.Name := AName;
  Result.Caption := ACaption;
  Result.PageControl := FPageControl;
  if FTabCount <= High(FTabs) then
  begin
    FTabs[FTabCount] := Result;
    Inc(FTabCount);
  end;
end;

procedure TAHNHauptfenster.BuildInterface;
var
  MainMenuControl: TMainMenu;
  FileMenu, SearchMenu, ListenMenu, Kalender1, KalenderEintrag,
    ExitItem: TMenuItem;
  Tab: TTabSheet;
begin
  Caption := AHW52DefaultCaption;
  Width := 780;
  Height := 545;
  Position := poScreenCenter;
  KeyPreview := True;
  OnKeyDown := @FormKeyDown;
  OnShortCut := @FormShortCut;

  MainMenuControl := TMainMenu.Create(Self);
  MainMenuControl.Name := 'mnuDatei';
  Menu := MainMenuControl;
  FileMenu := TMenuItem.Create(MainMenuControl);
  FileMenu.Name := 'Datei1';
  FileMenu.Caption := 'Datei';
  MainMenuControl.Items.Add(FileMenu);
  FSwitchItem := TMenuItem.Create(Self);
  FSwitchItem.Name := 'MandantOeffnenWechseln';
  FSwitchItem.Caption := 'Mandant öffnen/wechseln';
  FSwitchItem.OnClick := @SwitchTenantClick;
  FileMenu.Add(FSwitchItem);
  FCloseItem := TMenuItem.Create(Self);
  FCloseItem.Name := 'MandantSchliessen';
  FCloseItem.Caption := 'Mandant schließen';
  FCloseItem.OnClick := @CloseTenantClick;
  FCloseItem.Enabled := False;
  FileMenu.Add(FCloseItem);
  FileMenu.AddSeparator;
  ExitItem := TMenuItem.Create(Self);
  ExitItem.Name := 'Beenden1';
  ExitItem.Caption := 'Beenden';
  ExitItem.OnClick := @ExitClick;
  FileMenu.Add(ExitItem);

  SearchMenu := TMenuItem.Create(MainMenuControl);
  SearchMenu.Name := 'Suchen1';
  SearchMenu.Caption := 'Suchen';
  MainMenuControl.Items.Add(SearchMenu);
  FVetternItem := TMenuItem.Create(Self);
  FVetternItem.Name := 'Vettern1';
  FVetternItem.Caption := 'Vettern';
  FVetternItem.Enabled := False;
  FVetternItem.OnClick := @VetternClick;
  SearchMenu.Add(FVetternItem);
  FBasenItem := TMenuItem.Create(Self);
  FBasenItem.Name := 'Basen1';
  FBasenItem.Caption := 'Basen';
  FBasenItem.Enabled := False;
  FBasenItem.OnClick := @BasenClick;
  SearchMenu.Add(FBasenItem);

  ListenMenu := TMenuItem.Create(MainMenuControl);
  ListenMenu.Name := 'Listen1';
  ListenMenu.Caption := 'Listen';
  MainMenuControl.Items.Add(ListenMenu);
  FNameListItem := TMenuItem.Create(Self);
  FNameListItem.Name := 'Namensliste1';
  FNameListItem.Caption := 'Namensliste';
  FNameListItem.Enabled := False;
  FNameListItem.OnClick := @NameListClick;
  ListenMenu.Add(FNameListItem);
  FSourceListItem := TMenuItem.Create(Self);
  FSourceListItem.Name := 'Quellenliste1';
  FSourceListItem.Caption := 'Quellenliste';
  FSourceListItem.Enabled := False;
  FSourceListItem.OnClick := @SourceListClick;
  ListenMenu.Add(FSourceListItem);
  FProfessionItem := TMenuItem.Create(Self);
  FProfessionItem.Name := 'Berufsliste1';
  FProfessionItem.Caption := 'Berufsliste';
  FProfessionItem.Enabled := False;
  FProfessionItem.OnClick := @ProfessionListClick;
  ListenMenu.Add(FProfessionItem);
  FHouseNameItem := TMenuItem.Create(Self);
  FHouseNameItem.Name := 'Hofnamenliste1';
  FHouseNameItem.Caption := 'Hofnamenliste';
  FHouseNameItem.Enabled := False;
  FHouseNameItem.OnClick := @HouseNameListClick;
  ListenMenu.Add(FHouseNameItem);

  Kalender1 := TMenuItem.Create(Self);
  Kalender1.Name := 'Kalender1';
  Kalender1.Caption := 'Kalender';
  MainMenuControl.Items.Add(Kalender1);
  KalenderEintrag := TMenuItem.Create(Self);
  KalenderEintrag.Name := 'GregorianischerKalender1';
  KalenderEintrag.Caption := 'Gregorianischer Kalender';
  KalenderEintrag.OnClick := @GregorianischerKalender1Click;
  Kalender1.Add(KalenderEintrag);
  KalenderEintrag := TMenuItem.Create(Self);
  KalenderEintrag.Name := 'FrzRevolutionskalender1';
  KalenderEintrag.Caption := 'Frz.Revolutionskalender';
  KalenderEintrag.OnClick := @FrzRevolutionskalender1Click;
  Kalender1.Add(KalenderEintrag);
  KalenderEintrag := TMenuItem.Create(Self);
  KalenderEintrag.Name := 'Osterberechnung1';
  KalenderEintrag.Caption := 'Osterberechnung';
  KalenderEintrag.OnClick := @Osterberechnung1Click;
  Kalender1.Add(KalenderEintrag);
  KalenderEintrag := TMenuItem.Create(Self);
  KalenderEintrag.Name := 'ChristlicheNamenstage1';
  KalenderEintrag.Caption := 'Christliche Namenstage';
  KalenderEintrag.OnClick := @ChristlicheNamenstage1Click;
  Kalender1.Add(KalenderEintrag);

  FTenantLabel := TLabel.Create(Self);
  FTenantLabel.Name := 'MandantStatus';
  FTenantLabel.Parent := Self;
  FTenantLabel.Align := alTop;
  FTenantLabel.AutoSize := False;
  FTenantLabel.Height := 20;
  FTenantLabel.Layout := tlCenter;
  FTenantLabel.Caption := 'Kein Mandant geöffnet.';
  FTenantLabel.Visible := True;

  FPageControl := TPageControl.Create(Self);
  FPageControl.Name := 'pagWert1';
  FPageControl.Parent := Self;
  FPageControl.Align := alClient;
  FPageControl.Visible := False;

  Tab := AddTab('Auswahl', 'tabAuswahl');
  FAuswahlFrame := TAuswahlFrame.Create(Self);
  FAuswahlFrame.Name := 'AuswahlFrame';
  FAuswahlFrame.Parent := Tab;
  FAuswahlFrame.Align := alClient;

  Tab := AddTab('Bearbeiten', 'tabBearbeiten');
  FBearbeitenFrame := TBearbeitenFrame.Create(Self);
  FBearbeitenFrame.Name := 'BearbeitenFrame';
  FBearbeitenFrame.Parent := Tab;
  FBearbeitenFrame.Align := alClient;

  Tab := AddTab('Details', 'tabDetails');
  FDetailsFrame := TDetailsFrame.Create(Self);
  FDetailsFrame.Name := 'DetailsFrame';
  FDetailsFrame.Parent := Tab;
  FDetailsFrame.Align := alClient;

  Tab := AddTab('Ehen u.a.', 'tabEhenua');
  FEheFrame := TEheFrame.Create(Self);
  FEheFrame.Name := 'EheFrame';
  FEheFrame.Parent := Tab;
  FEheFrame.Align := alClient;

  Tab := AddTab('Geschwister', 'tabGeschwister');
  FGeschwisterFrame := TGeschwisterFrame.Create(Self);
  FGeschwisterFrame.Name := 'GeschwisterFrame';
  FGeschwisterFrame.Parent := Tab;
  FGeschwisterFrame.Align := alClient;

  Tab := AddTab('Text', 'tabText');
  FTextFrame := TTextFrame.Create(Self);
  FTextFrame.Name := 'TextFrame';
  FTextFrame.Parent := Tab;
  FTextFrame.Align := alClient;

  Tab := AddTab('Adresse', 'tabAdresse');
  FAdresseFrame := TAdresseFrame.Create(Self);
  FAdresseFrame.Name := 'AdresseFrame';
  FAdresseFrame.Parent := Tab;
  FAdresseFrame.Align := alClient;

  Tab := AddTab('Bilder', 'tabBilder');
  FBilderGalerieFrame := TBilderGalerieFrame.Create(Self);
  FBilderGalerieFrame.Name := 'BilderGalerieFrame';
  FBilderGalerieFrame.Parent := Tab;
  FBilderGalerieFrame.Align := alClient;
end;

constructor TAHNHauptfenster.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  BuildInterface;
end;

destructor TAHNHauptfenster.Destroy;
begin
  CloseTenant;
  inherited Destroy;
end;

function TAHNHauptfenster.TabForDigit(AKey: Word): TTabSheet;
begin
  case AKey of
    Ord('1'): Result := FTabs[0];
    Ord('2'): Result := FTabs[1];
    Ord('3'): Result := FTabs[2];
    Ord('4'): Result := FTabs[3];
    Ord('5'): Result := FTabs[4];
    Ord('6'): Result := FTabs[5];
    Ord('7'): Result := FTabs[6];
    Ord('8'): Result := FTabs[7];
  else
    Result := nil;
  end;
end;

procedure TAHNHauptfenster.ActivateTab(ATab: TTabSheet);
begin
  if (ATab = nil) or (FPageControl = nil) or not FPageControl.Visible or
    not FPageControl.Enabled or not ATab.Enabled or not ATab.TabVisible or
    (ATab.PageControl <> FPageControl) or
    (FPageControl.ActivePage = ATab) then
    Exit;
  FPageControl.ActivePage := ATab;
end;

procedure TAHNHauptfenster.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Tab: TTabSheet;
begin
  if Shift <> [ssAlt] then Exit;
  Tab := TabForDigit(Key);
  if Tab = nil then Exit;
  Key := 0;
  ActivateTab(Tab);
end;

procedure TAHNHauptfenster.FormShortCut(var Msg: TLMKey;
  var Handled: Boolean);
var
  Key: Word;
begin
  if Handled or (Msg.CharCode = 0) then Exit;
  Key := Msg.CharCode;
  FormKeyDown(Self, Key, KeyDataToShiftState(Msg.KeyData));
  if Key = 0 then
  begin
    Msg.CharCode := 0;
    Handled := True;
  end;
end;

procedure TAHNHauptfenster.NameListClick(Sender: TObject);
var
  Form: TForm28;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TForm28.Create(Self);
  try
    Form.SetViewModel(CreateAHW52NameListViewModel(
      CreateAHW52ConfiguredNameListRepository(FActiveSession)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.SourceListClick(Sender: TObject);
var
  Form: TForm29;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TForm29.Create(Self);
  try
    Form.SetViewModel(CreateAHW52SourceListViewModel(
      CreateAHW52ConfiguredSourceListRepository(FActiveSession)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.ProfessionListClick(Sender: TObject);
var
  Form: TAHW52DerivedListForm;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TAHW52DerivedListForm.Create(Self);
  try
    Form.Caption := 'Berufsliste';
    Form.SetViewModel(CreateAHW52DerivedListViewModel(
      CreateAHW52ConfiguredDerivedListRepository(FActiveSession,
        dlProfession)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.HouseNameListClick(Sender: TObject);
var
  Form: TAHW52DerivedListForm;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TAHW52DerivedListForm.Create(Self);
  try
    Form.Caption := 'Hofnamenliste';
    Form.SetViewModel(CreateAHW52DerivedListViewModel(
      CreateAHW52ConfiguredDerivedListRepository(FActiveSession,
        dlHouseName)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.VetternClick(Sender: TObject);
begin
  if (FActiveModule = nil) or (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  FBearbeitenFrame.ShowRelativesList(True);
end;

procedure TAHNHauptfenster.BasenClick(Sender: TObject);
begin
  if (FActiveModule = nil) or (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  FBearbeitenFrame.ShowRelativesList(False);
end;

procedure TAHNHauptfenster.GregorianischerKalender1Click(Sender: TObject);
var
  Kalender: TForm6;
begin
  Kalender := TForm6.Create(Self);
  try
    Kalender.ViewModel := TGregorianCalendarViewModel.Create;
    Kalender.ShowModal;
  finally
    Kalender.Free;
  end;
end;

procedure TAHNHauptfenster.FrzRevolutionskalender1Click(Sender: TObject);
var
  Kalender: TForm7;
begin
  Kalender := TForm7.Create(Self);
  try
    Kalender.ShowModal;
  finally
    Kalender.Free;
  end;
end;

procedure TAHNHauptfenster.Osterberechnung1Click(Sender: TObject);
var
  Dialog: TForm10;
begin
  Dialog := TForm10.Create(Self);
  try
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.ChristlicheNamenstage1Click(Sender: TObject);
var
  Dialog: TAHW52NameDaysForm;
begin
  Dialog := TAHW52NameDaysForm.Create(Self);
  try
    Dialog.SetSource(CreateAHW52NameDaySource);
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.ExitClick(Sender: TObject);
begin
  Close;
end;

procedure TAHNHauptfenster.BindFrames(ASource: TDataSource;
  AModule: TDataModule2);
var
  Data: IGenealogyDataModule;
begin
  Data := CreateGenealogyDataModuleAdapter(AModule);
  FAuswahlFrame.BindReadOnlySelection(ASource);
  FDetailsFrame.BindReadOnlySelection(ASource);
  FBearbeitenFrame.BindReadOnlyChildren(ASource, AModule);
  FTextFrame.BindReadOnlySelection(ASource, AModule);
  FAdresseFrame.BindReadOnlySelection(ASource, AModule);
  FAuswahlFrame.BindPersonNumberSearch(AModule);
  FDetailsFrame.BindParentNavigation(AModule);
  FBilderGalerieFrame.BindReadOnlySelection(ASource, AModule);
  FBilderGalerieFrame.SetPicturesViewModel(CreateAHW52PicturesViewModel(
    CreatePictureRepositoryFromDataModule(Data)));
  FGeschwisterFrame.BindReadOnlySelection(ASource, AModule);
  FEheFrame.BindSelection(ASource, FRelationshipDataSource,
    CreateAHW52ConfiguredRelationshipsViewModel(ASource, AModule,
      FRelationshipDataSource));
  FDetailsFrame.SetGenealogyDataModule(Data);
  FBearbeitenFrame.SetGenealogyDataModule(Data);
  FDetailsFrame.SetEditNameAction(@EditSelectedPersonName);
  FAuswahlFrame.IndicateReadOnlyDetailsConnected;
end;

procedure TAHNHauptfenster.UnbindFrames;
begin
  if FAuswahlFrame <> nil then FAuswahlFrame.UnbindReadOnlySelection;
  if FDetailsFrame <> nil then
  begin
    FDetailsFrame.SetEditNameAction(nil);
    FDetailsFrame.SetGenealogyDataModule(nil);
    FDetailsFrame.BindReadOnlySelection(nil);
  end;
  if FBearbeitenFrame <> nil then
  begin
    FBearbeitenFrame.SetGenealogyDataModule(nil);
    FBearbeitenFrame.BindReadOnlyChildren(nil, nil);
  end;
  if FTextFrame <> nil then FTextFrame.BindReadOnlySelection(nil, nil);
  if FAdresseFrame <> nil then FAdresseFrame.BindReadOnlySelection(nil, nil);
  if FBilderGalerieFrame <> nil then
  begin
    FBilderGalerieFrame.BindReadOnlySelection(nil, nil);
    FBilderGalerieFrame.SetPicturesViewModel(nil);
  end;
  if FGeschwisterFrame <> nil then
    FGeschwisterFrame.BindReadOnlySelection(nil, nil);
  if FEheFrame <> nil then FEheFrame.BindSelection(nil, nil, nil);
  FRelationshipDataSource := nil;
end;

procedure TAHNHauptfenster.ApplyWindowTitle(const ATitle: string);
begin
  Caption := ATitle;
  Application.Title := ATitle;
end;

procedure TAHNHauptfenster.UpdateTenantDisplay;
begin
  if FActiveModule = nil then
  begin
    ApplyWindowTitle(AHW52DefaultCaption);
    FTenantLabel.Caption := 'Kein Mandant geöffnet.';
    FPageControl.Visible := False;
    FCloseItem.Enabled := False;
    FNameListItem.Enabled := False;
    FSourceListItem.Enabled := False;
    FProfessionItem.Enabled := False;
    FHouseNameItem.Enabled := False;
    if FVetternItem <> nil then FVetternItem.Enabled := False;
    if FBasenItem <> nil then FBasenItem.Enabled := False;
  end
  else
  begin
    ApplyWindowTitle(ReadTenantCaption(ActiveDirectory, AHW52DefaultCaption));
    if FActiveModule.IsConfiguredTenantWritable then
      FTenantLabel.Caption := 'Mandant: ' + ActiveDirectory + ' (bearbeitbar)'
    else
      FTenantLabel.Caption := 'Mandant: ' + ActiveDirectory + ' (nur Lesen)';
    FPageControl.Visible := True;
    FCloseItem.Enabled := True;
    FNameListItem.Enabled := True;
    FSourceListItem.Enabled := True;
    FProfessionItem.Enabled := True;
    FHouseNameItem.Enabled := True;
    if FVetternItem <> nil then FVetternItem.Enabled := True;
    if FBasenItem <> nil then FBasenItem.Enabled := True;
  end;
end;

function TAHNHauptfenster.ActiveDirectory: string;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) or
    (FActiveSession.ActiveModule <> FActiveModule) then
    Exit('');
  Result := FActiveSession.ActiveDirectory;
end;

procedure TAHNHauptfenster.SwitchTenant(const Directory: string);
var
  CandidateSession, OldSession: IConfiguredTenantSession;
  CandidateModule, OldModule: TDataModule2;
  CandidateWriter, OldWriter: IAHW52PersonNameWriter;
  Source: TDataSource;
begin
  if Trim(Directory) = '' then
    raise EInvalidOperation.Create(
      'Für den Mandantenwechsel ist ein Verzeichnis erforderlich.');
  CandidateSession := PrepareConfiguredTenantSession(Application, Directory);
  CandidateModule := CandidateSession.ActiveModule;
  CandidateWriter := CreatePersonNameWriter(CandidateSession);
  OldSession := nil;
  OldModule := nil;
  OldWriter := nil;
  try
    if (FActiveModule <> nil) and (FActiveModule <> CandidateModule) then
    begin
      OldSession := FActiveSession;
      OldModule := FActiveModule;
      OldWriter := FPersonNameWriter;
      DetachTenant;
    end;
    Source := CandidateModule.OpenConfiguredPersonSelection;
    try
      BindFrames(Source, CandidateModule);
    except
      UnbindFrames;
      if OldSession <> nil then
      begin
        Source := OldModule.OpenConfiguredPersonSelection;
        BindFrames(Source, OldModule);
        FActiveSession := OldSession;
        FActiveModule := OldModule;
        FPersonNameWriter := OldWriter;
        OldWriter := nil;
        OldSession := nil;
        OldModule := nil;
        UpdateTenantDisplay;
      end;
      CandidateWriter := nil;
      CandidateSession := nil;
      if CandidateModule <> nil then FreeAndNil(CandidateModule);
      raise;
    end;
    FActiveSession := CandidateSession;
    FActiveModule := CandidateModule;
    FPersonNameWriter := CandidateWriter;
    CandidateWriter := nil;
    CandidateSession := nil;
    CandidateModule := nil;
    OldWriter := nil;
    OldSession := nil;
    if OldModule <> nil then FreeAndNil(OldModule);
    UpdateTenantDisplay;
  except
    CandidateWriter := nil;
    CandidateSession := nil;
    if (CandidateModule <> nil) and (CandidateModule <> FActiveModule) then
      FreeAndNil(CandidateModule);
    raise;
  end;
  if OldModule <> nil then
    FreeAndNil(OldModule);
end;

procedure TAHNHauptfenster.DetachTenant;
begin
  UnbindFrames;
  FPersonNameWriter := nil;
  FActiveModule := nil;
  FActiveSession := nil;
  UpdateTenantDisplay;
end;

procedure TAHNHauptfenster.CloseTenant;
var
  OldModule: TDataModule2;
begin
  if (FActiveModule = nil) and (FActiveSession = nil) then Exit;
  OldModule := FActiveModule;
  DetachTenant;
  if OldModule <> nil then FreeAndNil(OldModule);
end;

function ConfiguredPersonText(AField: TField): string;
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

procedure TAHNHauptfenster.SaveSelectedPersonName(ANumber: LongInt;
  const AExpectedName, AExpectedGiven, AName, AGiven: string);
var
  Module: TDataModule2;
  Source: TDataSource;
begin
  Module := FActiveModule;
  if (FActiveSession = nil) or (Module = nil) then
    raise EPersonNameWrite.Create('Der Mandant ist nicht mehr verfügbar.');
  Source := Module.OpenConfiguredPersonSelection;
  if (Source = nil) or not Module.IsConfiguredPersonSelection(Source) or
    Source.DataSet.IsEmpty or
    (Source.DataSet.FieldByName('Nummer').AsInteger <> ANumber) then
    raise EPersonNameWrite.Create('Die Personenauswahl ist nicht mehr verfügbar.');
  if not Module.CanWriteConfiguredPerson then
    raise EPersonNameWrite.Create('Der Mandant ist schreibgeschützt.');
  if FPersonNameWriter = nil then
    raise EPersonNameWrite.Create('Die Namensänderung ist nicht verfügbar.');
  FPersonNameWriter.Save(ANumber, AExpectedName, AExpectedGiven, AName, AGiven);
  try
    Module.RefreshConfiguredPersonSelection(Source, ANumber);
  except
    on E: Exception do
      raise EPersonNameWrite.CreateFmt(
        'Der Name wurde gespeichert, aber die Anzeige konnte nicht aktualisiert werden: %s',
        [E.Message]);
  end;
end;

procedure TAHNHauptfenster.EditSelectedPersonName(Sender: TObject);
var
  Module: TDataModule2;
  Data: TDataSet;
  Number: LongInt;
  OriginalName, OriginalGiven, NewName, NewGiven: string;
begin
  try
    Module := FActiveModule;
    if Module = nil then
      raise EPersonNameWrite.Create('Kein Mandant geöffnet.');
    Data := Module.OpenConfiguredPersonSelection.DataSet;
    if (Data = nil) or not Data.Active or Data.IsEmpty then
      raise EPersonNameWrite.Create('Keine Person ausgewählt.');
    Number := Data.FieldByName('Nummer').AsInteger;
    OriginalName := ConfiguredPersonText(Data.FieldByName('Name'));
    OriginalGiven := ConfiguredPersonText(Data.FieldByName('Vornamen'));
    NewName := OriginalName;
    NewGiven := OriginalGiven;
    if not InputQuery('Namen ändern', 'Name:', NewName) then Exit;
    if not InputQuery('Namen ändern', 'Vornamen:', NewGiven) then Exit;
    if (NewName = OriginalName) and (NewGiven = OriginalGiven) then Exit;
    SaveSelectedPersonName(Number, OriginalName, OriginalGiven, NewName, NewGiven);
  except
    on E: Exception do
      MessageDlg('Namensänderung: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.SwitchTenantClick(Sender: TObject);
var
  Dialog: TSelectDirectoryDialog;
begin
  Dialog := TSelectDirectoryDialog.Create(Self);
  try
    Dialog.Title := 'Mandant auswählen';
    if not Dialog.Execute then Exit;
    try
      SwitchTenant(Dialog.FileName);
    except
      on E: Exception do
        MessageDlg('Der Mandant konnte nicht geöffnet werden: ' + E.Message,
          mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.CloseTenantClick(Sender: TObject);
begin
  try
    CloseTenant;
  except
    on E: Exception do
      MessageDlg('Der Mandant konnte nicht geschlossen werden: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

end.
