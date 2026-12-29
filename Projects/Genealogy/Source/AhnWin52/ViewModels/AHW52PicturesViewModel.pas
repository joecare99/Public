unit AHW52PicturesViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52PictureGalleryContracts;

type
  IAHW52PicturesViewModel = interface
    ['{376B7016-9FDD-4A8C-B218-7F853C6D72E4}']
    function LoadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
  end;

function CreateAHW52PicturesViewModel(
  const ARepository: IAHW52PictureGalleryRepository): IAHW52PicturesViewModel;

implementation

uses
  SysUtils;

const
  MaxPictureDimension = 8192;
  MaxPicturePixels = 40000000;

type
  TAHW52PicturesViewModel = class(TInterfacedObject,
    IAHW52PicturesViewModel)
  private
    FRepository: IAHW52PictureGalleryRepository;
    function HasBoundedJPEGDimensions(const AContent: TBytes): Boolean;
  public
    constructor Create(const ARepository: IAHW52PictureGalleryRepository);
    function LoadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
  end;

constructor TAHW52PicturesViewModel.Create(
  const ARepository: IAHW52PictureGalleryRepository);
begin
  inherited Create;
  if ARepository = nil then
    raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
end;

function TAHW52PicturesViewModel.HasBoundedJPEGDimensions(
  const AContent: TBytes): Boolean;
var
  Position, Marker, SegmentLength, Width, Height: Integer;
begin
  Result := False;
  if (Length(AContent) < 4) or
     (AContent[0] <> $FF) or (AContent[1] <> $D8) then Exit;
  Position := 2;
  while Position < Length(AContent) do
  begin
    if AContent[Position] <> $FF then Exit;
    while (Position < Length(AContent)) and
      (AContent[Position] = $FF) do
      Inc(Position);
    if Position >= Length(AContent) then Exit;
    Marker := AContent[Position];
    Inc(Position);
    if Marker in [$D9, $DA] then Exit;
    if Marker in [$01, $D0..$D8] then Continue;
    if Position + 1 >= Length(AContent) then Exit;
    SegmentLength := (Integer(AContent[Position]) shl 8) or
      AContent[Position + 1];
    if (SegmentLength < 2) or
       (SegmentLength > Length(AContent) - Position) then Exit;
    if Marker in [$C0..$C3, $C5..$C7, $C9..$CB, $CD..$CF] then
    begin
      if SegmentLength < 8 then Exit;
      Height := (Integer(AContent[Position + 3]) shl 8) or
        AContent[Position + 4];
      Width := (Integer(AContent[Position + 5]) shl 8) or
        AContent[Position + 6];
      Result := (Width > 0) and (Height > 0) and
        (Width <= MaxPictureDimension) and (Height <= MaxPictureDimension) and
        (QWord(Width) * QWord(Height) <= MaxPicturePixels);
      Exit;
    end;
    Inc(Position, SegmentLength);
  end;
end;

function TAHW52PicturesViewModel.LoadPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
var
  I: Integer;
begin
  Result := FRepository.ReadPersonPictures(APersonNumber);
  for I := 0 to High(Result) do
    if (Result[I].ErrorMessage = '') and
       not HasBoundedJPEGDimensions(Result[I].Content) then
    begin
      Result[I].ErrorMessage := 'JPEG ist ungueltig oder zu gross.';
      SetLength(Result[I].Content, 0);
    end;
end;

function CreateAHW52PicturesViewModel(
  const ARepository: IAHW52PictureGalleryRepository): IAHW52PicturesViewModel;
begin
  Result := TAHW52PicturesViewModel.Create(ARepository);
end;

end.
