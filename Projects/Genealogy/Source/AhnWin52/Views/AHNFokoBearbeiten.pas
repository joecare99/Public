unit AHNFokoBearbeiten;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Forms, Controls, StdCtrls, Buttons, DB, BufDataset, DBGrids,
  AHW52FokoEditorRepository;

type
  TForm21 = class(TForm)
    dbgFoko: TDBGrid;
    lblStatus: TLabel;
    sbtFertig: TSpeedButton;
    procedure sbtFertigClick(Sender: TObject);
  private
    FDataSet: TBufDataset;
    FDataSource: TDataSource;
    FRepository: IAHW52FokoEditorRepository;
  public
    destructor Destroy; override;
    procedure SetRepository(const ARepository: IAHW52FokoEditorRepository);
    procedure LoadRows;
  end;

implementation

uses SysUtils;

{$R *.lfm}
{$WARN 5024 OFF}

destructor TForm21.Destroy;
begin
  if FDataSource <> nil then FDataSource.DataSet := nil;
  FreeAndNil(FDataSet);
  inherited Destroy;
end;

procedure TForm21.SetRepository(
  const ARepository: IAHW52FokoEditorRepository);
begin
  FRepository := ARepository;
  LoadRows;
end;

procedure TForm21.LoadRows;
var
  NewDataSet: TBufDataset;
begin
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
    if FDataSet.IsEmpty then
      lblStatus.Caption := 'Die FOKO-Datei enthält keine Einträge.'
    else if FDataSet.RecordCount = 1 then
      lblStatus.Caption := '1 Eintrag (nur Lesen).'
    else
      lblStatus.Caption := Format('%d Einträge (nur Lesen).',
        [FDataSet.RecordCount]);
  finally
    NewDataSet.Free;
  end;
end;

procedure TForm21.sbtFertigClick(Sender: TObject);
begin
  ModalResult := mrOK;
  Close;
end;

end.
