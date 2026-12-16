unit AHNDialogDienst;

{-------------------------------------------------------------------------------
  W1: schmale Dialoggrenze fuer die beiden Pilot-Entscheidungen der
  Datensicherung (Sicherungsrueckfrage und Zieldateiauswahl).

  Der Produktionsadapter reicht Text, Dialogtyp, Buttons, Default und die
  SaveDialog-Eigenschaften unverändert an die VCL weiter. Der strikte Mock
  liefert geordnete Antworten und protokolliert jeden Aufruf. Die reine
  Funktion SicherungsDialogAblauf macht die Entscheidungsfolge ohne BDE,
  ohne Formular und ohne modalen Dialog unit-testbar.

  Kein Ersatz weiterer MessageDlg-/ShowMessage-/InputQuery-Aufrufe.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Forms, Windows, Dialogs;

type
  TDialogAntwort = (daJa, daNein, daAbbrechen);

  IAHNDialogDienst = interface
    ['{6F0C2B14-9A73-4D5E-B4C1-7E3A18D2F901}']
    function Frage(const AText: string; ATyp: TMsgDlgType;
      AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
    function WaehleZiel(ADialog: TSaveDialog; const ADefaultExt,
      AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
  end;

  TSicherungsDialogErgebnis = record
    AntwortFrage: TDialogAntwort;
    AntwortZiel: TDialogAntwort;
    ZielDatei: string;
    ZielDialogAufgerufen: Boolean;
    Schreiben: Boolean;
    Anzeigen: Boolean;
  end;

function SicherungsDialogAblauf(const ADienst: IAHNDialogDienst;
  ADialog: TSaveDialog; const ADefaultExt, AFilter: string;
  AOptions: TOpenOptions): TSicherungsDialogErgebnis;

{ PDF-Export: Dateinamensvorschlag aus dem Grafik-/Berichtsmodus und der
  reine Zielpfad-Ablauf. Der Vorschlag wird vor dem Execute in den
  SaveDialog geschrieben; bei Abbrechen bleibt der Pfad leer. }
function PdfVorschlagDateiname(const AModus: string): string;
function PdfZielPfad(const ADienst: IAHNDialogDienst; ADialog: TSaveDialog;
  const AVorschlag: string): string;

function DialogDienst: IAHNDialogDienst;
procedure SetDialogDienst(const ADienst: IAHNDialogDienst);

function AntwortText(AAntwort: TDialogAntwort): string;
function TypText(ATyp: TMsgDlgType): string;
function ButtonsText(AButtons: TMsgDlgButtons): string;
function OptionenText(AOptions: TOpenOptions): string;

type
  TDialogDienstVCL = class(TInterfacedObject, IAHNDialogDienst)
  private
    FLetzterText: string;
    FLetzterTyp: TMsgDlgType;
    FLetzteButtons: TMsgDlgButtons;
    FLetzterDefault: Integer;
    FLetzteExt: string;
    FLetzterFilter: string;
    FLetzteOptionen: TOpenOptions;
  protected
    { Virtual, damit Tests die VCL-Aufrufe ersetzen und die weitergegebenen
      Parameter pruefen koennen, ohne einen modalen Dialog zu oeffnen. }
    function FrageProxy(const AText: string; ATyp: TMsgDlgType;
      AButtons: TMsgDlgButtons; ADefault: Integer): Integer; virtual;
    function ZielProxy(ADialog: TSaveDialog): Boolean; virtual;
  public
    function Frage(const AText: string; ATyp: TMsgDlgType;
      AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
    function WaehleZiel(ADialog: TSaveDialog; const ADefaultExt,
      AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
    property LetzterText: string read FLetzterText;
    property LetzterTyp: TMsgDlgType read FLetzterTyp;
    property LetzteButtons: TMsgDlgButtons read FLetzteButtons;
    property LetzterDefault: Integer read FLetzterDefault;
    property LetzteExt: string read FLetzteExt;
    property LetzterFilter: string read FLetzterFilter;
    property LetzteOptionen: TOpenOptions read FLetzteOptionen;
  end;

  TStriktDialogDienstMock = class(TInterfacedObject, IAHNDialogDienst)
  private
    FAntworten: array of TDialogAntwort;
    FDateien: array of string;
    FIndex: Integer;
    FZielAufrufe: Integer;
    FProtokoll: TStringList;
    function NaechsteAntwort: TDialogAntwort;
  public
    constructor Create(const AAntworten: array of TDialogAntwort;
      const ADateien: array of string);
    destructor Destroy; override;
    function Frage(const AText: string; ATyp: TMsgDlgType;
      AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
    function WaehleZiel(ADialog: TSaveDialog; const ADefaultExt,
      AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
    function ProtokollZeile(AIndex: Integer): string;
    function ProtokollAnzahl: Integer;
    function ProtokollText: string;
  end;

implementation

var
  gDialogDienst: IAHNDialogDienst = nil;

function AntwortText(AAntwort: TDialogAntwort): string;
begin
  case AAntwort of
    daJa: Result := 'Ja';
    daNein: Result := 'Nein';
    daAbbrechen: Result := 'Abbrechen';
  else
    Result := '?';
  end;
end;

function TypText(ATyp: TMsgDlgType): string;
begin
  case ATyp of
    mtWarning: Result := 'mtWarning';
    mtError: Result := 'mtError';
    mtInformation: Result := 'mtInformation';
    mtConfirmation: Result := 'mtConfirmation';
    mtCustom: Result := 'mtCustom';
  else
    Result := 'mt?';
  end;
end;

function ButtonsText(AButtons: TMsgDlgButtons): string;
var
  s: string;
begin
  s := '';
  if mbYes in AButtons then s := s + 'mbYes,';
  if mbNo in AButtons then s := s + 'mbNo,';
  if mbOK in AButtons then s := s + 'mbOK,';
  if mbCancel in AButtons then s := s + 'mbCancel,';
  if mbAbort in AButtons then s := s + 'mbAbort,';
  if mbRetry in AButtons then s := s + 'mbRetry,';
  if mbIgnore in AButtons then s := s + 'mbIgnore,';
  if mbAll in AButtons then s := s + 'mbAll,';
  if mbNoToAll in AButtons then s := s + 'mbNoToAll,';
  if mbYesToAll in AButtons then s := s + 'mbYesToAll,';
  if mbHelp in AButtons then s := s + 'mbHelp,';
  if s <> '' then SetLength(s, Length(s) - 1);
  Result := '[' + s + ']';
end;

function OptionenText(AOptions: TOpenOptions): string;
var
  s: string;
begin
  s := '';
  if ofReadOnly in AOptions then s := s + 'ofReadOnly,';
  if ofOverwritePrompt in AOptions then s := s + 'ofOverwritePrompt,';
  if ofHideReadOnly in AOptions then s := s + 'ofHideReadOnly,';
  if ofNoChangeDir in AOptions then s := s + 'ofNoChangeDir,';
  if ofPathMustExist in AOptions then s := s + 'ofPathMustExist,';
  if ofFileMustExist in AOptions then s := s + 'ofFileMustExist,';
  if ofAllowMultiSelect in AOptions then s := s + 'ofAllowMultiSelect,';
  if s <> '' then SetLength(s, Length(s) - 1);
  Result := '[' + s + ']';
end;

function TDialogDienstVCL.FrageProxy(const AText: string; ATyp: TMsgDlgType;
  AButtons: TMsgDlgButtons; ADefault: Integer): Integer;
begin
  Result := MessageDlg(AText, ATyp, AButtons, ADefault);
end;

function TDialogDienstVCL.ZielProxy(ADialog: TSaveDialog): Boolean;
begin
  Result := ADialog.Execute;
end;

function TDialogDienstVCL.Frage(const AText: string; ATyp: TMsgDlgType;
  AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
var
  antwort: Integer;
begin
  FLetzterText := AText;
  FLetzterTyp := ATyp;
  FLetzteButtons := AButtons;
  FLetzterDefault := ADefault;
  antwort := FrageProxy(AText, ATyp, AButtons, ADefault);
  { MessageDlg liefert die Windows-Button-IDs (IDYES/IDNO/IDCANCEL). }
  case antwort of
    IDYES: Result := daJa;
    IDNO: Result := daNein;
    IDCANCEL, IDABORT, IDIGNORE: Result := daAbbrechen;
  else
    Result := daAbbrechen;
  end;
end;

function TDialogDienstVCL.WaehleZiel(ADialog: TSaveDialog; const ADefaultExt,
  AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
begin
  FLetzteExt := ADefaultExt;
  FLetzterFilter := AFilter;
  FLetzteOptionen := AOptions;
  ADialog.DefaultExt := ADefaultExt;
  ADialog.Filter := AFilter;
  ADialog.Options := AOptions;
  if ZielProxy(ADialog) then
    Result := daJa
  else
    Result := daAbbrechen;
end;

function SicherungsDialogAblauf(const ADienst: IAHNDialogDienst;
  ADialog: TSaveDialog; const ADefaultExt, AFilter: string;
  AOptions: TOpenOptions): TSicherungsDialogErgebnis;
begin
  Result.AntwortFrage := ADienst.Frage('Datensicherung ?', mtCustom,
    [mbYes, mbNo], 0);
  Result.ZielDialogAufgerufen := False;
  Result.AntwortZiel := daAbbrechen;
  Result.ZielDatei := '';
  Result.Schreiben := False;
  { Nein: kein SaveDialog, bestehende anzeigen-Folge bleibt. }
  Result.Anzeigen := Result.AntwortFrage <> daJa;
  if Result.AntwortFrage <> daJa then
    Exit;

  Result.ZielDialogAufgerufen := True;
  Result.AntwortZiel := ADienst.WaehleZiel(ADialog, ADefaultExt, AFilter,
    AOptions);
  Result.ZielDatei := ADialog.FileName;
  { Ja+Abbrechen: kein Schreibaufruf und keine anzeigen-Folge. }
  Result.Schreiben := (Result.AntwortZiel = daJa) and
    (Trim(Result.ZielDatei) > '.hej');
  Result.Anzeigen := Result.AntwortZiel = daJa;
end;

function PdfVorschlagDateiname(const AModus: string): string;
begin
  { Die vier Grafik-Modi behalten ihre historischen Dateinamen; alle
    Berichtsmodi der Druckvorschau nutzen <Modus>.pdf. }
  if AModus = 'Vorgr1' then
    Result := 'VGr1.pdf'
  else if AModus = 'Vorgr2' then
    Result := 'VGr2.pdf'
  else if AModus = 'Nachgr1' then
    Result := 'NGr1.pdf'
  else if AModus = 'Nachgr2' then
    Result := 'NGr2.pdf'
  else
    Result := AModus + '.pdf';
end;

function PdfZielPfad(const ADienst: IAHNDialogDienst; ADialog: TSaveDialog;
  const AVorschlag: string): string;
begin
  Result := '';
  { Der Vorschlag muss vor WaehleZiel gesetzt werden: die VCL zeigt ihn
    als Anfangsdateinamen, der strikte Mock ersetzt ihn durch die Wahl. }
  ADialog.FileName := AVorschlag;
  if ADienst.WaehleZiel(ADialog, 'pdf',
    'PDF-Dateien (*.pdf)|*.pdf', [ofOverwritePrompt]) <> daJa then
    Exit;
  Result := Trim(ADialog.FileName);
end;

function DialogDienst: IAHNDialogDienst;
begin
  if gDialogDienst = nil then
    gDialogDienst := TDialogDienstVCL.Create;
  Result := gDialogDienst;
end;

procedure SetDialogDienst(const ADienst: IAHNDialogDienst);
begin
  gDialogDienst := ADienst;
end;

constructor TStriktDialogDienstMock.Create(
  const AAntworten: array of TDialogAntwort; const ADateien: array of string);
var
  i: Integer;
begin
  inherited Create;
  SetLength(FAntworten, Length(AAntworten));
  for i := 0 to High(AAntworten) do
    FAntworten[i] := AAntworten[i];
  SetLength(FDateien, Length(ADateien));
  for i := 0 to High(ADateien) do
    FDateien[i] := ADateien[i];
  FIndex := 0;
  FZielAufrufe := 0;
  FProtokoll := TStringList.Create;
end;

destructor TStriktDialogDienstMock.Destroy;
begin
  FProtokoll.Free;
  inherited Destroy;
end;

function TStriktDialogDienstMock.NaechsteAntwort: TDialogAntwort;
begin
  if FIndex >= Length(FAntworten) then
    raise Exception.Create('unerwarteter Dialogaufruf: keine Antwort vorgesehen');
  Result := FAntworten[FIndex];
  Inc(FIndex);
end;

function TStriktDialogDienstMock.Frage(const AText: string;
  ATyp: TMsgDlgType; AButtons: TMsgDlgButtons; ADefault: Integer): TDialogAntwort;
begin
  Result := NaechsteAntwort;
  FProtokoll.Add('FRAGE=' + AText + '|' + TypText(ATyp) + '|' +
    ButtonsText(AButtons) + '|' + IntToStr(ADefault) + '|' + AntwortText(Result));
end;

function TStriktDialogDienstMock.WaehleZiel(ADialog: TSaveDialog;
  const ADefaultExt, AFilter: string; AOptions: TOpenOptions): TDialogAntwort;
var
  zielIndex: Integer;
begin
  Result := NaechsteAntwort;
  zielIndex := FZielAufrufe;
  Inc(FZielAufrufe);
  if (Result = daJa) and (zielIndex <= High(FDateien)) then
    ADialog.FileName := FDateien[zielIndex]
  else
    ADialog.FileName := '';
  FProtokoll.Add('ZIEL=' + ADefaultExt + '|' + AFilter + '|' +
    OptionenText(AOptions) + '|' + AntwortText(Result) + '|' +
    ADialog.FileName);
end;

function TStriktDialogDienstMock.ProtokollZeile(AIndex: Integer): string;
begin
  Result := FProtokoll[AIndex];
end;

function TStriktDialogDienstMock.ProtokollAnzahl: Integer;
begin
  Result := FProtokoll.Count;
end;

function TStriktDialogDienstMock.ProtokollText: string;
begin
  Result := FProtokoll.Text;
end;

end.
