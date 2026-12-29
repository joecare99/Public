unit AHW52HauptfensterViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, GenealogyDataModuleAccess, AHNFamilienVerknuepfungVertrag,
  AHNPlausibilitaetsVertrag,
  AHNWinModel, AHNFamilienMenueVM, AHW52HauptfensterModel,
  AHW52PictureGalleryContracts;

type
  TAHW52HauptfensterMenuAnzeige = record
    Familien: TFamilienMenueAnzeige;
    Aktionen: array of TFamilienMenueAktionAnzeige;
    MandantOffen, Schreibbar, PersonAktiv: Boolean;
    PersonNummer: LongInt;
  end;

  { ViewModel des Hauptfensters. Es uebersetzt den Modellkontext in
    Menuezustaende und -eintraege und ruft fuer Aktionen das Modell auf. }
  TAHW52HauptfensterViewModel = class
  private
    FModel: TAHW52HauptfensterModel;
    FLetzterKontext: TAHW52MenuContext;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetDataModule(const AData: IGenealogyDataModule);
    function AktualisiereMenue(AEntwurfAktiv: Boolean;
      AKindSprungziel: Boolean = False;
      AVerbindungsSprungziel: Boolean = False):
      TAHW52HauptfensterMenuAnzeige;
    function StarteNeuenDatensatz(ABeziehung: TNeuePersonBeziehung):
      IPersonenEntwurf;
    procedure GeheZu(ABezug, AZiel: LongInt);
    procedure Trenne(ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);
    procedure Verbinde(ABezug, AZiel: LongInt; AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoescheAktuellePerson;
    procedure AktualisiereListen;
    function PruefePlausibilitaet(
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger): Integer;
    function PruefeBilder: TAHW52BilderPruefung;
    function FuegeBildHinzu(
      const AQuelle: string): TAHW52PictureWriteResult;
    function EntferneBild(ASlot: Integer): TAHW52PictureWriteResult;
    function KonvertiereBild(
      const AQuelle: string): TAHW52PictureWriteResult;
    function EntferneAlleBilder(
      const AArchivOrdner: string): TAHW52PictureBatchResult;
    function UebernehmeBilder(
      const AQuellOrdner: string): TAHW52PictureBatchResult;
    function PruefeGrafik(AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
    property LetzterKontext: TAHW52MenuContext read FLetzterKontext;
  end;

implementation

constructor TAHW52HauptfensterViewModel.Create;
begin
  inherited Create;
  FModel := TAHW52HauptfensterModel.Create;
end;

destructor TAHW52HauptfensterViewModel.Destroy;
begin
  FModel.Free;
  inherited Destroy;
end;

procedure TAHW52HauptfensterViewModel.SetDataModule(
  const AData: IGenealogyDataModule);
begin
  FModel.SetDataModule(AData);
  FLetzterKontext := Default(TAHW52MenuContext);
end;

function TAHW52HauptfensterViewModel.AktualisiereMenue(
  AEntwurfAktiv: Boolean; AKindSprungziel: Boolean;
  AVerbindungsSprungziel: Boolean): TAHW52HauptfensterMenuAnzeige;
var
  Context: TAHW52MenuContext;
  Eingabe: TFamilienMenueEingabe;
  Aktionen: TFamilienAktionenModel;
  I: Integer;
  Anzeige: TFamilienMenueAktionAnzeige;
begin
  Result := Default(TAHW52HauptfensterMenuAnzeige);
  Context := FModel.ReadContext;
  FLetzterKontext := Context;
  Result.MandantOffen := Context.MandantOffen;
  Result.Schreibbar := Context.Schreibbar;
  Result.PersonAktiv := Context.PersonAktiv and not AEntwurfAktiv;
  Result.PersonNummer := Context.PersonNummer;

  Eingabe := Default(TFamilienMenueEingabe);
  Eingabe.DatensatzAktiv := Context.MandantOffen and Context.PersonAktiv;
  Eingabe.PersonenEntwurfAktiv := AEntwurfAktiv;
  Eingabe.PersonNummer := Context.PersonNummer;
  Eingabe.VaterNummer := Context.VaterNummer;
  Eingabe.MutterNummer := Context.MutterNummer;
  Eingabe.Geschlecht := Context.Geschlecht;
  Eingabe.KindSprungziel := AKindSprungziel;
  Eingabe.KindAdoptiert := False;
  Eingabe.VerbindungsSprungziel := AVerbindungsSprungziel;
  Result.Familien := TFamilienMenueViewModel.BereiteVor(Eingabe);
  if (not Context.MandantOffen) or (not Context.Schreibbar) then
  begin
    Result.Familien.Zustand.NeuAllgemein := False;
    Result.Familien.Zustand.NeuVater := False;
    Result.Familien.Zustand.NeuMutter := False;
    Result.Familien.Zustand.NeuKind := False;
    Result.Familien.Zustand.NeuPartner := False;
    Result.Familien.Zustand.NeuGeschwister := False;
    Result.Familien.Zustand.Verbinden := False;
    Result.Familien.Zustand.VerbindenVater := False;
    Result.Familien.Zustand.VerbindenMutter := False;
    Result.Familien.Zustand.VerbindenKind := False;
    Result.Familien.Zustand.VerbindenPartner := False;
    Result.Familien.Zustand.VaterEntfernen := False;
    Result.Familien.Zustand.MutterEntfernen := False;
    Result.Familien.Zustand.KindEntfernen := False;
    Result.Familien.Zustand.PartnerEntfernen := False;
  end;

  Aktionen := TFamilienAktionenModel.Create;
  try
    if not AEntwurfAktiv then
      FModel.BuildActions(Context, Aktionen);
    SetLength(Result.Aktionen, 0);
    for I := 0 to Aktionen.Anzahl - 1 do
    begin
      if Aktionen.Aktion(I).Trennen and
        ((not Context.MandantOffen) or (not Context.Schreibbar)) then
        Continue;
      Anzeige := TFamilienMenueViewModel.BereiteAktionVor(
        Aktionen.Aktion(I));
      SetLength(Result.Aktionen, Length(Result.Aktionen) + 1);
      Result.Aktionen[High(Result.Aktionen)] := Anzeige;
    end;
  finally
    Aktionen.Free;
  end;
end;

function TAHW52HauptfensterViewModel.StarteNeuenDatensatz(
  ABeziehung: TNeuePersonBeziehung): IPersonenEntwurf;
var
  Context: TAHW52MenuContext;
  Bezug: Integer;
  Geschlecht: string;
  Vater, Mutter: Integer;
begin
  Context := FModel.ReadContext;
  FLetzterKontext := Context;
  if ABeziehung = npbAllgemein then
    Exit(FModel.BeginneEntwurf(0, npbAllgemein, '', 0, 0));
  if not Context.PersonAktiv then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für diesen Entwurf muss eine Person ausgewählt sein.');
  Bezug := Context.PersonNummer;
  Geschlecht := Context.Geschlecht;
  Vater := Context.VaterNummer;
  Mutter := Context.MutterNummer;
  if ABeziehung = npbPartner then
  begin
    if UpperCase(Trim(Geschlecht)) = 'M' then
      ABeziehung := npbPartnerFrau
    else if UpperCase(Trim(Geschlecht)) = 'W' then
      ABeziehung := npbPartnerMann;
  end;
  Result := FModel.BeginneEntwurf(Bezug, ABeziehung, Geschlecht, Vater,
    Mutter);
end;

procedure TAHW52HauptfensterViewModel.GeheZu(ABezug, AZiel: LongInt);
begin
  if ABezug = ABezug then ;
  FModel.SelectPerson(AZiel);
end;

procedure TAHW52HauptfensterViewModel.Trenne(ABezug, AZiel: LongInt;
  AArt: TFamilienMenueArt);
begin
  FModel.TrenneBeziehung(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterViewModel.Verbinde(ABezug, AZiel: LongInt;
  AArt: TFamilienVerknuepfung);
begin
  FModel.VerbindeBeziehung(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterViewModel.EntferneBiologischeEltern(
  ANummer: LongInt);
begin
  FModel.EntferneBiologischeEltern(ANummer);
end;

procedure TAHW52HauptfensterViewModel.LoescheAktuellePerson;
var
  Context: TAHW52MenuContext;
begin
  Context := FModel.ReadContext;
  if not Context.PersonAktiv then
    raise EDataModuleWriteRequestInvalid.Create(
      'Keine Person ausgewählt.');
  FModel.LoeschePerson(Context.PersonNummer);
end;

procedure TAHW52HauptfensterViewModel.AktualisiereListen;
begin
  FModel.AktualisiereListen;
end;

function TAHW52HauptfensterViewModel.PruefePlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger): Integer;
begin
  Result := FModel.PruefePlausibilitaet(AFortschritt, AZeile);
end;

function TAHW52HauptfensterViewModel.PruefeBilder: TAHW52BilderPruefung;
begin
  Result := FModel.PruefeBilder;
end;

function TAHW52HauptfensterViewModel.FuegeBildHinzu(
  const AQuelle: string): TAHW52PictureWriteResult;
begin
  Result := FModel.FuegeBildHinzu(AQuelle);
end;

function TAHW52HauptfensterViewModel.EntferneBild(
  ASlot: Integer): TAHW52PictureWriteResult;
begin
  Result := FModel.EntferneBild(ASlot);
end;

function TAHW52HauptfensterViewModel.KonvertiereBild(
  const AQuelle: string): TAHW52PictureWriteResult;
begin
  Result := FModel.KonvertiereBild(AQuelle);
end;

function TAHW52HauptfensterViewModel.EntferneAlleBilder(
  const AArchivOrdner: string): TAHW52PictureBatchResult;
begin
  Result := FModel.EntferneAlleBilder(AArchivOrdner);
end;

function TAHW52HauptfensterViewModel.UebernehmeBilder(
  const AQuellOrdner: string): TAHW52PictureBatchResult;
begin
  Result := FModel.UebernehmeBilder(AQuellOrdner);
end;

function TAHW52HauptfensterViewModel.PruefeGrafik(
  AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
begin
  Result := FModel.PruefeGrafik(AModus);
end;

end.
