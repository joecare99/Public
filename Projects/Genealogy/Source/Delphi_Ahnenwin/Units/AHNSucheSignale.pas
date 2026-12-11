unit AHNSucheSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen der Suche (W3-Zielarchitektur, Schritt 1).

  Diese Unit kennt weder den Host, noch ein ViewModel, noch einen View.
  Sie wird von allen drei Seiten eingebunden, damit keine Seite die andere
  referenzieren muss:

    Host      meldet Zustandsaenderungen  --> OnSucheZustand
    ViewModel empfaengt sie und meldet    --> OnAktion
    View      empfaengt Aktionen und fuehrt sie aus (SetFocus, ...)
-------------------------------------------------------------------------------}

interface

uses
  AHNEreignisListe;

type
  TSucheZustand = (szGridFokus);
  TSucheZustandEreignis = procedure(Sender: TObject;
    AZustand: TSucheZustand) of object;

  TSucheAktion = (saGridFokusieren);
  TSucheAktionEreignis = procedure(Sender: TObject;
    AAktion: TSucheAktion) of object;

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

end.
