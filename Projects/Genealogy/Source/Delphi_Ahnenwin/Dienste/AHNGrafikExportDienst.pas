unit AHNGrafikExportDienst;

interface

uses Graphics, JPEG;

type
  TGrafikZeichnenFunktion = function(ACanvas: TCanvas): Boolean of object;

function ErzeugeGrafikMetadatei(AZeichnen: TGrafikZeichnenFunktion): TMetafile;
function ErzeugeGrafikMetadateiMitGroesse(AZeichnen: TGrafikZeichnenFunktion;
  ABreite, AHoehe: Integer): TMetafile;
function ErzeugeGrafikJpeg(ABreite, AHoehe: Integer; ASkala: Extended;
  AZeichnen: TGrafikZeichnenFunktion): TJPEGImage;

implementation

uses SysUtils;

function ErzeugeGrafikMetadateiMitGroesse(AZeichnen: TGrafikZeichnenFunktion;
  ABreite, AHoehe: Integer): TMetafile;
var
  Canvas: TMetafileCanvas;
begin
  if (ABreite < 1) or (AHoehe < 1) then
    raise Exception.Create('Ungueltige Metadateigroesse.');
  Result := TMetafile.Create;
  try
    Result.Width := ABreite;
    Result.Height := AHoehe;
    Canvas := TMetafileCanvas.Create(Result, 0);
    try
      if not AZeichnen(Canvas) then
        raise Exception.Create('Unbekannter Grafikmodus.');
    finally
      Canvas.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

function ErzeugeGrafikMetadatei(AZeichnen: TGrafikZeichnenFunktion): TMetafile;
begin
  Result := ErzeugeGrafikMetadateiMitGroesse(AZeichnen, 32760, 32760);
end;

function ErzeugeGrafikJpeg(ABreite, AHoehe: Integer; ASkala: Extended;
  AZeichnen: TGrafikZeichnenFunktion): TJPEGImage;
var
  Bitmap: TBitmap;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.Width := ABreite;
    Bitmap.Height := AHoehe;
    Bitmap.Canvas.Font.Size := Round(ASkala * 7);
    AZeichnen(Bitmap.Canvas);
    Result := TJPEGImage.Create;
    try
      Result.Performance := jpBestSpeed;
      Result.CompressionQuality := 90;
      Result.Assign(Bitmap);
    except
      Result.Free;
      raise;
    end;
  finally
    Bitmap.Free;
  end;
end;

end.
