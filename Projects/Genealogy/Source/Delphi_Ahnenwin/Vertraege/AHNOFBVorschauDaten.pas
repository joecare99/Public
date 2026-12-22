unit AHNOFBVorschauDaten;

interface

uses Classes, DB;

function LeseOFBVorschauZeilen(ADaten: TDataSet; AZeilen: TStrings): Boolean;

implementation

uses SysUtils, AHNImportExportUIStrings;

function LeseOFBVorschauZeilen(ADaten: TDataSet; AZeilen: TStrings): Boolean;
var
  Nummer, Text: TField;
  Bookmark: TBookmark;
  HatBookmark: Boolean;
  NummerText: string;
begin
  if (ADaten = nil) or not ADaten.Active or (ADaten.State <> dsBrowse) then
    raise Exception.Create(IEOFBDatenNichtLesebereit);
  Nummer := ADaten.FindField('Nm');
  Text := ADaten.FindField('Zeile');
  if (Nummer = nil) or (Text = nil) then
    raise Exception.Create(IEOFBDruckfelderFehlen);
  Bookmark := nil;
  HatBookmark := False;
  Result := False;
  ADaten.DisableControls;
  try
    if not ADaten.IsEmpty then
    begin
      Bookmark := ADaten.GetBookmark;
      HatBookmark := True;
    end;
    ADaten.First;
    while not ADaten.Eof do
    begin
      NummerText := Trim(Nummer.AsString);
      if NummerText <> '' then
        AZeilen.Add(NummerText + '  ' + Text.AsString)
      else
        AZeilen.Add(Text.AsString);
      if Trim(AZeilen[AZeilen.Count - 1]) <> '' then
        Result := True;
      ADaten.Next;
    end;
  finally
    try
      if HatBookmark and ADaten.BookmarkValid(Bookmark) then
        ADaten.GotoBookmark(Bookmark);
    finally
      if HatBookmark then
        ADaten.FreeBookmark(Bookmark);
      ADaten.EnableControls;
    end;
  end;
end;

end.
