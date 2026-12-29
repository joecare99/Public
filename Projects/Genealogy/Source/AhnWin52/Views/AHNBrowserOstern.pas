unit AHNBrowserOstern;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, SysUtils, Forms, StdCtrls, ExtCtrls, Buttons, Grids, Dialogs, Graphics;

type
  TForm10 = class(TForm)
    panSteuerung: TPanel;
    sbtFertig: TSpeedButton;
    sbtDrucken: TSpeedButton;
    sbtZurueck: TSpeedButton;
    dlgSpeichern: TSaveDialog;
    dlgSchrift: TFontDialog;
    sbtVor: TSpeedButton;
    edtURL: TEdit;
    btnZurueck: TButton;
    btnVor: TButton;
    lblJahr: TLabel;
    grdSonntage: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure btnVorClick(Sender: TObject);
    procedure btnZurueckClick(Sender: TObject);
    procedure edtURLChange(Sender: TObject);
    procedure sbtFertigClick(Sender: TObject);
    procedure sbtDruckenClick(Sender: TObject);
    procedure sbtZurueckClick(Sender: TObject);
    procedure sbtVorClick(Sender: TObject);
  private
    FJahr: Integer;
    procedure Rechnen(AJahr: Integer);
  public
    procedure SpeichereHTML(const ADateiname: string);
    procedure SetzeSchrift(const AName: string; AGroesse: Integer);
  end;

implementation

uses DateUtils, Math, AHNBrowserOsternVM, AHNOsterberechnungSeiten, AHNOsterberechnungHTML,
  AHNDruckvorschau, FpPdfReportWriter, AHW52ReportPrinter;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm10.FormCreate(Sender: TObject);
begin
  grdSonntage.Cells[0, 0] := 'Sonntag';
  grdSonntage.Cells[1, 0] := 'Datum';
  edtURL.Hint := Format('Jahr von %d bis %d', [ErstesOsterjahr, LetztesOsterjahr]);
  Rechnen(YearOf(Date));
  edtURL.Text := IntToStr(FJahr);
end;

procedure TForm10.Rechnen(AJahr: Integer);
var
  I: Integer;
  Sonntage: TOsterSonntage;
begin
  Sonntage := TForm10ViewModel.Sonntage(AJahr);
  FJahr := AJahr;
  lblJahr.Caption := Format('Sonntage vor und nach Ostern %d', [AJahr]);
  grdSonntage.RowCount := AnzahlSonntage + 1;
  for I := Low(Sonntage) to High(Sonntage) do
  begin
    grdSonntage.Cells[0, I] := Sonntage[I].Name;
    grdSonntage.Cells[1, I] := FormatDateTime('dd"."mm"."yyyy', Sonntage[I].Datum);
  end;
  btnZurueck.Enabled := AJahr > ErstesOsterjahr;
  btnVor.Enabled := AJahr < LetztesOsterjahr;
end;

procedure TForm10.edtURLChange(Sender: TObject);
var
  I, Jahr: Integer;
  JahrText: string;
begin
  JahrText := edtURL.Text;
  if Length(JahrText) <> 4 then Exit;
  for I := 1 to Length(JahrText) do
    if not (JahrText[I] in ['0'..'9']) then Exit;
  if TryStrToInt(JahrText, Jahr) and (Jahr >= ErstesOsterjahr) and
    (Jahr <= LetztesOsterjahr) and (Jahr <> FJahr) then
    Rechnen(Jahr);
end;

procedure TForm10.btnVorClick(Sender: TObject);
begin
  if FJahr < LetztesOsterjahr then edtURL.Text := IntToStr(FJahr + 1);
end;

procedure TForm10.btnZurueckClick(Sender: TObject);
begin
  if FJahr > ErstesOsterjahr then edtURL.Text := IntToStr(FJahr - 1);
end;

procedure TForm10.sbtFertigClick(Sender: TObject);
begin
  Close;
end;

procedure TForm10.sbtDruckenClick(Sender: TObject);
var
  Vorschau: TDruckvorschauForm;
begin
  try
    Vorschau := TDruckvorschauForm.CreatePreview(Self, lblJahr.Caption,
      ErzeugeOsterberechnungSeiten(FJahr), TFpPdfReportWriter.Create,
      CreateAHW52ReportPrinter);
    try
      Vorschau.ShowModal;
    finally
      Vorschau.Free;
    end;
  except
    on E: Exception do ShowMessage(string('Vorschau konnte nicht geöffnet werden: ') + E.Message);
  end;
end;

procedure TForm10.SpeichereHTML(const ADateiname: string);
begin
  SchreibeOsterberechnungHTML(ADateiname, FJahr, grdSonntage.Font.Name,
    grdSonntage.Font.Size);
end;

procedure TForm10.SetzeSchrift(const AName: string; AGroesse: Integer);
begin
  grdSonntage.Font.Name := AName;
  grdSonntage.Font.Size := EnsureRange(AGroesse, dlgSchrift.MinFontSize,
    dlgSchrift.MaxFontSize);
  lblJahr.Font.Name := grdSonntage.Font.Name;
  lblJahr.Font.Size := grdSonntage.Font.Size;
  grdSonntage.DefaultRowHeight := Max(24, Abs(grdSonntage.Font.Height) + 8);
end;

procedure TForm10.sbtVorClick(Sender: TObject);
begin
  dlgSchrift.Font.Assign(grdSonntage.Font);
  if dlgSchrift.Execute then
    SetzeSchrift(dlgSchrift.Font.Name, dlgSchrift.Font.Size);
end;

procedure TForm10.sbtZurueckClick(Sender: TObject);
begin
  dlgSpeichern.FileName := Format('ostern-%d.html', [FJahr]);
  if not dlgSpeichern.Execute then Exit;
  try
    SpeichereHTML(dlgSpeichern.FileName);
  except
    on E: Exception do ShowMessage('HTML-Datei konnte nicht gespeichert werden: ' + E.Message);
  end;
end;

end.
