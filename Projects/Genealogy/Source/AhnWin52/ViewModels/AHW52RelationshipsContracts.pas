unit AHW52RelationshipsContracts;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes;

type
  TAHW52RelationshipsStatus = (arsUnavailable, arsNoPerson,
    arsInvalidPerson, arsAmbiguousPerson, arsInvalidTable, arsAvailable);
  TAHW52RelationshipPartnerStatus = (arpsUnavailable, arpsFound,
    arpsFieldMissing, arpsNotEntered, arpsInvalid, arpsNotFound,
    arpsAmbiguous);

  TAHW52RelationshipRow = record
    RecordNumber: LongInt;
    PartnerNumber: LongInt;
    Surname: string;
    GivenNames: string;
    Familienname: string;
    Personenname: string;
    BirthDisplay: string;
    DeathDisplay: string;
    RelationshipDisplay: string;
    PartnerStatus: TAHW52RelationshipPartnerStatus;
  end;
  TAHW52RelationshipRows = array of TAHW52RelationshipRow;

  IAHW52RelationshipsRepository = interface
    ['{73F1CD99-8BA6-4A8C-B16E-54CE4B5313D0}']
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectRelationship(ARecordNumber: LongInt): Boolean;
  end;

  IAHW52RelationshipSuggestions = interface
    ['{043D4235-FA80-48D0-9BEA-8A5332BE4A75}']
    procedure ReadPlaces(AValues: TStrings);
    procedure ReadSources(AValues: TStrings);
  end;

  { Optionaler Steuerkanal fuer explizite Aktualisierungen (z.B. Tabwechsel),
    die alle zwischengespeicherten Ableitungen verwerfen muessen. }
  IAHW52RelationshipsCacheControl = interface
    ['{B0F7C6A2-3E4B-4D6C-9A75-6A1E2D8C4F10}']
    procedure InvalidateDerivedCaches;
  end;

implementation

end.
