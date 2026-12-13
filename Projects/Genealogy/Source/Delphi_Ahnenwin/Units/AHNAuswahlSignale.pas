unit AHNAuswahlSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen und Abonnentenlisten des Auswahl-Tabs.

  Bewusste Abweichung vom Original (2026-12-13): TForm1.TabSheet1Show und
  TabSheet1MouseDown oeffneten dort den skalierten Modal-Dialog Form3
  (Auswahl, 00583D74/0060EAF0). Die beiden Editfelder und der suchen-Button
  liegen jetzt dauerhaft in einem 40 px hohen Panel des Auswahl-Frames.
  Form3 bleibt fuer die uebrigen ShowModal-Aufrufer unveraendert.

  Diese Unit kennt weder Host, ViewModel noch View. Sie wird von allen drei
  Seiten eingebunden, damit keine Seite die andere referenzieren muss:

    Host      meldet Aktivierung und Escape --> eigene Listen
    ViewModel baut den Suchauftrag          --> Aktionslisten
    View      meldet Suche/Klick/Taste      --> eigene Listen
              und fuehrt die Aktionen selbst aus

  Payloads bleiben neutral (AnsiString, Integer, Word, Records, Pointer).
  Abonnenten tragen sich vor ihrer Deaktivierung wieder aus.
-------------------------------------------------------------------------------}

interface

uses
  AHNEreignisListe;

const
  { Original: DataModule2.Table9.IndexName := 'geba' (TabSheet1Show). }
  AUSWAHL_INDEX_NAME = 'geba';

type
  { Wer die Suche ausgeloest hat. Nur der Exit des ersten Edits prueft im
    Original ausschliesslich auf eine Zahl; die zwei anderen Wege loesen
    immer eine Suche aus. }
  TAuswahlSuchQuelle = (asqButton, asqNameExit, asqVornameExit);

  { asaKein: das Original verlaesst btnSuchenClick ohne Wirkung. }
  TAuswahlSuchart = (asaKein, asaNummer, asaName);

  TAuswahlSuchbegriff = record
    Quelle: TAuswahlSuchQuelle;
    NameOderNummer: AnsiString;
    Vorname: AnsiString;
  end;

  TAuswahlSuchauftrag = record
    Art: TAuswahlSuchart;
    Nummer: Integer;
    Name: AnsiString;
    Vorname: AnsiString;
    { edtNameOderNummerExit schreibt zusaetzlich gIntWert14. }
    SetzeNummer: Boolean;
  end;

  TAuswahlAktivEreignis = procedure(Sender: TObject) of object;
  TAuswahlSuchEreignis = procedure(Sender: TObject;
    const ABegriff: TAuswahlSuchbegriff) of object;
  TAuswahlNummerEreignis = procedure(Sender: TObject; ANummer: Integer) of object;
  TAuswahlBuchstabeEreignis = procedure(Sender: TObject; AKey: Word) of object;
  TAuswahlFelderEreignis = procedure(Sender: TObject;
    const AName, AVorname: AnsiString) of object;
  TAuswahlSuchauftragEreignis = procedure(Sender: TObject;
    const AAuftrag: TAuswahlSuchauftrag) of object;

  TAuswahlAktivListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAuswahlAktivEreignis); overload;
    procedure Abbestellen(const AHandler: TAuswahlAktivEreignis); overload;
    function Enthaelt(const AHandler: TAuswahlAktivEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

  TAuswahlSuchListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAuswahlSuchEreignis); overload;
    procedure Abbestellen(const AHandler: TAuswahlSuchEreignis); overload;
    function Enthaelt(const AHandler: TAuswahlSuchEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const ABegriff: TAuswahlSuchbegriff);
  end;

  TAuswahlNummerListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAuswahlNummerEreignis); overload;
    procedure Abbestellen(const AHandler: TAuswahlNummerEreignis); overload;
    function Enthaelt(const AHandler: TAuswahlNummerEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; ANummer: Integer);
  end;

  TAuswahlBuchstabenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAuswahlBuchstabeEreignis); overload;
    procedure Abbestellen(const AHandler: TAuswahlBuchstabeEreignis); overload;
    function Enthaelt(const AHandler: TAuswahlBuchstabeEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AKey: Word);
  end;

  TAuswahlFelderListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAuswahlFelderEreignis); overload;
    procedure Abbestellen(const AHandler: TAuswahlFelderEreignis); overload;
    function Enthaelt(const AHandler: TAuswahlFelderEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AName, AVorname: AnsiString);
  end;

  TAuswahlSuchauftragListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TAuswahlSuchauftragEreignis); overload;
    procedure Abbestellen(const AHandler: TAuswahlSuchauftragEreignis); overload;
    function Enthaelt(const AHandler: TAuswahlSuchauftragEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AAuftrag: TAuswahlSuchauftrag);
  end;

implementation

procedure TAuswahlAktivListe.Abonnieren(const AHandler: TAuswahlAktivEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlAktivListe.Abbestellen(const AHandler: TAuswahlAktivEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAuswahlAktivListe.Enthaelt(const AHandler: TAuswahlAktivEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlAktivListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAuswahlAktivEreignis;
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

procedure TAuswahlSuchListe.Abonnieren(const AHandler: TAuswahlSuchEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlSuchListe.Abbestellen(const AHandler: TAuswahlSuchEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAuswahlSuchListe.Enthaelt(const AHandler: TAuswahlSuchEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlSuchListe.Melden(Sender: TObject;
  const ABegriff: TAuswahlSuchbegriff);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAuswahlSuchEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ABegriff);
    end;
end;

procedure TAuswahlNummerListe.Abonnieren(const AHandler: TAuswahlNummerEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlNummerListe.Abbestellen(const AHandler: TAuswahlNummerEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAuswahlNummerListe.Enthaelt(const AHandler: TAuswahlNummerEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlNummerListe.Melden(Sender: TObject; ANummer: Integer);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAuswahlNummerEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ANummer);
    end;
end;

procedure TAuswahlBuchstabenListe.Abonnieren(
  const AHandler: TAuswahlBuchstabeEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlBuchstabenListe.Abbestellen(
  const AHandler: TAuswahlBuchstabeEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAuswahlBuchstabenListe.Enthaelt(
  const AHandler: TAuswahlBuchstabeEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlBuchstabenListe.Melden(Sender: TObject; AKey: Word);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAuswahlBuchstabeEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AKey);
    end;
end;

procedure TAuswahlFelderListe.Abonnieren(const AHandler: TAuswahlFelderEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlFelderListe.Abbestellen(const AHandler: TAuswahlFelderEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAuswahlFelderListe.Enthaelt(const AHandler: TAuswahlFelderEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlFelderListe.Melden(Sender: TObject;
  const AName, AVorname: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAuswahlFelderEreignis;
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

procedure TAuswahlSuchauftragListe.Abonnieren(
  const AHandler: TAuswahlSuchauftragEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlSuchauftragListe.Abbestellen(
  const AHandler: TAuswahlSuchauftragEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TAuswahlSuchauftragListe.Enthaelt(
  const AHandler: TAuswahlSuchauftragEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TAuswahlSuchauftragListe.Melden(Sender: TObject;
  const AAuftrag: TAuswahlSuchauftrag);
var
  kopie: TMethodListe;
  i: Integer;
  e: TAuswahlSuchauftragEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AAuftrag);
    end;
end;

end.
