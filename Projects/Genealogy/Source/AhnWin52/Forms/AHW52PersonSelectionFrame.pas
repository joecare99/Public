unit AHW52PersonSelectionFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, DB, DBGrids, StdCtrls;

type
  TAHW52PersonSelectionFrame = class(TFrame)
  published
    DBGrid1: TDBGrid;
    procedure DBGrid1DblClick(Sender: TObject);
    procedure DBGrid1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    FReadOnlyNotice: TLabel;
  public
    procedure BindReadOnlySelection(ASource: TDataSource);
    procedure IndicateReadOnlyDetailsConnected;
    procedure SelectionTabExit(Sender: TObject);
    procedure SelectionTabMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SelectionTabShow(Sender: TObject);
  end;

implementation

uses
  PersonSearchForm;

{$R *.lfm}

procedure TAHW52PersonSelectionFrame.BindReadOnlySelection(ASource: TDataSource);
var
  Index: Integer;
begin
  if (ASource = nil) or (ASource.DataSet = nil) or
     not ASource.DataSet.Active or ASource.AutoEdit then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  DBGrid1.ReadOnly := True;
  DBGrid1.Hint := 'Personen lesend anzeigen; weitere Ansichten sind noch nicht verbunden.';
  for Index := 0 to DBGrid1.Columns.Count - 1 do
    DBGrid1.Columns[Index].Visible := (Index < 8) and
      (ASource.DataSet.FindField(DBGrid1.Columns[Index].FieldName) <> nil);
  DBGrid1.DataSource := ASource;
  if FReadOnlyNotice = nil then
  begin
    FReadOnlyNotice := TLabel.Create(Self);
    FReadOnlyNotice.Name := 'ReadOnlySelectionNotice';
    FReadOnlyNotice.Parent := Self;
    FReadOnlyNotice.Left := DBGrid1.Left;
    FReadOnlyNotice.Top := DBGrid1.Top;
    FReadOnlyNotice.Caption :=
      'Nur Lesen; die übrigen Ansichten folgen dieser Auswahl noch nicht.';
    DBGrid1.Top := FReadOnlyNotice.Top + FReadOnlyNotice.Height + 4;
    DBGrid1.Height := DBGrid1.Height - FReadOnlyNotice.Height - 4;
  end;
end;

procedure TAHW52PersonSelectionFrame.IndicateReadOnlyDetailsConnected;
begin
  if FReadOnlyNotice <> nil then
    FReadOnlyNotice.Caption :=
      'Nur Lesen; der Details-Tab folgt der Auswahl, weitere Tabs noch nicht.';
end;

procedure TAHW52PersonSelectionFrame.DBGrid1DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonSelectionFrame.DBGrid1KeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
end;

procedure TAHW52PersonSelectionFrame.SelectionTabExit(Sender: TObject);
begin
end;

procedure TAHW52PersonSelectionFrame.SelectionTabMouseDown(Sender: TObject;
  Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbRight then
    Exit;
  if PersonSearchDialog = nil then
    raise EInvalidOperation.Create(
      'The person-search dialog must be created before right-click selection.');
  PersonSearchDialog.ShowForSelection;
end;

procedure TAHW52PersonSelectionFrame.SelectionTabShow(Sender: TObject);
begin
end;

end.
