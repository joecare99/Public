unit AHW52FokoEditorFormTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TAHW52FokoEditorFormTests = class(TTestCase)
  published
    procedure StreamsReferenceFinishButton;
    procedure StreamsReferenceToolbar;
    procedure StreamsReferenceRowDeleteMenu;
    procedure FinishesWithPostalCodePrompt;
    procedure DisplaysRowsReadOnly;
    procedure ReportsEmptyFokoFile;
    procedure RejectsWritableDataSet;
    procedure SortsRowsByNameAndOrt;
    procedure TitleClickSortsByColumnTitle;
    procedure ExportsTextFileInCurrentOrder;
    procedure CreatesPreviewAndInvokesPreviewDialog;
  end;

implementation

uses
  Classes, SysUtils, DB, BufDataset, Forms, Controls, StdCtrls, Buttons,
  Dialogs, Graphics, Types, Menus,
  AHNFokoBearbeiten, AHNFokoDaten, AHW52FokoEditorRepository, AHW52BufDataset,
  AHNFokoText, ReportPdfContracts;

type
  TTestRepository = class(TInterfacedObject, IAHW52FokoEditorRepository)
  private
    FDataSet: TBufDataset;
  public
    constructor Create(ADataSet: TBufDataset);
    destructor Destroy; override;
    function OpenRows: TBufDataset;
    function CanDelete: Boolean;
    procedure DeleteRow(ARecordNumber: Integer);
  end;

  TTestFokoForm = class(TForm21)
  public
    VorschauAufgerufen: Boolean;
    VorschauSeiten: Integer;
    VorschauBreite: Integer;
    VorschauHoehe: Integer;
    WeiterEditierenAntwort: Boolean;
    LoeschenAntwort: Boolean;
    FragePLZAufgerufen: Boolean;
    FrageLoeschenAufgerufen: Boolean;
    Fehlermeldung: string;
  protected
    procedure ZeigeFokoVorschau(const APages: IReportPageSource); override;
    function FrageFehlendePLZWeiterEditieren: Boolean; override;
    function FrageZeileLoeschen: Boolean; override;
    procedure FehlerMelden(const AText: string); override;
  end;

constructor TTestRepository.Create(ADataSet: TBufDataset);
begin
  inherited Create;
  FDataSet := ADataSet;
end;

destructor TTestRepository.Destroy;
begin
  FDataSet.Free;
  inherited Destroy;
end;

function TTestRepository.OpenRows: TBufDataset;
begin
  Result := FDataSet;
  FDataSet := nil;
end;

function TTestRepository.CanDelete: Boolean;
begin
  Result := False;
end;

procedure TTestRepository.DeleteRow(ARecordNumber: Integer);
begin
  if ARecordNumber = ARecordNumber then ;
  raise EInvalidOperation.Create('Deletion is not supported by this stub.');
end;

procedure TTestFokoForm.ZeigeFokoVorschau(const APages: IReportPageSource);
var
  Definition: TReportPageDefinition;
begin
  VorschauAufgerufen := True;
  VorschauSeiten := APages.GetPageCount;
  Definition := APages.GetPageDefinition(0);
  VorschauBreite := Definition.WidthPoints;
  VorschauHoehe := Definition.HeightPoints;
end;

function TTestFokoForm.FrageFehlendePLZWeiterEditieren: Boolean;
begin
  FragePLZAufgerufen := True;
  Result := WeiterEditierenAntwort;
end;

function TTestFokoForm.FrageZeileLoeschen: Boolean;
begin
  FrageLoeschenAufgerufen := True;
  Result := LoeschenAntwort;
end;

procedure TTestFokoForm.FehlerMelden(const AText: string);
begin
  Fehlermeldung := AText;
end;

function CreateRows(const AAddRecord: Boolean): TBufDataset;
const
  FieldNames: array[0..13] of string = (
    'GV', 'MNR', 'NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT',
    'TER', 'MK', 'VON', 'BIS', 'ZTRL', 'KORRDAT', 'STD');
var
  Index: Integer;
begin
  Result := TAHW52BufDataset.Create(nil);
  for Index := Low(FieldNames) to High(FieldNames) do
    Result.FieldDefs.Add(FieldNames[Index], ftString, 32);
  Result.CreateDataset;
  Result.Open;
  if AAddRecord then
  begin
    Result.Append;
    Result.FieldByName('NAME').AsString := 'Musterverein';
    Result.FieldByName('PLZ_KZ').AsString := '12345';
    Result.FieldByName('ORT').AsString := 'Musterort';
    Result.Post;
  end;
  Result.ReadOnly := True;
end;

function CreateSortedRows: TBufDataset;
const
  FieldNames: array[0..13] of string = (
    'GV', 'MNR', 'NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT',
    'TER', 'MK', 'VON', 'BIS', 'ZTRL', 'KORRDAT', 'STD');
var
  Index: Integer;
begin
  Result := TAHW52BufDataset.Create(nil);
  for Index := Low(FieldNames) to High(FieldNames) do
    Result.FieldDefs.Add(FieldNames[Index], ftString, 32);
  Result.CreateDataset;
  Result.Open;
  Result.Append;
  Result.FieldByName('NAME').AsString := 'Zander';
  Result.FieldByName('BEKENN').AsString := 'ev';
  Result.FieldByName('STAAT').AsString := 'D';
  Result.FieldByName('PLZ_KZ').AsString := '52000';
  Result.FieldByName('ORT').AsString := 'Aachen';
  Result.FieldByName('TER').AsString := 'Wes';
  Result.FieldByName('MK').AsString := 'M';
  Result.FieldByName('VON').AsString := '1800';
  Result.FieldByName('BIS').AsString := '1900';
  Result.Post;
  Result.Append;
  Result.FieldByName('NAME').AsString := 'Adler';
  Result.FieldByName('BEKENN').AsString := 'rk';
  Result.FieldByName('STAAT').AsString := 'D';
  Result.FieldByName('PLZ_KZ').AsString := '';
  Result.FieldByName('ORT').AsString := 'Zwickau';
  Result.FieldByName('TER').AsString := 'Bay';
  Result.FieldByName('MK').AsString := 'N';
  Result.FieldByName('VON').AsString := '1810';
  Result.FieldByName('BIS').AsString := '1850';
  Result.Post;
  Result.First;
  Result.ReadOnly := True;
end;

procedure TAHW52FokoEditorFormTests.StreamsReferenceFinishButton;
var
  Form: TForm21;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  try
    AssertTrue(Form.FindComponent('sbtFertig') is TSpeedButton);
    AssertTrue(Assigned(Form.sbtFertig.OnClick));
  finally
    Form.Free;
  end;
end;

procedure TAHW52FokoEditorFormTests.StreamsReferenceToolbar;
var
  Form: TForm21;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  try
    AssertTrue(Form.FindComponent('lblSortierhinweis') is TLabel);
    AssertEquals('sortieren: klicken auf Titel (Name, Ort)',
      Form.lblSortierhinweis.Caption);
    AssertTrue(Form.FindComponent('sbtDrucken') is TSpeedButton);
    AssertTrue(Assigned(Form.sbtDrucken.OnClick));
    AssertTrue(Form.FindComponent('btnTextdateiSpeichern') is TButton);
    AssertEquals('Textdatei speichern',
      Form.btnTextdateiSpeichern.Caption);
    AssertTrue(Assigned(Form.btnTextdateiSpeichern.OnClick));
    AssertTrue(Form.FindComponent('dlgTextdatei') is TSaveDialog);
    AssertTrue(Assigned(Form.dbgFoko.OnTitleClick));
  finally
    Form.Free;
  end;
end;

procedure TAHW52FokoEditorFormTests.StreamsReferenceRowDeleteMenu;
var
  Form: TForm21;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  try
    AssertTrue(Form.FindComponent('mnuZeile') is TPopupMenu);
    AssertTrue(Form.FindComponent('mnuZeileLoeschen') is TMenuItem);
    AssertEquals('Zeile löschen', Form.mnuZeileLoeschen.Caption);
    AssertTrue(Assigned(Form.mnuZeileLoeschen.OnClick));
    AssertSame(Form.mnuZeile, Form.dbgFoko.PopupMenu);
    AssertSame(Form.mnuZeile, Form.lblSortierhinweis.PopupMenu);
    AssertEquals('FOKO-Datei editieren (PLZ unbedingt vollständig eingeben !)',
      Form.Caption);
  finally
    Form.Free;
  end;
end;

procedure TAHW52FokoEditorFormTests.FinishesWithPostalCodePrompt;
var
  Form: TTestFokoForm;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TTestFokoForm.Create(nil);
  Repository := TTestRepository.Create(CreateSortedRows);
  try
    Form.SetRepository(Repository);
    Form.WeiterEditierenAntwort := True;
    Form.ModalResult := mrNone;
    Form.sbtFertigClick(nil);
    AssertTrue('The missing-PLZ prompt must be shown.', Form.FragePLZAufgerufen);
    AssertEquals('Answering Yes keeps the editor open.', Ord(mrNone),
      Ord(Form.ModalResult));

    Form.FragePLZAufgerufen := False;
    Form.WeiterEditierenAntwort := False;
    Form.sbtFertigClick(nil);
    AssertTrue(Form.FragePLZAufgerufen);
    AssertEquals('Answering No closes with mrCancel.', Ord(mrCancel),
      Ord(Form.ModalResult));
  finally
    Form.Free;
    Repository := nil;
  end;

  Form := TTestFokoForm.Create(nil);
  Repository := TTestRepository.Create(CreateRows(True));
  try
    Form.SetRepository(Repository);
    Form.WeiterEditierenAntwort := True;
    Form.ModalResult := mrNone;
    Form.sbtFertigClick(nil);
    AssertFalse('No prompt is shown when all postal codes are present.',
      Form.FragePLZAufgerufen);
    AssertEquals('Completing the list closes with mrCancel.', Ord(mrCancel),
      Ord(Form.ModalResult));
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.DisplaysRowsReadOnly;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateRows(True));
  try
    Form.SetRepository(Repository);
    AssertTrue(Form.dbgFoko.ReadOnly);
    AssertTrue((Form.dbgFoko.DataSource.DataSet as TBufDataset).ReadOnly);
    AssertEquals('1 Eintrag (nur Lesen).', Form.lblStatus.Caption);
    AssertEquals('Musterverein',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.ReportsEmptyFokoFile;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateRows(False));
  try
    Form.SetRepository(Repository);
    AssertEquals('Die FOKO-Datei enthält keine Einträge.',
      Form.lblStatus.Caption);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.RejectsWritableDataSet;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
  DataSet: TBufDataset;
  Raised: Boolean;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  DataSet := CreateRows(False);
  DataSet.ReadOnly := False;
  Repository := TTestRepository.Create(DataSet);
  Raised := False;
  try
    try
      Form.SetRepository(Repository);
    except
      on E: EDatabaseError do Raised := True;
    end;
    AssertTrue('Writable FOKO data must not be bound to the editor.', Raised);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.SortsRowsByNameAndOrt;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateSortedRows);
  try
    Form.SetRepository(Repository);
    AssertEquals('Zander',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);

    Form.SortiereListe(fsName);
    AssertEquals('Adler',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
    AssertTrue('Sortierte Daten bleiben schreibgeschützt.',
      (Form.dbgFoko.DataSource.DataSet as TBufDataset).ReadOnly);

    Form.SortiereListe(fsOrt);
    AssertEquals('Zander',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
    AssertEquals('Aachen',
      Form.dbgFoko.DataSource.DataSet.FieldByName('ORT').AsString);

    Form.SortiereListe(fsUnveraendert);
    AssertEquals('Aachen',
      Form.dbgFoko.DataSource.DataSet.FieldByName('ORT').AsString);

    AssertEquals(1, Form.ZaehleOhnePLZ);
    AssertEquals('Zander',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.TitleClickSortsByColumnTitle;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateSortedRows);
  try
    Form.SetRepository(Repository);
    AssertTrue(Form.dbgFoko.Columns.Count >= 5);
    Form.dbgFoko.Columns[0].Title.Caption := 'NAME';
    Form.dbgFokoTitleClick(nil, Form.dbgFoko.Columns[0]);
    AssertEquals('Adler',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
    Form.dbgFoko.Columns[4].Title.Caption := 'ORT';
    Form.dbgFokoTitleClick(nil, Form.dbgFoko.Columns[4]);
    AssertEquals('Aachen',
      Form.dbgFoko.DataSource.DataSet.FieldByName('ORT').AsString);
    Form.dbgFokoTitleClick(nil, nil);
    AssertEquals('Aachen',
      Form.dbgFoko.DataSource.DataSet.FieldByName('ORT').AsString);
  finally
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.ExportsTextFileInCurrentOrder;
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
  FileName: string;
  Lines: TStringList;
begin
  Application.Initialize;
  Form := TForm21.Create(nil);
  Repository := TTestRepository.Create(CreateSortedRows);
  Lines := TStringList.Create;
  FileName := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FokoExport-' + IntToStr(GetTickCount64) + '.txt';
  try
    Form.SetRepository(Repository);
    Form.SortiereListe(fsName);
    Form.TextdateiSpeichern(FileName);
    Lines.LoadFromFile(FileName);
    AssertEquals(3, Lines.Count);
    AssertEquals(FokoTextKopf, Lines[0]);
    AssertEquals('Adler'#9'rk'#9'D'#9#9'Zwickau'#9'Bay'#9'N'#9'18101850',
      Lines[1]);
    AssertEquals('Zander'#9'ev'#9'D'#9'52000'#9'Aachen'#9'Wes'#9'M'#9'18001900',
      Lines[2]);
    AssertEquals('Adler',
      Form.dbgFoko.DataSource.DataSet.FieldByName('NAME').AsString);
  finally
    Lines.Free;
    if FileExists(FileName) then DeleteFile(FileName);
    Form.Free;
    Repository := nil;
  end;
end;

procedure TAHW52FokoEditorFormTests.CreatesPreviewAndInvokesPreviewDialog;
var
  Form: TTestFokoForm;
  Repository: IAHW52FokoEditorRepository;
  Pages: IReportPageSource;
  Bitmap: TBitmap;
  Definition: TReportPageDefinition;
begin
  Application.Initialize;
  Form := TTestFokoForm.Create(nil);
  Repository := TTestRepository.Create(CreateSortedRows);
  Bitmap := TBitmap.Create;
  try
    Form.SetRepository(Repository);
    Form.sbtDruckenClick(nil);
    AssertTrue(Form.VorschauAufgerufen);
    AssertEquals(1, Form.VorschauSeiten);
    AssertEquals(596, Form.VorschauBreite);
    AssertEquals(842, Form.VorschauHoehe);

    Pages := Form.ErzeugeVorschauSeiten;
    Definition := Pages.GetPageDefinition(0);
    AssertEquals(596, Definition.WidthPoints);
    AssertEquals(842, Definition.HeightPoints);
    AssertTrue(Definition.Orientation = rpoPortrait);
    Bitmap.SetSize(794, 1123);
    Pages.RenderPage(0, Bitmap.Canvas, Rect(0, 0, 794, 1123));
  finally
    Bitmap.Free;
    Form.Free;
    Repository := nil;
  end;
end;

initialization
  RegisterTest(TAHW52FokoEditorFormTests);

end.
