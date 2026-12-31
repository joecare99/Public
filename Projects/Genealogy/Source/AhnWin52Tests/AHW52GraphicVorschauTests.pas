unit AHW52GraphicVorschauTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TGraphicVorschauTests = class(TTestCase)
  published
    procedure GrafikVorschauFreiFormat;
    procedure GrafikVorschauNurFuerGrafik;
  end;

implementation

uses
  Classes, SysUtils, Graphics, Forms,
  ReportPdfContracts, AHW52GraphicVorschauSeiten, AHW52ListenVorschauSeiten,
  AHNDruckvorschau, FpPdfReportWriter;

procedure TGraphicVorschauTests.GrafikVorschauFreiFormat;
var
  Bild: TBitmap;
  Seiten: IReportPageSource;
  Vorschau: TDruckvorschauForm;
  Definition: TReportPageDefinition;
  PdfDatei: string;
  Inhalt: TStringList;
begin
  Application.Initialize;
  Bild := TBitmap.Create;
  PdfDatei := '';
  Inhalt := TStringList.Create;
  try
    Bild.PixelFormat := pf24bit;
    Bild.SetSize(500, 200);
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(0, 0, 500, 200);
    Bild.Canvas.TextOut(20, 20, 'FREITEST');
    Seiten := CreateAHW52GraphicVorschauSeiten(Bild, 500, 200);
    Definition := Seiten.GetPageDefinition(0);
    AssertEquals(842, Integer(Definition.WidthPoints));
    AssertEquals(595, Integer(Definition.HeightPoints));
    AssertEquals(Ord(rpoLandscape), Ord(Definition.Orientation));
    Vorschau := TDruckvorschauForm.CreatePreview(nil, 'Freitest', Seiten,
      TFpPdfReportWriter.Create, nil);
    try
      AssertTrue(Vorschau.FreeFormatPossible);
      AssertTrue(Vorschau.FreeFormatCheckBox.Visible);
      AssertFalse(Vorschau.FreeFormat);
      AssertEquals(1123, Vorschau.imgVorschau.Width);
      AssertEquals(793, Vorschau.imgVorschau.Height);
      Vorschau.FreeFormatCheckBox.Checked := True;
      Vorschau.chkFreiClick(nil);
      AssertTrue(Vorschau.FreeFormat);
      Definition := Seiten.GetPageDefinition(0);
      AssertEquals(375, Integer(Definition.WidthPoints));
      AssertEquals(150, Integer(Definition.HeightPoints));
      AssertEquals(500, Vorschau.imgVorschau.Width);
      AssertEquals(200, Vorschau.imgVorschau.Height);
      PdfDatei := GetTempFileName(GetTempDir(False), 'awg');
      Vorschau.ExportPdf(PdfDatei);
      Inhalt.LoadFromFile(PdfDatei);
      AssertTrue('Das PDF verwendet das freie Format.',
        Pos('0 0 375 150', Inhalt.Text) > 0);
      Vorschau.FreeFormatCheckBox.Checked := False;
      Vorschau.chkFreiClick(nil);
      AssertFalse(Vorschau.FreeFormat);
      AssertEquals(1123, Vorschau.imgVorschau.Width);
    finally
      Vorschau.Free;
    end;
  finally
    if (PdfDatei <> '') and FileExists(PdfDatei) then DeleteFile(PdfDatei);
    Inhalt.Free;
    Bild.Free;
  end;
end;

procedure TGraphicVorschauTests.GrafikVorschauNurFuerGrafik;
var
  Zeilen: TStringList;
  Seiten: IReportPageSource;
  Vorschau: TDruckvorschauForm;
begin
  Application.Initialize;
  Zeilen := TStringList.Create;
  try
    Zeilen.Add('Zeile 1');
    Seiten := CreateAHW52ListenVorschauSeiten('Liste', '', Zeilen);
    Vorschau := TDruckvorschauForm.CreatePreview(nil, 'Liste', Seiten, nil,
      nil);
    try
      AssertFalse(Vorschau.FreeFormatPossible);
      AssertFalse(Vorschau.FreeFormatCheckBox.Visible);
      Vorschau.SetFreeFormat(True);
      AssertFalse(Vorschau.FreeFormat);
    finally
      Vorschau.Free;
    end;
  finally
    Zeilen.Free;
  end;
end;

initialization
  RegisterTest(TGraphicVorschauTests);

end.
