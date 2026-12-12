unit AHNAdresseVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the "Adresse" tab.

  TForm1.TabSheet8Enter only built the caption of Label78. The rule is moved
  here unchanged: 'Adresse von: ' plus the upper-cased surname and the given
  name. UpperCase of SysUtils is intentional (the original did not use the
  umlaut-aware ucase helper here). No Controls, Forms or BDE references.

  W3-Zielarchitektur, Schritt 4: das ViewModel empfaengt die Titel-Rohdaten
  des Hosts ueber eine Abonnentenliste und meldet den fertigen Satz ueber
  eine Aktionsliste. Den Ort-Exit meldet der View; das VM reicht ihn an eine
  Aktionsliste weiter, die der Host mit seinem BDE-Handler abonniert. Das VM
  kennt weder Host noch View - nur die Typen aus AHNAdresseSignale.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNAdresseSignale;

type
  TAdresseViewModel = class(TViewModelBase)
  private
    FTitelQuelle: TAdresseTitelListe;
    FOrtExitQuelle: TAdresseOrtExitListe;
    FAktionText: TAdresseTextListe;
    FAktionOrtExit: TAdresseOrtExitListe;
  public
    constructor Create(AJahr: Integer); override;
    destructor Destroy; override;
    { Host -> ViewModel: Rohdaten fuer den Label78-Titel. }
    procedure TitelEingetroffen(Sender: TObject;
      const AName, AVorname: AnsiString);
    { View -> ViewModel -> Host: Exit der Ort-Kombo, Sender bleibt die Kombo. }
    procedure OrtExitEingetroffen(Sender: TObject);
    { Das VM abonniert fremde Listen und bestellt sich in Destroy wieder ab. }
    procedure AbonniereTitel(AQuelle: TAdresseTitelListe);
    procedure AbonniereOrtExit(AQuelle: TAdresseOrtExitListe);
    { ViewModel -> View bzw. Host: Aktionen. }
    property AktionTexte: TAdresseTextListe read FAktionText;
    property AktionOrtExits: TAdresseOrtExitListe read FAktionOrtExit;
    class function Titel(const AName, AVorname: AnsiString): AnsiString; static;
  end;

implementation

constructor TAdresseViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
  FAktionText := TAdresseTextListe.Create;
  FAktionOrtExit := TAdresseOrtExitListe.Create;
end;

destructor TAdresseViewModel.Destroy;
begin
  { Vor der Deaktivierung aus allen fremden Abonnentenlisten austragen. }
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  if Assigned(FOrtExitQuelle) then
    FOrtExitQuelle.Abbestellen(OrtExitEingetroffen);
  FAktionOrtExit.Free;
  FAktionText.Free;
  inherited Destroy;
end;

procedure TAdresseViewModel.AbonniereTitel(AQuelle: TAdresseTitelListe);
begin
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abbestellen(TitelEingetroffen);
  FTitelQuelle := AQuelle;
  if Assigned(FTitelQuelle) then
    FTitelQuelle.Abonnieren(TitelEingetroffen);
end;

procedure TAdresseViewModel.AbonniereOrtExit(AQuelle: TAdresseOrtExitListe);
begin
  if Assigned(FOrtExitQuelle) then
    FOrtExitQuelle.Abbestellen(OrtExitEingetroffen);
  FOrtExitQuelle := AQuelle;
  if Assigned(FOrtExitQuelle) then
    FOrtExitQuelle.Abonnieren(OrtExitEingetroffen);
end;

procedure TAdresseViewModel.TitelEingetroffen(Sender: TObject;
  const AName, AVorname: AnsiString);
begin
  { Der Host meldet nur Rohdaten; die Originalregel steht hier. Das View
    bekommt den fertigen Satz und setzt ihn selbst in sein Label. }
  FAktionText.Melden(Self, Titel(AName, AVorname));
end;

procedure TAdresseViewModel.OrtExitEingetroffen(Sender: TObject);
begin
  { Sender ist die Ort-Kombo - der Host-Handler erwartet genau diesen Sender. }
  FAktionOrtExit.Melden(Sender);
end;

class function TAdresseViewModel.Titel(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Adresse von: ' + UpperCase(AName) + ' ' + AVorname;
end;

end.
