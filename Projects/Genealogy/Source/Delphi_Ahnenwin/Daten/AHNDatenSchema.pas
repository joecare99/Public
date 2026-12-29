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
  DSFeldPersonenquelle = 'Quelle';
  DSFeldGeburtsquelle = 'Quelleg';
  DSFeldTaufquelle = 'Quellet';
  DSFeldSterbequelle = 'Quelles';
  DSFeldBestattungsquelle = 'Quelleb';
  DSFeldEhepartner = 'Epnum';
  DSFeldEheDatensatz = 'Numr';
  DSFeldVerbindung = 'Verbind';
  DSFeldHeiratstag = 'Htag';
  DSFeldHeiratsmonat = 'Hmonat';
  DSFeldHeiratsjahr = 'Hjahr';
  DSFeldHeiratszeugen = 'Trauz';
  DSFeldHeiratsort = 'Hort';
  DSFeldStandesamttag = 'Satag';
  DSFeldStandesamtmonat = 'Samonat';
  DSFeldStandesamtjahr = 'Sajahr';
  DSFeldStandesamtzeugen = 'Satrauz';
  DSFeldStandesamtort = 'Saort';
  DSFeldScheidungstag = 'Schtag';
  DSFeldScheidungsmonat = 'Schmonat';
  DSFeldScheidungsjahr = 'Schjahr';
  DSFeldScheidungsort = 'Schort';
  DSFeldHeiratsquelle = 'Hqu';
  DSFeldStandesamtquelle = 'Saqu';
  DSFeldScheidungsquelle = 'Schqu';
  DSFelderEheSpiegel: array[0..17] of string = (
    DSFeldVerbindung, DSFeldHeiratstag, DSFeldHeiratsmonat,
    DSFeldHeiratsjahr, DSFeldHeiratszeugen,
    DSFeldHeiratsquelle, DSFeldHeiratsort,
    DSFeldStandesamttag, DSFeldStandesamtmonat,
    DSFeldStandesamtjahr, DSFeldStandesamtzeugen,
    DSFeldStandesamtquelle, DSFeldStandesamtort,
    DSFeldScheidungstag, DSFeldScheidungsmonat,
    DSFeldScheidungsjahr, DSFeldScheidungsort,
    DSFeldScheidungsquelle);
  DSFeldName = 'Name';
  DSFeldVornamen = 'Vornamen';
  DSFeldGeburtsjahr = 'Gebjahr';
  DSFeldGeburtsmonat = 'Gebmonat';
  DSFeldGeburtstag = 'Gebtag';
  DSFeldTaufjahr = 'Taufjahr';
  DSFeldTaufmonat = 'Taufmonat';
  DSFeldTauftag = 'Tauftag';
  DSFeldIndexjahr = 'Indj';
  DSFeldIndexmonat = 'Indm';
  DSFeldIndextag = 'Indt';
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
