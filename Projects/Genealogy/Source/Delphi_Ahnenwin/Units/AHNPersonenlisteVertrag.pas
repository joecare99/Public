unit AHNPersonenlisteVertrag;

interface

uses Classes;

type
  TPersonenlistenArt = (plaEinzelpersonen, plaMehrfachEintraege);

  TPersonenlistenRasterZeile = record
    Name: string;
    Nummer: Integer;
  end;
  TPersonenlistenRaster = array of TPersonenlistenRasterZeile;

  TPersonenlistenOption = (ploGeburtsjahr, ploGeburtsort, ploTaufjahr,
    ploTaufort, ploSterbejahr, ploSterbeort, ploBestattungsjahr,
    ploBestattungsort, ploBeruf, ploIDNR);
  TPersonenlistenOptionen = set of TPersonenlistenOption;

  IPersonenlistenFortschritt = interface
    ['{44B2BA14-1A34-4C80-BE14-3A60DCCB2E91}']
    procedure Fortschritt(ANummer: Integer);
  end;

  IPersonenlistenDaten = interface
    ['{4B9C21E7-41A5-476B-A29B-0847E9F122CA}']
    function PersonenAnzahl: Integer;
    function BereiteScanVor: Integer;
    procedure Scanne(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      out ARasterZeilen: TPersonenlistenRaster);
    procedure SchliesseScan(APersonenNummer: Integer);
    function BerichtZeilenAnzahl: Integer;
    procedure OeffneBerichtsdaten;
  end;

  IPersonenlistenAnsicht = interface(IPersonenlistenFortschritt)
    ['{B041B6E3-ED46-40E6-82CB-A16F3C0A13C9}']
    function BereiteVor(APersonenlistenArt: TPersonenlistenArt;
      out AOptionen: TPersonenlistenOptionen;
      out ADuplikatFilter: string): Boolean;
    procedure BereiteFortschrittVor(APersonenlistenArt: TPersonenlistenArt);
    procedure SchliesseFortschritt;
    procedure ZeigeKeineDaten;
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    procedure ZeigeKeineTreffer;
    procedure BereiteBerichtVor(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
  end;

implementation

end.
