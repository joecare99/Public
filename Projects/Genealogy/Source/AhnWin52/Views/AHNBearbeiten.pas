unit AHNBearbeiten;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, LCLType, Forms, Controls, ComCtrls,
  Menus, ExtCtrls, StdCtrls, Buttons, Grids, DbCtrls, DBGrids, DB, AHNDatenmodul,
  GenealogyDataModuleAccess, AHNTextHint, AHNCodeCombo, AHNAnzeigeVM,
  AHNVirtuelleEditoren,
  AHW52PictureGalleryContracts, AHW52PersonEditViewModel, AHNErgebnislisteVM,
  AHNPersonenlisteVertrag, AHNPersonenBezeichnung;

type
  TChildrenDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TPersonEditTabHostAction = (
    peaTabSheet2Enter);

  TPersonEditTabHostActionEvent = procedure(Sender: TObject;
    Action: TPersonEditTabHostAction) of object;

  TBearbeitenFrame = class(TFrame)
  published
    shpWert3: TShape;
    lblName: TLabel;
    lblVornamen: TLabel;
    lblNr: TLabel;
    lblWert6: TLabel;
    lblWert7: TLabel;
    shpWert2: TShape;
    lblID: TLabel;
    lblVater: TLabel;
    lblMutter: TLabel;
    lblGeb: TLabel;
    lblGet: TLabel;
    lblGest: TLabel;
    lblBest: TLabel;
    lblWert18: TLabel;
    lblWert19: TLabel;
    lblWert20: TLabel;
    lblWochentagGeburt: TLabel;
    lblWochentagTaufe: TLabel;
    lblWochentagTod: TLabel;
    lblWochentagBeerdigung: TLabel;
    lblBekenntnis: TLabel;
    imgPersonenbild: TImage;
    lblBeruf: TLabel;
    lblProperty: TLabel;
    lblGeschlecht: TLabel;
    lblWert79: TLabel;
    dbtNummer: TDBText;
    lblAdoptv: TLabel;
    lblWert81: TLabel;
    lblFamilienname: TLabel;
    shpFamiliennameWarnung: TShape;
    edtAdoptivVater: TEdit;
    memKommentar: TMemo;
    dbnPersonen: TDBNavigator;
    dbeVornamen: TTextHintDBEdit;
    dbeFamilienname: TPersonenFamiliennameEdit;
    dbeBeruf: TTextHintDBEdit;
    grdVerbindungen: TStringGrid;
    grdKinder: TStringGrid;
    dbeIDNR: TTextHintDBEdit;
    dbeHausname: TTextHintDBEdit;
    edtName: TEdit;
    dbeGeschlecht: TGeschlechtComboBox;
    dbeGebtag: TDatumTagComboBox;
    dbeGebmonat: TTextHintDBEdit;
    dbeGebjahr: TTextHintDBEdit;
    dbeTauftag: TDatumTagComboBox;
    dbeTaufmonat: TTextHintDBEdit;
    dbeTaufjahr: TTextHintDBEdit;
    dbeSttag: TDatumTagComboBox;
    dbeStmonat: TTextHintDBEdit;
    dbeStjahr: TTextHintDBEdit;
    dbeBegtag: TDatumTagComboBox;
    dbeBegmonat: TTextHintDBEdit;
    dbeBegjahr: TTextHintDBEdit;
    dbeAlter: TTextHintDBEdit;
    dbcLebt: TDBCheckBox;
    updWert1: TUpDown;
    dbeNummer: TDBEdit;
    dbcReligion: TReligionComboBox;
    dbgPersonen: TDBGrid;
    dbcKistat: TAdoptionComboBox;
    cmbWert4: TComboBox;
    cmbWert6: TTextHintDBComboBox;
    cmbWert7: TTextHintDBComboBox;
    cmbWert8: TTextHintDBComboBox;
    cmbWert9: TTextHintDBComboBox;
    edtAdoptivMutter: TEdit;
    grdListe: TStringGrid;
    edtVorname: TEdit;
    procedure dbnPersonenBeforeAction(Sender: TObject; Button: TDBNavButtonType);
    procedure dbnPersonenClick(Sender: TObject; Button: TDBNavButtonType);
    procedure VornamenVerlassen(Sender: TObject);
    procedure BerufVerlassen(Sender: TObject);
    procedure VerbindungenDoppelklick(Sender: TObject);
    procedure KinderDoppelklick(Sender: TObject);
    procedure dbeIDNRMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HofnameVerlassen(Sender: TObject);
    procedure ElternDoppelklick(Sender: TObject);
    procedure GeschlechtVerlassen(Sender: TObject);
    procedure DatumVerlassen(Sender: TObject);
    procedure LebensstatusVerlassen(Sender: TObject);
    procedure updWert1Click(Sender: TObject; Button: TUDBtnType);
    procedure NummerAenderung(Sender: TObject);
    procedure dbgPersonenDblClick(Sender: TObject);
    procedure dbgPersonenExit(Sender: TObject);
    procedure dbgPersonenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AdoptionsartGeaendert(Sender: TObject);
    procedure AdoptionsartVerlassen(Sender: TObject);
    procedure cmbWert4DblClick(Sender: TObject);
    procedure NameOderOrtVerlassen(Sender: TObject);
    procedure ListenDoppelklick(Sender: TObject);
    procedure ListenTastendruck(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ListenMausTasteDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TabSheet2Enter(Sender: TObject);
    procedure TabSheet2Exit(Sender: TObject);
    procedure TabSheet2Show(Sender: TObject);
  private
    FOnHostAction: TPersonEditTabHostActionEvent;
    FOnSaveRequested: TNotifyEvent;
    FChildrenLink: TChildrenDataLink;
    FChildrenModule: TDataModule2;
    FGenealogyDataModule: IGenealogyDataModule;
    FChildrenRows: TConfiguredChildren;
    FPartnerships: TConfiguredPartnerships;
    FChildrenClickRow: Integer;
    FSelectingChild: Boolean;
    FPersonContext: TMemo;
    FNameEdit: TEdit;
    FAdoptFatherEdit, FAdoptMotherEdit: TEdit;
    FChildGrid: TStringGrid;
    FChildCaption: TLabel;
    FListCloseButton: TSpeedButton;
    FListNumbers: array of LongInt;
    FListClickRow: Integer;
    FErgebnisliste: TErgebnislisteViewModel;
    FVisualsReady: Boolean;
    FParentTotalWidth, FParentHalfWidth: Integer;
    FEditImages: TAHW52EditPictureImages;
    FImageIndex, FImagePersonNumber: LongInt;
    FImageLoaded: Boolean;
    FViewModel: TAHW52PersonEditViewModel;
    procedure OpenJumpTarget(ANumber: LongInt);
    procedure OpenParentJump(AIndex: Integer);
    procedure OpenPartnershipJump(ARow: Integer);
    procedure ElternKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure grdVerbindungenKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure UpdateReadOnlyPersonImage;
    procedure ClearReadOnlyPersonImage;
    procedure LoadReadOnlyImageEntry(AIndex: Integer);
    function GetReadOnlyChildrenMode: Boolean;
    procedure ClearChildren;
    procedure ClearVisualChildGrid;
    procedure SetupReadOnlyVisuals;
    procedure ConfigureReadOnlyFields(ASource: TDataSource);
    procedure UpdateReadOnlyVisualFields;
    procedure UpdateReadOnlyParentFields;
    procedure UpdateReadOnlyConnections;
    procedure UpdateReadOnlyChildren(Sender: TObject);
    procedure UpdatePersonContext;
    procedure LayoutReadOnlyChildren;
    procedure AktualisiereSpaltenbreiten;
    procedure ReadOnlyChildrenResize(Sender: TObject);
    procedure ListenSchliessenClick(Sender: TObject);
    procedure SelectRelativeRow(ARow: Integer);
    procedure ClearRelativesList;
    procedure SelectChild(AGrid: TStringGrid; ARow: Integer);
    procedure ChildMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ChildDblClick(Sender: TObject);
    procedure ChildKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function GetFatherSearchText: string;
    function GetMotherSearchText: string;
    procedure FocusControl(Target: TWinControl);
    procedure RequirePlaceSearchGrid;
    procedure ZeigeErgebniszeile(const AZeile: TErgebnisRasterzeile);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetGenealogyDataModule(
      const ADataModule: IGenealogyDataModule);
    procedure BindReadOnlyChildren(ASource: TDataSource;
      AModule: TDataModule2);
    procedure ShowRelativesList(AMale: Boolean);
    procedure VerwerfeListenSprungdaten;
    procedure BereitePersonenlistenRasterVor;
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    function ListenSprungnummer(AZeile: Integer;
      out ANummer: Integer): Boolean;
    procedure SetzeListenSprungnummer(AZeile, ANummer: Integer);
    function FuegeBeziehungszeileHinzu(ANummer: Integer;
      const AName, AVornamen: string): Integer;
    function FuegePlausibilitaetszeileHinzu(ANummer: Integer;
      const AMeldung: string): Integer;
    procedure OeffneMarkierteEinzelperson;
    procedure FocusPrimaryField;
    procedure ShowSearchGrid;
    procedure ResetPlaceSearchGrid;
    procedure SetPlaceSearchHeader(const Header: string);
    procedure AppendPlaceSearchGridRow(const TextCol0, TextCol1, TextCol2,
      TextCol3: string; var RowIndex: Integer);
    procedure ShowProgress;
    procedure ZeigeFortschritt;
    procedure SetzeFortschrittswert(const AWert: string);
    procedure VerbergeFortschritt;
    procedure AppendSearchGridRow(const TextCol0, TextCol1: string;
      var RowIndex: Integer);
    procedure SetContextMenus(APartner, AChild, AFather,
      AMother: TPopupMenu);
    function SelectedChildNumber(out ANumber: LongInt): Boolean;
    function SelectedPartnershipNumber(out ANumber: LongInt): Boolean;
    function SelectedPictureSlot: Integer;
    procedure RefreshPersonPicture;
    property OnHostAction: TPersonEditTabHostActionEvent
      read FOnHostAction write FOnHostAction;
    property OnSaveRequested: TNotifyEvent
      read FOnSaveRequested write FOnSaveRequested;
    property FatherSearchText: string read GetFatherSearchText;
    property MotherSearchText: string read GetMotherSearchText;
    property ReadOnlyChildrenMode: Boolean read GetReadOnlyChildrenMode;
    property ViewModel: TAHW52PersonEditViewModel read FViewModel;
  end;

function FormatReadOnlyPersonContext(ADataSet: TDataSet): string;

implementation

uses
  AHW52LegacySharedState, DateWeekdayAbbreviation, Dialogs, AHW52Profil;

{$R *.lfm}
{$WARN 5024 OFF}

function DataSetHasField(ADataSet: TDataSet; const AFieldName: string): Boolean;
begin
  Result := (ADataSet <> nil) and ADataSet.Active and
    (ADataSet.FindField(AFieldName) <> nil);
end;

function DataSetFieldText(ADataSet: TDataSet; const AFieldName: string): string;
var
  Field: TField;
  I: Integer;
begin
  Result := '';
  if not DataSetHasField(ADataSet, AFieldName) then Exit;
  Field := ADataSet.FindField(AFieldName);
  if Field.IsNull then Exit;
  if not (Field.DataType in [ftString, ftFixedChar, ftWideString,
    ftFixedWideChar, ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]) then
    Exit;
  Result := TrimRight(Field.AsString);
  if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
    for I := 1 to Length(Result) do
      if Ord(Result[I]) > 127 then
      begin
        Result := '(Zeichenkodierung nicht unterstützt)';
        Break;
      end;
end;

procedure BindReadOnlyDBEdit(AControl: TDBEdit; ASource: TDataSource;
  const AFieldName: string);
begin
  if AControl = nil then Exit;
  AControl.ReadOnly := True;
  AControl.Enabled := True;
  if (ASource <> nil) and (ASource.DataSet <> nil) and
    ASource.DataSet.Active and
    (ASource.DataSet.FindField(AFieldName) <> nil) then
  begin
    AControl.DataField := AFieldName;
    AControl.DataSource := ASource;
  end
  else
  begin
    AControl.DataSource := nil;
    AControl.Text := '';
  end;
end;

procedure BindReadOnlyDBCombo(AControl: TDBComboBox; ASource: TDataSource;
  const AFieldName: string);
begin
  if AControl = nil then Exit;
  if AControl is TCodeComboBox then
    TCodeComboBox(AControl).EintraegeAktualisieren
  else
    AControl.Style := csDropDown;
  AControl.ReadOnly := True;
  AControl.Enabled := True;
  if (ASource <> nil) and (ASource.DataSet <> nil) and
    ASource.DataSet.Active and
    (ASource.DataSet.FindField(AFieldName) <> nil) then
  begin
    AControl.DataField := AFieldName;
    AControl.DataSource := ASource;
  end
  else
  begin
    AControl.DataSource := nil;
    AControl.Text := '';
  end;
end;

function FormatReadOnlyParent(const AInfo: TConfiguredParentInfo): string;
var
  Name, BirthYear, DeathYear, Beruf, Ort: string;
begin
  case AInfo.Status of
    cprFound:
      begin
        ErzeugePersonenKursbezeichnung(AInfo.Surname, AInfo.GivenNames,
          AInfo.Familienname, AInfo.BirthYear, AInfo.BaptismYear,
          AInfo.DeathYear, AInfo.BurialYear, AInfo.Beruf, AInfo.Lebensort,
          AInfo.Sterbeort, AInfo.Geburtsort, Name, BirthYear, DeathYear,
          Beruf, Ort);
        Result := Trim(IntToStr(AInfo.Number) + ' ' + Name) +
          PersonenKursZusatz(BirthYear, DeathYear, Beruf, Ort);
        if Result = '' then Result := IntToStr(AInfo.Number);
      end;
    cprNotFound: Result := IntToStr(AInfo.Number) + ' (nicht gefunden)';
    cprAmbiguous: Result := IntToStr(AInfo.Number) + ' (mehrdeutig)';
    cprInvalid: Result := '(ungültiger Verweis)';
    else Result := '';
  end;
end;

function FormatReadOnlyAdoptiveParent(
  const AInfo: TConfiguredParentInfo): string;
begin
  if AInfo.Status = cprFound then
    Result := 'A: ' + FormatReadOnlyParent(AInfo)
  else if AInfo.Number > 0 then
    Result := 'A: ' + IntToStr(AInfo.Number) + ' ?'
  else if AInfo.Status = cprInvalid then
    Result := 'A: (ungültiger Verweis)'
  else
    Result := '';
end;

function FormatReadOnlyPersonContext(ADataSet: TDataSet): string;
var
  Lines: TStringList;

  function FieldValue(const Name: string; IsNumber: Boolean): string;
  var
    Field: TField;
    I: Integer;
  begin
    Field := ADataSet.FindField(Name);
    if Field = nil then Exit('(Feld nicht verfügbar)');
    if IsNumber then
    begin
      if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
        ftLargeint]) then Exit('(Feldtyp nicht unterstützt)');
    end
    else if not (Field is TStringField) then
      Exit('(Feldtyp nicht unterstützt)');
    if Field.IsNull then Exit('(nicht eingetragen)');
    Result := TrimRight(Field.AsString);
    if Result = '' then Exit('(nicht eingetragen)');
    if not IsNumber and (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          Exit('(Zeichenkodierung nicht unterstützt)');
  end;

begin
  Lines := TStringList.Create;
  try
    Lines.Add('Ausgewählte Person (nur Lesen)');
    if (ADataSet = nil) or not ADataSet.Active or ADataSet.IsEmpty then
      Lines.Add('Keine Person ausgewählt.')
    else
    begin
      Lines.Add('Nummer: ' + FieldValue('Nummer', True));
      Lines.Add('Name: ' + FieldValue('Name', False));
      Lines.Add('Vornamen: ' + FieldValue('Vornamen', False));
    end;
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TChildrenDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TChildrenDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

constructor TBearbeitenFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FViewModel := TAHW52PersonEditViewModel.Create;
  FErgebnisliste := TErgebnislisteViewModel.Create;
end;

destructor TBearbeitenFrame.Destroy;
begin
  if FChildrenModule <> nil then FChildrenModule.RemoveFreeNotification(Self);
  FreeAndNil(FErgebnisliste);
  FreeAndNil(FChildrenLink);
  FreeAndNil(FViewModel);
  inherited Destroy;
end;

procedure TBearbeitenFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FChildrenModule) then
  begin
    FChildrenModule := nil;
    FGenealogyDataModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyChildren(Self);
  end;
end;

procedure TBearbeitenFrame.SetGenealogyDataModule(
  const ADataModule: IGenealogyDataModule);
begin
  FGenealogyDataModule := ADataModule;
  if (FChildrenLink <> nil) and not (csDestroying in ComponentState) then
    UpdateReadOnlyChildren(Self);
end;

function TBearbeitenFrame.GetReadOnlyChildrenMode: Boolean;
begin
  Result := FChildrenLink <> nil;
end;

procedure TBearbeitenFrame.ClearChildren;
var
  Col, Row: Integer;
begin
  FChildrenRows := nil;
  FChildrenClickRow := -1;
  for Row := 1 to grdKinder.RowCount - 1 do
    for Col := 0 to grdKinder.ColCount - 1 do
      grdKinder.Cells[Col, Row] := '';
  grdKinder.RowCount := 2;
end;

procedure TBearbeitenFrame.SetupReadOnlyVisuals;
var
  I, TotalWidth, HalfWidth: Integer;

  procedure ShowControl(C: TControl);
  begin
    if C <> nil then
    begin
      C.Visible := True;
      C.Enabled := True;
    end;
  end;

  procedure ShowEdit(C: TDBEdit);
  begin
    if C <> nil then
    begin
      ShowControl(C);
      C.ReadOnly := True;
      C.TabStop := False;
    end;
  end;

  procedure ShowCodeCombo(C: TCodeComboBox);
  begin
    if C <> nil then
    begin
      ShowControl(C);
      C.EintraegeAktualisieren;
      C.ReadOnly := True;
      C.TabStop := False;
    end;
  end;

  procedure ShowCombo(C: TDBComboBox; const AHint: string);
  begin
    if C <> nil then
    begin
      ShowControl(C);
      C.Style := csDropDown;
      C.ReadOnly := True;
      C.TabStop := False;
      C.TextHint := AHint;
      C.Height := dbeBeruf.Height;
    end;
  end;

  procedure PrepareGrid(AGrid: TStringGrid; const AHint: string);
  begin
    AGrid.FixedCols := 0;
    AGrid.FixedRows := 0;
    AGrid.ColCount := 6;
    AGrid.RowCount := 1;
    AGrid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine,
      goRowSelect];
    AGrid.Font.Assign(dbeBeruf.Font);
    AGrid.TitleFont.Assign(dbeBeruf.Font);
    AGrid.Color := clWindow;
    AGrid.ScrollBars := ssVertical;
    AGrid.PopupMenu := nil;
    AGrid.Hint := AHint;
    AGrid.ShowHint := AHint <> '';
    AGrid.TabStop := False;
  end;

begin
  if FVisualsReady then Exit;
  FVisualsReady := True;
  for I := 0 to ControlCount - 1 do
  begin
    Controls[I].Visible := False;
    Controls[I].Enabled := False;
  end;

  ShowControl(shpWert2);
  ShowControl(shpWert3);
  ShowControl(lblName);
  ShowControl(lblVornamen);
  ShowControl(lblBeruf);
  ShowControl(lblGeschlecht);
  ShowControl(lblNr);
  ShowControl(lblWert6);
  ShowControl(lblID);
  ShowControl(lblProperty);
  ShowControl(lblVater);
  ShowControl(lblMutter);
  ShowControl(lblGeb);
  ShowControl(lblGet);
  ShowControl(lblGest);
  ShowControl(lblBest);
  ShowControl(lblBekenntnis);
  ShowControl(lblAdoptv);
  lblProperty.Caption := 'Besitz /'#13#10'Hofname:';
  ShowControl(edtName);
  edtName.ReadOnly := True;
  edtName.TabStop := True;
  edtName.OnDblClick := @ElternDoppelklick;
  edtName.OnKeyDown := @ElternKeyDown;
  ShowControl(edtVorname);
  edtVorname.ReadOnly := True;
  edtVorname.TabStop := True;
  edtVorname.OnDblClick := @ElternDoppelklick;
  edtVorname.OnKeyDown := @ElternKeyDown;
  ShowControl(imgPersonenbild);
  imgPersonenbild.Stretch := True;
  imgPersonenbild.Picture.Graphic := nil;
  updWert1.Visible := False;
  updWert1.Min := 0;
  updWert1.Max := 100;
  updWert1.Position := 0;
  updWert1.OnClick := @updWert1Click;
  FEditImages := nil;
  FImageIndex := -1;
  FImageLoaded := False;
  FImagePersonNumber := 0;
  ShowControl(dbtNummer);
  ShowControl(dbnPersonen);
  dbnPersonen.Options := [];
  dbnPersonen.VisibleButtons := [nbFirst, nbPrior, nbNext, nbLast];
  dbnPersonen.DataSource := nil;

  ShowEdit(dbeVornamen);
  ShowEdit(dbeFamilienname);
  ShowEdit(dbeFamilienname);
  ShowEdit(dbeBeruf);
  ShowEdit(dbeAlter);
  ShowEdit(dbeIDNR);
  ShowEdit(dbeHausname);
  ShowCodeCombo(dbeGeschlecht);
  ShowCodeCombo(dbeGebtag);
  ShowEdit(dbeGebmonat);
  ShowEdit(dbeGebjahr);
  ShowCodeCombo(dbeTauftag);
  ShowEdit(dbeTaufmonat);
  ShowEdit(dbeTaufjahr);
  ShowCodeCombo(dbeSttag);
  ShowEdit(dbeStmonat);
  ShowEdit(dbeStjahr);
  ShowCodeCombo(dbeBegtag);
  ShowEdit(dbeBegmonat);
  ShowEdit(dbeBegjahr);

  ShowCodeCombo(dbcReligion);
  dbcReligion.TextHint := '';
  ShowCodeCombo(dbcKistat);
  ShowControl(dbcLebt);
  dbcLebt.ReadOnly := True;
  dbcLebt.TabStop := False;

  ShowCombo(cmbWert6, 'Geburtsort eingeben');
  ShowCombo(cmbWert7, 'Taufort eingeben');
  ShowCombo(cmbWert8, 'Sterbeort eingeben');
  ShowCombo(cmbWert9, 'Bestattungsort eingeben');

  ShowControl(grdVerbindungen);
  PrepareGrid(grdVerbindungen, 'Einfügen/entfernen mit rechter Maustaste');
  grdVerbindungen.TabStop := True;
  grdVerbindungen.OnDblClick := @VerbindungenDoppelklick;
  grdVerbindungen.OnKeyDown := @grdVerbindungenKeyDown;

  FNameEdit := TTextHintEdit.Create(Self);
  FNameEdit.Name := 'ReadOnlyNameEdit';
  FNameEdit.Parent := Self;
  FNameEdit.Font.Assign(cmbWert4.Font);
  FNameEdit.TextHint := 'Name eingeben';
  FNameEdit.ReadOnly := True;
  FNameEdit.TabStop := True;
  FNameEdit.SetBounds(cmbWert4.Left, cmbWert4.Top, cmbWert4.Width,
    dbeVornamen.Height - 4);
  FNameEdit.Visible := True;

  TotalWidth := shpWert3.Left + shpWert3.Width - 4 - edtName.Left;
  HalfWidth := (TotalWidth - 4) div 2;
  FParentTotalWidth := TotalWidth;
  FParentHalfWidth := HalfWidth;
  edtName.Width := TotalWidth;
  edtVorname.Width := TotalWidth;
  FAdoptFatherEdit := TEdit.Create(Self);
  FAdoptFatherEdit.Name := 'ReadOnlyAdoptFatherEdit';
  FAdoptFatherEdit.Parent := Self;
  FAdoptFatherEdit.Font.Assign(edtName.Font);
  FAdoptFatherEdit.ReadOnly := True;
  FAdoptFatherEdit.TabStop := True;
  FAdoptFatherEdit.ShowHint := True;
  FAdoptFatherEdit.SetBounds(edtName.Left + HalfWidth + 4, edtName.Top,
    TotalWidth - HalfWidth - 4, edtName.Height);
  FAdoptFatherEdit.OnDblClick := @ElternDoppelklick;
  FAdoptFatherEdit.OnKeyDown := @ElternKeyDown;
  FAdoptFatherEdit.Visible := False;
  FAdoptMotherEdit := TEdit.Create(Self);
  FAdoptMotherEdit.Name := 'ReadOnlyAdoptMotherEdit';
  FAdoptMotherEdit.Parent := Self;
  FAdoptMotherEdit.Font.Assign(edtVorname.Font);
  FAdoptMotherEdit.ReadOnly := True;
  FAdoptMotherEdit.TabStop := True;
  FAdoptMotherEdit.ShowHint := True;
  FAdoptMotherEdit.SetBounds(edtVorname.Left + HalfWidth + 4, edtVorname.Top,
    TotalWidth - HalfWidth - 4, edtVorname.Height);
  FAdoptMotherEdit.OnDblClick := @ElternDoppelklick;
  FAdoptMotherEdit.OnKeyDown := @ElternKeyDown;
  FAdoptMotherEdit.Visible := False;

  FChildCaption := TLabel.Create(Self);
  FChildCaption.Name := 'ReadOnlyChildCaption';
  FChildCaption.Parent := Self;
  FChildCaption.Font.Assign(lblWert7.Font);
  FChildCaption.AutoSize := True;
  FChildCaption.Caption := 'Keine Kinder';
  FChildCaption.SetBounds(lblWert7.Left, lblWert7.Top, lblWert7.Width, lblWert7.Height);
  FChildCaption.Visible := True;

  FChildGrid := TStringGrid.Create(Self);
  FChildGrid.Name := 'ReadOnlyChildGrid';
  FChildGrid.Parent := Self;
  FChildGrid.SetBounds(grdKinder.Left, grdKinder.Top, grdKinder.Width,
    grdKinder.Height);
  PrepareGrid(FChildGrid,
    'A = adoptiert; Entfernen von A und Umsortieren ergänzter Zeilen gesperrt');
  FChildGrid.DefaultRowHeight := dbeVornamen.Height - 2;
  FChildGrid.TabStop := True;
  FChildGrid.OnMouseDown := @ChildMouseDown;
  FChildGrid.OnDblClick := @ChildDblClick;
  FChildGrid.OnKeyDown := @ChildKeyDown;
  FChildGrid.Visible := True;

  grdListe.FixedCols := 0;
  grdListe.FixedRows := 0;
  grdListe.ColCount := 4;
  grdListe.RowCount := 1;
  grdListe.Options := [goFixedVertLine, goFixedHorzLine, goVertLine,
    goHorzLine, goRangeSelect];
  grdListe.PopupMenu := nil;
  grdListe.Visible := False;

  FListCloseButton := TSpeedButton.Create(Self);
  FListCloseButton.Name := 'CloseRelativesButton';
  FListCloseButton.Parent := grdListe;
  FListCloseButton.Caption := 'X';
  FListCloseButton.Hint := 'Liste schließen';
  FListCloseButton.ShowHint := True;
  FListCloseButton.Flat := True;
  FListCloseButton.SetBounds(grdListe.ClientWidth - 24, 0, 24, 22);
  FListCloseButton.Anchors := [akTop, akRight];
  FListCloseButton.OnClick := @ListenSchliessenClick;
  FListCloseButton.Visible := True;

  FPersonContext := TMemo.Create(Self);
  FPersonContext.Name := 'ReadOnlyPersonContext';
  FPersonContext.Parent := Self;
  FPersonContext.Font.Assign(Screen.MenuFont);
  FPersonContext.ReadOnly := True;
  FPersonContext.ScrollBars := ssAutoVertical;
  FPersonContext.Visible := False;

  lblWert6.Caption := 'Keine Verbindung';
  lblWert7.Visible := False;
  lblWert7.Font.Assign(Screen.MenuFont);
  lblWert7.AutoSize := True;
  grdKinder.Visible := False;
  grdKinder.DefaultRowHeight := dbeVornamen.Height - 2;
  grdKinder.ColCount := 3;
  grdKinder.RowCount := 2;
  grdKinder.FixedCols := 0;
  grdKinder.FixedRows := 1;
  grdKinder.Cells[0, 0] := 'Nr.';
  grdKinder.Cells[1, 0] := 'Name';
  grdKinder.Cells[2, 0] := 'Elternverweis';
  grdKinder.PopupMenu := nil;
  grdKinder.ShowHint := False;
  grdKinder.TabStop := True;
  grdKinder.OnMouseDown := @ChildMouseDown;
  grdKinder.OnDblClick := @ChildDblClick;
  grdKinder.OnKeyDown := @ChildKeyDown;
  grdKinder.Options := grdKinder.Options - [goEditing, goRowMoving];
  OnResize := @ReadOnlyChildrenResize;
  LayoutReadOnlyChildren;
end;

procedure TBearbeitenFrame.BindReadOnlyChildren(ASource: TDataSource;
  AModule: TDataModule2);
begin
  if (ASource <> nil) and
    ((AModule = nil) or (ASource.DataSet = nil) or
     not ASource.DataSet.Active or ASource.AutoEdit or ASource.DataSet.CanModify) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FChildrenLink = nil then
  begin
    FChildrenLink := TChildrenDataLink.Create;
    FChildrenLink.ReadOnly := True;
    FChildrenLink.OnChange := @UpdateReadOnlyChildren;
    SetupReadOnlyVisuals;
  end;
  FChildrenLink.DataSource := nil;
  if FChildrenModule <> nil then FChildrenModule.RemoveFreeNotification(Self);
  FChildrenModule := AModule;
  if AModule = nil then FGenealogyDataModule := nil;
  if FChildrenModule <> nil then FChildrenModule.FreeNotification(Self);
  FChildrenLink.OnChange := nil;
  try
    FChildrenLink.DataSource := ASource;
    ConfigureReadOnlyFields(ASource);
  finally
    FChildrenLink.OnChange := @UpdateReadOnlyChildren;
  end;
  UpdateReadOnlyChildren(Self);
end;

procedure TBearbeitenFrame.SetContextMenus(APartner, AChild, AFather,
  AMother: TPopupMenu);
begin
  if grdVerbindungen <> nil then grdVerbindungen.PopupMenu := APartner;
  if grdKinder <> nil then grdKinder.PopupMenu := AChild;
  if FChildGrid <> nil then FChildGrid.PopupMenu := AChild;
  if edtName <> nil then edtName.PopupMenu := AFather;
  if FNameEdit <> nil then FNameEdit.PopupMenu := AFather;
  if edtVorname <> nil then edtVorname.PopupMenu := AMother;
end;

function TBearbeitenFrame.SelectedChildNumber(out ANumber: LongInt): Boolean;
var
  Index: Integer;
begin
  ANumber := 0;
  if FViewModel = nil then Exit(False);
  if (FChildGrid <> nil) and FChildGrid.Visible then
    Index := FChildGrid.Row
  else
    Index := grdKinder.Row - 1;
  if (Index < 0) or (Index >= Length(FChildrenRows)) then Exit(False);
  if FChildrenRows[Index].IsAdoptive then Exit(False);
  if not FViewModel.KinderSprung(Index, ANumber) then
  begin
    ANumber := 0;
    Exit(False);
  end;
  Result := ANumber > 0;
end;

function TBearbeitenFrame.SelectedPartnershipNumber(
  out ANumber: LongInt): Boolean;
begin
  ANumber := 0;
  if (FViewModel = nil) or (grdVerbindungen = nil) then Exit(False);
  if not FViewModel.VerbindungsSprung(grdVerbindungen.Row, ANumber) then
  begin
    ANumber := 0;
    Exit(False);
  end;
  Result := ANumber > 0;
end;

procedure TBearbeitenFrame.ConfigureReadOnlyFields(ASource: TDataSource);
begin
  if not FVisualsReady then Exit;
  ClearReadOnlyPersonImage;
  dbnPersonen.DataSource := ASource;
  dbnPersonen.Enabled := ASource <> nil;
  if (ASource <> nil) and DataSetHasField(ASource.DataSet, 'Nummer') then
  begin
    dbtNummer.DataField := 'Nummer';
    dbtNummer.DataSource := ASource;
  end
  else
  begin
    dbtNummer.DataSource := nil;
    dbtNummer.Caption := '';
  end;

  BindReadOnlyDBEdit(dbeVornamen, ASource, 'Vornamen');
  BindReadOnlyDBEdit(dbeFamilienname, ASource, 'Namex');
  BindReadOnlyDBEdit(dbeFamilienname, ASource, 'Namex');
  BindReadOnlyDBEdit(dbeBeruf, ASource, 'Beruf');
  BindReadOnlyDBEdit(dbeHausname, ASource, 'Hausname');
  BindReadOnlyDBCombo(dbeGeschlecht, ASource, 'Geschlecht');
  BindReadOnlyDBCombo(dbeGebtag, ASource, 'Gebtag');
  BindReadOnlyDBEdit(dbeGebmonat, ASource, 'Gebmonat');
  BindReadOnlyDBEdit(dbeGebjahr, ASource, 'Gebjahr');
  BindReadOnlyDBCombo(dbeTauftag, ASource, 'Tauftag');
  BindReadOnlyDBEdit(dbeTaufmonat, ASource, 'Taufmonat');
  BindReadOnlyDBEdit(dbeTaufjahr, ASource, 'Taufjahr');
  BindReadOnlyDBCombo(dbeSttag, ASource, 'Sttag');
  BindReadOnlyDBEdit(dbeStmonat, ASource, 'Stmonat');
  BindReadOnlyDBEdit(dbeStjahr, ASource, 'Stjahr');
  BindReadOnlyDBCombo(dbeBegtag, ASource, 'Begtag');
  BindReadOnlyDBEdit(dbeBegmonat, ASource, 'Begmonat');
  BindReadOnlyDBEdit(dbeBegjahr, ASource, 'Begjahr');
  BindReadOnlyDBEdit(dbeAlter, ASource, 'Alter');
  BindReadOnlyDBEdit(dbeIDNR, ASource, 'IDNR');
  BindReadOnlyDBCombo(cmbWert6, ASource, 'Gebort');
  BindReadOnlyDBCombo(cmbWert7, ASource, 'Taufort');
  BindReadOnlyDBCombo(cmbWert8, ASource, 'Stort');
  BindReadOnlyDBCombo(cmbWert9, ASource, 'Begort');

  BindReadOnlyDBCombo(dbcReligion, ASource, 'Religion');
  BindReadOnlyDBCombo(dbcKistat, ASource, 'Kistat');

  if (ASource <> nil) and DataSetHasField(ASource.DataSet, 'Lebt') then
  begin
    dbcLebt.DataField := 'Lebt';
    dbcLebt.DataSource := ASource;
  end
  else
  begin
    dbcLebt.DataSource := nil;
    dbcLebt.Checked := False;
  end;
end;

procedure TBearbeitenFrame.UpdateReadOnlyVisualFields;
var
  Data: TDataSet;
begin
  if not FVisualsReady then Exit;
  Data := nil;
  if (FChildrenLink <> nil) and FChildrenLink.Active then
    Data := FChildrenLink.DataSet;
  if FNameEdit <> nil then
    FNameEdit.Text := DataSetFieldText(Data, 'Name');
  if (cmbWert6 <> nil) and (cmbWert6.DataSource = nil) then
    cmbWert6.Text := DataSetFieldText(Data, 'Gebort');
  if (cmbWert7 <> nil) and (cmbWert7.DataSource = nil) then
    cmbWert7.Text := DataSetFieldText(Data, 'Taufort');
  if (cmbWert8 <> nil) and (cmbWert8.DataSource = nil) then
    cmbWert8.Text := DataSetFieldText(Data, 'Stort');
  if (cmbWert9 <> nil) and (cmbWert9.DataSource = nil) then
    cmbWert9.Text := DataSetFieldText(Data, 'Begort');
  if (dbcLebt <> nil) and (dbcLebt.DataSource = nil) then
    dbcLebt.Checked := SameText(Trim(DataSetFieldText(Data, 'Lebt')), 'j') or
      (Trim(DataSetFieldText(Data, 'Lebt')) = '1') or
      SameText(Trim(DataSetFieldText(Data, 'Lebt')), 'true');
  UpdateReadOnlyPersonImage;
end;

function TBearbeitenFrame.SelectedPictureSlot: Integer;
begin
  if not FImageLoaded or (FImageIndex < 0) or
     (FImageIndex >= Length(FEditImages)) then Exit(0);
  Result := FEditImages[FImageIndex].Slot;
end;

procedure TBearbeitenFrame.RefreshPersonPicture;
begin
  ClearReadOnlyPersonImage;
  UpdateReadOnlyPersonImage;
end;

procedure TBearbeitenFrame.ClearReadOnlyPersonImage;
begin
  if imgPersonenbild <> nil then
    imgPersonenbild.Picture.Graphic := nil;
  if updWert1 <> nil then
    updWert1.Visible := False;
  FEditImages := nil;
  FImageIndex := -1;
  FImageLoaded := False;
  FImagePersonNumber := 0;
end;

procedure TBearbeitenFrame.LoadReadOnlyImageEntry(AIndex: Integer);
var
  Factor: Extended;
  Stream: TMemoryStream;
begin
  if (imgPersonenbild = nil) or (AIndex < 0) or (AIndex >= Length(FEditImages)) then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  if (FEditImages[AIndex].ErrorMessage <> '') or
     (Length(FEditImages[AIndex].Content) = 0) then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  Stream := TMemoryStream.Create;
  try
    try
      Stream.WriteBuffer(FEditImages[AIndex].Content[0],
        Length(FEditImages[AIndex].Content));
      Stream.Position := 0;
      imgPersonenbild.Picture.LoadFromStream(Stream);
      if imgPersonenbild.Picture.Graphic is TJPEGImage then
      begin
        Factor := imgPersonenbild.Height / imgPersonenbild.Picture.Graphic.Height;
        imgPersonenbild.Width := Round(imgPersonenbild.Picture.Graphic.Width * Factor);
      end;
      FImageIndex := AIndex;
      FImageLoaded := True;
      if updWert1 <> nil then
      begin
        updWert1.Position := 0;
        updWert1.Visible := True;
      end;
    except
      ClearReadOnlyPersonImage;
    end;
  finally
    Stream.Free;
  end;
end;

procedure TBearbeitenFrame.UpdateReadOnlyPersonImage;
var
  Data: TDataSet;
  Field: TField;
  Images: TAHW52EditPictureImages;
  Number: LongInt;
  I, InitialIndex: Integer;
  Valid: TAHW52EditPictureImages;

  function IsJpegName(const AName: string): Boolean;
  begin
    Result := SameText(ExtractFileExt(AName), '.jpg');
  end;

begin
  if (imgPersonenbild = nil) or not FVisualsReady then Exit;
  Data := nil;
  if (FChildrenLink <> nil) and FChildrenLink.Active then
    Data := FChildrenLink.DataSet;
  if (Data = nil) or Data.IsEmpty or (FGenealogyDataModule = nil) then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  Field := Data.FindField('Nummer');
  if (Field = nil) or Field.IsNull then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  Number := Field.AsLargeInt;
  if Number <= 0 then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  if FImageLoaded and (FImagePersonNumber = Number) then Exit;
  Images := nil;
  try
    Images := FGenealogyDataModule.ReadConfiguredPersonEditPictures(Number);
  except
    Images := nil;
  end;
  Valid := nil;
  for I := 0 to High(Images) do
    if (Images[I].ErrorMessage = '') and (Length(Images[I].Content) > 0) then
    begin
      SetLength(Valid, Length(Valid) + 1);
      Valid[High(Valid)] := Images[I];
    end;
  FEditImages := Valid;
  FImagePersonNumber := Number;
  if Length(FEditImages) = 0 then
  begin
    FImageLoaded := False;
    FImageIndex := -1;
    imgPersonenbild.Picture.Graphic := nil;
    if updWert1 <> nil then updWert1.Visible := False;
    Exit;
  end;
  InitialIndex := 0;
  for I := 0 to High(FEditImages) do
    if IsJpegName(FEditImages[I].DisplayName) then
    begin
      InitialIndex := I;
      Break;
    end;
  LoadReadOnlyImageEntry(InitialIndex);
end;

procedure TBearbeitenFrame.UpdateReadOnlyParentFields;
var
  Father, Mother, AdoptFather, AdoptMother: TConfiguredParentInfo;
  AdoptStatus: TConfiguredParentResult;

  procedure SetBiologicalWidths;
  begin
    if edtName <> nil then edtName.Width := FParentTotalWidth;
    if edtVorname <> nil then edtVorname.Width := FParentTotalWidth;
    if (FAdoptFatherEdit <> nil) and FAdoptFatherEdit.Visible and
       (edtName <> nil) then
      edtName.Width := FAdoptFatherEdit.Left - edtName.Left - 4;
    if (FAdoptMotherEdit <> nil) and FAdoptMotherEdit.Visible and
       (edtVorname <> nil) then
      edtVorname.Width := FAdoptMotherEdit.Left - edtVorname.Left - 4;
    if (edtName <> nil) and (edtName.Width < 60) then edtName.Width := 60;
    if (edtVorname <> nil) and (edtVorname.Width < 60) then edtVorname.Width := 60;
  end;

begin
  if not FVisualsReady then Exit;
  if FViewModel <> nil then FViewModel.ElternSprungLeeren;
  if edtName <> nil then edtName.Text := '';
  if edtVorname <> nil then edtVorname.Text := '';
  if FAdoptFatherEdit <> nil then
  begin
    FAdoptFatherEdit.Text := '';
    FAdoptFatherEdit.Visible := False;
    FAdoptFatherEdit.Hint := '';
  end;
  if FAdoptMotherEdit <> nil then
  begin
    FAdoptMotherEdit.Text := '';
    FAdoptMotherEdit.Visible := False;
    FAdoptMotherEdit.Hint := '';
  end;
  SetBiologicalWidths;
  if (FChildrenModule = nil) or (FChildrenLink = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  try
    if not FChildrenModule.IsConfiguredPersonSelection(FChildrenLink.DataSource) then
      Exit;
    FChildrenModule.GetConfiguredParentDetails(FChildrenLink.DataSource,
      Father, Mother);
    edtName.Text := FormatReadOnlyParent(Father);
    edtVorname.Text := FormatReadOnlyParent(Mother);
    if FViewModel <> nil then
    begin
      FViewModel.SetzeElternSprung(0, Father.Number);
      FViewModel.SetzeElternSprung(1, Mother.Number);
    end;
    AdoptStatus := FChildrenModule.GetConfiguredAdoptiveParents(
      FChildrenLink.DataSource, AdoptFather, AdoptMother);
    if AdoptStatus = cprFound then
    begin
      if FViewModel <> nil then
      begin
        FViewModel.SetzeElternSprung(2, AdoptFather.Number);
        FViewModel.SetzeElternSprung(3, AdoptMother.Number);
      end;
      if FAdoptFatherEdit <> nil then
      begin
        FAdoptFatherEdit.Text := FormatReadOnlyAdoptiveParent(AdoptFather);
        FAdoptFatherEdit.Visible := AdoptFather.Number > 0;
        if FAdoptFatherEdit.Visible then
          FAdoptFatherEdit.Hint := 'Adoptivvater: ' + FAdoptFatherEdit.Text;
      end;
      if FAdoptMotherEdit <> nil then
      begin
        FAdoptMotherEdit.Text := FormatReadOnlyAdoptiveParent(AdoptMother);
        FAdoptMotherEdit.Visible := AdoptMother.Number > 0;
        if FAdoptMotherEdit.Visible then
          FAdoptMotherEdit.Hint := 'Adoptivmutter: ' + FAdoptMotherEdit.Text;
      end;
    end;
    SetBiologicalWidths;
  except
    edtName.Text := '';
    edtVorname.Text := '';
    if FAdoptFatherEdit <> nil then FAdoptFatherEdit.Visible := False;
    if FAdoptMotherEdit <> nil then FAdoptMotherEdit.Visible := False;
    SetBiologicalWidths;
  end;
end;

procedure TBearbeitenFrame.UpdateReadOnlyConnections;
var
  Status: TConfiguredPartnershipStatus;
  Partnerships: TConfiguredPartnerships;
  Zeilen: TAnzeigeVerbindungszeilen;
  I, J: Integer;
begin
  if not FVisualsReady then Exit;
  FPartnerships := nil;
  if FViewModel <> nil then FViewModel.VerbindungsSprungLeeren;
  for J := 0 to grdVerbindungen.ColCount - 1 do
    for I := 0 to grdVerbindungen.RowCount - 1 do
      grdVerbindungen.Cells[J, I] := '';
  grdVerbindungen.RowCount := 1;
  lblWert6.Caption := 'Keine Verbindung';
  if (FChildrenModule = nil) or (FChildrenLink = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  try
    Status := FChildrenModule.GetConfiguredPartnerships(
      FChildrenLink.DataSource, Partnerships);
    if (Status <> cpsAvailable) or (Length(Partnerships) = 0) then Exit;
    FPartnerships := Partnerships;
    Zeilen := TAnzeigeViewModel.Verbindungszeilen(Partnerships);
    grdVerbindungen.RowCount := Length(Partnerships);
    for I := 0 to High(Partnerships) do
    begin
      for J := 0 to 5 do
        grdVerbindungen.Cells[J, I] := Zeilen[I].Spalte[J];
      if (FViewModel <> nil) and (Partnerships[I].PartnerNumber > 0) then
        FViewModel.SetzeVerbindungsSprung(I, Partnerships[I].PartnerNumber);
    end;
    lblWert6.Caption := TAnzeigeViewModel.VerbindungenText(Length(Partnerships));
  except
    FPartnerships := nil;
    grdVerbindungen.RowCount := 1;
    lblWert6.Caption := 'Keine Verbindung';
  end;
end;

procedure TBearbeitenFrame.ReadOnlyChildrenResize(Sender: TObject);
begin
  LayoutReadOnlyChildren;
end;

procedure TBearbeitenFrame.LayoutReadOnlyChildren;
var
  LineHeight, Margin: Integer;
begin
  if FPersonContext = nil then Exit;
  LineHeight := Abs(Screen.MenuFont.Height);
  if LineHeight < 12 then LineHeight := 16;
  Margin := LineHeight;
  FPersonContext.SetBounds(Margin, Margin, ClientWidth - 2 * Margin,
    LineHeight * 7);
  if FPersonContext.Width < 120 then FPersonContext.Width := 120;
  lblWert7.Left := Margin;
  lblWert7.Top := FPersonContext.Top + FPersonContext.Height + LineHeight;
  grdKinder.Left := Margin;
  grdKinder.Top := lblWert7.Top + lblWert7.Height + LineHeight div 2;
  grdKinder.Width := FPersonContext.Width;
  grdKinder.Height := ClientHeight - grdKinder.Top - Margin;
  if grdKinder.Height < LineHeight * 4 then
    grdKinder.Height := LineHeight * 4;
  if FChildGrid <> nil then
  begin
    FChildGrid.Width := ClientWidth - FChildGrid.Left - 8;
    if FChildGrid.Width < 200 then FChildGrid.Width := 200;
    FChildGrid.Height := ClientHeight - FChildGrid.Top - 8;
    if FChildGrid.Height < LineHeight * 4 then
      FChildGrid.Height := LineHeight * 4;
    if grdVerbindungen <> nil then
    begin
      grdVerbindungen.Height := FChildGrid.Height;
      grdVerbindungen.Width := FChildGrid.Left - grdVerbindungen.Left - 4;
      if grdVerbindungen.Width < 200 then grdVerbindungen.Width := 200;
    end;
  end;
  AktualisiereSpaltenbreiten;
end;

procedure TBearbeitenFrame.AktualisiereSpaltenbreiten;
var
  RowHeight: Integer;
begin
  RowHeight := dbeVornamen.Height - 2;
  if RowHeight < 12 then RowHeight := 12;
  if grdVerbindungen <> nil then
  begin
    grdVerbindungen.DefaultRowHeight := RowHeight;
    grdVerbindungen.ColWidths[1] := Round(grdVerbindungen.Width * 1.3 / 10);
    grdVerbindungen.ColWidths[2] := Round(grdVerbindungen.Width * 4.5 / 10);
    grdVerbindungen.ColWidths[3] := Round(grdVerbindungen.Width * 1.1 / 10);
    grdVerbindungen.ColWidths[4] := Round(grdVerbindungen.Width * 1.1 / 10);
    grdVerbindungen.ColWidths[5] := Round(grdVerbindungen.Width * 1.4 / 10);
  end;
  if FChildGrid <> nil then
  begin
    FChildGrid.DefaultRowHeight := RowHeight;
    FChildGrid.ColWidths[1] := Round(FChildGrid.Width * 1.3 / 10);
    FChildGrid.ColWidths[2] := Round(FChildGrid.Width * 4.5 / 10);
    FChildGrid.ColWidths[3] := Round(FChildGrid.Width * 1.1 / 10);
    FChildGrid.ColWidths[4] := Round(FChildGrid.Width * 1.1 / 10);
    FChildGrid.ColWidths[5] := Round(FChildGrid.Width * 1.4 / 10);
  end;
end;

procedure TBearbeitenFrame.UpdatePersonContext;
begin
  if FPersonContext = nil then Exit;
  FPersonContext.Text := 'Personenauswahl nicht verfügbar.';
  if (FChildrenModule = nil) or (FChildrenLink = nil) then Exit;
  try
    if FChildrenModule.IsConfiguredPersonSelection(FChildrenLink.DataSource) then
      FPersonContext.Text := FormatReadOnlyPersonContext(FChildrenLink.DataSet);
  except
    FPersonContext.Text := 'Personenkontext konnte nicht gelesen werden.';
  end;
end;

procedure TBearbeitenFrame.ClearVisualChildGrid;
var
  Col, Row: Integer;
begin
  if FChildGrid = nil then Exit;
  for Row := 0 to FChildGrid.RowCount - 1 do
    for Col := 0 to FChildGrid.ColCount - 1 do
      FChildGrid.Cells[Col, Row] := '';
  FChildGrid.RowCount := 1;
  FChildGrid.ColWidths[0] := 9;
  if FChildCaption <> nil then FChildCaption.Caption := 'Keine Kinder';
end;

procedure TBearbeitenFrame.UpdateReadOnlyChildren(Sender: TObject);
var
  Status: TConfiguredChildrenStatus;
  FatherField, MotherField: TConfiguredChildFieldStatus;
  Children: TConfiguredChildren;
  AnzeigeZeilen: TAnzeigeKinderzeilen;
  Ambiguous, HatAdoptiv: Boolean;
  I: Integer;
  T: QWord;
  Relation: string;
  Personenname, Geburtsjahr, Sterbejahr, Beruf, Ort: string;

  function FieldWarning(const FieldName: string;
    FieldStatus: TConfiguredChildFieldStatus): string;
  begin
    case FieldStatus of
      ccfMissing: Result := '; ' + FieldName + ' fehlt';
      ccfInvalid: Result := '; ' + FieldName + string(' ungültig');
      else Result := '';
    end;
  end;

begin
  if FChildrenLink = nil then Exit;
  T := GetTickCount64;
  if FViewModel <> nil then FViewModel.KinderSprungLeeren;
  UpdatePersonContext;
  UpdateReadOnlyVisualFields;
  AHW52ProfilMark('UpdateChildren: Context/Visual', T);
  UpdateReadOnlyParentFields;
  AHW52ProfilMark('UpdateChildren: ParentFields', T);
  UpdateReadOnlyConnections;
  AHW52ProfilMark('UpdateChildren: Connections', T);
  ClearChildren;
  ClearVisualChildGrid;
  lblWert7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
  if FChildrenModule = nil then Exit;
  try
    Status := FChildrenModule.GetConfiguredChildren(FChildrenLink.DataSource,
      FatherField, MotherField, Children, Ambiguous);
    AHW52ProfilMark('UpdateChildren: GetConfiguredChildren', T);
    case Status of
      ccsNoPerson: lblWert7.Caption := 'Kinder: Keine Person ausgewählt.';
      ccsInvalidPerson: lblWert7.Caption := 'Kinder: Ungültige Personennummer.';
      ccsAmbiguousPerson: lblWert7.Caption := 'Kinder: Personennummer mehrdeutig.';
      ccsAvailable:
        begin
          lblWert7.Caption := string('Kinder (unvollständig): ') +
            IntToStr(Length(Children)) +
            FieldWarning('Vater', FatherField) + FieldWarning('Mutter', MotherField);
          if Ambiguous then lblWert7.Caption := lblWert7.Caption + '; Mehrdeutige ausgelassen';
          HatAdoptiv := False;
          for I := 0 to High(Children) do
            if Children[I].IsAdoptive then HatAdoptiv := True;
          if Length(Children) > 0 then
          begin
            grdKinder.RowCount := Length(Children) + 1;
            FChildGrid.RowCount := Length(Children);
          end;
          AnzeigeZeilen := TAnzeigeViewModel.Kinderzeilen(Children,
            FPartnerships);
          for I := 0 to High(Children) do
          begin
            if FViewModel <> nil then
              FViewModel.SetzeKinderSprung(I, Children[I].Number);
            grdKinder.Cells[0, I + 1] := IntToStr(Children[I].Number);
            ErzeugePersonenKursbezeichnung(Children[I].Surname,
              Children[I].GivenNames, Children[I].Familienname,
              Children[I].BirthYear, Children[I].BaptismYear,
              Children[I].DeathYear, Children[I].BurialYear,
              Children[I].Beruf, Children[I].Lebensort, Children[I].Sterbeort,
              Children[I].Geburtsort, Personenname, Geburtsjahr, Sterbejahr,
              Beruf, Ort);
            grdKinder.Cells[1, I + 1] := Personenname +
              PersonenKursZusatz(Geburtsjahr, Sterbejahr, Beruf, Ort);
            if Children[I].AsFather and Children[I].AsMother then
              Relation := 'Vater und Mutter'
            else if Children[I].AsFather then Relation := 'Vater'
            else if Children[I].AsMother then Relation := 'Mutter'
            else if Children[I].IsAdoptive then Relation := 'Adoptivkind'
            else Relation := '';
            grdKinder.Cells[2, I + 1] := Relation;
            FChildGrid.Cells[0, I] := AnzeigeZeilen[I].Spalte[0];
            FChildGrid.Cells[1, I] := AnzeigeZeilen[I].Spalte[1];
            FChildGrid.Cells[2, I] := AnzeigeZeilen[I].Spalte[2];
            FChildGrid.Cells[3, I] := AnzeigeZeilen[I].Spalte[3];
            FChildGrid.Cells[4, I] := AnzeigeZeilen[I].Spalte[4];
            FChildGrid.Cells[5, I] := AnzeigeZeilen[I].Spalte[5];
          end;
          if HatAdoptiv then FChildGrid.ColWidths[0] := 16
          else FChildGrid.ColWidths[0] := 9;
          if FChildCaption <> nil then
          begin
            if Length(Children) = 0 then FChildCaption.Caption := 'Keine Kinder'
            else if Length(Children) = 1 then FChildCaption.Caption := '1 Kind'
            else FChildCaption.Caption := IntToStr(Length(Children)) + ' Kinder';
          end;
          FChildrenRows := Children;
          if Length(Children) > 0 then FChildGrid.Row := 0;
          AktualisiereSpaltenbreiten;
        end;
    end;
  except
    ClearChildren;
    ClearVisualChildGrid;
    lblWert7.Caption := 'Kinderanzeige fehlgeschlagen.';
  end;
end;

procedure TBearbeitenFrame.VerwerfeListenSprungdaten;
begin
  FListNumbers := nil;
  FListClickRow := -1;
  if FErgebnisliste <> nil then FErgebnisliste.Leeren;
end;

procedure TBearbeitenFrame.ZeigeErgebniszeile(
  const AZeile: TErgebnisRasterzeile);
begin
  grdListe.RowCount := grdListe.RowCount + 1;
  grdListe.Cells[0, AZeile.Index] := AZeile.Spalte0;
  grdListe.Cells[1, AZeile.Index] := AZeile.Spalte1;
  if Length(FListNumbers) <= AZeile.Index then
    SetLength(FListNumbers, AZeile.Index + 1);
  FListNumbers[AZeile.Index] := AZeile.Nummer;
end;

function TBearbeitenFrame.FuegeBeziehungszeileHinzu(ANummer: Integer;
  const AName, AVornamen: string): Integer;
var
  Zeile: TErgebnisRasterzeile;
begin
  Zeile := FErgebnisliste.FuegeBeziehungHinzu(ANummer, AName, AVornamen);
  ZeigeErgebniszeile(Zeile);
  Result := Zeile.Index;
end;

function TBearbeitenFrame.FuegePlausibilitaetszeileHinzu(ANummer: Integer;
  const AMeldung: string): Integer;
var
  Zeile: TErgebnisRasterzeile;
begin
  Zeile := FErgebnisliste.FuegePlausibilitaetHinzu(ANummer, AMeldung);
  ZeigeErgebniszeile(Zeile);
  Result := Zeile.Index;
end;

procedure TBearbeitenFrame.OeffneMarkierteEinzelperson;
begin
  if grdListe <> nil then SelectRelativeRow(grdListe.Row);
end;

procedure TBearbeitenFrame.BereitePersonenlistenRasterVor;
begin
  VerwerfeListenSprungdaten;
  grdListe.RowCount := 1;
  grdListe.Cells[1, 0] := 'Einzelpersonen';
end;

procedure TBearbeitenFrame.ZeigeEinzelpersonen(
  const ARasterZeilen: TPersonenlistenRaster);
var
  I: Integer;
begin
  VerwerfeListenSprungdaten;
  grdListe.RowCount := Length(ARasterZeilen) + 1;
  SetLength(FListNumbers, Length(ARasterZeilen) + 1);
  for I := 0 to High(ARasterZeilen) do
  begin
    grdListe.Cells[0, I + 1] := ARasterZeilen[I].Name;
    grdListe.Cells[1, I + 1] := IntToStr(ARasterZeilen[I].Nummer);
    FListNumbers[I + 1] := ARasterZeilen[I].Nummer;
  end;
  grdListe.Visible := True;
end;

function TBearbeitenFrame.ListenSprungnummer(AZeile: Integer;
  out ANummer: Integer): Boolean;
begin
  ANummer := 0;
  if (AZeile >= 0) and (AZeile < Length(FListNumbers)) then
    ANummer := FListNumbers[AZeile];
  Result := ANummer > 0;
end;

procedure TBearbeitenFrame.SetzeListenSprungnummer(AZeile,
  ANummer: Integer);
begin
  if AZeile < 0 then Exit;
  if Length(FListNumbers) <= AZeile then
    SetLength(FListNumbers, AZeile + 1);
  FListNumbers[AZeile] := ANummer;
end;

procedure TBearbeitenFrame.ClearRelativesList;
var
  Col, Row: Integer;
begin
  VerwerfeListenSprungdaten;
  if grdListe = nil then Exit;
  for Col := 0 to grdListe.ColCount - 1 do
    for Row := 0 to grdListe.RowCount - 1 do
      grdListe.Cells[Col, Row] := '';
  grdListe.RowCount := 1;
  grdListe.Visible := False;
end;

procedure TBearbeitenFrame.ListenSchliessenClick(Sender: TObject);
begin
  if grdListe <> nil then grdListe.Visible := False;
end;

procedure TBearbeitenFrame.ShowRelativesList(AMale: Boolean);
var
  Rows: TConfiguredRelativeRows;
  Status: TConfiguredParentResult;
  I: Integer;
begin
  if not FVisualsReady or (FChildrenLink = nil) or (FChildrenModule = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  ClearRelativesList;
  try
    Status := FChildrenModule.GetConfiguredRelatives(FChildrenLink.DataSource,
      AMale, Rows);
  except
    Exit;
  end;
  if (Status <> cprFound) or (Length(Rows) = 0) then Exit;
  SetLength(FListNumbers, Length(Rows));
  grdListe.RowCount := Length(Rows);
  for I := 0 to High(Rows) do
  begin
    FListNumbers[I] := Rows[I].Number;
    grdListe.Cells[0, I] := Rows[I].Column0;
    grdListe.Cells[1, I] := Rows[I].Column1;
    grdListe.Cells[2, I] := Rows[I].Column2;
    grdListe.Cells[3, I] := Rows[I].Column3;
  end;
  if grdListe.ClientWidth > 120 then
  begin
    grdListe.ColWidths[0] := grdListe.ClientWidth * 13 div 100;
    grdListe.ColWidths[1] := grdListe.ClientWidth * 53 div 100;
    grdListe.ColWidths[2] := grdListe.ClientWidth * 12 div 100;
    grdListe.ColWidths[3] := grdListe.ClientWidth -
      grdListe.ColWidths[0] - grdListe.ColWidths[1] -
      grdListe.ColWidths[2];
  end;
  FListClickRow := -1;
  grdListe.Visible := True;
  grdListe.BringToFront;
  grdListe.Row := 0;
  grdListe.Col := 0;
  if grdListe.CanFocus then grdListe.SetFocus;
  if FListCloseButton <> nil then FListCloseButton.BringToFront;
end;

procedure TBearbeitenFrame.SelectRelativeRow(ARow: Integer);
var
  Number: LongInt;
  ResultCode: TConfiguredPersonNumberResult;
begin
  if (ARow < 0) or (ARow >= Length(FListNumbers)) then Exit;
  Number := FListNumbers[ARow];
  if Number <= 0 then Exit;
  if (FChildrenModule = nil) or (FChildrenLink = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  try
    ResultCode := FChildrenModule.SelectConfiguredPersonNumber(
      FChildrenLink.DataSource, Number);
  except
    Exit;
  end;
  if ResultCode = cpnFound then
  begin
    grdListe.Visible := False;
    UpdateReadOnlyChildren(Self);
  end;
end;

procedure TBearbeitenFrame.SelectChild(AGrid: TStringGrid; ARow: Integer);
var
  Number: LongInt;
  ResultCode: TConfiguredPersonNumberResult;
  Index: Integer;
begin
  if FSelectingChild or (FChildrenLink = nil) then Exit;
  if (FChildrenModule = nil) or (FChildrenLink.DataSource = nil) then
  begin
    lblWert7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
    Exit;
  end;
  if AGrid = FChildGrid then Index := ARow else Index := ARow - 1;
  if (FViewModel = nil) or not FViewModel.KinderSprung(Index, Number) then
  begin
    lblWert7.Caption := 'Keine Kinderzeile ausgewählt.';
    Exit;
  end;
  FSelectingChild := True;
  try
    try
      ResultCode := FChildrenModule.SelectConfiguredPersonNumber(
        FChildrenLink.DataSource, Number);
      case ResultCode of
        cpnNotFound: lblWert7.Caption := 'Kindperson nicht gefunden.';
        cpnAmbiguous: lblWert7.Caption := 'Personennummer ist mehrfach vorhanden.';
        cpnUnavailable: lblWert7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
      end;
    except
      lblWert7.Caption := 'Kindernavigation fehlgeschlagen.';
    end;
  finally
    FSelectingChild := False;
  end;
end;

procedure TBearbeitenFrame.OpenJumpTarget(ANumber: LongInt);
var
  ResultCode: TConfiguredPersonNumberResult;
begin
  if (ANumber <= 0) or (FChildrenModule = nil) or (FChildrenLink = nil) or
     (FChildrenLink.DataSource = nil) then Exit;
  try
    ResultCode := FChildrenModule.SelectConfiguredPersonNumber(
      FChildrenLink.DataSource, ANumber);
  except
    Exit;
  end;
  if ResultCode = cpnFound then
    UpdateReadOnlyChildren(Self);
end;

procedure TBearbeitenFrame.OpenParentJump(AIndex: Integer);
var
  Number: LongInt;
begin
  if (FViewModel = nil) or not FViewModel.ElternSprung(AIndex, Number) then
    Exit;
  OpenJumpTarget(Number);
end;

procedure TBearbeitenFrame.OpenPartnershipJump(ARow: Integer);
var
  Number: LongInt;
begin
  if (FViewModel = nil) or not FViewModel.VerbindungsSprung(ARow, Number) then
    Exit;
  OpenJumpTarget(Number);
end;

procedure TBearbeitenFrame.ElternKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then Exit;
  Key := 0;
  if Sender = edtName then OpenParentJump(0)
  else if Sender = edtVorname then OpenParentJump(1)
  else if Sender = FAdoptFatherEdit then OpenParentJump(2)
  else if Sender = FAdoptMotherEdit then OpenParentJump(3);
end;

procedure TBearbeitenFrame.grdVerbindungenKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Sender = grdVerbindungen) and (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    OpenPartnershipJump(grdVerbindungen.Row);
  end;
end;

procedure TBearbeitenFrame.ChildMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
  Grid: TStringGrid;
begin
  FChildrenClickRow := -1;
  if not (Sender is TStringGrid) or (Button <> mbLeft) then Exit;
  if Shift = [] then ;
  Grid := TStringGrid(Sender);
  if (Grid <> grdKinder) and (Grid <> FChildGrid) then Exit;
  Grid.MouseToCell(X, Y, Col, Row);
  if Grid = FChildGrid then
  begin
    if (Col >= 0) and (Row >= 0) and (Row < Length(FChildrenRows)) then
    begin
      Bounds := Grid.CellRect(Col, Row);
      if PtInRect(Bounds, Point(X, Y)) then FChildrenClickRow := Row;
    end;
  end
  else if (Col >= 0) and (Row >= 1) and (Row <= Length(FChildrenRows)) then
  begin
    Bounds := Grid.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FChildrenClickRow := Row;
  end;
end;

procedure TBearbeitenFrame.ChildDblClick(Sender: TObject);
var
  Row: Integer;
  Grid: TStringGrid;
begin
  if (FChildrenLink = nil) or not (Sender is TStringGrid) then Exit;
  Grid := TStringGrid(Sender);
  if (Grid <> grdKinder) and (Grid <> FChildGrid) then Exit;
  Row := FChildrenClickRow;
  FChildrenClickRow := -1;
  if Grid = FChildGrid then
  begin
    if Row < 0 then Row := Grid.Row;
    SelectChild(FChildGrid, Row);
  end
  else if Row = Grid.Row then SelectChild(grdKinder, Row);
end;

procedure TBearbeitenFrame.ChildKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if ((Sender = grdKinder) or (Sender = FChildGrid)) and
     (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SelectChild(TStringGrid(Sender), TStringGrid(Sender).Row);
  end;
end;

function TBearbeitenFrame.GetFatherSearchText: string;
begin
  Result := edtName.Text;
end;

function TBearbeitenFrame.GetMotherSearchText: string;
begin
  Result := edtVorname.Text;
end;

procedure TBearbeitenFrame.FocusControl(Target: TWinControl);
var
  parentForm: TCustomForm;
begin
  parentForm := GetParentForm(Self);
  if parentForm = nil then
    raise EInvalidOperation.Create(
      'The person-edit frame must belong to a form before changing focus.');
  parentForm.ActiveControl := Target;
end;

procedure TBearbeitenFrame.RequirePlaceSearchGrid;
begin
  if (grdListe = nil) or (grdListe.ColCount < 4) then
    raise EInvalidOperation.Create(
      'The place-search grid must provide four columns.');
end;

procedure TBearbeitenFrame.FocusPrimaryField;
begin
  if ReadOnlyChildrenMode then
  begin
    if (FNameEdit <> nil) and FNameEdit.CanFocus then FocusControl(FNameEdit)
    else if grdKinder.CanFocus then FocusControl(grdKinder);
  end
  else FocusControl(dbeVornamen);
end;

procedure TBearbeitenFrame.ShowSearchGrid;
begin
  if ReadOnlyChildrenMode then Exit;
  grdListe.Show;
end;

procedure TBearbeitenFrame.ResetPlaceSearchGrid;
var
  rowIndex: Integer;
  columnIndex: Integer;
begin
  RequirePlaceSearchGrid;

  for rowIndex := grdListe.RowCount - 1 downto 0 do
    for columnIndex := 0 to 3 do
      grdListe.Cells[columnIndex, rowIndex] := '';
  grdListe.RowCount := 1;
end;

procedure TBearbeitenFrame.SetPlaceSearchHeader(const Header: string);
begin
  RequirePlaceSearchGrid;

  grdListe.Cells[1, 0] := Header;
end;

procedure TBearbeitenFrame.AppendPlaceSearchGridRow(const TextCol0,
  TextCol1, TextCol2, TextCol3: string; var RowIndex: Integer);
begin
  RequirePlaceSearchGrid;

  Inc(RowIndex);
  grdListe.RowCount := grdListe.RowCount + 1;
  grdListe.Cells[0, RowIndex] := TextCol0;
  grdListe.Cells[1, RowIndex] := TextCol1;
  grdListe.Cells[2, RowIndex] := TextCol2;
  grdListe.Cells[3, RowIndex] := TextCol3;
end;

procedure TBearbeitenFrame.ShowProgress;
begin
  if ReadOnlyChildrenMode then Exit;
  lblWert18.Show;
  lblWert18.Caption := '0 %';
  lblWert18.Refresh;
  lblWert19.Show;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.ZeigeFortschritt;
begin
  lblWert18.Show;
  lblWert18.Caption := '0 %';
  lblWert18.Refresh;
  lblWert19.Show;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeFortschrittswert(const AWert: string);
begin
  lblWert18.Caption := AWert;
  lblWert18.Refresh;
end;

procedure TBearbeitenFrame.VerbergeFortschritt;
begin
  lblWert18.Visible := False;
  lblWert19.Visible := False;
end;

procedure TBearbeitenFrame.AppendSearchGridRow(const TextCol0,
  TextCol1: string; var RowIndex: Integer);
begin
  Inc(RowIndex);
  grdListe.RowCount := grdListe.RowCount + 1;
  grdListe.Cells[0, RowIndex] := TextCol0;
  grdListe.Cells[1, RowIndex] := TextCol1;
end;

procedure TBearbeitenFrame.dbnPersonenBeforeAction(Sender: TObject; Button: TDBNavButtonType);
begin
  if Button = nbPost then ;
  if ReadOnlyChildrenMode then Exit;
  if Assigned(FOnSaveRequested) then
    FOnSaveRequested(Sender);
end;

procedure TBearbeitenFrame.dbnPersonenClick(Sender: TObject; Button: TDBNavButtonType);
begin
  if Button = nbPost then ;
end;

procedure TBearbeitenFrame.VornamenVerlassen(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.BerufVerlassen(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.VerbindungenDoppelklick(Sender: TObject);
begin
  if Sender <> grdVerbindungen then Exit;
  OpenPartnershipJump(grdVerbindungen.Row);
end;

procedure TBearbeitenFrame.KinderDoppelklick(Sender: TObject);
begin
  if Sender = grdKinder then SelectChild(grdKinder, grdKinder.Row);
end;

procedure TBearbeitenFrame.dbeIDNRMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (Shift = []) and (X = 0) and (Y = 0) then ;
end;

procedure TBearbeitenFrame.HofnameVerlassen(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.ElternDoppelklick(Sender: TObject);
begin
  if Sender = edtName then OpenParentJump(0)
  else if Sender = edtVorname then OpenParentJump(1)
  else if Sender = FAdoptFatherEdit then OpenParentJump(2)
  else if Sender = FAdoptMotherEdit then OpenParentJump(3);
end;

procedure TBearbeitenFrame.GeschlechtVerlassen(Sender: TObject);
begin
  if (dbeGeschlecht.Text <> '') and
    ((Length(dbeGeschlecht.Text) <> 1) or
     (Pos(UpperCase(dbeGeschlecht.Text), 'MWDX') = 0)) then
    ShowMessage('Geschlecht: ' + dbeGeschlecht.Text + '  Okay ?');
end;

procedure TBearbeitenFrame.DatumVerlassen(Sender: TObject);
var
  LabelControl: TLabel;
  DayText, MonthText, YearText: string;
  MessageText: string;
begin
  if (Sender = dbeGebtag) or (Sender = dbeGebmonat) or (Sender = dbeGebjahr) then
  begin
    LabelControl := lblWochentagGeburt;
    DayText := dbeGebtag.Text;
    MonthText := dbeGebmonat.Text;
    YearText := dbeGebjahr.Text;
  end
  else if (Sender = dbeTauftag) or (Sender = dbeTaufmonat) or
    (Sender = dbeTaufjahr) then
  begin
    LabelControl := lblWochentagTaufe;
    DayText := dbeTauftag.Text;
    MonthText := dbeTaufmonat.Text;
    YearText := dbeTaufjahr.Text;
  end
  else if (Sender = dbeSttag) or (Sender = dbeStmonat) or
    (Sender = dbeStjahr) then
  begin
    LabelControl := lblWochentagTod;
    DayText := dbeSttag.Text;
    MonthText := dbeStmonat.Text;
    YearText := dbeStjahr.Text;
  end
  else if (Sender = dbeBegtag) or (Sender = dbeBegmonat) or
    (Sender = dbeBegjahr) then
  begin
    LabelControl := lblWochentagBeerdigung;
    DayText := dbeBegtag.Text;
    MonthText := dbeBegmonat.Text;
    YearText := dbeBegjahr.Text;
  end
  else
    Exit;

  LabelControl.Caption := ResolveDateWeekdayAbbreviation(
    DayText + '.' + MonthText + '.' + YearText);
  if (Sender = dbeGebjahr) or (Sender = dbeTaufjahr) or
    (Sender = dbeStjahr) or (Sender = dbeBegjahr) then
  begin
    MessageText := DateValidationMessage(DayText, MonthText, YearText);
    if MessageText <> '' then ShowMessage(MessageText);
  end;
end;

procedure TBearbeitenFrame.LebensstatusVerlassen(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  if FGenealogyDataModule = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module interface has not been initialized.');
  FGenealogyDataModule.PersonenTable.Refresh;
end;

procedure TBearbeitenFrame.updWert1Click(Sender: TObject; Button: TUDBtnType);
var
  NewIndex: Integer;
begin
  if not ReadOnlyChildrenMode then Exit;
  if Length(FEditImages) = 0 then Exit;
  if Button = btNext then
  begin
    NewIndex := FImageIndex + 1;
    if NewIndex >= Length(FEditImages) then NewIndex := FImageIndex;
  end
  else
  begin
    NewIndex := FImageIndex - 1;
    if NewIndex < 0 then NewIndex := 0;
  end;
  if NewIndex <> FImageIndex then
    LoadReadOnlyImageEntry(NewIndex);
  if updWert1 <> nil then updWert1.Position := 0;
  if (FNameEdit <> nil) and FNameEdit.CanFocus then FNameEdit.SetFocus;
end;

procedure TBearbeitenFrame.NummerAenderung(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  ResetPersonEditSearchState;
end;

procedure TBearbeitenFrame.dbgPersonenDblClick(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.dbgPersonenExit(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  dbgPersonen.Visible := False;
  lblWert81.Visible := False;
  FocusControl(dbcKistat);
end;

procedure TBearbeitenFrame.dbgPersonenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ReadOnlyChildrenMode then Exit;
  if (Key = VK_ESCAPE) and (Shift = []) then
  begin
    dbcKistat.Text := '';
    dbgPersonen.Visible := False;
    lblWert81.Visible := False;
    FocusControl(dbcKistat);
  end;
end;

procedure TBearbeitenFrame.AdoptionsartGeaendert(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.AdoptionsartVerlassen(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.cmbWert4DblClick(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.NameOderOrtVerlassen(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.ListenDoppelklick(Sender: TObject);
var
  Row: Integer;
begin
  if (Sender <> grdListe) or not grdListe.Visible then Exit;
  Row := FListClickRow;
  FListClickRow := -1;
  if Row < 0 then Row := grdListe.Row;
  SelectRelativeRow(Row);
end;

procedure TBearbeitenFrame.ListenTastendruck(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ReadOnlyChildrenMode then
  begin
    if (Key = VK_RETURN) and (Shift = []) then
    begin
      SelectRelativeRow(grdListe.Row);
      Key := 0;
    end;
    if grdListe.Visible then grdListe.Visible := False;
    Exit;
  end;
  if Key = VK_ESCAPE then
    grdListe.Visible := False;
end;

procedure TBearbeitenFrame.ListenMausTasteDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
begin
  FListClickRow := -1;
  if (Sender <> grdListe) or (Button <> mbLeft) then Exit;
  if Shift = [] then ;
  grdListe.MouseToCell(X, Y, Col, Row);
  if (Col >= 0) and (Row >= 0) and (Row < Length(FListNumbers)) then
  begin
    Bounds := grdListe.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FListClickRow := Row;
  end;
end;

procedure TBearbeitenFrame.TabSheet2Enter(Sender: TObject);
begin
  if not ReadOnlyChildrenMode and Assigned(FOnHostAction) then
    FOnHostAction(Sender, peaTabSheet2Enter);
  if FChildrenModule <> nil then
    FChildrenModule.InvalidateConfiguredChildrenCache;
  if FChildrenLink <> nil then UpdateReadOnlyChildren(Self);
end;

procedure TBearbeitenFrame.TabSheet2Exit(Sender: TObject);
begin
  if grdListe <> nil then grdListe.Visible := False;
end;

procedure TBearbeitenFrame.TabSheet2Show(Sender: TObject);
begin
  FocusPrimaryField;
end;

end.
