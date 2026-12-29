unit tst_AHW52_CalendarMenuControllerTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, Forms, frmAhnenWinMain, AHNGregorianischerKalender,
  AHNRevolutionskalender;

type
  TTestAHW52CalendarMenuController = class(TTestCase)
  private
    FMainForm: TForm1;
    FPreviousForm7: TForm7;
    procedure PrepareMainForm;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestMenuOpensOwnedCalendarInModalLifecycle;
    procedure TestModalFailureStillReleasesAndClearsGlobalReference;
    procedure TestGregorianMenuPreservesOwnedViewModelLifecycle;
    procedure TestGregorianModalFailureStillFreesForm;
    procedure TestSaveFailurePropagatesBeforeCreatingCalendar;
    procedure TestMenuForwardsSenderToSaveAction;
  end;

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

type
  EInjectedCalendarDialogFailure = class(Exception);

  TRecordingMainForm = class(TForm1)
  private
    FCalls: TStringList;
    FDialog: TForm7;
    FGregorianDialog: TForm6;
    FFailDuringShow: Boolean;
    FFailDuringGregorianShow: Boolean;
    FFailDuringSave: Boolean;
    FGlobalReferenceWasSet: Boolean;
    FGregorianViewModelWasAssigned: Boolean;
    FOwnerWasMainForm: Boolean;
    FExpectedSender: TObject;
    FSenderWasPreserved: Boolean;
    FTabWasActiveAtSave: Boolean;
  protected
    procedure ActivateCalendarEditTab; override;
    procedure SaveBeforeCalendar(Sender: TObject); override;
    function CreateGregorianCalendarForm: TForm6; override;
    procedure ConfigureGregorianCalendarForm(
      CalendarForm: TForm6); override;
    procedure ShowGregorianCalendarForm(
      CalendarForm: TForm6); override;
    procedure DisposeGregorianCalendarForm(
      CalendarForm: TForm6); override;
    function CreateFrenchRepublicanCalendarForm:
      TForm7; override;
    procedure AssignFrenchCalendarFormReference(
      CalendarForm: TForm7); override;
    procedure ShowFrenchRepublicanCalendarForm(
      CalendarForm: TForm7); override;
    procedure ReleaseFrenchRepublicanCalendarForm(
      CalendarForm: TForm7); override;
    procedure ClearFrenchCalendarFormReference; override;
  public
    destructor Destroy; override;
    procedure InitializeRecorder;
    property Calls: TStringList read FCalls;
    property Dialog: TForm7 read FDialog;
    property GregorianDialog: TForm6 read FGregorianDialog;
    property FailDuringShow: Boolean
      read FFailDuringShow write FFailDuringShow;
    property FailDuringGregorianShow: Boolean
      read FFailDuringGregorianShow write FFailDuringGregorianShow;
    property FailDuringSave: Boolean
      read FFailDuringSave write FFailDuringSave;
    property GlobalReferenceWasSet: Boolean read FGlobalReferenceWasSet;
    property GregorianViewModelWasAssigned: Boolean
      read FGregorianViewModelWasAssigned;
    property OwnerWasMainForm: Boolean read FOwnerWasMainForm;
    property ExpectedSender: TObject
      read FExpectedSender write FExpectedSender;
    property SenderWasPreserved: Boolean read FSenderWasPreserved;
    property TabWasActiveAtSave: Boolean read FTabWasActiveAtSave;
  end;

destructor TRecordingMainForm.Destroy;
begin
  FCalls.Free;
  inherited Destroy;
end;

procedure TRecordingMainForm.InitializeRecorder;
begin
  FCalls := TStringList.Create;
end;

procedure TRecordingMainForm.ActivateCalendarEditTab;
begin
  inherited ActivateCalendarEditTab;
  FCalls.Add('activate');
end;

procedure TRecordingMainForm.SaveBeforeCalendar(Sender: TObject);
begin
  FCalls.Add('save');
  FTabWasActiveAtSave := PageControl1.ActivePage = TabSheet2;
  FSenderWasPreserved := Sender = FExpectedSender;
  if FFailDuringSave then
    raise EInjectedCalendarDialogFailure.Create('Injected save failure.');
end;

function TRecordingMainForm.CreateGregorianCalendarForm:
  TForm6;
begin
  FCalls.Add('create-gregorian');
  FGregorianDialog := TForm6.CreateNew(Self);
  Result := FGregorianDialog;
end;

procedure TRecordingMainForm.ConfigureGregorianCalendarForm(
  CalendarForm: TForm6);
begin
  inherited ConfigureGregorianCalendarForm(CalendarForm);
  FCalls.Add('configure-gregorian');
  FGregorianViewModelWasAssigned := CalendarForm.ViewModel <> nil;
  FOwnerWasMainForm := CalendarForm.Owner = Self;
end;

procedure TRecordingMainForm.ShowGregorianCalendarForm(
  CalendarForm: TForm6);
begin
  if CalendarForm = CalendarForm then ;
  FCalls.Add('show-gregorian');
  if FFailDuringGregorianShow then
    raise EInjectedCalendarDialogFailure.Create('Injected modal failure.');
end;

procedure TRecordingMainForm.DisposeGregorianCalendarForm(
  CalendarForm: TForm6);
begin
  FCalls.Add('free-gregorian');
  inherited DisposeGregorianCalendarForm(CalendarForm);
  FGregorianDialog := nil;
end;

function TRecordingMainForm.CreateFrenchRepublicanCalendarForm:
  TForm7;
begin
  FCalls.Add('create');
  FDialog := TForm7.CreateNew(Self);
  Result := FDialog;
end;

procedure TRecordingMainForm.AssignFrenchCalendarFormReference(
  CalendarForm: TForm7);
begin
  FCalls.Add('assign-reference');
  inherited AssignFrenchCalendarFormReference(CalendarForm);
end;

procedure TRecordingMainForm.ShowFrenchRepublicanCalendarForm(
  CalendarForm: TForm7);
begin
  FCalls.Add('show');
  FGlobalReferenceWasSet :=
    AHNRevolutionskalender.Form7 = CalendarForm;
  FOwnerWasMainForm := CalendarForm.Owner = Self;
  if FFailDuringShow then
    raise EInjectedCalendarDialogFailure.Create('Injected modal failure.');
end;

procedure TRecordingMainForm.ReleaseFrenchRepublicanCalendarForm(
  CalendarForm: TForm7);
begin
  FCalls.Add('release');
  CalendarForm.Free;
  FDialog := nil;
end;

procedure TRecordingMainForm.ClearFrenchCalendarFormReference;
begin
  FCalls.Add('clear-reference');
  inherited ClearFrenchCalendarFormReference;
end;

procedure TTestAHW52CalendarMenuController.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FPreviousForm7 := AHNRevolutionskalender.Form7;
  AHNRevolutionskalender.Form7 := nil;
  FMainForm := TRecordingMainForm.CreateNew(nil);
  TRecordingMainForm(FMainForm).InitializeRecorder;
  PrepareMainForm;
end;

procedure TTestAHW52CalendarMenuController.TearDown;
begin
  FMainForm.Free;
  AHNRevolutionskalender.Form7 := TForm7(
    FPreviousForm7);
  inherited TearDown;
end;

procedure TTestAHW52CalendarMenuController.PrepareMainForm;
begin
  FMainForm.PageControl1 := TPageControl.Create(FMainForm);
  FMainForm.PageControl1.Parent := FMainForm;

  FMainForm.TabSheet1 := TTabSheet.Create(FMainForm);
  FMainForm.TabSheet1.PageControl := FMainForm.PageControl1;
  FMainForm.TabSheet2 := TTabSheet.Create(FMainForm);
  FMainForm.TabSheet2.PageControl := FMainForm.PageControl1;
  FMainForm.PageControl1.ActivePage := FMainForm.TabSheet1;
end;

procedure TTestAHW52CalendarMenuController.
  TestMenuOpensOwnedCalendarInModalLifecycle;
var
  recordingForm: TRecordingMainForm;
begin
  recordingForm := TRecordingMainForm(FMainForm);
  FMainForm.FrzRevolutionskalender1Click(nil);

  AssertEquals('The handler preserves save/create/show/release order.',
    'activate,save,create,assign-reference,show,release,clear-reference',
    recordingForm.Calls.CommaText);
  AssertTrue('Tab 2 is active before the save transition.',
    recordingForm.TabWasActiveAtSave);
  AssertTrue('The global Form7 reference is valid while showing.',
    recordingForm.GlobalReferenceWasSet);
  AssertTrue('The calendar form is owned by the main form.',
    recordingForm.OwnerWasMainForm);
  AssertFalse('The dialog is released after the modal call.',
    Assigned(recordingForm.Dialog));
  AssertFalse('The global form reference is cleared after release.',
    Assigned(AHNRevolutionskalender.Form7));
end;

procedure TTestAHW52CalendarMenuController.
  TestModalFailureStillReleasesAndClearsGlobalReference;
var
  recordingForm: TRecordingMainForm;
  failureRaised: Boolean;
begin
  recordingForm := TRecordingMainForm(FMainForm);
  recordingForm.FailDuringShow := True;
  failureRaised := False;
  try
    FMainForm.FrzRevolutionskalender1Click(nil);
  except
    on EInjectedCalendarDialogFailure do
      failureRaised := True;
  end;

  AssertTrue('The injected modal failure is propagated.', failureRaised);
  AssertEquals('Cleanup still follows the failed show call.',
    'activate,save,create,assign-reference,show,release,clear-reference',
    recordingForm.Calls.CommaText);
  AssertFalse('The dialog is released after the failure.',
    Assigned(recordingForm.Dialog));
  AssertFalse('The global form reference is cleared after failure.',
    Assigned(AHNRevolutionskalender.Form7));
end;

procedure TTestAHW52CalendarMenuController.
  TestGregorianMenuPreservesOwnedViewModelLifecycle;
var
  recordingForm: TRecordingMainForm;
begin
  recordingForm := TRecordingMainForm(FMainForm);
  FMainForm.GregorianischerKalender1Click(nil);

  AssertEquals('The handler preserves tab/save/form lifecycle order.',
    'activate,save,create-gregorian,configure-gregorian,show-gregorian,' +
    'free-gregorian', recordingForm.Calls.CommaText);
  AssertTrue('Tab 2 is active before the save transition.',
    recordingForm.TabWasActiveAtSave);
  AssertTrue('A ViewModel is configured before showing.',
    recordingForm.GregorianViewModelWasAssigned);
  AssertTrue('The calendar form is owned by the main form.',
    recordingForm.OwnerWasMainForm);
  AssertFalse('The Gregorian form is freed after the modal call.',
    Assigned(recordingForm.GregorianDialog));
end;

procedure TTestAHW52CalendarMenuController.
  TestGregorianModalFailureStillFreesForm;
var
  recordingForm: TRecordingMainForm;
  failureRaised: Boolean;
begin
  recordingForm := TRecordingMainForm(FMainForm);
  recordingForm.FailDuringGregorianShow := True;
  failureRaised := False;
  try
    FMainForm.GregorianischerKalender1Click(nil);
  except
    on EInjectedCalendarDialogFailure do
      failureRaised := True;
  end;

  AssertTrue('The injected modal failure is propagated.', failureRaised);
  AssertEquals('The form is still freed after a failed modal call.',
    'activate,save,create-gregorian,configure-gregorian,show-gregorian,' +
    'free-gregorian', recordingForm.Calls.CommaText);
  AssertFalse('The Gregorian form is freed after the failure.',
    Assigned(recordingForm.GregorianDialog));
end;

procedure TTestAHW52CalendarMenuController.
  TestSaveFailurePropagatesBeforeCreatingCalendar;
var
  recordingForm: TRecordingMainForm;
  failureRaised: Boolean;
begin
  recordingForm := TRecordingMainForm(FMainForm);
  recordingForm.FailDuringSave := True;
  failureRaised := False;
  try
    FMainForm.GregorianischerKalender1Click(nil);
  except
    on EInjectedCalendarDialogFailure do
      failureRaised := True;
  end;

  AssertTrue('The save failure is propagated.', failureRaised);
  AssertEquals('No calendar is created after save fails.',
    'activate,save', recordingForm.Calls.CommaText);
  AssertFalse('No Gregorian form was created.',
    Assigned(recordingForm.GregorianDialog));
end;

procedure TTestAHW52CalendarMenuController.
  TestMenuForwardsSenderToSaveAction;
var
  recordingForm: TRecordingMainForm;
  sender: TObject;
begin
  recordingForm := TRecordingMainForm(FMainForm);
  sender := TObject.Create;
  try
    recordingForm.ExpectedSender := sender;
    FMainForm.GregorianischerKalender1Click(sender);
    AssertTrue('The save action receives the original menu sender.',
      recordingForm.SenderWasPreserved);
  finally
    sender.Free;
  end;
end;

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
  RegisterTest(TTestAHW52CalendarMenuController);
  RegisterTest(TTestAHNHauptfensterKalender);

end.
