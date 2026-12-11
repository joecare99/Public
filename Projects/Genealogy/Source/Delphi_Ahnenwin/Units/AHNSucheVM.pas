unit AHNSucheVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the hidden search tab.

  TabSheet7 is the invisible person list. TForm1.TabSheet7Enter sets the
  index 'namgeb'; the caption of Label27 is built in five other handlers
  with fixed prefixes. Only those strings and the index name are moved
  here. No Controls, Forms, BDE or global Form1 references.

  W3-Zielarchitektur, Schritt 1: das ViewModel empfaengt Zustandsaenderungen
  des Hosts ueber ein Ereignis und meldet die daraus folgenden View-Aktionen
  ueber ein eigenes Ereignis. Es kennt den View nicht - es kennt nur die
  Ereignistypen aus AHNSucheSignale.

  Schritt 2: Abonnentenlisten statt 1:1-Events.
  Schritt 3: der Host meldet auch Titel-Rohdaten und die Datenquelle; das
  ViewModel baut den Titel und reicht beides als Aktion an den View weiter.
  Der Grid-Doppelklick kommt vom View, wird hier weitergegeben und landet
  auf einer Aktionsliste, die der Host mit seinem BDE-Handler abonniert.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNSucheSignale;

type
  TSucheViewModel = class(TViewModelBase)
  private
    FZustandQuelle: TSucheZustandListe;
    FTitelQuelle: TSucheTitelListe;
    FQuellenQuelle: TSucheQuellenListe;
    FDoppelklickQuelle: TSucheDoppelklickListe;
    FAktion: TSucheAktionListe;
    FAktionText: TSucheTextListe;
    FAktionQuelle: TSucheQuellenListe;
    FAktionDoppelklick: TSucheDoppelklickListe;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel: eine Zustandsaenderung ist eingetroffen. }
    procedure ZustandGeaendert(Sender: TObject; AZustand: TSucheZustand);
    { Host -> ViewModel: Rohdaten fuer den Label27-Titel. }
    procedure TitelEingetroffen(Sender: TObject; AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean);
    { Host -> ViewModel: die Datenquelle (neutral als Pointer). }
    procedure QuelleEingetroffen(Sender: TObject; AQuelle: Pointer);
    { View -> ViewModel -> Host: Grid-Doppelklick, Sender bleibt das Grid. }
    procedure DoppelklickEingetroffen(Sender: TObject);
    { Das ViewModel abonniert die fremden Listen und bestellt sich in
      Destroy wieder ab. Es weiss nicht, wem die Listen gehoeren. }
    procedure AbonniereZustand(AQuelle: TSucheZustandListe);
    procedure AbonniereTitel(AQuelle: TSucheTitelListe);
    procedure AbonniereQuelle(AQuelle: TSucheQuellenListe);
    procedure AbonniereDoppelklick(AQuelle: TSucheDoppelklickListe);
    { ViewModel -> View: Aktionen werden gemeldet; der View fuehrt sie aus. }
    property AktionEreignisse: TSucheAktionListe read FAktion;
    property AktionTexte: TSucheTextListe read FAktionText;
    property AktionQuellen: TSucheQuellenListe read FAktionQuelle;
    property AktionDoppelklicks: TSucheDoppelklickListe read FAktionDoppelklick;
    class function IndexName: AnsiString; static;
    class function TitelAus(AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean): AnsiString; static;
    class function TitelVerwandt(const AName, AVorname: AnsiString): AnsiString; static;
    class function TitelVerbindung(const AName, AVorname: AnsiString): AnsiString; static;
    class function TitelKind(const AName, AVorname: AnsiString;
      const APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean): AnsiString; static;
    class function TitelVater(const AName, AVorname: AnsiString): AnsiString; static;
    class function TitelMutter(const AName, AVorname: AnsiString): AnsiString; static;
  end;

implementation

constructor TSucheViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FAktion := TSucheAktionListe.Create;
  FAktionText := TSucheTextListe.Create;
  FAktionQuelle := TSucheQuellenListe.Create;
  FAktionDoppelklick := TSucheDoppelklickListe.Create;
end;

destructor TSucheViewModel.Destroy;
begin
  { Vor der Deaktivierung aus allen fremden Abonnentenlisten austragen. }
  if Assigned(FZustandQuelle) then
    FZustandQuelle.Abbestellen(ZustandGeaendert);
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  if Assigned(FQuellenQuelle) then
    FQuellenQuelle.Abbestellen(QuelleEingetroffen);
  if Assigned(FDoppelklickQuelle) then
    FDoppelklickQuelle.Abbestellen(DoppelklickEingetroffen);
  FAktionDoppelklick.Free;
  FAktionQuelle.Free;
  FAktionText.Free;
  FAktion.Free;
  inherited Destroy;
end;

procedure TSucheViewModel.AbonniereZustand(AQuelle: TSucheZustandListe);
begin
  if Assigned(FZustandQuelle) then
    FZustandQuelle.Abbestellen(ZustandGeaendert);
  FZustandQuelle := AQuelle;
  if Assigned(FZustandQuelle) then
    FZustandQuelle.Abonnieren(ZustandGeaendert);
end;

procedure TSucheViewModel.AbonniereTitel(AQuelle: TSucheTitelListe);
begin
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  FTitelQuelle := AQuelle;
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abonnieren(TitelEingetroffen);
end;

procedure TSucheViewModel.AbonniereQuelle(AQuelle: TSucheQuellenListe);
begin
  if Assigned(FQuellenQuelle) then
    FQuellenQuelle.Abbestellen(QuelleEingetroffen);
  FQuellenQuelle := AQuelle;
  if Assigned(FQuellenQuelle) then
    FQuellenQuelle.Abonnieren(QuelleEingetroffen);
end;

procedure TSucheViewModel.AbonniereDoppelklick(AQuelle: TSucheDoppelklickListe);
begin
  if Assigned(FDoppelklickQuelle) then
    FDoppelklickQuelle.Abbestellen(DoppelklickEingetroffen);
  FDoppelklickQuelle := AQuelle;
  if Assigned(FDoppelklickQuelle) then
    FDoppelklickQuelle.Abonnieren(DoppelklickEingetroffen);
end;

procedure TSucheViewModel.ZustandGeaendert(Sender: TObject;
  AZustand: TSucheZustand);
begin
  if AZustand = szGridFokus then
    FAktion.Melden(Self, saGridFokusieren);
end;

procedure TSucheViewModel.TitelEingetroffen(Sender: TObject;
  AArt: TSucheTitelArt; const AName, AVorname, APartnerName,
  APartnerVorname: AnsiString; AHatPartner: Boolean);
begin
  { Der Host meldet nur Rohdaten; die Regel steht hier. Das View bekommt
    den fertigen Satz und setzt ihn selbst in sein Label. }
  FAktionText.Melden(Self, TitelAus(AArt, AName, AVorname,
    APartnerName, APartnerVorname, AHatPartner));
end;

procedure TSucheViewModel.QuelleEingetroffen(Sender: TObject; AQuelle: Pointer);
begin
  FAktionQuelle.Melden(Self, AQuelle);
end;

procedure TSucheViewModel.DoppelklickEingetroffen(Sender: TObject);
begin
  { Sender ist das Grid - der Host-Handler erwartet genau diesen Sender. }
  FAktionDoppelklick.Melden(Sender);
end;

class function TSucheViewModel.IndexName: AnsiString;
begin
  Result := SUCHE_INDEX_NAME;
end;

class function TSucheViewModel.TitelAus(AArt: TSucheTitelArt;
  const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
  AHatPartner: Boolean): AnsiString;
begin
  case AArt of
    staVerwandt:   Result := TitelVerwandt(AName, AVorname);
    staVerbindung: Result := TitelVerbindung(AName, AVorname);
    staKind:       Result := TitelKind(AName, AVorname, APartnerName,
                     APartnerVorname, AHatPartner);
    staVater:      Result := TitelVater(AName, AVorname);
    staMutter:     Result := TitelMutter(AName, AVorname);
  else
    Result := '';
  end;
end;

class function TSucheViewModel.TitelVerwandt(const AName,
  AVorname: AnsiString): AnsiString;
begin
  { Verwandtschaft1Click: ucase() of the surname is done by the host. }
  Result := 'Ist ' + AName + ' ' + AVorname + ' blutsverwandt mit:';
end;

class function TSucheViewModel.TitelVerbindung(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Verbindung von ' + AName + ' ' + AVorname;
end;

class function TSucheViewModel.TitelKind(const AName, AVorname,
  APartnerName, APartnerVorname: AnsiString; AHatPartner: Boolean): AnsiString;
begin
  Result := 'Kind von ' + AName + ' ' + AVorname;
  if AHatPartner then
    Result := Result + ' u. ' + APartnerName + ' ' + APartnerVorname;
end;

class function TSucheViewModel.TitelVater(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Vater von ' + AName + ' ' + AVorname;
end;

class function TSucheViewModel.TitelMutter(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Mutter von ' + AName + ' ' + AVorname;
end;

end.
