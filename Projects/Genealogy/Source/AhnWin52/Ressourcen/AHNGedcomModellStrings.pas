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
  GedOrtsformatBundesland = 'Bundesland';
  GedOrtsformatReichsgau = 'Reichsgau';
  GedOrtsformatStaat = 'Staat';
  GedOrtsformatRegierungsbezirk = 'Regierungsbezirk';

implementation

end.
