unit AHW52OrtslisteContracts;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, GenealogyDataModuleAccess;

type
  TAHW52OrtslisteItems = array of string;

  IAHW52OrtslisteRepository = interface
    ['{A1E5C9D2-6B4F-4F0E-9B2A-7C3D8E1F4A61}']
    function ReadOrte: TAHW52OrtslisteItems;
    function CanEdit: Boolean;
    function LeseOrtsdetails(const AOrt: string;
      out ADetails: TAHW52OrtDetails): Boolean;
    procedure SpeichereOrt(const AAlterName, ANeuerName: string;
      const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
      AAktuellePersonNummer: LongInt);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

implementation

end.
