unit AHNNamenstageDaten;

interface

uses DBClient;

procedure LadeNamenstage(ADaten: TClientDataSet);

implementation

uses Windows, SysUtils, Classes, DB, MidasLib;

{$R ..\Ressourcen\AHNNamenstage.res}

function NaechsteSpalte(var AZeile: string): string;
var
  P: Integer;
begin
  P := Pos(#9, AZeile);
  if P = 0 then
    raise Exception.Create('Ungueltige Namenstage-Ressource');
  Result := Copy(AZeile, 1, P - 1);
  Delete(AZeile, 1, P);
end;

procedure LadeNamenstage(ADaten: TClientDataSet);
var
  Quelle: TResourceStream;
  Zeilen: TStringList;
  I, Nummer: Integer;
  Zeile, Name, Tag, Monat: string;
begin
  Quelle := TResourceStream.Create(HInstance, 'AHN_NAMENSTAGE', RT_RCDATA);
  try
    Zeilen := TStringList.Create;
    try
      Zeilen.LoadFromStream(Quelle);
      if Zeilen.Count = 0 then
        raise Exception.Create('Leere Namenstage-Ressource');
      ADaten.FieldDefs.Clear;
      ADaten.FieldDefs.Add('FELD001', ftString, 25);
      ADaten.FieldDefs.Add('FELD002', ftString, 2);
      ADaten.FieldDefs.Add('FELD003', ftString, 2);
      ADaten.FieldDefs.Add('Nr', ftInteger);
      ADaten.CreateDataSet;
      ADaten.LogChanges := False;
      for I := 0 to Zeilen.Count - 1 do
      begin
        Zeile := Zeilen[I];
        if not TryStrToInt(NaechsteSpalte(Zeile), Nummer) or
          (Nummer <> I + 1) then
          raise Exception.Create('Ungueltige Nummer in Namenstage-Ressource');
        Name := UTF8Decode(NaechsteSpalte(Zeile));
        Tag := NaechsteSpalte(Zeile);
        Monat := Zeile;
        if (Name = '') or (Length(Name) > 25) or (Length(Tag) <> 2) or
          (Length(Monat) <> 2) or (Pos(#9, Monat) <> 0) then
          raise Exception.Create('Ungueltiger Eintrag in Namenstage-Ressource');
        ADaten.AppendRecord([Name, Tag, Monat, Nummer]);
      end;
      ADaten.IndexFieldNames := 'Nr';
      ADaten.First;
    finally
      Zeilen.Free;
    end;
  finally
    Quelle.Free;
  end;
end;

end.
