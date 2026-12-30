unit AHW52OrtsVerwaltungTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52OrtsVerwaltung = class(TTestCase)
  published
    procedure TestForm14StreamsReferenceComponents;
    procedure TestForm14UsesViewModelAndOpensEditor;
    procedure TestForm14SaveListWritesTextFile;
    procedure TestForm33StreamsReferenceComponentsAndBindings;
    procedure TestForm33SavePassesEditedValues;
    procedure TestForm33SaveFailureKeepsFormOpen;
    procedure TestForm33ReadOnlyDisablesEditing;
    procedure TestAdapterPlaceListSortedAndPositioned;
    procedure TestConfiguredRepositoryAndViewModelReadOnly;
    procedure TestMainWindowOrtsDateiMenu;
  end;

implementation

uses
  Classes, SysUtils, DB, Forms, StdCtrls, Buttons, ExtCtrls, Controls, Dialogs,
  Menus, DBParadoxRecordEncoder, DBParadoxTableFileBuilder,
  GenealogyDataModuleAccess, AHNDatenmodul, ConfiguredTenantSession,
  AHW52OrtslisteContracts, AHW52ConfiguredOrtslisteRepository,
  AHW52OrtslisteViewModel, AHNOrtsliste, AHNOrtBearbeiten, AHW52ChangeEvents,
  AHNHauptfenster;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TOrtsRepoStub = class(TInterfacedObject, IAHW52OrtslisteRepository)
  public
    Items: TStringList;
    CanEditResult: Boolean;
    DetailsKnown: Boolean;
    Details: TAHW52OrtDetails;
    SaveCalls: Integer;
    LastAlter, LastNeuer: string;
    LastDetails: TAHW52OrtDetails;
    LastAlleVorkommen: Boolean;
    LastPersonNummer: LongInt;
    Changes: TAHW52ChangeEvents;
    constructor Create;
    destructor Destroy; override;
    function ReadOrte: TAHW52OrtslisteItems;
    function CanEdit: Boolean;
    function LeseOrtsdetails(const AOrt: string;
      out ADetails: TAHW52OrtDetails): Boolean;
    procedure SpeichereOrt(const AAlterName, ANeuerName: string;
      const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
      AAktuellePersonNummer: LongInt);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

  TOrtsVMStub = class(TInterfacedObject, IAHW52OrtslisteViewModel)
  public
    CanEditResult: Boolean;
    SaveCalls: Integer;
    LastAlter, LastNeuer: string;
    LastDetails: TAHW52OrtDetails;
    LastAlleVorkommen: Boolean;
    RaiseOnSave: Boolean;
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

  TTestForm14 = class(TForm14)
  public
    OpenCalls: Integer;
    OpenedOrt: string;
    HintCalls: Integer;
    SaveFileName: string;
    AcceptSave: Boolean;
    procedure OeffneOrtBearbeiten(const AOrt: string); override;
    function FrageSpeicherdatei(var ADateiname: string): Boolean; override;
    procedure ZeigeLeererEintragHinweis; override;
  end;

  TTestForm33 = class(TForm33)
  public
    ErrorCalls: Integer;
    LastError: string;
    procedure FehlerMelden(const AText: string); override;
  end;

function SyntheticDetails: TAHW52OrtDetails;
begin
  Result := Default(TAHW52OrtDetails);
  Result.Ort := 'Bonn';
  Result.PLZ := '53111';
  Result.Land := 'Deutschland';
  Result.RegBez := 'Koeln';
  Result.Gov := 'DEU';
  Result.Bland := 'NRW';
  Result.Gde := 'Bonn';
  Result.Pfr := 'St. Martin';
  Result.Lkr := 'Rhein-Sieg';
  Result.Abk := 'BN';
  Result.Lg := '7.10';
  Result.Bg := '50.73';
  Result.Maid := 'JO30';
end;

procedure WriteSyntheticTable(const AFileName, ATableName: string;
  const AFieldNames: array of string; const AFieldTypes: array of Byte;
  const AFieldWidths: array of Byte; APrimaryIndex: Integer;
  const ARows: TSyntheticRows);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, J, RecordSize: SizeInt;
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to High(AFieldNames) do
    Inc(RecordSize, AFieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := Length(AFieldNames);
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + Length(AFieldNames) * 2 + 4 +
    Length(AFieldNames) * 4;
  Move(ATableName[1], Template[TableNameOffset], Length(ATableName));
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to High(AFieldNames) do
  begin
    Template[$78 + I * 2] := AFieldTypes[I];
    Template[$79 + I * 2] := AFieldWidths[I];
    Move(AFieldNames[I][1], Template[FieldNamesOffset],
      Length(AFieldNames[I]));
    Inc(FieldNamesOffset, Length(AFieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, Length(AFieldNames) * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := Byte(AFieldWidths[APrimaryIndex] + 6);
  IndexTemplate[1] := Byte((AFieldWidths[APrimaryIndex] + 6) shr 8);
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := AFieldTypes[APrimaryIndex];
  IndexTemplate[$59] := AFieldWidths[APrimaryIndex];

  SetLength(Fields, Length(AFieldNames));
  for I := 0 to High(AFieldNames) do
  begin
    Fields[I].Name := AFieldNames[I];
    Fields[I].TypeCode := AFieldTypes[I];
    Fields[I].Length := AFieldWidths[I];
  end;
  SetLength(Rows, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    SetLength(Rows[I], Length(AFieldNames));
    for J := 0 to High(AFieldNames) do
    begin
      if J < Length(ARows[I]) then
        Rows[I][J] := UTF8Decode(ARows[I][J])
      else
        Rows[I][J] := '';
    end;
  end;
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields,
    APrimaryIndex, Rows);

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(AFileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

procedure CreateSyntheticPlaceTenant(const ATenant: string);
const
  PersonFields: array[0..6] of string =
    ('Nummer', 'Name', 'Vornamen', 'Gebort', 'Taufort', 'Stort', 'Begort');
  PersonTypes: array[0..6] of Byte =
    ($04, $01, $01, $01, $01, $01, $01);
  PersonWidths: array[0..6] of Byte = (4, 15, 15, 20, 20, 20, 20);
  MarriageFields: array[0..5] of string =
    ('Numr', 'Nummer', 'Epnum', 'Hort', 'Saort', 'Schort');
  MarriageTypes: array[0..5] of Byte = ($16, $04, $04, $01, $01, $01);
  MarriageWidths: array[0..5] of Byte = (4, 4, 4, 40, 40, 40);
  PlaceFields: array[0..12] of string =
    ('Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
     'Abk', 'Lg', 'Bg', 'Maid');
  PlaceWidths: array[0..12] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);
var
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic place tenant.');
  for I := 0 to High(PlaceTypes) do PlaceTypes[I] := $01;

  PersonRows := nil;
  SetLength(PersonRows, 3);
  SetLength(PersonRows[0], 7);
  PersonRows[0][0] := '10';
  PersonRows[0][1] := 'Mueller';
  PersonRows[0][2] := 'Anna';
  PersonRows[0][3] := 'Bonn';
  PersonRows[0][4] := 'Koeln';
  SetLength(PersonRows[1], 7);
  PersonRows[1][0] := '20';
  PersonRows[1][1] := 'Schmidt';
  PersonRows[1][2] := 'Paul';
  PersonRows[1][3] := 'Berlin';
  PersonRows[1][4] := 'Hamburg';
  PersonRows[1][5] := 'Muenchen';
  SetLength(PersonRows[2], 7);
  PersonRows[2][0] := '30';
  PersonRows[2][1] := 'Mueller';
  PersonRows[2][2] := 'Lena';
  PersonRows[2][3] := 'Bonn';
  PersonRows[2][6] := 'Bonn';

  MarriageRows := nil;
  SetLength(MarriageRows, 2);
  SetLength(MarriageRows[0], 6);
  MarriageRows[0][1] := '10';
  MarriageRows[0][2] := '30';
  MarriageRows[0][3] := 'Bonn';
  MarriageRows[0][4] := 'Koeln';
  MarriageRows[0][5] := 'Bonn';
  SetLength(MarriageRows[1], 6);
  MarriageRows[1][1] := '20';
  MarriageRows[1][2] := '40';
  MarriageRows[1][3] := 'Berlin';
  MarriageRows[1][5] := 'Muenchen';

  PlaceRows := nil;
  SetLength(PlaceRows, 3);
  SetLength(PlaceRows[0], 13);
  PlaceRows[0][0] := 'Berlin';
  PlaceRows[0][1] := '10115';
  PlaceRows[0][9] := 'B';
  SetLength(PlaceRows[1], 13);
  PlaceRows[1][0] := 'Bonn';
  PlaceRows[1][1] := '53111';
  PlaceRows[1][2] := 'Deutschland';
  PlaceRows[1][3] := 'Koeln';
  PlaceRows[1][4] := 'DEU';
  PlaceRows[1][5] := 'NRW';
  PlaceRows[1][6] := 'Bonn';
  PlaceRows[1][7] := 'St. Martin';
  PlaceRows[1][8] := 'Rhein-Sieg';
  PlaceRows[1][9] := 'BN';
  PlaceRows[1][10] := '7.10';
  PlaceRows[1][11] := '50.73';
  PlaceRows[1][12] := 'JO30';
  SetLength(PlaceRows[2], 13);
  PlaceRows[2][0] := 'Koeln';
  PlaceRows[2][1] := '50667';
  PlaceRows[2][2] := 'Deutschland';
  PlaceRows[2][3] := 'Koeln';
  PlaceRows[2][4] := 'DEU';
  PlaceRows[2][5] := 'NRW';
  PlaceRows[2][6] := 'Koeln';
  PlaceRows[2][7] := 'Dom';
  PlaceRows[2][8] := 'Koeln';
  PlaceRows[2][9] := 'K';
  PlaceRows[2][10] := '6.95';
  PlaceRows[2][11] := '50.94';
  PlaceRows[2][12] := 'JO30';

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticPlacePerson', PersonFields, PersonTypes, PersonWidths, 0,
    PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticPlaceMarriage', MarriageFields, MarriageTypes, MarriageWidths, 0,
    MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticPlace', PlaceFields, PlaceTypes, PlaceWidths, 0, PlaceRows);
end;

procedure RemoveSyntheticTenant(const ARoot, ATenant: string);
var
  Search: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ATenant) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') and
         ((Search.Attr and faDirectory) = 0) then
        DeleteFile(IncludeTrailingPathDelimiter(ATenant) + Search.Name);
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(ExcludeTrailingPathDelimiter(ATenant));
  RemoveDir(ExcludeTrailingPathDelimiter(ARoot));
end;

{ TOrtsRepoStub }

constructor TOrtsRepoStub.Create;
begin
  inherited Create;
  Items := TStringList.Create;
  Details := SyntheticDetails;
  Changes := TAHW52ChangeEvents.Create;
end;

destructor TOrtsRepoStub.Destroy;
begin
  Changes.Free;
  Items.Free;
  inherited Destroy;
end;

function TOrtsRepoStub.ReadOrte: TAHW52OrtslisteItems;
var
  I: Integer;
begin
  Result := nil;
  SetLength(Result, Items.Count);
  for I := 0 to Items.Count - 1 do Result[I] := Items[I];
end;

function TOrtsRepoStub.CanEdit: Boolean;
begin
  Result := CanEditResult;
end;

function TOrtsRepoStub.LeseOrtsdetails(const AOrt: string;
  out ADetails: TAHW52OrtDetails): Boolean;
begin
  ADetails := Details;
  Result := DetailsKnown;
  if Result and (ADetails.Ort = '') then ADetails.Ort := AOrt;
end;

procedure TOrtsRepoStub.SpeichereOrt(const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
  AAktuellePersonNummer: LongInt);
begin
  Inc(SaveCalls);
  LastAlter := AAlterName;
  LastNeuer := ANeuerName;
  LastDetails := ADetails;
  LastAlleVorkommen := AAlleVorkommen;
  LastPersonNummer := AAktuellePersonNummer;
  Changes.Notify(Self);
end;

procedure TOrtsRepoStub.SubscribeChanged(AHandler: TNotifyEvent);
begin
  Changes.Subscribe(AHandler);
end;

procedure TOrtsRepoStub.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  Changes.Unsubscribe(AHandler);
end;

{ TOrtsVMStub }

procedure TOrtsVMStub.Refresh;
begin
end;

function TOrtsVMStub.Orte: TAHW52OrtslisteItems;
begin
  Result := nil;
end;

procedure TOrtsVMStub.SelectOrt(const AOrt: string);
begin
  if AOrt = AOrt then ;
end;

function TOrtsVMStub.SelectedOrt: string;
begin
  Result := '';
end;

function TOrtsVMStub.CanEdit: Boolean;
begin
  Result := CanEditResult;
end;

function TOrtsVMStub.LeseOrtsdetails(const AOrt: string;
  out ADetails: TAHW52OrtDetails): Boolean;
begin
  ADetails := Default(TAHW52OrtDetails);
  ADetails.Ort := AOrt;
  Result := True;
end;

procedure TOrtsVMStub.SpeichereOrt(const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean);
begin
  if RaiseOnSave then
    raise Exception.Create('Speicherfehler');
  Inc(SaveCalls);
  LastAlter := AAlterName;
  LastNeuer := ANeuerName;
  LastDetails := ADetails;
  LastAlleVorkommen := AAlleVorkommen;
end;

procedure TOrtsVMStub.SubscribeChanged(AHandler: TNotifyEvent);
begin
  if AHandler = nil then ;
end;

procedure TOrtsVMStub.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  if AHandler = nil then ;
end;

{ TTestForm14 }

procedure TTestForm14.OeffneOrtBearbeiten(const AOrt: string);
begin
  Inc(OpenCalls);
  OpenedOrt := AOrt;
end;

function TTestForm14.FrageSpeicherdatei(var ADateiname: string): Boolean;
begin
  Result := AcceptSave;
  if Result then ADateiname := SaveFileName;
end;

procedure TTestForm14.ZeigeLeererEintragHinweis;
begin
  Inc(HintCalls);
end;

{ TTestForm33 }

procedure TTestForm33.FehlerMelden(const AText: string);
begin
  Inc(ErrorCalls);
  LastError := AText;
end;

{ Tests }

procedure TTestAHW52OrtsVerwaltung.TestForm14StreamsReferenceComponents;
var
  Form: TForm14;
begin
  Application.Initialize;
  Form := TForm14.Create(nil);
  try
    AssertEquals('Orts-Verwaltung', Form.Caption);
    AssertEquals(339, Form.ClientWidth);
    AssertEquals(478, Form.ClientHeight);
    AssertEquals(6, Form.ComponentCount);
    AssertTrue(Form.FindComponent('bbtFertig') is TBitBtn);
    AssertTrue(Form.FindComponent('shpTrennlinie') is TShape);
    AssertTrue(Form.FindComponent('btnSuchen') is TButton);
    AssertTrue(Form.FindComponent('chkGenau') is TCheckBox);
    AssertTrue(Form.FindComponent('lstOrte') is TListBox);
    AssertTrue(Form.FindComponent('btnSpeichern') is TButton);
    AssertEquals('Fertig', Form.bbtFertig.Caption);
    AssertEquals('Suchen', Form.btnSuchen.Caption);
    AssertEquals('genau', Form.chkGenau.Caption);
    AssertEquals('Speichern', Form.btnSpeichern.Caption);
    AssertTrue(Form.ActiveControl = Form.lstOrte);
    AssertEquals('Details: Doppelclick auf Ortsname', Form.lstOrte.Hint);
    AssertTrue(Assigned(Form.lstOrte.OnClick));
    AssertTrue(Assigned(Form.lstOrte.OnDblClick));
    AssertTrue(Assigned(Form.lstOrte.OnKeyPress));
    AssertTrue(Assigned(Form.btnSuchen.OnClick));
    AssertTrue(Assigned(Form.btnSpeichern.OnClick));
    AssertTrue(Assigned(Form.bbtFertig.OnClick));
    AssertTrue(Assigned(Form.OnActivate));
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestForm14UsesViewModelAndOpensEditor;
var
  Repo: TOrtsRepoStub;
  VM: IAHW52OrtslisteViewModel;
  Form: TTestForm14;
  Key: Char;
begin
  Application.Initialize;
  Repo := TOrtsRepoStub.Create;
  Form := nil;
  try
    Repo.Items.Add('Aachen');
    Repo.Items.Add('Bonn');
    Repo.Items.Add('Koeln');
    Repo.CanEditResult := True;
    VM := CreateAHW52OrtslisteViewModel(Repo, 10);
    Form := TTestForm14.Create(nil);
    Form.SetViewModel(VM);
    AssertEquals(3, Form.lstOrte.Items.Count);
    AssertEquals('Aachen', Form.lstOrte.Items[0]);
    AssertEquals('Bonn', Form.lstOrte.Items[1]);
    AssertEquals('Koeln', Form.lstOrte.Items[2]);

    Form.lstOrte.ItemIndex := 1;
    Form.lstOrteClick(nil);
    AssertEquals('Bonn', VM.SelectedOrt);
    Form.lstOrteDblClick(nil);
    AssertEquals(1, Form.OpenCalls);
    AssertEquals('Bonn', Form.OpenedOrt);

    Form.lstOrte.ItemIndex := 2;
    Key := #13;
    Form.lstOrteKeyPress(nil, Key);
    AssertEquals(0, Ord(Key));
    AssertEquals(2, Form.OpenCalls);
    AssertEquals('Koeln', Form.OpenedOrt);

    Form.lstOrte.ItemIndex := -1;
    Form.lstOrteDblClick(nil);
    AssertEquals(1, Form.HintCalls);
    AssertEquals(2, Form.OpenCalls);

    Form.lstOrte.ItemIndex := 1;
    Form.bbtFertigClick(nil);
    AssertEquals('', VM.SelectedOrt);
  finally
    Form.Free;
    VM := nil;
    Repo := nil;
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestForm14SaveListWritesTextFile;
var
  Repo: TOrtsRepoStub;
  VM: IAHW52OrtslisteViewModel;
  Form: TTestForm14;
  FileName: string;
  Lines: TStringList;
begin
  Application.Initialize;
  FileName := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52OrteListe-' + IntToStr(GetTickCount64) + '.txt';
  Repo := TOrtsRepoStub.Create;
  Lines := TStringList.Create;
  Form := nil;
  try
    Repo.Items.Add('Aachen');
    Repo.Items.Add('Bonn');
    Repo.Items.Add('Koeln');
    VM := CreateAHW52OrtslisteViewModel(Repo, 0);
    Form := TTestForm14.Create(nil);
    Form.SetViewModel(VM);
    Form.SaveFileName := FileName;
    Form.AcceptSave := True;
    Form.btnSpeichernClick(nil);
    AssertTrue(FileExists(FileName));
    Lines.LoadFromFile(FileName);
    AssertEquals(5, Lines.Count);
    AssertEquals('Orte', Lines[0]);
    AssertEquals(' ', Lines[1]);
    AssertEquals('Aachen', Lines[2]);
    AssertEquals('Bonn', Lines[3]);
    AssertEquals('Koeln', Lines[4]);

    DeleteFile(FileName);
    Form.AcceptSave := False;
    Form.btnSuchenClick(nil);
    AssertFalse(FileExists(FileName));
  finally
    Form.Free;
    VM := nil;
    Repo := nil;
    Lines.Free;
    if FileExists(FileName) then DeleteFile(FileName);
  end;
end;

procedure TTestAHW52OrtsVerwaltung.
  TestForm33StreamsReferenceComponentsAndBindings;
var
  Form: TForm33;
begin
  Application.Initialize;
  Form := TForm33.Create(nil);
  try
    AssertEquals('Orts-Verwaltung', Form.Caption);
    AssertEquals(410, Form.ClientWidth);
    AssertEquals(535, Form.ClientHeight);
    AssertEquals('Abk', Form.dbeAbk.DataField);
    AssertEquals('Gde', Form.dbeGde.DataField);
    AssertEquals('Lkr', Form.dbeLkr.DataField);
    AssertEquals('Bland', Form.dbeBland.DataField);
    AssertEquals('Land', Form.dbeLand.DataField);
    AssertEquals('Pfr', Form.dbePfr.DataField);
    AssertEquals('Lg', Form.dbeLg.DataField);
    AssertEquals('Bg', Form.dbeBg.DataField);
    AssertEquals('RegBez', Form.dbeRegBez.DataField);
    AssertEquals('PLZ', Form.dbePLZ.DataField);
    AssertEquals('Gov', Form.dbeGov.DataField);
    AssertEquals('Maid', Form.dbeMaid.DataField);
    AssertTrue(Form.dbeAbk.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeGde.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeLkr.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeBland.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeLand.DataSource = Form.dscOrte);
    AssertTrue(Form.dbePfr.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeLg.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeBg.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeRegBez.DataSource = Form.dscOrte);
    AssertTrue(Form.dbePLZ.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeGov.DataSource = Form.dscOrte);
    AssertTrue(Form.dbeMaid.DataSource = Form.dscOrte);
    AssertTrue(Form.dscOrte.DataSet <> nil);
    AssertTrue(Form.radWert1.Checked);
    AssertTrue(Form.panWert1.Visible);
    AssertEquals('Neuer Orts-Name', Form.lblNeuerOrtsName.Caption);
    AssertEquals('Fertig', Form.bbtFertig.Caption);
    AssertEquals('Abbruch', Form.bbtAbbruch.Caption);
    AssertTrue(Assigned(Form.OnActivate));
    AssertTrue(Assigned(Form.OnKeyPress));
    AssertTrue(Assigned(Form.bbtFertig.OnClick));
    AssertTrue(Assigned(Form.bbtAbbruch.OnClick));
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestForm33SavePassesEditedValues;
var
  VM: TOrtsVMStub;
  Form: TTestForm33;
  Details: TAHW52OrtDetails;
  Data: TDataSet;
begin
  Application.Initialize;
  VM := TOrtsVMStub.Create;
  Form := TTestForm33.Create(nil);
  try
    VM.CanEditResult := True;
    Details := SyntheticDetails;
    Form.SetViewModel(VM);
    Form.SetzeOrt('Bonn', Details, True);
    AssertEquals('Aktueller Orts-Name: Bonn', Form.lblWert12.Caption);
    AssertEquals('Bonn', Form.edtName.Text);
    AssertEquals('53111', Form.dbePLZ.Text);
    AssertEquals('BN', Form.dbeAbk.Text);
    AssertFalse(Form.edtName.ReadOnly);
    AssertFalse(Form.dbePLZ.ReadOnly);
    AssertTrue(Form.bbtFertig.Enabled);

    Data := Form.dscOrte.DataSet;
    Data.Edit;
    Data.FieldByName('PLZ').AsString := '99999';
    Data.FieldByName('Abk').AsString := 'XX';
    Data.Post;
    Form.edtName.Text := 'Bonn-Neu';
    Form.radAlleVorkommen228ndern.Checked := True;
    Form.bbtFertigClick(nil);

    AssertEquals(1, VM.SaveCalls);
    AssertEquals('Bonn', VM.LastAlter);
    AssertEquals('Bonn-Neu', VM.LastNeuer);
    AssertEquals('99999', VM.LastDetails.PLZ);
    AssertEquals('XX', VM.LastDetails.Abk);
    AssertEquals('Deutschland', VM.LastDetails.Land);
    AssertTrue(VM.LastAlleVorkommen);
    AssertEquals(Ord(mrOk), Ord(Form.ModalResult));
  finally
    Form.Free;
    VM := nil;
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestForm33SaveFailureKeepsFormOpen;
var
  VM: TOrtsVMStub;
  Form: TTestForm33;
begin
  Application.Initialize;
  VM := TOrtsVMStub.Create;
  Form := TTestForm33.Create(nil);
  try
    VM.CanEditResult := True;
    VM.RaiseOnSave := True;
    Form.SetViewModel(VM);
    Form.SetzeOrt('Bonn', SyntheticDetails, True);
    Form.bbtFertigClick(nil);
    AssertEquals(1, Form.ErrorCalls);
    AssertEquals('Speicherfehler', Form.LastError);
    AssertEquals(0, VM.SaveCalls);
    AssertFalse(Form.ModalResult = mrOk);
  finally
    Form.Free;
    VM := nil;
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestForm33ReadOnlyDisablesEditing;
var
  VM: TOrtsVMStub;
  Form: TTestForm33;
begin
  Application.Initialize;
  VM := TOrtsVMStub.Create;
  Form := TTestForm33.Create(nil);
  try
    VM.CanEditResult := False;
    Form.SetViewModel(VM);
    Form.SetzeOrt('Bonn', SyntheticDetails, False);
    AssertTrue(Form.edtName.ReadOnly);
    AssertTrue(Form.dbePLZ.ReadOnly);
    AssertTrue(Form.dbeAbk.ReadOnly);
    AssertFalse(Form.radWert1.Enabled);
    AssertFalse(Form.radAlleVorkommen228ndern.Enabled);
    AssertFalse(Form.bbtFertig.Enabled);
    Form.bbtFertigClick(nil);
    AssertEquals(0, VM.SaveCalls);
  finally
    Form.Free;
    VM := nil;
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestAdapterPlaceListSortedAndPositioned;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Liste: TStringList;
  Details: TAHW52OrtDetails;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52OrteList-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticPlaceTenant(Tenant);
  Module := nil;
  Liste := TStringList.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant);
    Module.LeseOrtsliste(Liste);
    AssertEquals(3, Liste.Count);
    AssertEquals('Berlin', Liste[0]);
    AssertEquals('Bonn', Liste[1]);
    AssertEquals('Koeln', Liste[2]);
    AssertEquals('Ort', Module.Table13.IndexFieldNames);

    Module.PositioniereListenort('Koeln');
    AssertEquals('Koeln', Module.Table13Ort.AsString);

    AssertTrue(Module.LeseOrtDetails('Bonn', Details));
    AssertEquals('Bonn', Details.Ort);
    AssertEquals('53111', Details.PLZ);
    AssertEquals('Deutschland', Details.Land);
    AssertEquals('DEU', Details.Gov);
    AssertEquals('BN', Details.Abk);
    AssertEquals('JO30', Details.Maid);

    Liste.Clear;
    Module.ReadConfiguredPlaces(Liste);
    AssertEquals(3, Liste.Count);
    AssertEquals('Berlin', Liste[0]);
    AssertEquals('Bonn', Liste[1]);
    AssertEquals('Koeln', Liste[2]);
    AssertFalse(Module.LeseOrtDetails('Nirgendwo', Details));
  finally
    Liste.Free;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestConfiguredRepositoryAndViewModelReadOnly;
var
  Root, Tenant: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Repo: IAHW52OrtslisteRepository;
  VM: IAHW52OrtslisteViewModel;
  Items: TAHW52OrtslisteItems;
  Details: TAHW52OrtDetails;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52OrteRepo-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticPlaceTenant(Tenant);
  Owner := TComponent.Create(nil);
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Repo := CreateAHW52ConfiguredOrtslisteRepository(Session);
    VM := CreateAHW52OrtslisteViewModel(Repo, 10);
    AssertFalse('Place editing stays disabled until DBParadox supports LOC.db writes.',
      VM.CanEdit);
    VM.Refresh;
    Items := VM.Orte;
    AssertEquals(3, Length(Items));
    AssertEquals('Berlin', Items[0]);
    AssertEquals('Bonn', Items[1]);
    AssertEquals('Koeln', Items[2]);
    VM.SelectOrt('Bonn');
    AssertEquals('Bonn', VM.SelectedOrt);
    AssertTrue(VM.LeseOrtsdetails('Bonn', Details));
    AssertEquals('53111', Details.PLZ);
    AssertEquals('BN', Details.Abk);
    Rejected := False;
    try
      VM.SpeichereOrt('Bonn', 'Bonn-Neu', Details, False);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('The read-only place repository must reject writes.', Rejected);
  finally
    VM := nil;
    Repo := nil;
    Session := nil;
    Owner.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52OrtsVerwaltung.TestMainWindowOrtsDateiMenu;
var
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52OrteMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticPlaceTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('OrtsDatei1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('Orts-Verwaltung', Item.Caption);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse('Orts-Verwaltung is disabled without tenant.', Item.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('Orts-Verwaltung is enabled with tenant.', Item.Enabled);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52OrtsVerwaltung);
end.
