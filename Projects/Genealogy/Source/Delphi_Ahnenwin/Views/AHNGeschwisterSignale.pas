unit AHNGeschwisterSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen und Abonnentenlisten des Geschwister-Tabs
  (W3-Zielarchitektur, Schritt 6).

  Diese Unit kennt weder den Host, noch ein ViewModel, noch einen View. Sie
  wird von allen drei Seiten eingebunden, damit keine Seite die andere
  referenzieren muss:

    Host      meldet Titel-Rohdaten und Zeilen-Rohdaten ueber eigene Listen
    ViewModel abonniert sie, baut Satz, Zeile und Kennung
              --> Aktionslisten
    View      abonniert die Aktionen und fuehrt sie selbst aus
              (Label, Gitter, Spalten, Zeilenhoehe); die Auswahl einer
              Geschwisterperson geht direkt ueber IGeschwisterAktionen.

  Die Aufrufe `TGeschwisterViewModel.NummernKette` bleiben neutralisiert:
  die Kette aus 'NNNNNN*'-Stuecken ist reiner Host-Algorithmus und wird hier
  als Funktion gefuehrt (005D3148, genauso wie SUCHE_INDEX_NAME). Der Host
  benutzt diese Funktion direkt und kennt kein ViewModel.

  Das Datensatz-Record TGeschwisterZeile steht hier, damit VM und View es
  teilen koennen, ohne einander zu kennen; es ist reiner Wertetyp.

  Payloads bleiben neutral. VM-Abonnenten tragen sich vor ihrer
  Deaktivierung wieder aus. Die acht Listen sind TMulticastEreignis-Ableitungen.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNEreignisListe, AHNHelpers,
  AHNPersonenEntwurfVM;

type
  { Senderloser Vertrag fuer die Auswahl einer Geschwisterperson. }
  IGeschwisterAktionen = interface(IInterface)
    ['{808D7613-C606-4729-8579-778D5231BF1A}']
    procedure GeschwisterAuswaehlen(ANummer: Integer);
    procedure BruderEntwurfBeginnen;
    procedure SchwesterEntwurfBeginnen;
  end;

  { Zeile des Geschwister-Gitters. Reiner Wertetyp ohne Zeiger. }
  TGeschwisterZeile = record
    Nummer: AnsiString;
    Name: AnsiString;
    Geburt: AnsiString;
    Sterben: AnsiString;
  end;

  { Host -> ViewModel: die acht Rohdaten des Titels (Name/Vorname plus
    Geburts- und Taufdatum als Tag/Monat/Jahr) und die Tab-Breite, mit der
    die Original-Zentrierung rechnen darf. }
  TGeschwisterTitelEreignis = procedure(Sender: TObject;
    const AName, AVorname, AGebtag, AGebmonat, AGebjahr, ATauftag,
    ATaufmonat, ATaufjahr: AnsiString; AKontextBreite: Integer) of object;

  { ViewModel -> View: der fertige Titel plus die (unveraenderte) Kontextbreite. }
  TGeschwisterTextEreignis = procedure(Sender: TObject;
    const AText: AnsiString; AKontextBreite: Integer) of object;

  { Host -> ViewModel und ViewModel -> View: das Gitter wird geleert. }
  TGeschwisterLeerenEreignis = procedure(Sender: TObject) of object;

  { Host -> ViewModel: eine 1-basierte Zielzeile des Tabellen8-Zeichensatzes
    plus die Kenngroessen der Originalregel: AArt ('vater'/'mutter'/'S'),
    AMutter, AGeschwVater, AGeschwMutter und der aktuelle Kennungsstring.
    Fuer die 'S'-Zeilen der TabSheet5Enter ist der Kennungsstring
    jeweils der Literal 'S'. Fuer die geschw-Zeilen bleibt AAktuell
    ohne Rolle - die VM-Regel überschreibt ihn immer bei vater/mutter
    frisch; der Original-Host trug den Kennungsstring nur als
    Zustaendigkeit durch. }
  TGeschwisterZeilenEreignis = procedure(Sender: TObject; AZeile: Integer;
    ANummer: Integer; const AName, AVorname, ANamex, ABeruf, ALebensort,
    AGebort, AStort, AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
    const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
    const AAktuell: AnsiString) of object;

  { ViewModel -> View: die aufgebaute Zeile samt der vom ViewModel
    festgelegten Kennung. }
  TGeschwisterZeilenAktionEreignis = procedure(Sender: TObject;
    AZeile: Integer; const AZeilenDaten: TGeschwisterZeile;
    const AKennung: AnsiString) of object;

  { Host -> ViewModel und ViewModel -> View: Gitter-Geometrie. }
  TGeschwisterSkalierenEreignis = procedure(Sender: TObject;
    AFaktor: Double) of object;
  TGeschwisterZeilenhoeheEreignis = procedure(Sender: TObject;
    AHoehe: Integer) of object;
  TGeschwisterSpaltenbreitenEreignis = procedure(Sender: TObject) of object;

  TGeschwisterTitelListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterTitelEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterTitelEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterTitelEreignis): Boolean; overload;
    procedure Melden(Sender: TObject;
      const AName, AVorname, AGebtag, AGebmonat, AGebjahr, ATauftag,
      ATaufmonat, ATaufjahr: AnsiString; AKontextBreite: Integer);
  end;

  TGeschwisterTextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterTextEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterTextEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterTextEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AText: AnsiString;
      AKontextBreite: Integer);
  end;

  TGeschwisterLeerenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterLeerenEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterLeerenEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterLeerenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

  TGeschwisterZeilenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterZeilenEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterZeilenEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterZeilenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AZeile: Integer; ANummer: Integer;
      const AName, AVorname, ANamex, ABeruf, ALebensort, AGebort, AStort,
      AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
      const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
      const AAktuell: AnsiString);
  end;

  TGeschwisterZeilenAktionenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterZeilenAktionEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterZeilenAktionEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterZeilenAktionEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AZeile: Integer;
      const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
  end;

  TGeschwisterSkalierenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterSkalierenEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterSkalierenEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterSkalierenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AFaktor: Double);
  end;

  TGeschwisterZeilenhoeheListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterZeilenhoeheEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterZeilenhoeheEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterZeilenhoeheEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; AHoehe: Integer);
  end;

  TGeschwisterSpaltenbreitenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TGeschwisterSpaltenbreitenEreignis); overload;
    procedure Abbestellen(const AHandler: TGeschwisterSpaltenbreitenEreignis); overload;
    function Enthaelt(const AHandler: TGeschwisterSpaltenbreitenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

{ 005D3148: '#NNNNNN*'-Anhaengsel genau einmal. Der Host benutzt die Kette
  als Algorithmenzustand (Länge/6, Copy an 6); das Verketten selbst ist
  rein numerisch und hat kein Format auf dem Gitter. }
function AnhaengeNummerKette(ANummer: Integer; const AKette: AnsiString): AnsiString;

implementation

procedure TGeschwisterTitelListe.Abonnieren(const AHandler: TGeschwisterTitelEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterTitelListe.Abbestellen(const AHandler: TGeschwisterTitelEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterTitelListe.Enthaelt(const AHandler: TGeschwisterTitelEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterTitelListe.Melden(Sender: TObject;
  const AName, AVorname, AGebtag, AGebmonat, AGebjahr, ATauftag, ATaufmonat,
  ATaufjahr: AnsiString; AKontextBreite: Integer);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterTitelEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AName, AVorname, AGebtag, AGebmonat, AGebjahr, ATauftag,
        ATaufmonat, ATaufjahr, AKontextBreite);
    end;
end;

procedure TGeschwisterTextListe.Abonnieren(const AHandler: TGeschwisterTextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterTextListe.Abbestellen(const AHandler: TGeschwisterTextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterTextListe.Enthaelt(const AHandler: TGeschwisterTextEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterTextListe.Melden(Sender: TObject;
  const AText: AnsiString; AKontextBreite: Integer);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterTextEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AText, AKontextBreite);
    end;
end;

procedure TGeschwisterLeerenListe.Abonnieren(const AHandler: TGeschwisterLeerenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterLeerenListe.Abbestellen(const AHandler: TGeschwisterLeerenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterLeerenListe.Enthaelt(const AHandler: TGeschwisterLeerenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterLeerenListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterLeerenEreignis;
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

procedure TGeschwisterZeilenListe.Abonnieren(const AHandler: TGeschwisterZeilenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterZeilenListe.Abbestellen(const AHandler: TGeschwisterZeilenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterZeilenListe.Enthaelt(const AHandler: TGeschwisterZeilenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterZeilenListe.Melden(Sender: TObject; AZeile: Integer;
  ANummer: Integer; const AName, AVorname, ANamex, ABeruf, ALebensort,
  AGebort, AStort, AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
  const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
  const AAktuell: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterZeilenEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AZeile, ANummer, AName, AVorname, ANamex, ABeruf, ALebensort,
        AGebort, AStort, AGebjahr, ATaufjahr, AStjahr, ABegjahr, AArt, AMutter,
        AGeschwVater, AGeschwMutter, AAktuell);
    end;
end;

procedure TGeschwisterZeilenAktionenListe.Abonnieren(const AHandler: TGeschwisterZeilenAktionEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterZeilenAktionenListe.Abbestellen(const AHandler: TGeschwisterZeilenAktionEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterZeilenAktionenListe.Enthaelt(const AHandler: TGeschwisterZeilenAktionEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterZeilenAktionenListe.Melden(Sender: TObject;
  AZeile: Integer; const AZeilenDaten: TGeschwisterZeile;
  const AKennung: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterZeilenAktionEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AZeile, AZeilenDaten, AKennung);
    end;
end;

procedure TGeschwisterSkalierenListe.Abonnieren(const AHandler: TGeschwisterSkalierenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterSkalierenListe.Abbestellen(const AHandler: TGeschwisterSkalierenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterSkalierenListe.Enthaelt(const AHandler: TGeschwisterSkalierenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterSkalierenListe.Melden(Sender: TObject;
  AFaktor: Double);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterSkalierenEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AFaktor);
    end;
end;

procedure TGeschwisterZeilenhoeheListe.Abonnieren(const AHandler: TGeschwisterZeilenhoeheEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterZeilenhoeheListe.Abbestellen(const AHandler: TGeschwisterZeilenhoeheEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterZeilenhoeheListe.Enthaelt(const AHandler: TGeschwisterZeilenhoeheEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterZeilenhoeheListe.Melden(Sender: TObject;
  AHoehe: Integer);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterZeilenhoeheEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AHoehe);
    end;
end;

procedure TGeschwisterSpaltenbreitenListe.Abonnieren(const AHandler: TGeschwisterSpaltenbreitenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterSpaltenbreitenListe.Abbestellen(const AHandler: TGeschwisterSpaltenbreitenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TGeschwisterSpaltenbreitenListe.Enthaelt(const AHandler: TGeschwisterSpaltenbreitenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TGeschwisterSpaltenbreitenListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TGeschwisterSpaltenbreitenEreignis;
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

function AnhaengeNummerKette(ANummer: Integer; const AKette: AnsiString): AnsiString;
var
  s: AnsiString;
begin
  { Original geschw/005E683C: six digits plus '*', appended only once. }
  Result := AKette;
  if ANummer <= 0 then
    Exit;
  s := Zahl6(ANummer) + '*';
  if Pos(s, Result) = 0 then
    Result := Result + s;
end;

end.
