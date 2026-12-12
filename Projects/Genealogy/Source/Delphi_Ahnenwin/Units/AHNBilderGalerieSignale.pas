unit AHNBilderGalerieSignale;

{-------------------------------------------------------------------------------
  Neutrale Ereignistypen und Abonnentenlisten der Bildergalerie
  (W3-Zielarchitektur, Schritt 7).

  Diese Unit kennt weder den Host, noch ein ViewModel, noch einen View. Sie
  wird von allen drei Seiten eingebunden:

    Host      meldet Kontext und Verlassen ueber eigene Listen
    View      meldet den Bildklick ueber seine eigene Liste
    ViewModel abonniert beide, baut Labeltext, Slots und Auswahl und meldet
              Aktionen an den View (Label, Bilder, Leeren, Auswahl, Tausch)
              bzw. an den Host (Rueckfrage, Image1-Refresh)

  Die Frage an den Host ist als Funktion mit Boolean-Ergebnis gefuehrt: der
  alte 1:1-Callback TBilderTauschFragenEvent wird damit kettenneutral und
  behaelt die Ja/Nein-Entscheidung des Originals. Alle Listen sind
  TMulticastEreignis-Ableitungen; Abonnenten tragen sich vor Deaktivierung
  wieder aus. Payloads sind reine Werttypen ohne Komponenten- oder BDE-Bezug.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNEreignisListe;

type
  { Ein geladenes Bild: Slotnummer und Dateiname, ohne TImage-Bezug. }
  TBilderGalerieBild = record
    Slot: Integer;
    Datei: string;
  end;
  TBilderGalerieBildArray = array of TBilderGalerieBild;

  { Welche Beschriftungsfelder die Sicht tatsaechlich schreiben soll. Das
    Original leert beim Eintritt nur Label94/Label98, nach einem Klick
    dagegen alle fuenf - dieser Unterschied bleibt als Feldermenge erhalten. }
  TGalerieLabel = (gl94, gl95, gl96, gl97, gl98);
  TGalerieLabelSet = set of TGalerieLabel;

  TBilderGalerieAuswahl = record
    Label94: AnsiString;
    Label95: AnsiString;
    Label96: AnsiString;
    Label97: AnsiString;
    Label98: AnsiString;
    Felder: TGalerieLabelSet;
  end;

  TBilderGalerieTausch = record
    ErsterSlot: Integer;
    ZweiterSlot: Integer;
    ErsteDatei: string;
    ZweiteDatei: string;
  end;

  { Host -> ViewModel: Rohdaten des aktuellen Personeneintrags. }
  TBilderGalerieKontextEreignis = procedure(Sender: TObject;
    const ADatenPfad: string; ANummer: Integer;
    const ANachname, AVorname: AnsiString) of object;

  { Host -> ViewModel: der Tab wird verlassen. }
  TBilderGalerieVerlassenEreignis = procedure(Sender: TObject) of object;

  { View -> ViewModel: ein Bildslot wurde angeklickt. Der View loest den
    Sender auf und meldet Slotnummer und Datei (Hint) als Rohdaten; der
    Sender der Meldung bleibt wie im alten Callback der Frame. }
  TBilderGalerieKlickEreignis = procedure(Sender: TObject;
    ANummer: Integer; const ADatei: string) of object;

  { ViewModel -> View: fertiger Ueberschriftentext fuer Label72. }
  TBilderGalerieTextEreignis = procedure(Sender: TObject;
    const AText: AnsiString) of object;

  { ViewModel -> View: die fertige Menge sichtbarer Bilddateien. }
  TBilderGalerieBilderEreignis = procedure(Sender: TObject;
    const ABilder: TBilderGalerieBildArray) of object;

  { ViewModel -> View: Bilder 2..25 leeren (Image26 bleibt). }
  TBilderGalerieLeerenEreignis = procedure(Sender: TObject) of object;

  { ViewModel -> View: die zu schreibenden Auswahl-Beschriftungen. }
  TBilderGalerieAuswahlEreignis = procedure(Sender: TObject;
    const AAuswahl: TBilderGalerieAuswahl) of object;

  { ViewModel -> View: zwei Bilder in der Originalreihenfolge umschreiben. }
  TBilderGalerieTauschEreignis = procedure(Sender: TObject;
    const ATausch: TBilderGalerieTausch) of object;

  { ViewModel -> Host: Rueckfrage mit Ja/Nein-Entscheidung. }
  TBilderGalerieFrageEreignis = function(Sender: TObject;
    const AFrage: string): Boolean of object;

  { ViewModel -> Host: Image1 aus der gegebenen Datei aktualisieren. }
  TBilderGalerieAnzeigeEreignis = procedure(Sender: TObject;
    const ADatei: string) of object;

  TBilderGalerieKontextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieKontextEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieKontextEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieKontextEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const ADatenPfad: string; ANummer: Integer;
      const ANachname, AVorname: AnsiString);
  end;

  TBilderGalerieVerlassenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieVerlassenEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieVerlassenEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieVerlassenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

  TBilderGalerieKlickListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieKlickEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieKlickEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieKlickEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; ANummer: Integer; const ADatei: string);
  end;

  TBilderGalerieTextListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieTextEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieTextEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieTextEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AText: AnsiString);
  end;

  TBilderGalerieBilderListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieBilderEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieBilderEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieBilderEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const ABilder: TBilderGalerieBildArray);
  end;

  TBilderGalerieLeerenListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieLeerenEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieLeerenEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieLeerenEreignis): Boolean; overload;
    procedure Melden(Sender: TObject);
  end;

  TBilderGalerieAuswahlListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieAuswahlEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieAuswahlEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieAuswahlEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const AAuswahl: TBilderGalerieAuswahl);
  end;

  TBilderGalerieTauschListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieTauschEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieTauschEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieTauschEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const ATausch: TBilderGalerieTausch);
  end;

  TBilderGalerieFrageListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieFrageEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieFrageEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieFrageEreignis): Boolean; overload;
    { Es gibt genau eine Entscheidung: der erste gueltige Abonnent antwortet;
      ohne Abonnent bleibt die Antwort False (Original: Auswahl zuruecksetzen). }
    function Melden(Sender: TObject; const AFrage: string): Boolean;
  end;

  TBilderGalerieAnzeigeListe = class(TMulticastEreignis)
  public
    procedure Abonnieren(const AHandler: TBilderGalerieAnzeigeEreignis); overload;
    procedure Abbestellen(const AHandler: TBilderGalerieAnzeigeEreignis); overload;
    function Enthaelt(const AHandler: TBilderGalerieAnzeigeEreignis): Boolean; overload;
    procedure Melden(Sender: TObject; const ADatei: string);
  end;

implementation

procedure TBilderGalerieKontextListe.Abonnieren(const AHandler: TBilderGalerieKontextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieKontextListe.Abbestellen(const AHandler: TBilderGalerieKontextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieKontextListe.Enthaelt(const AHandler: TBilderGalerieKontextEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieKontextListe.Melden(Sender: TObject;
  const ADatenPfad: string; ANummer: Integer;
  const ANachname, AVorname: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieKontextEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ADatenPfad, ANummer, ANachname, AVorname);
    end;
end;

procedure TBilderGalerieVerlassenListe.Abonnieren(const AHandler: TBilderGalerieVerlassenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieVerlassenListe.Abbestellen(const AHandler: TBilderGalerieVerlassenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieVerlassenListe.Enthaelt(const AHandler: TBilderGalerieVerlassenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieVerlassenListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieVerlassenEreignis;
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

procedure TBilderGalerieKlickListe.Abonnieren(const AHandler: TBilderGalerieKlickEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieKlickListe.Abbestellen(const AHandler: TBilderGalerieKlickEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieKlickListe.Enthaelt(const AHandler: TBilderGalerieKlickEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieKlickListe.Melden(Sender: TObject; ANummer: Integer;
  const ADatei: string);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieKlickEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ANummer, ADatei);
    end;
end;

procedure TBilderGalerieTextListe.Abonnieren(const AHandler: TBilderGalerieTextEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieTextListe.Abbestellen(const AHandler: TBilderGalerieTextEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieTextListe.Enthaelt(const AHandler: TBilderGalerieTextEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieTextListe.Melden(Sender: TObject; const AText: AnsiString);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieTextEreignis;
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

procedure TBilderGalerieBilderListe.Abonnieren(const AHandler: TBilderGalerieBilderEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieBilderListe.Abbestellen(const AHandler: TBilderGalerieBilderEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieBilderListe.Enthaelt(const AHandler: TBilderGalerieBilderEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieBilderListe.Melden(Sender: TObject;
  const ABilder: TBilderGalerieBildArray);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieBilderEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ABilder);
    end;
end;

procedure TBilderGalerieLeerenListe.Abonnieren(const AHandler: TBilderGalerieLeerenEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieLeerenListe.Abbestellen(const AHandler: TBilderGalerieLeerenEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieLeerenListe.Enthaelt(const AHandler: TBilderGalerieLeerenEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieLeerenListe.Melden(Sender: TObject);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieLeerenEreignis;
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

procedure TBilderGalerieAuswahlListe.Abonnieren(const AHandler: TBilderGalerieAuswahlEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieAuswahlListe.Abbestellen(const AHandler: TBilderGalerieAuswahlEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieAuswahlListe.Enthaelt(const AHandler: TBilderGalerieAuswahlEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieAuswahlListe.Melden(Sender: TObject;
  const AAuswahl: TBilderGalerieAuswahl);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieAuswahlEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, AAuswahl);
    end;
end;

procedure TBilderGalerieTauschListe.Abonnieren(const AHandler: TBilderGalerieTauschEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieTauschListe.Abbestellen(const AHandler: TBilderGalerieTauschEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieTauschListe.Enthaelt(const AHandler: TBilderGalerieTauschEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieTauschListe.Melden(Sender: TObject;
  const ATausch: TBilderGalerieTausch);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieTauschEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ATausch);
    end;
end;

procedure TBilderGalerieFrageListe.Abonnieren(const AHandler: TBilderGalerieFrageEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieFrageListe.Abbestellen(const AHandler: TBilderGalerieFrageEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieFrageListe.Enthaelt(const AHandler: TBilderGalerieFrageEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieFrageListe.Melden(Sender: TObject;
  const AFrage: string): Boolean;
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieFrageEreignis;
begin
  Result := False;
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      Result := e(Sender, AFrage);
      Exit;
    end;
end;

procedure TBilderGalerieAnzeigeListe.Abonnieren(const AHandler: TBilderGalerieAnzeigeEreignis);
begin
  inherited Abonnieren(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieAnzeigeListe.Abbestellen(const AHandler: TBilderGalerieAnzeigeEreignis);
begin
  inherited Abbestellen(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

function TBilderGalerieAnzeigeListe.Enthaelt(const AHandler: TBilderGalerieAnzeigeEreignis): Boolean;
begin
  Result := inherited Enthaelt(TMethod(AHandler).Code, TMethod(AHandler).Data);
end;

procedure TBilderGalerieAnzeigeListe.Melden(Sender: TObject; const ADatei: string);
var
  kopie: TMethodListe;
  i: Integer;
  e: TBilderGalerieAnzeigeEreignis;
begin
  kopie := HandlerKopie;
  for i := 0 to High(kopie) do
    if (kopie[i].Code <> nil) and (kopie[i].Data <> nil) then
    begin
      TMethod(e).Code := kopie[i].Code;
      TMethod(e).Data := kopie[i].Data;
      e(Sender, ADatei);
    end;
end;

end.
