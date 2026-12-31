unit AHNAnimation;

{-------------------------------------------------------------------------------
  Reusable decoder/player for the AHNANIM3 animation resources.

  The animation frames are black and white, so three consecutive frames are
  packed into the R, G and B channels of one 4:4:4 JPEG. The resource starts
  with a 28-byte header and a table of JPEG groups:

    Magic       : array[0..7] of AnsiChar = 'AHNANIM3'
    FrameCount  : Cardinal
    Width       : Cardinal
    Height      : Cardinal
    IntervalMs  : Cardinal
    GroupCount  : Cardinal = (FrameCount + 2) div 3

    followed by GroupCount entries (Offset, Size: Cardinal) and the JPEG data.

  TAHNAnimation loads the resource, decodes one RGB JPEG per three frames,
  splits it into three grayscale bitmaps and draws the current frame into an
  optional TImage. Loop controls whether playback wraps or stops on the last
  frame. Forms own one instance each and call Start/Stop in their show/hide
  handlers.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Types, Classes, Graphics, {$IFNDEF FPC}jpeg,{$ENDIF}
  ExtCtrls;

type
  TAHNAnimation = class(TObject)
  private
    FResourceName: string;
    FAnimData: array of Byte;
    FGroupOffsets: array of Integer;
    FGroupSizes: array of Integer;
    FGroupCount: Integer;
    FFrameCount: Integer;
    FFrameIndex: Integer;
    FLoadedGroup: Integer;
    FWidth: Integer;
    FHeight: Integer;
    FIntervalMs: Integer;
    FLoop: Boolean;
    FFinished: Boolean;
    FOnFrame: TNotifyEvent;
    FOnFinished: TNotifyEvent;
    FTargetImage: TImage;
    FJpeg: TJPEGImage;
    FGroupStream: TMemoryStream;
    FGroupBitmap: Graphics.TBitmap;
    FChannelBitmaps: array[0..2] of Graphics.TBitmap;
    FInternalTimer: TTimer;
    procedure LoadAnimation;
    procedure LoadGroup(AGroupIndex: Integer);
    procedure ShowFrame(AIndex: Integer);
    procedure TimerTick(Sender: TObject);
    function GetCurrentBitmap: Graphics.TBitmap;
  public
    constructor Create(const AResourceName: string);
    destructor Destroy; override;
    procedure Start;
    procedure Stop;
    procedure NextFrame;
    procedure DrawTo(AImage: TImage);
    property FrameCount: Integer read FFrameCount;
    property FrameIndex: Integer read FFrameIndex;
    property Width: Integer read FWidth;
    property Height: Integer read FHeight;
    property IntervalMs: Integer read FIntervalMs write FIntervalMs;
    property Loop: Boolean read FLoop write FLoop;
    property Finished: Boolean read FFinished;
    property OnFrame: TNotifyEvent read FOnFrame write FOnFrame;
    property OnFinished: TNotifyEvent read FOnFinished write FOnFinished;
    property TargetImage: TImage read FTargetImage write FTargetImage;
    property CurrentBitmap: Graphics.TBitmap read GetCurrentBitmap;
  end;

implementation

uses
  IntfGraphics
  {$IFDEF WINDOWS}, Windows{$ENDIF};

{$WARN 5024 OFF}

type
  TAnimHeader = packed record
    Magic: array[0..7] of AnsiChar;
    FrameCount: Cardinal;
    Width: Cardinal;
    Height: Cardinal;
    IntervalMs: Cardinal;
    GroupCount: Cardinal;
  end;

  TAnimGroupInfo = packed record
    Offset: Cardinal;
    Size: Cardinal;
  end;

const
  ANIM_MAGIC = 'AHNANIM3';

constructor TAHNAnimation.Create(const AResourceName: string);
var
  I: Integer;
begin
  inherited Create;
  FResourceName := AResourceName;
  FIntervalMs := 84;
  FLoop := True;
  FFinished := False;
  FLoadedGroup := -1;
  FGroupStream := TMemoryStream.Create;
  FGroupBitmap := Graphics.TBitmap.Create;
  for I := 0 to 2 do
    FChannelBitmaps[I] := Graphics.TBitmap.Create;

  FInternalTimer := TTimer.Create(nil);
  FInternalTimer.Enabled := False;
  {$IFDEF FPC}
  FInternalTimer.OnTimer := @TimerTick;
  {$ELSE}
  FInternalTimer.OnTimer := TimerTick;
  {$ENDIF}
  LoadAnimation;
  FInternalTimer.Interval := FIntervalMs;
end;

destructor TAHNAnimation.Destroy;
var
  I: Integer;
begin
  Stop;
  if FInternalTimer <> nil then
  begin
    FInternalTimer.OnTimer := nil;
    FInternalTimer.Free;
    FInternalTimer := nil;
  end;
  FreeAndNil(FJpeg);
  FreeAndNil(FGroupStream);
  FreeAndNil(FGroupBitmap);
  for I := 0 to 2 do
  begin
    FChannelBitmaps[I].Free;
    FChannelBitmaps[I] := nil;
  end;
  inherited Destroy;
end;

procedure TAHNAnimation.LoadAnimation;
var
  Stream: TResourceStream;
  Header: TAnimHeader;
  Info: TAnimGroupInfo;
  I: Integer;
  DataSize: Integer;
  Valid: Boolean;
begin
  FFrameCount := 0;
  FFrameIndex := 0;
  FGroupCount := 0;
  FLoadedGroup := -1;
  FWidth := 0;
  FHeight := 0;
  Header := Default(TAnimHeader);
  Info := Default(TAnimGroupInfo);
  try
    Stream := TResourceStream.Create(HInstance, FResourceName, RT_RCDATA);
    try
      DataSize := Stream.Size;
      if DataSize < SizeOf(Header) then
        Exit;
      Stream.ReadBuffer(Header, SizeOf(Header));
      Valid := True;
      for I := 0 to 7 do
        if Header.Magic[I] <> ANIM_MAGIC[I + 1] then
          Valid := False;
      if not Valid then
        Exit;
      if (Header.FrameCount = 0) or (Header.FrameCount > 20000) then
        Exit;
      if (Header.Width = 0) or (Header.Width > 4096) or
         (Header.Height = 0) or (Header.Height > 4096) then
        Exit;
      if Header.GroupCount <> (Header.FrameCount + 2) div 3 then
        Exit;
      if Cardinal(DataSize) < Cardinal(SizeOf(Header)) +
         Header.GroupCount * Cardinal(SizeOf(TAnimGroupInfo)) then
        Exit;
      SetLength(FAnimData, DataSize);
      Stream.Position := 0;
      Stream.ReadBuffer(FAnimData[0], DataSize);
      SetLength(FGroupOffsets, Header.GroupCount);
      SetLength(FGroupSizes, Header.GroupCount);
      for I := 0 to Integer(Header.GroupCount) - 1 do
      begin
        Info := Default(TAnimGroupInfo);
        Move(FAnimData[SizeOf(Header) + I * SizeOf(TAnimGroupInfo)],
          Info, SizeOf(Info));
        if (Info.Size = 0) or (Info.Offset > Cardinal(DataSize)) or
           (Info.Size > Cardinal(DataSize) - Info.Offset) then
        begin
          SetLength(FGroupOffsets, 0);
          SetLength(FGroupSizes, 0);
          Exit;
        end;
        FGroupOffsets[I] := Integer(Info.Offset);
        FGroupSizes[I] := Integer(Info.Size);
      end;
      FWidth := Integer(Header.Width);
      FHeight := Integer(Header.Height);
      if (Header.IntervalMs >= 10) and (Header.IntervalMs <= 5000) then
        FIntervalMs := Integer(Header.IntervalMs);
      FFrameCount := Integer(Header.FrameCount);
      FGroupCount := Integer(Header.GroupCount);

      FGroupBitmap.Width := FWidth;
      FGroupBitmap.Height := FHeight;
      FGroupBitmap.PixelFormat := pf24bit;
      for I := 0 to 2 do
      begin
        FChannelBitmaps[I].Width := FWidth;
        FChannelBitmaps[I].Height := FHeight;
        FChannelBitmaps[I].PixelFormat := pf24bit;
      end;
    finally
      Stream.Free;
    end;
  except
    FFrameCount := 0;
    FGroupCount := 0;
    FLoadedGroup := -1;
    SetLength(FGroupOffsets, 0);
    SetLength(FGroupSizes, 0);
  end;
end;

procedure TAHNAnimation.LoadGroup(AGroupIndex: Integer);
var
  Y, X, I: Integer;
  P, PR, PG, PB: PByte;
  Rv, Gv, Bv: Byte;
  DestRect: TRect;
  GroupImage: TLazIntfImage;
  ChannelImages: array[0..2] of TLazIntfImage;
begin
  if (AGroupIndex < 0) or (AGroupIndex >= FGroupCount) then
    Exit;
  if FGroupSizes[AGroupIndex] <= 0 then
    Exit;
  FGroupStream.Clear;
  FGroupStream.WriteBuffer(FAnimData[FGroupOffsets[AGroupIndex]],
    FGroupSizes[AGroupIndex]);
  FGroupStream.Position := 0;
  FJpeg.Free;
  FJpeg := TJPEGImage.Create;
  FJpeg.LoadFromStream(FGroupStream);
  DestRect := Types.Rect(0, 0, FWidth, FHeight);
  FGroupBitmap.Canvas.StretchDraw(DestRect, FJpeg);

  { Split the packed RGB JPEG into three grayscale frames. }
  GroupImage := FGroupBitmap.CreateIntfImage;
  try
    for I := 0 to 2 do
      ChannelImages[I] := FChannelBitmaps[I].CreateIntfImage;
    try
      for Y := 0 to FHeight - 1 do
      begin
        P := GroupImage.GetDataLineStart(Y);
        PR := ChannelImages[0].GetDataLineStart(Y);
        PG := ChannelImages[1].GetDataLineStart(Y);
        PB := ChannelImages[2].GetDataLineStart(Y);
        for X := 0 to FWidth - 1 do
        begin
          Bv := P^; Inc(P);
          Gv := P^; Inc(P);
          Rv := P^; Inc(P);
          PR^ := Rv; Inc(PR); PR^ := Rv; Inc(PR); PR^ := Rv; Inc(PR);
          PG^ := Gv; Inc(PG); PG^ := Gv; Inc(PG); PG^ := Gv; Inc(PG);
          PB^ := Bv; Inc(PB); PB^ := Bv; Inc(PB); PB^ := Bv; Inc(PB);
        end;
      end;
      for I := 0 to 2 do
        FChannelBitmaps[I].LoadFromIntfImage(ChannelImages[I]);
    finally
      for I := 0 to 2 do
        ChannelImages[I].Free;
    end;
  finally
    GroupImage.Free;
  end;
  FLoadedGroup := AGroupIndex;
end;

function TAHNAnimation.GetCurrentBitmap: Graphics.TBitmap;
begin
  if (FFrameCount <= 0) or (FLoadedGroup <> FFrameIndex div 3) then
    Result := nil
  else
    Result := FChannelBitmaps[FFrameIndex mod 3];
end;

procedure TAHNAnimation.DrawTo(AImage: TImage);
var
  Bmp: Graphics.TBitmap;
begin
  if (AImage = nil) or (CurrentBitmap = nil) then
    Exit;
  try
    if not (AImage.Picture.Graphic is Graphics.TBitmap) then
    begin
      Bmp := AImage.Picture.Bitmap;
      Bmp.Width := FWidth;
      Bmp.Height := FHeight;
    end;
    Bmp := AImage.Picture.Bitmap;
    if (Bmp.Width <> FWidth) or (Bmp.Height <> FHeight) then
    begin
      Bmp.Width := FWidth;
      Bmp.Height := FHeight;
    end;
    Bmp.Canvas.Draw(0, 0, CurrentBitmap);
    AImage.Invalidate;
  except
    { A single bad frame must not break the dialog. }
  end;
end;

procedure TAHNAnimation.ShowFrame(AIndex: Integer);
var
  GroupIndex: Integer;
begin
  if (AIndex < 0) or (AIndex >= FFrameCount) then
    Exit;
  GroupIndex := AIndex div 3;
  if GroupIndex <> FLoadedGroup then
    LoadGroup(GroupIndex);
  if GroupIndex <> FLoadedGroup then
    Exit;
  FFrameIndex := AIndex;
  DrawTo(FTargetImage);
  if Assigned(FOnFrame) then
    FOnFrame(Self);
end;

procedure TAHNAnimation.Start;
begin
  if FInternalTimer = nil then
    Exit;
  FInternalTimer.Enabled := False;
  FFinished := False;
  FFrameIndex := 0;
  if FFrameCount > 0 then
    ShowFrame(0);
  if FFrameCount > 1 then
  begin
    FInternalTimer.Interval := FIntervalMs;
    FInternalTimer.Enabled := True;
  end
  else if FFrameCount = 1 then
  begin
    FFinished := True;
    if Assigned(FOnFinished) then
      FOnFinished(Self);
  end;
end;

procedure TAHNAnimation.Stop;
begin
  if FInternalTimer <> nil then
    FInternalTimer.Enabled := False;
end;

procedure TAHNAnimation.NextFrame;
begin
  if FFrameCount <= 1 then
    Exit;
  if FFrameIndex >= FFrameCount - 1 then
  begin
    if FLoop then
      ShowFrame(0)
    else
    begin
      Stop;
      if not FFinished then
      begin
        FFinished := True;
        if Assigned(FOnFinished) then
          FOnFinished(Self);
      end;
    end;
  end
  else
  begin
    Inc(FFrameIndex);
    ShowFrame(FFrameIndex);
  end;
end;

procedure TAHNAnimation.TimerTick(Sender: TObject);
begin
  NextFrame;
end;

end.
