unit AHNEheVM;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur: reines ViewModel des Ehe-Tabs (4. Tab).

  Zwei Regeln des Originals liegen hier, ohne Forms, Controls oder BDE:

  * 005E8FC4 (TabSheet4Enter): 'Verbindung(en) von : ' + Name + ' ' + Vorname.
  * 005D6604..005D6D31 (ehenanz): nach dem Fuellen von StringGrid1 werden
    dessen Spalten 1..5 in das Partner-Gitter StringGrid3 Spalten 0..4
    kopiert; Spalte 0 von StringGrid1 bleibt immer leer und faellt weg.
    Die Rekonstruktion hatte genau diesen Block ausgelassen - deshalb
    zeigte der Tab keine Ehepartner, keine Orte und keine Quellen.

  Das VM kennt weder Host noch View; es abonniert die neutralen Titel- und
  Zeilenlisten aus AHNEheSignale und meldet fertige Daten an seine
  View-Aktionslisten. Quellen-Exits gehen direkt ueber IEheAktionen.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNEheSignale;

type
  TEheVerbindungsartRegel = (evrEheschliessung, evrAndere);

  TEheViewModel = class(TViewModelBase)
  private
    FTitelQuelle: TEheTitelListe;
    FZeilenQuelle: TEheZeilenListe;
    FAktionText: TEheTextListe;
    FAktionZeilen: TEheZeilenListe;
    FPartnerNummern: array of Integer;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel -> View }
    procedure TitelEingetroffen(Sender: TObject;
      const AName, AVorname: AnsiString);
    procedure ZeilenEingetroffen(Sender: TObject; const AZeilen: TEheZeilen);
    function Sprungnummer(AZeile: Integer; out ANummer: Integer): Boolean;
    procedure AbonniereTitel(AQuelle: TEheTitelListe);
    procedure AbonniereZeilen(AQuelle: TEheZeilenListe);
    property AktionTexte: TEheTextListe read FAktionText;
    property AktionZeilen: TEheZeilenListe read FAktionZeilen;
    class function Titel(const AName, AVorname: AnsiString): AnsiString; static;
    class function Zeilen(const AQuell: TEheZeilen): TEheZeilen; static;
    class function NormalisiereVerbindungsart(const AEingabe: string;
      ARegel: TEheVerbindungsartRegel; out AWert: string): Boolean; static;
  end;

implementation

uses AHNEheDaten;

const
  VerbindungskennungEheschliessung = 'heschl';
  VerbindungskennungAndere = 'dere Bez';

class function TEheViewModel.NormalisiereVerbindungsart(
  const AEingabe: string; ARegel: TEheVerbindungsartRegel;
  out AWert: string): Boolean;
begin
  AWert := AEingabe;
  case ARegel of
    evrEheschliessung:
      if Pos(VerbindungskennungEheschliessung, AEingabe) > 0 then
        AWert := EheVerbindungEheschliessung
      else
      begin
        Result := False;
        Exit;
      end;
    evrAndere:
      if Pos(VerbindungskennungAndere, AEingabe) > 0 then
        AWert := EheVerbindungAndere
      else
      begin
        Result := False;
        Exit;
      end;
  end;
  Result := True;
end;

constructor TEheViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FAktionText := TEheTextListe.Create;
  FAktionZeilen := TEheZeilenListe.Create;
end;

destructor TEheViewModel.Destroy;
begin
  { Vor der Deaktivierung aus allen fremden Listen austragen. }
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  if Assigned(FZeilenQuelle) then
    FZeilenQuelle.Abbestellen(ZeilenEingetroffen);
  FAktionZeilen.Free;
  FAktionText.Free;
  inherited Destroy;
end;

procedure TEheViewModel.AbonniereTitel(AQuelle: TEheTitelListe);
begin
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  FTitelQuelle := AQuelle;
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abonnieren(TitelEingetroffen);
end;

procedure TEheViewModel.AbonniereZeilen(AQuelle: TEheZeilenListe);
begin
  if Assigned(FZeilenQuelle) then
    FZeilenQuelle.Abbestellen(ZeilenEingetroffen);
  FZeilenQuelle := AQuelle;
  if Assigned(FZeilenQuelle) then
    FZeilenQuelle.Abonnieren(ZeilenEingetroffen);
end;

procedure TEheViewModel.TitelEingetroffen(Sender: TObject;
  const AName, AVorname: AnsiString);
begin
  FAktionText.Melden(Self, Titel(AName, AVorname));
end;

procedure TEheViewModel.ZeilenEingetroffen(Sender: TObject;
  const AZeilen: TEheZeilen);
var
  i: Integer;
begin
  SetLength(FPartnerNummern, Length(AZeilen));
  for i := 0 to High(AZeilen) do
    FPartnerNummern[i] := AZeilen[i].Nummer;
  FAktionZeilen.Melden(Self, Zeilen(AZeilen));
end;

function TEheViewModel.Sprungnummer(AZeile: Integer;
  out ANummer: Integer): Boolean;
begin
  ANummer := 0;
  if (AZeile >= 0) and (AZeile < Length(FPartnerNummern)) then
    ANummer := FPartnerNummern[AZeile];
  Result := ANummer > 0;
end;

class function TEheViewModel.Titel(const AName, AVorname: AnsiString): AnsiString;
begin
  Result := 'Verbindung(en) von : ' + AName + ' ' + AVorname;
end;

class function TEheViewModel.Zeilen(const AQuell: TEheZeilen): TEheZeilen;
var
  i, j: Integer;
begin
  { Originalabbildung: Quellspalte 0 (immer leer) wird verworfen, die
    Quellspalten 1..5 werden zu Zielspalten 0..4. Zeilen und Reihenfolge
    bleiben erhalten - genau der Block, der in der Rekonstruktion fehlte. }
  SetLength(Result, Length(AQuell));
  for i := 0 to High(AQuell) do
  begin
    Result[i].Nummer := AQuell[i].Nummer;
    for j := 0 to 4 do
      Result[i].Spalte[j] := AQuell[i].Spalte[j + 1];
  end;
end;

end.
