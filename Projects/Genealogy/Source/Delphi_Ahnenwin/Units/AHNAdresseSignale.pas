unit AHNAdresseSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen und Abonnentenlisten der Adresse (W3-Zielarchitektur).

  Diese Unit kennt weder den Host, noch ein ViewModel, noch einen View. Sie
  wird von allen drei Seiten eingebunden, damit keine Seite die andere
  referenzieren muss:

    Host      meldet Titel-Rohdaten (Name, Vorname) --> eigene Liste
    ViewModel abonniert sie, baut den Satz          --> Aktionsliste
    View      abonniert die Aktion und setzt sein Label selbst

  In Gegenrichtung meldet der View den Exit der Ort-Kombo auf seiner eigenen
  Liste; das ViewModel gibt ihn an eine Aktionsliste weiter, auf der der Host
  seinen BDE-Handler (ComboBox4Exit) registriert.

  Payloads bleiben neutral. Abonnenten tragen sich vor ihrer Deaktivierung
  wieder aus. Alle Listen sind TMulticastEreignis-Ableitungen.
-------------------------------------------------------------------------------}

interface

uses
  AHNEreignisListe;

type
  { Host -> ViewModel: nur die Rohdaten des Namens. }
  TAdresseTitelEreignis = procedure(Sender: TObject;
    const AName, AVorname: AnsiString) of object;

  { ViewModel -> View: der fertige Titel. }
  TAdresseTextEreignis = procedure(Sender: TObject;
    const AText: AnsiString) of object;

  { View -> ViewModel -> Host: Exit der Ort-Kombo, Sender bleibt die Kombo. }
  TAdresseOrtExitEreignis = procedure(Sender: TObject) of object;

  TAdresseTitelListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAdresseTitelEreignis); overload;
    procedure Abbestellen(const AHandler: TAdresseTitelEreignis); overload;
    function Enthaelt(const AHandler: TAdresseTitelEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AName, AVorname: AnsiString);
  end;

  TAdresseTextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAdresseTextEreignis); overload;
    procedure Abbestellen(const AHandler: TAdresseTextEreignis); overload;
    function Enthaelt(const AHandler: TAdresseTextEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AText: AnsiString);
  end;

  TAdresseOrtExitListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAdresseOrtExitEreignis); overload;
    procedure Abbestellen(const AHandler: TAdresseOrtExitEreignis); overload;
    function Enthaelt(const AHandler: TAdresseOrtExitEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

implementation

procedure TAdresseTitelListe.Abonnieren(const AHandler: TAdresseTitelEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAdresseTitelListe.Abbestellen(const AHandler: TAdresseTitelEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAdresseTitelListe.Enthaelt(const AHandler: TAdresseTitelEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAdresseTitelListe.Melden(Sender: TObject;
  const AName, AVorname: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAdresseTitelEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AName, AVorname);
    end;
end;

procedure TAdresseTextListe.Abonnieren(const AHandler: TAdresseTextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAdresseTextListe.Abbestellen(const AHandler: TAdresseTextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAdresseTextListe.Enthaelt(const AHandler: TAdresseTextEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAdresseTextListe.Melden(Sender: TObject; const AText: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAdresseTextEreignis;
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

procedure TAdresseOrtExitListe.Abonnieren(const AHandler: TAdresseOrtExitEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAdresseOrtExitListe.Abbestellen(const AHandler: TAdresseOrtExitEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAdresseOrtExitListe.Enthaelt(const AHandler: TAdresseOrtExitEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAdresseOrtExitListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAdresseOrtExitEreignis;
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
