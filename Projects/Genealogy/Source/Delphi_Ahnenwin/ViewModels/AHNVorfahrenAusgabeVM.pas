unit AHNVorfahrenAusgabeVM;

interface

uses Classes, AHNDatenmodul, AHNWinModel, AHNVorfahrenVertrag;

type
  TVorfahrenAusgabeOptionen = record
    Basis, Grenze, Listenart: Integer;
    Alphabetisch, Ahnenschwund, Ehequellen, Trauzeugen, Lebensquellen: Boolean;
    Personenoptionen: TVorfahrenPersonenOptionen;
  end;
  TVorfahrenUntertitelEmpfaenger = procedure(const AText: string) of object;

  TVorfahrenAusgabeViewModel = class
  private
    FDaten: TDataModule2;
    FOptionen: TVorfahrenAusgabeOptionen;
    FNamen, FKekZeilen: TStrings;
    FUntertitel: TVorfahrenUntertitelEmpfaenger;
    FDuplikate: TVorfahrenDuplikateModel;
    FGeneration, FZeilenanzahl: Integer;
    FNummerText, FDatumText, FTextpuffer, FLetzteQuelle: string;
    function VerarbeiteZeile: Boolean;
  public
    constructor Create(ADaten: TDataModule2; const AOptionen: TVorfahrenAusgabeOptionen;
      ANamen, AKekZeilen: TStrings; AUntertitel: TVorfahrenUntertitelEmpfaenger);
    destructor Destroy; override;
    procedure Erzeuge;
  end;

implementation

uses AHNAnzeigeVM;

constructor TVorfahrenAusgabeViewModel.Create(ADaten: TDataModule2;
  const AOptionen: TVorfahrenAusgabeOptionen; ANamen, AKekZeilen: TStrings;
  AUntertitel: TVorfahrenUntertitelEmpfaenger);
begin
  inherited Create;
  FDaten := ADaten;
  FOptionen := AOptionen;
  FNamen := ANamen;
  FKekZeilen := AKekZeilen;
  FUntertitel := AUntertitel;
  FGeneration := 1;
  FZeilenanzahl := 1;
  FDuplikate := TVorfahrenDuplikateModel.Create;
end;

destructor TVorfahrenAusgabeViewModel.Destroy;
begin
  FDuplikate.Free;
  inherited Destroy;
end;

procedure TVorfahrenAusgabeViewModel.Erzeuge;
begin
  FDaten.DurchlaufeVorfahrenausgabe(VerarbeiteZeile);
end;

function TVorfahrenAusgabeViewModel.VerarbeiteZeile: Boolean;
var
  Doppelnummer, Personnummer: Integer;
  Ehe: TVorfahrenEheDaten;
  Person: TVorfahrenPersonenKopf;
  Anzeige: TVorfahrenPersonenAnzeige;
  Text, Titel: string;
begin
  Result := False;
  FNummerText := '';
  Doppelnummer := FDaten.BereiteVorfahrenzeileVor(FOptionen.Ahnenschwund,
    FDuplikate.IstDuplikat);
  if FOptionen.Alphabetisch or (FOptionen.Listenart <> 1) then
    FDaten.SchreibeVorfahrenAlphabetzeile(AHNAnzeigeVM.VorfahrenAlphabetzeile,
      FNummerText, FDatumText);
  if FOptionen.Listenart <> 1 then
  begin
    if not FDaten.BereiteChronologischeVorfahrenzeileVor(FOptionen.Basis,
      FOptionen.Grenze, FGeneration, FTextpuffer, Personnummer,
      VorfahrenGenerationsAktion) then Exit;
    if FDaten.BereiteVorfahreneheVor(Personnummer, FOptionen.Ehequellen,
      Ehe, Text, VorfahrenEhequelleErmitteln) then
    begin
      Text := AHNAnzeigeVM.VorfahrenEhezeile(Ehe, Text, FLetzteQuelle,
        FOptionen.Ehequellen, FOptionen.Trauzeugen, FNummerText, FDatumText);
      FDaten.SchreibeVorfahrenehe(Text, FNummerText, FKekZeilen);
    end;
  end;
  if Doppelnummer <> 0 then
    FDaten.SchreibeVorfahrenDoppelzeile(
      AHNAnzeigeVM.VorfahrenDoppelverweis(Doppelnummer))
  else
  begin
    Person := FDaten.BeginneVorfahrenperson;
    Anzeige := AHNAnzeigeVM.VorfahrenPersonenkopf(Person, FOptionen.Personenoptionen);
    FDaten.SchreibeVorfahrenpersonenkopf(Person, Anzeige, FNamen);
    FTextpuffer := Anzeige.LetzterTextpuffer;
    Text := Anzeige.Text;
    if FZeilenanzahl = 1 then FUntertitel(Anzeige.Untertitel);
    if FOptionen.Lebensquellen and
       FDaten.LeseVorfahrenKopfquelle(FLetzteQuelle, Titel) then
      Text := Text + #13#10 + 'Quelle: ' + Titel;
    FDaten.SetzeVorfahrenPersonentext(Text);
    Text := AHNAnzeigeVM.VorfahrenLebenszeilen(FDaten.LeseVorfahrenLebensdaten,
      Text, FOptionen.Lebensquellen, FNummerText, FDatumText);
    FDaten.SchliesseVorfahrenpersonAb(Text);
  end;
  Inc(FZeilenanzahl);
  Result := True;
end;

end.
