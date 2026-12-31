unit AHNAuswahlAktionen;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  { Wer die Suche ausgeloest hat: nur der Exit des ersten Edits behandelt
    Nicht-Zahlen im Original als wirkungslos. }
  TAuswahlSuchQuelle = (asqButton, asqNameExit, asqVornameExit);
  TAuswahlSuchart = (asaKein, asaNummer, asaName);

  TAuswahlSuchbegriff = record
    Quelle: TAuswahlSuchQuelle;
    NameOderNummer: AnsiString;
    Vorname: AnsiString;
  end;

  TAuswahlSuchauftrag = record
    Art: TAuswahlSuchart;
    Nummer: Integer;
    Name: AnsiString;
    Vorname: AnsiString;
    { edtNameOderNummerExit schreibt zusaetzlich die Zielnummer. }
    SetzeNummer: Boolean;
  end;

  { Fachlicher Adapter zwischen Inline-View und Host. }
  IAuswahlAktionen = interface(IInterface)
    ['{6F50A7BA-271B-4C01-876D-4E52C7A92BB6}']
    procedure PersonSuchen(const AAuftrag: TAuswahlSuchauftrag);
    procedure PersonOeffnen(ANummer: Integer);
    procedure BuchstabeSuchen(AKey: Word);
    procedure Schliessen;
  end;

const
  { Original: DataModule2.Table9.IndexName := 'geba' (TabSheet1Show). }
  AUSWAHL_INDEX_NAME = 'geba';

implementation

end.
