unit AHW52NameDaysForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Controls, Forms, StdCtrls, ExtCtrls, Grids, AHW52NameDayContracts;

type
  TAHW52NameDaysForm = class(TForm)
    btnFertig: TButton;
    btnDrucken: TButton;
    btnSpeichern: TButton;
    grdNamenstage: TStringGrid;
    lblStatus: TLabel;
    pnlSteuerung: TPanel;
    procedure btnDruckenClick(Sender: TObject);
    procedure btnFertigClick(Sender: TObject);
  private
    FSource: IAHW52NameDaySource;
  public
    procedure SetSource(const ASource: IAHW52NameDaySource);
    procedure RefreshNameDays;
  end;

implementation

uses SysUtils, Dialogs, AHW52NameDayPages, AHNDruckvorschau,
  FpPdfReportWriter, AHW52ReportPrinter;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TAHW52NameDaysForm.SetSource(const ASource: IAHW52NameDaySource);
begin
  FSource := ASource;
  RefreshNameDays;
end;

procedure TAHW52NameDaysForm.RefreshNameDays;
var
  Days: TAHW52NameDays;
  Rows, I, Column, Row: Integer;
begin
  grdNamenstage.Clean;
  grdNamenstage.RowCount := 1;
  btnDrucken.Enabled := False;
  if FSource = nil then
  begin
    lblStatus.Caption := 'Keine Namenstage verfügbar.';
    Exit;
  end;
  try
    Days := FSource.ReadNameDays;
    Rows := (Length(Days) + 2) div 3;
    if Rows > 0 then grdNamenstage.RowCount := Rows;
    for I := 0 to High(Days) do
    begin
      Column := I div Rows;
      Row := I mod Rows;
      grdNamenstage.Cells[Column * 2, Row] := Days[I].Name;
      grdNamenstage.Cells[Column * 2 + 1, Row] :=
        Days[I].Day + '.' + Days[I].Month + '.';
    end;
    if Length(Days) = 0 then
      lblStatus.Caption := 'Keine Namenstage vorhanden.'
    else
    begin
      lblStatus.Caption := '';
      btnDrucken.Enabled := True;
    end;
  except
    on E: Exception do
    begin
      grdNamenstage.Clean;
      grdNamenstage.RowCount := 1;
      lblStatus.Caption := 'Namenstage konnten nicht geladen werden: ' + E.Message;
    end;
  end;
end;

procedure TAHW52NameDaysForm.btnDruckenClick(Sender: TObject);
var
  Preview: TDruckvorschauForm;
  Days: TAHW52NameDays;
begin
  if FSource = nil then Exit;
  try
    Days := FSource.ReadNameDays;
    if Length(Days) = 0 then Exit;
    Preview := TDruckvorschauForm.CreatePreview(Self,
      'Christliche Namenstage', CreateAHW52NameDayPages(Days),
      TFpPdfReportWriter.Create, CreateAHW52ReportPrinter);
    try
      Preview.ShowModal;
    finally
      Preview.Free;
    end;
  except
    on E: Exception do ShowMessage(string('Vorschau konnte nicht geöffnet werden: ') + E.Message);
  end;
end;

procedure TAHW52NameDaysForm.btnFertigClick(Sender: TObject);
begin
  ModalResult := mrClose;
  Close;
end;

end.
