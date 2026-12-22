unit AHNDatenSchema;

interface

const
  DSEheVerbindungEheschliessung = 'Eheschliessung';
  DSEheVerbindungAndere = 'andere Beziehung';

  DSIndexNummer = 'num';
  DSIndexVater = 'vat';
  DSIndexMutter = 'mut';
  DSIndexDatensatz = 'dsn';
  DSIndexLaufnummer = 'lfn';
  DSIndexTitel = 'tit';
  DSIndexOrt = 'ort_';
  DSIndexArbeitPerson = 'Pro';
  DSIndexNameGeburt = 'namgeb';
  DSIndexRegister = 'namort';
  DSIndexQuelle = 'qu';
  DSIndexBeruf = 'ber';
  DSIndexFokoName = 'nam';
  DSIndexFokoOrt = 'ort';
  DSIndexEheNm = 'nm';
  DSIndexAusgabeAlphabetisch = 'Valf';
  DSIndexAlphabetListeName = 'namvg';
  DSIndexAlphabetListeNameGross = 'Namvg';
  DSIndexAlphabetListeDatensatz = 'ds';
  DSIndexAdoptivvater = 'adopv';
  DSIndexAdoptivmutter = 'adopm';
  DSIndexEhepartner = 'ep';
  DSIndexEheMh = 'mh';
  DSIndexVato = 'vato';
  DSIndexMuto = 'muto';
  DSIndexNachname = 'nam_';
  DSIndexPaarVater = 'v';
  DSIndexPaarMutter = 'm';
  DSIndexArbeitNa = 'na';

  DSFeldindexVater = 'Vater';
  DSFeldindexMutter = 'Mutter';
  DSFeldindexVaterKinder = 'Vater;indj';
  DSFeldindexMutterKinder = 'Mutter;indj';
  DSFilterHausname = 'hausname=';
  DSSQLAdoptionsPersonen =
    'select nummer, vater, mutter, name, vornamen, gebjahr, stjahr from awd';
  DSSQLAdoptionsReihenfolge = 'order by name,vornamen,gebjahr,nummer';
  DSSQLAdoptionsEhen = 'select nummer, epnum from mrg';

implementation

end.
