unit PreparedLazReportPageRenderer;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

uses
  Graphics, LR_Class, Types;

procedure RenderPreparedLazReportPage(AReport: TfrReport; AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);

implementation

uses
  LCLIntf, Printers;

procedure RenderPreparedLazReportPage(AReport: TfrReport; AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);
type
  TViewRenderState = record
    ScaleX: Double;
    ScaleY: Double;
    OffsX: Integer;
    OffsY: Integer;
    IsPrinting: Boolean;
  end;
var
  pageInfo: PfrPageInfo;
  reportView: TfrView;
  viewIndex: Integer;
  scaleX, scaleY: Double;
  isPrinting: Boolean;
  previousDocModeWasDesigning: Boolean;
  viewStates: array of TViewRenderState;
begin
  pageInfo := AReport.EMFPages[AIndex];
  if pageInfo^.Page = nil then
    AReport.EMFPages.ObjectsToPage(AIndex);
  viewStates := nil;
  SetLength(viewStates, pageInfo^.Page.Objects.Count);
  for viewIndex := 0 to pageInfo^.Page.Objects.Count - 1 do
  begin
    reportView := TfrView(pageInfo^.Page.Objects[viewIndex]);
    viewStates[viewIndex].ScaleX := reportView.ScaleX;
    viewStates[viewIndex].ScaleY := reportView.ScaleY;
    viewStates[viewIndex].OffsX := reportView.OffsX;
    viewStates[viewIndex].OffsY := reportView.OffsY;
    viewStates[viewIndex].IsPrinting := reportView.IsPrinting;
  end;
  previousDocModeWasDesigning := DocMode = dmDesigning;
  ACanvas.SaveHandleState;
  try
    // EMFPages.Draw replaces the caller's clip instead of intersecting it.
    LCLIntf.IntersectClipRect(ACanvas.Handle, ATargetBounds.Left + 1,
      ATargetBounds.Top + 1, ATargetBounds.Right - 1, ATargetBounds.Bottom - 1);
    DocMode := dmPrinting;
    scaleX := (ATargetBounds.Right - ATargetBounds.Left) / pageInfo^.PrnInfo.PgW;
    scaleY := (ATargetBounds.Bottom - ATargetBounds.Top) / pageInfo^.PrnInfo.PgH;
    isPrinting := Printer.Printing and (ACanvas is TPrinterCanvas);
    for viewIndex := 0 to pageInfo^.Page.Objects.Count - 1 do
    begin
      reportView := TfrView(pageInfo^.Page.Objects[viewIndex]);
      reportView.ScaleX := scaleX;
      reportView.ScaleY := scaleY;
      reportView.OffsX := ATargetBounds.Left;
      reportView.OffsY := ATargetBounds.Top;
      reportView.IsPrinting := isPrinting;
      reportView.Draw(ACanvas);
    end;
  finally
    try
      for viewIndex := 0 to pageInfo^.Page.Objects.Count - 1 do
      begin
        reportView := TfrView(pageInfo^.Page.Objects[viewIndex]);
        reportView.ScaleX := viewStates[viewIndex].ScaleX;
        reportView.ScaleY := viewStates[viewIndex].ScaleY;
        reportView.OffsX := viewStates[viewIndex].OffsX;
        reportView.OffsY := viewStates[viewIndex].OffsY;
        reportView.IsPrinting := viewStates[viewIndex].IsPrinting;
      end;
      if previousDocModeWasDesigning then
        DocMode := dmDesigning
      else
        DocMode := dmPrinting;
    finally
      ACanvas.RestoreHandleState;
    end;
  end;
end;

end.
