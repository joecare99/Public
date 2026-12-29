unit AHNAdoptionVertrag;

interface

const
  AdoptionArtVater = 'V';
  AdoptionArtMutter = 'M';
  AdoptionArtBeide = 'VM';

type
  TAdoptionsFeld = (afVater, afMutter);
  TAdoptionswertSetzen = procedure(AFeld: TAdoptionsFeld;
    ANummer: Integer) of object;
  TAdoptionsSchreibregel = procedure(const AArt: string; AVater, ANummer: Integer;
    ASetzen: TAdoptionswertSetzen);
  TAdoptionsPerson = record
    Nummer, Vater, Mutter: Integer;
    Name, Vornamen, Gebjahr, Stjahr: string;
  end;
  TAdoptionsPersonen = array of TAdoptionsPerson;
  TAdoptionsEhe = record
    Nummer, Partner: Integer;
  end;
  TAdoptionsEhen = array of TAdoptionsEhe;
  TAdoptionsBeziehung = (abKeine, abPartner, abElterngeschwister, abPate);
  TAdoptionsKandidat = record
    Person: TAdoptionsPerson;
    Beziehung: TAdoptionsBeziehung;
    Rang, Reihenfolge: Integer;
  end;
  TAdoptionsKandidaten = array of TAdoptionsKandidat;
  { AEhen enthaelt nur Beziehungen mindestens eines bekannten Elternteils. }
  TAdoptionKandidatenBerechnen = function(const APersonen: TAdoptionsPersonen;
    const AEhen: TAdoptionsEhen; APerson, AVater, AMutter: Integer;
    const APaten: string; AZeitfilter: Boolean): TAdoptionsKandidaten;
  TAdoptionKandidatFormatieren = procedure(const AKandidat: TAdoptionsKandidat;
    out APerson, ABeziehung: string);

implementation

end.
