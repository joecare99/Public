unit TestDialogDienst;

{ W1 DUnit-Gates: Adapter-Parameter/Rueckgaben ohne modalen Dialog,
  strikter Mock mit Antwortreihenfolge und Aufrufprotokoll, sowie die
  drei Sicherungs-Entscheidungsfaelle (Ja+Ziel, Nein, Ja+Abbrechen).
  Zustaetzlich der PDF-Zielpfad mit Dateinamensvorschlag, PDF-Filter und
  Abbrechen-Fall. Kein BDE, kein Formular, keine Tastensimulation. }

interface

uses
  SysUtils, Classes, Windows, Dialogs, TestFramework, AHNDialogDienst;

type
  TAdapterProbe = class(TDialogDienstVCL)
  private
    FFrageErgebnis: Integer;
    FZielErgebnis: Boolean;
  protected
    function FrageProxy(const AText: string; ATyp: TMsgDlgType;
      AButtons: TMsgDlgButtons; ADefault: Integer): Integer; override;
    function ZielProxy(ADialog: TSaveDialog): Boolean; override;
  public
    constructor Create(AFrageErgebnis: Integer; AZielErgebnis: Boolean);
  end;

  { Zeichnet den Vorschlag zum Zeitpunkt des Execute auf und liefert dann
    die gewaehlte Zieldatei - ohne modalen Dialog. }
  TZielProbe = class(TInterfacedObject, IAHNDialogDienst)
  private
    FAntwort: TDialogAntwort;
    FZiel: string;
    FVorschlag: string;
    FExt: string;
    FFilter: string;
    FOptionen: TOpenOptions;
  public
    constructor Create(AAntwort: TDialogAntwort; const AZiel: string);
    function Frage(const AText: string; ATyp: TMsgDlgType;
      AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
    function WaehleZiel(ADialog: TSaveDialog; const ADefaultExt,
      AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
    property Vorschlag: string read FVorschlag;
    property Ext: string read FExt;
    property Filter: string read FFilter;
    property Optionen: TOpenOptions read FOptionen;
  end;

  TDialogDienstTests = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAdapterFrageJa;
    procedure TestAdapterFrageNein;
    procedure TestAdapterFrageAbbrechen;
    procedure TestAdapterZielJa;
    procedure TestAdapterZielAbbrechen;
    procedure TestMockReihenfolgeUndProtokoll;
    procedure TestMockUnerwarteterAufruf;
    procedure TestAblaufNein;
    procedure TestAblaufJaZiel;
    procedure TestAblaufJaAbbrechen;
    procedure TestAblaufJaLeererName;
    procedure TestAblaufZielParameter;
    procedure TestGlobalerDienst;
  end;

implementation

const
  ZIELTEXT = 'Sicherungs-Dateien (*.hej)|*.hej';
  ZIELPFAD = 'C:\Test\Ziel.hej';
  ERWARTETER_PDF_PFAD = 'C:\Test\Vorfahren.pdf';

constructor TAdapterProbe.Create(AFrageErgebnis: Integer;
  AZielErgebnis: Boolean);
begin
  inherited Create;
  FFrageErgebnis := AFrageErgebnis;
  FZielErgebnis := AZielErgebnis;
end;

function TAdapterProbe.FrageProxy(const AText: string; ATyp: TMsgDlgType;
  AButtons: TMsgDlgButtons; ADefault: Integer): Integer;
begin
  Result := FFrageErgebnis;
end;

function TAdapterProbe.ZielProxy(ADialog: TSaveDialog): Boolean;
begin
  Result := FZielErgebnis;
end;

constructor TZielProbe.Create(AAntwort: TDialogAntwort; const AZiel: string);
begin
  inherited Create;
  FAntwort := AAntwort;
  FZiel := AZiel;
end;

function TZielProbe.Frage(const AText: string; ATyp: TMsgDlgType;
  AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
begin
  Result := FAntwort;
end;

function TZielProbe.WaehleZiel(ADialog: TSaveDialog; const ADefaultExt,
  AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
begin
  FVorschlag := ADialog.FileName;
  FExt := ADefaultExt;
  FFilter := AFilter;
  FOptionen := AOptions;
  ADialog.FileName := FZiel;
  Result := FAntwort;
end;

procedure TDialogDienstTests.SetUp;
begin
  inherited SetUp;
  SetDialogDienst(nil);
end;

procedure TDialogDienstTests.TearDown;
begin
  SetDialogDienst(nil);
  inherited TearDown;
end;

procedure TDialogDienstTests.TestAdapterFrageJa;
var
  d: TAdapterProbe;
begin
  d := TAdapterProbe.Create(IDYES, False);
  try
    Check(d.Frage('Datensicherung ?', mtCustom, [mbYes, mbNo], 0) = daJa,
      'IDYES wird zu daJa');
    CheckEquals('Datensicherung ?', d.LetzterText);
    Check(d.LetzterTyp = mtCustom, 'Dialogtyp mtCustom');
    Check(mbYes in d.LetzteButtons, 'mbYes');
    Check(mbNo in d.LetzteButtons, 'mbNo');
    CheckEquals(0, d.LetzterDefault);
  finally
    d.Free;
  end;
end;

procedure TDialogDienstTests.TestAdapterFrageNein;
var
  d: TAdapterProbe;
begin
  d := TAdapterProbe.Create(IDNO, False);
  try
    Check(d.Frage('Datensicherung ?', mtCustom, [mbYes, mbNo], 0) = daNein,
      'IDNO wird zu daNein');
  finally
    d.Free;
  end;
end;

procedure TDialogDienstTests.TestAdapterFrageAbbrechen;
var
  d: TAdapterProbe;
begin
  d := TAdapterProbe.Create(IDCANCEL, False);
  try
    Check(d.Frage('Datensicherung ?', mtCustom, [mbYes, mbNo], 0) = daAbbrechen,
      'IDCANCEL wird zu daAbbrechen');
  finally
    d.Free;
  end;
end;

procedure TDialogDienstTests.TestAdapterZielJa;
var
  d: TAdapterProbe;
  dialog: TSaveDialog;
begin
  d := TAdapterProbe.Create(IDYES, True);
  dialog := TSaveDialog.Create(nil);
  try
    Check(d.WaehleZiel(dialog, 'hej', ZIELTEXT, [ofHideReadOnly]) = daJa,
      'Execute=True wird zu daJa');
    CheckEquals('hej', d.LetzteExt);
    CheckEquals(ZIELTEXT, d.LetzterFilter);
    Check(ofHideReadOnly in d.LetzteOptionen, 'ofHideReadOnly');
    CheckEquals('hej', dialog.DefaultExt);
    CheckEquals(ZIELTEXT, dialog.Filter);
    Check(ofHideReadOnly in dialog.Options, 'SaveDialog-Option gesetzt');
  finally
    dialog.Free;
    d.Free;
  end;
end;

procedure TDialogDienstTests.TestAdapterZielAbbrechen;
var
  d: TAdapterProbe;
  dialog: TSaveDialog;
begin
  d := TAdapterProbe.Create(IDYES, False);
  dialog := TSaveDialog.Create(nil);
  try
    Check(d.WaehleZiel(dialog, 'hej', ZIELTEXT, [ofHideReadOnly]) = daAbbrechen,
      'Execute=False wird zu daAbbrechen');
  finally
    dialog.Free;
    d.Free;
  end;
end;

procedure TDialogDienstTests.TestMockReihenfolgeUndProtokoll;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
begin
  mock := TStriktDialogDienstMock.Create([daJa, daJa], [ZIELPFAD]);
  dialog := TSaveDialog.Create(nil);
  try
    Check(mock.Frage('Datensicherung ?', mtCustom, [mbYes, mbNo], 0) = daJa,
      'erste Antwort');
    Check(mock.WaehleZiel(dialog, 'hej', ZIELTEXT, [ofHideReadOnly]) = daJa,
      'zweite Antwort');
    CheckEquals(2, mock.ProtokollAnzahl);
    Check(Pos('FRAGE=Datensicherung ?|mtCustom|[mbYes,mbNo]|0|Ja',
      mock.ProtokollZeile(0)) = 1, 'FRAGE-Protokoll');
    Check(Pos('ZIEL=hej|', mock.ProtokollZeile(1)) = 1, 'ZIEL-Protokoll');
    Check(Pos(ZIELPFAD, mock.ProtokollZeile(1)) > 0, 'Zielname im Protokoll');
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestMockUnerwarteterAufruf;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
  unexpected: Boolean;
begin
  mock := TStriktDialogDienstMock.Create([daJa], [ZIELPFAD]);
  dialog := TSaveDialog.Create(nil);
  unexpected := False;
  try
    mock.Frage('Datensicherung ?', mtCustom, [mbYes, mbNo], 0);
    try
      mock.WaehleZiel(dialog, 'hej', ZIELTEXT, [ofHideReadOnly]);
    except
      on E: Exception do
        unexpected := Pos('unerwarteter Dialogaufruf', E.Message) > 0;
    end;
    Check(unexpected, 'zweiter Aufruf ohne Antwort muss scheitern');
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestAblaufNein;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
  e: TSicherungsDialogErgebnis;
begin
  mock := TStriktDialogDienstMock.Create([daNein], []);
  dialog := TSaveDialog.Create(nil);
  dialog.FileName := 'Vorbelegung.hej';
  try
    e := SicherungsDialogAblauf(mock, dialog, 'hej', ZIELTEXT,
      [ofHideReadOnly]);
    Check(e.AntwortFrage = daNein, 'Frage: Nein');
    CheckFalse(e.ZielDialogAufgerufen, 'kein SaveDialog');
    CheckFalse(e.Schreiben, 'kein Schreibaufruf');
    CheckTrue(e.Anzeigen, 'anzeigen-Folge bleibt');
    CheckEquals(1, mock.ProtokollAnzahl, 'nur die Frage wurde gerufen');
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestAblaufJaZiel;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
  e: TSicherungsDialogErgebnis;
begin
  mock := TStriktDialogDienstMock.Create([daJa, daJa], [ZIELPFAD]);
  dialog := TSaveDialog.Create(nil);
  try
    e := SicherungsDialogAblauf(mock, dialog, 'hej', ZIELTEXT,
      [ofHideReadOnly]);
    Check(e.AntwortFrage = daJa, 'Frage: Ja');
    Check(e.AntwortZiel = daJa, 'Ziel: Ja');
    CheckTrue(e.ZielDialogAufgerufen, 'SaveDialog wurde gerufen');
    CheckEquals(ZIELPFAD, e.ZielDatei);
    CheckTrue(e.Schreiben, 'Schreibaufruf erfolgt');
    CheckTrue(e.Anzeigen, 'anzeigen nach dem Schreiben');
    CheckEquals(2, mock.ProtokollAnzahl);
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestAblaufJaAbbrechen;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
  e: TSicherungsDialogErgebnis;
begin
  mock := TStriktDialogDienstMock.Create([daJa, daAbbrechen], []);
  dialog := TSaveDialog.Create(nil);
  try
    e := SicherungsDialogAblauf(mock, dialog, 'hej', ZIELTEXT,
      [ofHideReadOnly]);
    Check(e.AntwortFrage = daJa, 'Frage: Ja');
    Check(e.AntwortZiel = daAbbrechen, 'Ziel: Abbrechen');
    CheckTrue(e.ZielDialogAufgerufen, 'SaveDialog wurde gerufen');
    CheckFalse(e.Schreiben, 'kein Schreibaufruf');
    CheckFalse(e.Anzeigen, 'keine anzeigen-Folge');
    CheckEquals('', e.ZielDatei);
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestAblaufJaLeererName;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
  e: TSicherungsDialogErgebnis;
begin
  mock := TStriktDialogDienstMock.Create([daJa, daJa], ['']);
  dialog := TSaveDialog.Create(nil);
  try
    e := SicherungsDialogAblauf(mock, dialog, 'hej', ZIELTEXT,
      [ofHideReadOnly]);
    CheckTrue(e.ZielDialogAufgerufen, 'SaveDialog wurde gerufen');
    CheckFalse(e.Schreiben, 'leerer Name: kein Schreibaufruf');
    { Wie im Original: auch ohne Schreibblock folgt am Ende anzeigen. }
    CheckTrue(e.Anzeigen, 'anzeigen-Folge bleibt');
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestAblaufZielParameter;
var
  mock: TStriktDialogDienstMock;
  dialog: TSaveDialog;
  e: TSicherungsDialogErgebnis;
  probe: TZielProbe;
  dienst: IAHNDialogDienst;
  pdfZielPfadJa, pdfZielPfadAbbruch: string;
begin
  mock := TStriktDialogDienstMock.Create([daJa, daJa], [ZIELPFAD]);
  dialog := TSaveDialog.Create(nil);
  try
    e := SicherungsDialogAblauf(mock, dialog, 'hej', ZIELTEXT,
      [ofHideReadOnly]);
    Check(e.Schreiben, 'Schreibaufruf');
    CheckEquals('ZIEL=hej|' + ZIELTEXT + '|[ofHideReadOnly]|Ja|' + ZIELPFAD,
      mock.ProtokollZeile(1), 'Ziel-Parameter unveraendert');

    { PDF-Zielpfad: Vorschlag, Filter und Abbrechen ohne modalen Dialog. }
    CheckEquals('VGr1.pdf', PdfVorschlagDateiname('Vorgr1'),
      'Vorschlag Vorfahren-Grafik I');
    CheckEquals('VGr2.pdf', PdfVorschlagDateiname('Vorgr2'),
      'Vorschlag Vorfahren-Grafik II');
    CheckEquals('NGr1.pdf', PdfVorschlagDateiname('Nachgr1'),
      'Vorschlag Nachfahren-Grafik I');
    CheckEquals('NGr2.pdf', PdfVorschlagDateiname('Nachgr2'),
      'Vorschlag Nachfahren-Grafik II');
    CheckEquals('Vorf.pdf', PdfVorschlagDateiname('Vorf'),
      'Vorschlag Berichtsmodus');

    probe := TZielProbe.Create(daJa, ERWARTETER_PDF_PFAD);
    dienst := probe;
    SetDialogDienst(dienst);
    try
      pdfZielPfadJa := PdfZielPfad(DialogDienst, dialog, 'VGr1.pdf');
      CheckEquals(ERWARTETER_PDF_PFAD, pdfZielPfadJa, 'gewaehlter PDF-Zielpfad');
      CheckEquals('VGr1.pdf', probe.Vorschlag,
        'Dateinamensvorschlag vor dem Execute');
      CheckEquals('pdf', probe.Ext, 'DefaultExt pdf');
      Check(Pos('*.pdf', probe.Filter) > 0, 'PDF-Filter');
      Check(ofOverwritePrompt in probe.Optionen, 'Ueberschreib-Abfrage');
    finally
      SetDialogDienst(nil);
    end;

    probe := TZielProbe.Create(daAbbrechen, '');
    dienst := probe;
    pdfZielPfadAbbruch := PdfZielPfad(dienst, dialog, 'VGr1.pdf');
    CheckEquals('', pdfZielPfadAbbruch, 'Abbrechen liefert leeren Pfad');
    CheckEquals('VGr1.pdf', probe.Vorschlag,
      'Vorschlag auch bei Abbrechen gesetzt');
  finally
    dialog.Free;
    mock.Free;
  end;
end;

procedure TDialogDienstTests.TestGlobalerDienst;
begin
  Check(DialogDienst <> nil, 'Produktionsadapter ist verfügbar');
end;

initialization
  RegisterTest(TDialogDienstTests.Suite);
end.
