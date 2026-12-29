unit WPPDFVectorRenderer;

interface

uses
  Graphics, fpPDF;

procedure RenderMetafileToPDF(const AMetafile: TMetafile;
  const ADocument: TPDFDocument; const APage: TPDFPage);

implementation

uses
  Windows, SysUtils, Classes, Math, JPEG;

const
  EMR_SETBKMODE = 18;
  EMR_SETTEXTCOLOR = 24;
  EMR_SETTEXTALIGN = 22;
  EMR_SELECTOBJECT = 37;
  EMR_CREATEPEN = 38;
  EMR_CREATEBRUSHINDIRECT = 39;
  EMR_DELETEOBJECT = 40;
  EMR_ELLIPSE = 42;
  EMR_MOVETOEX = 27;
  EMR_LINETO = 54;
  EMR_RECTANGLE = 43;
  EMR_ROUNDRECT = 44;
  EMR_STRETCHBLT = 77;
  EMR_STRETCHDIBITS = 81;
  EMR_CREATEFONTINDIRECTW = 82;
  EMR_EXTTEXTOUTW = 84;

  BS_SOLID = 0;
  BS_NULL = 1;
  PS_SOLID = 0;
  PS_DASH = 1;
  PS_DOT = 2;
  PS_DASHDOT = 3;
  PS_DASHDOTDOT = 4;
  PS_NULL = 5;
  ETO_GLYPH_INDEX = $0010;
  ETO_PDY = $2000;
  TA_RIGHT = 2;
  TA_CENTER = 6;
  TA_BOTTOM = 8;
  TA_BASELINE = 24;
  STOCK_OBJECT_FLAG = $80000000;
  WC_NO_BEST_FIT_CHARS = $00000400;

type
  TWPObjectKind = (wokNone, wokPen, wokBrush, wokFont);

  TWPEmfObject = record
    Kind: TWPObjectKind;
    Style: DWORD;
    Color: COLORREF;
    PenWidth: Integer;
    FontHeight: Integer;
    FontWeight: Integer;
    FontItalic: Boolean;
    FontUnderline: Boolean;
    FontStrikeOut: Boolean;
    FontFace: string;
  end;
  TWPEmfObjectArray = array of TWPEmfObject;

  TWPEmfHeader = packed record
    RecordType: DWORD;
    Size: DWORD;
  end;

  TWPEmrSetColor = packed record
    Header: TWPEmfHeader;
    Color: COLORREF;
  end;

  TWPEmrSetMode = packed record
    Header: TWPEmfHeader;
    Mode: DWORD;
  end;

  TWPEmrCreatePen = packed record
    Header: TWPEmfHeader;
    Handle: DWORD;
    Style: DWORD;
    Width: TPoint;
    Color: COLORREF;
  end;

  TWPEmrCreateBrush = packed record
    Header: TWPEmfHeader;
    Handle: DWORD;
    Style: DWORD;
    Color: COLORREF;
    Hatch: DWORD;
  end;

  TWPEmrSelectObject = packed record
    Header: TWPEmfHeader;
    Handle: DWORD;
  end;

  TWPLogFontW = packed record
    Height: Longint;
    Width: Longint;
    Escapement: Longint;
    Orientation: Longint;
    Weight: Longint;
    Italic: Byte;
    Underline: Byte;
    StrikeOut: Byte;
    CharSet: Byte;
    OutPrecision: Byte;
    ClipPrecision: Byte;
    Quality: Byte;
    PitchAndFamily: Byte;
    FaceName: array[0..LF_FACESIZE - 1] of WideChar;
  end;

  TWPEmrExtTextOutW = packed record
    Header: TWPEmfHeader;
    Bounds: TRect;
    GraphicsMode: DWORD;
    ExScale: Single;
    EyScale: Single;
    Reference: TPoint;
    CharCount: DWORD;
    OffsetString: DWORD;
    Options: DWORD;
    TextRect: TRect;
    OffsetDx: DWORD;
  end;

  TWPEmrRect = packed record
    Header: TWPEmfHeader;
    Bounds: TRect;
  end;

  TWPEmrRoundRect = packed record
    Header: TWPEmfHeader;
    Bounds: TRect;
    Corner: TPoint;
  end;

  TWPEmrPoint = packed record
    Header: TWPEmfHeader;
    Point: TPoint;
  end;

  TWPEmrStretchDIBits = packed record
    Header: TWPEmfHeader;
    Bounds: TRect;
    XDest: Longint;
    YDest: Longint;
    XSrc: Longint;
    YSrc: Longint;
    CxSrc: Longint;
    CySrc: Longint;
    OffsetBmi: DWORD;
    SizeBmi: DWORD;
    OffsetBits: DWORD;
    SizeBits: DWORD;
    Usage: DWORD;
    Rop: DWORD;
    CxDest: Longint;
    CyDest: Longint;
  end;

  TWPEmrStretchBlt = packed record
    Header: TWPEmfHeader;
    Bounds: TRect;
    XDest: Longint;
    YDest: Longint;
    CxDest: Longint;
    CyDest: Longint;
    Rop: DWORD;
    XSrc: Longint;
    YSrc: Longint;
    SourceTransform: TXForm;
    BackgroundColor: COLORREF;
    Usage: DWORD;
    OffsetBmi: DWORD;
    SizeBmi: DWORD;
    OffsetBits: DWORD;
    SizeBits: DWORD;
    CxSrc: Longint;
    CySrc: Longint;
  end;

  TWPBitmapFileHeader = packed record
    Signature: Word;
    Size: DWORD;
    Reserved1: Word;
    Reserved2: Word;
    BitsOffset: DWORD;
  end;

  TWPEmfContext = class
  public
    Document: TPDFDocument;
    Page: TPDFPage;
    Objects: TWPEmfObjectArray;
    CurrentPen: TWPEmfObject;
    CurrentBrush: TWPEmfObject;
    CurrentFont: TWPEmfObject;
    CurrentPoint: TPoint;
    TextColor: COLORREF;
    TextAlign: DWORD;
    ErrorMessage: string;
    constructor Create(ADocument: TPDFDocument; APage: TPDFPage);
    procedure ProcessRecord(ARecord: PEnhMetaRecord);
    procedure SelectObject(AHandle: DWORD);
    procedure DrawLineTo(const APoint: TPoint);
    procedure DrawRectangle(const ARect: TRect; const ARound: TPoint);
    procedure DrawEllipse(const ARect: TRect);
    procedure DrawTextRecord(ARecord: PEnhMetaRecord);
    procedure DrawDIBits(ARecord: PEnhMetaRecord);
  end;

function OffsetPointer(APointer: Pointer; AOffset: Integer): Pointer;
begin
  Result := Pointer(Integer(APointer) + AOffset);
end;

function PDFColor(AColor: COLORREF): TARGBColor;
begin
  Result := ((AColor and $000000FF) shl 16) or
    (AColor and $0000FF00) or ((AColor and $00FF0000) shr 16);
end;

function ToWinAnsi(const AText: WideString): UTF8String;
var
  Count: Integer;
  UsedDefault: BOOL;
  WinAnsi: AnsiString;
begin
  Result := '';
  if AText = '' then
    Exit;
  UsedDefault := False;
  Count := WideCharToMultiByte(1252, WC_NO_BEST_FIT_CHARS, PWideChar(AText),
    Length(AText), nil, 0, nil, @UsedDefault);
  if (Count = 0) or UsedDefault then
    raise EPDF.Create('PDF text contains characters outside WinAnsi.');
  SetLength(WinAnsi, Count);
  UsedDefault := False;
  if WideCharToMultiByte(1252, WC_NO_BEST_FIT_CHARS, PWideChar(AText),
    Length(AText), PAnsiChar(WinAnsi), Count, nil, @UsedDefault) <> Count then
    raise EPDF.Create('Could not encode PDF text as WinAnsi.');
  if UsedDefault then
    raise EPDF.Create('PDF text contains characters outside WinAnsi.');
  Result := UTF8Encode(AText);
end;

function FontName(const AFont: TWPEmfObject): string;
var
  Family: string;
begin
  Family := LowerCase(AFont.FontFace);
  if (Family = 'times new roman') or (Family = 'times') then
  begin
    Result := 'Times-Roman';
    if AFont.FontWeight >= FW_BOLD then
      Result := 'Times-Bold';
    if AFont.FontItalic then
      if AFont.FontWeight >= FW_BOLD then
        Result := 'Times-BoldItalic'
      else
        Result := 'Times-Italic';
  end
  else if (Family = 'courier new') or (Family = 'courier') then
  begin
    Result := 'Courier';
    if AFont.FontWeight >= FW_BOLD then
      Result := 'Courier-Bold';
    if AFont.FontItalic then
      if AFont.FontWeight >= FW_BOLD then
        Result := 'Courier-BoldOblique'
      else
        Result := 'Courier-Oblique';
  end
  else
  begin
    Result := 'Helvetica';
    if AFont.FontWeight >= FW_BOLD then
      Result := 'Helvetica-Bold';
    if AFont.FontItalic then
      if AFont.FontWeight >= FW_BOLD then
        Result := 'Helvetica-BoldOblique'
      else
        Result := 'Helvetica-Oblique';
  end;
end;

function EnumMetafileRecord(DC: HDC; HandleTable: PHandleTable;
  MetaRecord: PEnhMetaRecord; ObjectCount: Integer; Data: Pointer): Integer;
  stdcall;
var
  Context: TWPEmfContext;
begin
  Context := TWPEmfContext(Data);
  try
    Context.ProcessRecord(MetaRecord);
    Result := 1;
  except
    on E: Exception do
    begin
      Context.ErrorMessage := E.Message;
      Result := 0;
    end;
  end;
end;

constructor TWPEmfContext.Create(ADocument: TPDFDocument; APage: TPDFPage);
begin
  inherited Create;
  Document := ADocument;
  Page := APage;
  SetLength(Objects, 64);
  CurrentPen.Kind := wokPen;
  CurrentPen.Style := PS_SOLID;
  CurrentPen.Color := RGB(0, 0, 0);
  CurrentPen.PenWidth := 1;
  CurrentBrush.Kind := wokBrush;
  CurrentBrush.Style := BS_SOLID;
  CurrentBrush.Color := RGB(255, 255, 255);
  CurrentFont.Kind := wokFont;
  CurrentFont.FontFace := 'Arial';
  CurrentFont.FontHeight := 12;
  CurrentFont.FontWeight := FW_NORMAL;
  TextColor := RGB(0, 0, 0);
  TextAlign := TA_LEFT or TA_TOP;
end;

procedure TWPEmfContext.SelectObject(AHandle: DWORD);
var
  Index: Integer;
  Stock: DWORD;
  Obj: TWPEmfObject;
begin
  if (AHandle and STOCK_OBJECT_FLAG) <> 0 then
  begin
    Stock := AHandle and not STOCK_OBJECT_FLAG;
    case Stock of
      WHITE_BRUSH:
        begin
          CurrentBrush.Kind := wokBrush;
          CurrentBrush.Style := BS_SOLID;
          CurrentBrush.Color := RGB(255, 255, 255);
        end;
      LTGRAY_BRUSH:
        begin
          CurrentBrush.Kind := wokBrush;
          CurrentBrush.Style := BS_SOLID;
          CurrentBrush.Color := RGB(192, 192, 192);
        end;
      GRAY_BRUSH:
        begin
          CurrentBrush.Kind := wokBrush;
          CurrentBrush.Style := BS_SOLID;
          CurrentBrush.Color := RGB(128, 128, 128);
        end;
      DKGRAY_BRUSH:
        begin
          CurrentBrush.Kind := wokBrush;
          CurrentBrush.Style := BS_SOLID;
          CurrentBrush.Color := RGB(64, 64, 64);
        end;
      BLACK_BRUSH:
        begin
          CurrentBrush.Kind := wokBrush;
          CurrentBrush.Style := BS_SOLID;
          CurrentBrush.Color := RGB(0, 0, 0);
        end;
      NULL_BRUSH:
        begin
          CurrentBrush.Kind := wokBrush;
          CurrentBrush.Style := BS_NULL;
        end;
      WHITE_PEN, BLACK_PEN, NULL_PEN:
        begin
          CurrentPen.Kind := wokPen;
          CurrentPen.Style := PS_SOLID;
          CurrentPen.Color := RGB(0, 0, 0);
          CurrentPen.PenWidth := 1;
          if Stock = WHITE_PEN then
            CurrentPen.Color := RGB(255, 255, 255)
          else if Stock = NULL_PEN then
            CurrentPen.Style := PS_NULL;
        end;
      else
        Exit;
    end;
    Exit;
  end;

  Index := Integer(AHandle);
  if (Index < 0) or (Index >= Length(Objects)) then
    Exit;
  Obj := Objects[Index];
  case Obj.Kind of
    wokPen:
      CurrentPen := Obj;
    wokBrush:
      CurrentBrush := Obj;
    wokFont:
      CurrentFont := Obj;
  end;
end;

procedure TWPEmfContext.DrawLineTo(const APoint: TPoint);
var
  PenStyle: TPDFPenStyle;
  Width: Integer;
begin
  if CurrentPen.Style <> PS_NULL then
  begin
    case CurrentPen.Style and $0F of
      PS_DASH: PenStyle := ppsDash;
      PS_DOT: PenStyle := ppsDot;
      PS_DASHDOT: PenStyle := ppsDashDot;
      PS_DASHDOTDOT: PenStyle := ppsDashDotDot;
      else PenStyle := ppsSolid;
    end;
    Width := CurrentPen.PenWidth;
    if Width <= 0 then
      Width := 1;
    Page.SetColor(PDFColor(CurrentPen.Color), True);
    Page.SetPenStyle(PenStyle, Width);
    Page.DrawLine(CurrentPoint.X, CurrentPoint.Y, APoint.X, APoint.Y,
      Width, True);
  end;
  CurrentPoint := APoint;
end;

procedure TWPEmfContext.DrawRectangle(const ARect: TRect;
  const ARound: TPoint);
var
  LeftPos, TopPos, Width, Height, Radius: Integer;
  Fill: Boolean;
  Stroke: Boolean;
  PenStyle: TPDFPenStyle;
  PenWidth: Integer;
begin
  LeftPos := ARect.Left;
  TopPos := ARect.Top;
  Width := ARect.Right - ARect.Left;
  Height := ARect.Bottom - ARect.Top;
  if Width < 0 then
  begin
    Inc(LeftPos, Width);
    Width := -Width;
  end;
  if Height < 0 then
  begin
    Inc(TopPos, Height);
    Height := -Height;
  end;
  Fill := CurrentBrush.Style <> BS_NULL;
  Stroke := CurrentPen.Style <> PS_NULL;
  if (Width = 0) or (Height = 0) or not (Fill or Stroke) then
    Exit;
  PenWidth := CurrentPen.PenWidth;
  if PenWidth <= 0 then
    PenWidth := 1;
  case CurrentPen.Style and $0F of
    PS_DASH: PenStyle := ppsDash;
    PS_DOT: PenStyle := ppsDot;
    PS_DASHDOT: PenStyle := ppsDashDot;
    PS_DASHDOTDOT: PenStyle := ppsDashDotDot;
    else PenStyle := ppsSolid;
  end;
  Page.SetColor(PDFColor(CurrentPen.Color), True);
  Page.SetColor(PDFColor(CurrentBrush.Color), False);
  Page.SetPenStyle(PenStyle, PenWidth);
  if (ARound.X > 0) or (ARound.Y > 0) then
  begin
    Radius := ARound.X;
    if ARound.Y > 0 then
      Radius := Min(Radius, ARound.Y);
    Radius := Radius div 2;
    Page.DrawRoundedRect(LeftPos, TopPos + Height, Width, Height, Radius,
      PenWidth, Fill, Stroke);
  end
  else
    Page.DrawRect(LeftPos, TopPos + Height, Width, Height, PenWidth,
      Fill, Stroke);
end;

procedure TWPEmfContext.DrawEllipse(const ARect: TRect);
var
  LeftPos, TopPos, Width, Height, PenWidth: Integer;
  Fill, Stroke: Boolean;
  PenStyle: TPDFPenStyle;
begin
  LeftPos := ARect.Left;
  TopPos := ARect.Top;
  Width := ARect.Right - ARect.Left;
  Height := ARect.Bottom - ARect.Top;
  if Width < 0 then
  begin
    Inc(LeftPos, Width);
    Width := -Width;
  end;
  if Height < 0 then
  begin
    Inc(TopPos, Height);
    Height := -Height;
  end;
  Fill := CurrentBrush.Style <> BS_NULL;
  Stroke := CurrentPen.Style <> PS_NULL;
  if (Width = 0) or (Height = 0) or not (Fill or Stroke) then
    Exit;
  PenWidth := CurrentPen.PenWidth;
  if PenWidth <= 0 then
    PenWidth := 1;
  case CurrentPen.Style and $0F of
    PS_DASH: PenStyle := ppsDash;
    PS_DOT: PenStyle := ppsDot;
    PS_DASHDOT: PenStyle := ppsDashDot;
    PS_DASHDOTDOT: PenStyle := ppsDashDotDot;
    else PenStyle := ppsSolid;
  end;
  Page.SetColor(PDFColor(CurrentPen.Color), True);
  Page.SetColor(PDFColor(CurrentBrush.Color), False);
  Page.SetPenStyle(PenStyle, PenWidth);
  Page.DrawEllipse(LeftPos, TopPos + Height, Width, Height, PenWidth,
    Fill, Stroke);
end;

procedure TWPEmfContext.DrawTextRecord(ARecord: PEnhMetaRecord);
var
  TextRecord: TWPEmrExtTextOutW;
  Text: WideString;
  EncodedText: UTF8String;
  TextPointer: PWideChar;
  FontIndex: Integer;
  FontSize: Integer;
  Baseline, XPos: Integer;
  TextWidth: Integer;
  I: Integer;
  Advance: PLongint;
begin
  if ARecord^.nSize < SizeOf(TextRecord) then
    raise EPDF.Create('Invalid EMF text record.');
  Move(ARecord^, TextRecord, SizeOf(TextRecord));
  if TextRecord.CharCount = 0 then
    Exit;
  if (TextRecord.Options and ETO_GLYPH_INDEX) <> 0 then
    raise EPDF.Create('Glyph-indexed EMF text is not supported.');
  if TextRecord.CharCount > 32767 then
    raise EPDF.Create('EMF text record exceeds the supported length.');
  if (TextRecord.OffsetString < SizeOf(TextRecord)) or
    (Int64(TextRecord.OffsetString) +
    Int64(TextRecord.CharCount) * SizeOf(WideChar) > ARecord^.nSize) then
    raise EPDF.Create('Invalid EMF text string offset.');

  SetLength(Text, TextRecord.CharCount);
  TextPointer := PWideChar(OffsetPointer(ARecord, TextRecord.OffsetString));
  Move(TextPointer^, PWideChar(Text)^, TextRecord.CharCount * SizeOf(WideChar));
  EncodedText := ToWinAnsi(Text);
  FontSize := Abs(CurrentFont.FontHeight);
  if FontSize = 0 then
    FontSize := 12;
  FontIndex := Document.AddFont(FontName(CurrentFont));
  Page.SetFont(FontIndex, FontSize);
  Page.SetColor(PDFColor(TextColor), False);

  XPos := TextRecord.Reference.X;
  TextWidth := 0;
  if TextRecord.OffsetDx <> 0 then
  begin
    if (Int64(TextRecord.OffsetDx) + Int64(TextRecord.CharCount) *
      SizeOf(Longint) * (1 + Ord((TextRecord.Options and ETO_PDY) <> 0)) >
      ARecord^.nSize) then
      raise EPDF.Create('Invalid EMF text advance offset.');
    Advance := PLongint(OffsetPointer(ARecord, TextRecord.OffsetDx));
    for I := 0 to TextRecord.CharCount - 1 do
    begin
      Inc(TextWidth, Advance^);
      if (TextRecord.Options and ETO_PDY) <> 0 then
        Inc(Advance);
      Inc(Advance);
    end;
  end;
  case TextAlign and $06 of
    TA_RIGHT: Dec(XPos, TextWidth);
    TA_CENTER: Dec(XPos, TextWidth div 2);
  end;
  Baseline := TextRecord.Reference.Y;
  if (TextAlign and TA_BASELINE) = TA_BASELINE then
    { already on baseline }
  else if (TextAlign and TA_BOTTOM) = TA_BOTTOM then
    Dec(Baseline, FontSize)
  else
    Inc(Baseline, FontSize);
  Page.WriteText(XPos, Baseline, UTF8String(EncodedText), 0,
    CurrentFont.FontUnderline, CurrentFont.FontStrikeOut);
end;

procedure TWPEmfContext.DrawDIBits(ARecord: PEnhMetaRecord);
var
  R: TWPEmrStretchDIBits;
  StretchBltRecord: TWPEmrStretchBlt;
  BitmapHeader: TWPBitmapFileHeader;
  BitmapStream, JpegStream: TMemoryStream;
  Bitmap, CroppedBitmap, ImageBitmap: Graphics.TBitmap;
  Jpeg: TJPEGImage;
  ImageIndex: Integer;
  ImageWidth, ImageHeight: Integer;
  SourceRect: TRect;
  TargetRect: TRect;
begin
  if ARecord^.iType = EMR_STRETCHBLT then
  begin
    if ARecord^.nSize < SizeOf(StretchBltRecord) then
      raise EPDF.Create('Invalid EMF StretchBlt record.');
    Move(ARecord^, StretchBltRecord, SizeOf(StretchBltRecord));
    if (Abs(StretchBltRecord.SourceTransform.eM11 - 1) > 0.001) or
      (Abs(StretchBltRecord.SourceTransform.eM12) > 0.001) or
      (Abs(StretchBltRecord.SourceTransform.eM21) > 0.001) or
      (Abs(StretchBltRecord.SourceTransform.eM22 - 1) > 0.001) or
      (Abs(StretchBltRecord.SourceTransform.eDx) > 0.001) or
      (Abs(StretchBltRecord.SourceTransform.eDy) > 0.001) then
      raise EPDF.Create('Transformed EMF source bitmaps are not supported.');
    FillChar(R, SizeOf(R), 0);
    R.XDest := StretchBltRecord.XDest;
    R.YDest := StretchBltRecord.YDest;
    R.XSrc := StretchBltRecord.XSrc;
    R.YSrc := StretchBltRecord.YSrc;
    R.CxSrc := StretchBltRecord.CxSrc;
    R.CySrc := StretchBltRecord.CySrc;
    R.OffsetBmi := StretchBltRecord.OffsetBmi;
    R.SizeBmi := StretchBltRecord.SizeBmi;
    R.OffsetBits := StretchBltRecord.OffsetBits;
    R.SizeBits := StretchBltRecord.SizeBits;
    R.Usage := StretchBltRecord.Usage;
    R.Rop := StretchBltRecord.Rop;
    R.CxDest := StretchBltRecord.CxDest;
    R.CyDest := StretchBltRecord.CyDest;
  end
  else
  begin
    if ARecord^.nSize < SizeOf(R) then
      raise EPDF.Create('Invalid EMF bitmap record.');
    Move(ARecord^, R, SizeOf(R));
  end;
  if (R.SizeBmi = 0) or (R.SizeBits = 0) or
    (Int64(R.OffsetBmi) + R.SizeBmi > ARecord^.nSize) or
    (Int64(R.OffsetBits) + R.SizeBits > ARecord^.nSize) then
    raise EPDF.Create('EMF bitmap data is incomplete.');
  if R.Rop <> SRCCOPY then
    raise EPDF.Create('Non-copy EMF bitmap raster operations are not supported.');
  if (R.CxDest <= 0) or (R.CyDest <= 0) or
    (R.CxSrc <= 0) or (R.CySrc <= 0) then
    raise EPDF.Create('Mirrored or empty EMF bitmap is not supported.');

  BitmapStream := TMemoryStream.Create;
  JpegStream := TMemoryStream.Create;
  Bitmap := Graphics.TBitmap.Create;
  CroppedBitmap := nil;
  ImageBitmap := nil;
  Jpeg := TJPEGImage.Create;
  try
    FillChar(BitmapHeader, SizeOf(BitmapHeader), 0);
    BitmapHeader.Signature := $4D42;
    BitmapHeader.Size := SizeOf(BitmapHeader) + R.SizeBmi + R.SizeBits;
    BitmapHeader.BitsOffset := SizeOf(BitmapHeader) + R.SizeBmi;
    BitmapStream.WriteBuffer(BitmapHeader, SizeOf(BitmapHeader));
    BitmapStream.WriteBuffer(OffsetPointer(ARecord, R.OffsetBmi)^, R.SizeBmi);
    BitmapStream.WriteBuffer(OffsetPointer(ARecord, R.OffsetBits)^, R.SizeBits);
    BitmapStream.Position := 0;
    Bitmap.LoadFromStream(BitmapStream);

    if (R.XSrc <> 0) or (R.YSrc <> 0) or
      (R.CxSrc <> Bitmap.Width) or (R.CySrc <> Bitmap.Height) then
    begin
      if (R.XSrc < 0) or (R.YSrc < 0) or
        (R.XSrc + R.CxSrc > Bitmap.Width) or
        (R.YSrc + R.CySrc > Bitmap.Height) then
        raise EPDF.Create('EMF bitmap source rectangle is outside the image.');
      CroppedBitmap := Graphics.TBitmap.Create;
      CroppedBitmap.PixelFormat := pf24bit;
      CroppedBitmap.Width := R.CxSrc;
      CroppedBitmap.Height := R.CySrc;
      SourceRect := Rect(R.XSrc, R.YSrc, R.XSrc + R.CxSrc,
        R.YSrc + R.CySrc);
      TargetRect := Rect(0, 0, R.CxSrc, R.CySrc);
      CroppedBitmap.Canvas.CopyRect(TargetRect, Bitmap.Canvas, SourceRect);
      ImageBitmap := CroppedBitmap;
    end;

    if ImageBitmap = nil then
      ImageBitmap := Bitmap;
    ImageWidth := ImageBitmap.Width;
    ImageHeight := ImageBitmap.Height;
    Jpeg.Assign(ImageBitmap);
    Jpeg.CompressionQuality := 90;
    Jpeg.SaveToStream(JpegStream);
    JpegStream.Position := 0;
    ImageIndex := Document.Images.AddJPEGStream(JpegStream,
      ImageWidth, ImageHeight);
    Page.DrawImage(R.XDest, R.YDest + R.CyDest,
      R.CxDest, R.CyDest, ImageIndex);
  finally
    Jpeg.Free;
    CroppedBitmap.Free;
    Bitmap.Free;
    JpegStream.Free;
    BitmapStream.Free;
  end;
end;

procedure TWPEmfContext.ProcessRecord(ARecord: PEnhMetaRecord);
var
  PenRecord: TWPEmrCreatePen;
  BrushRecord: TWPEmrCreateBrush;
  SelectRecord: TWPEmrSelectObject;
  FontHandle: DWORD;
  LogFont: TWPLogFontW;
  Obj: TWPEmfObject;
  SetColorRecord: TWPEmrSetColor;
  SetModeRecord: TWPEmrSetMode;
  RectRecord: TWPEmrRect;
  RoundRectRecord: TWPEmrRoundRect;
  PointRecord: TWPEmrPoint;
  Index: Integer;
begin
  case ARecord^.iType of
    EMR_CREATEPEN:
      begin
        if ARecord^.nSize < SizeOf(PenRecord) then
          raise EPDF.Create('Invalid EMF pen record.');
        Move(ARecord^, PenRecord, SizeOf(PenRecord));
        Index := Integer(PenRecord.Handle);
        if Index > 65535 then
          raise EPDF.Create('EMF pen handle exceeds the supported range.');
        if Index >= Length(Objects) then
          SetLength(Objects, Index + 16);
        FillChar(Obj, SizeOf(Obj), 0);
        Obj.Kind := wokPen;
        Obj.Style := PenRecord.Style;
        Obj.Color := PenRecord.Color;
        Obj.PenWidth := PenRecord.Width.X;
        Objects[Index] := Obj;
      end;
    EMR_CREATEBRUSHINDIRECT:
      begin
        if ARecord^.nSize < SizeOf(BrushRecord) then
          raise EPDF.Create('Invalid EMF brush record.');
        Move(ARecord^, BrushRecord, SizeOf(BrushRecord));
        Index := Integer(BrushRecord.Handle);
        if Index > 65535 then
          raise EPDF.Create('EMF brush handle exceeds the supported range.');
        if Index >= Length(Objects) then
          SetLength(Objects, Index + 16);
        FillChar(Obj, SizeOf(Obj), 0);
        Obj.Kind := wokBrush;
        Obj.Style := BrushRecord.Style;
        Obj.Color := BrushRecord.Color;
        Objects[Index] := Obj;
      end;
    EMR_CREATEFONTINDIRECTW:
      begin
        if ARecord^.nSize < 12 + SizeOf(LogFont) then
          raise EPDF.Create('Invalid EMF font record.');
        Move(OffsetPointer(ARecord, 8)^, FontHandle, SizeOf(FontHandle));
        Move(OffsetPointer(ARecord, 12)^, LogFont, SizeOf(LogFont));
        Index := Integer(FontHandle);
        if Index > 65535 then
          raise EPDF.Create('EMF font handle exceeds the supported range.');
        if Index >= Length(Objects) then
          SetLength(Objects, Index + 16);
        FillChar(Obj, SizeOf(Obj), 0);
        Obj.Kind := wokFont;
        Obj.FontHeight := LogFont.Height;
        Obj.FontWeight := LogFont.Weight;
        Obj.FontItalic := LogFont.Italic <> 0;
        Obj.FontUnderline := LogFont.Underline <> 0;
        Obj.FontStrikeOut := LogFont.StrikeOut <> 0;
        Obj.FontFace := WideCharToString(@LogFont.FaceName[0]);
        Objects[Index] := Obj;
      end;
    EMR_SELECTOBJECT:
      begin
        if ARecord^.nSize < SizeOf(SelectRecord) then
          raise EPDF.Create('Invalid EMF object-selection record.');
        Move(ARecord^, SelectRecord, SizeOf(SelectRecord));
        SelectObject(SelectRecord.Handle);
      end;
    EMR_DELETEOBJECT:
      begin
        if ARecord^.nSize < SizeOf(SelectRecord) then
          raise EPDF.Create('Invalid EMF object-deletion record.');
        Move(ARecord^, SelectRecord, SizeOf(SelectRecord));
        Index := Integer(SelectRecord.Handle);
        if (Index >= 0) and (Index < Length(Objects)) then
          FillChar(Objects[Index], SizeOf(Objects[Index]), 0);
      end;
    EMR_SETTEXTCOLOR:
      begin
        Move(ARecord^, SetColorRecord, SizeOf(SetColorRecord));
        TextColor := SetColorRecord.Color;
      end;
    EMR_SETTEXTALIGN:
      begin
        Move(ARecord^, SetModeRecord, SizeOf(SetModeRecord));
        TextAlign := SetModeRecord.Mode;
      end;
    EMR_SETBKMODE:
      begin
        { Text background is intentionally left transparent in the PDF. }
      end;
    EMR_MOVETOEX:
      begin
        Move(ARecord^, PointRecord, SizeOf(PointRecord));
        CurrentPoint := PointRecord.Point;
      end;
    EMR_LINETO:
      begin
        Move(ARecord^, PointRecord, SizeOf(PointRecord));
        DrawLineTo(PointRecord.Point);
      end;
    EMR_RECTANGLE:
      begin
        Move(ARecord^, RectRecord, SizeOf(RectRecord));
        DrawRectangle(RectRecord.Bounds, Point(0, 0));
      end;
    EMR_ELLIPSE:
      begin
        Move(ARecord^, RectRecord, SizeOf(RectRecord));
        DrawEllipse(RectRecord.Bounds);
      end;
    EMR_ROUNDRECT:
      begin
        Move(ARecord^, RoundRectRecord, SizeOf(RoundRectRecord));
        DrawRectangle(RoundRectRecord.Bounds, RoundRectRecord.Corner);
      end;
    EMR_EXTTEXTOUTW:
      DrawTextRecord(ARecord);
    EMR_STRETCHDIBITS, EMR_STRETCHBLT:
      DrawDIBits(ARecord);
    76, 78..80:
      raise EPDF.CreateFmt('Unsupported EMF bitmap operation %d.',
        [ARecord^.iType]);
  end;
end;

procedure RenderMetafileToPDF(const AMetafile: TMetafile;
  const ADocument: TPDFDocument; const APage: TPDFPage);
var
  Context: TWPEmfContext;
  Bounds: TRect;
  ReferenceDC: HDC;
begin
  if not Assigned(AMetafile) or not Assigned(ADocument) or
    not Assigned(APage) then
    raise EPDF.Create('A PDF page or metafile is unavailable.');
  Context := TWPEmfContext.Create(ADocument, APage);
  try
    Bounds := Rect(0, 0, AMetafile.Width, AMetafile.Height);
    ReferenceDC := GetDC(0);
    if ReferenceDC = 0 then
      RaiseLastOSError;
    try
      if not EnumEnhMetaFile(ReferenceDC, AMetafile.Handle,
        @EnumMetafileRecord, Context, Bounds) and
        (Context.ErrorMessage = '') then
        RaiseLastOSError;
    finally
      ReleaseDC(0, ReferenceDC);
    end;
    if Context.ErrorMessage <> '' then
      raise EPDF.Create(Context.ErrorMessage);
  finally
    Context.Free;
  end;
end;

end.
