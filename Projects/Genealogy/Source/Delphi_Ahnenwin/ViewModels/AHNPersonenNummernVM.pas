unit AHNPersonenNummernVM;

interface

uses AHNPersonenDaten;

type
  TPersonenNummernViewModel = class
  private
    FDetailsAktualisieren, FEintragAktualisieren: TPersonennummerAktualisieren;
  public
    constructor Create(ADetails, AEintrag: TPersonennummerAktualisieren);
    procedure DetailsVornamenVerlassen(const AVornamen: string;
      AEntwurfAktiv: Boolean);
    procedure EintragVornamenVerlassen(const AVornamen: string);
  end;

implementation

uses SysUtils, AHNPersonenNummern;

constructor TPersonenNummernViewModel.Create(
  ADetails, AEintrag: TPersonennummerAktualisieren);
begin
  inherited Create;
  FDetailsAktualisieren := ADetails;
  FEintragAktualisieren := AEintrag;
end;

procedure TPersonenNummernViewModel.DetailsVornamenVerlassen(
  const AVornamen: string; AEntwurfAktiv: Boolean);
begin
  if AEntwurfAktiv then Exit;
  FDetailsAktualisieren(Trim(AVornamen) <> '', DetailsNummernvergabe);
end;

procedure TPersonenNummernViewModel.EintragVornamenVerlassen(
  const AVornamen: string);
begin
  FEintragAktualisieren(Trim(AVornamen) <> '', EintragNummernvergabe);
end;

end.
