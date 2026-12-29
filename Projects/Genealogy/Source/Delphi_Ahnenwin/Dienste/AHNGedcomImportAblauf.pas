unit AHNGedcomImportAblauf;

interface

uses AHNGedcomBaum, AHNGedcomModell, AHNGedcomBDEImport;

type
  TGedcomImportAblauf = class
  private
    FDokument: TGedcomDokument;
    FModell: TGedcomModell;
  public
    constructor Create;
    destructor Destroy; override;
    procedure LadeDatei(const ADateiname: string);
    function Importieren(AErlaubeBDEZeichenverlust: Boolean): TGedcomImportErgebnis;
  end;

implementation

constructor TGedcomImportAblauf.Create;
begin
  inherited Create;
  FDokument := TGedcomDokument.Create;
end;

destructor TGedcomImportAblauf.Destroy;
begin
  FModell.Free;
  FDokument.Free;
  inherited Destroy;
end;

procedure TGedcomImportAblauf.LadeDatei(const ADateiname: string);
begin
  FModell.Free;
  FModell := nil;
  FDokument.LadeDatei(ADateiname);
  FModell := TGedcomModell.Create(FDokument);
end;

function TGedcomImportAblauf.Importieren(
  AErlaubeBDEZeichenverlust: Boolean): TGedcomImportErgebnis;
begin
  Result := ImportiereGedcomModell(FDokument, FModell, AErlaubeBDEZeichenverlust);
end;

end.
