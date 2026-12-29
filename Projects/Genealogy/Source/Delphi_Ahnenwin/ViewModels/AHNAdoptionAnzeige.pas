unit AHNAdoptionAnzeige;

interface

uses AHNAdoptionVertrag;

procedure FormatiereAdoptionKandidat(const AKandidat: TAdoptionsKandidat;
  out APerson, ABeziehung: string);

implementation

uses SysUtils, AHNAdoptionUIStrings;

procedure FormatiereAdoptionKandidat(const AKandidat: TAdoptionsKandidat;
  out APerson, ABeziehung: string);
begin
  case AKandidat.Beziehung of
    abPartner: ABeziehung := AdoptionPartner;
    abElterngeschwister: ABeziehung := AdoptionElterngeschwister;
    abPate: ABeziehung := AdoptionPate;
  else
    ABeziehung := '';
  end;
  APerson := Trim(AKandidat.Person.Name + ' ' + AKandidat.Person.Vornamen) +
    AdoptionGeburtszeichen + AKandidat.Person.Gebjahr +
    AdoptionSterbezeichen + AKandidat.Person.Stjahr;
end;

end.
