unit AHW52PictureGalleryContracts;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  { Storage-neutral picture payload for the configured tenant. }
  TAHW52PictureImage = record
    Slot: Integer;
    DisplayName: string;
    Content: array of Byte;
    ErrorMessage: string;
  end;
  TAHW52PictureImages = array of TAHW52PictureImage;

  { Storage-neutral picture payload for the person-edit image area.
    Slot 1..26 corresponds to the file letters a..z. }
  TAHW52EditPictureImage = record
    Slot: Integer;
    DisplayName: string;
    Content: array of Byte;
    ErrorMessage: string;
  end;
  TAHW52EditPictureImages = array of TAHW52EditPictureImage;

  { Implementations may load from files, a media table, or another provider. }
  IAHW52PictureGalleryRepository = interface
    ['{73F5343D-AC93-44A7-ACB5-01EB392CE149}']
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
  end;

  IAHW52EditPictureRepository = interface
    ['{9F1D6B0C-4E0A-4D8F-B5A7-7D4B8F6C2A11}']
    function ReadPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
  end;

implementation

end.
