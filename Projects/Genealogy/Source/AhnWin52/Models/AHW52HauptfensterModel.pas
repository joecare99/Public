unit AHW52HauptfensterModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, GenealogyDataModuleAccess, AHNFamilienVerknuepfungVertrag,
  AHNPlausibilitaetsVertrag, AHNWinModel, AHW52PictureGalleryContracts;

type
  TAHW52GrafikArt = (gaVorfahrenHorizontal, gaVorfahrenVertikal,
    gaNachfahrenHorizontal, gaNachfahrenVertikal, gaFaecher);

  TAHW52GrafikPruefung = record
    Moeglich: Boolean;
    Hinweis: string;
  end;

  TAHW52BilderPruefung = record
    MandantOffen, Schreibbar, PersonAktiv, BildVorhanden,
    OrdnerBildVorhanden: Boolean;
  end;

  { Modell des Hauptfensters: liest den Menuekontext ueber das
    Datenmodul-Interface und fuehrt die Datenoperationen aus. Die View
    spricht ausschliesslich mit dem ViewModel, nie mit diesem Modell. }
  TAHW52HauptfensterModel = class
  private
    FData: IGenealogyDataModule;
  public
    procedure SetDataModule(const AData: IGenealogyDataModule);
    function ReadContext: TAHW52MenuContext;
    procedure BuildActions(const AContext: TAHW52MenuContext;
      AActions: TFamilienAktionenModel);
    function BeginneEntwurf(ABezugspersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung;
      const ABezugspersonGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
    procedure SelectPerson(ANumber: LongInt);
    procedure TrenneBeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienMenueArt);
    procedure VerbindeBeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoeschePerson(ANummer: LongInt);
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
    class function PruefeGrafikKontext(const AContext: TAHW52MenuContext;
      AModus: TAHW52GrafikArt): TAHW52GrafikPruefung; static;
    function PruefeGrafik(AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
  end;

implementation

procedure TAHW52HauptfensterModel.SetDataModule(
  const AData: IGenealogyDataModule);
begin
  FData := AData;
end;

function TAHW52HauptfensterModel.ReadContext: TAHW52MenuContext;
begin
  Result := Default(TAHW52MenuContext);
  if FData = nil then Exit;
  Result := FData.ReadMenuContext;
end;

function RelationCaption(const ARelation: TAHW52MenuRelation): string;
begin
  Result := Trim(ARelation.Name + ' ' + ARelation.Vornamen);
  if Result = '' then
    Result := 'unbekannt';
end;

procedure TAHW52HauptfensterModel.BuildActions(
  const AContext: TAHW52MenuContext; AActions: TFamilienAktionenModel);
var
  I: Integer;
  Relation: TAHW52MenuRelation;
  Caption: string;
begin
  if AActions = nil then Exit;
  AActions.Leeren;
  if not AContext.PersonAktiv or (AContext.PersonNummer <= 0) then Exit;

  if AContext.VaterNummer > 0 then
  begin
    Caption := Trim(AContext.VaterName);
    if Caption = '' then Caption := 'unbekannt';
    AActions.Paar(AContext.PersonNummer, AContext.VaterNummer, fmVater,
      'V', Caption, True);
  end;
  if AContext.MutterNummer > 0 then
  begin
    Caption := Trim(AContext.MutterName);
    if Caption = '' then Caption := 'unbekannt';
    AActions.Paar(AContext.PersonNummer, AContext.MutterNummer, fmMutter,
      'M', Caption, True);
  end;
  for I := 0 to High(AContext.Relationen) do
  begin
    Relation := AContext.Relationen[I];
    if Relation.ZielNummer <= 0 then Continue;
    Caption := RelationCaption(Relation);
    case Relation.Art of
      fmPartner:
        AActions.Paar(AContext.PersonNummer, Relation.ZielNummer, fmPartner,
          'P', Caption, Relation.Verbunden);
      fmKindBiologisch:
        AActions.Paar(AContext.PersonNummer, Relation.ZielNummer,
          fmKindBiologisch, 'K', Caption, True);
    end;
  end;
end;

function TAHW52HauptfensterModel.BeginneEntwurf(
  ABezugspersonNummer: Integer; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht: string;
  AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.BeginnePersonenEntwurf(ABezugspersonNummer, ABeziehung,
    ABezugspersonGeschlecht, AVaterNummer, AMutterNummer);
end;

procedure TAHW52HauptfensterModel.SelectPerson(ANumber: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SelectPersonNumber(ANumber);
end;

procedure TAHW52HauptfensterModel.TrenneBeziehung(ABezug, AZiel: LongInt;
  AArt: TFamilienMenueArt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.TrenneFamilienbeziehung(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterModel.VerbindeBeziehung(ABezug, AZiel: LongInt;
  AArt: TFamilienVerknuepfung);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.VerbindeFamilienperson(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterModel.EntferneBiologischeEltern(ANummer: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant ge��ffnet.');
  FData.EntferneBiologischeEltern(ANummer);
end;

procedure TAHW52HauptfensterModel.LoeschePerson(ANummer: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.LoeschePerson(ANummer);
end;

procedure TAHW52HauptfensterModel.AktualisiereListen;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.RefreshConfiguredDerivedLists;
end;

function TAHW52HauptfensterModel.PruefePlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger): Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.PruefeKonfiguriertePlausibilitaet(AFortschritt, AZeile,
    StandardPlausibilitaetsRegeln);
end;

function TAHW52HauptfensterModel.PruefeBilder: TAHW52BilderPruefung;
var
  Context: TAHW52MenuContext;
  Images: TAHW52EditPictureImages;
  I: Integer;
begin
  Result := Default(TAHW52BilderPruefung);
  Context := ReadContext;
  Result.MandantOffen := Context.MandantOffen;
  Result.Schreibbar := Context.Schreibbar;
  Result.PersonAktiv := Context.PersonAktiv;
  if (FData = nil) or not Context.MandantOffen then Exit;
  try
    Result.OrdnerBildVorhanden := FData.HasConfiguredPictures;
  except
    Result.OrdnerBildVorhanden := False;
  end;
  if not Context.PersonAktiv or (Context.PersonNummer <= 0) then Exit;
  try
    Images := FData.ReadConfiguredPersonEditPictures(Context.PersonNummer);
  except
    Exit;
  end;
  for I := 0 to High(Images) do
    if (Images[I].ErrorMessage = '') and
       (Length(Images[I].Content) > 0) then
    begin
      Result.BildVorhanden := True;
      Break;
    end;
end;

function TAHW52HauptfensterModel.FuegeBildHinzu(
  const AQuelle: string): TAHW52PictureWriteResult;
var
  Context: TAHW52MenuContext;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Context := ReadContext;
  if not Context.PersonAktiv or (Context.PersonNummer <= 0) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für ein Bild muss eine Person ausgewählt sein.');
  Result := FData.AddConfiguredPersonPicture(Context.PersonNummer, AQuelle);
end;

function TAHW52HauptfensterModel.EntferneBild(
  ASlot: Integer): TAHW52PictureWriteResult;
var
  Context: TAHW52MenuContext;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Context := ReadContext;
  if not Context.PersonAktiv or (Context.PersonNummer <= 0) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für ein Bild muss eine Person ausgewählt sein.');
  Result := FData.RemoveConfiguredPersonPicture(Context.PersonNummer, ASlot);
end;

function TAHW52HauptfensterModel.KonvertiereBild(
  const AQuelle: string): TAHW52PictureWriteResult;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.ConvertConfiguredBmpToJpeg(AQuelle);
end;

function TAHW52HauptfensterModel.EntferneAlleBilder(
  const AArchivOrdner: string): TAHW52PictureBatchResult;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.RemoveAllConfiguredPictures(AArchivOrdner);
end;

function TAHW52HauptfensterModel.UebernehmeBilder(
  const AQuellOrdner: string): TAHW52PictureBatchResult;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.ImportConfiguredPictures(AQuellOrdner);
end;

class function TAHW52HauptfensterModel.PruefeGrafikKontext(
  const AContext: TAHW52MenuContext;
  AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
var
  I: Integer;
  HasChild: Boolean;
begin
  Result := Default(TAHW52GrafikPruefung);
  if not AContext.MandantOffen or not AContext.PersonAktiv or
     (AContext.PersonNummer <= 0) then
  begin
    Result.Hinweis := 'Keine Daten verfügbar.';
    Exit;
  end;
  case AModus of
    gaVorfahrenHorizontal, gaVorfahrenVertikal:
      if (AContext.VaterNummer <= 0) and
         (AContext.MutterNummer <= 0) then
      begin
        Result.Hinweis := 'Keine Vorfahren gefunden.';
        Exit;
      end;
    gaNachfahrenHorizontal, gaNachfahrenVertikal:
      begin
        HasChild := False;
        for I := 0 to High(AContext.Relationen) do
          if (AContext.Relationen[I].Art = fmKindBiologisch) and
             (AContext.Relationen[I].ZielNummer > 0) then
          begin
            HasChild := True;
            Break;
          end;
        if not HasChild then
        begin
          Result.Hinweis := 'Keine Nachfahren gefunden.';
          Exit;
        end;
      end;
    gaFaecher: ;
  end;
  Result.Moeglich := True;
end;

function TAHW52HauptfensterModel.PruefeGrafik(
  AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
begin
  if FData = nil then
  begin
    Result := Default(TAHW52GrafikPruefung);
    Result.Hinweis := 'Keine Daten verfügbar.';
    Exit;
  end;
  Result := PruefeGrafikKontext(FData.ReadMenuContext, AModus);
end;

end.
