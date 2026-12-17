unit AHNEheSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen, Werttypen und Abonnentenlisten des Ehe-Tabs
  (W3-Zielarchitektur). Diese Unit kennt weder den Host, noch ein ViewModel,
  noch den View; alle drei Seiten binden sie ein.

    Host      meldet Titel-Rohdaten und die Rohzeilen der Verbindungen
              --> eigene Listen
    ViewModel baut Titel und die Zeilen fuer das Partner-Gitter
              --> Aktionslisten
    View      setzt Label und Gitter selbst; meldet Partnerauswahl und
              Feld-Exits direkt ueber IEheAktionen.

  VM-Abonnenten tragen sich vor ihrer Deaktivierung wieder aus; alle Listen sind
  TMulticastEreignis-Ableitungen und benachrichtigen auf einer Handlerkopie.
-------------------------------------------------------------------------------}

interface

uses
  AHNEreignisListe;

type
  { Senderlose fachliche Feld-Exits. Die Unterscheidung der Ort-/Quellenfelder
    ersetzt den bisherigen VCL-Sender im Host-Dispatcher. }
  TEheAktion = (eaHjahrExit, eaSajahrExit, eaSchjahrExit, eaVerbindExit,
    eaOrtExit, eaQuelleExit, eaHeiratsortExit, eaStandesamtortExit,
    eaScheidungsortExit, eaHeiratsquelleExit, eaStandesamtsquelleExit,
    eaScheidungsquelleExit);

  IEheAktionen = interface(IInterface)
    ['{94F4EE92-F059-4513-BB0C-63E4C393DCAD}']
    procedure VerbindungAuswaehlen(APartnerNummer: Integer);
    procedure EheFeldVerlassen(AAktion: TEheAktion);
  end;

  { Eine Rohzeile des Verbindungs-Gitters: Spalten 0..5 von StringGrid1. }
  TEheZeile = record
    Nummer: Integer;
    Spalte: array[0..5] of AnsiString;
  end;
  TEheZeilen = array of TEheZeile;

  TEheTitelEreignis = procedure(Sender: TObject;
    const AName, AVorname: AnsiString) of object;

  TEheTextEreignis = procedure(Sender: TObject; const AText: AnsiString) of object;

  TEheZeilenEreignis = procedure(Sender: TObject;
    const AZeilen: TEheZeilen) of object;

  TEheTitelListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TEheTitelEreignis); overload;
    procedure Abbestellen(const AHandler: TEheTitelEreignis); overload;
    function Enthaelt(const AHandler: TEheTitelEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AName, AVorname: AnsiString);
  end;

  TEheTextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TEheTextEreignis); overload;
    procedure Abbestellen(const AHandler: TEheTextEreignis); overload;
    function Enthaelt(const AHandler: TEheTextEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AText: AnsiString);
  end;

  TEheZeilenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TEheZeilenEreignis); overload;
    procedure Abbestellen(const AHandler: TEheZeilenEreignis); overload;
    function Enthaelt(const AHandler: TEheZeilenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AZeilen: TEheZeilen);
  end;

implementation

procedure TEheTitelListe.Abonnieren(const AHandler: TEheTitelEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TEheTitelListe.Abbestellen(const AHandler: TEheTitelEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TEheTitelListe.Enthaelt(const AHandler: TEheTitelEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TEheTitelListe.Melden(Sender: TObject;
  const AName, AVorname: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TEheTitelEreignis;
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

procedure TEheTextListe.Abonnieren(const AHandler: TEheTextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TEheTextListe.Abbestellen(const AHandler: TEheTextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TEheTextListe.Enthaelt(const AHandler: TEheTextEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TEheTextListe.Melden(Sender: TObject; const AText: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TEheTextEreignis;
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

procedure TEheZeilenListe.Abonnieren(const AHandler: TEheZeilenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TEheZeilenListe.Abbestellen(const AHandler: TEheZeilenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TEheZeilenListe.Enthaelt(const AHandler: TEheZeilenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TEheZeilenListe.Melden(Sender: TObject; const AZeilen: TEheZeilen);
var
  kopie: TMethodListe;
  i: Integer;
  e: TEheZeilenEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AZeilen);
    end;
end;

end.
