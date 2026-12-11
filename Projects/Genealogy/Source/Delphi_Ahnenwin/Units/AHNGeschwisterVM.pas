unit AHNGeschwisterVM;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 6: ViewModel des "Geschwister"-Tabs.

  Die Formatierungsregeln aus TForm1.TabSheet5Enter und TForm1.geschw stehen
  hier unveraendert: der zentrierte Titel, die sechsstelligen Nummernketten,
  das G/H-Kennzeichen und die fuenf Gitterzellen. Die Kettenkumulierung
  (Nummernketten als Zustaand) liegt im Host; das neutrale
  AnhaengeNummerKette aus AHNGeschwisterSignale ersetzt den alten Statik-
  Aufruf TGeschwisterViewModel.NummernKette. No Controls, Forms or BDE
  references.

  Der Host meldet die Titel-Rohdaten und jede Zielzeile (ausser fur das
  Gitter wird nichts sichtbar) ueber Abonnentenlisten; das ViewModel baut
  Titel, Kennung und Zeile und meldet sie ueber seine Aktionslisten. Den
  Doppelklick meldet der View, das ViewModel filtert ihn mit der Regel
  IstNummerZelle und reicht die Nummer an den Host weiter. Das ViewModel
  kennt weder Host noch View - nur die Typen aus AHNGeschwisterSignale.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNGeschwisterSignale;

type
  TGeschwisterViewModel = class(TViewModelBase)
  private
    FTitelQuelle: TGeschwisterTitelListe;
    FLeerenQuelle: TGeschwisterLeerenListe;
    FZeilenQuelle: TGeschwisterZeilenListe;
    FDoppelklickQuelle: TGeschwisterDoppelklickListe;
    FSkalierenQuelle: TGeschwisterSkalierenListe;
    FZeilenhoeheQuelle: TGeschwisterZeilenhoeheListe;
    FSpaltenbreitenQuelle: TGeschwisterSpaltenbreitenListe;
    FAktionText: TGeschwisterTextListe;
    FAktionLeeren: TGeschwisterLeerenListe;
    FAktionZeilen: TGeschwisterZeilenAktionenListe;
    FAktionPersonOeffnen: TGeschwisterPersonOeffnenListe;
    FAktionSkalieren: TGeschwisterSkalierenListe;
    FAktionZeilenhoehe: TGeschwisterZeilenhoeheListe;
    FAktionSpaltenbreiten: TGeschwisterSpaltenbreitenListe;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel: Rohdaten fuer den Label26-Titel. }
    procedure TitelEingetroffen(Sender: TObject;
      const AName, AVorname, AGebtag, AGebmonat, AGebjahr, ATauftag,
      ATaufmonat, ATaufjahr: AnsiString; AKontextBreite: Integer);
    { Host -> ViewModel: das Gitter wird geleert. }
    procedure LeerenEingetroffen(Sender: TObject);
    { Host -> ViewModel -> View: eine Zielzeile des Geschwister-Gitters. }
    procedure ZeilenEingetroffen(Sender: TObject; AZeile: Integer;
      ANummer: Integer; const AName, AVorname, AGebjahr, ATaufjahr,
      AStjahr, ABegjahr: AnsiString; const AArt: AnsiString; AMutter,
      AGeschwVater, AGeschwMutter: Integer; const AAktuell: AnsiString);
    { View -> ViewModel -> Host: Doppelklick; Nummerfilter liegt beim VM. }
    procedure DoppelklickEingetroffen(Sender: TObject;
      const AZelle: AnsiString);
    { Host -> ViewModel -> View: Gitter-Geometrie. }
    procedure SkalierenEingetroffen(Sender: TObject; AFaktor: Double);
    procedure ZeilenhoeheEingetroffen(Sender: TObject; AHoehe: Integer);
    procedure SpaltenbreitenEingetroffen(Sender: TObject);
    { Das VM abonniert fremde Listen und bestellt sich in Destroy wieder ab. }
    procedure AbonniereTitel(AQuelle: TGeschwisterTitelListe);
    procedure AbonniereLeeren(AQuelle: TGeschwisterLeerenListe);
    procedure AbonniereZeilen(AQuelle: TGeschwisterZeilenListe);
    procedure AbonniereDoppelklick(AQuelle: TGeschwisterDoppelklickListe);
    procedure AbonniereSkalieren(AQuelle: TGeschwisterSkalierenListe);
    procedure AbonniereZeilenhoehe(AQuelle: TGeschwisterZeilenhoeheListe);
    procedure AbonniereSpaltenbreiten(AQuelle: TGeschwisterSpaltenbreitenListe);
    { ViewModel -> View bzw. Host: Aktionen. }
    property AktionTexte: TGeschwisterTextListe read FAktionText;
    property AktionLeeren: TGeschwisterLeerenListe read FAktionLeeren;
    property AktionZeilen: TGeschwisterZeilenAktionenListe read FAktionZeilen;
    property AktionPersonOeffnen: TGeschwisterPersonOeffnenListe read FAktionPersonOeffnen;
    property AktionSkalieren: TGeschwisterSkalierenListe read FAktionSkalieren;
    property AktionZeilenhoehe: TGeschwisterZeilenhoeheListe read FAktionZeilenhoehe;
    property AktionSpaltenbreiten: TGeschwisterSpaltenbreitenListe read FAktionSpaltenbreiten;
    class function Titel(const AName, AVorname, AGebtag, AGebmonat,
      AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString): AnsiString; static;
    class function Kennung(const AArt: AnsiString; AMutter,
      AGeschwisterVater, AGeschwisterMutter: Integer;
      const AAktuell: AnsiString): AnsiString; static;
    class function Zeile(ANummer: Integer; const AName, AVorname,
      AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString): TGeschwisterZeile; static;
    class function IstNummerZelle(const AZelle: AnsiString): Boolean; static;
  end;

implementation

constructor TGeschwisterViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FAktionText := TGeschwisterTextListe.Create;
  FAktionLeeren := TGeschwisterLeerenListe.Create;
  FAktionZeilen := TGeschwisterZeilenAktionenListe.Create;
  FAktionPersonOeffnen := TGeschwisterPersonOeffnenListe.Create;
  FAktionSkalieren := TGeschwisterSkalierenListe.Create;
  FAktionZeilenhoehe := TGeschwisterZeilenhoeheListe.Create;
  FAktionSpaltenbreiten := TGeschwisterSpaltenbreitenListe.Create;
end;

destructor TGeschwisterViewModel.Destroy;
begin
  { Vor der Deaktivierung aus allen fremden Abonnentenlisten austragen. }
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  if Assigned(FLeerenQuelle) then
    FLeerenQuelle.Abbestellen(LeerenEingetroffen);
  if Assigned(FZeilenQuelle) then
    FZeilenQuelle.Abbestellen(ZeilenEingetroffen);
  if Assigned(FDoppelklickQuelle) then
    FDoppelklickQuelle.Abbestellen(DoppelklickEingetroffen);
  if Assigned(FSkalierenQuelle) then
    FSkalierenQuelle.Abbestellen(SkalierenEingetroffen);
  if Assigned(FZeilenhoeheQuelle) then
    FZeilenhoeheQuelle.Abbestellen(ZeilenhoeheEingetroffen);
  if Assigned(FSpaltenbreitenQuelle) then
    FSpaltenbreitenQuelle.Abbestellen(SpaltenbreitenEingetroffen);
  FAktionSpaltenbreiten.Free;
  FAktionZeilenhoehe.Free;
  FAktionSkalieren.Free;
  FAktionPersonOeffnen.Free;
  FAktionZeilen.Free;
  FAktionLeeren.Free;
  FAktionText.Free;
  inherited Destroy;
end;

procedure TGeschwisterViewModel.AbonniereTitel(AQuelle: TGeschwisterTitelListe);
begin
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  FTitelQuelle := AQuelle;
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abonnieren(TitelEingetroffen);
end;

procedure TGeschwisterViewModel.AbonniereLeeren(AQuelle: TGeschwisterLeerenListe);
begin
  if Assigned(FLeerenQuelle) then
    FLeerenQuelle.Abbestellen(LeerenEingetroffen);
  FLeerenQuelle := AQuelle;
  if Assigned(FLeerenQuelle) then
    FLeerenQuelle.Abonnieren(LeerenEingetroffen);
end;

procedure TGeschwisterViewModel.AbonniereZeilen(AQuelle: TGeschwisterZeilenListe);
begin
  if Assigned(FZeilenQuelle) then
    FZeilenQuelle.Abbestellen(ZeilenEingetroffen);
  FZeilenQuelle := AQuelle;
  if Assigned(FZeilenQuelle) then
    FZeilenQuelle.Abonnieren(ZeilenEingetroffen);
end;

procedure TGeschwisterViewModel.AbonniereDoppelklick(AQuelle: TGeschwisterDoppelklickListe);
begin
  if Assigned(FDoppelklickQuelle) then
    FDoppelklickQuelle.Abbestellen(DoppelklickEingetroffen);
  FDoppelklickQuelle := AQuelle;
  if Assigned(FDoppelklickQuelle) then
    FDoppelklickQuelle.Abonnieren(DoppelklickEingetroffen);
end;

procedure TGeschwisterViewModel.AbonniereSkalieren(AQuelle: TGeschwisterSkalierenListe);
begin
  if Assigned(FSkalierenQuelle) then
    FSkalierenQuelle.Abbestellen(SkalierenEingetroffen);
  FSkalierenQuelle := AQuelle;
  if Assigned(FSkalierenQuelle) then
    FSkalierenQuelle.Abonnieren(SkalierenEingetroffen);
end;

procedure TGeschwisterViewModel.AbonniereZeilenhoehe(AQuelle: TGeschwisterZeilenhoeheListe);
begin
  if Assigned(FZeilenhoeheQuelle) then
    FZeilenhoeheQuelle.Abbestellen(ZeilenhoeheEingetroffen);
  FZeilenhoeheQuelle := AQuelle;
  if Assigned(FZeilenhoeheQuelle) then
    FZeilenhoeheQuelle.Abonnieren(ZeilenhoeheEingetroffen);
end;

procedure TGeschwisterViewModel.AbonniereSpaltenbreiten(AQuelle: TGeschwisterSpaltenbreitenListe);
begin
  if Assigned(FSpaltenbreitenQuelle) then
    FSpaltenbreitenQuelle.Abbestellen(SpaltenbreitenEingetroffen);
  FSpaltenbreitenQuelle := AQuelle;
  if Assigned(FSpaltenbreitenQuelle) then
    FSpaltenbreitenQuelle.Abonnieren(SpaltenbreitenEingetroffen);
end;

procedure TGeschwisterViewModel.TitelEingetroffen(Sender: TObject;
  const AName, AVorname, AGebtag, AGebmonat, AGebjahr, ATauftag, ATaufmonat,
  ATaufjahr: AnsiString; AKontextBreite: Integer);
begin
  { Der Host meldet nur Rohdaten plus die Tab-Breite; die Originalregel
    steht hier und in der SetzeTitel-Sicht. Das Kontext-Feld wird nur
    durchgereicht. }
  FAktionText.Melden(Self, Titel(AName, AVorname, AGebtag, AGebmonat,
    AGebjahr, ATauftag, ATaufmonat, ATaufjahr), AKontextBreite);
end;

procedure TGeschwisterViewModel.LeerenEingetroffen(Sender: TObject);
begin
  FAktionLeeren.Melden(Sender);
end;

procedure TGeschwisterViewModel.ZeilenEingetroffen(Sender: TObject;
  AZeile: Integer; ANummer: Integer; const AName, AVorname, AGebjahr,
  ATaufjahr, AStjahr, ABegjahr: AnsiString; const AArt: AnsiString;
  AMutter, AGeschwVater, AGeschwMutter: Integer; const AAktuell: AnsiString);
var
  kennText: AnsiString;
begin
  { Die Originalregel steht im statischen Kennung: bei vater/mutter wird
    der tagesaktuelle Kennungswert ueberschrieben, bei S bleibt AAktuell
    stehen. AAktuell braucht der Host daher nicht zwischen den Zeilen
    weiterzureichen - das Ergebnis ist identisch zum Original. }
  kennText := Kennung(AArt, AMutter, AGeschwVater, AGeschwMutter, AAktuell);
  FAktionZeilen.Melden(Self, AZeile,
    Zeile(ANummer, AName, AVorname, AGebjahr, ATaufjahr, AStjahr, ABegjahr),
    kennText);
end;

procedure TGeschwisterViewModel.DoppelklickEingetroffen(Sender: TObject;
  const AZelle: AnsiString);
begin
  { Original StringGrid4DblClick (005E7654): nur Zellen mit Inhalt melden.
    Der Host-Handler bekommt den Zeilenwert als Zahl und den Sender, so wie
    der alte OnPersonOeffnen-Callback ihn lieferte (Frame). }
  if IstNummerZelle(AZelle) then
    FAktionPersonOeffnen.Melden(Sender, StrToInt(AZelle));
end;

procedure TGeschwisterViewModel.SkalierenEingetroffen(Sender: TObject;
  AFaktor: Double);
begin
  FAktionSkalieren.Melden(Sender, AFaktor);
end;

procedure TGeschwisterViewModel.ZeilenhoeheEingetroffen(Sender: TObject;
  AHoehe: Integer);
begin
  FAktionZeilenhoehe.Melden(Sender, AHoehe);
end;

procedure TGeschwisterViewModel.SpaltenbreitenEingetroffen(Sender: TObject);
begin
  FAktionSpaltenbreiten.Melden(Sender);
end;

class function TGeschwisterViewModel.Titel(const AName, AVorname, AGebtag,
  AGebmonat, AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString): AnsiString;
begin
  { Original 005E683C: 'Geschwister von: ' + Name + ' ' + Vorname, followed
    by the birth date or - if that is empty - the baptism date. }
  Result := 'Geschwister von: ' + AName + ' ' + AVorname;
  if Trim(AGebjahr) <> '' then
    Result := Result + ' * ' + DatumAusFeldern(AGebtag, AGebmonat, AGebjahr, False)
  else if Trim(ATaufjahr) <> '' then
    Result := Result + ' ~ ' + DatumAusFeldern(ATauftag, ATaufmonat, ATaufjahr, False);
end;

class function TGeschwisterViewModel.Kennung(const AArt: AnsiString;
  AMutter, AGeschwisterVater, AGeschwisterMutter: Integer;
  const AAktuell: AnsiString): AnsiString;
begin
  { Original 'G' = full sibling, 'H' = half sibling; 'S' chains keep the
    date marker passed in AAktuell. }
  Result := AAktuell;
  if AArt <> 'S' then
  begin
    if AArt = 'vater' then
    begin
      if AGeschwisterVater = AMutter then
        Result := 'G'
      else
        Result := 'H';
    end;
    if AArt = 'mutter' then
    begin
      if AGeschwisterMutter = 0 then
        Result := 'G'
      else
        Result := 'H';
    end;
  end;
end;

class function TGeschwisterViewModel.Zeile(ANummer: Integer;
  const AName, AVorname, AGebjahr, ATaufjahr, AStjahr,
  ABegjahr: AnsiString): TGeschwisterZeile;
begin
  { The original tests on <> '' (not Trim) for the four year columns. }
  Result.Nummer := Format('%6s', [IntToStr(ANummer)]);
  Result.Name := AName + ' ' + AVorname;
  if AGebjahr <> '' then
    Result.Geburt := '* ' + AGebjahr
  else if ATaufjahr <> '' then
    Result.Geburt := '~ ' + ATaufjahr
  else
    Result.Geburt := '';
  if AStjahr <> '' then
    Result.Sterben := '+ ' + AStjahr
  else if ABegjahr <> '' then
    Result.Sterben := '# ' + ABegjahr
  else
    Result.Sterben := '';
end;

class function TGeschwisterViewModel.IstNummerZelle(
  const AZelle: AnsiString): Boolean;
begin
  { Original StringGrid4DblClick: if s > ' ' then ... }
  Result := AZelle > ' ';
end;

end.
