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

  { Ergebnis einer Bild-Schreiboperation. FileName ist der vergebene oder
    archivierte Dateiname ohne Mandantenpfad. }
  TAHW52PictureWriteResult = record
    Success: Boolean;
    Slot: Integer;
    FileName: string;
    Message: string;
  end;

  { Einzelergebnis einer Sammelaktion (Verzeichnis uebernehmen bzw. alle
    Bilder archivieren). Die Namen sind ohne Pfadangabe. }
  TAHW52PictureBatchEntry = record
    SourceName: string;
    TargetName: string;
    Success: Boolean;
    Message: string;
  end;
  TAHW52PictureBatchEntries = array of TAHW52PictureBatchEntry;

  { Ergebnis und Ergebnisbericht einer Sammelaktion. }
  TAHW52PictureBatchResult = record
    Success: Boolean;
    ProcessedCount: Integer;
    FailedCount: Integer;
    SkippedCount: Integer;
    TargetName: string;
    Message: string;
    Entries: TAHW52PictureBatchEntries;
  end;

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

  IAHW52PictureWriteRepository = interface
    ['{6C3A8E21-7B4D-4C9F-9A52-2D8E1F4B7C90}']
    function HasAnyPictures: Boolean;
    function AddPersonPicture(APersonNumber: LongInt;
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemovePersonPicture(APersonNumber: LongInt;
      ASlot: Integer): TAHW52PictureWriteResult;
    function ConvertBmpToJpeg(
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveAllPictures(
      const AArchiveFolderName: string): TAHW52PictureBatchResult;
    function ImportPictures(
      const ASourceDirectory: string): TAHW52PictureBatchResult;
  end;

implementation

end.
