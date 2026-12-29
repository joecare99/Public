unit tst_AHW52_ReportPdfWriterTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52ReportPdfWriter = class(TTestCase)
  published
    procedure TestWritesPortraitAndLandscapePagesWithMetadata;
    procedure TestRenderFailurePreservesExistingTarget;
    procedure TestInvalidPageSizeDoesNotCreateOutput;
    procedure TestPublicationFailurePreservesExistingTarget;
    procedure TestPublisherWritesStreamAndReplacesTarget;
    procedure TestPublisherRejectsNilStreamAndPreservesTarget;
  end;

implementation

uses
  SysUtils, Classes, Graphics, Types, ReportPdfContracts,
  ReportPdfFilePublisher, FpPdfReportWriter, ZStream;

type
  ESyntheticRenderError = class(Exception);

  TSyntheticReportPages = class(TInterfacedObject, IReportPageSource)
  private
    FFailOnRender: Boolean;
    FInvalidDimensions: Boolean;
  public
    constructor Create(AFailOnRender: Boolean = False;
      AInvalidDimensions: Boolean = False);
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

constructor TSyntheticReportPages.Create(AFailOnRender: Boolean;
  AInvalidDimensions: Boolean);
begin
  inherited Create;
  FFailOnRender := AFailOnRender;
  FInvalidDimensions := AInvalidDimensions;
end;

function TSyntheticReportPages.GetPageCount: Integer;
begin
  Result := 3;
end;

function TSyntheticReportPages.GetPageDefinition(
  AIndex: Integer): TReportPageDefinition;
begin
  case AIndex of
    0:
      begin
        if FInvalidDimensions then
        begin
          Result.WidthPoints := 842;
          Result.HeightPoints := 595;
        end
        else
        begin
          Result.WidthPoints := 595;
          Result.HeightPoints := 842;
        end;
        Result.Orientation := rpoPortrait;
      end;
    1:
      begin
        Result.WidthPoints := 842;
        Result.HeightPoints := 595;
        Result.Orientation := rpoLandscape;
      end;
    2:
      begin
        Result.WidthPoints := 360;
        Result.HeightPoints := 504;
        Result.Orientation := rpoPortrait;
      end;
  else
    raise ERangeError.CreateFmt('Unexpected synthetic page index %d.',
      [AIndex]);
  end;
end;

procedure TSyntheticReportPages.RenderPage(AIndex: Integer; ACanvas: TCanvas;
  const ATargetBounds: TRect);
begin
  if FFailOnRender then
    raise ESyntheticRenderError.Create('Synthetic report rendering failed.');
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ATargetBounds);
  ACanvas.Pen.Color := clNavy;
  ACanvas.Rectangle(ATargetBounds.Left + 10, ATargetBounds.Top + 10,
    ATargetBounds.Right - 10, ATargetBounds.Bottom - 10);
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Size := 14;
  ACanvas.TextOut(ATargetBounds.Left + 20, ATargetBounds.Top + 20,
    'Synthetic page ' + IntToStr(AIndex + 1));
end;

function NewTemporaryPdfName: string;
var
  fileId: TGUID;
begin
  if CreateGUID(fileId) <> 0 then
    raise Exception.Create('Could not create test output file name.');
  Result := IncludeTrailingPathDelimiter(GetTempDir) +
    'AhnWin52-' + GUIDToString(fileId) + '.pdf';
end;

function ReadFileContent(const AFileName: string): AnsiString;
var
  fileStream: TFileStream;
begin
  fileStream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    Result := '';
    SetLength(Result, fileStream.Size);
    if Length(Result) > 0 then
      fileStream.ReadBuffer(Result[1], Length(Result));
  finally
    fileStream.Free;
  end;
end;

function PdfFirstImageContainsInk(const APdf: AnsiString): Boolean;
var
  imagePosition: Integer;
  lengthPosition: Integer;
  streamPosition: Integer;
  dataPosition: Integer;
  imageLength: Integer;
  digitStart: Integer;
  compressed: TMemoryStream;
  decoded: TMemoryStream;
  inflater: TDecompressionStream;
  buffer: array[0..4095] of Byte;
  count: Integer;
  index: Integer;
begin
  Result := False;
  imagePosition := Pos('/Subtype /Image', string(APdf));
  if imagePosition = 0 then
    Exit;
  lengthPosition := Pos('/Length ', Copy(string(APdf), imagePosition,
    Length(APdf) - imagePosition + 1));
  if lengthPosition = 0 then
    raise Exception.Create('The PDF image stream has no length.');
  Inc(lengthPosition, imagePosition + Length('/Length ') - 1);
  digitStart := lengthPosition;
  while (lengthPosition <= Length(APdf)) and
    (APdf[lengthPosition] in ['0'..'9']) do
    Inc(lengthPosition);
  if digitStart = lengthPosition then
    raise Exception.Create('The PDF image stream length is invalid.');
  imageLength := StrToInt(Copy(APdf, digitStart,
    lengthPosition - digitStart));

  streamPosition := Pos('stream', Copy(string(APdf), lengthPosition,
    Length(APdf) - lengthPosition + 1));
  if streamPosition = 0 then
    raise Exception.Create('The PDF image stream is missing.');
  Inc(streamPosition, lengthPosition - 1 + Length('stream'));
  if Copy(APdf, streamPosition, 2) = #13#10 then
    Inc(streamPosition, 2)
  else if Copy(APdf, streamPosition, 1) = #10 then
    Inc(streamPosition);
  dataPosition := streamPosition;
  if (dataPosition < 1) or
    (imageLength > Length(APdf) - dataPosition + 1) then
    raise Exception.Create('The PDF image stream is truncated.');

  compressed := TMemoryStream.Create;
  decoded := TMemoryStream.Create;
  try
    compressed.WriteBuffer(APdf[dataPosition], imageLength);
    compressed.Position := 0;
    inflater := TDecompressionStream.Create(compressed);
    try
      buffer[0] := 0;
      repeat
        count := inflater.Read(buffer, SizeOf(buffer));
        if count > 0 then
          decoded.WriteBuffer(buffer, count);
      until count = 0;
    finally
      inflater.Free;
    end;
    decoded.Position := 0;
    repeat
      count := decoded.Read(buffer, SizeOf(buffer));
      for index := 0 to count - 1 do
        if buffer[index] < 250 then
          Exit(True);
    until count = 0;
  finally
    decoded.Free;
    compressed.Free;
  end;
end;

procedure TTestAHW52ReportPdfWriter.
  TestWritesPortraitAndLandscapePagesWithMetadata;
var
  pages: IReportPageSource;
  writer: IReportPdfWriter;
  metadata: TReportPdfMetadata;
  outputFileName: string;
  content: AnsiString;
begin
  pages := TSyntheticReportPages.Create;
  writer := TFpPdfReportWriter.Create;
  outputFileName := NewTemporaryPdfName;
  try
    metadata.Title := 'Synthetic report writer test ä';
    metadata.Author := 'AhnWin52 tests ö';
    metadata.Subject := 'Two orientations ä';
    metadata.Keywords := 'synthetic; Köln';
    metadata.Creator := 'AhnWin52 test suite ü';
    ExportReportToPdf(metadata, pages, writer, outputFileName);

    AssertTrue('The report PDF should be written.', FileExists(outputFileName));
    content := ReadFileContent(outputFileName);
    AssertEquals('%PDF-', Copy(string(content), 1, 5));
    AssertTrue('The PDF should define page media boxes.',
      Pos('/MediaBox', string(content)) > 0);
    AssertTrue('The PDF should retain all standard metadata entries.',
      (Pos('/Title', string(content)) > 0) and
      (Pos('/Author', string(content)) > 0) and
      (Pos('/Subject', string(content)) > 0) and
      (Pos('/Keywords', string(content)) > 0) and
      (Pos('/Creator', string(content)) > 0));
    AssertTrue('Unicode metadata must be encoded in UTF-16.',
      (Pos('\0\344', string(content)) > 0) and
      (Pos('\366', string(content)) > 0) and
      (Pos('\374', string(content)) > 0));
    AssertTrue('The first page should be portrait A4.',
      Pos('0 0 595 842', string(content)) > 0);
    AssertTrue('The second page should be landscape A4.',
      Pos('0 0 842 595', string(content)) > 0);
    AssertTrue('A non-standard page size must be preserved.',
      Pos('0 0 360 504', string(content)) > 0);
    AssertTrue('Rendered pages must be embedded as image content.',
      (Pos('/Subtype /Image', string(content)) > 0) and
      (Pos('/Width 793', string(content)) > 0) and
      (Pos('/Height 1123', string(content)) > 0));
    AssertTrue('The embedded page image should contain rendered ink.',
      PdfFirstImageContainsInk(content));
  finally
    writer := nil;
    pages := nil;
    if FileExists(outputFileName) then
      DeleteFile(outputFileName);
  end;
end;

procedure TTestAHW52ReportPdfWriter.TestRenderFailurePreservesExistingTarget;
var
  pages: IReportPageSource;
  writer: IReportPdfWriter;
  metadata: TReportPdfMetadata;
  outputFileName: string;
  fileStream: TFileStream;
  rejected: Boolean;
begin
  pages := TSyntheticReportPages.Create(True);
  writer := TFpPdfReportWriter.Create;
  outputFileName := NewTemporaryPdfName;
  fileStream := TFileStream.Create(outputFileName, fmCreate);
  try
    fileStream.WriteBuffer(PAnsiChar('ORIGINAL')^, 8);
  finally
    fileStream.Free;
  end;

  rejected := False;
  metadata := Default(TReportPdfMetadata);
  try
    try
      ExportReportToPdf(metadata, pages, writer, outputFileName);
    except
      on E: ESyntheticRenderError do
        rejected := True;
    end;
    AssertTrue('The renderer exception must propagate.', rejected);
    AssertEquals('ORIGINAL', string(ReadFileContent(outputFileName)));
  finally
    writer := nil;
    pages := nil;
    if FileExists(outputFileName) then
      DeleteFile(outputFileName);
  end;
end;

procedure TTestAHW52ReportPdfWriter.TestInvalidPageSizeDoesNotCreateOutput;
var
  pages: IReportPageSource;
  writer: IReportPdfWriter;
  metadata: TReportPdfMetadata;
  outputFileName: string;
  rejected: Boolean;
begin
  pages := TSyntheticReportPages.Create(False, True);
  writer := TFpPdfReportWriter.Create;
  outputFileName := NewTemporaryPdfName;
  rejected := False;
  metadata := Default(TReportPdfMetadata);
  try
    try
      ExportReportToPdf(metadata, pages, writer, outputFileName);
    except
      on E: EReportPdfError do
      begin
        rejected := True;
        AssertTrue('The bad dimensions should be described.',
          Pos('Portrait', E.Message) > 0);
      end;
    end;
    AssertTrue('Inconsistent orientation/dimensions must fail.', rejected);
    AssertFalse('Invalid content must not create a PDF.', FileExists(outputFileName));
  finally
    writer := nil;
    pages := nil;
    if FileExists(outputFileName) then
      DeleteFile(outputFileName);
  end;
end;

procedure TTestAHW52ReportPdfWriter.
  TestPublicationFailurePreservesExistingTarget;
var
  pages: IReportPageSource;
  writer: IReportPdfWriter;
  metadata: TReportPdfMetadata;
  outputPath: string;
  sentinelFileName: string;
  sentinelStream: TFileStream;
  rejected: Boolean;
begin
  pages := TSyntheticReportPages.Create;
  writer := TFpPdfReportWriter.Create;
  outputPath := NewTemporaryPdfName;
  if not ForceDirectories(outputPath) then
    raise Exception.Create('Could not create the publication-conflict directory.');
  sentinelFileName := IncludeTrailingPathDelimiter(outputPath) + 'sentinel.txt';
  sentinelStream := TFileStream.Create(sentinelFileName, fmCreate);
  try
    sentinelStream.WriteBuffer(PAnsiChar('ORIGINAL')^, 8);
  finally
    sentinelStream.Free;
  end;

  rejected := False;
  metadata := Default(TReportPdfMetadata);
  try
    try
      ExportReportToPdf(metadata, pages, writer, outputPath);
    except
      on E: EReportPdfError do
        rejected := True;
    end;
    AssertTrue('Publication over a conflicting destination must fail.',
      rejected);
    AssertEquals('The existing destination contents must remain intact.',
      'ORIGINAL', string(ReadFileContent(sentinelFileName)));
  finally
    writer := nil;
    pages := nil;
    DeleteFile(sentinelFileName);
    RemoveDir(outputPath);
  end;
end;

procedure TTestAHW52ReportPdfWriter.
  TestPublisherWritesStreamAndReplacesTarget;
var
  OutputFileName: string;
  OutputStream: TMemoryStream;
  ExistingFile: TFileStream;
begin
  OutputFileName := NewTemporaryPdfName;
  OutputStream := TMemoryStream.Create;
  try
    ExistingFile := TFileStream.Create(OutputFileName, fmCreate);
    try
      ExistingFile.WriteBuffer(PAnsiChar('ORIGINAL')^, 8);
    finally
      ExistingFile.Free;
    end;
    OutputStream.WriteBuffer(PAnsiChar('PUBLISHED')^, 9);
    OutputStream.Position := 0;
    PublishPdfStream(OutputFileName, OutputStream);
    AssertEquals('PUBLISHED', string(ReadFileContent(OutputFileName)));
  finally
    OutputStream.Free;
    if FileExists(OutputFileName) then
      DeleteFile(OutputFileName);
  end;
end;

procedure TTestAHW52ReportPdfWriter.
  TestPublisherRejectsNilStreamAndPreservesTarget;
var
  OutputFileName: string;
  OutputStream: TFileStream;
  Rejected: Boolean;
begin
  OutputFileName := NewTemporaryPdfName;
  OutputStream := TFileStream.Create(OutputFileName, fmCreate);
  try
    OutputStream.WriteBuffer(PAnsiChar('ORIGINAL')^, 8);
  finally
    OutputStream.Free;
  end;
  Rejected := False;
  try
    try
      PublishPdfStream(OutputFileName, nil);
    except
      on E: EReportPdfArgumentError do
        Rejected := True;
    end;
    AssertTrue('A nil stream must be rejected.', Rejected);
    AssertEquals('ORIGINAL', string(ReadFileContent(OutputFileName)));
  finally
    if FileExists(OutputFileName) then
      DeleteFile(OutputFileName);
  end;
end;

initialization
  RegisterTest(TTestAHW52ReportPdfWriter);

end.
