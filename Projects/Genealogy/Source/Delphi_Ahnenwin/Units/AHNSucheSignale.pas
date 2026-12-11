unit AHNSucheSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen und Abonnentenlisten der Suche (W3-Zielarchitektur).

  Diese Unit kennt weder den Host, noch ein ViewModel, noch einen View.
  Sie wird von allen drei Seiten eingebunden, damit keine Seite die andere
  referenzieren muss:

    Host      meldet Zustand, Titel-Rohdaten und Datenquelle --> eigene Listen
    ViewModel abonniert sie und meldet                       --> Aktionslisten
    View      abonniert die Aktionen und fuehrt sie selbst aus
              (SetFocus, Label-Caption, DataSource-Bindung)

  Der Grid-Doppelklick laeuft in der Gegenrichtung: der View meldet ihn auf
  seiner eigenen Liste, das ViewModel abonniert sie und gibt sie an eine
  Aktionsliste weiter, auf der der Host seinen BDE-Handler registriert.

  Schritt 1: Grid-Fokus. Schritt 2: Abonnentenlisten statt 1:1-Events.
  Schritt 3: Titel, Datenquelle und Doppelklick auf dieselbe Kette.

  Payloads bleiben neutral: die Datenquelle wandert als Pointer (nur der
  View interpretiert ihn als TDataSource), der Doppelklick trägt nur den
  Sender. Abonnenten tragen sich vor ihrer Deaktivierung wieder aus.
-------------------------------------------------------------------------------}

interface

uses
  AHNEreignisListe;

const
  { Der Indexname des Suchgrids. Host und ViewModel verwenden dieselbe
    Konstante, ohne sich gegenseitig zu kennen. }
  SUCHE_INDEX_NAME = 'namgeb';

type
  TSucheZustand = (szGridFokus);
  TSucheZustandEreignis = procedure(Sender: TObject;
    AZustand: TSucheZustand) of object;

  TSucheAktion = (saGridFokusieren);
  TSucheAktionEreignis = procedure(Sender: TObject;
    AAktion: TSucheAktion) of object;

  { Titel: der Host meldet die Rohdaten, das ViewModel baut den Satz. }
  TSucheTitelArt = (staVerwandt, staVerbindung, staKind, staVater, staMutter);
  TSucheTitelEreignis = procedure(Sender: TObject; AArt: TSucheTitelArt;
    const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
    AHatPartner: Boolean) of object;
  TSucheTextEreignis = procedure(Sender: TObject;
    const AText: AnsiString) of object;

  { Datenquelle: fuer die neutralen Schichten ein undurchsichtiger Pointer. }
  TSucheQuellenEreignis = procedure(Sender: TObject; AQuelle: Pointer) of object;

  { Doppelklick: Sender ist das Grid, wie im Original-Handler. }
  TSucheDoppelklickEreignis = procedure(Sender: TObject) of object;

  { Schritt 2: mehrere Abonnenten statt eines einzelnen TMethod-Zeigers.
    Jeder Abonnent muss sich vor seiner Deaktivierung abbestellen. }
  TSucheZustandListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TSucheZustandEreignis); overload;
    procedure Abbestellen(const AHandler: TSucheZustandEreignis); overload;
    function Enthaelt(const AHandler: TSucheZustandEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AZustand: TSucheZustand);
  end;

  TSucheAktionListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TSucheAktionEreignis); overload;
    procedure Abbestellen(const AHandler: TSucheAktionEreignis); overload;
    function Enthaelt(const AHandler: TSucheAktionEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AAktion: TSucheAktion);
  end;

  TSucheTitelListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TSucheTitelEreignis); overload;
    procedure Abbestellen(const AHandler: TSucheTitelEreignis); overload;
    function Enthaelt(const AHandler: TSucheTitelEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean);
  end;

  TSucheTextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TSucheTextEreignis); overload;
    procedure Abbestellen(const AHandler: TSucheTextEreignis); overload;
    function Enthaelt(const AHandler: TSucheTextEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AText: AnsiString);
  end;

  TSucheQuellenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TSucheQuellenEreignis); overload;
    procedure Abbestellen(const AHandler: TSucheQuellenEreignis); overload;
    function Enthaelt(const AHandler: TSucheQuellenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AQuelle: Pointer);
  end;

  TSucheDoppelklickListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TSucheDoppelklickEreignis); overload;
    procedure Abbestellen(const AHandler: TSucheDoppelklickEreignis); overload;
    function Enthaelt(const AHandler: TSucheDoppelklickEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

implementation

procedure TSucheZustandListe.Abonnieren(const AHandler: TSucheZustandEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheZustandListe.Abbestellen(const AHandler: TSucheZustandEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TSucheZustandListe.Enthaelt(const AHandler: TSucheZustandEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheZustandListe.Melden(Sender: TObject; AZustand: TSucheZustand);
var
  kopie: TMethodListe;
  i: Integer;
  e: TSucheZustandEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AZustand);
    end;
end;

procedure TSucheAktionListe.Abonnieren(const AHandler: TSucheAktionEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheAktionListe.Abbestellen(const AHandler: TSucheAktionEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TSucheAktionListe.Enthaelt(const AHandler: TSucheAktionEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheAktionListe.Melden(Sender: TObject; AAktion: TSucheAktion);
var
  kopie: TMethodListe;
  i: Integer;
  e: TSucheAktionEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AAktion);
    end;
end;

procedure TSucheTitelListe.Abonnieren(const AHandler: TSucheTitelEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheTitelListe.Abbestellen(const AHandler: TSucheTitelEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TSucheTitelListe.Enthaelt(const AHandler: TSucheTitelEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheTitelListe.Melden(Sender: TObject; AArt: TSucheTitelArt;
  const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
  AHatPartner: Boolean);
var
  kopie: TMethodListe;
  i: Integer;
  e: TSucheTitelEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AArt, AName, AVorname, APartnerName, APartnerVorname, AHatPartner);
    end;
end;

procedure TSucheTextListe.Abonnieren(const AHandler: TSucheTextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheTextListe.Abbestellen(const AHandler: TSucheTextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TSucheTextListe.Enthaelt(const AHandler: TSucheTextEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheTextListe.Melden(Sender: TObject; const AText: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TSucheTextEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AText);
    end;
end;

procedure TSucheQuellenListe.Abonnieren(const AHandler: TSucheQuellenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheQuellenListe.Abbestellen(const AHandler: TSucheQuellenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TSucheQuellenListe.Enthaelt(const AHandler: TSucheQuellenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheQuellenListe.Melden(Sender: TObject; AQuelle: Pointer);
var
  kopie: TMethodListe;
  i: Integer;
  e: TSucheQuellenEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AQuelle);
    end;
end;

procedure TSucheDoppelklickListe.Abonnieren(const AHandler: TSucheDoppelklickEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheDoppelklickListe.Abbestellen(const AHandler: TSucheDoppelklickEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TSucheDoppelklickListe.Enthaelt(const AHandler: TSucheDoppelklickEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TSucheDoppelklickListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TSucheDoppelklickEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender);
    end;
end;

end.
