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

  { Implementations may load from files, a media table, or another provider. }
  IAHW52PictureGalleryRepository = interface
    ['{73F5343D-AC93-44A7-ACB5-01EB392CE149}']
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
  end;

implementation

end.
