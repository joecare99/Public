unit TestGrafikHost;

{ Regression gate for the selected-person cursor when clearing filters before
  a relationship chart. Runs only against the isolated M12 Golden data copy. }

interface

uses
  TestFramework;

type
  TGrafikHostTests = class(TTestCase)
  private
    FFamilienblattDialogBestaetigt: Boolean;
    FMehrfachDialogBestaetigt: Boolean;
    FFaecherDialogBestaetigt, FFaecherQuerformat, FFaecherAbbrechen: Boolean;
    FFaecherPDFPfad, FFaecherFehler: string;
    procedure BestaetigeFamilienblattDialog(Sender: TObject);
    procedure BestaetigeMehrfachDialog(Sender: TObject);
    procedure BestaetigeFaecherDialog(Sender: TObject);
    procedure SchliesseFaecherVorschau(Sender: TObject);
  published
    procedure TestFilterEntfernenBewahrtAktuelleGrafikperson;
    procedure TestFamilienblattKindEheOeffnetGeschlosseneTabelle;
    procedure TestFamilienblattHtmlIgnoriertLeereKinderzeilen;
    procedure TestKinderanzeigePasstZeilenzahlAn;
    procedure TestFamilienblattDruckOeffnetKindEhen;
    procedure TestFamilienblattEreignisseWerdenNichtWiederholt;
    procedure TestFamilienblattMenueNutztEigeneZeilen;
    procedure TestMehrfacheintraegeOeffnenVorschau;
    procedure TestQuellenlisteOeffnetVorschau;
    procedure TestSicherungEnthaeltVerborgenePersonenfelder;
    procedure TestGrafikdatenquelleKannEingesetztWerden;
    procedure TestGrafikOptionenLayoutSteuerung;
    procedure TestFaecherMenueUndAusgabe;
    procedure TestSplashUndUeberTexte;
    procedure TestProgrammInfoMenue;
    procedure TestTinyTafelProgrammname;
  end;

implementation

uses
  Windows, Classes, SysUtils, Dialogs, StdCtrls, ExtCtrls, AHNDatenmodul, AHNHauptfenster, AHNGlobals,
  AHNBearbeiten, AHNBrowserOstern, AHNFamilienblattParameter, AHNFokoVergleichParameter,
  AHNDruckvorschau, AHNSicherung, GoldenKontext, AHNHelpers, AHNGrafikSitzungDaten,
  AHNVerwandtschaftsgrafik, AHNGrafikQuellenDaten, AHNVorfahrenSpiegelQuelle,
  AHNSplash, AHNUeber, AHNTinyTafelParameter, AHNProgrammUIStrings,
  AHNGrafikoptionen, AHNFaecherQuelle, AHNFaecherDaten, JPEG;

type
  TTestSpeicherDialog = class(TSaveDialog)
    function Execute(ParentWnd: HWND): Boolean; override;
  end;
  TTestFaecherSpeicherDialog = class(TSaveDialog)
  public
    Ziel: string;
    function Execute(ParentWnd: HWND): Boolean; override;
  end;
  TTestGrafikDatenQuelle = class(TBDEGrafikDatenQuelle)
  public
    PersonAbgefragt, QuelleAbgefragt: Boolean;
    Freigaben: PInteger;
    destructor Destroy; override;
    function AktuellePerson: Integer; override;
    function NeueVorfahrenSpiegelQuelle: TVorfahrenSpiegelQuelle; override;
  end;

procedure TGrafikHostTests.TestSplashUndUeberTexte;
var
  Splash: TForm8;
  Ueber: TForm9;
  I: Integer;
begin
  for I := 1 to 2 do
  begin
    Splash := TForm8.Create(nil);
    try
      CheckEquals('Hallo, Gr' + #252 + #223 + ' Gott', Splash.Caption);
      CheckEquals(StringReplace(ProgrammName, '&', '&&', [rfReplaceAll]),
        Splash.lblProgrammname.Caption);
      CheckEquals(StringReplace(Format(ProgrammAutorTitel, [ProgrammAutor]),
        '&', '&&', [rfReplaceAll]), Splash.lblAutor.Caption);
      CheckEquals(StringReplace(ProgrammStrasse, '&', '&&', [rfReplaceAll]), Splash.lblStrasse.Caption);
      CheckEquals(StringReplace(ProgrammOrt, '&', '&&', [rfReplaceAll]), Splash.lblOrt.Caption);
      CheckEquals(StringReplace(ProgrammEmail, '&', '&&', [rfReplaceAll]), Splash.lblEmail.Caption);
      CheckEquals(StringReplace(ProgrammCopyright, '&', '&&', [rfReplaceAll]), Splash.lblCopyright.Caption);
    finally
      Splash.Free;
    end;
    Ueber := TForm9.Create(nil);
    try
      CheckEquals(ProgrammName, Ueber.Caption);
      CheckEquals(StringReplace(ProgrammName, '&', '&&', [rfReplaceAll]),
        Ueber.lblProgrammname.Caption);
      CheckEquals(StringReplace(Format(ProgrammAutorTitel, [ProgrammAutor]),
        '&', '&&', [rfReplaceAll]), Ueber.lblAutor.Caption);
      CheckEquals(StringReplace(ProgrammStrasse, '&', '&&', [rfReplaceAll]), Ueber.lblStrasse.Caption);
      CheckEquals(StringReplace(ProgrammOrt, '&', '&&', [rfReplaceAll]), Ueber.lblOrt.Caption);
      CheckEquals(StringReplace(ProgrammEmail, '&', '&&', [rfReplaceAll]), Ueber.lblEmail.Caption);
      CheckEquals(StringReplace(ProgrammCopyright, '&', '&&', [rfReplaceAll]), Ueber.lblCopyright.Caption);
      Ueber.FormActivate(nil);
      CheckEquals(StringReplace(ProgrammCopyright, '&', '&&', [rfReplaceAll]),
        Ueber.lblCopyright.Caption);
    finally
      Ueber.Free;
    end;
  end;
end;

procedure TGrafikHostTests.TestProgrammInfoMenue;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  CheckEquals(Format(ProgrammUeberMenue,
    [StringReplace(ProgrammName, '&', '&&', [rfReplaceAll])]),
    Form1.mnuProgrammInfo.Caption);
end;

procedure TGrafikHostTests.TestTinyTafelProgrammname;
var
  AlterPersonenIndex: string;
  PersonenOffen, EhenOffen, AusgabeOffen: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  PersonenOffen := DataModule2.tblPersonen6.Active;
  EhenOffen := DataModule2.tblEhen3.Active;
  AusgabeOffen := DataModule2.tblAusgabeZeilen.Active;
  AlterPersonenIndex := DataModule2.tblPersonen6.IndexName;
  try
    Form22.sbtFertigClick(nil);
    Check(DruckvorschauForm.ListenVorschauAktiv);
    Check(DruckvorschauForm.ListenZeilen.IndexOf('F ' + ProgrammName) >= 0,
      'Tiny-Tafel-Vorschau enthaelt den aktuellen Programmnamen');
  finally
    if DruckvorschauForm.Visible then DruckvorschauForm.Hide;
    DataModule2.tblPersonen6.IndexName := AlterPersonenIndex;
    if not PersonenOffen then DataModule2.tblPersonen6.Close;
    if not EhenOffen then DataModule2.tblEhen3.Close;
    if not AusgabeOffen then DataModule2.tblAusgabeZeilen.Close;
  end;
end;

destructor TTestGrafikDatenQuelle.Destroy;
begin
  Inc(Freigaben^);
  inherited Destroy;
end;

function TTestGrafikDatenQuelle.AktuellePerson: Integer;
begin
  PersonAbgefragt := True;
  Result := 7;
end;

function TTestGrafikDatenQuelle.NeueVorfahrenSpiegelQuelle: TVorfahrenSpiegelQuelle;
begin
  QuelleAbgefragt := True;
  Result := nil;
end;

procedure TGrafikHostTests.TestGrafikdatenquelleKannEingesetztWerden;
var
  Quelle: TTestGrafikDatenQuelle;
  Freigaben: Integer;
begin
  Freigaben := 0;
  Quelle := TTestGrafikDatenQuelle.Create(nil);
  Quelle.Freigaben := @Freigaben;
  Form13.SetzeGrafikDaten(Quelle);
  try
    try
      Form13.Vorf_erm1(-1, 0);
      Fail('Ungueltige Generationenzahl muss abgewiesen werden');
    except
      on E: Exception do
        CheckEquals('Ungueltige Generationenzahl fuer den Vorfahrenspiegel.', E.Message);
    end;
    Check(Quelle.QuelleAbgefragt);
    Check(Quelle.PersonAbgefragt);
  finally
    Form13.SetzeGrafikDaten(nil);
  end;
  CheckEquals(1, Freigaben);
end;

function TTestSpeicherDialog.Execute(ParentWnd: HWND): Boolean;
begin
  Result := True;
end;

function TTestFaecherSpeicherDialog.Execute(ParentWnd: HWND): Boolean;
begin
  FileName := Ziel;
  Result := True;
end;

procedure TGrafikHostTests.BestaetigeFaecherDialog(Sender: TObject);
begin
  if not Form12.Visible then Exit;
  TTimer(Sender).Enabled := False;
  FFaecherDialogBestaetigt := (Form12.SpinEdit1.Value = 6) and
    not Form12.chkBilder.Visible and not Form12.SpinEdit2.Visible;
  if FFaecherAbbrechen then Form12.sbtAbbruchClick(nil)
  else Form12.sbtFertigClick(nil);
end;

procedure TGrafikHostTests.SchliesseFaecherVorschau(Sender: TObject);
begin
  if not DruckvorschauForm.Visible then Exit;
  TTimer(Sender).Enabled := False;
  try
    FFaecherQuerformat := DruckvorschauForm.quer1.Checked and
      DruckvorschauForm.FamilienblattVorschauAktiv;
    DruckvorschauForm.ExportiereFamilienblattPDF(FFaecherPDFPfad);
  except
    on E: Exception do FFaecherFehler := E.Message;
  end;
  DruckvorschauForm.Close;
end;

procedure TGrafikHostTests.TestGrafikOptionenLayoutSteuerung;
var
  Optionen: TForm12;
  AlterModus: string;
  AltZentriert, AltNachfahrenZentriert: Boolean;
  AltHalbspalten, AltNachfahrenHalbspalten, AltAbbruch: Integer;
begin
  AlterModus := gModus;
  AltZentriert := gGrafikVorfahrenZentriert;
  AltHalbspalten := gGrafikVorfahrenLueckenHalbspalten;
  AltNachfahrenZentriert := gGrafikNachfahrenZentriert;
  AltNachfahrenHalbspalten := gGrafikNachfahrenLueckenHalbspalten;
  AltAbbruch := gIntWert121;
  Optionen := TForm12.Create(nil);
  try
    gModus := 'Vorgr2';
    gGrafikVorfahrenZentriert := False;
    gGrafikVorfahrenLueckenHalbspalten := 1;
    Optionen.FormShow(nil);
    Check(Optionen.chkZentriert.Visible);
    Check(Optionen.cmbHalbspalten.Visible);
    Check(not Optionen.chkZentriert.Checked);
    CheckEquals(1, Optionen.cmbHalbspalten.ItemIndex);
    Check(Optionen.cmbHalbspalten.Enabled);
    Optionen.chkZentriert.Checked := True;
    Optionen.chkZentriertClick(nil);
    Check(not Optionen.cmbHalbspalten.Enabled);
    gModus := 'Vorgr1';
    Optionen.FormShow(nil);
    Check(not Optionen.chkZentriert.Visible);
    Check(not Optionen.cmbHalbspalten.Visible);
    gModus := 'Nachgr1';
    gGrafikNachfahrenZentriert := False;
    gGrafikNachfahrenLueckenHalbspalten := 2;
    Optionen.FormShow(nil);
    Check(Optionen.chkZentriert.Visible);
    Check(Optionen.cmbHalbspalten.Visible);
    Check(not Optionen.chkZentriert.Checked);
    CheckEquals(2, Optionen.cmbHalbspalten.ItemIndex);
    gIntWert121 := 1;
    Optionen.chkZentriert.Checked := True;
    Optionen.sbtFertigClick(nil);
    Check(gGrafikNachfahrenZentriert);
    CheckEquals(2, gGrafikNachfahrenLueckenHalbspalten);
    gModus := 'Nachgr2';
    Optionen.FormShow(nil);
    Check(Optionen.chkZentriert.Checked);
  finally
    Optionen.Free;
    gModus := AlterModus;
    gGrafikVorfahrenZentriert := AltZentriert;
    gGrafikVorfahrenLueckenHalbspalten := AltHalbspalten;
    gGrafikNachfahrenZentriert := AltNachfahrenZentriert;
    gGrafikNachfahrenLueckenHalbspalten := AltNachfahrenHalbspalten;
    gIntWert121 := AltAbbruch;
  end;
end;

procedure TGrafikHostTests.TestFaecherMenueUndAusgabe;
var
  Timer: TTimer;
  Quelle: TBDEFaecherQuelle;
  Person: TFaecherPerson;
  Dialog: TTestFaecherSpeicherDialog;
  AlterDialog: TSaveDialog;
  Bild: TJPEGImage;
  Datei: TFileStream;
  Signatur: array[0..4] of AnsiChar;
  AlterModus, JpegPfad, Personen7Index: string;
  AlteNummer, AlteGenerationen, AltesBekenntnis: Integer;
  Personen7WarOffen: Boolean;
begin
  CheckEquals('', SetupFehler);
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  AlteGenerationen := Form12.SpinEdit1.Value;
  AltesBekenntnis := gIntWert126;
  AlterModus := gModus;
  Personen7WarOffen := DataModule2.tblPersonen7.Active;
  Personen7Index := DataModule2.tblPersonen7.IndexName;
  FFaecherPDFPfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'faecher.pdf';
  JpegPfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'faecher.jpg';
  Check(not FileExists(FFaecherPDFPfad));
  Check(not FileExists(JpegPfad));
  Timer := TTimer.Create(nil);
  Quelle := TBDEFaecherQuelle.Create(DataModule2);
  Dialog := TTestFaecherSpeicherDialog.Create(nil);
  Bild := TJPEGImage.Create;
  AlterDialog := Form13.dlgSpeichern;
  try
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([7]));
    Form1.anzeigen;
    Quelle.Oeffne;
    Check(Quelle.LesePerson(7, Person));
    CheckEquals(7, Person.Nummer);
    CheckEquals(DataModule2.tblPersonenName.AsString, string(Person.Name));
    Check(not Quelle.LesePerson(2000001999, Person),
      'Fehlende Person darf nicht die vorherige Person liefern');

    FFaecherDialogBestaetigt := False;
    FFaecherAbbrechen := False;
    Timer.Interval := 50;
    Timer.OnTimer := BestaetigeFaecherDialog;
    Timer.Enabled := True;
    Form1.GrafikFaecherClick(nil);
    Timer.Enabled := False;
    Check(FFaecherDialogBestaetigt);
    Check(Form13.Visible, 'Faecher-Vorschau ist sichtbar');
    Check(Form13.btnJPG.Visible, 'JPG-Ausgabe ist erreichbar');
    CheckEquals(AlteGenerationen, Form12.SpinEdit1.Value,
      'Die Einstellung fuer andere Grafiken bleibt erhalten');

    Timer.Enabled := True;
    Form1.GrafikFaecherClick(nil);
    Timer.Enabled := False;
    Check(Form13.Visible, 'Erneuter Aufruf aktualisiert die offene Grafik');
    FFaecherAbbrechen := True;
    gIntWert126 := 1;
    Timer.Enabled := True;
    Form1.GrafikFaecherClick(nil);
    Timer.Enabled := False;
    Check(Form13.Visible);
    CheckEquals('VorgrFaecher', string(gModus),
      'Abbruch bewahrt den bisherigen Grafikmodus');
    CheckEquals(1, gIntWert126, 'Abbruch bewahrt bisherige Grafikoptionen');

    Dialog.Ziel := JpegPfad;
    Form13.dlgSpeichern := Dialog;
    Form13.btnJPGClick(nil);
    Check(FileExists(JpegPfad));
    Bild.LoadFromFile(JpegPfad);
    CheckEquals(2400, Bild.Width);
    CheckEquals(1700, Bild.Height);

    FFaecherQuerformat := False;
    FFaecherFehler := '';
    Timer.OnTimer := SchliesseFaecherVorschau;
    Timer.Enabled := True;
    Form13.sbtPDFClick(nil);
    Timer.Enabled := False;
    CheckEquals('', FFaecherFehler);
    Check(FFaecherQuerformat, 'Druckvorschau verwendet Querformat');
    Check(FileExists(FFaecherPDFPfad));
    Datei := TFileStream.Create(FFaecherPDFPfad, fmOpenRead or fmShareDenyWrite);
    try
      Datei.ReadBuffer(Signatur, SizeOf(Signatur));
      Check(CompareMem(@Signatur[0], PAnsiChar(AnsiString('%PDF-')), 5),
        'PDF-Ausgabe besitzt eine gueltige Signatur');
    finally
      Datei.Free;
    end;
  finally
    Timer.Free;
    Form13.dlgSpeichern := AlterDialog;
    if Form13.Visible then Form13.Close;
    if DruckvorschauForm.Visible then DruckvorschauForm.Close;
    Bild.Free;
    Dialog.Free;
    Quelle.Free;
    if FileExists(JpegPfad) then DeleteFile(JpegPfad);
    if FileExists(FFaecherPDFPfad) then DeleteFile(FFaecherPDFPfad);
    DataModule2.tblPersonen7.IndexName := Personen7Index;
    if not Personen7WarOffen then DataModule2.tblPersonen7.Close;
    if AlteNummer > 0 then DataModule2.tblPersonen.FindKey([AlteNummer]);
    Form1.anzeigen;
    Form12.SpinEdit1.Value := AlteGenerationen;
    gIntWert126 := AltesBekenntnis;
    gModus := AlterModus;
  end;
end;

procedure TGrafikHostTests.TestSicherungEnthaeltVerborgenePersonenfelder;
const
  TestNummer = 2000001040;
var
  Pfad, AlterIndex: string;
  Datei: TStringList;
  Stream: TFileStream;
  DateiBytes, ErwarteterName: AnsiString;
  AlteNummer: Integer;
  WarOffen, Eingefuegt: Boolean;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'felder-sicherung.hej';
  Check(not FileExists(Pfad));
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  WarOffen := DataModule2.tblPersonen7.Active;
  AlterIndex := DataModule2.tblPersonen7.IndexName;
  Eingefuegt := False;
  Datei := TStringList.Create;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(not DataModule2.tblPersonen7.FindKey([TestNummer]));
    DataModule2.tblPersonen7.Append;
    DataModule2.tblPersonen7Nummer.AsInteger := TestNummer;
    DataModule2.tblPersonen7Name.AsString := 'M'#252'ller-Sicherungstest';
    DataModule2.tblPersonen7Kommentar.AsString :=
      '!Titel: Sicherungstitel'#13#10'!UID: sicherung-uid'#13#10 +
      '!Letzte Aenderung: 2001-02-03'#13#10 +
      '!GEDCOM SOURCE: sicherung-geheim'#13#10'\!Sichtbarer Text';
    DataModule2.tblPersonen7.Post;
    Eingefuegt := True;
    DataModule2.tblPersonen.Refresh;
    Check(Sicherung.Datensichern(Pfad));
    Check(FileExists(Pfad));
    Stream := TFileStream.Create(Pfad, fmOpenRead or fmShareDenyWrite);
    try
      SetLength(DateiBytes, Stream.Size);
      if Stream.Size > 0 then
        Stream.ReadBuffer(DateiBytes[1], Stream.Size);
    finally
      Stream.Free;
    end;
    ErwarteterName := AnsiString('M'#252'ller-Sicherungstest');
    Check(Pos(ErwarteterName, DateiBytes) > 0,
      'Sicherung enthaelt Namen in der bisherigen lokalen Bytekodierung');
    Datei.LoadFromFile(Pfad);
    Check(Pos('!Titel: Sicherungstitel', Datei.Text) > 0);
    Check(Pos('!UID: sicherung-uid', Datei.Text) > 0);
    Check(Pos('!Letzte Aenderung: 2001-02-03', Datei.Text) > 0);
    Check(Pos('!GEDCOM SOURCE: sicherung-geheim', Datei.Text) > 0);
    Check(Pos('\!Sichtbarer Text', Datei.Text) > 0);
  finally
    Datei.Free;
    if FileExists(Pfad) then DeleteFile(Pfad);
    DataModule2.tblPersonen.IndexName := '';
    if AlteNummer > 0 then DataModule2.tblPersonen.FindKey([AlteNummer]);
    if Eingefuegt then
    begin
      DataModule2.tblPersonen7.IndexName := '';
      if DataModule2.tblPersonen7.FindKey([TestNummer]) then
        DataModule2.tblPersonen7.Delete;
    end;
    DataModule2.tblPersonen7.IndexName := AlterIndex;
    if not WarOffen then DataModule2.tblPersonen7.Close;
    DataModule2.tblPersonen.Refresh;
  end;
end;

procedure TGrafikHostTests.TestQuellenlisteOeffnetVorschau;
const
  TestTitel = 'SYNTHETISCHE QUELLE TEST';
var
  Ausgabe: TStringList;
  SpeicherDialog, AlterDialog: TSaveDialog;
  AlterModus, AlterIndex, PDFPfad, TextPfad: string;
  WarOffen, Eingefuegt: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  AlterModus := gModus;
  WarOffen := DataModule2.tblGedcomQuellenTitel.Active;
  AlterIndex := DataModule2.tblGedcomQuellenTitel.IndexName;
  Eingefuegt := False;
  PDFPfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'quellentest.pdf';
  TextPfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'quellentest.txt';
  Check(not FileExists(PDFPfad), 'frischer PDF-Testpfad');
  Check(not FileExists(TextPfad), 'frischer Text-Testpfad');
  Ausgabe := TStringList.Create;
  SpeicherDialog := TTestSpeicherDialog.Create(nil);
  AlterDialog := DruckvorschauForm.dlgWert12;
  try
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([TestTitel]),
      'synthetischer Titel ist neu');
    DataModule2.tblGedcomQuellenTitel.Append;
    DataModule2.tblGedcomQuellenTitelTitel.AsString := TestTitel;
    DataModule2.tblGedcomQuellenTitel.Post;
    Eingefuegt := True;
    Form1.Quellenliste1Click(nil);
    Check(DruckvorschauForm.Visible, 'Quellenliste ist sichtbar');
    CheckEquals('Quellenliste', DruckvorschauForm.ListenTitel);
    Check(Pos(TestTitel, DruckvorschauForm.ListenZeilen.Text) > 0,
      'synthetische Quelle in der Vorschau');
    DruckvorschauForm.ExportiereFamilienblattPDF(PDFPfad);
    Ausgabe.LoadFromFile(PDFPfad);
    Check(Pos(TestTitel, Ausgabe.Text) > 0, 'synthetische Quelle im PDF');
    SpeicherDialog.FileName := TextPfad;
    DruckvorschauForm.dlgWert12 := SpeicherDialog;
    DruckvorschauForm.Speichernunter1Click;
    Ausgabe.LoadFromFile(TextPfad);
    CheckEquals('Quellenliste', Ausgabe[0], 'Textdatei hat den Titel');
    Check(Pos(TestTitel, Ausgabe.Text) > 0, 'synthetische Quelle in Textdatei');
  finally
    DruckvorschauForm.dlgWert12 := AlterDialog;
    if DruckvorschauForm.Visible then DruckvorschauForm.Close;
    if FileExists(PDFPfad) then DeleteFile(PDFPfad);
    if FileExists(TextPfad) then DeleteFile(TextPfad);
    SpeicherDialog.Free;
    Ausgabe.Free;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    if Eingefuegt and DataModule2.tblGedcomQuellenTitel.FindKey([TestTitel]) then
      DataModule2.tblGedcomQuellenTitel.Delete;
    DataModule2.tblGedcomQuellenTitel.IndexName := AlterIndex;
    if not WarOffen then DataModule2.tblGedcomQuellenTitel.Close;
    gModus := AlterModus;
  end;
end;

procedure TGrafikHostTests.BestaetigeMehrfachDialog(Sender: TObject);
begin
  if not Form35.Visible then Exit;
  TTimer(Sender).Enabled := False;
  FMehrfachDialogBestaetigt := True;
  Form35.radMarkierungenl246schenClick(nil);
  Form35.bbtOK.Click;
end;

procedure TGrafikHostTests.TestMehrfacheintraegeOeffnenVorschau;
const
  ErsteNummer = 2000001020;
var
  Timer: TTimer;
  PDF: TStringList;
  AlteOptionen: array of Boolean;
  AlterModus, Personen7Index, PDFPfad: string;
  AlteNummer, I, Eingefuegt: Integer;
  Personen7WarOffen: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  Personen7WarOffen := DataModule2.tblPersonen7.Active;
  Personen7Index := DataModule2.tblPersonen7.IndexName;
  AlterModus := gModus;
  Eingefuegt := 0;
  PDFPfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'mehrfach.pdf';
  Check(not FileExists(PDFPfad), 'frischer PDF-Testpfad');
  SetLength(AlteOptionen, Form35.ComponentCount);
  for I := 0 to Form35.ComponentCount - 1 do
    if Form35.Components[I] is TCheckBox then
      AlteOptionen[I] := TCheckBox(Form35.Components[I]).Checked;
  Timer := TTimer.Create(nil);
  PDF := TStringList.Create;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 0 to 1 do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([ErsteNummer + I]),
        'Testnummer frei');
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := ErsteNummer + I;
      DataModule2.tblPersonen7Name.AsString := 'DUPLIKATTEST';
      DataModule2.tblPersonen7Vornamen.AsString := 'Beispiel';
      DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      DataModule2.tblPersonen7.Post;
      Inc(Eingefuegt);
    end;
    DataModule2.tblPersonen.Refresh;
    Form1.anzeigen;
    FMehrfachDialogBestaetigt := False;
    Timer.Interval := 50;
    Timer.OnTimer := BestaetigeMehrfachDialog;
    Timer.Enabled := True;
    Form1.DoppelteEintrge1Click(nil);
    Timer.Enabled := False;
    Check(FMehrfachDialogBestaetigt, 'Vergleichsoptionen bestaetigt');
    Check(DruckvorschauForm.Visible, 'Mehrfacheintraege sichtbar');
    Check(DruckvorschauForm.ListenVorschauAktiv);
    Check(Pos(IntToStr(ErsteNummer), DruckvorschauForm.ListenZeilen.Text) > 0);
    Check(Pos(IntToStr(ErsteNummer + 1), DruckvorschauForm.ListenZeilen.Text) > 0);
    DruckvorschauForm.ExportiereFamilienblattPDF(PDFPfad);
    PDF.LoadFromFile(PDFPfad);
    Check(Pos('DUPLIKATTEST', PDF.Text) > 0, 'Mehrfacheintraege im PDF');
  finally
    Timer.Free;
    if DruckvorschauForm.Visible then DruckvorschauForm.Close;
    PDF.Free;
    if FileExists(PDFPfad) then DeleteFile(PDFPfad);
    for I := 0 to Form35.ComponentCount - 1 do
      if Form35.Components[I] is TCheckBox then
        TCheckBox(Form35.Components[I]).Checked := AlteOptionen[I];
    DataModule2.tblPersonen.IndexName := '';
    if AlteNummer > 0 then DataModule2.tblPersonen.FindKey([AlteNummer]);
    DataModule2.tblPersonen7.IndexName := '';
    for I := 0 to Eingefuegt - 1 do
      if DataModule2.tblPersonen7.FindKey([ErsteNummer + I]) then
        DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen7.IndexName := Personen7Index;
    if not Personen7WarOffen then DataModule2.tblPersonen7.Close;
    DataModule2.tblPersonen.Refresh;
    gModus := AlterModus;
    Form1.anzeigen;
  end;
end;

procedure TGrafikHostTests.BestaetigeFamilienblattDialog(Sender: TObject);
begin
  if not Form17.Visible then Exit;
  TTimer(Sender).Enabled := False;
  FFamilienblattDialogBestaetigt := True;
  Form17.bbtFertig.Click;
end;

procedure TGrafikHostTests.TestFamilienblattMenueNutztEigeneZeilen;
const
  TestNummer = 2000001010;
var
  Timer: TTimer;
  PDF: TStringList;
  AlterModus, Personen7Index, PDFPfad: string;
  AlteNummer: Integer;
  Eingefuegt, Personen7WarOffen: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  Check(DataModule2.tblPersonen.RecordCount >= 2, 'Mindestens zwei Personen');
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  Personen7WarOffen := DataModule2.tblPersonen7.Active;
  Personen7Index := DataModule2.tblPersonen7.IndexName;
  Eingefuegt := False;
  PDFPfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'familientest.pdf';
  Check(not FileExists(PDFPfad), 'frischer PDF-Testpfad');
  PDF := TStringList.Create;
  Timer := TTimer.Create(nil);
  AlterModus := gModus;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(not DataModule2.tblPersonen7.FindKey([TestNummer]), 'Testnummer frei');
    DataModule2.tblPersonen7.Append;
    DataModule2.tblPersonen7Nummer.AsInteger := TestNummer;
    DataModule2.tblPersonen7Name.AsString := 'KOPPLUNGSPROBE';
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7.Post;
    Eingefuegt := True;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([TestNummer]), 'Testperson ausgewaehlt');
    Form1.anzeigen;
    FFamilienblattDialogBestaetigt := False;
    Timer.Interval := 50;
    Timer.OnTimer := BestaetigeFamilienblattDialog;
    Timer.Enabled := True;
    Form1.Familienblatt2Click(nil);
    Timer.Enabled := False;
    Check(FFamilienblattDialogBestaetigt, 'Parameterdialog bestaetigt');
    Check(Form17.FamilienblattZeilen.Count > 0, 'Familienblatt wurde erzeugt');
    Check(Pos('KOPPLUNGSPROBE', gUntertitel) > 0,
      'Testperson im Familienblattkopf');
    Check(DruckvorschauForm.Visible, 'Druckvorschau ist sichtbar');
    Check(DruckvorschauForm.FamilienblattVorschauAktiv, 'Familienblatt aktiv');
    Check(DruckvorschauForm.FamilienblattSeitenzahl > 0, 'Vorschauseiten vorhanden');
    DruckvorschauForm.ExportiereFamilienblattPDF(PDFPfad);
    PDF.LoadFromFile(PDFPfad);
    Check(Pos('KOPPLUNGSPROBE', PDF.Text) > 0,
      'Die erzeugte Person erscheint im PDF');
  finally
    Timer.Free;
    if DruckvorschauForm.Visible then DruckvorschauForm.Close;
    PDF.Free;
    if FileExists(PDFPfad) then DeleteFile(PDFPfad);
    DataModule2.tblPersonen.IndexName := '';
    if AlteNummer > 0 then DataModule2.tblPersonen.FindKey([AlteNummer]);
    if Eingefuegt then
    begin
      DataModule2.tblPersonen7.IndexName := '';
      if DataModule2.tblPersonen7.FindKey([TestNummer]) then
        DataModule2.tblPersonen7.Delete;
    end;
    DataModule2.tblPersonen7.IndexName := Personen7Index;
    if not Personen7WarOffen then DataModule2.tblPersonen7.Close;
    DataModule2.tblPersonen.Refresh;
    gModus := AlterModus;
    Form1.anzeigen;
  end;
end;

procedure TGrafikHostTests.TestFamilienblattEreignisseWerdenNichtWiederholt;
const
  TestNummer = 2000001000;
var
  I, alteNummer, treffer: Integer;
  alterModus, ersteZeile, text, htmlPfad: string;
  html: TStringList;
  alteOptionen: array of Boolean;
  eingefuegt, personen7WarOffen: Boolean;
  personen7Index: string;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  alteNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterModus := gModus;
  personen7WarOffen := DataModule2.tblPersonen7.Active;
  personen7Index := DataModule2.tblPersonen7.IndexName;
  eingefuegt := False;
  htmlPfad := TempDatenPfad + 'felder-familienblatt.html';
  Check(not FileExists(htmlPfad));
  html := TStringList.Create;
  SetLength(alteOptionen, Form17.ComponentCount);
  for I := 0 to Form17.ComponentCount - 1 do
    if Form17.Components[I] is TCheckBox then
    begin
      alteOptionen[I] := TCheckBox(Form17.Components[I]).Checked;
      TCheckBox(Form17.Components[I]).Checked := False;
    end;
  try
    gModus := 'famb';
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(not DataModule2.tblPersonen7.FindKey([TestNummer]));
    DataModule2.tblPersonen7.Append;
    DataModule2.tblPersonen7Nummer.AsInteger := TestNummer;
    DataModule2.tblPersonen7Name.AsString := 'Testperson';
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7Gebjahr.AsString := '1981';
    DataModule2.tblPersonen7Gebort.AsString := 'Testort';
    DataModule2.tblPersonen7Kommentar.AsString :=
      '!Titel: Testtitel'#13#10'!UID: test-uid'#13#10 +
      '!Letzte Aenderung: 2001-02-03 04:05:06'#13#10 +
      '!GEDCOM SOURCE: geheim'#13#10'\!Sichtbarer Text';
    DataModule2.tblPersonen7.Post;
    eingefuegt := True;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([TestNummer]));
    Form1.anzeigen;
    DataModule2.BereiteFamilienblattQuellenVor;
    Form17.bbtFertigClick(nil);
    text := Form17.FamilienblattZeilen.Text;
    Check(Pos('Titel: Testtitel', text) > 0, 'Titel ohne Textoption');
    Check(Pos('UID: test-uid', text) = 0, 'UID standardmaessig ausgeblendet');
    Check(Pos('Letzte ', text) = 0, 'Aenderung standardmaessig ausgeblendet');
    Check(Pos('geheim', text) = 0, 'Verborgene Daten werden nicht gedruckt');
    Check(Pos('Sichtbarer Text', text) = 0, 'Textoption ist aus');

    Form17.chkUID.Checked := True;
    Form17.chkLetzteAenderung.Checked := True;
    Form17.chkTexte.Checked := True;
    Form17.bbtFertigClick(nil);
    text := Form17.FamilienblattZeilen.Text;
    Check(Pos('Titel: Testtitel', text) > 0);
    Check(Pos('UID: test-uid', text) > 0);
    Check(Pos('Letzte ' + #196 + 'nderung: 2001-02-03 04:05:06', text) > 0);
    Check(Pos('!Sichtbarer Text', text) > 0);
    Check(Pos('geheim', text) = 0);
    DataModule2.tblPersonen6.Open;
    DataModule2.tblPersonen6.IndexName := '';
    Check(DataModule2.tblPersonen6.FindKey([TestNummer]));
    AssignFile(TextFile(gHtmlDatei), htmlPfad);
    Rewrite(TextFile(gHtmlDatei));
    try
      Form1.famblattx_daten('   ');
    finally
      CloseFile(TextFile(gHtmlDatei));
    end;
    html.LoadFromFile(htmlPfad);
    Check(Pos('Titel: Testtitel', html.Text) > 0);
    Check(Pos('UID: test-uid', html.Text) > 0);
    Check(Pos('Letzte ' + #196 + 'nderung: 2001-02-03 04:05:06', html.Text) > 0);
    Check(Pos('!Sichtbarer Text', html.Text) > 0);
    Check(Pos('geheim', html.Text) = 0);

    DataModule2.tblAusgabeZeilen.First;
    ersteZeile := DataModule2.tblAusgabeZeilenZeile.AsString;
    Check(Pos('Testort', ersteZeile) > 0);
    treffer := 0;
    while not DataModule2.tblAusgabeZeilen.Eof do
    begin
      if DataModule2.tblAusgabeZeilenZeile.AsString = ersteZeile then
        Inc(treffer);
      DataModule2.tblAusgabeZeilen.Next;
    end;
    CheckEquals(1, treffer, 'fehlende Ereignisse duerfen Geburt nicht wiederholen');

    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenTaufjahr.AsString := '1982';
    DataModule2.tblPersonenStmonat.AsString := '02';
    DataModule2.tblPersonenBegtag.AsString := '17';
    DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen2.Refresh;
    Form17.bbtFertigClick(nil);
    text := Form17.FamilienblattZeilen.Text;
    Check(Pos('~ ', text) > 0, 'Taufjahr ohne Tag muss ausgegeben werden');
    Check(Pos('+ ', text) > 0, 'Sterbemonat ohne Jahr muss ausgegeben werden');
    Check(Pos('# ', text) > 0, 'Beerdigungstag ohne Jahr muss ausgegeben werden');
  finally
    html.Free;
    if FileExists(htmlPfad) then DeleteFile(htmlPfad);
    for I := 0 to Form17.ComponentCount - 1 do
      if Form17.Components[I] is TCheckBox then
        TCheckBox(Form17.Components[I]).Checked := alteOptionen[I];
    DataModule2.tblPersonen.IndexName := '';
    if alteNummer > 0 then
      DataModule2.tblPersonen.FindKey([alteNummer]);
    if eingefuegt then
    begin
      DataModule2.tblPersonen7.IndexName := '';
      if DataModule2.tblPersonen7.FindKey([TestNummer]) then
        DataModule2.tblPersonen7.Delete;
    end;
    DataModule2.tblPersonen7.IndexName := personen7Index;
    if not personen7WarOffen then
      DataModule2.tblPersonen7.Close;
    DataModule2.tblPersonen.Refresh;
    gModus := alterModus;
    Form1.anzeigen;
  end;
end;

procedure TGrafikHostTests.TestFamilienblattDruckOeffnetKindEhen;
const
  TochterNummer = 2000001001;
var
  I, alteNummer, kindEheNumr, elternEheNumr, partnerNummer: Integer;
  alteOptionen: array of Boolean;
  alterModus, eheIndex, kindName, partnerName, altesGeschlecht,
    alteHauptGeschlecht, kindBlock, partnerZelle: string;
  grossName: AnsiString;
  alteMutter, alterVater, alteHauptMutter, alterPartnerKommentar: Variant;
  eheAktiv, kindGeaendert, partnerGeaendert, hauptGeaendert,
    tochterEingefuegt, partnerFehlt: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  alteNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterModus := gModus;
  eheAktiv := DataModule2.tblEhen3.Active;
  eheIndex := DataModule2.tblEhen3.IndexName;
  kindEheNumr := 0;
  elternEheNumr := 0;
  kindGeaendert := False;
  partnerGeaendert := False;
  hauptGeaendert := False;
  tochterEingefuegt := False;
  SetLength(alteOptionen, Form17.ComponentCount);
  for I := 0 to Form17.ComponentCount - 1 do
    if Form17.Components[I] is TCheckBox then
    begin
      alteOptionen[I] := TCheckBox(Form17.Components[I]).Checked;
      TCheckBox(Form17.Components[I]).Checked := False;
    end;
  try
    gModus := 'famb';
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([7]), 'Testperson vorhanden');
    Form1.anzeigen;
    CheckEquals('1', Trim(Form1.BearbeitenFrame.grdKinder.Cells[1, 0]),
      'Fixture enthaelt das Kind der Testperson');
    CheckEquals('', Trim(Form1.BearbeitenFrame.grdKinder.Cells[5, 0]),
      'Kind ohne zugeordnete Ehe der Eltern');
    DataModule2.tblPersonen2.IndexName := '';
    Check(DataModule2.tblPersonen2.FindKey([1]));
    grossName := UmlautObercase(DataModule2.tblPersonen2Name.AsString);
    kindName := string(grossName) + ' ' + DataModule2.tblPersonen2Vornamen.AsString;
    DataModule2.BereiteFamilienblattQuellenVor;
    DataModule2.tblEhen3.Close;

    Form17.bbtFertigClick(nil);
    Check(not DataModule2.tblEhen3.Active,
      'ohne Kinderehen bleibt die Tabelle geschlossen');
    Check(Pos(kindName, Form17.FamilienblattZeilen.Text) > 0,
      'Bericht enthaelt das Kind');
    DruckvorschauForm.Hide;

    Check(DataModule2.tblPersonen2.FindKey([2]), 'Testpartner vorhanden');
    grossName := UmlautObercase(DataModule2.tblPersonen2Name.AsString);
    partnerName := string(grossName) + ' ' + DataModule2.tblPersonen2Vornamen.AsString;
    DataModule2.tblEhen3.Open;
    DataModule2.tblEhen3.Append;
    DataModule2.tblEhen3Nummer.AsInteger := 1;
    DataModule2.tblEhen3Epnum.AsInteger := 2;
    DataModule2.tblEhen3Hjahr.AsString := '2099';
    DataModule2.tblEhen3Verbind.AsString := 'andere';
    DataModule2.tblEhen3.Post;
    kindEheNumr := DataModule2.tblEhen3Numr.AsInteger;
    DataModule2.tblEhen3.Close;
    Form17.chkEhenKinder.Checked := True;
    Form17.bbtFertigClick(nil);
    Check(DataModule2.tblEhen3.Active, 'Kinderehen oeffnen die Tabelle');
    Check(Pos(kindName, Form17.FamilienblattZeilen.Text) > 0,
      'Bericht mit Kinderehen enthaelt das Kind');
    Check(Pos('2099', Form17.FamilienblattZeilen.Text) > 0,
      'die synthetische Kinderehe wird ausgegeben');
    Check(Pos(partnerName, Form17.FamilienblattZeilen.Text) > 0,
      'der synthetische Ehepartner des Kindes wird ausgegeben');
    DruckvorschauForm.Hide;

    DataModule2.tblEhen3.Append;
    DataModule2.tblEhen3Nummer.AsInteger := 7;
    DataModule2.tblEhen3Epnum.AsInteger := 2;
    DataModule2.tblEhen3Verbind.AsString := 'Eheschliessung';
    DataModule2.tblEhen3Satag.AsString := '12';
    DataModule2.tblEhen3Samonat.AsString := '03';
    DataModule2.tblEhen3Sajahr.AsString := '1998';
    DataModule2.tblEhen3Satrauz.AsString := 'Zeuge Standesamt';
    DataModule2.tblEhen3Htag.AsString := '14';
    DataModule2.tblEhen3Hmonat.AsString := '03';
    DataModule2.tblEhen3Hjahr.AsString := '1998';
    DataModule2.tblEhen3Trauz.AsString := 'Zeuge Kirche';
    DataModule2.tblEhen3.Post;
    elternEheNumr := DataModule2.tblEhen3Numr.AsInteger;
    DataModule2.tblEhen3.Close;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([2]));
    alterPartnerKommentar := DataModule2.tblPersonen7Kommentar.Value;
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Kommentar.AsString :=
      '!Titel: Partnertitel'#13#10'!UID: partner-uid'#13#10 +
      '!GEDCOM SOURCE: partnergeheim'#13#10 +
      '\!Synthetischer Partnertext eins'#13#10'Synthetischer Partnertext zwei';
    DataModule2.tblPersonen7.Post;
    partnerGeaendert := True;
    Check(DataModule2.tblPersonen7.FindKey([1]));
    alteMutter := DataModule2.tblPersonen7Mutter.Value;
    alterVater := DataModule2.tblPersonen7Vater.Value;
    altesGeschlecht := DataModule2.tblPersonen7Geschlecht.AsString;
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Mutter.AsInteger := 2;
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7.Post;
    kindGeaendert := True;
    Check(not DataModule2.tblPersonen7.FindKey([TochterNummer]));
    DataModule2.tblPersonen7.Append;
    DataModule2.tblPersonen7Nummer.AsInteger := TochterNummer;
    DataModule2.tblPersonen7Name.AsString := 'Testtochter';
    DataModule2.tblPersonen7Geschlecht.AsString := 'W';
    DataModule2.tblPersonen7Vater.AsInteger := 7;
    DataModule2.tblPersonen7Mutter.AsInteger := 2;
    DataModule2.tblPersonen7.Post;
    tochterEingefuegt := True;
    Check(DataModule2.tblPersonen.FindKey([7]));
    alteHauptMutter := DataModule2.tblPersonenMutter.Value;
    alteHauptGeschlecht := DataModule2.tblPersonenGeschlecht.AsString;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := 1;
    DataModule2.tblPersonen.Post;
    hauptGeaendert := True;
    DataModule2.tblEhen.Refresh;
    DataModule2.tblPersonen4.Refresh;
    DataModule2.tblPersonen2.Refresh;
    Form17.chkTexte.Checked := True;
    Form17.chkUID.Checked := True;
    Form17.chkTrauzeugen.Checked := True;
    Form1.anzeigen;
    Check(Trim(Form1.BearbeitenFrame.grdKinder.Cells[5, 0]) <> '',
      'Kind gehoert zur synthetischen Ehe der Eltern');
    Form17.bbtFertigClick(nil);
    Check(DataModule2.tblEhen3.Active, 'auch im Ehe-Zweig wird geoeffnet');
    Check(Pos('2099', Form17.FamilienblattZeilen.Text) > 0,
      'auch im Ehe-Zweig wird die Kinderehe ausgegeben');
    Check(Pos('TESTTOCHTER', Form17.FamilienblattZeilen.Text) > 0,
      'auch eine Tochter des maennlichen Hauptelternteils wird ausgegeben');
    Check(Pos(partnerName, Form17.FamilienblattZeilen.Text) > 0,
      'auch im Ehe-Zweig wird der Kind-Partner ausgegeben');
    Check(Pos('Synthetischer Partnertext eins', Form17.FamilienblattZeilen.Text) > 0,
      'der Kommentar der Partnerperson wird ausgegeben');
    Check(Pos('Synthetischer Partnertext zwei', Form17.FamilienblattZeilen.Text) > 0,
      'beide Kommentarzeilen bleiben erhalten');
    Check(Pos('!Synthetischer Partnertext eins', Form17.FamilienblattZeilen.Text) > 0);
    Check(Pos('Titel: Partnertitel', Form17.FamilienblattZeilen.Text) > 0);
    Check(Pos('UID: partner-uid', Form17.FamilienblattZeilen.Text) > 0);
    Check(Pos('partnergeheim', Form17.FamilienblattZeilen.Text) = 0);
    Check(Pos('oo (S) 12.03.1998', Form17.FamilienblattZeilen.Text) > 0,
      'die standesamtliche Trauung wird ausgegeben');
    Check(Pos('oo (K) 14.03.1998', Form17.FamilienblattZeilen.Text) > 0,
      'die kirchliche Trauung wird ausgegeben');
    Check(Pos('TZ: Zeuge Standesamt', Form17.FamilienblattZeilen.Text) > 0,
      'die standesamtlichen Trauzeugen werden ausgegeben');
    Check(Pos('TZ: Zeuge Kirche' + #13#10 + '   ' + partnerName,
      Form17.FamilienblattZeilen.Text) > 0,
      'nach den kirchlichen Trauzeugen folgt der richtige Ehepartner');
    DataModule2.tblEhen3.IndexName := '';
    Check(DataModule2.tblEhen3.FindKey([elternEheNumr]));
    DataModule2.tblEhen3.Edit;
    DataModule2.tblEhen3Samonat.Clear;
    DataModule2.tblEhen3Sajahr.Clear;
    DataModule2.tblEhen3Htag.Clear;
    DataModule2.tblEhen3Hjahr.Clear;
    DataModule2.tblEhen3.Post;
    DataModule2.tblEhen2.Refresh;
    Form17.bbtFertigClick(nil);
    Check(Pos('oo (S) ', Form17.FamilienblattZeilen.Text) > 0,
      'ein einzelner standesamtlicher Tag darf nicht entfallen');
    Check(Pos('oo (K) ', Form17.FamilienblattZeilen.Text) > 0,
      'ein einzelner kirchlicher Monat darf nicht entfallen');
    DataModule2.tblEhen3.IndexName := '';
    Check(DataModule2.tblEhen3.FindKey([elternEheNumr]));
    DataModule2.tblEhen3.Edit;
    DataModule2.tblEhen3Satag.Clear;
    DataModule2.tblEhen3Samonat.Clear;
    DataModule2.tblEhen3Sajahr.Clear;
    DataModule2.tblEhen3Htag.AsString := 'HK';
    DataModule2.tblEhen3Hjahr.AsString := '1998';
    DataModule2.tblEhen3.Post;
    DataModule2.tblEhen2.Refresh;
    Form17.bbtFertigClick(nil);
    Check(Pos('oo HK 03.1998', Form17.FamilienblattZeilen.Text) > 0,
      'eine Hochzeit ohne Standesamt wird mit HK ausgegeben');
    Check(Pos('TZ: Zeuge Kirche' + #13#10 + '   ' + partnerName,
      Form17.FamilienblattZeilen.Text) > 0,
      'auch ohne Standesamt folgen Trauzeugen und richtiger Partner');
    partnerZelle := Form1.BearbeitenFrame.grdVerbindungen.Cells[1, 0];
    Form1.BearbeitenFrame.grdVerbindungen.Cells[1, 0] := '2000001999';
    partnerFehlt := False;
    try
      Check(Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(0, partnerNummer));
      Form17.bbtFertigClick(nil);
      Check(Pos(partnerName, Form17.FamilienblattZeilen.Text) > 0,
        'manipulierter Zelltext aendert den gebundenen Partner nicht');
      Form1.BearbeitenFrame.VerbindungsSprungdaten.Setze(0, 2000001999);
      try
        Form17.bbtFertigClick(nil);
      except
        on E: Exception do
        begin
          Check(Pos('2000001999', E.Message) > 0,
            'die Fehlermeldung muss die fehlende Partnernummer nennen');
          partnerFehlt := True;
        end;
      end;
      Check(partnerFehlt, 'ein fehlender Partner darf keine falsche Person ergeben');
    finally
      Form1.BearbeitenFrame.VerbindungsSprungdaten.Setze(0, partnerNummer);
      Form1.BearbeitenFrame.grdVerbindungen.Cells[1, 0] := partnerZelle;
    end;
    Check(DataModule2.tblPersonen.FindKey([7]));
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGeschlecht.AsString := 'W';
    DataModule2.tblPersonen.Post;
    Check(DataModule2.tblPersonen7.FindKey([1]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.AsInteger := 2;
    DataModule2.tblPersonen7Mutter.AsInteger := 7;
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.tblPersonen7.FindKey([TochterNummer]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.AsInteger := 2;
    DataModule2.tblPersonen7Mutter.AsInteger := 7;
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen4.Refresh;
    DataModule2.tblPersonen2.Refresh;
    Form1.anzeigen;
    Form17.bbtFertigClick(nil);
    kindBlock := Form17.FamilienblattZeilen.Text;
    I := Pos('Kind(er):', kindBlock);
    Check(I > 0, 'Eheblock enthaelt die Kinderueberschrift');
    kindBlock := Copy(kindBlock, I, MaxInt);
    Check(Pos(kindName, kindBlock) > 0,
      'auch ein Sohn des weiblichen Hauptelternteils wird ausgegeben');
    Check(Pos('TESTTOCHTER', kindBlock) > 0,
      'die Tochter des weiblichen Hauptelternteils wird ausgegeben');
  finally
    DruckvorschauForm.Hide;
    gModus := alterModus;
    for I := 0 to Form17.ComponentCount - 1 do
      if Form17.Components[I] is TCheckBox then
        TCheckBox(Form17.Components[I]).Checked := alteOptionen[I];
    if hauptGeaendert then
    begin
      DataModule2.tblPersonen.IndexName := '';
      if DataModule2.tblPersonen.FindKey([7]) then
      begin
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenMutter.Value := alteHauptMutter;
        DataModule2.tblPersonenGeschlecht.AsString := alteHauptGeschlecht;
        DataModule2.tblPersonen.Post;
      end;
      if tochterEingefuegt then
      begin
        DataModule2.tblPersonen7.IndexName := '';
        if DataModule2.tblPersonen7.FindKey([TochterNummer]) then
          DataModule2.tblPersonen7.Delete;
      end;
    end;
    if kindGeaendert then
    begin
      DataModule2.tblPersonen7.IndexName := '';
      if DataModule2.tblPersonen7.FindKey([1]) then
      begin
        DataModule2.tblPersonen7.Edit;
        DataModule2.tblPersonen7Mutter.Value := alteMutter;
        DataModule2.tblPersonen7Vater.Value := alterVater;
        DataModule2.tblPersonen7Geschlecht.AsString := altesGeschlecht;
        DataModule2.tblPersonen7.Post;
      end;
      if partnerGeaendert then
      begin
        DataModule2.tblPersonen7.IndexName := '';
        if DataModule2.tblPersonen7.FindKey([2]) then
        begin
          DataModule2.tblPersonen7.Edit;
          DataModule2.tblPersonen7Kommentar.Value := alterPartnerKommentar;
          DataModule2.tblPersonen7.Post;
        end;
      end;
    end;
    DataModule2.tblEhen3.Open;
    DataModule2.tblEhen3.IndexName := '';
    if (kindEheNumr > 0) and DataModule2.tblEhen3.FindKey([kindEheNumr]) then
      DataModule2.tblEhen3.Delete;
    if (elternEheNumr > 0) and DataModule2.tblEhen3.FindKey([elternEheNumr]) then
      DataModule2.tblEhen3.Delete;
    DataModule2.tblEhen3.Close;
    DataModule2.tblEhen3.IndexName := eheIndex;
    if eheAktiv then DataModule2.tblEhen3.Open;
    DataModule2.tblPersonen.IndexName := '';
    if alteNummer > 0 then DataModule2.tblPersonen.FindKey([alteNummer]);
    Form1.anzeigen;
  end;
end;

procedure TGrafikHostTests.TestKinderanzeigePasstZeilenzahlAn;
var
  I, alteNummer, alterJahresfilter, eingefuegt: Integer;
  nummern: array[0..9] of Integer;
  personen7WarOffen: Boolean;
  personen7Index: string;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  alteNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterJahresfilter := gJahresFilter;
  personen7WarOffen := DataModule2.tblPersonen7.Active;
  personen7Index := DataModule2.tblPersonen7.IndexName;
  eingefuegt := 0;
  try
    gJahresFilter := 0;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for I := Low(nummern) to High(nummern) do
    begin
      nummern[I] := 2000000000 + I;
      Check(not DataModule2.tblPersonen7.FindKey([nummern[I]]),
        'Testnummer darf noch nicht existieren');
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := nummern[I];
      DataModule2.tblPersonen7Name.AsString := 'Testkind';
      DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      DataModule2.tblPersonen7Vater.AsInteger := 7;
      DataModule2.tblPersonen7.Post;
      Inc(eingefuegt);
    end;

    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.FindKey([nummern[0]]), 'Testkind vorhanden');
    Form1.BearbeitenFrame.grdKinder.RowCount := 12;
    Form1.kinderanz;
    CheckEquals(0, DataModule2.tblPersonen4.RecordCount, 'Testkind ohne Kinder');
    CheckEquals(1, Form1.BearbeitenFrame.grdKinder.RowCount,
      'VCL behaelt eine leere Zeile bei null Kindern');
    CheckEquals('', Trim(Form1.BearbeitenFrame.grdKinder.Cells[1, 0]));

    Check(DataModule2.tblPersonen7.FindKey([nummern[1]]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.AsInteger := nummern[0];
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen4.Refresh;
    Form1.kinderanz;
    CheckEquals(1, DataModule2.tblPersonen4.RecordCount, 'ein Kind');
    CheckEquals(1, Form1.BearbeitenFrame.grdKinder.RowCount);
    CheckEquals(IntToStr(nummern[1]),
      Trim(Form1.BearbeitenFrame.grdKinder.Cells[1, 0]));
    Check(DataModule2.tblPersonen7.FindKey([nummern[1]]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.AsInteger := 7;
    DataModule2.tblPersonen7.Post;

    Check(DataModule2.tblPersonen.FindKey([7]), 'Testperson vorhanden');
    DataModule2.tblPersonen4.Refresh;
    Form1.BearbeitenFrame.grdKinder.RowCount := 1;
    Form1.kinderanz;
    Check(DataModule2.tblPersonen4.RecordCount >= 10, 'mehr als acht Kinder');
    CheckEquals(DataModule2.tblPersonen4.RecordCount,
      Form1.BearbeitenFrame.grdKinder.RowCount, 'eine Zeile pro Kind');
    DataModule2.tblPersonen4.First;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
    begin
      CheckEquals(IntToStr(DataModule2.tblPersonen4Nummer.AsInteger),
        Trim(Form1.BearbeitenFrame.grdKinder.Cells[1, I]),
        'Kinderzeile folgt der Reihenfolge des Datasets');
      DataModule2.tblPersonen4.Next;
    end;
  finally
    DataModule2.tblPersonen.IndexName := '';
    if alteNummer > 0 then DataModule2.tblPersonen.FindKey([alteNummer]);
    DataModule2.tblPersonen7.IndexName := '';
    for I := 0 to eingefuegt - 1 do
      if DataModule2.tblPersonen7.FindKey([nummern[I]]) then
        DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen7.IndexName := personen7Index;
    if not personen7WarOffen then DataModule2.tblPersonen7.Close;
    gJahresFilter := alterJahresfilter;
    DataModule2.tblPersonen4.Refresh;
    Form1.kinderanz;
  end;
end;

procedure TGrafikHostTests.TestFamilienblattHtmlIgnoriertLeereKinderzeilen;
var
  I, J, alteNummer, alteZeilenzahl, nummer: Integer;
  alteOptionen: array of Boolean;
  alteSprungnummern: array of Integer;
  alteZellen: array of array of string;
  alterBildpfad, pfad, kindName: string;
  grossName: AnsiString;
  html: TStringList;

  procedure ErzeugeHtml;
  begin
    try
      Form1.FamblHTML;
    except
      try
        CloseFile(TextFile(gHtmlDatei));
      except
      end;
      raise;
    end;
  end;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  Check(Assigned(Form1) and Assigned(Form17) and Assigned(DataModule2));
  if (not Assigned(Form1)) or (not Assigned(Form17)) or
     (not Assigned(DataModule2)) then Exit;

  pfad := TempDatenPfad + 'fambl.htm';
  Check(not FileExists(pfad), 'Testausgabe darf keine vorhandene Datei ersetzen');
  if FileExists(pfad) then Exit;
  alteNummer := DataModule2.tblPersonenNummer.AsInteger;
  alteZeilenzahl := Form1.BearbeitenFrame.grdKinder.RowCount;
  alterBildpfad := gBildPfad;
  SetLength(alteOptionen, Form17.ComponentCount);
  for I := 0 to Form17.ComponentCount - 1 do
    if Form17.Components[I] is TCheckBox then
      alteOptionen[I] := TCheckBox(Form17.Components[I]).Checked;
  SetLength(alteZellen, Form1.BearbeitenFrame.grdKinder.RowCount);
  SetLength(alteSprungnummern, Form1.BearbeitenFrame.grdKinder.RowCount);
  for I := 0 to High(alteZellen) do
  begin
    Form1.KinderZustand.Sprungdaten.Nummer(I, nummer);
    alteSprungnummern[I] := nummer;
    SetLength(alteZellen[I], Form1.BearbeitenFrame.grdKinder.ColCount);
    for J := 0 to High(alteZellen[I]) do
      alteZellen[I][J] := Form1.BearbeitenFrame.grdKinder.Cells[J, I];
  end;
  html := TStringList.Create;
  try
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([7]), 'Testperson vorhanden');
    Form1.anzeigen;
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    for I := 0 to Form17.ComponentCount - 1 do
      if Form17.Components[I] is TCheckBox then
        TCheckBox(Form17.Components[I]).Checked := True;
    gBildPfad := '';

    Form1.BearbeitenFrame.grdKinder.RowCount := 3;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      for J := 0 to Form1.BearbeitenFrame.grdKinder.ColCount - 1 do
        Form1.BearbeitenFrame.grdKinder.Cells[J, I] := '';
    Form1.KinderZustand.Sprungdaten.Leeren;
    Form1.KinderZustand.Sprungdaten.Setze(0, 1);
    Form1.BearbeitenFrame.grdKinder.Cells[1, 0] := 'falsche Anzeige';
    DataModule2.tblPersonen6.Open;
    DataModule2.tblPersonen6.IndexName := '';
    Check(DataModule2.tblPersonen6.FindKey([1]), 'Testkind vorhanden');
    grossName := UmlautObercase(DataModule2.tblPersonen6Name.AsString);
    kindName := string(grossName) + ' ' + DataModule2.tblPersonen6Vornamen.AsString;

    ErzeugeHtml;
    html.LoadFromFile(pfad);
    Check(Pos('Nichteheliche(s) Kind(er):', html.Text) > 0,
      'Ueberschrift fuer vorhandenes Kind');
    Check(Pos(kindName, html.Text) > 0, 'vorhandenes Kind ausgegeben');

    Form1.BearbeitenFrame.grdKinder.Cells[5, 0] := 'I';
    ErzeugeHtml;
    html.LoadFromFile(pfad);
    Check(Pos('Nichteheliche(s) Kind(er):', html.Text) = 0,
      'leere Zeilen erzeugen keine Ueberschrift');
  finally
    if Assigned(Form10) then Form10.Hide;
    gBildPfad := alterBildpfad;
    for I := 0 to Form17.ComponentCount - 1 do
      if Form17.Components[I] is TCheckBox then
        TCheckBox(Form17.Components[I]).Checked := alteOptionen[I];
    Form1.BearbeitenFrame.grdKinder.RowCount := alteZeilenzahl;
    Form1.KinderZustand.Sprungdaten.Leeren;
    for I := 0 to High(alteSprungnummern) do
      Form1.KinderZustand.Sprungdaten.Setze(I, alteSprungnummern[I]);
    for I := 0 to High(alteZellen) do
      for J := 0 to High(alteZellen[I]) do
        Form1.BearbeitenFrame.grdKinder.Cells[J, I] := alteZellen[I][J];
    DataModule2.tblPersonen.IndexName := '';
    if alteNummer > 0 then DataModule2.tblPersonen.FindKey([alteNummer]);
    html.Free;
    if FileExists(pfad) then DeleteFile(pfad);
  end;
end;

procedure TGrafikHostTests.TestFamilienblattKindEheOeffnetGeschlosseneTabelle;
var
  personNr, partnerNr: Integer;
  partnerName, ausgabePfad, eheIndex, personen6Index, personen7Index: string;
  grossName: AnsiString;
  eheAktiv, personen6Aktiv, personen7Aktiv, orteAktiv, optionAlt: Boolean;
  html: TStringList;

  procedure SchreibePerson;
  begin
    AssignFile(TextFile(gHtmlDatei), ausgabePfad);
    Rewrite(TextFile(gHtmlDatei));
    try
      Form1.famblattx_daten('          1. ');
    finally
      CloseFile(TextFile(gHtmlDatei));
    end;
  end;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  Check(Assigned(Form1) and Assigned(Form17) and Assigned(DataModule2));
  if (not Assigned(Form1)) or (not Assigned(Form17)) or
     (not Assigned(DataModule2)) then Exit;

  eheAktiv := DataModule2.tblEhen4.Active;
  personen6Aktiv := DataModule2.tblPersonen6.Active;
  personen7Aktiv := DataModule2.tblPersonen7.Active;
  orteAktiv := DataModule2.tblOrte.Active;
  eheIndex := DataModule2.tblEhen4.IndexName;
  personen6Index := DataModule2.tblPersonen6.IndexName;
  personen7Index := DataModule2.tblPersonen7.IndexName;
  optionAlt := Form17.chkEhenKinder.Checked;
  ausgabePfad := ZielDatei + '.familienblatt-test';
  html := TStringList.Create;
  try
    DataModule2.tblPersonen6.Open;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblOrte.Open;
    DataModule2.tblPersonen6.IndexName := '';
    DataModule2.tblPersonen7.IndexName := '';
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.First;
    personNr := 0;
    partnerNr := 0;
    while not DataModule2.tblEhen4.Eof do
    begin
      if (DataModule2.tblEhen4Nummer.AsInteger > 0) and
         (DataModule2.tblEhen4Epnum.AsInteger > 0) and
         DataModule2.tblPersonen6.FindKey(
           [DataModule2.tblEhen4Nummer.AsInteger]) and
         DataModule2.tblPersonen7.FindKey(
           [DataModule2.tblEhen4Epnum.AsInteger]) then
      begin
        personNr := DataModule2.tblEhen4Nummer.AsInteger;
        partnerNr := DataModule2.tblEhen4Epnum.AsInteger;
        Break;
      end;
      DataModule2.tblEhen4.Next;
    end;
    Check(personNr > 0, 'Fixture benoetigt eine aufloesbare Partnerschaft');
    if personNr = 0 then Exit;
    grossName := UmlautObercase(DataModule2.tblPersonen7Name.AsString);
    partnerName := string(grossName) + ' ' +
      DataModule2.tblPersonen7Vornamen.AsString;
    Check(partnerNr > 0);

    DataModule2.tblEhen4.Close;
    Form17.chkEhenKinder.Checked := False;
    SchreibePerson;
    Check(not DataModule2.tblEhen4.Active,
      'ohne Kinderehen bleibt die Tabelle geschlossen');

    Form17.chkEhenKinder.Checked := True;
    SchreibePerson;
    Check(DataModule2.tblEhen4.Active,
      'Kinderehen oeffnen die zuvor geschlossene Tabelle');
    html.LoadFromFile(ausgabePfad);
    Check(Pos(partnerName, html.Text) > 0,
      'HTML enthaelt den Partner der ausgegebenen Person');
  finally
    Form17.chkEhenKinder.Checked := optionAlt;
    DataModule2.tblEhen4.Close;
    DataModule2.tblEhen4.IndexName := eheIndex;
    if eheAktiv then DataModule2.tblEhen4.Open;
    DataModule2.tblPersonen6.IndexName := personen6Index;
    if not personen6Aktiv then DataModule2.tblPersonen6.Close;
    DataModule2.tblPersonen7.IndexName := personen7Index;
    if not personen7Aktiv then DataModule2.tblPersonen7.Close;
    if not orteAktiv then DataModule2.tblOrte.Close;
    html.Free;
    if FileExists(ausgabePfad) then DeleteFile(ausgabePfad);
  end;
end;

procedure TGrafikHostTests.TestFilterEntfernenBewahrtAktuelleGrafikperson;
var
  originalNummer: Integer;
  originalIndex, originalFilter, filter4, filter6, filter7: string;
  originalFiltered, filtered4, filtered6, filtered7: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup muss erfolgreich sein: ' + SetupFehler);
  Check(Assigned(Form1) and Assigned(DataModule2),
    'Hauptformular und Datamodul muessen geladen sein');
  if (not Assigned(Form1)) or (not Assigned(DataModule2)) then
    Exit;

  originalNummer := DataModule2.tblPersonenNummer.AsInteger;
  originalIndex := DataModule2.tblPersonen.IndexName;
  originalFilter := DataModule2.tblPersonen.Filter;
  originalFiltered := DataModule2.tblPersonen.Filtered;
  filter4 := DataModule2.tblPersonen4.Filter;
  filtered4 := DataModule2.tblPersonen4.Filtered;
  filter6 := DataModule2.tblPersonen6.Filter;
  filtered6 := DataModule2.tblPersonen6.Filtered;
  filter7 := DataModule2.tblPersonen7.Filter;
  filtered7 := DataModule2.tblPersonen7.Filtered;
  try
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := '';
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([7]),
      'Fixture-Person Jack Care (#7) ist ueber den Personenindex auffindbar');
    Check(SameText(DataModule2.tblPersonenVornamen.AsString, 'Jack'),
      'Person #7 ist Jack Care');
    Form1.anzeigen;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([7]),
      'Table17 kann Jack Care (#7) auffinden');
    CheckEquals(0, DataModule2.tblPersonen7Vater.AsInteger,
      'Fixture Table17 enthaelt fuer Jack Care keinen Vater');
    CheckEquals(0, DataModule2.tblPersonen7Mutter.AsInteger,
      'Fixture Table17 enthaelt fuer Jack Care keine Mutter');
    Check(DataModule2.tblPersonen7.FindKey([1]),
      'Table17 kann Joe Care (#1) auffinden');
    CheckEquals(7, DataModule2.tblPersonen7Vater.AsInteger,
      'Fixture Table17 verknuepft Joe Care (#1) als Sohn von Jack Care (#7)');
    DataModule2.tblPersonen7.IndexName := 'vat';
    Check(DataModule2.tblPersonen7.FindKey([7]),
      'BDE-Index vat findet Kinder von Jack Care');
    CheckEquals(7, DataModule2.tblPersonen7Vater.AsInteger,
      'Index vat positioniert auf einen Datensatz mit Vater #7');
    CheckEquals(1, DataModule2.tblPersonen7Nummer.AsInteger,
      'Index vat liefert Joe Care (#1) als Kind von Jack Care');
    DataModule2.tblPersonen7.IndexName := '';
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.IndexName := 'num';
    Check(not DataModule2.tblEhen4.FindKey([7]),
      'Fixture hat keinen Ehe-/Partnerdatensatz fuer Jack (#7); die ' +
      'Testfall deckt direkte Kinder ohne Eheeintrag ab');
    DataModule2.tblEhen4.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([7]),
      'Table17 vor dem Wechsel wieder auf Jack Care stellen');
    DataModule2.tblPersonen7.Close;
    Check(DataModule2.tblPersonen.FindKey([1]),
      'Fixture-Person Joe Care (#1) ist auffindbar');
    CheckEquals(7, DataModule2.tblPersonenVater.AsInteger,
      'Joe Care (#1) ist in der Fixture als Sohn von Jack Care (#7) verknuepft');
    Check(DataModule2.tblPersonen.FindKey([7]),
      'vor dem Grafikaufruf wieder Jack Care (#7) aktivieren');
    Form1.aus1Click(nil);
    CheckEquals(7, DataModule2.tblPersonenNummer.AsInteger,
      'aus1Click behaelt den aktuellen Datensatzzeiger bei');
    Check(SameText(DataModule2.tblPersonenVornamen.AsString, 'Jack'),
      'der wiederhergestellte Zeiger steht auf Jack Care');
    BereiteGrafikdatenVor(DataModule2, 1);
    CheckEquals(1, AktuelleGrafikperson(DataModule2));
    Check(DataModule2.tblPersonen7.Active and DataModule2.tblEhen4.Active);
    BereiteGrafikdatenVor(DataModule2, 0);
    CheckEquals(1, AktuelleGrafikperson(DataModule2),
      'Ohne angezeigte Person bleibt der aktuelle Datensatz erhalten');
    BereiteGrafikdatenVor(DataModule2, 7);
    CheckEquals(7, AktuelleGrafikperson(DataModule2));
    DataModule2.tblPersonen7.Close;
  finally
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := originalFilter;
    DataModule2.tblPersonen4.Filtered := False;
    DataModule2.tblPersonen4.Filter := filter4;
    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen6.Filter := filter6;
    DataModule2.tblPersonen7.Filtered := False;
    DataModule2.tblPersonen7.Filter := filter7;

    DataModule2.tblPersonen.IndexName := '';
    if originalNummer > 0 then
      DataModule2.tblPersonen.FindKey([originalNummer]);
    DataModule2.tblPersonen.IndexName := originalIndex;

    DataModule2.tblPersonen.Filtered := originalFiltered;
    DataModule2.tblPersonen4.Filtered := filtered4;
    DataModule2.tblPersonen6.Filtered := filtered6;
    DataModule2.tblPersonen7.Filtered := filtered7;
  end;
end;

initialization
  RegisterTest(TGrafikHostTests.Suite);
end.
