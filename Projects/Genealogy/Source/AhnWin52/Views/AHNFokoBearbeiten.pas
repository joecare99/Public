unit AHNFokoBearbeiten;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Forms, Controls, StdCtrls, Buttons, Dialogs, Menus, DB, BufDataset,
  DBGrids, Grids, AHW52FokoEditorRepository, AHNFokoDaten,
  ReportPdfContracts;

type
  TForm21 = class(TForm)
    lblSortierhinweis: TLabel;
    lblStatus: TLabel;
    sbtDrucken: TSpeedButton;
    btnTextdateiSpeichern: TButton;
    sbtFertig: TSpeedButton;
    dbgFoko: TDBGrid;
    mnuZeile: TPopupMenu;
    mnuZeileLoeschen: TMenuItem;
    dlgTextdatei: TSaveDialog;
    procedure sbtDruckenClick(Sender: TObject);
    procedure btnTextdateiSpeichernClick(Sender: TObject);
    procedure sbtFertigClick(Sender: TObject);
    procedure dbgFokoTitleClick(Sender: TObject; Column: TColumn);
    procedure mnuZeileLoeschenClick(Sender: TObject);
  private
    FDataSet: TBufDataset;
    FDataSource: TDataSource;
    FRepository: IAHW52FokoEditorRepository;
    FExportdatei: TextFile;
    FSortierung: TFokoSortierung;
    procedure SchreibeExportzeile(const AZeile: TFokoExportzeile);
    function FeldWert(const AName: string): string;
    procedure SortiereNachFeld(const AFieldName: string);
    procedure LoescheAktuelleZeile;
  public
    destructor Destroy; override;
    procedure SetRepository(const ARepository: IAHW52FokoEditorRepository);
    procedure LoadRows;
    function EintraegeAnzahl: Integer;
    function ZaehleOhnePLZ: Integer;
    procedure SortiereListe(ASortierung: TFokoSortierung);
    procedure ScanneExport(AEmpfaenger: TFokoExportempfaenger);
    procedure TextdateiSpeichern(const AFileName: string);
    function ErzeugeVorschauSeiten: IReportPageSource;
  protected
    procedure ZeigeFokoVorschau(const APages: IReportPageSource); virtual;
    function FrageZeileLoeschen: Boolean; virtual;
    function FrageFehlendePLZWeiterEditieren: Boolean; virtual;
    procedure FehlerMelden(const AText: string); virtual;
  end;

implementation

uses
  SysUtils, LazUTF8, AHNFokoText, AHNGlobaleSucheVorschauSeiten,
  AHNDruckvorschau, FpPdfReportWriter, AHW52ReportPrinter, AHW52BufDataset;

{$R *.lfm}
{$WARN 5024 OFF}

destructor TForm21.Destroy;
begin
  if FDataSource <> nil then FDataSource.DataSet := nil;
  FreeAndNil(FDataSet);
  inherited Destroy;
end;

function TForm21.FeldWert(const AName: string): string;
var
  Field: TField;
begin
  Result := '';
  if FDataSet = nil then Exit;
  Field := FDataSet.FindField(AName);
  if Field <> nil then Result := Field.AsString;
end;

procedure TForm21.SetRepository(
  const ARepository: IAHW52FokoEditorRepository);
begin
  FRepository := ARepository;
  FSortierung := fsUnveraendert;
  LoadRows;
end;

procedure TForm21.LoadRows;
var
  NewDataSet: TBufDataset;
  CanDelete: Boolean;
begin
  if mnuZeileLoeschen <> nil then
    mnuZeileLoeschen.Enabled := False;
  if FRepository = nil then
  begin
    if FDataSource <> nil then FDataSource.DataSet := nil;
    FreeAndNil(FDataSet);
    lblStatus.Caption := 'Keine FOKO-Datenquelle verfügbar.';
    Exit;
  end;
  NewDataSet := FRepository.OpenRows;
  try
    if (NewDataSet = nil) or not NewDataSet.Active or
      not NewDataSet.ReadOnly then
      raise EDatabaseError.Create(
        'Die FOKO-Datenquelle muss aktiv und schreibgeschützt sein.');
    if FDataSource = nil then
      FDataSource := TDataSource.Create(Self);
    FDataSource.DataSet := NewDataSet;
    dbgFoko.DataSource := FDataSource;
    FreeAndNil(FDataSet);
    FDataSet := NewDataSet;
    NewDataSet := nil;
    CanDelete := FRepository.CanDelete;
    if mnuZeileLoeschen <> nil then
      mnuZeileLoeschen.Enabled := CanDelete;
    if FDataSet.IsEmpty then
      lblStatus.Caption := 'Die FOKO-Datei enthält keine Einträge.'
    else if FDataSet.RecordCount = 1 then
    begin
      if CanDelete then
        lblStatus.Caption := '1 Eintrag.'
      else
        lblStatus.Caption := '1 Eintrag (nur Lesen).';
    end
    else
    begin
      if CanDelete then
        lblStatus.Caption := Format('%d Einträge.',
          [FDataSet.RecordCount])
      else
        lblStatus.Caption := Format('%d Einträge (nur Lesen).',
          [FDataSet.RecordCount]);
    end;
  finally
    NewDataSet.Free;
  end;
end;

function TForm21.EintraegeAnzahl: Integer;
begin
  if FDataSet <> nil then
    Result := FDataSet.RecordCount
  else
    Result := 0;
end;

function TForm21.ZaehleOhnePLZ: Integer;
begin
  Result := 0;
  if (FDataSet = nil) or not FDataSet.Active then Exit;
  FDataSet.DisableControls;
  try
    FDataSet.First;
    while not FDataSet.EOF do
    begin
      if Trim(FeldWert('PLZ_KZ')) = '' then Inc(Result);
      FDataSet.Next;
    end;
  finally
    try
      FDataSet.First;
    finally
      FDataSet.EnableControls;
    end;
  end;
end;

procedure TForm21.SortiereNachFeld(const AFieldName: string);
var
  Keys: TStringList;
  Rows: array of array of string;
  NewDataSet: TBufDataset;
  HiddenField: TField;
  I, J, RowIndex: Integer;
begin
  if (FDataSet = nil) or not FDataSet.Active or
    (FDataSet.FindField(AFieldName) = nil) then Exit;
  if FDataSet.IsEmpty then
  begin
    FDataSet.First;
    Exit;
  end;
  Rows := nil;
  Keys := TStringList.Create;
  NewDataSet := nil;
  try
    Keys.CaseSensitive := False;
    SetLength(Rows, FDataSet.RecordCount);
    FDataSet.DisableControls;
    try
      FDataSet.First;
      I := 0;
      while not FDataSet.EOF do
      begin
        SetLength(Rows[I], FDataSet.FieldCount);
        for J := 0 to FDataSet.FieldCount - 1 do
          Rows[I][J] := FDataSet.Fields[J].AsString;
        Keys.AddObject(FeldWert(AFieldName), TObject(PtrInt(I)));
        Inc(I);
        FDataSet.Next;
      end;
    finally
      FDataSet.EnableControls;
    end;
    Keys.Sort;
    NewDataSet := TAHW52BufDataset.Create(nil);
    NewDataSet.FieldDefs.Assign(FDataSet.FieldDefs);
    NewDataSet.CreateDataset;
    NewDataSet.Open;
    HiddenField := NewDataSet.FindField(FokoRecordNumberField);
    if HiddenField <> nil then HiddenField.Visible := False;
    for I := 0 to Keys.Count - 1 do
    begin
      RowIndex := PtrInt(Keys.Objects[I]);
      NewDataSet.Append;
      for J := 0 to FDataSet.FieldCount - 1 do
        NewDataSet.Fields[J].AsString := Rows[RowIndex][J];
      NewDataSet.Post;
    end;
    NewDataSet.First;
    NewDataSet.ReadOnly := True;
    if FDataSource = nil then FDataSource := TDataSource.Create(Self);
    FDataSource.DataSet := NewDataSet;
    dbgFoko.DataSource := FDataSource;
    FreeAndNil(FDataSet);
    FDataSet := NewDataSet;
    NewDataSet := nil;
  finally
    NewDataSet.Free;
    Keys.Free;
  end;
end;

procedure TForm21.SortiereListe(ASortierung: TFokoSortierung);
begin
  FSortierung := ASortierung;
  case ASortierung of
    fsName: SortiereNachFeld('NAME');
    fsOrt: SortiereNachFeld('ORT');
  end;
  if (FDataSet <> nil) and FDataSet.Active then
    FDataSet.First;
end;

procedure TForm21.SchreibeExportzeile(const AZeile: TFokoExportzeile);
begin
  Writeln(FExportdatei, FokoTextzeile(AZeile));
end;

procedure TForm21.ScanneExport(AEmpfaenger: TFokoExportempfaenger);
var
  Zeile: TFokoExportzeile;
begin
  if (FDataSet = nil) or not FDataSet.Active then Exit;
  FDataSet.DisableControls;
  try
    FDataSet.First;
    while not FDataSet.EOF do
    begin
      Zeile.Name := FeldWert('NAME');
      Zeile.Bekenntnis := FeldWert('BEKENN');
      Zeile.Staat := FeldWert('STAAT');
      Zeile.PLZ := FeldWert('PLZ_KZ');
      Zeile.Ort := FeldWert('ORT');
      Zeile.Territorium := FeldWert('TER');
      Zeile.MK := FeldWert('MK');
      Zeile.Von := FeldWert('VON');
      Zeile.Bis := FeldWert('BIS');
      if Assigned(AEmpfaenger) then AEmpfaenger(Zeile);
      FDataSet.Next;
    end;
  finally
    try
      FDataSet.First;
    finally
      FDataSet.EnableControls;
    end;
  end;
end;

procedure TForm21.TextdateiSpeichern(const AFileName: string);
var
  FileName: string;
begin
  FileName := Trim(AFileName);
  if FileName = '' then Exit;
  AssignFile(FExportdatei, FileName);
  Rewrite(FExportdatei);
  try
    Writeln(FExportdatei, FokoTextKopf);
    ScanneExport(@SchreibeExportzeile);
  finally
    CloseFile(FExportdatei);
  end;
end;

function TForm21.ErzeugeVorschauSeiten: IReportPageSource;
begin
  if FDataSet = nil then
    raise Exception.Create('Die FOKO-Datenquelle ist nicht verfuegbar.');
  Result := ErzeugeFokoVorschauSeiten(FDataSet);
end;

procedure TForm21.ZeigeFokoVorschau(const APages: IReportPageSource);
var
  Preview: TDruckvorschauForm;
begin
  Preview := TDruckvorschauForm.CreatePreview(Self, 'FOKO-Datei', APages,
    TFpPdfReportWriter.Create, CreateAHW52ReportPrinter);
  try
    Preview.ShowModal;
  finally
    Preview.Free;
  end;
end;

procedure TForm21.sbtDruckenClick(Sender: TObject);
begin
  try
    ZeigeFokoVorschau(ErzeugeVorschauSeiten);
  except
    on E: Exception do
      ShowMessage(string('Vorschau konnte nicht geöffnet werden: ') + E.Message);
  end;
end;

procedure TForm21.btnTextdateiSpeichernClick(Sender: TObject);
begin
  dlgTextdatei.DefaultExt := 'txt';
  dlgTextdatei.Filter := 'Text-Dateien (*.txt)|*.txt';
  if dlgTextdatei.Execute then
  begin
    try
      TextdateiSpeichern(dlgTextdatei.FileName);
    except
      on E: Exception do
        ShowMessage('Textdatei konnte nicht gespeichert werden: ' + E.Message);
    end;
  end;
end;

procedure TForm21.sbtFertigClick(Sender: TObject);
begin
  if ZaehleOhnePLZ > 0 then
  begin
    if not FrageFehlendePLZWeiterEditieren then
    begin
      ModalResult := mrCancel;
      Close;
    end;
  end
  else
  begin
    ModalResult := mrCancel;
    Close;
  end;
end;

function TForm21.FrageZeileLoeschen: Boolean;
begin
  Result := MessageDlg('Diese Zeile löschen ?', mtConfirmation,
    [mbYes, mbNo], 0) = mrYes;
end;

function TForm21.FrageFehlendePLZWeiterEditieren: Boolean;
begin
  Result := MessageDlg('Es fehlen noch PLZs. Weiter editieren ?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

procedure TForm21.FehlerMelden(const AText: string);
begin
  MessageDlg(AText, mtError, [mbOK], 0);
end;

procedure TForm21.LoescheAktuelleZeile;
var
  RecordNumberField: TField;
  RecordNumber, RowPosition: Integer;
begin
  if (FRepository = nil) or not FRepository.CanDelete then
  begin
    FehlerMelden('Die FOKO-Datei ist schreibgeschützt.');
    Exit;
  end;
  if (FDataSet = nil) or not FDataSet.Active or FDataSet.IsEmpty then Exit;
  RecordNumberField := FDataSet.FindField(FokoRecordNumberField);
  if (RecordNumberField = nil) or RecordNumberField.IsNull then
  begin
    FehlerMelden('Die Zeile hat keine gültige Satznummer.');
    Exit;
  end;
  RecordNumber := RecordNumberField.AsInteger;
  RowPosition := FDataSet.RecNo;
  try
    FRepository.DeleteRow(RecordNumber);
  except
    on E: Exception do
    begin
      FehlerMelden(string('Zeile konnte nicht gelöscht werden: ') +
        E.Message);
      Exit;
    end;
  end;
  try
    LoadRows;
    SortiereListe(FSortierung);
    if (FDataSet <> nil) and FDataSet.Active and not FDataSet.IsEmpty then
    begin
      if RowPosition < 1 then RowPosition := 1;
      if RowPosition > FDataSet.RecordCount then
        RowPosition := FDataSet.RecordCount;
      FDataSet.RecNo := RowPosition;
    end;
  except
    on E: Exception do
      FehlerMelden(string('FOKO-Liste konnte nicht neu geladen werden: ') +
        E.Message);
  end;
end;

procedure TForm21.mnuZeileLoeschenClick(Sender: TObject);
begin
  if not FrageZeileLoeschen then Exit;
  LoescheAktuelleZeile;
end;

procedure TForm21.dbgFokoTitleClick(Sender: TObject; Column: TColumn);
var
  Sortierung: TFokoSortierung;
begin
  Sortierung := fsUnveraendert;
  if Column <> nil then
  begin
    if Column.Title.Caption = 'NAME' then
      Sortierung := fsName;
    if Column.Title.Caption = 'ORT' then
      Sortierung := fsOrt;
  end;
  SortiereListe(Sortierung);
  Refresh;
end;

end.
