unit AHNGedcomModellStrings;

{$mode objfpc}{$H+}

interface

uses AHNGedcomTags;

const
  GedNamensfaktPraefix = GedTagNAME + '/';
  GedZielfeldGeburt = 'GEBURT';
  GedZielfeldTaufe = 'TAUFE';
  GedZielfeldTod = 'TOD';
  GedZielfeldBestattung = 'BESTATTUNG';
  GedZielfeldWohnort = 'WOHNORT';
  GedZielfeldBeruf = 'BERUF';
  GedZielfeldTagPraefix = 'TAG:';
  GedOrtsformatKreis = 'Kreis';
  GedOrtsformatLandkreis = 'Landkreis';
  GedOrtsformatCounty = 'county';
  GedOrtsformatBundesland = 'Bundesland';
  GedOrtsformatReichsgau = 'Reichsgau';
  GedOrtsformatState = 'state';
  GedOrtsformatStaat = 'Staat';
  GedOrtsformatCountry = 'country';
  GedOrtsformatRegierungsbezirk = 'Regierungsbezirk';

implementation

end.
