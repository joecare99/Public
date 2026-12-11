unit AHNSucheVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the hidden search tab.

  TabSheet7 is the invisible person list. TForm1.TabSheet7Enter sets the
  index 'namgeb'; the caption of Label27 is built in five other handlers
  with fixed prefixes. Only those strings and the index name are moved
  here. No Controls, Forms, BDE or global Form1 references.

  W3-Zielarchitektur, Schritt 1: das ViewModel empfaengt Zustandsaenderungen
  des Hosts ueber ein Ereignis (TSucheZustandEreignis) und meldet die daraus
  folgenden View-Aktionen ueber ein eigenes Ereignis (TSucheAktionEreignis).
  Es kennt den View nicht - es kennt nur die Ereignistypen aus
  AHNSucheSignale.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNSucheSignale;

type
  TSucheViewModel = class(TViewModelBase)
  private
    FZustandQuelle: TSucheZustandListe;
    FAktion: TSucheAktionListe;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel: eine Zustandsaenderung ist eingetroffen. }
    procedure ZustandGeaendert(Sender: TObject; AZustand: TSucheZustand);
    { Schritt 2: das ViewModel abonniert eine Liste (mehrere Quellen/-Abonnenten
      moeglich) und bestellt sich in Destroy wieder ab. }
    procedure AbonniereZustand(AQuelle: TSucheZustandListe);
    { ViewModel -> View: die auszufuehrenden Aktionen werden gemeldet. }
    property AktionEreignisse: TSucheAktionListe read FAktion;
    class function IndexName: AnsiString; static;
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
end;

destructor TSucheViewModel.Destroy;
begin
  { Vor der Deaktivierung aus der Abonnentenliste austragen. }
  if Assigned(FZustandQuelle) then
    FZustandQuelle.Abbestellen(ZustandGeaendert);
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

procedure TSucheViewModel.ZustandGeaendert(Sender: TObject;
  AZustand: TSucheZustand);
begin
  if AZustand = szGridFokus then
    FAktion.Melden(Self, saGridFokusieren);
end;

class function TSucheViewModel.IndexName: AnsiString;
begin
  Result := 'namgeb';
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
