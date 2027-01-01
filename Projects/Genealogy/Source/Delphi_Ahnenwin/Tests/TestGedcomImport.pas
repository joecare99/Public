unit TestGedcomImport;

interface

uses TestFramework;

type
  TGedcomImportTests = class(TTestCase)
  protected
    procedure SetUp; override;
  published
    procedure TestAnzeigeBewahrtGedcomAenderungszeit;
    procedure TestRufnameSpitznameUndTodesursache;
    procedure TestVornamenMitKommaImport;
    procedure TestOrtsnameMitKommaImport;
    procedure TestFehlerprotokollImAbbruchdialog;
    procedure TestFamilieAnBestehendeDatenAnfuegen;
    procedure TestFamilienwohnsitzOhneAufloesbarenPartner;
    procedure TestVerlobungAlsFamilienverbindung;
    procedure TestZWiederherstellungBewahrtAenderungszeiten;
    procedure TestBDEVerlustDialogStandardmaessigAbbrechen;
    procedure TestBDETabellentreiberVorImportPruefen;
    procedure TestImportRollbackUndVoraussetzungen;
    {$IFDEF UNICODE}
    procedure TestNichtDarstellbareZeichenBrechenVorAenderungenAb;
    {$ENDIF}
  end;

  TGedcomMusterTests = class(TTestCase)
  published
    procedure TestMusterImport;
  end;

implementation

uses
  Windows, Messages, SysUtils, Classes, Variants, Dialogs, DB, DBTables, Forms, GoldenKontext,
  AHNImportExport, AHNHauptfenster, AHNDatenmodul, AHNVirtuelleFelder,
  AHNGedcomBaum, AHNGedcomModell, AHNGedcomBDEImport, AHNHelpers,
  AHNGedcomExportVertrag, AHNGedcomExportSchreiber, AHNGedcomExportDienst;

type
  TTestOeffnenDialog = class(TOpenDialog)
    function Execute(ParentWnd: HWND): Boolean; override;
  end;

  EImportTestfehler = class(Exception);
  TImportFehlerProbe = class
    procedure NachPost(DataSet: TDataSet);
  end;

  TDialogAntwort = class(TThread)
  private
    FHauptThread: Cardinal;
  protected
    procedure Execute; override;
  public
    constructor Create;
  end;

var
  BDEVerlustBestaetigen: Boolean;
  BDEVerlustDialogGesehen: Integer;
  BDEVerlustStandardNein: Integer;
  ProtokollDialogGesehen: Integer;
  ProtokollStandardNein: Integer;
  ProtokollJa: Boolean;
  GeoeffneteProtokolldatei: string;

procedure TGedcomImportTests.SetUp;
begin
  inherited SetUp;
  if DataModule2.tblEhen.Active and (DataModule2.tblEhen.State = dsEdit) and
    not DataModule2.tblEhen.Modified then
    DataModule2.tblEhen.Cancel;
end;

procedure TImportFehlerProbe.NachPost(DataSet: TDataSet);
begin
  raise EImportTestfehler.Create('Fehler nach Post: ' + DataSet.Name);
end;

function TestProtokollOeffnen(const ADatei: string): Boolean;
begin
  GeoeffneteProtokolldatei := ADatei;
  Result := FileExists(ADatei);
end;

function TTestOeffnenDialog.Execute(ParentWnd: HWND): Boolean;
begin
  Result := True;
end;

function BeantworteDialog(Fenster: HWND; Param: LPARAM): BOOL; stdcall;
var
  Taste: HWND;
  Klasse: array[0..63] of Char;
  Titel: array[0..127] of Char;
begin
  Result := True;
  GetClassName(Fenster, Klasse, Length(Klasse));
  if (StrComp(Klasse, 'TMessageForm') = 0) and IsWindowVisible(Fenster) then
  begin
    Taste := FindWindowEx(Fenster, 0, 'TButton', nil);
    if Taste <> 0 then PostMessage(Taste, BM_CLICK, 0, 0);
    Exit;
  end;
  if (StrComp(Klasse, '#32770') <> 0) or not IsWindowVisible(Fenster) then
    Exit;
  GetWindowText(Fenster, Titel, Length(Titel));
  if (StrComp(Titel, 'GEDCOM-Import - Protokoll') = 0) and
    (GetDlgItem(Fenster, IDYES) <> 0) then
  begin
    InterlockedExchange(ProtokollDialogGesehen, 1);
    if LoWord(SendMessage(Fenster, DM_GETDEFID, 0, 0)) = IDNO then
      InterlockedExchange(ProtokollStandardNein, 1);
    if ProtokollJa then Taste := GetDlgItem(Fenster, IDYES)
    else Taste := GetDlgItem(Fenster, IDNO);
  end
  else if (StrComp(Titel, 'GEDCOM-Import') = 0) and
    (GetDlgItem(Fenster, IDYES) <> 0) then
  begin
    InterlockedExchange(BDEVerlustDialogGesehen, 1);
    if LoWord(SendMessage(Fenster, DM_GETDEFID, 0, 0)) = IDNO then
      InterlockedExchange(BDEVerlustStandardNein, 1);
    if BDEVerlustBestaetigen then Taste := GetDlgItem(Fenster, IDYES)
    else Taste := GetDlgItem(Fenster, IDNO);
  end
  else
    Taste := GetDlgItem(Fenster, IDNO);
  if Taste = 0 then Taste := GetDlgItem(Fenster, IDOK);
  if Taste <> 0 then PostMessage(Fenster, WM_COMMAND, GetDlgCtrlID(Taste), 0);
end;

constructor TDialogAntwort.Create;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FHauptThread := GetCurrentThreadId;
  Resume;
end;

procedure TDialogAntwort.Execute;
begin
  while not Terminated do
  begin
    EnumThreadWindows(FHauptThread, @BeantworteDialog, 0);
    Sleep(50);
  end;
end;

procedure TGedcomImportTests.TestBDEVerlustDialogStandardmaessigAbbrechen;
var
  Pfad: string;
  Bytes: UTF8String;
  Stream: TFileStream;
  DialogAlt: TOpenDialog;
  DialogNeu: TTestOeffnenDialog;
  Antwort: TDialogAntwort;
  VorherPersonen, VorherEhen, N: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'bde-dialog-test.ged';
  Bytes := '0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /';
  N := Length(Bytes);
  SetLength(Bytes, N + 4);
  Bytes[N + 1] := AnsiChar($F0);
  Bytes[N + 2] := AnsiChar($9F);
  Bytes[N + 3] := AnsiChar($98);
  Bytes[N + 4] := AnsiChar($80);
  Bytes := Bytes + UTF8String('/'#13#10'0 TRLR'#13#10);
  Stream := TFileStream.Create(Pfad, fmCreate);
  try
    Stream.WriteBuffer(Bytes[1], Length(Bytes));
  finally
    Stream.Free;
  end;
  VorherPersonen := DataModule2.tblPersonen.RecordCount;
  VorherEhen := DataModule2.tblEhen.RecordCount;
  DialogAlt := Form3.dlgOeffnen;
  DialogNeu := TTestOeffnenDialog.Create(nil);
  DialogNeu.FileName := Pfad;
  Form3.dlgOeffnen := DialogNeu;
  BDEVerlustBestaetigen := False;
  BDEVerlustDialogGesehen := 0;
  BDEVerlustStandardNein := 0;
  Antwort := TDialogAntwort.Create;
  try
    Form3.gedein_5;
    CheckEquals(1, BDEVerlustDialogGesehen, 'ANSI-Warnung wurde angezeigt');
    CheckEquals(1, BDEVerlustStandardNein, 'Nein ist die Standardantwort');
    CheckEquals(VorherPersonen, DataModule2.tblPersonen.RecordCount);
    CheckEquals(VorherEhen, DataModule2.tblEhen.RecordCount);
    BDEVerlustBestaetigen := True;
    BDEVerlustDialogGesehen := 0;
    Form3.gedein_5;
    CheckEquals(1, BDEVerlustDialogGesehen, 'Bestaetigung bei nicht darstellbarem Zeichen');
    CheckEquals(VorherPersonen + 1, DataModule2.tblPersonen.RecordCount);
  finally
    Antwort.Terminate;
    Antwort.WaitFor;
    Antwort.Free;
    Form3.dlgOeffnen := DialogAlt;
    DialogNeu.Free;
    BDEVerlustBestaetigen := False;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestBDETabellentreiberVorImportPruefen;
var
  Pfad: string;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  VorherPersonen, VorherEhen: Integer;

  procedure ImportPruefen(const Text: string; Erwartet: Boolean;
    AErlaubeVerlust: Boolean = False; AErwarteBDEHinweis: Boolean = False);
  var
    Bytes: UTF8String;
    Stream: TFileStream;
    Abgewiesen: Boolean;
    Log: TStringList;
    LogDatei, LocalAppDataAlt: string;
  begin
    Bytes := UTF8Encode(Text);
    Stream := TFileStream.Create(Pfad, fmCreate);
    try
      if Length(Bytes) > 0 then Stream.WriteBuffer(Bytes[1], Length(Bytes));
    finally
      Stream.Free;
    end;
    Dokument := TGedcomDokument.Create;
    Modell := nil;
    Ergebnis := nil;
    try
      Dokument.LadeDatei(Pfad);
      Modell := TGedcomModell.Create(Dokument);
      Abgewiesen := False;
      try
        Ergebnis := ImportiereGedcomModell(Dokument, Modell, AErlaubeVerlust);
      except
        on E: Exception do
          if Pos('keine Daten importiert', E.Message) > 0 then
            Abgewiesen := True
          else
            raise;
      end;
      CheckEquals(Erwartet, Abgewiesen, 'BDE-Zeichenpruefung');
      if AErwarteBDEHinweis then
      begin
        LogDatei := '';
        Log := TStringList.Create;
        try
          LocalAppDataAlt := GetEnvironmentVariable('LOCALAPPDATA');
          SetEnvironmentVariable('LOCALAPPDATA', PChar(TempDatenPfad));
          try
            LogDatei := Ergebnis.Protokoll.Speichern(Pfad);
          finally
            SetEnvironmentVariable('LOCALAPPDATA', PChar(LocalAppDataAlt));
          end;
          Log.LoadFromFile(LogDatei);
          Check(Pos('BDE-Tabellenkonvertierung', Log.Text) > 0,
            'Moeglicher BDE-Verlust steht weiterhin im Protokoll');
          Check(Pos('4: 1 NAME', Log.Text) > 0,
            'Protokoll nennt die betroffene Quellzeile');
        finally
          if LogDatei <> '' then DeleteFile(PChar(LogDatei));
          Log.Free;
        end;
      end;
      if Abgewiesen then
      begin
        CheckEquals(VorherPersonen, DataModule2.tblPersonen.RecordCount);
        CheckEquals(VorherEhen, DataModule2.tblEhen.RecordCount);
      end;
    finally
      Ergebnis.Free;
      Modell.Free;
      Dokument.Free;
    end;
  end;

begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'bde-kodierung-test.ged';
  VorherPersonen := DataModule2.tblPersonen.RecordCount;
  VorherEhen := DataModule2.tblEhen.RecordCount;
  try
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /' + #$20AC +
      'test/'#13#10'0 TRLR'#13#10, False, False, True);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
      '1 BIRT'#13#10'2 PLAC ' + #$00C0 + 'stadt'#13#10'0 TRLR'#13#10, False);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10'1 FAMS @F1@'#13#10 +
      '0 @I2@ INDI'#13#10'1 NAME Eva /Test/'#13#10'1 FAMS @F1@'#13#10 +
      '0 @F1@ FAM'#13#10'1 HUSB @I1@'#13#10'1 WIFE @I2@'#13#10 +
      '1 MARR'#13#10'2 SOUR @S1@'#13#10 +
      '0 @S1@ SOUR'#13#10'1 TITL ' + #$00C0 + 'titre'#13#10 +
      '0 TRLR'#13#10, False);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
      '2 _RUFNAME ' + #$20AC + 'ruf'#13#10'0 TRLR'#13#10, False);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
      '2 NICK ' + #$20AC + 'nick'#13#10'0 TRLR'#13#10, False);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10'1 DEAT'#13#10 +
      '2 CAUS ' + #$20AC + 'ursache'#13#10'0 TRLR'#13#10, False);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME ' + #$00C4 + 'nne /M' + #$00FC +
      'ller/'#13#10'1 BIRT'#13#10'2 PLAC K' + #$00F6 + 'ln'#13#10 +
      '0 TRLR'#13#10, False);
    DataModule2.tblPersonen.Last;
    CheckEquals('M' + #$00FC + 'ller', DataModule2.tblPersonenName.AsString);
    CheckEquals(#$00C4 + 'nne', DataModule2.tblPersonenVornamen.AsString);
    CheckEquals('K' + #$00F6 + 'ln', DataModule2.tblPersonenGebort.AsString);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /' + #$00C0 +
      'bel/'#13#10'0 TRLR'#13#10, False);
    DataModule2.tblPersonen.Last;
    CheckEquals(#$00C0 + 'bel', DataModule2.tblPersonenName.AsString);
    ImportPruefen('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /' + #$20AC +
      'test/'#13#10'0 TRLR'#13#10, False);
    DataModule2.tblPersonen.Last;
    CheckEquals('#test', DataModule2.tblPersonenName.AsString);
  finally
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestImportRollbackUndVoraussetzungen;
var
  Pfad, AlteDatenbank, AlterIndex, AlterPersonenIndex: string;
  Gedcom: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Original: array[0..4] of TTable;
  Kontrolle: array[0..4] of TTable;
  Vorher: array[0..4] of TStringList;
  Anzahl: array[0..4] of Integer;
  I, Phase: Integer;
  VorPost: array[0..2] of TDataSetNotifyEvent;
  AlterMaster: TDataSource;
  Datenbank: TDatabase;
  AlteIsolation: TTransIsolation;
  Probe: TImportFehlerProbe;
  Fehler, AdoptionenAktiv: Boolean;

  procedure Tabelleninhalt(ATabelle: TTable; AListe: TStringList);
  var
    N: Integer;
    Zeile, Wert: string;
    Bytes: TMemoryStream;
    B: Byte;
  begin
    AListe.Clear;
    ATabelle.Refresh;
    ATabelle.First;
    while not ATabelle.Eof do
    begin
      Zeile := '';
      for N := 0 to ATabelle.FieldCount - 1 do
        if ATabelle.Fields[N].IsNull then
          Zeile := Zeile + 'N;'
        else
        begin
          if ATabelle.Fields[N].IsBlob then
          begin
            Bytes := TMemoryStream.Create;
            try
              TBlobField(ATabelle.Fields[N]).SaveToStream(Bytes);
              Bytes.Position := 0;
              Wert := '';
              while Bytes.Position < Bytes.Size do
              begin
                Bytes.ReadBuffer(B, SizeOf(B));
                Wert := Wert + IntToHex(B, 2);
              end;
            finally
              Bytes.Free;
            end;
          end
          else
            Wert := ATabelle.Fields[N].AsString;
          Zeile := Zeile + IntToStr(Length(Wert)) + ':' + Wert;
        end;
      AListe.Add(Zeile);
      ATabelle.Next;
    end;
    AListe.Sort;
  end;

  procedure PruefeUnveraendert;
  var
    N: Integer;
    Nachher: TStringList;
  begin
    Nachher := TStringList.Create;
    try
      for N := Low(Kontrolle) to High(Kontrolle) do
      begin
        Tabelleninhalt(Kontrolle[N], Nachher);
        CheckEquals(Anzahl[N], Kontrolle[N].RecordCount,
          'Datensatzanzahl ' + Original[N].TableName);
        CheckEquals(Vorher[N].Text, Nachher.Text,
          'Tabelleninhalt ' + Original[N].TableName);
      end;
    finally
      Nachher.Free;
    end;
  end;

begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'rollback-test.ged';
  Gedcom := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  Probe := TImportFehlerProbe.Create;
  Original[0] := DataModule2.tblPersonen;
  Original[1] := DataModule2.tblEhen;
  Original[2] := DataModule2.tblAdoptionen;
  Original[3] := DataModule2.tblGedcomQuellenTitel;
  Original[4] := DataModule2.tblOrte;
  for I := Low(Kontrolle) to High(Kontrolle) do
  begin
    Kontrolle[I] := nil;
    Vorher[I] := nil;
  end;
  for I := Low(VorPost) to High(VorPost) do
    VorPost[I] := Original[I].AfterPost;
  AlterMaster := DataModule2.tblEhen.MasterSource;
  AlterIndex := DataModule2.tblEhen.IndexName;
  AlterPersonenIndex := DataModule2.tblPersonen.IndexName;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Vater /Rollbacktest/'#13#10 +
      '1 BIRT'#13#10'2 PLAC RollbackTestort'#13#10 +
      '2 SOUR @S1@'#13#10 +
      '0 @I2@ INDI'#13#10'1 NAME Mutter /Rollbacktest/'#13#10 +
      '0 @I3@ INDI'#13#10'1 NAME Kind /Rollbacktest/'#13#10 +
      '1 FAMC @F1@'#13#10'2 PEDI adopted'#13#10 +
      '0 @F1@ FAM'#13#10'1 HUSB @I1@'#13#10'1 WIFE @I2@'#13#10 +
      '1 CHIL @I3@'#13#10 +
      '0 @S1@ SOUR'#13#10'1 TITL RollbackTestquelle'#13#10 +
      '0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    for I := Low(Kontrolle) to High(Kontrolle) do
    begin
      Kontrolle[I] := TTable.Create(nil);
      Kontrolle[I].SessionName := Original[I].SessionName;
      Kontrolle[I].DatabaseName := Original[I].DatabaseName;
      Kontrolle[I].TableName := Original[I].TableName;
      Kontrolle[I].Open;
      Anzahl[I] := Kontrolle[I].RecordCount;
      Vorher[I] := TStringList.Create;
      Tabelleninhalt(Kontrolle[I], Vorher[I]);
    end;

    DataModule2.tblPersonen.Edit;
    try
      DataModule2.tblPersonenName.AsString := 'Ungespeicherter Test';
      Fehler := False;
      try
        Ergebnis := ImportiereGedcomModell(Dokument, Modell);
      except
        on E: Exception do Fehler := Pos('offenen BDE-Aenderungen', E.Message) > 0;
      end;
      Check(Fehler, 'Import muss bei offenen Aenderungen abbrechen');
      Check(DataModule2.tblPersonen.State = dsEdit, 'Bearbeitung bleibt offen');
      CheckEquals('Ungespeicherter Test', DataModule2.tblPersonenName.AsString);
    finally
      DataModule2.tblPersonen.Cancel;
    end;
    PruefeUnveraendert;

    AdoptionenAktiv := DataModule2.tblAdoptionen.Active;
    AlteDatenbank := DataModule2.tblAdoptionen.DatabaseName;
    DataModule2.tblAdoptionen.Close;
    try
      DataModule2.tblAdoptionen.DatabaseName := 'AndereTestdatenbank';
      Fehler := False;
      try
        Ergebnis := ImportiereGedcomModell(Dokument, Modell);
      except
        on E: Exception do Fehler := Pos('derselben BDE-Datenbank', E.Message) > 0;
      end;
      Check(Fehler, 'Import muss unterschiedliche Datenbanken ablehnen');
    finally
      DataModule2.tblAdoptionen.DatabaseName := AlteDatenbank;
      if AdoptionenAktiv then DataModule2.tblAdoptionen.Open;
    end;
    PruefeUnveraendert;

    Datenbank := DataModule2.tblPersonen.OpenDatabase;
    try
      AlteIsolation := Datenbank.TransIsolation;
      Datenbank.TransIsolation := tiDirtyRead;
      try
        Datenbank.StartTransaction;
        try
          Fehler := False;
          try
            Ergebnis := ImportiereGedcomModell(Dokument, Modell);
          except
            on E: Exception do Fehler := Pos('laufenden Transaktion', E.Message) > 0;
          end;
          Check(Fehler, 'Import muss fremde Transaktion ablehnen');
          Check(Datenbank.InTransaction, 'Fremde Transaktion bleibt aktiv');
        finally
          if Datenbank.InTransaction then Datenbank.Rollback;
        end;
      finally
        Datenbank.TransIsolation := AlteIsolation;
      end;
    finally
      DataModule2.tblPersonen.CloseDatabase(Datenbank);
    end;
    PruefeUnveraendert;

    for Phase := Low(VorPost) to High(VorPost) do
    begin
      DataModule2.tblPersonen.IndexName := 'namgeb';
      Original[Phase].AfterPost := Probe.NachPost;
      Fehler := False;
      try
        try
          Ergebnis := ImportiereGedcomModell(Dokument, Modell);
        except
          on E: EImportTestfehler do Fehler := True;
        end;
      finally
        Original[Phase].AfterPost := VorPost[Phase];
      end;
      Check(Fehler, 'Import muss nach Post abbrechen: ' + Original[Phase].Name);
      Check(DataModule2.tblEhen.MasterSource = AlterMaster,
        'Masterbindung wird nach Fehler wiederhergestellt');
      CheckEquals(AlterIndex, DataModule2.tblEhen.IndexName,
        'Eheindex wird nach Fehler wiederhergestellt');
      CheckEquals('namgeb', DataModule2.tblPersonen.IndexName,
        'Personenindex wird nach Fehler wiederhergestellt');
      PruefeUnveraendert;
    end;
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    CheckEquals(3, Ergebnis.Personen, 'Import nach Rollback funktioniert');
    CheckEquals(1, Ergebnis.Familien);
    CheckEquals(1, Ergebnis.Adoptionen);
  finally
    for I := Low(VorPost) to High(VorPost) do
      Original[I].AfterPost := VorPost[I];
    DataModule2.tblPersonen.IndexName := AlterPersonenIndex;
    for I := Low(Kontrolle) to High(Kontrolle) do
    begin
      Kontrolle[I].Free;
      Vorher[I].Free;
    end;
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    Probe.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestRufnameSpitznameUndTodesursache;
var
  Pfad, LogDatei, LocalAppDataAlt, Kommentar: string;
  Gedcom, Log: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Nummer: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'namen-todesursache-test.ged';
  Gedcom := TStringList.Create;
  Log := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  LogDatei := '';
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
      '2 _RUFNAME Max'#13#10'2 NICK Maxi'#13#10 +
      '1 DEAT'#13#10'2 CAUS Krankheit'#13#10 +
      '0 @I2@ INDI'#13#10'1 NAME Karl /Test/'#13#10 +
      '2 _RUFNAME Karl'#13#10'2 _RUFNAME Kalle'#13#10'2 NICK Kalle'#13#10 +
      '1 NAME Charles /Test/'#13#10 +
      '1 DEAT'#13#10'2 CAUS Unfall'#13#10'2 CAUS Herzversagen'#13#10 +
      '0 @I3@ INDI'#13#10'1 NAME Lang /Test/'#13#10 +
      '2 _RUFNAME ' + StringOfChar('R', 41) + #13#10 +
      '2 NICK ' + StringOfChar('N', 61) + #13#10 +
      '1 DEAT'#13#10'2 CAUS ' + StringOfChar('T', 41) + #13#10 +
      '0 @I4@ INDI'#13#10'1 NAME Anders /Test/'#13#10 +
      '1 IMMI'#13#10'2 CAUS Arbeit'#13#10 +
      '0 @I5@ INDI'#13#10'1 NAME Melanie /Test/'#13#10 +
      '2 _RUFNAME Mel'#13#10'3 CONC i'#13#10 +
      '2 NICK Melli'#13#10'3 CONT Freundeskreis'#13#10 +
      '1 deat'#13#10'2 caus Krankheit'#13#10'3 CONT nach langer Zeit'#13#10 +
      '0 @I6@ INDI'#13#10'1 NAME Leon /Test/'#13#10 +
      '2 NICK Maxi Freundeskreis'#13#10'2 NICK Maxi'#13#10 +
      '3 CONT Freundeskreis'#13#10 +
      '0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Last;
    Nummer := DataModule2.tblPersonenNummer.AsInteger;
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    LocalAppDataAlt := GetEnvironmentVariable('LOCALAPPDATA');
    SetEnvironmentVariable('LOCALAPPDATA', PChar(TempDatenPfad));
    try
      LogDatei := Ergebnis.Protokoll.Speichern(Pfad);
    finally
      SetEnvironmentVariable('LOCALAPPDATA', PChar(LocalAppDataAlt));
    end;
    Log.LoadFromFile(LogDatei);

    Check(DataModule2.tblPersonen.FindKey([Nummer + 1]));
    CheckEquals('Max', DataModule2.tblPersonenRufname.AsString);
    CheckEquals('Maxi', DataModule2.tblPersonenNamex.AsString);
    CheckEquals('Krankheit', DataModule2.tblPersonenTodesurs.AsString);
    Check(Pos('5: 2 _RUFNAME Max', Log.Text) = 0);
    Check(Pos('6: 2 NICK Maxi', Log.Text) = 0);
    Check(Pos('8: 2 CAUS Krankheit', Log.Text) = 0);

    Check(DataModule2.tblPersonen.FindKey([Nummer + 2]));
    CheckEquals('Karl', DataModule2.tblPersonenRufname.AsString);
    CheckEquals('Charles Test', DataModule2.tblPersonenNamex.AsString);
    CheckEquals('Unfall', DataModule2.tblPersonenTodesurs.AsString);
    Kommentar := SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString);
    Check(Pos('GEDCOM _RUFNAME: Kalle', Kommentar) > 0);
    Check(Pos('GEDCOM NICK: Kalle', Kommentar) > 0);
    Check(Pos('GEDCOM CAUS: Herzversagen', Kommentar) > 0);
    Check(Pos('12: 2 _RUFNAME Kalle', Log.Text) > 0);
    Check(Pos('13: 2 NICK Kalle', Log.Text) > 0);
    Check(Pos('17: 2 CAUS Herzversagen', Log.Text) > 0);

    Check(DataModule2.tblPersonen.FindKey([Nummer + 3]));
    CheckEquals('', DataModule2.tblPersonenRufname.AsString);
    CheckEquals('', DataModule2.tblPersonenNamex.AsString);
    CheckEquals('', DataModule2.tblPersonenTodesurs.AsString);
    Kommentar := SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString);
    Check(Pos(StringOfChar('R', 41), Kommentar) > 0);
    Check(Pos(StringOfChar('N', 61), Kommentar) > 0);
    Check(Pos(StringOfChar('T', 41), Kommentar) > 0);
    Check(Pos('20: 2 _RUFNAME ' + StringOfChar('R', 41), Log.Text) > 0);
    Check(Pos('21: 2 NICK ' + StringOfChar('N', 61), Log.Text) > 0);
    Check(Pos('23: 2 CAUS ' + StringOfChar('T', 41), Log.Text) > 0);

    Check(DataModule2.tblPersonen.FindKey([Nummer + 4]));
    CheckEquals('', DataModule2.tblPersonenTodesurs.AsString);
    Check(Pos('27: 2 CAUS Arbeit', Log.Text) > 0,
      'CAUS ausserhalb DEAT bleibt ein Importhinweis');
    Check(DataModule2.tblPersonen.FindKey([Nummer + 5]));
    CheckEquals('Meli', DataModule2.tblPersonenRufname.AsString);
    CheckEquals('Melli Freundeskreis', DataModule2.tblPersonenNamex.AsString);
    CheckEquals('Krankheit nach langer Zeit', DataModule2.tblPersonenTodesurs.AsString);
    Kommentar := SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString);
    Check(Pos('GEDCOM NICK: Melli'#13#10'Freundeskreis', Kommentar) > 0);
    Check(Pos('GEDCOM CAUS: Krankheit'#13#10'nach langer Zeit', Kommentar) > 0);
    Check(Pos('32: 2 NICK Melli', Log.Text) > 0);
    Check(Pos('35: 2 caus Krankheit', Log.Text) > 0);
    Check(DataModule2.tblPersonen.FindKey([Nummer + 6]));
    CheckEquals('Maxi Freundeskreis', DataModule2.tblPersonenNamex.AsString);
    Kommentar := SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString);
    Check(Pos('GEDCOM NICK: Maxi'#13#10'Freundeskreis', Kommentar) > 0);
    Check(Pos('40: 2 NICK Maxi', Log.Text) > 0);
  finally
    if LogDatei <> '' then DeleteFile(PChar(LogDatei));
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    Log.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestVornamenMitKommaImport;
var
  Pfad: string;
  Gedcom: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Nummer: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'vornamen-komma-test.ged';
  Gedcom := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max, Franz /Test/'#13#10 +
      '2 GIVN Max,Franz'#13#10'2 SURN Test'#13#10 +
      '0 @I2@ INDI'#13#10'1 NAME Anna, Maria /Test/'#13#10 +
      '0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Last;
    Nummer := DataModule2.tblPersonenNummer.AsInteger;
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    Check(DataModule2.tblPersonen.FindKey([Nummer + 1]));
    CheckEquals('Max Franz', DataModule2.tblPersonenVornamen.AsString);
    Check(DataModule2.tblPersonen.FindKey([Nummer + 2]));
    CheckEquals('Anna Maria', DataModule2.tblPersonenVornamen.AsString);
  finally
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestOrtsnameMitKommaImport;
var
  Pfad: string;
  Gedcom: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Nummer: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'ortsname-komma-test.ged';
  Gedcom := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '1 PLAC'#13#10'2 FORM place, county, state, country'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
      '1 BIRT'#13#10'2 PLAC Kommaort, Oberteil'#13#10 +
      '3 _LOC @P1@'#13#10 +
      '0 @P1@ _LOC'#13#10'1 NAME Kommaort, Oberteil'#13#10 +
      '1 _FCNTY Testkreis'#13#10'1 _FSTAE Testland'#13#10 +
      '1 _FCTRY DE'#13#10'0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Last;
    Nummer := DataModule2.tblPersonenNummer.AsInteger;
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    Check(DataModule2.tblPersonen.FindKey([Nummer + 1]));
    CheckEquals('Kommaort, Oberteil',
      DataModule2.tblPersonenGebort.AsString,
      'Komma im Ortsnamen bleibt im Personenfeld erhalten');
    Check(DataModule2.tblOrte.FindKey(['Kommaort, Oberteil']),
      'Ortsdatensatz mit Komma im Namen wird angelegt');
    CheckEquals('Testkreis', DataModule2.tblOrteLkr.AsString);
    CheckEquals('Testland', DataModule2.tblOrteBland.AsString);
    CheckEquals('DE', DataModule2.tblOrteLand.AsString);
  finally
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestAnzeigeBewahrtGedcomAenderungszeit;
var
  Pfad, LogDatei: string;
  Gedcom: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Nummer: Integer;
  Log: TStringList;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'chan-anzeige-test.ged';
  Gedcom := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  LogDatei := '';
  Log := TStringList.Create;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Anzeigetest/'#13#10 +
      '1 BIRT'#13#10'2 DATE AFT 1 JAN 1900'#13#10 +
      '1 DEAT'#13#10'2 DATE 1 JAN 1980'#13#10 +
      '1 CHAN'#13#10'2 DATE 23 JUN 2012'#13#10'3 TIME 19:30:10'#13#10 +
      '0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Last;
    Nummer := DataModule2.tblPersonenNummer.AsInteger + 1;
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    LogDatei := Ergebnis.Protokoll.Speichern(Pfad);
    Log.LoadFromFile(LogDatei);
    Check(Pos('6: 2 DATE AFT 1 JAN 1900', Log.Text) > 0,
      'Teilweise uebernommenes Datum mit Originalzeile protokollieren');
    Check(Pos('Eintr' + #228 + 'ge', Ergebnis.Meldung) > 0,
      'Abschlussmeldung verwendet das korrekte Umlautzeichen');
    Check(DataModule2.tblPersonen.FindKey([Nummer]));
    Form1.anzeigen;
    CheckEquals(DataModule2.tblPersonenName.AsString,
      Form1.BearbeitenFrame.cmbWert4.Text,
      'Personenkopf wird aus dem Datenmodul angezeigt');
    DataModule2.tblPersonen.CheckBrowseMode;
    CheckEquals('ca. 80 J', DataModule2.tblPersonenAlter.AsString,
      'Anzeige aktualisiert das berechnete Personenalter');
    Check(not DataModule2.PersonenLadevorgangAktiv,
      'Altersaktualisierung beendet den Lademodus');
    Check(Pos('!Letzte Aenderung: 23 JUN 2012 19:30:10',
      DataModule2.tblPersonenKommentar.AsString) > 0,
      'Anzeige darf die importierte Aenderungszeit nicht ersetzen');
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGebtag.AsString := '01';
    DataModule2.tblPersonenGebmonat.AsString := '01';
    DataModule2.tblPersonenGebjahr.AsString := '2001';
    DataModule2.tblPersonen.Post;
    Form1.BearbeitenFrame.dbeGebtag.OnExit(Form1.BearbeitenFrame.dbeGebtag);
    CheckEquals('Mo', Form1.BearbeitenFrame.lblWochentagGeburt.Caption,
      'UI-Wochentag wird aus dem Datenmodul angezeigt');
    Check(Form1.BearbeitenFrame.lblWochentagGeburt.Visible,
      'Wochentagslabel wird bei gueltigem Datum eingeblendet');
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenName.AsString := 'WirklichGeaendert';
    Form1.anzeigen;
    DataModule2.tblPersonen.CheckBrowseMode;
    Check(Pos('!Letzte Aenderung: ' + FormatDateTime('yyyy"-"mm"-"dd', Now),
      DataModule2.tblPersonenKommentar.AsString) > 0,
      'Echte Bearbeitung wird vor der Anzeige gespeichert');
  finally
    Ergebnis.Free;
    Log.Free;
    if LogDatei <> '' then DeleteFile(PChar(LogDatei));
    Modell.Free;
    Dokument.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestVerlobungAlsFamilienverbindung;
var
  Pfad: string;
  Gedcom: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Basis, VorherEhen, I: Integer;
  AlterMaster: TDataSource;
  AlterIndex: string;
  AdoptionsVerweise: AnsiString;

  procedure PruefeVerbindung(AVon, ANach: Integer; const AWert: string);
  begin
    Check(DataModule2.tblEhen.Locate('Nummer;Epnum',
      VarArrayOf([Basis + AVon, Basis + ANach]), []), 'Familienverbindung');
    CheckEquals(AWert, DataModule2.tblEhenVerbind.AsString);
  end;

  procedure PruefeExport(AVater, AMutter: Integer; AVerlobung: Boolean);
  var
    Paar: TGedcomExportPaar;
    Datei: TextFile;
    Zeilen: TStringList;
    ExportDokument: TGedcomDokument;
    ExportModell: TGedcomModell;
    Familie: TGedcomFamilie;
    Ortsliste: AnsiString;
    ExportPfad: string;
    J, Verlobungen: Integer;
  begin
    Check(DataModule2.tblPaare.Locate('Fv;Fm',
      VarArrayOf([string(Zahl6(Basis + AVater)),
        string(Zahl6(Basis + AMutter))]), []), 'Exportpaar vorhanden');
    Paar := DataModule2.LeseGedcomExportPaar;
    ExportPfad := TempDatenPfad + 'familienverlobung-export.ged';
    Ortsliste := '';
    AssignFile(Datei, ExportPfad);
    Rewrite(Datei);
    try
      WriteLn(Datei, '0 HEAD');
      WriteLn(Datei, '1 CHAR ANSI');
      SchreibeGedcomPaarFamilienkopf(Datei, Paar);
      SchreibeGedcomPaarEreignisse(DataModule2, Datei, Paar, Ortsliste, False);
      WriteLn(Datei, '0 TRLR');
    finally
      CloseFile(Datei);
    end;
    Zeilen := TStringList.Create;
    ExportDokument := TGedcomDokument.Create;
    ExportModell := nil;
    try
      Zeilen.LoadFromFile(ExportPfad);
      if AVerlobung then
      begin
        Check(Zeilen.IndexOf('1 ENGA') >= 0, 'Verlobung exportiert');
        Check(Zeilen.IndexOf('1 MARR') < 0, 'keine Heirat erfunden');
      end
      else
        Check(Zeilen.IndexOf('1 ENGA') < 0, 'keine Verlobung erfunden');
      ExportDokument.LadeDatei(ExportPfad);
      ExportModell := TGedcomModell.Create(ExportDokument);
      Familie := ExportModell.Familie('@F' + string(Paar.Nummer) + '@');
      Check(Familie <> nil, 'Exportfamilie lesbar');
      Verlobungen := 0;
      for J := 0 to Familie.Ereignisse.Count - 1 do
        if TGedcomEreignis(Familie.Ereignisse[J]).Tag = 'ENGA' then
          Inc(Verlobungen);
      if AVerlobung then CheckEquals(1, Verlobungen)
      else CheckEquals(0, Verlobungen);
    finally
      ExportModell.Free;
      ExportDokument.Free;
      Zeilen.Free;
      if FileExists(ExportPfad) then DeleteFile(PChar(ExportPfad));
    end;
  end;

begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'familienverlobung-test.ged';
  Gedcom := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  AlterMaster := DataModule2.tblEhen.MasterSource;
  AlterIndex := DataModule2.tblEhen.IndexName;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Eins /Test/'#13#10'1 SEX M'#13#10 +
      '0 @I2@ INDI'#13#10'1 NAME Zwei /Test/'#13#10'1 SEX F'#13#10 +
      '0 @I3@ INDI'#13#10'1 NAME Drei /Test/'#13#10'1 SEX M'#13#10 +
      '0 @I4@ INDI'#13#10'1 NAME Vier /Test/'#13#10'1 SEX F'#13#10 +
      '0 @I5@ INDI'#13#10'1 NAME Fuenf /Test/'#13#10'1 SEX F'#13#10 +
      '0 @I6@ INDI'#13#10'1 NAME Sechs /Test/'#13#10'1 SEX M'#13#10 +
      '0 @F1@ FAM'#13#10'1 HUSB @I1@'#13#10'1 WIFE @I2@'#13#10 +
      '1 ENGA'#13#10'2 DATE 12 MAY 1900'#13#10'2 PLAC Verlobungsort'#13#10 +
      '0 @F2@ FAM'#13#10'1 HUSB @I3@'#13#10'1 WIFE @I4@'#13#10 +
      '1 MARR'#13#10'2 TYPE CIVIL'#13#10'2 DATE 1902'#13#10 +
      '1 ENGA'#13#10'2 DATE 1901'#13#10 +
      '0 @F3@ FAM'#13#10'1 HUSB @I1@'#13#10'1 WIFE @I3@'#13#10 +
      '1 ENGA'#13#10'2 DATE 1903'#13#10 +
      '1 MARR'#13#10'2 TYPE CIVIL'#13#10'2 DATE 1904'#13#10 +
      '0 @F4@ FAM'#13#10'1 HUSB @I4@'#13#10'1 WIFE @UNBEKANNT@'#13#10 +
      '1 ENGA'#13#10'2 DATE 1910'#13#10 +
      '0 @F5@ FAM'#13#10'1 HUSB @I6@'#13#10'1 WIFE @I5@'#13#10 +
      '1 ENGA'#13#10'0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Last;
    Basis := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblEhen.MasterSource := nil;
    VorherEhen := DataModule2.tblEhen.RecordCount;
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    CheckEquals(VorherEhen + 8, DataModule2.tblEhen.RecordCount);
    PruefeVerbindung(1, 2, 'Verlobung');
    CheckEquals('', DataModule2.tblEhenSajahr.AsString,
      'Verlobungsdatum wird nicht als Heiratsdatum ausgegeben');
    PruefeVerbindung(2, 1, 'Verlobung');
    PruefeVerbindung(3, 4, 'Eheschliessung');
    PruefeVerbindung(4, 3, 'Eheschliessung');
    PruefeVerbindung(1, 3, 'Eheschliessung');
    PruefeVerbindung(3, 1, 'Eheschliessung');
    for I := 1 to 2 do
    begin
      Check(DataModule2.tblPersonen.FindKey([Basis + I]));
      Check(Pos('GEDCOM ENGA DATE 12 MAY 1900',
        DataModule2.tblPersonenKommentar.AsString) > 0, 'Verlobungsdatum erhalten');
      Check(Pos('GEDCOM ENGA PLAC Verlobungsort',
        DataModule2.tblPersonenKommentar.AsString) > 0, 'Verlobungsort erhalten');
    end;
    Check(DataModule2.tblPersonen.FindKey([Basis + 4]));
    Check(Pos('GEDCOM ENGA DATE 1910', DataModule2.tblPersonenKommentar.AsString) > 0,
      'Verlobungsdatum bei einzelnem Partner erhalten');
    PruefeVerbindung(3, 4, 'Eheschliessung');
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenVerbind.AsString := 'Verwandtschaft';
    DataModule2.tblEhen.Post;
    PruefeVerbindung(4, 3, 'Eheschliessung');
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenVerbind.AsString := 'Verwandtschaft';
    DataModule2.tblEhen.Post;
    DataModule2.tblEhen.MasterSource := AlterMaster;
    AdoptionsVerweise := '';
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    PruefeExport(1, 2, True);
    PruefeExport(6, 5, True);
    PruefeExport(3, 4, False);
  finally
    DataModule2.tblEhen.MasterSource := nil;
    DataModule2.tblEhen.IndexName := AlterIndex;
    DataModule2.tblEhen.MasterSource := AlterMaster;
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestFamilienwohnsitzOhneAufloesbarenPartner;
var
  Pfad: string;
  Gedcom: TStringList;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  Nummer, VorherEhen, I: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'familienwohnsitz-ohne-partner.ged';
  Gedcom := TStringList.Create;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
      '0 INDI'#13#10'1 NAME Anonym /Test/'#13#10 +
      '0 @F1@ FAM'#13#10'1 HUSB @UNBEKANNT@'#13#10 +
      '1 RESI'#13#10'2 ADDR Unbekanntweg 1'#13#10 +
      '1 ADDR Fremdweg 2'#13#10'0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Last;
    Nummer := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblEhen.MasterSource := nil;
    VorherEhen := DataModule2.tblEhen.RecordCount;
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    Ergebnis := ImportiereGedcomModell(Dokument, Modell);
    Check(Ergebnis.Hinweise >= 2, 'Nicht zugeordnete Angaben melden');
    CheckEquals(VorherEhen, DataModule2.tblEhen.RecordCount);
    for I := 1 to 2 do
    begin
      Check(DataModule2.tblPersonen.FindKey([Nummer + I]));
      Check(Pos('Unbekanntweg', DataModule2.tblPersonenKommentar.AsString) = 0);
      Check(Pos('Fremdweg', DataModule2.tblPersonenKommentar.AsString) = 0);
    end;
  finally
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    Gedcom.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestFehlerprotokollImAbbruchdialog;
var
  Pfad, LocalAppDataAlt: string;
  Text: TStringList;
  DialogAlt: TOpenDialog;
  DialogNeu: TTestOeffnenDialog;
  Antwort: TDialogAntwort;
  Vorher: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'kaputter-import.ged';
  Text := TStringList.Create;
  try
    Text.Text := '0 @I1@ INDI'#13#10#13#10'2 NAME Fehler'#13#10;
    Text.SaveToFile(Pfad);
    Vorher := DataModule2.tblPersonen.RecordCount;
    DialogAlt := Form3.dlgOeffnen;
    DialogNeu := TTestOeffnenDialog.Create(nil);
    DialogNeu.FileName := Pfad;
    Form3.dlgOeffnen := DialogNeu;
    LocalAppDataAlt := GetEnvironmentVariable('LOCALAPPDATA');
    SetEnvironmentVariable('LOCALAPPDATA', PChar(TempDatenPfad));
    GeoeffneteProtokolldatei := '';
    ProtokollJa := True;
    GedcomProtokollOeffner := TestProtokollOeffnen;
    Antwort := TDialogAntwort.Create;
    try
      Form3.gedein_5;
    finally
      Antwort.Terminate;
      Antwort.WaitFor;
      Antwort.Free;
      Form3.dlgOeffnen := DialogAlt;
      DialogNeu.Free;
      GedcomProtokollOeffner := nil;
      ProtokollJa := False;
      SetEnvironmentVariable('LOCALAPPDATA', PChar(LocalAppDataAlt));
    end;
    Check(FileExists(GeoeffneteProtokolldatei), 'Fehlerprotokoll oeffnen');
    Text.LoadFromFile(GeoeffneteProtokolldatei);
    Check(Pos('Zeile 3', Text.Text) > 0, 'Fehler mit echter Zeilennummer');
    Check(Pos('3: 2 NAME Fehler', Text.Text) > 0, 'Originalzeile im Fehlerprotokoll');
    CheckEquals(Vorher, DataModule2.tblPersonen.RecordCount);
  finally
    Text.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

procedure TGedcomImportTests.TestZWiederherstellungBewahrtAenderungszeiten;
var
  Quelle, Sicherung: TStringList;
  Pfad, Zeile, Kommentar: string;
  DialogAlt: TOpenDialog;
  DialogNeu: TTestOeffnenDialog;
  EhenMaster: TDataSource;
  I, P, Anfang, Ende: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'chan-wiederherstellung-test.hej';
  EhenMaster := DataModule2.tblEhen.MasterSource;
  Quelle := TStringList.Create;
  Sicherung := TStringList.Create;
  DialogNeu := TTestOeffnenDialog.Create(nil);
  DialogAlt := Form1.dlgWert12;
  try
    Quelle.LoadFromFile(FixturePfad + 'Test.hej');
    Zeile := Quelle[0];
    P := 0;
    Anfang := 0;
    Ende := 0;
    for I := 1 to Length(Zeile) do
      if Zeile[I] = #$0F then
      begin
        Inc(P);
        if P = 31 then Anfang := I;
        if P = 32 then
        begin
          Ende := I;
          Break;
        end;
      end;
    Check((Anfang > 0) and (Ende > Anfang), 'Sicherungsformat');
    Kommentar := #$10 + '!UID: sicherung-test' + #$10 +
      '!Letzte Aenderung: 2001-02-03 04:05:06' + #$10 + 'Text' + #$10;
    Zeile := Copy(Zeile, 1, Anfang) + Kommentar + Copy(Zeile, Ende, MaxInt);
    Sicherung.Add(Zeile);
    Sicherung.Add('2' + Copy(Zeile, 2, MaxInt));
    Zeile := StringReplace(Zeile, Kommentar,
      #$10 + '!UID: sicherung-ohne-zeit' + #$10 + 'Text' + #$10, []);
    Sicherung.Add('3' + Copy(Zeile, 2, MaxInt));
    Sicherung.Add('mrg');
    Sicherung.SaveToFile(Pfad);

    DataModule2.tblPersonen.CheckBrowseMode;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.DisableControls;
    try
      while DataModule2.tblPersonen.RecordCount > 1 do
      begin
        DataModule2.tblPersonen.Last;
        DataModule2.tblPersonen.Delete;
      end;
    finally
      DataModule2.tblPersonen.EnableControls;
    end;
    DataModule2.tblPersonen.First;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenKommentar.AsString := 'alter Kommentar';
    DataModule2.tblPersonen.Post;
    DialogNeu.FileName := Pfad;
    Form1.dlgWert12 := DialogNeu;
    Form1.SicherungsDateieinlesen1Click(nil);
    DataModule2.tblPersonen.CheckBrowseMode;
    for I := 1 to 2 do
    begin
      Check(DataModule2.tblPersonen.FindKey([I]));
      Check(Pos('!Letzte Aenderung: 2001-02-03 04:05:06',
        DataModule2.tblPersonenKommentar.AsString) > 0,
        'Sicherungszeit fuer Person ' + IntToStr(I));
      CheckEquals('sicherung-test', PersonenUID(DataModule2.tblPersonenKommentar.AsString));
    end;
    Check(DataModule2.tblPersonen.FindKey([3]));
    Check(not HatPersonenCHAN(DataModule2.tblPersonenKommentar.AsString),
      'Fehlende Sicherungszeit bleibt unveraendert');
    Check(not DataModule2.PersonenLadevorgangAktiv, 'Lademodus beendet');
    DataModule2.tblPersonen.IndexDefs.Update;
    Check(DataModule2.tblPersonen.IndexDefs.Find('vat') <> nil,
      'Sekundaerindex vat nach Wiederherstellung vorhanden');
    Check(DataModule2.tblPersonen.IndexDefs.Find('gebo') <> nil,
      'Sekundaerindex gebo nach Wiederherstellung vorhanden');
    DataModule2.tblEhen.IndexDefs.Update;
    Check(DataModule2.tblEhen.IndexDefs.Find('num') <> nil,
      'Sekundaerindex num nach Wiederherstellung vorhanden');
    Check(DataModule2.tblEhen.MasterSource = EhenMaster,
      'Detailverknuepfung nach Wiederherstellung wiederhergestellt');

    DataModule2.tblPersonen.DisableControls;
    try
      while DataModule2.tblPersonen.RecordCount > 1 do
      begin
        DataModule2.tblPersonen.Last;
        DataModule2.tblPersonen.Delete;
      end;
    finally
      DataModule2.tblPersonen.EnableControls;
    end;
    Sicherung.Clear;
    Sicherung.Add('1' + Copy(Quelle[1], 2, MaxInt));
    Sicherung.Add('mrg');
    Sicherung.SaveToFile(Pfad);
    Form1.SicherungsDateieinlesen1Click(nil);
    DataModule2.tblPersonen.CheckBrowseMode;
    Check(not HatPersonenCHAN(DataModule2.tblPersonenKommentar.AsString),
      'Alte Zeit darf bei leerem Sicherungskommentar nicht bleiben');
    Check(Pos('sicherung-test', DataModule2.tblPersonenKommentar.AsString) = 0,
      'Leerer Sicherungskommentar ersetzt den bisherigen Kommentar');
  finally
    Form1.dlgWert12 := DialogAlt;
    DialogNeu.Free;
    Quelle.Free;
    Sicherung.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;

{$IFDEF UNICODE}
procedure TGedcomImportTests.TestNichtDarstellbareZeichenBrechenVorAenderungenAb;
var
  Pfad, VorherName, VorherKommentar: string;
  Bytes: AnsiString;
  Stream: TFileStream;
  Dokument: TGedcomDokument;
  Modell: TGedcomModell;
  Ergebnis: TGedcomImportErgebnis;
  OriginalModul: TDataModule2;
  VorherPersonen, VorherEhen: Integer;
  Abgewiesen: Boolean;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'unicode-abbruch-test.ged';
  Bytes := AnsiString('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /');
  Bytes := Bytes + AnsiChar($F0) + AnsiChar($9F) + AnsiChar($98) +
    AnsiChar($80) + AnsiString('/'#13#10'0 TRLR'#13#10);
  Stream := TFileStream.Create(Pfad, fmCreate);
  try
    Stream.WriteBuffer(Bytes[1], Length(Bytes));
  finally
    Stream.Free;
  end;
  Dokument := TGedcomDokument.Create;
  Modell := nil;
  Ergebnis := nil;
  try
    Dokument.LadeDatei(Pfad);
    Modell := TGedcomModell.Create(Dokument);
    CheckEquals(#$D83D#$DE00, Modell.Person('@I1@').Name);
    VorherPersonen := DataModule2.tblPersonen.RecordCount;
    VorherEhen := DataModule2.tblEhen.RecordCount;
    VorherName := DataModule2.tblPersonenName.AsString;
    VorherKommentar := DataModule2.tblPersonenKommentar.AsString;
    Abgewiesen := False;
    OriginalModul := DataModule2;
    DataModule2 := nil;
    try
      try
        Ergebnis := ImportiereGedcomModell(Dokument, Modell);
      except
        on E: Exception do
          Abgewiesen := Pos('keine Daten importiert', E.Message) > 0;
      end;
    finally
      DataModule2 := OriginalModul;
    end;
    Check(Abgewiesen, 'Nicht speicherbare Unicode-Zeichen werden abgewiesen');
    CheckEquals(VorherPersonen, DataModule2.tblPersonen.RecordCount);
    CheckEquals(VorherEhen, DataModule2.tblEhen.RecordCount);
    CheckEquals(VorherName, DataModule2.tblPersonenName.AsString);
    CheckEquals(VorherKommentar, DataModule2.tblPersonenKommentar.AsString);
  finally
    Ergebnis.Free;
    Modell.Free;
    Dokument.Free;
    if FileExists(Pfad) then DeleteFile(PChar(Pfad));
  end;
end;
{$ENDIF}

procedure TGedcomImportTests.TestFamilieAnBestehendeDatenAnfuegen;
var
  DialogAlt: TOpenDialog;
  DialogNeu: TTestOeffnenDialog;
  Antwort: TDialogAntwort;
  Gedcom: TStringList;
  Vater, Mutter, Kind, AdoptivVater, AdoptivMutter, VorherEhen: Integer;
  KindNurCHIL: Integer;
  Pfad, Virtuell, Sichtbar: string;
  EhenMaster: TDataSource;
  LocalAppDataAlt: string;
  Protokoll: TStringList;
begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'import-test.ged';
  Gedcom := TStringList.Create;
  try
    Gedcom.Text := '0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
      '1 PLAC'#13#10'2 FORM Ort, Kreis, Bundesland, Staat'#13#10 +
      '0 @I1@ INDI'#13#10'1 NAME Vater /Importtest/'#13#10 +
      '2 NPFX Baron'#13#10'2 SPFX von'#13#10'2 NSFX Jr.'#13#10 +
      '2 NOTE Namensnotiz'#13#10'2 SOUR @S1@'#13#10'3 PAGE Namen-Seite'#13#10 +
      '1 NAME Vati /Importtest/'#13#10'1 ALIA @I2@'#13#10 +
      '1 AKA ' + StringOfChar('X', 70) + #13#10 +
      '1 ALIA @FEHLENDER_ALIAS@'#13#10 +
      '1 RELI evangelisch'#13#10'1 RELI Andere Religion'#13#10 +
      '1 ASSO @I2@'#13#10'2 RELA Patin'#13#10'2 NOTE Taufpatin'#13#10 +
      '1 ASSO @FEHLENDER_ASSO@'#13#10'2 RELA Zeuge'#13#10 +
      '1 FAMS @F1@'#13#10'1 SEX M'#13#10 +
      '1 NOTE !Ausgangstext'#13#10'2 CONT zweite Zeile'#13#10 +
      '1 NOTE @N1@'#13#10'1 NOTE @FEHLT@'#13#10 +
      '2 CONT Fortsetzung erhalten'#13#10 +
      '1 OCCU Schreiner'#13#10'2 NOTE Berufstext'#13#10 +
      '1 OCCU Werkzeugmacher'#13#10 +
      '1 DSCR Sommersprossen'#13#10'2 DATE 1958'#13#10 +
      '2 PLAC Berlin'#13#10'2 NOTE Beschreibungshinweis'#13#10 +
      '1 NATI Kanadier'#13#10'2 DATE 1967'#13#10 +
      '2 PLAC Ottawa'#13#10'2 NOTE Staatsbuergerschaft'#13#10 +
      '1 NCHI 3'#13#10'2 NOTE Kinderzahl aus Kirchenbuch'#13#10 +
      '1 NMR 1'#13#10'2 NOTE Erste Ehe'#13#10 +
      '1 EDUC Lehre'#13#10'2 DATE FROM 1958 TO 1961'#13#10 +
      '2 PLAC Berlin'#13#10'2 NOTE Firma Borsig'#13#10 +
      '2 SOUR @S1@'#13#10'3 PAGE Lehrstelle'#13#10 +
      '1 EDUC Studium'#13#10'2 DATE 1964'#13#10'2 NOTE Abschluss'#13#10 +
      '2 SOUR @S1@'#13#10'3 PAGE Studienabschluss'#13#10 +
      '1 CONF'#13#10'2 DATE 1947'#13#10'2 NOTE Kirchengemeinde'#13#10 +
      '1 ADDR Privatweg 4'#13#10'2 POST 99999'#13#10'2 CITY Privatort'#13#10 +
      '1 RESI'#13#10'2 PLAC PrivatortGed'#13#10'2 ADDR Eigenweg 5'#13#10 +
      '1 ORDN'#13#10'2 DATE 1950'#13#10'2 NOTE Zum Pfarrer'#13#10 +
      '1 NATU'#13#10'2 DATE FROM 1953 TO 1954'#13#10'2 NOTE Urkunde'#13#10 +
      '1 _UID uid-123'#13#10'1 UID uid-456'#13#10'1 REFN ABC123'#13#10 +
      '1 CHAN'#13#10'2 DATE 23 JUN 2012'#13#10'3 TIME 19:30:10'#13#10 +
      '1 TITL Sir'#13#10'2 DATE 1998'#13#10'1 TITL Baron'#13#10 +
      '1 PROP Gut Linden'#13#10'2 DATE 1900'#13#10'1 PROP Zweiter Besitz'#13#10 +
      '1 BIRT'#13#10'2 DATE AFT 1 JAN 1943'#13#10 +
      '2 PLAC TestdorfGed, Testkreis, Testland, Teststaat'#13#10 +
      '3 _LOC @P1@'#13#10'2 SOUR @S1@'#13#10'3 PAGE Blatt 12'#13#10 +
      '2 SOUR @FEHLENDE_QUELLE@'#13#10'3 PAGE Blatt 13'#13#10 +
      '2 SOUR @LANGQUELLE@'#13#10'3 PAGE Seite lang'#13#10 +
      '1 BIRT'#13#10'2 DATE 2 FEB 1944'#13#10'2 PLAC ZweiterGeburtsort'#13#10 +
      '1 BAPM'#13#10'2 DATE FROM 3 OCT 1990 TO 2000'#13#10 +
      '2 PLAC ErsterTaufort'#13#10 +
      '1 CHR'#13#10'2 DATE 5 MAY 2001'#13#10'2 PLAC ZweiterTaufort'#13#10 +
      '0 @I2@ INDI'#13#10'1 NAME Mutter /Importtest/'#13#10 +
      '1 FAMS @F1@'#13#10'1 SEX F'#13#10 +
      '1 CHAN'#13#10'2 DATE 2 JAN 1999'#13#10 +
      '1 REFN ABCDEFGHIJKLM'#13#10 +
      '1 PROP ' + StringOfChar('L', 75) + #13#10 +
      '1 DEAT verstorben'#13#10'2 DATE INT 24 OCT 1794 (3. Brumaire III)'#13#10 +
      '2 PLAC KonfliktdorfGed, Kreis, Land, Staat'#13#10 +
      '3 _GOV NEU'#13#10 +
      '1 CHR'#13#10'2 RELI evangelisch'#13#10 +
      '0 @I3@ INDI'#13#10'1 NAME Kind /Importtest/'#13#10 +
      '1 SEX U'#13#10'1 FAMC @F1@'#13#10'2 PEDI birth'#13#10 +
      '1 CHAN'#13#10'2 DATE'#13#10'3 TIME 08:04:03'#13#10 +
      '1 FAMC @F2@'#13#10'2 PEDI adopted'#13#10 +
      '1 ADOP'#13#10'2 FAMC @F2@'#13#10'3 ADOP HUSB'#13#10 +
      '1 ADOP'#13#10'2 FAMC @F3@'#13#10'3 ADOP WIFE'#13#10 +
      '1 BIRT'#13#10'2 DATE BEF 1900'#13#10 +
      '0 @I4@ INDI'#13#10'1 NAME Adoptivvater /Importtest/'#13#10 +
      '1 NAME Adoptivvater /Muster/'#13#10'2 TYPE married'#13#10 +
      '1 CHAN'#13#10'2 DATE'#13#10'3 TIME'#13#10 +
      '0 @I5@ INDI'#13#10'1 NAME Adoptivmutter /Importtest/'#13#10 +
      '0 @I6@ INDI'#13#10'1 NAME KindNurCHIL /Importtest/'#13#10 +
      '1 SEX U'#13#10 +
      '0 @F1@ FAM'#13#10'1 HUSB @I1@'#13#10'1 WIFE @I2@'#13#10 +
      '1 CHIL @I3@'#13#10 +
      '1 RESI'#13#10'2 DATE FROM 1990 TO 2000'#13#10 +
      '2 PLAC Berlin'#13#10'2 ADDR Musterweg 1'#13#10 +
      '3 ADR1 Musterweg 1'#13#10'3 POST 12345'#13#10'3 CITY Berlin'#13#10 +
      '2 NOTE Gemeinsam gewohnt'#13#10 +
      '2 SOUR @S1@'#13#10'3 PAGE Wohnregister'#13#10 +
      '1 RESI'#13#10'2 DATE FROM 1990 TO 2000'#13#10 +
      '2 PLAC Berlin'#13#10'2 ADDR Musterweg 1'#13#10 +
      '3 POST 12345'#13#10'3 CITY Berlin'#13#10 +
      '2 NOTE Gemeinsam gewohnt'#13#10 +
      '2 SOUR @S1@'#13#10'3 PAGE Wohnregister'#13#10 +
      '1 ADDR Privatweg 4'#13#10'2 POST 99999'#13#10'2 CITY Privatort'#13#10 +
      '1 ADDR Zweitweg 2'#13#10'2 CITY Bonn'#13#10 +
      '1 MARR'#13#10'2 DATE ABT 12 MAY 1968'#13#10'2 TYPE CIVIL'#13#10 +
      '2 SOUR @S1@'#13#10'3 PAGE Seite 9'#13#10 +
      '2 SOUR Heiratsurkunde'#13#10 +
      '2 NOTE Hochzeitstext'#13#10 +
      '1 NOTE Familientext'#13#10 +
      '1 DIV'#13#10'2 DATE BET APR 1900 AND MAR 1901'#13#10 +
      '0 @F2@ FAM'#13#10'1 HUSB @I4@'#13#10'1 WIFE @I2@'#13#10 +
      '0 @F3@ FAM'#13#10'1 HUSB @I4@'#13#10'1 WIFE @I5@'#13#10 +
      '1 CHIL @I3@'#13#10'1 CHIL @I6@'#13#10 +
      '0 @F4@ FAM'#13#10'1 HUSB @I5@'#13#10'1 WIFE @UNBEKANNT@'#13#10'1 MARR'#13#10 +
      '2 SOUR @S1@'#13#10'3 PAGE Einzelpartner'#13#10 +
      '2 PLAC EinzelortGed'#13#10 +
      '1 RESI'#13#10'2 DATE 1950'#13#10'2 ADDR Einzelweg 3'#13#10 +
      '0 @N1@ NOTE Gemeinsam'#13#10'1 CONC  Text'#13#10'1 CONT  Naechste'#13#10 +
      '0 @S1@ SOUR'#13#10'1 TITL Testquelle Gedcom'#13#10 +
      '0 @LANGQUELLE@ SOUR'#13#10'1 TITL ' + StringOfChar('Q', 90) + #13#10 +
      '0 @P1@ _LOC'#13#10'1 NAME TestdorfGed'#13#10'2 LANG German'#13#10 +
      '1 NAME Testdorf Englisch'#13#10'2 LANG English'#13#10'1 TYPE 39 Ort'#13#10 +
      '1 _LOC @P2@'#13#10'1 _POST 12345'#13#10'1 _GOV TEST123'#13#10 +
      '1 _MAIDENHEAD JO93FH'#13#10 +
      '1 MAP'#13#10'2 LATI N53.320000'#13#10'2 LONG E18.420000'#13#10 +
      '0 @P2@ _LOC'#13#10'1 NAME TestkreisGed'#13#10'2 LANG German'#13#10 +
      '1 NAME Sample county'#13#10'2 LANG English'#13#10'1 TYPE 36 Landkreis'#13#10 +
      '0 TRLR'#13#10;
    Gedcom.SaveToFile(Pfad);
  finally
    Gedcom.Free;
  end;

  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.IndexName := 'ort_';
  Check(not DataModule2.tblOrte.FindKey(['KonfliktdorfGed']));
  DataModule2.tblOrte.Append;
  DataModule2.tblOrteOrt.AsString := 'KonfliktdorfGed';
  DataModule2.tblOrteGov.AsString := 'ALT';
  DataModule2.tblOrte.Post;
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  Check(not DataModule2.tblGedcomQuellenTitel.FindKey(['Testquelle Gedcom']));
  DataModule2.tblGedcomQuellenTitel.Append;
  DataModule2.tblGedcomQuellenTitelTitel.AsString := 'Testquelle Gedcom';
  DataModule2.tblGedcomQuellenTitelAbk.AsString := 'bestehend';
  DataModule2.tblGedcomQuellenTitel.Post;
  DataModule2.tblPersonen.CheckBrowseMode;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.Last;
  Vater := DataModule2.tblPersonenNummer.AsInteger + 1;
  Mutter := Vater + 1;
  Kind := Vater + 2;
  AdoptivVater := Vater + 3;
  AdoptivMutter := Vater + 4;
  KindNurCHIL := Vater + 5;
  DataModule2.tblEhen.CheckBrowseMode;
  DataModule2.tblEhen.MasterSource := nil;
  VorherEhen := DataModule2.tblEhen.RecordCount;
  EhenMaster := DataModule2.dscPersonen;
  DataModule2.tblEhen.IndexName := 'num';
  DataModule2.tblEhen.MasterSource := EhenMaster;
  DialogAlt := Form3.dlgOeffnen;
  DialogNeu := TTestOeffnenDialog.Create(nil);
  DialogNeu.FileName := Pfad;
  Form3.dlgOeffnen := DialogNeu;
  ProtokollDialogGesehen := 0;
  ProtokollStandardNein := 0;
  ProtokollJa := True;
  GeoeffneteProtokolldatei := '';
  GedcomProtokollOeffner := TestProtokollOeffnen;
  LocalAppDataAlt := GetEnvironmentVariable('LOCALAPPDATA');
  SetEnvironmentVariable('LOCALAPPDATA', PChar(TempDatenPfad));
  Antwort := TDialogAntwort.Create;
  try
    Form3.gedein_5;
  finally
    Antwort.Terminate;
    Antwort.WaitFor;
    Antwort.Free;
    Form3.dlgOeffnen := DialogAlt;
    DialogNeu.Free;
    GedcomProtokollOeffner := nil;
    ProtokollJa := False;
    SetEnvironmentVariable('LOCALAPPDATA', PChar(LocalAppDataAlt));
    DeleteFile(Pfad);
  end;

  CheckEquals(1, ProtokollDialogGesehen, 'Zusammenfassung bietet Protokoll an');
  CheckEquals(1, ProtokollStandardNein, 'Editor oeffnet nur nach Zustimmung');
  Check(FileExists(GeoeffneteProtokolldatei),
    'Ja muss die geschriebene Protokolldatei zum Oeffnen uebergeben');
  Protokoll := TStringList.Create;
  try
    Protokoll.LoadFromFile(GeoeffneteProtokolldatei);
    Check(Pos('Erste nichtleere Angabe bleibt im Personenfeld',
      Protokoll.Text) > 0, 'Konkurrierende Ereignisse werden protokolliert');
    Check(Pos('keine Datenbankbeziehung', Protokoll.Text) > 0,
      'ASSO-Eintrag weist auf die nicht angelegte Datenbankbeziehung hin');
    Check(Pos('Personenverweis nicht aufloesbar', Protokoll.Text) > 0,
      'Nicht aufloesbare ASSO-Verweise werden protokolliert');
  finally
    Protokoll.Free;
  end;
  Check(DataModule2.tblEhen.MasterSource = EhenMaster,
    'Ehe-Master muss nach dem Import wiederhergestellt werden');
  Check(DataModule2.tblPersonen.FindKey([Vater]));
  CheckEquals(1, DataModule2.tblEhen.RecordCount, 'Nur Ehen des Vaters');
  CheckEquals(Mutter, DataModule2.tblEhenEpnum.AsInteger);
  CheckEquals('ABC123', DataModule2.tblPersonenIDNR.AsString);
  CheckEquals('m', DataModule2.tblPersonenGeschlecht.AsString);
  CheckEquals('Gut Linden', DataModule2.tblPersonenHausname.AsString);
  CheckEquals('Schreiner', DataModule2.tblPersonenBeruf.AsString);
  CheckEquals('Vati Importtest; Mutter Importtest', DataModule2.tblPersonenNamex.AsString);
  Check(Pos('GEDCOM NAME/NPFX: Baron'#13#10'  NAME: Vater /Importtest/',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('GEDCOM NAME/SPFX: von', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('GEDCOM NAME/NSFX: Jr.', DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('ev', DataModule2.tblPersonenReligion.AsString);
  CheckEquals('Testquelle Gedcom', DataModule2.tblPersonenQuelleg.AsString);
  CheckEquals('TestdorfGed', DataModule2.tblPersonenGebort.AsString);
  CheckEquals('na', DataModule2.tblPersonenGebtag.AsString);
  CheckEquals('01', DataModule2.tblPersonenGebmonat.AsString);
  CheckEquals('1943', DataModule2.tblPersonenGebjahr.AsString);
  Check(Pos('ZweiterGeburtsort',
    DataModule2.tblPersonenKommentar.AsString) > 0,
    'Weiterer Geburtsort wird trotz Feldvorrang erhalten');
  Check(Pos('GEDCOM RELI: Andere Religion', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('GEDCOM ASSO: Mutter Importtest'#13#10 +
    '  RELA: Patin'#13#10'  NOTE: Taufpatin', SichtbarerKommentar(
    DataModule2.tblPersonenKommentar.AsString)) > 0,
    'ASSO-Person, Beziehung und Notiz bleiben sichtbar');
  Check(Pos('GEDCOM ASSO:'#13#10'  RELA: Zeuge',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'Nicht aufloesbare ASSO-Referenz wird nicht in den Kommentar kopiert');
  Check(Pos('@FEHLENDER_ALIAS@', DataModule2.tblPersonenKommentar.AsString) = 0);
  Check(Pos('GEDCOM weiterer Name: ' + StringOfChar('X', 70),
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('Fundstelle: Blatt 12', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('Quelle: Titel unbekannt, Fundstelle: Blatt 13',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos(StringOfChar('Q', 90), DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('PAGE Seite 9', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('SOUR Heiratsurkunde', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(DataModule2.tblOrte.FindKey(['TestdorfGed']));
  CheckEquals('12345', DataModule2.tblOrtePLZ.AsString);
  CheckEquals('TEST123', DataModule2.tblOrteGov.AsString);
  CheckEquals('N53.320000', DataModule2.tblOrteBg.AsString);
  CheckEquals('E18.420000', DataModule2.tblOrteLg.AsString);
  CheckEquals('JO93FH', DataModule2.tblOrteMaid.AsString);
  CheckEquals('Testkreis', DataModule2.tblOrteLkr.AsString);
  CheckEquals('Testland', DataModule2.tblOrteBland.AsString);
  CheckEquals('Teststaat', DataModule2.tblOrteLand.AsString);
  Check(DataModule2.tblGedcomQuellenTitel.FindKey(['Testquelle Gedcom']));
  CheckEquals('bestehend', DataModule2.tblGedcomQuellenTitelAbk.AsString);
  TrenneKommentar(DataModule2.tblPersonenKommentar.AsString, Virtuell, Sichtbar);
  Check(Pos('!Ausgangstext'#13#10'zweite Zeile', Sichtbar) > 0);
  Check(Pos('Gemeinsam Text'#13#10' Naechste', Sichtbar) > 0);
  Check(Pos('Fortsetzung erhalten', Sichtbar) > 0);
  Check(Pos('Beruf:'#13#10'Schreiner, Berufstext'#13#10'Werkzeugmacher',
    Sichtbar) > 0);
  Check(Pos('Beschreibung:'#13#10 +
    '1958 Sommersprossen; Ort: Berlin, Beschreibungshinweis',
    Sichtbar) > 0, 'DSCR mit Datum, Ort und Notiz bleibt erhalten');
  Check(Pos('Nationalit'#228't:'#13#10 +
    '1967 Kanadier; Ort: Ottawa, Staatsbuergerschaft',
    Sichtbar) > 0, 'NATI mit Datum, Ort und Notiz bleibt erhalten');
  Check(Pos('GEDCOM NCHI: 3'#13#10'  NOTE: Kinderzahl aus Kirchenbuch',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0);
  Check(Pos('GEDCOM NMR: 1'#13#10'  NOTE: Erste Ehe',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0);
  Check(Pos('Ausbildung:'#13#10 +
    'von 1958 bis 1961 Lehre; Ort: Berlin, Firma Borsig, ' +
    'Quelle: Testquelle Gedcom, Fundstelle: Lehrstelle'#13#10 +
    '1964 Studium, Abschluss, Quelle: Testquelle Gedcom, Fundstelle: Studienabschluss',
    Sichtbar) > 0);
  Check(Pos('Konfirmation:'#13#10'1947, Kirchengemeinde', Sichtbar) > 0);
  Check(Pos('Ordination:'#13#10'1950, Zum Pfarrer', Sichtbar) > 0);
  Check(Pos('Einb' + #252 + 'rgerung:'#13#10'von 1953 bis 1954, Urkunde',
    Sichtbar) > 0);
  Check(Pos('GEDCOM Familie', Sichtbar) = 0);
  Check(Pos('Namensnotiz', Sichtbar) = 0);
  Check(Pos('Namen-Seite', Sichtbar) = 0);
  Check(Pos('!GEDCOM NAME NOTE:'#13#10'!Namensnotiz', Virtuell) > 0);
  Check(Pos('Namen-Seite', Virtuell) > 0);
  Check(Pos('!GEDCOM Familie MARR NOTE:'#13#10'!Hochzeitstext', Virtuell) > 0);
  Check(Pos('!GEDCOM Familie NOTE:'#13#10'!Familientext', Virtuell) > 0);
  Check(Pos('PAGE Seite 9', Sichtbar) = 0);
  Check(Pos('PLAC TestdorfGed', Sichtbar) = 0);
  Check(Pos('PLAC TestdorfGed, Testkreis, Testland, Teststaat', Virtuell) > 0);
  CheckEquals(0, Pos('@', DataModule2.tblPersonenKommentar.AsString),
    'Keine GEDCOM-internen Verweise im Kommentar');
  Check(Pos('NAME: TestdorfGed', DataModule2.tblPersonenKommentar.AsString) = 0);
  Check(Pos('GEDCOM Ortsnamen:', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('Testdorf Englisch', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('36 Landkreis / English: Sample county',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('!UID: uid-123', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('!UID: uid-456', DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('PrivatortGed', DataModule2.tblPersonenLebensort.AsString,
    'Persoenlicher Wohnort bleibt erhalten');
  Check(Pos('Adresse:'#13#10'Privatweg 4, 99999 Privatort', Sichtbar) > 0,
    'Persoenliche Adresse wird uebernommen');
  Check(Pos('Wohnort:'#13#10'Adresse: Eigenweg 5', Sichtbar) > 0,
    'Persoenliche Wohnsitzadresse wird uebernommen');
  Check(Pos('Privatweg 4', Sichtbar) < Pos('Wohnort (Familie):', Sichtbar),
    'Persoenliche Adresse steht vor Familienadressen');
  Check(Pos('Privatweg 4', Copy(Sichtbar, Pos('Privatweg 4', Sichtbar) + 1,
    MaxInt)) = 0, 'Identische Familienadresse wird nicht doppelt uebernommen');
  Check(Pos('Wohnort (Familie):'#13#10 +
    'von 1990 bis 2000; Ort: Berlin; Adresse: Musterweg 1, 12345 Berlin; ' +
    'Gemeinsam gewohnt; Quelle: Testquelle Gedcom, Fundstelle: Wohnregister',
    Sichtbar) > 0, 'Familienwohnsitz mit Zeitraum, Adresse und Quelle');
  Check(Pos('Adresse: Zweitweg 2, Bonn', Sichtbar) > 0,
    'Direkte Familienadresse');
  Check(Pos('Musterweg 1', Copy(Sichtbar, Pos('Musterweg 1', Sichtbar) + 1,
    MaxInt)) = 0, 'Gleicher Familienwohnsitz nur einmal');
  Check(Pos('!Letzte Aenderung: 23 JUN 2012 19:30:10'#13#10 +
    '!  DATE: 23 JUN 2012'#13#10'!    TIME: 19:30:10',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('!Titel: Sir'#13#10'!  DATE: 1998',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('!Titel: Baron', DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('Sir; Baron', TitelFuerBearbeitung(DataModule2.tblPersonenKommentar.AsString));
  Check(Pos('GEDCOM PROP: Gut Linden'#13#10'  DATE: 1900',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('GEDCOM PROP: Zweiter Besitz', DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('na', DataModule2.tblPersonenGebtag.AsString);
  CheckEquals('01', DataModule2.tblPersonenGebmonat.AsString);
  CheckEquals('1943', DataModule2.tblPersonenGebjahr.AsString);
  Check(Pos('Geburt:'#13#10'Datum: AFT 1 JAN 1943',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('ab', DataModule2.tblPersonenTauftag.AsString);
  CheckEquals('10', DataModule2.tblPersonenTaufmonat.AsString);
  CheckEquals('1990', DataModule2.tblPersonenTaufjahr.AsString);
  CheckEquals('ErsterTaufort', DataModule2.tblPersonenTaufort.AsString,
    'Erstes Taufereignis belegt das gemeinsame Zielfeld');
  Check(Pos('Taufe:'#13#10'Datum: FROM 3 OCT 1990 TO 2000',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('5 MAY 2001', DataModule2.tblPersonenKommentar.AsString) > 0,
    'Datum des zweiten Tauftags bleibt im Kommentar erhalten');
  Check(Pos('ZweiterTaufort', DataModule2.tblPersonenKommentar.AsString) > 0,
    'Ort des zweiten Tauftags bleibt im Kommentar erhalten');
  CheckEquals('ErsterTaufort', DataModule2.tblPersonenTaufort.AsString,
    'Erstes Taufereignis belegt das gemeinsame Zielfeld');
  Check(Pos('5 MAY 2001', DataModule2.tblPersonenKommentar.AsString) > 0,
    'Datum des zweiten Tauftags bleibt im Kommentar erhalten');
  Check(Pos('ZweiterTaufort', DataModule2.tblPersonenKommentar.AsString) > 0,
    'Ort des zweiten Tauftags bleibt im Kommentar erhalten');
  Check(Pos('MARR TYPE CIVIL DATE ABT 12 MAY 1968',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('DIV DATE BET APR 1900 AND MAR 1901',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(DataModule2.tblPersonen.FindKey([Mutter]));
  Check(Pos('Adresse: Musterweg 1, 12345 Berlin',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'Familienwohnsitz auch beim zweiten Partner');
  Check(Pos('Adresse: Zweitweg 2, Bonn',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0);
  Check(Pos('Adresse: Privatweg 4, 99999 Privatort',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'Familienadresse gilt weiterhin fuer den anderen Partner');
  Check(Pos('!Letzte Aenderung: 2 JAN 1999'#13#10,
    DataModule2.tblPersonenKommentar.AsString) > 0, 'Datum ohne Uhrzeit');
  CheckEquals('w', DataModule2.tblPersonenGeschlecht.AsString);
  CheckEquals('', DataModule2.tblPersonenReligion.AsString);
  Check(Pos('Taufe:'#13#10'Bekenntnis: evangelisch',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('', DataModule2.tblPersonenStort.AsString);
  Check(Pos('KonfliktdorfGed', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(DataModule2.tblOrte.FindKey(['KonfliktdorfGed']));
  CheckEquals('ALT', DataModule2.tblOrteGov.AsString);
  TrenneKommentar(DataModule2.tblPersonenKommentar.AsString, Virtuell, Sichtbar);
  Check(Pos('GEDCOM Familie', Sichtbar) = 0);
  Check(Pos('!GEDCOM Familie NOTE:'#13#10'!Familientext', Virtuell) > 0);
  Check(Pos('!GEDCOM Familie MARR NOTE:'#13#10'!Hochzeitstext', Virtuell) > 0);
  CheckEquals('ABCDEFGHIJ', DataModule2.tblPersonenIDNR.AsString);
  Check(Pos('GEDCOM REFN: ABCDEFGHIJKLM', DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals(StringOfChar('L', 70), DataModule2.tblPersonenHausname.AsString);
  Check(Pos('GEDCOM PROP: ' + StringOfChar('L', 75),
    DataModule2.tblPersonenKommentar.AsString) > 0);
  CheckEquals('', DataModule2.tblPersonenSttag.AsString);
  CheckEquals('', DataModule2.tblPersonenStmonat.AsString);
  CheckEquals('', DataModule2.tblPersonenStjahr.AsString);
  Check(Pos('Tod:'#13#10'verstorben; Datum: INT 24 OCT 1794 (3. Brumaire III)',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('MARR TYPE CIVIL DATE ABT 12 MAY 1968',
    DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(DataModule2.tblPersonen.FindKey([Kind]));
  Check(Pos('Musterweg 1', SichtbarerKommentar(
    DataModule2.tblPersonenKommentar.AsString)) = 0,
    'Familienwohnsitz wird nicht automatisch Kindern zugeordnet');
  Check(Pos('!Letzte Aenderung: 08:04:03'#13#10,
    DataModule2.tblPersonenKommentar.AsString) > 0, 'Uhrzeit ohne Datum');
  CheckEquals(0, DataModule2.tblEhen.RecordCount, 'Kind hat keine Ehen');
  CheckEquals('x', DataModule2.tblPersonenGeschlecht.AsString);
  CheckEquals('vo', DataModule2.tblPersonenGebtag.AsString);
  CheckEquals('1900', DataModule2.tblPersonenGebjahr.AsString);
  CheckEquals(Vater, DataModule2.tblPersonenVater.AsInteger);
  CheckEquals(Mutter, DataModule2.tblPersonenMutter.AsInteger);
  CheckEquals('VM', DataModule2.tblPersonenKistat.AsString);
  DataModule2.tblAdoptionen.First;
  while not DataModule2.tblAdoptionen.Eof and
    (DataModule2.tblAdoptionenNummer.AsInteger <> Kind) do
    DataModule2.tblAdoptionen.Next;
  Check(not DataModule2.tblAdoptionen.Eof, 'Adoptiveltern fehlen');
  CheckEquals(AdoptivVater, DataModule2.tblAdoptionenAv.AsInteger);
  CheckEquals(AdoptivMutter, DataModule2.tblAdoptionenAm.AsInteger);
  Check(DataModule2.tblPersonen.FindKey([AdoptivVater]));
  CheckEquals('Importtest', DataModule2.tblPersonenName.AsString);
  CheckEquals('verh. Muster', DataModule2.tblPersonenNamex.AsString,
    'Typisierter verheirateter Name wird in Namex uebernommen');
  Check(Pos('!Letzte Aenderung: ' + FormatDateTime('yyyy"-"mm"-"dd', Now),
    DataModule2.tblPersonenKommentar.AsString) > 0, 'Leerer CHAN');
  Check(DataModule2.tblPersonen.FindKey([AdoptivMutter]));
  Check(Pos('1950; Adresse: Einzelweg 3', SichtbarerKommentar(
    DataModule2.tblPersonenKommentar.AsString)) > 0,
    'Familienwohnsitz bei nur einem aufloesbaren Partner');
  Check(Pos('!Letzte Aenderung: ' + FormatDateTime('yyyy"-"mm"-"dd', Now),
    DataModule2.tblPersonenKommentar.AsString) > 0, 'Fehlender CHAN');
  Check(Pos('Familie:', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('PAGE Einzelpartner', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(Pos('MARR PLAC EinzelortGed', DataModule2.tblPersonenKommentar.AsString) > 0);
  Check(DataModule2.tblPersonen.FindKey([KindNurCHIL]));
  CheckEquals(AdoptivVater, DataModule2.tblPersonenVater.AsInteger,
    'CHIL ordnet den Vater ohne FAMC zu');
  CheckEquals(AdoptivMutter, DataModule2.tblPersonenMutter.AsInteger,
    'CHIL ordnet die Mutter ohne FAMC zu');
  DataModule2.tblEhen.MasterSource := nil;
  CheckEquals(VorherEhen + 6, DataModule2.tblEhen.RecordCount);
  Check(DataModule2.tblEhen.Locate('Nummer;Epnum', VarArrayOf([Vater, Mutter]), []));
  CheckEquals('um', DataModule2.tblEhenSatag.AsString);
  CheckEquals('05', DataModule2.tblEhenSamonat.AsString);
  CheckEquals('1968', DataModule2.tblEhenSajahr.AsString);
  CheckEquals('Testquelle Gedcom', DataModule2.tblEhenSaqu.AsString);
  CheckEquals('na', DataModule2.tblEhenSchtag.AsString);
  CheckEquals('04', DataModule2.tblEhenSchmonat.AsString);
  CheckEquals('1900', DataModule2.tblEhenSchjahr.AsString);
  Check(DataModule2.tblEhen.Locate('Nummer;Epnum', VarArrayOf([Mutter, Vater]), []));
  CheckEquals('na', DataModule2.tblEhenSchtag.AsString);
  CheckEquals('1900', DataModule2.tblEhenSchjahr.AsString);
  Check(not FileExists(TempDatenPfad + 'fsc.DB'));
end;

procedure TGedcomMusterTests.TestMusterImport;
  function FindeAdoption(ANummer, AVater, AMutter: Integer): Boolean;
  begin
    Result := False;
    DataModule2.tblAdoptionen.First;
    while not DataModule2.tblAdoptionen.Eof do
    begin
      if (DataModule2.tblAdoptionenNummer.AsInteger = ANummer) and
        (DataModule2.tblAdoptionenAv.AsInteger = AVater) and
        (DataModule2.tblAdoptionenAm.AsInteger = AMutter) then
      begin
        Result := True;
        Exit;
      end;
      DataModule2.tblAdoptionen.Next;
    end;
  end;
var
  DialogAlt: TOpenDialog;
  DialogNeu: TTestOeffnenDialog;
  Antwort: TDialogAntwort;
  Pfad, Virtuell, Sichtbar: string;
  Basis, VorherPersonen, VorherAdoptionen, I: Integer;
begin
  CheckEquals('', SetupFehler);
  Pfad := GetEnvironmentVariable('AHN_GEDCOM_MUSTER');
  Check(FileExists(Pfad), 'Musterdatei fehlt: ' + Pfad);
  DataModule2.tblPersonen.CheckBrowseMode;
  DataModule2.tblPersonen.IndexName := '';
  VorherPersonen := DataModule2.tblPersonen.RecordCount;
  DataModule2.tblPersonen.Last;
  Basis := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblAdoptionen.Open;
  VorherAdoptionen := DataModule2.tblAdoptionen.RecordCount;
  DialogAlt := Form3.dlgOeffnen;
  DialogNeu := TTestOeffnenDialog.Create(nil);
  DialogNeu.FileName := Pfad;
  Form3.dlgOeffnen := DialogNeu;
  BDEVerlustBestaetigen := True;
  BDEVerlustDialogGesehen := 0;
  Antwort := TDialogAntwort.Create;
  try
    Form3.gedein_5;
  finally
    Antwort.Terminate;
    Antwort.WaitFor;
    Antwort.Free;
    BDEVerlustBestaetigen := False;
    Form3.dlgOeffnen := DialogAlt;
    DialogNeu.Free;
  end;
  CheckEquals(1, BDEVerlustDialogGesehen,
    'Musterdatei verlangt eine Bestaetigung fuer nicht darstellbare ANSI-Zeichen');

  CheckEquals(VorherPersonen + 37, DataModule2.tblPersonen.RecordCount);
  Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
  CheckEquals('Mustermann', DataModule2.tblPersonenName.AsString);
  CheckEquals('Max', DataModule2.tblPersonenRufname.AsString, 'I1 Rufname');
  CheckEquals('1', DataModule2.tblPersonenIDNR.AsString, 'I1 REFN');
  Check(Pos('Ausgangsperson'#13#10'- 2 Vornamen',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I1 mehrzeilige Notiz');
  Check(Pos('GEDCOM Familie ENGA NOTE:',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I1 Familienereignis');
  TrenneKommentar(DataModule2.tblPersonenKommentar.AsString, Virtuell, Sichtbar);
  Check(Pos('Ausgangsperson', Sichtbar) = 1, 'Personennotiz zuerst');
  Check(Pos('Ausbildung:'#13#10 +
    'von April 1958 bis M' + #228 + 'rz 1961 Werkzeugschlosser Lehre; ' +
    'Ort: Berlin (West), , , Deutschland, bei Firma Borsig AG'#13#10 +
    'zwischen April 1961 und M' + #228 + 'rz 1964 Studium Maschinenbau Ingenieur, ' +
    'Abschlu' + #223 + ' Dipl-Ing.', Sichtbar) > 0, 'Ausbildungen zusammengefasst');
  Check(Pos('GEDCOM EDUC', Sichtbar) = 0, 'Keine zerstreuten GEDCOM-Abschnitte');
  Check(Pos('Familie:', Sichtbar) = 0, 'Keine Familienangaben im Personentext');
  Check(Pos('GEDCOM BIRT PLAC', Sichtbar) = 0, 'Geburtsort ist im Fachfeld');
  Check(Pos('NAME: Brosowo', DataModule2.tblPersonenKommentar.AsString) = 0,
    'Keine aufgeloeste Ortshierarchie im Kommentar');
  Check(Pos('PLAC Brosowo, Kulm', Virtuell) > 0, 'Ortsangabe bleibt erhalten');
  Check(Pos('GEDCOM Ortsnamen:', DataModule2.tblPersonenKommentar.AsString) > 0,
    'Namen aus referenzierten Ortsdatensaetzen bleiben erhalten');
  Check(Pos('Brzozowo', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I1 alternativer Ortsname');
  Check(Pos('Culm', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I1 alternativer Landkreisname');
  CheckEquals(0, Pos('@', DataModule2.tblPersonenKommentar.AsString),
    'I1 ohne interne GEDCOM-Verweise');
  Check(Pos('!UID: 0FC74315CB834E209FFA96CBE1F8D09F2C99',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I1 UID');
  CheckEquals('m', DataModule2.tblPersonenGeschlecht.AsString);
  CheckEquals('ev', DataModule2.tblPersonenReligion.AsString, 'I1 RELI');
  CheckEquals('Brosowo', DataModule2.tblPersonenGebort.AsString, 'I1 Geburtsort');
  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.IndexName := 'ort_';
  Check(DataModule2.tblOrte.FindKey(['Brosowo']), 'I1 Ortsdatensatz');
  CheckEquals('BROOWOJO93FH', DataModule2.tblOrteGov.AsString);
  CheckEquals('PL-86-200', DataModule2.tblOrtePLZ.AsString);
  CheckEquals('JO93FH', DataModule2.tblOrteMaid.AsString);
  CheckEquals('Kulm', DataModule2.tblOrteLkr.AsString);
  CheckEquals('Bromberg', DataModule2.tblOrteRegBez.AsString);
  CheckEquals(Basis + 12, DataModule2.tblPersonenVater.AsInteger, 'I1 Vater');
  CheckEquals(Basis + 13, DataModule2.tblPersonenMutter.AsInteger, 'I1 Mutter');
  Check(DataModule2.tblPersonen.FindKey([Basis + 3]));
  CheckEquals('Leon', DataModule2.tblPersonenVornamen.AsString);
  CheckEquals('2003', DataModule2.tblPersonenGebjahr.AsString);
  CheckEquals('M' + #252 + 'nchen', DataModule2.tblPersonenGebort.AsString);
  CheckEquals(Basis + 11, DataModule2.tblPersonenVater.AsInteger, 'I3 Vater');
  CheckEquals(Basis + 15, DataModule2.tblPersonenMutter.AsInteger, 'I3 Mutter');
  Check(DataModule2.tblPersonen.FindKey([Basis + 6]));
  CheckEquals(Basis + 18, DataModule2.tblPersonenVater.AsInteger, 'I6 leiblicher Vater');
  CheckEquals(Basis + 17, DataModule2.tblPersonenMutter.AsInteger, 'I6 leibliche Mutter');
  CheckEquals('VM', DataModule2.tblPersonenKistat.AsString, 'I6 Adoption');
  CheckEquals('2.1.1', DataModule2.tblPersonenIDNR.AsString, 'I6 REFN');
  Check(DataModule2.tblPersonen.FindKey([Basis + 5]));
  Check(Pos('!Titel: Dr.', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I5 Titel');
  CheckEquals('Dr.', TitelFuerBearbeitung(DataModule2.tblPersonenKommentar.AsString),
    'I5 Titel ohne UID');
  Check(Pos('Prior der Abtei', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I5 referenzierte Notiz');
  Check(DataModule2.tblPersonen.FindKey([Basis + 10]));
  Form1.anzeigen;
  DataModule2.tblPersonen.CheckBrowseMode;
  Check(Pos('!Letzte Aenderung: 23 JUN 2012 19:30:10'#13#10 +
    '!  DATE: 23 JUN 2012'#13#10'!    TIME: 19:30:10',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I10 CHAN');
  Check(DataModule2.tblPersonen.FindKey([Basis + 9]));
  CheckEquals('Hans Musterman; Charles Sample', DataModule2.tblPersonenNamex.AsString,
    'I9 alternative Namen');
  Check(Pos('PAGE S. 65', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I9 Quellenfundstelle');
  Check(DataModule2.tblPersonen.FindKey([Basis + 12]));
  CheckEquals('vermisst', DataModule2.tblPersonenTodesurs.AsString, 'I12 Todesursache');
  CheckEquals('na', DataModule2.tblPersonenSttag.AsString, 'I12 AFT');
  CheckEquals('01', DataModule2.tblPersonenStmonat.AsString, 'I12 Monat');
  CheckEquals('1943', DataModule2.tblPersonenStjahr.AsString, 'I12 Jahr');
  Check(Pos('Tod:'#13#10'Datum: AFT 1 JAN 1943',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I12 Originaldatum');
  Check(DataModule2.tblPersonen.FindKey([Basis + 13]));
  Check(Pos('GEDCOM NAME/SPFX: von',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I13 Namenspraefix');
  Check(DataModule2.tblPersonen.FindKey([Basis + 17]));
  CheckEquals('Brustkrebs', DataModule2.tblPersonenTodesurs.AsString, 'I17 Todesursache');
  Check(DataModule2.tblPersonen.FindKey([Basis + 18]));
  CheckEquals('17', DataModule2.tblPersonenGebtag.AsString, 'I18 erster Geburtstag');
  CheckEquals('11', DataModule2.tblPersonenGebmonat.AsString, 'I18 Geburtsmonat');
  CheckEquals('1936', DataModule2.tblPersonenGebjahr.AsString, 'I18 Geburtsjahr');
  Check(Pos('18 NOV 1936',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'I18 alternative Geburt bleibt im Kommentar');
  Check(DataModule2.tblPersonen.FindKey([Basis + 21]));
  CheckEquals('Freddy', DataModule2.tblPersonenNamex.AsString, 'I21 Spitzname');
  Check(DataModule2.tblPersonen.FindKey([Basis + 22]));
  CheckEquals('Herzversagen', DataModule2.tblPersonenTodesurs.AsString, 'I22 Todesursache');
  Check(Pos('GEDCOM NAME/NSFX: Junior',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I22 Namenssuffix');
  Check(Pos('GEDCOM ASSO: Max Herbert Mustermann'#13#10'  RELA: Godparent',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I22 ASSO-Bezugsperson');
  Check(Pos('Beschreibung:'#13#10 +
    '1. M' + #228 + 'rz 1960 blonde Haare, blaue Augen, Gr' + #246 +
    #223 + 'e 1,85 m; Ort: Sydney',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'I22 Beschreibung mit Datum und Ort');
  Check(DataModule2.tblPersonen.FindKey([Basis + 25]));
  CheckEquals('vo', DataModule2.tblPersonenGebtag.AsString, 'I25 BEF');
  Check(DataModule2.tblPersonen.FindKey([Basis + 26]));
  CheckEquals('um', DataModule2.tblPersonenGebtag.AsString, 'I26 ABT');
  Check(Pos('GEDCOM NCHI: 5', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I26 Anzahl Kinder');
  Check(Pos('GEDCOM NMR: 2', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I26 Anzahl Ehen');
  Check(DataModule2.tblPersonen.FindKey([Basis + 27]));
  CheckEquals('gs', DataModule2.tblPersonenGebtag.AsString, 'I27 EST');
  Check(DataModule2.tblPersonen.FindKey([Basis + 29]));
  CheckEquals('24', DataModule2.tblPersonenGebtag.AsString, 'I29 zweite Geburt');
  Check(Pos('Datum: INT 24 OCT 1794 (3. Brumaire III)',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I29 interpretiertes Datum');
  Check(DataModule2.tblPersonen.FindKey([Basis + 31]));
  CheckEquals('Schloss Harnekop bei Wriezen (Brandenburg)',
    DataModule2.tblPersonenHausname.AsString, 'I31 Besitz');
  Check(Pos('!Titel: Freifrau',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I31 Titel');
  Check(DataModule2.tblPersonen.FindKey([Basis + 32]));
  CheckEquals('Elton John; Sir Elton John', DataModule2.tblPersonenNamex.AsString,
    'I32 alternative Namen');
  Check(Pos('PAGE Nachtrag 1999', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I32 Quellenfundstelle');
  CheckEquals('Updown Court, Windlesham in Surrey, England',
    DataModule2.tblPersonenHausname.AsString, 'I32 Besitz');
  Check(Pos('!Titel: Sir'#13#10'!  DATE: 24 FEB 1998',
    DataModule2.tblPersonenKommentar.AsString) > 0, 'I32 erster Titel');
  Check(Pos('!Titel: Commander of the Order of the British Empire'#13#10 +
    '!  DATE: 1995', DataModule2.tblPersonenKommentar.AsString) > 0,
    'I32 zweiter Titel');
  Check(DataModule2.tblPersonen.FindKey([Basis + 33]));
  Check(Pos('Nationalit'#228't:'#13#10'Kanadier',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'I33 Nationalitaet');
  Check(DataModule2.tblPersonen.FindKey([Basis + 35]));
  CheckEquals('Herbert Mustermann', DataModule2.tblPersonenNamex.AsString,
    'I35 ALIA auf I36');
  Check(DataModule2.tblPersonen.FindKey([Basis + 11]));
  Check(Pos('nach Mai 1996; Adresse: Gedcom Gasse 551, 12345 Tempelhof, Berlin, Deutschland',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'I11 Familienadresse F4');
  Check(DataModule2.tblPersonen.FindKey([Basis + 16]));
  Check(Pos('nach Mai 1996; Adresse: Gedcom Gasse 551, 12345 Tempelhof, Berlin, Deutschland',
    SichtbarerKommentar(DataModule2.tblPersonenKommentar.AsString)) > 0,
    'I16 Familienadresse F4');
  DataModule2.tblEhen.MasterSource := nil;
  Check(DataModule2.tblEhen.Locate('Nummer;Epnum',
    VarArrayOf([Basis + 1, Basis + 2]), []), 'Familie F1');
  CheckEquals('1968', DataModule2.tblEhenSajahr.AsString, 'F1 standesamtlich');
  CheckEquals('12', DataModule2.tblEhenSatag.AsString, 'F1 standesamtlicher Tag');
  CheckEquals('1968', DataModule2.tblEhenHjahr.AsString, 'F1 kirchlich');
  CheckEquals('14', DataModule2.tblEhenHtag.AsString, 'F1 kirchlicher Tag');
  Check(DataModule2.tblEhen.Locate('Nummer;Epnum',
    VarArrayOf([Basis + 11, Basis + 15]), []), 'Familie F3');
  CheckEquals(VorherAdoptionen + 1,
    DataModule2.tblAdoptionen.RecordCount, 'I6 adoptive Eltern');
  Check(FindeAdoption(Basis + 6, Basis + 19, Basis + 20),
    'I6 F7 Adoptivvater und F8 Adoptivmutter');
  for I := 1 to 37 do
  begin
    Check(DataModule2.tblPersonen.FindKey([Basis + I]));
    Sichtbar := DataModule2.tblPersonenKommentar.AsString;
    Check(Pos('@I', Sichtbar) = 0);
    Check(Pos('@F', Sichtbar) = 0);
    Check(Pos('@P', Sichtbar) = 0);
    Check(Pos('@S', Sichtbar) = 0);
    Check(Pos('@N', Sichtbar) = 0);
    Check(Pos('@source_', Sichtbar) = 0);
  end;
  Check(not FileExists(TempDatenPfad + 'fsc.DB'));
end;

end.
