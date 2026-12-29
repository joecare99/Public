unit AHNOFBFilterDienst;

interface

uses AHNDatenmodul, AHNOFBFilterModell;

type
  TOFBFilterDienst = class
  private
    FDaten: TDataModule2;
    FFilter: TOFBFilter;
  public
    constructor Create(ADaten: TDataModule2; const AFilter: TOFBFilter);
    function Passt: Boolean;
    property Filter: TOFBFilter read FFilter write FFilter;
  end;

implementation

constructor TOFBFilterDienst.Create(ADaten: TDataModule2;
  const AFilter: TOFBFilter);
begin
  inherited Create;
  FDaten := ADaten;
  FFilter := AFilter;
end;

function TOFBFilterDienst.Passt: Boolean;
var
  Name, Hof, Geburt, Taufe, Tod, Bestattung: AnsiString;
  Standesamt, Kirche, Scheidung: AnsiString;
  NameTreffer, OrtTreffer, HofTreffer: Boolean;
begin
  FDaten.LeseOFBFilterPerson(Name, Hof, Geburt, Taufe, Tod, Bestattung);
  HofTreffer := OFBFilterTreffer(FFilter.Hofnamen, Hof);
  NameTreffer := False;
  OrtTreffer := False;
  if not FFilter.NurHofnamen then
  begin
    NameTreffer := OFBFilterTreffer(FFilter.Namen, Name);
    OrtTreffer := OFBOrtsfilterTreffer(FFilter.Orte, Geburt, Taufe, Tod,
      Bestattung);
    if not OrtTreffer then
      if FDaten.PositioniereOFBFilterEhen then
        while FDaten.LeseOFBFilterEhe(Standesamt, Kirche, Scheidung) do
        begin
          OrtTreffer := OFBFilterTreffer(FFilter.Orte, Standesamt) or
            OFBFilterTreffer(FFilter.Orte, Kirche) or
            OFBFilterTreffer(FFilter.Orte, Scheidung);
          if not FDaten.NaechsteOFBFilterEhe then Break;
        end;
  end;
  Result := OFBFilterAuswahl(FFilter, NameTreffer, OrtTreffer, HofTreffer);
end;

end.
