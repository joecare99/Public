unit AHW52RelationshipsContracts;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TAHW52RelationshipsStatus = (arsUnavailable, arsNoPerson,
    arsInvalidPerson, arsAmbiguousPerson, arsInvalidTable, arsAvailable);
  TAHW52RelationshipPartnerStatus = (arpsUnavailable, arpsFound,
    arpsFieldMissing, arpsNotEntered, arpsInvalid, arpsNotFound,
    arpsAmbiguous);
  TAHW52PartnerNavigationStatus = (apnsSelected, apnsNotFound,
    apnsAmbiguous, apnsUnavailable);

  TAHW52RelationshipRow = record
    PartnerNumber: LongInt;
    Surname: string;
    GivenNames: string;
    Kind: string;
    Year: string;
    KindAvailable: Boolean;
    YearAvailable: Boolean;
    PartnerStatus: TAHW52RelationshipPartnerStatus;
  end;
  TAHW52RelationshipRows = array of TAHW52RelationshipRow;

  IAHW52RelationshipsRepository = interface
    ['{73F1CD99-8BA6-4A8C-B16E-54CE4B5313D0}']
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectPartner(APartnerNumber: LongInt):
      TAHW52PartnerNavigationStatus;
  end;

implementation

end.
