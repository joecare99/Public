unit AHNTextSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen und Abonnentenlisten des Text-Tabs (W3-Zielarchitektur).

  Diese Unit kennt weder den Host, noch ein ViewModel, noch einen View. Sie
  wird von allen drei Seiten eingebunden, damit keine Seite die andere
  referenzieren muss:

    Host      meldet Titel-Rohdaten (Name, Vorname, vier Jahresfelder)
             --> eigene Liste
    ViewModel abonniert sie, baut den Satz    --> Aktionsliste
    View      abonniert die Aktion und setzt sein Label selbst

  Die Gegenrichtung meldet den Memo-Exit des DBMemo1 auf der Liste des Views;
  das ViewModel reicht ihn an eine Aktionsliste weiter, auf der der Host
  seinen BDE-Speicher-Handler (TextMemoVerlassen) registriert. Der Sender
  bleibt das Memo.

  Payloads bleiben neutral. Abonnenten tragen sich vor ihrer Deaktivierung
  wieder aus. Alle Listen sind TMulticastEreignis-Ableitungen.
-------------------------------------------------------------------------------}

interface

uses
  AHNEreignisListe;

type
  { Host -> ViewModel: die sechs Rohdaten des Text-Titels. }
  TTextTitelEreignis = procedure(Sender: TObject; const AName, AVorname,
    AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString) of object;

  { ViewModel -> View: der fertige Titel. }
  TTextTextEreignis = procedure(Sender: TObject;
    const AText: AnsiString) of object;

  { View -> ViewModel -> Host: Memo-Exit, Sender bleibt das Memo. }
  TTextMemoExitEreignis = procedure(Sender: TObject) of object;

  TTextTitelListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TTextTitelEreignis); overload;
    procedure Abbestellen(const AHandler: TTextTitelEreignis); overload;
    function Enthaelt(const ACode, AData: Pointer): Boolean; overload;
    procedure Melden(Sender: TObject; const AName, AVorname, AGebjahr,
      ATaufjahr, AStjahr, ABegjahr: AnsiString);
  end;

  TTextTextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TTextTextEreignis); overload;
    procedure Abbestellen(const AHandler: TTextTextEreignis); overload;
    function Enthaelt(const ACode, AData: Pointer): Boolean; overload;
    procedure Melden(Sender: TObject; const AText: AnsiString);
  end;

  TTextMemoExitListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TTextMemoExitEreignis); overload;
    procedure Abbestellen(const AHandler: TTextMemoExitEreignis); overload;
    function Enthaelt(const ACode, AData: Pointer): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

implementation

procedure TTextTitelListe.Abonnieren(const AHandler: TTextTitelEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TTextTitelListe.Abbestellen(const AHandler: TTextTitelEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TTextTitelListe.Enthaelt(const ACode, AData: Pointer): Boolean;
begin
  Result := inherited Enthaelt(ACode, AData);
end;

procedure TTextTitelListe.Melden(Sender: TObject; const AName, AVorname,
  AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TTextTitelEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AName, AVorname, AGebjahr, ATaufjahr, AStjahr, ABegjahr);
    end;
end;

procedure TTextTextListe.Abonnieren(const AHandler: TTextTextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TTextTextListe.Abbestellen(const AHandler: TTextTextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TTextTextListe.Enthaelt(const ACode, AData: Pointer): Boolean;
begin
  Result := inherited Enthaelt(ACode, AData);
end;

procedure TTextTextListe.Melden(Sender: TObject; const AText: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TTextTextEreignis;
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

procedure TTextMemoExitListe.Abonnieren(const AHandler: TTextMemoExitEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TTextMemoExitListe.Abbestellen(const AHandler: TTextMemoExitEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TTextMemoExitListe.Enthaelt(const ACode, AData: Pointer): Boolean;
begin
  Result := inherited Enthaelt(ACode, AData);
end;

procedure TTextMemoExitListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TTextMemoExitEreignis;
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
