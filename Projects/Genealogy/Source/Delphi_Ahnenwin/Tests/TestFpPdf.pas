unit TestFpPdf;

{-------------------------------------------------------------------------------
  TestFpPdf - Smoke-Test fuer den Delphi-Port von fpPDF.

  Prueft, dass die portierte Unit eine echte, syntaktisch erkennbare PDF-Datei
  erzeugt: Header, Seitenobjekt, Text- und Linienoperationen. Kein Bytevergleich
  gegen das lizenzierte WPPDF-Original (das ist nicht verfuegbar) und keine
  Behauptung visueller Gleichheit.
-------------------------------------------------------------------------------}

interface

uses
  TestFramework, SysUtils, Windows, StrUtils, Classes, Graphics, fpPDF, WPPDFR2;

type
  TFpPdfTests = class(TTestCase)
  private
    function OutputName: string;
  published
    procedure TestErzeugtPdfDateiMitSeiteUndText;
    procedure TestZweiSeiten;
    procedure TestEinAbschnittMitOutlineOption;
    procedure TestKomprimierterSeiteninhalt;
    procedure TestWPPDFPrinterErzeugtPdf;
    procedure TestWPPDFPrinterBettenNurBilddatenEin;
  end;

implementation

var
  FileCounter: Integer = 0;

function TFpPdfTests.OutputName: string;
var
  Dir: string;
begin
  Dir := GetEnvironmentVariable('TEMP');
  if Dir = '' then
    Dir := GetCurrentDir;
  Inc(FileCounter);
  Result := IncludeTrailingPathDelimiter(Dir) + 'ahnwin_fppdf_' +
    FormatDateTime('yyyymmddhhnnsszzz', Now) + '_' + IntToStr(FileCounter) + '.pdf';
end;

procedure TFpPdfTests.TestErzeugtPdfDateiMitSeiteUndText;
var
  Doc: TPDFDocument;
  Page: TPDFPage;
  FontIndex: Integer;
  Name: string;
  Stream: TFileStream;
  Head: array[0..15] of AnsiChar;
  Data: TStringList;
begin
  Name := OutputName;
  Doc := TPDFDocument.Create(nil);
  try
    Doc.Options := Doc.Options + [poPageOriginAtTop, poNoEmbeddedFonts];
    Doc.StartDocument;
    FontIndex := Doc.AddFont('Helvetica');
    Page := Doc.Pages.AddPage;
    Doc.Sections.AddSection.AddPage(Page);
    Page.SetFont(FontIndex, 12);
    Page.WriteText(50, 700, 'AHNENWIN PDF Test');
    Page.DrawLine(50, 690, 200, 690, 1);
    Doc.SaveToFile(Name);
  finally
    Doc.Free;
  end;
  try
    Check(FileExists(Name), 'PDF-Datei wurde angelegt');
    Stream := TFileStream.Create(Name, fmOpenRead or fmShareDenyNone);
    try
      Check(Stream.Size > 200, 'PDF-Datei ist nicht leer');
      FillChar(Head, SizeOf(Head), 0);
      Stream.ReadBuffer(Head, 8);
      Check(CompareMem(@Head[0], PAnsiChar('%PDF-1.'), 7), 'PDF-Header %PDF-1.x');
    finally
      Stream.Free;
    end;
    Data := TStringList.Create;
    try
      Data.LoadFromFile(Name);
      Check(Pos('/Type /Page', Data.Text) > 0, 'Seitenobjekt vorhanden');
      Check(Pos('BT', Data.Text) > 0, 'Textblock vorhanden');
      Check(Pos('Tj', Data.Text) > 0, 'Textzeichenfolge vorhanden');
      Check(Pos(' l', Data.Text) > 0, 'Linienoperation vorhanden');
    finally
      Data.Free;
    end;
  finally
    SysUtils.DeleteFile(Name);
  end;
end;

procedure TFpPdfTests.TestZweiSeiten;
var
  Doc: TPDFDocument;
  Section: TPDFSection;
  FontIndex: Integer;
  Name: string;
  Data: TStringList;
  Count: Integer;
  P: Integer;
begin
  Name := OutputName;
  Doc := TPDFDocument.Create(nil);
  try
    Doc.Options := Doc.Options + [poPageOriginAtTop, poNoEmbeddedFonts];
    Doc.StartDocument;
    FontIndex := Doc.AddFont('Helvetica');
    Section := Doc.Sections.AddSection;
    Section.AddPage(Doc.Pages.AddPage);
    Section.AddPage(Doc.Pages.AddPage);
    Doc.Pages[0].SetFont(FontIndex, 10);
    Doc.Pages[1].SetFont(FontIndex, 10);
    Doc.Pages[0].WriteText(40, 700, 'Seite 1');
    Doc.Pages[1].WriteText(40, 700, 'Seite 2');
    Doc.SaveToFile(Name);
  finally
    Doc.Free;
  end;
  try
    Data := TStringList.Create;
    try
      Data.LoadFromFile(Name);
      Count := 0;
      P := Pos('/Type /Page', Data.Text);
      while P > 0 do
      begin
        Inc(Count);
        P := PosEx('/Type /Page', Data.Text, P + 1);
      end;
      Check(Count >= 2, 'mindestens zwei Seitenobjekte');
      Check(Pos('Seite 1', Data.Text) > 0, 'Text der ersten Seite');
      Check(Pos('Seite 2', Data.Text) > 0, 'Text der zweiten Seite');
    finally
      Data.Free;
    end;
  finally
    SysUtils.DeleteFile(Name);
  end;
end;

procedure TFpPdfTests.TestEinAbschnittMitOutlineOption;
var
  Doc: TPDFDocument;
  PDF: TStringStream;
begin
  PDF := TStringStream.Create('');
  try
    Doc := TPDFDocument.Create(nil);
    try
      Doc.Options := Doc.Options + [poOutline];
      Doc.StartDocument;
      Doc.Sections.AddSection.AddPage(Doc.Pages.AddPage);
      Doc.SaveToStream(PDF);
      Check(Pos('/Type /Page', PDF.DataString) > 0);
      CheckEquals(0, Pos('/Outlines', PDF.DataString),
        'Eine einzelne Sektion benoetigt keine Lesezeichenwurzel');
    finally
      Doc.Free;
    end;
  finally
    PDF.Free;
  end;
end;

procedure TFpPdfTests.TestKomprimierterSeiteninhalt;
var
  Doc: TPDFDocument;
  PDF: TStringStream;
  Page: TPDFPage;
begin
  PDF := TStringStream.Create('');
  try
    Doc := TPDFDocument.Create(nil);
    try
      Doc.Options := Doc.Options + [poCompressText, poNoEmbeddedFonts];
      Doc.StartDocument;
      Page := Doc.Pages.AddPage;
      Doc.Sections.AddSection.AddPage(Page);
      Page.SetFont(Doc.AddFont('Helvetica'), 12);
      Page.WriteText(40, 50, 'Komprimierter Seiteninhalt');
      Doc.SaveToStream(PDF);
      Check(Pos('/Filter /FlateDecode', PDF.DataString) > 0);
      Check(Pos('endstream', PDF.DataString) > 0);
      CheckEquals(0, Pos('Komprimierter Seiteninhalt', PDF.DataString));
    finally
      Doc.Free;
    end;
  finally
    PDF.Free;
  end;
end;

procedure TFpPdfTests.TestWPPDFPrinterErzeugtPdf;
var
  Printer: TWPPDFPrinter;
  C: TCanvas;
  Name: string;
  Data: TStringList;
  Head: array[0..15] of AnsiChar;
  Stream: TFileStream;
begin
  Name := OutputName;
  Printer := TWPPDFPrinter.Create(nil);
  try
    Printer.Filename := Name;
    Printer.StartDocument;
    Printer.StartPage(100, 200, 0, 100, 100);
    C := Printer.Canvas;
    C.Font.Name := 'Arial';
    C.TextOut(30, 30, 'M'#252'ller bleibt PDF-Text');
    C.MoveTo(30, 60);
    C.LineTo(300, 60);
    Printer.EndDoc;
    Printer.FinishDocument;
  finally
    Printer.Free;
  end;
  try
    Check(FileExists(Name), 'WPPDFPrinter hat PDF-Datei angelegt');
    Stream := TFileStream.Create(Name, fmOpenRead or fmShareDenyNone);
    try
      FillChar(Head, SizeOf(Head), 0);
      Stream.ReadBuffer(Head, 8);
      Check(CompareMem(@Head[0], PAnsiChar('%PDF-1.'), 7), 'PDF-Header');
      Check(Stream.Size > 500, 'PDF enthaelt Vektorinhalt');
    finally
      Stream.Free;
    end;
    Data := TStringList.Create;
    try
      Data.LoadFromFile(Name);
      Check(Pos('/DCTDecode', Data.Text) = 0,
        'Vektorseite enthaelt kein JPEG der ganzen Seite');
      Check(Pos('/Subtype /Image', Data.Text) = 0,
        'Vektorseite enthaelt kein ganzseitiges Rasterbild');
      Check(Pos('Tj', Data.Text) > 0, 'Text bleibt PDF-Text');
      Check(Pos('M'#252'ller', Data.Text) > 0,
        'WinAnsi-Umlaut bleibt im PDF-Text erhalten');
      Check(Pos(' l', Data.Text) > 0, 'Linie bleibt PDF-Vektor');
      Check(Pos('/BaseFont /Helvetica', Data.Text) > 0,
        'Text verwendet eine PDF-Schrift');
    finally
      Data.Free;
    end;
  finally
    SysUtils.DeleteFile(Name);
  end;
end;

procedure TFpPdfTests.TestWPPDFPrinterBettenNurBilddatenEin;
var
  Printer: TWPPDFPrinter;
  Bitmap: TBitmap;
  Name: string;
  Data: TStringList;
begin
  Name := OutputName;
  Printer := TWPPDFPrinter.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Printer.Filename := Name;
    Printer.StartDocument;
    Printer.StartPage(100, 200, 0, 100, 100);
    Printer.Canvas.Font.Name := 'Arial';
    Printer.Canvas.TextOut(30, 30, 'Text bleibt selektierbar');
    Printer.Canvas.Pen.Color := clBlue;
    Printer.Canvas.MoveTo(30, 60);
    Printer.Canvas.LineTo(300, 60);
    Printer.Canvas.Rectangle(40, 80, 180, 140);
    Printer.Canvas.Ellipse(400, 80, 520, 160);

    Bitmap.Width := 32;
    Bitmap.Height := 24;
    Bitmap.Canvas.Brush.Color := clRed;
    Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
    Bitmap.Canvas.Pixels[1, 1] := clBlue;
    Printer.Canvas.StretchDraw(Rect(200, 100, 296, 172), Bitmap);
    Printer.EndDoc;
    Printer.FinishDocument;
  finally
    Bitmap.Free;
    Printer.Free;
  end;
  try
    Data := TStringList.Create;
    try
      Data.LoadFromFile(Name);
      Check(Pos('/DCTDecode', Data.Text) > 0,
        'das gezeichnete Bild ist als JPEG eingebettet');
      Check(Pos('/Subtype /Image', Data.Text) > 0,
        'das PDF enthaelt ein Bildobjekt');
      Check(Pos('2400 0 0 3200', Data.Text) = 0,
        'kein seitenfuellendes Bild wird eingebettet');
      Check(Pos('3200 0 0 2400', Data.Text) = 0,
        'kein seitenfuellendes Bild wird eingebettet');
      Check(Pos('Tj', Data.Text) > 0, 'Text ist kein Seitenbitmap');
      Check(Pos(' re', Data.Text) > 0,
        'Rechteck ist als Vektoroperation erhalten');
      Check(Pos(' l', Data.Text) > 0,
        'Linie ist als Vektoroperation erhalten');
      Check(Pos(' c', Data.Text) > 0,
        'Ellipse ist als Vektorpfad erhalten');
      Check(Pos('96 0 0 72 200 3028 cm', Data.Text) > 0,
        'Bild wird in seiner gezeichneten Groesse positioniert');
    finally
      Data.Free;
    end;
  finally
    SysUtils.DeleteFile(Name);
  end;
end;

initialization
  RegisterTest(TFpPdfTests.Suite);
end.
