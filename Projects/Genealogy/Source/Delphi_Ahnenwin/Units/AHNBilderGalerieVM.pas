unit AHNBilderGalerieVM;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 7: ViewModel der Bildergalerie (TabSheet9).

  Alle Regeln aus TBilderGalerieFrame.ZeigeBilder/BildAngeklickt stehen hier:
  der Ueberschriftentext mit UmlautObercase, der historische Scan a..y mit
  Slot = Ord(Zeichen) - Ord('a') + 2, die Beschriftungen der Auswahl, die
  Ja/Nein-Frage und die Reihenfolge der beiden SaveToFile-Aufrufe.

  Das ViewModel kennt weder den Host noch das Frame: es abonniert die
  Kontext-/Verlassen-Liste des Hosts und die Klick-Liste des Views und meldet
  seine Aktionen an den View (Text, Bilder, Leeren, Auswahl, Tausch) bzw. an
  den Host (Frage, Image1-Refresh). Keine Controls, keine Forms, keine BDE.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNHelpers, AHNBilderGalerieSignale;

type
  TBilderGalerieViewModel = class(TViewModelBase)
  private
    FKontextQuelle: TBilderGalerieKontextListe;
    FVerlassenQuelle: TBilderGalerieVerlassenListe;
    FKlickQuelle: TBilderGalerieKlickListe;
    FAktionText: TBilderGalerieTextListe;
    FAktionBilder: TBilderGalerieBilderListe;
    FAktionLeeren: TBilderGalerieLeerenListe;
    FAktionAuswahl: TBilderGalerieAuswahlListe;
    FAktionTausch: TBilderGalerieTauschListe;
    FAktionFrage: TBilderGalerieFrageListe;
    FAktionAnzeige: TBilderGalerieAnzeigeListe;
    FKontextPfad: string;
    FNummer: Integer;
    FNachname: AnsiString;
    FVorname: AnsiString;
    FErsteDatei: string;
    FErsterSlot: Integer;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Fremde Listen abonnieren; das VM bestellt sich in Destroy wieder ab. }
    procedure AbonniereKontext(AQuelle: TBilderGalerieKontextListe);
    procedure AbonniereVerlassen(AQuelle: TBilderGalerieVerlassenListe);
    procedure AbonniereKlick(AQuelle: TBilderGalerieKlickListe);
    { Host -> ViewModel: Rohdaten und Verlassen. }
    procedure KontextEingetroffen(Sender: TObject; const ADatenPfad: string;
      ANummer: Integer; const ANachname, AVorname: AnsiString);
    procedure VerlassenEingetroffen(Sender: TObject);
    { View -> ViewModel: ein Bildslot wurde angeklickt. }
    procedure KlickEingetroffen(Sender: TObject; ANummer: Integer;
      const ADatei: string);
    { ViewModel -> View / Host: Aktionen. }
    property AktionTexte: TBilderGalerieTextListe read FAktionText;
    property AktionBilder: TBilderGalerieBilderListe read FAktionBilder;
    property AktionLeeren: TBilderGalerieLeerenListe read FAktionLeeren;
    property AktionAuswahl: TBilderGalerieAuswahlListe read FAktionAuswahl;
    property AktionTausch: TBilderGalerieTauschListe read FAktionTausch;
    property AktionFrage: TBilderGalerieFrageListe read FAktionFrage;
    property AktionAnzeige: TBilderGalerieAnzeigeListe read FAktionAnzeige;
    { Reine Regeln, auch ohne VM-Instanz testbar. }
    class function Ueberschrift(const ANachname, AVorname: AnsiString): AnsiString; static;
    class function BilderArray(const ADatenPfad: string;
      ANummer: Integer): TBilderGalerieBildArray; static;
    class function FrageText(AErsterSlot, AZweiterSlot: Integer): string; static;
    class function LeereAuswahl: TBilderGalerieAuswahl; static;
  end;

implementation

constructor TBilderGalerieViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FAktionText := TBilderGalerieTextListe.Create;
  FAktionBilder := TBilderGalerieBilderListe.Create;
  FAktionLeeren := TBilderGalerieLeerenListe.Create;
  FAktionAuswahl := TBilderGalerieAuswahlListe.Create;
  FAktionTausch := TBilderGalerieTauschListe.Create;
  FAktionFrage := TBilderGalerieFrageListe.Create;
  FAktionAnzeige := TBilderGalerieAnzeigeListe.Create;
end;

destructor TBilderGalerieViewModel.Destroy;
begin
  { Vor der Deaktivierung aus allen fremden Abonnentenlisten austragen. }
  if Assigned(FKontextQuelle) then
    FKontextQuelle.Abbestellen(KontextEingetroffen);
  if Assigned(FVerlassenQuelle) then
    FVerlassenQuelle.Abbestellen(VerlassenEingetroffen);
  if Assigned(FKlickQuelle) then
    FKlickQuelle.Abbestellen(KlickEingetroffen);
  FAktionAnzeige.Free;
  FAktionFrage.Free;
  FAktionTausch.Free;
  FAktionAuswahl.Free;
  FAktionLeeren.Free;
  FAktionBilder.Free;
  FAktionText.Free;
  inherited Destroy;
end;

procedure TBilderGalerieViewModel.AbonniereKontext(AQuelle: TBilderGalerieKontextListe);
begin
  if Assigned(FKontextQuelle) then
    FKontextQuelle.Abbestellen(KontextEingetroffen);
  FKontextQuelle := AQuelle;
  if Assigned(FKontextQuelle) then
    FKontextQuelle.Abonnieren(KontextEingetroffen);
end;

procedure TBilderGalerieViewModel.AbonniereVerlassen(AQuelle: TBilderGalerieVerlassenListe);
begin
  if Assigned(FVerlassenQuelle) then
    FVerlassenQuelle.Abbestellen(VerlassenEingetroffen);
  FVerlassenQuelle := AQuelle;
  if Assigned(FVerlassenQuelle) then
    FVerlassenQuelle.Abonnieren(VerlassenEingetroffen);
end;

procedure TBilderGalerieViewModel.AbonniereKlick(AQuelle: TBilderGalerieKlickListe);
begin
  if Assigned(FKlickQuelle) then
    FKlickQuelle.Abbestellen(KlickEingetroffen);
  FKlickQuelle := AQuelle;
  if Assigned(FKlickQuelle) then
    FKlickQuelle.Abonnieren(KlickEingetroffen);
end;

class function TBilderGalerieViewModel.Ueberschrift(const ANachname,
  AVorname: AnsiString): AnsiString;
begin
  { Original ZeigeBilder: Name mit UmlautObercase, dann Vorname. }
  Result := UmlautObercase(ANachname) + ' ' + AVorname;
end;

class function TBilderGalerieViewModel.BilderArray(const ADatenPfad: string;
  ANummer: Integer): TBilderGalerieBildArray;
var
  pfad, nummer, datei: string;
  zeichen: Char;
  slot, n: Integer;
begin
  { Originalscan 'a'..'y': Slot 2..26, Datei 'b<Nummer><Zeichen>.jpg'. }
  pfad := IncludeTrailingPathDelimiter(ADatenPfad) + 'Bilder\';
  nummer := IntToStr(ANummer);
  n := 0;
  SetLength(Result, 25);
  zeichen := 'a';
  repeat
    slot := Ord(zeichen) - Ord('a') + 2;
    datei := pfad + 'b' + nummer + zeichen + '.jpg';
    if FileExists(datei) then
    begin
      Result[n].Slot := slot;
      Result[n].Datei := datei;
      Inc(n);
    end;
    Inc(zeichen);
  until zeichen = 'z';
  SetLength(Result, n);
end;

class function TBilderGalerieViewModel.FrageText(AErsterSlot,
  AZweiterSlot: Integer): string;
begin
  { Original: '<Label98> und <Label94> vertauschen ?'. }
  Result := 'Bild ' + IntToStr(AErsterSlot - 1) + ' und Bild ' +
    IntToStr(AZweiterSlot - 1) + ' vertauschen ?';
end;

class function TBilderGalerieViewModel.LeereAuswahl: TBilderGalerieAuswahl;
begin
  Result.Label94 := '';
  Result.Label95 := '';
  Result.Label96 := '';
  Result.Label97 := '';
  Result.Label98 := '';
  Result.Felder := [gl94, gl95, gl96, gl97, gl98];
end;

procedure TBilderGalerieViewModel.KontextEingetroffen(Sender: TObject;
  const ADatenPfad: string; ANummer: Integer;
  const ANachname, AVorname: AnsiString);
var
  auswahl: TBilderGalerieAuswahl;
begin
  FKontextPfad := ADatenPfad;
  FNummer := ANummer;
  FNachname := ANachname;
  FVorname := AVorname;
  FErsteDatei := '';
  FErsterSlot := 0;
  FAktionText.Melden(Self, Ueberschrift(ANachname, AVorname));
  { Beim Eintritt leert das Original nur Label94 und Label98. }
  auswahl := LeereAuswahl;
  auswahl.Felder := [gl94, gl98];
  FAktionAuswahl.Melden(Self, auswahl);
  FAktionBilder.Melden(Self, BilderArray(ADatenPfad, ANummer));
end;

procedure TBilderGalerieViewModel.VerlassenEingetroffen(Sender: TObject);
begin
  { Original BeimVerlassen: nur Bildinhalte 2..25 leeren, Image26 bleibt. }
  FAktionLeeren.Melden(Sender);
end;

procedure TBilderGalerieViewModel.KlickEingetroffen(Sender: TObject;
  ANummer: Integer; const ADatei: string);
var
  auswahl: TBilderGalerieAuswahl;
  tausch: TBilderGalerieTausch;
  antwort: Boolean;
begin
  if FErsteDatei = '' then
  begin
    FErsteDatei := ADatei;
    FErsterSlot := ANummer;
    auswahl := LeereAuswahl;
    auswahl.Felder := [gl95, gl96, gl98];
    auswahl.Label95 := 'ausgew' + #228 + 'hlt:';
    auswahl.Label96 := ADatei + '*' + IntToStr(ANummer);
    auswahl.Label98 := 'Bild ' + IntToStr(ANummer - 1);
    FAktionAuswahl.Melden(Sender, auswahl);
    Exit;
  end;

  auswahl := LeereAuswahl;
  auswahl.Felder := [gl94, gl95, gl97];
  auswahl.Label94 := 'Bild ' + IntToStr(ANummer - 1);
  auswahl.Label95 := 'ausgew' + #228 + 'hlt:';
  auswahl.Label97 := ADatei + '*' + IntToStr(ANummer);
  FAktionAuswahl.Melden(Sender, auswahl);

  antwort := FAktionFrage.Melden(Sender, FrageText(FErsterSlot, ANummer));
  if antwort then
  begin
    tausch.ErsterSlot := FErsterSlot;
    tausch.ZweiterSlot := ANummer;
    tausch.ErsteDatei := FErsteDatei;
    tausch.ZweiteDatei := ADatei;
    FAktionTausch.Melden(Sender, tausch);
    FAktionBilder.Melden(Sender, BilderArray(FKontextPfad, FNummer));
    FAktionAnzeige.Melden(Sender, ADatei);
  end;
  FAktionAuswahl.Melden(Sender, LeereAuswahl);
  FErsteDatei := '';
  FErsterSlot := 0;
end;

end.
