unit AHNSucheAktionen;

interface

type
  TSucheTitelArt = (staVerwandt, staVerbindung, staKind, staVater, staMutter);

  ISucheAktionen = interface(IInterface)
    ['{779A0C17-59D6-49D1-B941-5D2EAF35B66B}']
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
  end;

const
  SUCHE_INDEX_NAME = 'namgeb';

implementation

end.
