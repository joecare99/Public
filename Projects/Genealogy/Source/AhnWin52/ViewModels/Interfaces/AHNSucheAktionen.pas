unit AHNSucheAktionen;

{$mode objfpc}{$H+}

interface

type
  TSucheTitelArt = (staVerwandt, staVerbindung, staKind, staVater, staMutter);

  ISucheAktionen = interface
    ['{779A0C17-59D6-49D1-B941-5D2EAF35B66B}']
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
  end;

  ISucheDialogStarter = interface
    ['{55B7D114-F459-4D04-B4F7-D644EF6A6BA9}']
    procedure SuchdialogOeffnen;
  end;

const
  SUCHE_INDEX_NAME = 'namgeb';

implementation

end.
