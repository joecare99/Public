unit PreparedLazReportPdfWriter;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  LR_Class, ReportPdfContracts;

procedure ExportPreparedLazReportToPdf(const AMetadata: TReportPdfMetadata;
  AReport: TfrReport; const AFileName: string);

implementation

uses
  Classes, SysUtils, Forms, lr_e_fclpdf, ReportPdfFilePublisher;

function LastPosition(const ASubText, AText: AnsiString): SizeInt;
var
  index: SizeInt;
begin
  Result := 0;
  if (ASubText = '') or (Length(ASubText) > Length(AText)) then
    Exit;
  for index := Length(AText) - Length(ASubText) + 1 downto 1 do
    if Copy(AText, index, Length(ASubText)) = ASubText then
      Exit(index);
end;

procedure SkipWhitespace(const AText: AnsiString; var APosition: SizeInt);
begin
  while (APosition <= Length(AText)) and
    (AText[APosition] in [#0..#32]) do
    Inc(APosition);
end;

function ReadUnsigned(const AText: AnsiString; var APosition: SizeInt): QWord;
var
  startPosition: SizeInt;
begin
  SkipWhitespace(AText, APosition);
  startPosition := APosition;
  while (APosition <= Length(AText)) and
    (AText[APosition] in ['0'..'9']) do
    Inc(APosition);
  if startPosition = APosition then
    raise EReportPdfError.Create('The prepared report PDF has an invalid trailer.');
  Result := StrToQWord(Copy(AText, startPosition, APosition - startPosition));
end;

function ReadTrailerValue(const ATrailer, AKey: AnsiString): QWord;
var
  position: SizeInt;
begin
  position := Pos(AKey, ATrailer);
  if position = 0 then
    raise EReportPdfError.CreateFmt(
      'The prepared report PDF trailer is missing %s.', [AKey]);
  Inc(position, Length(AKey));
  Result := ReadUnsigned(ATrailer, position);
end;

function ReadRootReference(const ATrailer: AnsiString): AnsiString;
var
  position: SizeInt;
  objectNumber, generationNumber: QWord;
begin
  position := Pos('/Root', ATrailer);
  if position = 0 then
    raise EReportPdfError.Create(
      'The prepared report PDF trailer is missing /Root.');
  Inc(position, Length('/Root'));
  objectNumber := ReadUnsigned(ATrailer, position);
  generationNumber := ReadUnsigned(ATrailer, position);
  SkipWhitespace(ATrailer, position);
  if (position > Length(ATrailer)) or (ATrailer[position] <> 'R') then
    raise EReportPdfError.Create(
      'The prepared report PDF trailer has an invalid /Root reference.');
  Result := IntToStr(objectNumber) + ' ' + IntToStr(generationNumber) + ' R';
end;

function PdfUnicodeString(const AValue: string): AnsiString;
var
  unicodeValue: UnicodeString;
  index: Integer;
begin
  unicodeValue := UTF8Decode(AValue);
  Result := '<FEFF';
  for index := 1 to Length(unicodeValue) do
    Result := Result + IntToHex(Ord(unicodeValue[index]), 4);
  Result := Result + '>';
end;

procedure AddInfoValue(var AInfoDictionary: AnsiString;
  const AKey, AValue: string);
begin
  if AValue <> '' then
    AInfoDictionary := AInfoDictionary + '/' + AKey + ' ' +
      PdfUnicodeString(AValue) + LineEnding;
end;

procedure AppendUnicodeMetadata(APdfStream: TMemoryStream;
  const AMetadata: TReportPdfMetadata);
var
  pdfContent: AnsiString;
  trailerPosition: SizeInt;
  startXrefPosition: SizeInt;
  trailer: AnsiString;
  oldXrefOffset: QWord;
  newObjectNumber: QWord;
  rootReference: AnsiString;
  objectOffset: QWord;
  xrefOffset: QWord;
  xrefEntry: AnsiString;
  infoDictionary: AnsiString;
  appendedRevision: AnsiString;
begin
  pdfContent := '';
  SetLength(pdfContent, APdfStream.Size);
  APdfStream.Position := 0;
  if Length(pdfContent) > 0 then
    APdfStream.ReadBuffer(pdfContent[1], Length(pdfContent));

  startXrefPosition := LastPosition('startxref', pdfContent);
  if startXrefPosition = 0 then
    raise EReportPdfError.Create(
      'The prepared report PDF has no readable cross-reference trailer.');
  trailerPosition := LastPosition('trailer',
    Copy(pdfContent, 1, startXrefPosition - 1));
  if trailerPosition = 0 then
    raise EReportPdfError.Create(
      'The prepared report PDF has no readable cross-reference trailer.');
  trailer := Copy(pdfContent, trailerPosition,
    startXrefPosition - trailerPosition);
  oldXrefOffset := ReadTrailerValue(
    Copy(pdfContent, startXrefPosition, Length(pdfContent)), 'startxref');
  newObjectNumber := ReadTrailerValue(trailer, '/Size');
  rootReference := ReadRootReference(trailer);

  infoDictionary := '<<' + LineEnding;
  AddInfoValue(infoDictionary, 'Title', AMetadata.Title);
  AddInfoValue(infoDictionary, 'Author', AMetadata.Author);
  AddInfoValue(infoDictionary, 'Subject', AMetadata.Subject);
  AddInfoValue(infoDictionary, 'Keywords', AMetadata.Keywords);
  AddInfoValue(infoDictionary, 'Creator', AMetadata.Creator);
  infoDictionary := infoDictionary + '>>' + LineEnding;

  objectOffset := APdfStream.Size + Length(LineEnding);
  appendedRevision := LineEnding + IntToStr(newObjectNumber) + ' 0 obj' +
    LineEnding + infoDictionary + 'endobj' + LineEnding;
  xrefOffset := APdfStream.Size + Length(appendedRevision);
  xrefEntry := IntToStr(objectOffset);
  if Length(xrefEntry) > 10 then
    raise EReportPdfError.Create(
      'The prepared report PDF exceeds the supported cross-reference range.');
  while Length(xrefEntry) < 10 do
    xrefEntry := '0' + xrefEntry;
  appendedRevision := appendedRevision + 'xref' + LineEnding +
    IntToStr(newObjectNumber) + ' 1' + LineEnding +
    xrefEntry + ' 00000 n ' + LineEnding +
    'trailer' + LineEnding + '<<' + LineEnding +
    '/Size ' + IntToStr(newObjectNumber + 1) + LineEnding +
    '/Root ' + rootReference + LineEnding +
    '/Info ' + IntToStr(newObjectNumber) + ' 0 R' + LineEnding +
    '/Prev ' + IntToStr(oldXrefOffset) + LineEnding +
    '>>' + LineEnding + 'startxref' + LineEnding +
    IntToStr(xrefOffset) + LineEnding + '%%EOF' + LineEnding;

  APdfStream.Position := APdfStream.Size;
  APdfStream.WriteBuffer(appendedRevision[1], Length(appendedRevision));
end;

procedure ExportPreparedLazReportToPdf(const AMetadata: TReportPdfMetadata;
  AReport: TfrReport; const AFileName: string);
var
  previousTitle: string;
  previousAuthor: string;
  previousSubject: string;
  previousKeywords: string;
  exportStream: TMemoryStream;
begin
  if AReport = nil then
    raise EReportPdfArgumentError.Create('AReport must not be nil.');
  if Trim(AFileName) = '' then
    raise EReportPdfArgumentError.Create('AFileName must not be blank.');
  if AReport.EMFPages.Count <= 0 then
    raise EReportPdfStateError.Create(
      'The LazReport must be prepared before PDF export.');

  previousTitle := AReport.Title;
  previousAuthor := AReport.ReportAutor;
  previousSubject := AReport.Subject;
  previousKeywords := AReport.KeyWords;
  try
    AReport.Title := AMetadata.Title;
    AReport.ReportAutor := AMetadata.Author;
    AReport.Subject := AMetadata.Subject;
    AReport.KeyWords := AMetadata.Keywords;

    exportStream := TMemoryStream.Create;
    try
      if not AReport.ExportTo(TlrPdfExportFilter, exportStream, False) then
        raise EReportPdfError.Create(
          'LazReport declined to export the prepared report.');
      if exportStream.Size <= 0 then
        raise EReportPdfError.Create(
          'LazReport produced an empty PDF document.');
      AppendUnicodeMetadata(exportStream, AMetadata);
      PublishPdfStream(AFileName, exportStream);
    finally
      exportStream.Free;
    end;
  finally
    AReport.Title := previousTitle;
    AReport.ReportAutor := previousAuthor;
    AReport.Subject := previousSubject;
    AReport.KeyWords := previousKeywords;
  end;
end;

end.
