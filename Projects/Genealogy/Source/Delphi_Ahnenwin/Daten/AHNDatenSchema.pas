unit AHNDatenSchema;

interface

const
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

  DSFeldNummer = 'Nummer';
  DSFeldVater = 'Vater';
  DSFeldMutter = 'Mutter';
  DSFeldGeschlecht = 'Geschlecht';
  DSFeldEhepartner = 'Epnum';
  DSFeldVerbindung = 'Verbind';
  DSFeldHeiratsort = 'Hort';
  DSFeldStandesamtort = 'Saort';
  DSFeldScheidungsort = 'Schort';
  DSFeldHeiratsquelle = 'Hqu';
  DSFeldStandesamtquelle = 'Saqu';
  DSFeldScheidungsquelle = 'Schqu';
  DSFeldName = 'Name';
  DSFeldVornamen = 'Vornamen';
  DSFeldGeburtsjahr = 'Gebjahr';
  DSFeldTaufjahr = 'Taufjahr';
  DSFeldSterbetag = 'Sttag';
  DSFeldSterbemonat = 'Stmonat';
  DSFeldSterbejahr = 'Stjahr';
  DSFeldBestattungstag = 'Begtag';
  DSFeldBestattungsmonat = 'Begmonat';
  DSFeldBestattungsjahr = 'Begjahr';
  DSFeldAdoptivvater = 'Av';
  DSFeldAdoptivmutter = 'Am';
  DSFeldKommentar = 'Kommentar';
  DSFeldTitel = 'Titel';
  DSFeldQuellennummer = 'N';
  DSFeldindexVater = DSFeldVater;
  DSFeldindexMutter = DSFeldMutter;
  DSFeldindexVaterKinder = 'Vater;indj';
  DSFeldindexMutterKinder = 'Mutter;indj';
  DSFilterHausname = 'hausname=';
  DSSQLAdoptionsPersonen =
    'select nummer, vater, mutter, name, vornamen, gebjahr, stjahr from awd';
  DSSQLAdoptionsReihenfolge = 'order by name,vornamen,gebjahr,nummer';
  DSSQLAdoptionsEhen = 'select nummer, epnum from mrg';

implementation

end.
