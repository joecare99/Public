unit AHNTinyTafelVorschau;

interface

uses Classes, DB, AHNDruckvorschau;

procedure BereiteTinyTafelVorschauVor(AVorschau: TDruckvorschauForm;
  ADaten: TDataSet; const ATitel, AUntertitel: string);

implementation

uses SysUtils;

procedure BereiteTinyTafelVorschauVor(AVorschau: TDruckvorschauForm;
  ADaten: TDataSet; const ATitel, AUntertitel: string);
var
  Bookmark: TBookmark;
  BookmarkGueltig: Boolean;
  Datenzeile: TField;
  Zeilen: TStringList;
begin
  if AVorschau = nil then
    raise Exception.Create('Die Tiny-Tafel-Vorschau fehlt.');
  if (ADaten = nil) or not ADaten.Active then
    raise Exception.Create('Die Tiny-Tafel-Ausgabezeilen sind nicht geoeffnet.');
  Datenzeile := ADaten.FieldByName('zeile');
  Zeilen := TStringList.Create;
  Bookmark := nil;
  BookmarkGueltig := False;
  try
    if not ADaten.IsEmpty then
    begin
      Bookmark := ADaten.GetBookmark;
      BookmarkGueltig := True;
    end;
    ADaten.First;
    while not ADaten.EOF do
    begin
      Zeilen.Add(Datenzeile.AsString);
      ADaten.Next;
    end;
    AVorschau.BereiteListenVorschauVor(ATitel, Zeilen, AUntertitel, 1, True,
      'Tiny-Tafel');
  finally
    if BookmarkGueltig then
    begin
      if ADaten.BookmarkValid(Bookmark) then
        ADaten.GotoBookmark(Bookmark);
      ADaten.FreeBookmark(Bookmark);
    end;
    Zeilen.Free;
  end;
end;

end.
