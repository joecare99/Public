unit AHNBildService;

{-------------------------------------------------------------------------------
  AHNBildService - Bildsuche, Namensbildung und Dateioperationen (B4.3).

  Die Einheiten kennen keine Forms, keine Controls und keine BDE-Tabellen.
  Sie arbeiten ausschliesslich mit dem Datenpfad und Dateien. Das ViewModel
  (AHNAnzeigeVM.pas) bereitet die Ergebnisse fuer die Anzeige auf; der
  Bearbeiten-Frame aktualisiert seine Image-Controls.

  Historische Besonderheiten bleiben bewusst erhalten:
  - die Dateien heissen b<Nummer><Buchstabe>.jpg/.bmp im Ordner "bilder";
  - die Suche laeuft ab 'a' und setzt bei 'z' auf 'a' zurueck; der zuletzt
    gepruefte Name bleibt auch dann als Kandidat stehen, wenn die Datei
    fehlt (005D4E57-005D4E78, ZeigePersonenbild);
  - das Einfuegen zaehlt die Buchstaben ab Chr(61), nicht ab 'a'. Das
    entspricht dem Original und wird nicht korrigiert;
  - entfernte Bilder werden mit '_' vor dem Dateinamen archiviert.

  B3.3/B3.4: die Bilder liegen im Datenverzeichnis, nicht im Installations-
  ordner. Der vom Anwender gewaehlte Quellordner des Open-Dialogs bleibt
  unberuehrt; nur die Zieldateien entstehen unter gDatenPfad.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Windows, Classes;

type
  TBildArt = (baKeine, baJpg, baBmp);

  TBildService = class
  private
    class procedure KonvertiereBmp(const AQuelle, AZiel: string); static;
  public
    { gDatenPfad + 'bilder\' - B3.3: Datenpfad statt EXE-Ordner. }
    class function BildOrdner(const ADatenPfad: string): string; static;
    { b<Nummer><Zeichen><Endung> im Bilderordner. }
    class function BildDatei(const ADatenPfad: string; ANummer: Integer;
      AZeichen: Char; const AEndung: string): string; static;
    { Reiner FileExists-Wrapper; alle Dateipruefungen gehen durch den Service. }
    class function DateiVorhanden(const ADatei: string): Boolean; static;
    { Original-Suchschleife: ab aktuellem Zeichen bis 'y', danach 'a'. }
    class function FindeBild(const ADatenPfad: string; ANummer: Integer;
      var AZeichen: Integer; const AEndung: string): string; static;
    { Erster freier Buchstabe ab Chr(61), -1 wenn alle 26 belegt sind. }
    class function FreierBuchstabe(const ADatenPfad: string; ANummer: Integer;
      const AEndung: string): Integer; static;
    { JPG hat Vorrang vor BMP; beide Namen bleiben als Kandidaten erhalten. }
    class function BildArt(const AJpg, ABmp: string): TBildArt; static;
    { Name des archivierten Bildes beim Entfernen. }
    class function ArchivName(const ADateiName: string): string; static;
    class function LoescheBild(const ADatei: string): Boolean; static;
    { Normale Dateien wie im alten TFileListBox, ohne Verzeichniswechsel. }
    class procedure ListeDateien(const AOrdner, AMaske: string;
      ADaten: TStrings); static;
    class procedure UebernehmeBilder(const AQuellOrdner, AZielOrdner: string); static;
    class procedure UebernehmeEinzelBmp(const ADatei, AZielOrdner: string); static;
  end;

implementation

uses Graphics, JPEG;

class procedure TBildService.KonvertiereBmp(const AQuelle, AZiel: string);
var
  Bild: TPicture;
  Jpg: TJPEGImage;
begin
  Bild := TPicture.Create;
  try
    Bild.LoadFromFile(AQuelle);
    Jpg := TJPEGImage.Create;
    try
      Jpg.CompressionQuality := 50;
      Jpg.Assign(Bild.Graphic);
      Jpg.SaveToFile(AZiel);
    finally
      Jpg.Free;
    end;
  finally
    Bild.Free;
  end;
end;

class procedure TBildService.UebernehmeEinzelBmp(const ADatei, AZielOrdner: string);
var
  Name: string;
begin
  Name := ExtractFileName(ADatei);
  Delete(Name, 1, 3);
  KonvertiereBmp(ADatei, AZielOrdner + Name + 'jpg');
end;

class procedure TBildService.UebernehmeBilder(const AQuellOrdner, AZielOrdner: string);
var
  QuellDatei, ZielDatei, Basis, Endung: string;
  Dateien: TStringList;
  i: Integer;
begin
  Dateien := TStringList.Create;
  try
    ListeDateien(AQuellOrdner, '*.*', Dateien);
    for i := 0 to Dateien.Count - 1 do
    begin
      QuellDatei := AQuellOrdner + Dateien[i];
      Basis := ChangeFileExt(Dateien[i], '');
      Endung := ExtractFileExt(Dateien[i]);
      if SameText(Endung, '.bmp') then
        KonvertiereBmp(QuellDatei, AZielOrdner + Basis + 'ba.jpg')
      else if SameText(Endung, '.jpg') then
      begin
        ZielDatei := AZielOrdner + Basis + '.jpg';
        if not SameText(QuellDatei, ZielDatei) then
          if not CopyFile(PChar(QuellDatei), PChar(ZielDatei), False) then
            RaiseLastOSError;
      end;
    end;
  finally
    Dateien.Free;
  end;
end;

class procedure TBildService.ListeDateien(const AOrdner, AMaske: string;
  ADaten: TStrings);
var
  Suche: TSearchRec;
  Namen: TStringList;
begin
  Namen := TStringList.Create;
  try
    if SysUtils.FindFirst(IncludeTrailingPathDelimiter(AOrdner) + AMaske, 0, Suche) = 0 then
      try
        repeat
          Namen.Add(Suche.Name);
        until SysUtils.FindNext(Suche) <> 0;
      finally
        SysUtils.FindClose(Suche);
      end;
    Namen.Sort;
    ADaten.Assign(Namen);
  finally
    Namen.Free;
  end;
end;

class function TBildService.BildOrdner(const ADatenPfad: string): string;
begin
  Result := ADatenPfad + 'bilder\';
end;

class function TBildService.BildDatei(const ADatenPfad: string;
  ANummer: Integer; AZeichen: Char; const AEndung: string): string;
begin
  Result := BildOrdner(ADatenPfad) + 'b' + IntToStr(ANummer) +
    AZeichen + AEndung;
end;

class function TBildService.DateiVorhanden(const ADatei: string): Boolean;
begin
  Result := FileExists(ADatei);
end;

class function TBildService.FindeBild(const ADatenPfad: string;
  ANummer: Integer; var AZeichen: Integer; const AEndung: string): string;
var
  i: Integer;
  datei: string;
begin
  i := AZeichen;
  while True do
  begin
    datei := BildDatei(ADatenPfad, ANummer, Chr(i), AEndung);
    if DateiVorhanden(datei) then
      Break;
    Inc(i);
    if UpperCase(Chr(i)) = 'Z' then
    begin
      i := Ord('a');
      Break;
    end;
  end;
  AZeichen := i;
  Result := datei;
end;

class function TBildService.FreierBuchstabe(const ADatenPfad: string;
  ANummer: Integer; const AEndung: string): Integer;
var
  i: Integer;
begin
  for i := 0 to 25 do
    if (Pos(Chr(i + 61), '<>:"/\|?*') = 0) and
      not DateiVorhanden(BildDatei(ADatenPfad, ANummer,
      Chr(i + 61), AEndung)) then
    begin
      Result := i;
      Exit;
    end;
  Result := -1;
end;

class function TBildService.BildArt(const AJpg, ABmp: string): TBildArt;
begin
  if DateiVorhanden(AJpg) then
    Result := baJpg
  else if DateiVorhanden(ABmp) then
    Result := baBmp
  else
    Result := baKeine;
end;

class function TBildService.ArchivName(const ADateiName: string): string;
begin
  Result := '_' + Copy(ADateiName, 2, Length(ADateiName) - 1);
end;

class function TBildService.LoescheBild(const ADatei: string): Boolean;
begin
  Result := SysUtils.DeleteFile(ADatei);
end;

end.
