unit tst_AHW52_CalendarMenuControllerTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, Forms, AHNGregorianischerKalender,
  AHNRevolutionskalender;

type
  TTestAHNHauptfensterKalender = class(TTestCase)
  private
    type TKalenderArt = (kaGregorianisch, kaRevolution, kaOstern, kaNamenstage);
  private
    FMain: TForm;
    FDialogFound, FDialogReady, FTimedOut: Boolean;
    FKalenderArt: TKalenderArt;
    function OwnedCalendar: TCustomForm;
    procedure ClickFinish(Sender: TObject);
    procedure ForceModalExit(Sender: TObject);
    procedure CheckCalendarMenu(const AName: string; AArt: TKalenderArt);
  published
    procedure GregorianMenuOpensAndClosesWithoutTenant;
    procedure RepublicanMenuOpensAndClosesWithoutTenant;
    procedure NameDaysMenuLoadsNamesWithoutTenant;
    procedure EasterMenuShowsSundaysWithoutTenant;
    procedure EasterYearInputAndNavigation;
    procedure EasterPreviewCanExportPdf;
    procedure EasterHtmlExportsDisplayedYear;
    procedure EasterFontChangesGridAndHtml;
  end;

implementation

uses
  Classes, Controls, ComCtrls, SysUtils, ExtCtrls, Menus, AHNHauptfenster,
  AHW52NameDaysForm, AHNBrowserOstern, AHNOsterberechnungSeiten,
  ReportPdfContracts, AHNDruckvorschau, FpPdfReportWriter, StrUtils, Dialogs,
  AHNOsterberechnungHTML;

function TTestAHNHauptfensterKalender.OwnedCalendar: TCustomForm;
var
  I: Integer;
begin
  for I := 0 to FMain.ComponentCount - 1 do
    if (FMain.Components[I] is TForm6) or (FMain.Components[I] is TForm7) or
      (FMain.Components[I] is TForm10) or (FMain.Components[I] is TAHW52NameDaysForm) then
      Exit(TCustomForm(FMain.Components[I]));
  Result := nil;
end;

procedure TTestAHNHauptfensterKalender.ClickFinish(Sender: TObject);
var
  Dialog: TCustomForm;
begin
  Dialog := OwnedCalendar;
  FDialogFound := Assigned(Dialog) and (fsModal in Dialog.FormState);
  if not FDialogFound or not Dialog.Visible then Exit;
  TTimer(Sender).Enabled := False;
  if (FKalenderArt = kaGregorianisch) and (Dialog is TForm6) then
  begin
    FDialogReady := Assigned(TForm6(Dialog).ViewModel) and
      (TForm6(Dialog).grdVerbindungen.Cells[0, 0] = 'So');
    TForm6(Dialog).bbtFertig.Click;
  end
  else if (FKalenderArt = kaRevolution) and (Dialog is TForm7) then
  begin
    FDialogReady := Assigned(TForm7(Dialog).cmbWert1) and (Form7 = nil);
    TForm7(Dialog).bbtFertig.Click;
  end
  else if (FKalenderArt = kaOstern) and (Dialog is TForm10) then
  begin
    TForm10(Dialog).edtURL.Text := '2024';
    FDialogReady := (TForm10(Dialog).grdSonntage.RowCount = 19) and
      (TForm10(Dialog).grdSonntage.Cells[0, 10] = 'Ostern') and
      (TForm10(Dialog).grdSonntage.Cells[1, 10] = '31.03.2024') and
      (TForm10(Dialog).grdSonntage.Cells[0, 17] = 'Pfingsten') and
      (TForm10(Dialog).grdSonntage.Cells[1, 17] = '19.05.2024') and
      (TForm10(Dialog).grdSonntage.Cells[0, 18] = 'Trinitatis') and
      (TForm10(Dialog).grdSonntage.Cells[1, 18] = '26.05.2024');
    TForm10(Dialog).sbtFertig.Click;
  end
  else if (FKalenderArt = kaNamenstage) and (Dialog is TAHW52NameDaysForm) then
  begin
    FDialogReady := (TAHW52NameDaysForm(Dialog).grdNamenstage.RowCount = 56) and
      (TAHW52NameDaysForm(Dialog).grdNamenstage.Cells[0, 0] = 'Achatius, Achaz') and
      (TAHW52NameDaysForm(Dialog).grdNamenstage.Cells[1, 0] = '22.06.');
    TAHW52NameDaysForm(Dialog).btnFertig.Click;
  end;
end;

procedure TTestAHNHauptfensterKalender.ForceModalExit(Sender: TObject);
var
  Dialog: TCustomForm;
begin
  TTimer(Sender).Enabled := False;
  FTimedOut := True;
  Dialog := OwnedCalendar;
  if Assigned(Dialog) then
  begin
    Dialog.OnClose := nil;
    Dialog.ModalResult := mrCancel;
  end;
end;

procedure TTestAHNHauptfensterKalender.CheckCalendarMenu(const AName: string;
  AArt: TKalenderArt);
var
  Item: TMenuItem;
  Finish, Timeout: TTimer;
begin
  Application.Initialize;
  FMain := TAHNHauptfenster.Create(nil);
  try
    Item := FMain.FindComponent(AName) as TMenuItem;
    AssertNotNull(AName, Item);
    AssertEquals('Kalender1', Item.Parent.Name);
    AssertTrue('Calendar must be available without a tenant.', Item.Enabled);
    Timeout := TTimer.Create(FMain);
    Timeout.Enabled := False;
    Timeout.Interval := 2000;
    Timeout.OnTimer := @ForceModalExit;
    Finish := TTimer.Create(FMain);
    Finish.Enabled := False;
    Finish.Interval := 50;
    Finish.OnTimer := @ClickFinish;
    FDialogFound := False;
    FDialogReady := False;
    FTimedOut := False;
    FKalenderArt := AArt;
    Finish.Enabled := True;
    Timeout.Enabled := True;
    try
      Item.Click;
    finally
      Timeout.Enabled := False;
      Finish.Enabled := False;
    end;
    AssertTrue('Menu must open an owned modal calendar.', FDialogFound);
    AssertTrue('Calendar must be initialized when displayed.', FDialogReady);
    AssertFalse('Fertig must close the modal dialog.', FTimedOut);
    AssertTrue('Calendar must be freed on return.', OwnedCalendar = nil);
  finally
    FMain.Free;
  end;
end;

procedure TTestAHNHauptfensterKalender.GregorianMenuOpensAndClosesWithoutTenant;
begin
  CheckCalendarMenu('GregorianischerKalender1', kaGregorianisch);
end;

procedure TTestAHNHauptfensterKalender.RepublicanMenuOpensAndClosesWithoutTenant;
begin
  CheckCalendarMenu('FrzRevolutionskalender1', kaRevolution);
end;

procedure TTestAHNHauptfensterKalender.NameDaysMenuLoadsNamesWithoutTenant;
begin
  CheckCalendarMenu('ChristlicheNamenstage1', kaNamenstage);
end;

procedure TTestAHNHauptfensterKalender.EasterMenuShowsSundaysWithoutTenant;
begin
  CheckCalendarMenu('Osterberechnung1', kaOstern);
end;

procedure TTestAHNHauptfensterKalender.EasterYearInputAndNavigation;
var
  Dialog: TForm10;
begin
  Application.Initialize;
  Dialog := TForm10.Create(nil);
  try
    Dialog.edtURL.Text := '1582';
    AssertTrue('The print preview action must be bound in the LFM.',
      Assigned(Dialog.sbtDrucken.OnClick));
    AssertFalse(Dialog.btnZurueck.Enabled);
    Dialog.btnVor.Click;
    AssertEquals('1583', Dialog.edtURL.Text);
    Dialog.btnZurueck.Click;
    AssertEquals('1582', Dialog.edtURL.Text);
    Dialog.edtURL.Text := '2499';
    AssertFalse(Dialog.btnVor.Enabled);
    Dialog.edtURL.Text := '2500';
    AssertEquals('Sonntage vor und nach Ostern 2499', Dialog.lblJahr.Caption);
    Dialog.edtURL.Text := '2xyz';
    AssertEquals('Sonntage vor und nach Ostern 2499', Dialog.lblJahr.Caption);
    Dialog.btnZurueck.Click;
    AssertEquals('2498', Dialog.edtURL.Text);
  finally
    Dialog.Free;
  end;
end;

procedure TTestAHNHauptfensterKalender.EasterPreviewCanExportPdf;
var
  Vorschau: TDruckvorschauForm;
  Seiten: IReportPageSource;
  Dateiname: string;
  Datei: TFileStream;
  Kennung: array[0..4] of AnsiChar;
begin
  Application.Initialize;
  Seiten := ErzeugeOsterberechnungSeiten(2024);
  AssertEquals(1, Seiten.GetPageCount);
  Vorschau := TDruckvorschauForm.CreatePreview(nil, 'Osterberechnung 2024',
    Seiten, TFpPdfReportWriter.Create, nil);
  try
    AssertEquals('Seite 1 von 1', Vorschau.StatusLabel.Caption);
    AssertTrue(Vorschau.PdfButton.Enabled);
    Dateiname := GetTempFileName(GetTempDir(False), 'ost');
    try
      Vorschau.ExportPdf(Dateiname);
      Datei := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyWrite);
      try
        Kennung[0] := #0;
        Datei.ReadBuffer(Kennung, SizeOf(Kennung));
        AssertEquals('%PDF-', string(Kennung));
      finally
        Datei.Free;
      end;
    finally
      DeleteFile(Dateiname);
    end;
  finally
    Vorschau.Free;
  end;
end;

procedure TTestAHNHauptfensterKalender.EasterHtmlExportsDisplayedYear;
var
  Dialog: TForm10;
  Datei: TStringList;
  Dateiname: string;
  Inhalt: string;
  I, AnzahlTermine: Integer;
begin
  Application.Initialize;
  Dialog := TForm10.Create(nil);
  Datei := TStringList.Create;
  try
    AssertTrue(Assigned(Dialog.sbtZurueck.OnClick));
    AssertTrue(ofOverwritePrompt in Dialog.dlgSpeichern.Options);
    Dialog.edtURL.Text := '2024';
    Dialog.edtURL.Text := '2500';
    Dateiname := GetTempFileName(GetTempDir(False), 'ost');
    try
      Dialog.SpeichereHTML(Dateiname);
      Datei.LoadFromFile(Dateiname);
      Inhalt := Datei.Text;
      AssertTrue(Pos('<title>Sonntage vor und nach Ostern 2024</title>', Inhalt) > 0);
      AssertTrue(Pos('<tr class="festtag"><td>Ostern</td><td><time datetime="2024-03-31">31.03.2024</time>', Inhalt) > 0);
      AssertTrue(Pos('<tr class="festtag"><td>Pfingsten</td><td><time datetime="2024-05-19">19.05.2024</time>', Inhalt) > 0);
      AssertTrue(Pos('<td>Trinitatis</td><td><time datetime="2024-05-26">26.05.2024</time>', Inhalt) > 0);
      AssertEquals(0, Pos('style.css', Inhalt));
      AnzahlTermine := 0;
      for I := 0 to Datei.Count - 1 do
        if StartsStr('<tr', Datei[I]) then Inc(AnzahlTermine);
      AssertEquals(18, AnzahlTermine);
    finally
      DeleteFile(Dateiname);
    end;
  finally
    Datei.Free;
    Dialog.Free;
  end;
end;

procedure TTestAHNHauptfensterKalender.EasterFontChangesGridAndHtml;
var
  Dialog: TForm10;
  Datei: TStringList;
  Dateiname: string;
begin
  Application.Initialize;
  Dialog := TForm10.Create(nil);
  try
    AssertTrue(Assigned(Dialog.sbtVor.OnClick));
    Dialog.SetzeSchrift('Arial', 14);
    AssertEquals('Arial', Dialog.grdSonntage.Font.Name);
    AssertEquals(14, Dialog.grdSonntage.Font.Size);
    AssertEquals(14, Dialog.lblJahr.Font.Size);
    AssertTrue(Dialog.grdSonntage.DefaultRowHeight >
      Abs(Dialog.grdSonntage.Font.Height));
    Datei := TStringList.Create;
    try
      Dateiname := GetTempFileName(GetTempDir(False), 'ost');
      try
        Dialog.SpeichereHTML(Dateiname);
        Datei.LoadFromFile(Dateiname);
        AssertTrue(Pos('font-family:"Arial",sans-serif;font-size:14pt', Datei.Text) > 0);
        SchreibeOsterberechnungHTML(Dateiname, 2024, 'A"<B>', 14);
        Datei.LoadFromFile(Dateiname);
        AssertTrue(Pos('font-family:"A\22 \3C B\3E ",sans-serif', Datei.Text) > 0);
      finally
        DeleteFile(Dateiname);
      end;
    finally
      Datei.Free;
    end;
  finally
    Dialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHNHauptfensterKalender);

end.
