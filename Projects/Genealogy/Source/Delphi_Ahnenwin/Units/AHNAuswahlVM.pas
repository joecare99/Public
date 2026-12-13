unit AHNAuswahlVM;

{-------------------------------------------------------------------------------
  Bewusste Abweichung vom Original (2026-12-13): reine Regeln des
  Auswahl-Filters. Der Modal-Dialog Form3 (00583D74) wird im Tab-Pfad durch
  das Inline-Panel ersetzt; die Fachregeln des Originals bleiben erhalten:

    - Zahl > 0   -> Table9.IndexName = '', FindKey([n])
    - Name       -> IndexName 'geba', FindNearest([Name, Vorname])
    - nur der Exit des ersten Edits reagiert auf Nicht-Zahlen nicht
    - edtNameOderNummerExit schreibt zusaetzlich gIntWert14

  Keine Controls, Forms, BDE oder globalen Variablen. Das ViewModel kennt
  den View nicht; es meldet Aktionen ueber Abonnentenlisten. Der Host fuehrt
  die BDE-Schritte aus, der View setzt Felder, Fokus und Grid-Refresh.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, AHNViewModel, AHNHelpers, AHNAuswahlSignale;

type
  TAuswahlViewModel = class(TViewModelBase)
  private
    FAktivQuelle: TAuswahlAktivListe;
    FEscapeQuelle: TAuswahlAktivListe;
    FSuchQuelle: TAuswahlSuchListe;
    FNummerQuelle: TAuswahlNummerListe;
    FBuchstabenQuelle: TAuswahlBuchstabenListe;
    FFelderAktion: TAuswahlFelderListe;
    FFokusAktion: TAuswahlAktivListe;
    FGridAktion: TAuswahlAktivListe;
    FEscapeAktion: TAuswahlAktivListe;
    FAuftragAktion: TAuswahlSuchauftragListe;
    FNummerAktion: TAuswahlNummerListe;
    FBuchstabenAktion: TAuswahlBuchstabenListe;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel }
    procedure AktivEingetroffen(Sender: TObject);
    procedure EscapeEingetroffen(Sender: TObject);
    { View -> ViewModel }
    procedure SucheEingetroffen(Sender: TObject;
      const ABegriff: TAuswahlSuchbegriff);
    procedure NummerEingetroffen(Sender: TObject; ANummer: Integer);
    procedure BuchstabeEingetroffen(Sender: TObject; AKey: Word);
    { Abonnement fremder Listen; Abbestellung vor der Deaktivierung. }
    procedure AbonniereAktiv(AQuelle: TAuswahlAktivListe);
    procedure AbonniereEscape(AQuelle: TAuswahlAktivListe);
    procedure AbonniereSuche(AQuelle: TAuswahlSuchListe);
    procedure AbonniereNummer(AQuelle: TAuswahlNummerListe);
    procedure AbonniereBuchstaben(AQuelle: TAuswahlBuchstabenListe);
    { Reine Regeln, ohne Host/View/BDE. }
    class function Namensteil(const AText: AnsiString): AnsiString; static;
    class function SuchauftragAus(
      const ABegriff: TAuswahlSuchbegriff): TAuswahlSuchauftrag; static;
    { ViewModel -> View bzw. Host }
    property AktionFelder: TAuswahlFelderListe read FFelderAktion;
    property AktionFokus: TAuswahlAktivListe read FFokusAktion;
    property AktionGrid: TAuswahlAktivListe read FGridAktion;
    property AktionEscape: TAuswahlAktivListe read FEscapeAktion;
    property AktionSuchauftraege: TAuswahlSuchauftragListe read FAuftragAktion;
    property AktionUebernahmen: TAuswahlNummerListe read FNummerAktion;
    property AktionBuchstaben: TAuswahlBuchstabenListe read FBuchstabenAktion;
  end;

implementation

constructor TAuswahlViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FFelderAktion := TAuswahlFelderListe.Create;
  FFokusAktion := TAuswahlAktivListe.Create;
  FGridAktion := TAuswahlAktivListe.Create;
  FEscapeAktion := TAuswahlAktivListe.Create;
  FAuftragAktion := TAuswahlSuchauftragListe.Create;
  FNummerAktion := TAuswahlNummerListe.Create;
  FBuchstabenAktion := TAuswahlBuchstabenListe.Create;
end;

destructor TAuswahlViewModel.Destroy;
begin
  if Assigned(FAktivQuelle) then FAktivQuelle.Abbestellen(AktivEingetroffen);
  if Assigned(FEscapeQuelle) then FEscapeQuelle.Abbestellen(EscapeEingetroffen);
  if Assigned(FSuchQuelle) then FSuchQuelle.Abbestellen(SucheEingetroffen);
  if Assigned(FNummerQuelle) then FNummerQuelle.Abbestellen(NummerEingetroffen);
  if Assigned(FBuchstabenQuelle) then
    FBuchstabenQuelle.Abbestellen(BuchstabeEingetroffen);
  FBuchstabenAktion.Free;
  FNummerAktion.Free;
  FAuftragAktion.Free;
  FEscapeAktion.Free;
  FGridAktion.Free;
  FFokusAktion.Free;
  FFelderAktion.Free;
  inherited Destroy;
end;

procedure TAuswahlViewModel.AbonniereAktiv(AQuelle: TAuswahlAktivListe);
begin
  if Assigned(FAktivQuelle) then FAktivQuelle.Abbestellen(AktivEingetroffen);
  FAktivQuelle := AQuelle;
  if Assigned(FAktivQuelle) then FAktivQuelle.Abonnieren(AktivEingetroffen);
end;

procedure TAuswahlViewModel.AbonniereEscape(AQuelle: TAuswahlAktivListe);
begin
  if Assigned(FEscapeQuelle) then FEscapeQuelle.Abbestellen(EscapeEingetroffen);
  FEscapeQuelle := AQuelle;
  if Assigned(FEscapeQuelle) then FEscapeQuelle.Abonnieren(EscapeEingetroffen);
end;

procedure TAuswahlViewModel.AbonniereSuche(AQuelle: TAuswahlSuchListe);
begin
  if Assigned(FSuchQuelle) then FSuchQuelle.Abbestellen(SucheEingetroffen);
  FSuchQuelle := AQuelle;
  if Assigned(FSuchQuelle) then FSuchQuelle.Abonnieren(SucheEingetroffen);
end;

procedure TAuswahlViewModel.AbonniereNummer(AQuelle: TAuswahlNummerListe);
begin
  if Assigned(FNummerQuelle) then FNummerQuelle.Abbestellen(NummerEingetroffen);
  FNummerQuelle := AQuelle;
  if Assigned(FNummerQuelle) then FNummerQuelle.Abonnieren(NummerEingetroffen);
end;

procedure TAuswahlViewModel.AbonniereBuchstaben(
  AQuelle: TAuswahlBuchstabenListe);
begin
  if Assigned(FBuchstabenQuelle) then
    FBuchstabenQuelle.Abbestellen(BuchstabeEingetroffen);
  FBuchstabenQuelle := AQuelle;
  if Assigned(FBuchstabenQuelle) then
    FBuchstabenQuelle.Abonnieren(BuchstabeEingetroffen);
end;

procedure TAuswahlViewModel.AktivEingetroffen(Sender: TObject);
begin
  { FormActivate des Originals leerte beide Felder und setzte den Fokus. }
  FFelderAktion.Melden(Self, '', '');
  FFokusAktion.Melden(Self);
  FGridAktion.Melden(Self);
end;

procedure TAuswahlViewModel.EscapeEingetroffen(Sender: TObject);
begin
  FEscapeAktion.Melden(Self);
end;

procedure TAuswahlViewModel.SucheEingetroffen(Sender: TObject;
  const ABegriff: TAuswahlSuchbegriff);
var
  auftrag: TAuswahlSuchauftrag;
begin
  auftrag := SuchauftragAus(ABegriff);
  if auftrag.Art <> asaKein then
    FAuftragAktion.Melden(Self, auftrag);
end;

procedure TAuswahlViewModel.NummerEingetroffen(Sender: TObject; ANummer: Integer);
begin
  FNummerAktion.Melden(Self, ANummer);
end;

procedure TAuswahlViewModel.BuchstabeEingetroffen(Sender: TObject; AKey: Word);
begin
  FBuchstabenAktion.Melden(Self, AKey);
end;

class function TAuswahlViewModel.Namensteil(const AText: AnsiString): AnsiString;
begin
  { Original: ucase(Copy(s,1,1)) + LowerCase(Copy(s,2,30)). UmlautObercase
    bildet denselben Grossbuchstaben (auch ae/oe/ue) wie TForm1.ucase. }
  Result := AHNHelpers.UmlautObercase(Copy(AText, 1, 1)) +
    LowerCase(Copy(AText, 2, 30));
end;

class function TAuswahlViewModel.SuchauftragAus(
  const ABegriff: TAuswahlSuchbegriff): TAuswahlSuchauftrag;
var
  n: Integer;
  istZahl: Boolean;
begin
  Result.Art := asaKein;
  Result.Nummer := 0;
  Result.Name := '';
  Result.Vorname := '';
  Result.SetzeNummer := False;
  istZahl := False;
  n := 0;
  try
    n := StrToInt(ABegriff.NameOderNummer);
    istZahl := True;
  except
    { Keine Zahl: der Namenspfad wird unten geprueft. }
  end;
  if istZahl then
  begin
    { n = 0 oder negativ: das Original verlaesst die Routine ohne Suche. }
    if n > 0 then
    begin
      Result.Art := asaNummer;
      Result.Nummer := n;
      Result.SetzeNummer := ABegriff.Quelle = asqNameExit;
    end;
    Exit;
  end;
  { Der erste EditExit des Originals reagiert auf Nicht-Zahlen nicht. }
  if ABegriff.Quelle = asqNameExit then
    Exit;
  if Trim(ABegriff.NameOderNummer) = '' then
    Exit;
  Result.Art := asaName;
  Result.Name := Namensteil(ABegriff.NameOderNummer);
  Result.Vorname := Namensteil(ABegriff.Vorname);
end;

end.
