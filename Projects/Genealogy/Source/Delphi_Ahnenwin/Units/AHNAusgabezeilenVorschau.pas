unit AHNAusgabezeilenVorschau;

interface

uses DB, AHNDruckvorschau;

procedure BereiteAusgabezeilenVorschauVor(AVorschau: TDruckvorschauForm;
  ADaten: TDataSet; const ATitel, AUntertitel: string);

implementation

uses SysUtils, Classes, AHNInterneBerichtOptionen;

procedure BereiteAusgabezeilenVorschauVor(AVorschau: TDruckvorschauForm;
  ADaten: TDataSet; const ATitel, AUntertitel: string);
var
  Zeilen: TStringList;
  Feld: TField;
  Bookmark: TBookmark;
  HatBookmark, HatInhalt: Boolean;
begin
  if (AVorschau = nil) or AVorschau.Visible then
    raise Exception.Create('Die Druckvorschau ist nicht verfuegbar.');
  if (ADaten = nil) or not ADaten.Active or (ADaten.State <> dsBrowse) then
    raise Exception.Create('Die Ausgabezeilen sind nicht lesebereit.');
  Feld := ADaten.FieldByName('zeile');
  Zeilen := TStringList.Create;
  try
    Bookmark := nil;
    HatBookmark := False;
    HatInhalt := False;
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
        Zeilen.Add(Feld.AsString);
        if Trim(Zeilen[Zeilen.Count - 1]) <> '' then HatInhalt := True;
        ADaten.Next;
      end;
    finally
      try
        if HatBookmark and ADaten.BookmarkValid(Bookmark) then
          ADaten.GotoBookmark(Bookmark);
      finally
        if HatBookmark then ADaten.FreeBookmark(Bookmark);
        ADaten.EnableControls;
      end;
    end;
    if not HatInhalt then Zeilen.Add('Keine Eintraege.');
    AVorschau.BereiteListenVorschauVor(ATitel, Zeilen, AUntertitel, 1, True);
    ZeigeInterneBerichtOptionen(AVorschau, nil);
  finally
    Zeilen.Free;
  end;
end;

end.
