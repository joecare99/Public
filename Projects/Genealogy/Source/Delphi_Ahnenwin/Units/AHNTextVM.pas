unit AHNTextVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the "Text" tab.

  TForm1.TabSheet6Enter (005E28CC) only built the caption of Label21.  The
  rule is moved here unchanged: "Text zu:  " plus first name and surname,
  followed by the first non-empty of birth/baptism/death/burial year.  The
  test uses Trim on the year, the concatenation uses the raw field value.
  No Controls, Forms or BDE references.

  W3-Zielarchitektur, Schritt 5: das ViewModel empfaengt die sechs
  Titel-Rohdaten des Hosts ueber eine Abonnentenliste und meldet den fertigen
  Satz ueber eine Aktionsliste. Den Memo-Exit meldet der View; das VM reicht
  ihn an eine Aktionsliste weiter, die der Host mit seinem Speicherver
  (TextMemoVerlassen) abonniert. Das VM kennt weder Host noch View - nur die
  Typen aus AHNTextSignale.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNTextSignale;

type
  TTextViewModel = class(TViewModelBase)
  private
    FTitelQuelle: TTextTitelListe;
    FMemoExitQuelle: TTextMemoExitListe;
    FAktionText: TTextTextListe;
    FAktionMemoExit: TTextMemoExitListe;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel: Rohdaten fuer den Label21-Titel. }
    procedure TitelEingetroffen(Sender: TObject; const AName, AVorname,
      AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString);
    { View -> ViewModel -> Host: Memo-Exit, Sender bleibt das Memo. }
    procedure MemoExitEingetroffen(Sender: TObject);
    { Das VM abonniert fremde Listen und bestellt sich in Destroy wieder ab. }
    procedure AbonniereTitel(AQuelle: TTextTitelListe);
    procedure AbonniereMemoExit(AQuelle: TTextMemoExitListe);
    { ViewModel -> View bzw. Host: Aktionen. }
    property AktionTexte: TTextTextListe read FAktionText;
    property AktionMemoExits: TTextMemoExitListe read FAktionMemoExit;
    class function Titel(const AName, AVorname, AGebjahr, ATaufjahr,
      AStjahr, ABegjahr: AnsiString): AnsiString; static;
  end;

implementation

constructor TTextViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FAktionText := TTextTextListe.Create;
  FAktionMemoExit := TTextMemoExitListe.Create;
end;

destructor TTextViewModel.Destroy;
begin
  { Vor der Deaktivierung aus allen fremden Abonnentenlisten austragen. }
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  if Assigned(FMemoExitQuelle) then
    FMemoExitQuelle.Abbestellen(MemoExitEingetroffen);
  FAktionMemoExit.Free;
  FAktionText.Free;
  inherited Destroy;
end;

procedure TTextViewModel.AbonniereTitel(AQuelle: TTextTitelListe);
begin
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  FTitelQuelle := AQuelle;
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abonnieren(TitelEingetroffen);
end;

procedure TTextViewModel.AbonniereMemoExit(AQuelle: TTextMemoExitListe);
begin
  if Assigned(FMemoExitQuelle) then
    FMemoExitQuelle.Abbestellen(MemoExitEingetroffen);
  FMemoExitQuelle := AQuelle;
  if Assigned(FMemoExitQuelle) then
    FMemoExitQuelle.Abonnieren(MemoExitEingetroffen);
end;

procedure TTextViewModel.TitelEingetroffen(Sender: TObject; const AName,
  AVorname, AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString);
begin
  { Der Host meldet nur Rohdaten; die Originalregel steht hier. Das View
    bekommt den fertigen Satz und setzt ihn selbst in sein Label. }
  FAktionText.Melden(Self, Titel(AName, AVorname, AGebjahr, ATaufjahr,
    AStjahr, ABegjahr));
end;

procedure TTextViewModel.MemoExitEingetroffen(Sender: TObject);
begin
  { Sender ist das Memo - der Host-Handler erwartet genau diesen Sender. }
  FAktionMemoExit.Melden(Sender);
end;

class function TTextViewModel.Titel(const AName, AVorname, AGebjahr,
  ATaufjahr, AStjahr, ABegjahr: AnsiString): AnsiString;
begin
  Result := 'Text zu:  ' + AName + ' ' + AVorname;
  if Trim(AGebjahr) <> '' then
    Result := Result + ' * ' + AGebjahr
  else if Trim(ATaufjahr) <> '' then
    Result := Result + ' ~ ' + ATaufjahr
  else if Trim(AStjahr) <> '' then
    Result := Result + ' + ' + AStjahr
  else if Trim(ABegjahr) <> '' then
    Result := Result + ' # ' + ABegjahr;
end;

end.
