unit AHW52ScreenPrintTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52ScreenPrint = class(TTestCase)
  published
    procedure TestScreenshotPageSource;
    procedure TestMainWindowScreenPrintMenuAndAction;
  end;

implementation

uses
  Classes, SysUtils, Forms, Menus, Controls, Graphics, Dialogs,
  ReportPdfContracts, AHW52ScreenshotSeiten, AHNHauptfenster,
  AHNDatenmodul, DBParadoxRecordEncoder, DBParadoxTableFileBuilder;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TTestHauptfenster = class(TAHNHauptfenster)
  public
    DruckereinstellungCalls: Integer;
    SeitenCalls: Integer;
    AcceptPrintSetup: Boolean;
    LastPages: IReportPageSource;
    function FrageDruckereinstellung: Boolean; override;
    procedure DruckeBildschirmSeiten(const APages: IReportPageSource); override;
  end;

const
  PersonFieldNames: array[0..43] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Rufname',
    'Geschlecht', 'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr',
    'Gebort', 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat',
    'Lebensort', 'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelle', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Alter');
  PersonFieldWidths: array[0..43] of Byte = (
    4, 4, 4, 15, 15, 20, 1, 2, 20, 2, 2, 4, 20, 2, 2, 4, 20, 20, 20,
    2, 2, 4, 20, 20, 2, 2, 4, 20, 20, 20, 20, 20, 20, 1, 20, 10, 2, 20,
    30, 30, 10, 30, 30, 10);
  PlaceFieldNames: array[0..12] of string =
    ('Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
     'Abk', 'Lg', 'Bg', 'Maid');
  PlaceFieldWidths: array[0..12] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);
  MarriageFieldNames: array[0..22] of string = (
    'Numr', 'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz',
    'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag',
    'Schmonat', 'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indj', 'Indm');
  MarriageFieldWidths: array[0..22] of Byte = (
    4, 4, 4, 2, 2, 4, 40, 120, 2, 2, 4, 40, 120, 20, 2, 2, 4, 40,
    150, 150, 150, 4, 2);

function TTestHauptfenster.FrageDruckereinstellung: Boolean;
begin
  Inc(DruckereinstellungCalls);
  Result := AcceptPrintSetup;
end;

procedure TTestHauptfenster.DruckeBildschirmSeiten(
  const APages: IReportPageSource);
begin
  Inc(SeitenCalls);
  LastPages := APages;
end;

procedure WriteSyntheticTable(const AFileName, ATableName: string;
  const AFieldNames: array of string; const AFieldTypes: array of Byte;
  const AFieldWidths: array of Byte; APrimaryIndex: Integer;
  const ARows: TSyntheticRows);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, J, RecordSize: SizeInt;
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to High(AFieldNames) do
    Inc(RecordSize, AFieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := Length(AFieldNames);
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + Length(AFieldNames) * 2 + 4 +
    Length(AFieldNames) * 4;
  Move(ATableName[1], Template[TableNameOffset], Length(ATableName));
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to High(AFieldNames) do
  begin
    Template[$78 + I * 2] := AFieldTypes[I];
    Template[$79 + I * 2] := AFieldWidths[I];
    Move(AFieldNames[I][1], Template[FieldNamesOffset],
      Length(AFieldNames[I]));
    Inc(FieldNamesOffset, Length(AFieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, Length(AFieldNames) * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := Byte(AFieldWidths[APrimaryIndex] + 6);
  IndexTemplate[1] := Byte((AFieldWidths[APrimaryIndex] + 6) shr 8);
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := AFieldTypes[APrimaryIndex];
  IndexTemplate[$59] := AFieldWidths[APrimaryIndex];

  SetLength(Fields, Length(AFieldNames));
  for I := 0 to High(AFieldNames) do
  begin
    Fields[I].Name := AFieldNames[I];
    Fields[I].TypeCode := AFieldTypes[I];
    Fields[I].Length := AFieldWidths[I];
  end;
  SetLength(Rows, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    SetLength(Rows[I], Length(AFieldNames));
    for J := 0 to High(AFieldNames) do
      if J < Length(ARows[I]) then
        Rows[I][J] := UTF8Decode(ARows[I][J])
      else
        Rows[I][J] := '';
  end;
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields,
    APrimaryIndex, Rows);

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(AFileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

procedure CreateSyntheticTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic print tenant.');
  for I := 0 to High(PersonTypes) do PersonTypes[I] := $01;
  PersonTypes[0] := $04;
  PersonTypes[1] := $04;
  PersonTypes[2] := $04;
  for I := 0 to High(MarriageTypes) do MarriageTypes[I] := $01;
  MarriageTypes[0] := $16;
  MarriageTypes[1] := $04;
  MarriageTypes[2] := $04;
  for I := 0 to High(PlaceTypes) do PlaceTypes[I] := $01;

  PersonRows := nil;
  SetLength(PersonRows, 2);
  for I := 0 to High(PersonRows) do
  begin
    Row := nil;
    SetLength(Row, 44);
    Row[0] := IntToStr(10 + I * 10);
    Row[1] := '0';
    Row[2] := '0';
    Row[3] := 'Mueller';
    Row[4] := 'Anna';
    Row[5] := 'Anna';
    Row[6] := 'W';
    Row[7] := 'rk';
    Row[11] := '1880';
    Row[12] := 'Bonn';
    Row[18] := 'Bonn';
    Row[33] := 'N';
    Row[34] := 'Mueller';
    Row[35] := '';
    Row[36] := 'rk';
    Row[37] := 'Eichenhof';
    Row[38] := 'Hauptstr. 1';
    Row[40] := '53111';
    Row[41] := 'Bonn';
    Row[43] := '30';
    PersonRows[I] := Row;
  end;

  MarriageRows := nil;
  SetLength(MarriageRows, 1);
  Row := nil;
  SetLength(Row, 23);
  Row[1] := '10';
  Row[2] := '20';
  Row[5] := '1905';
  Row[13] := 'Ehes';
  MarriageRows[0] := Row;

  PlaceRows := nil;
  SetLength(PlaceRows, 1);
  Row := nil;
  SetLength(Row, 13);
  Row[0] := 'Bonn';
  Row[1] := '53111';
  Row[2] := 'Deutschland';
  PlaceRows[0] := Row;

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticPrintPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticPrintMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticPrintPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths, 0,
    PlaceRows);
end;

procedure RemoveSyntheticTenant(const ARoot, ATenant: string);
var
  Search: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ATenant) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') and
         ((Search.Attr and faDirectory) = 0) then
      begin
        {$IFDEF WINDOWS}
        FileSetAttr(IncludeTrailingPathDelimiter(ATenant) + Search.Name,
          Search.Attr and not Ord(SysUtils.faReadOnly));
        {$ENDIF}
        DeleteFile(IncludeTrailingPathDelimiter(ATenant) + Search.Name);
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(ExcludeTrailingPathDelimiter(ATenant));
  RemoveDir(ExcludeTrailingPathDelimiter(ARoot));
end;

procedure TTestAHW52ScreenPrint.TestScreenshotPageSource;
var
  Bitmap, Ausgabe: TBitmap;
  Quelle: IReportPageSource;
  Definition: TReportPageDefinition;
  Abgewiesen: Boolean;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(400, 300);
    Bitmap.Canvas.Brush.Color := clBlack;
    Bitmap.Canvas.FillRect(Rect(0, 0, 400, 300));
    Quelle := CreateAHW52ScreenshotSeiten('Bildschirm drucken', Bitmap);
    try
      AssertEquals(1, Quelle.GetPageCount);
      Definition := Quelle.GetPageDefinition(0);
      AssertEquals(300, Integer(Definition.WidthPoints));
      AssertEquals(225, Integer(Definition.HeightPoints));
      AssertTrue(Definition.Orientation = rpoLandscape);
      Ausgabe := TBitmap.Create;
      try
        Ausgabe.SetSize(300, 225);
        Quelle.RenderPage(0, Ausgabe.Canvas, Rect(0, 0, 300, 225));
        AssertEquals(clBlack, Ausgabe.Canvas.Pixels[150, 112]);
      finally
        Ausgabe.Free;
      end;
    finally
      Quelle := nil;
    end;
  finally
    Bitmap.Free;
  end;

  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(300, 400);
    Quelle := CreateAHW52ScreenshotSeiten('Hochformat', Bitmap);
    try
      Definition := Quelle.GetPageDefinition(0);
      AssertEquals(225, Integer(Definition.WidthPoints));
      AssertEquals(300, Integer(Definition.HeightPoints));
      AssertTrue(Definition.Orientation = rpoPortrait);
    finally
      Quelle := nil;
    end;
  finally
    Bitmap.Free;
  end;

  Abgewiesen := False;
  try
    Quelle := CreateAHW52ScreenshotSeiten('Leer', nil);
    Quelle := nil;
  except
    on E: EArgumentNilException do Abgewiesen := True;
  end;
  AssertTrue(Abgewiesen);
end;

procedure TTestAHW52ScreenPrint.TestMainWindowScreenPrintMenuAndAction;
var
  Root, Tenant: string;
  Main: TTestHauptfenster;
  SetupItem, PrintItem: TMenuItem;
  Shot: TBitmap;
  Definition: TReportPageDefinition;
  Ausgabe: TBitmap;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ScreenPrint-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  Main := nil;
  try
    Main := TTestHauptfenster.Create(nil);
    SetupItem := Main.FindComponent('Druckereinstellung1') as TMenuItem;
    PrintItem := Main.FindComponent('Bildschirmdrucken1') as TMenuItem;
    AssertNotNull(SetupItem);
    AssertNotNull(PrintItem);
    AssertEquals('Druckereinstellung', SetupItem.Caption);
    AssertEquals('Bildschirm drucken', PrintItem.Caption);
    AssertEquals('Datei1', SetupItem.Parent.Name);
    AssertEquals('Datei1', PrintItem.Parent.Name);
    AssertTrue(Assigned(SetupItem.OnClick));
    AssertTrue(Assigned(PrintItem.OnClick));
    AssertEquals(32848, PrintItem.ShortCut);
    AssertTrue(SetupItem.Enabled);
    AssertFalse(PrintItem.Enabled);

    SetupItem.OnClick(SetupItem);
    AssertEquals(1, Main.DruckereinstellungCalls);

    Main.SwitchTenant(Tenant);
    AssertTrue(PrintItem.Enabled);

    Main.AcceptPrintSetup := False;
    PrintItem.OnClick(PrintItem);
    AssertEquals(2, Main.DruckereinstellungCalls);
    AssertEquals(0, Main.SeitenCalls);

    Main.AcceptPrintSetup := True;
    PrintItem.OnClick(PrintItem);
    AssertEquals(3, Main.DruckereinstellungCalls);
    AssertEquals(1, Main.SeitenCalls);
    AssertNotNull(Main.LastPages);
    AssertEquals(1, Main.LastPages.GetPageCount);
    Definition := Main.LastPages.GetPageDefinition(0);
    AssertTrue(Definition.WidthPoints > 0);
    AssertTrue(Definition.HeightPoints > 0);
    Ausgabe := TBitmap.Create;
    try
      Ausgabe.SetSize(200, 150);
      Main.LastPages.RenderPage(0, Ausgabe.Canvas, Rect(0, 0, 200, 150));
    finally
      Ausgabe.Free;
    end;
    Main.LastPages := nil;

    Shot := Main.ErzeugeBildschirmScreenshot;
    try
      AssertTrue(Shot.Width >= 1);
      AssertTrue(Shot.Height >= 1);
      AssertEquals(Main.ClientWidth, Shot.Width);
      AssertEquals(Main.ClientHeight, Shot.Height);
    finally
      Shot.Free;
    end;

    SetupItem.OnClick(SetupItem);
    AssertEquals(4, Main.DruckereinstellungCalls);
  finally
    Main.LastPages := nil;
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52ScreenPrint);
end.
