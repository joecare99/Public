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
  TestFramework, SysUtils, StrUtils, Classes, Graphics, fpPDF, WPPDFR2;

type
  TFpPdfTests = class(TTestCase)
  private
    function OutputName: string;
  published
    procedure TestErzeugtPdfDateiMitSeiteUndText;
    procedure TestZweiSeiten;
    procedure TestWPPDFPrinterErzeugtPdf;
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
    C.TextOut(30, 30, 'PDF aus der Kompatibilitaetsschicht');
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
      Check(Stream.Size > 500, 'PDF enthaelt ein Bild');
    finally
      Stream.Free;
    end;
    Data := TStringList.Create;
    try
      Data.LoadFromFile(Name);
      Check(Pos('/DCTDecode', Data.Text) > 0, 'JPEG-Bild eingebettet');
      { Regression visuelles Audit 2026-12-15: mit poPageOriginAtTop muss
        die Bildunterkante bei 0 liegen, sonst steht das Bild ausserhalb
        der MediaBox und die PDF-Seite erscheint leer. }
      Check(Pos('2400 0 0 3200 0 0 cm', Data.Text) > 0,
        'Bild vollstaendig innerhalb der MediaBox platziert');
      Check(Pos('2400 0 0 3200 0 3200 cm', Data.Text) = 0,
        'kein Bild ausserhalb der MediaBox');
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
