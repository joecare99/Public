unit AHW52NameDays;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses BufDataset;

procedure LoadNameDays(ADataSet: TBufDataset);

implementation

uses Classes, SysUtils, DB, LazUTF8{$IFDEF WINDOWS}, Windows{$ENDIF};

{$R AHW52NameDays.res}

function NextColumn(var ALine: string): string;
var
  Position: SizeInt;
begin
  Position := Pos(#9, ALine);
  if Position = 0 then
    raise EDatabaseError.Create('Ungültige Namenstagsressource.');
  Result := Copy(ALine, 1, Position - 1);
  Delete(ALine, 1, Position);
end;

procedure LoadNameDays(ADataSet: TBufDataset);
var
  Source: TResourceStream;
  Lines: TStringList;
  I, Number: Integer;
  Line, Name, Day, Month: string;
begin
  if ADataSet = nil then
    raise EArgumentNilException.Create('ADataSet');
  Source := TResourceStream.Create(HInstance, 'AHN_NAMENSTAGE', RT_RCDATA);
  try
    Lines := TStringList.Create;
    try
      Lines.LoadFromStream(Source);
      if Lines.Count = 0 then
        raise EDatabaseError.Create('Leere Namenstagsressource.');
      ADataSet.Close;
      ADataSet.FieldDefs.Clear;
      ADataSet.FieldDefs.Add('FELD001', ftString, 100, 0,
        False, False, 1, CP_UTF8);
      ADataSet.FieldDefs.Add('FELD002', ftString, 2, 0,
        False, False, 2, CP_UTF8);
      ADataSet.FieldDefs.Add('FELD003', ftString, 2, 0,
        False, False, 3, CP_UTF8);
      ADataSet.FieldDefs.Add('Nr', ftInteger);
      ADataSet.CreateDataSet;
      try
        for I := 0 to Lines.Count - 1 do
        begin
          Line := Lines[I];
          if not TryStrToInt(NextColumn(Line), Number) or (Number <> I + 1) then
            raise EDatabaseError.Create('Ungültige Nummer in Namenstagsressource.');
          Name := NextColumn(Line);
          Day := NextColumn(Line);
          Month := Line;
          if (Name = '') or (FindInvalidUTF8Codepoint(PChar(Name), Length(Name)) <> -1) or
            (UTF8Length(Name) > 25) or (Length(Day) <> 2) or
            (Length(Month) <> 2) or (Pos(#9, Month) <> 0) then
            raise EDatabaseError.Create('Ungültiger Eintrag in Namenstagsressource.');
          ADataSet.Append;
          ADataSet.FieldByName('FELD001').AsString := Name;
          ADataSet.FieldByName('FELD002').AsString := Day;
          ADataSet.FieldByName('FELD003').AsString := Month;
          ADataSet.FieldByName('Nr').AsInteger := Number;
          ADataSet.Post;
        end;
        ADataSet.First;
      except
        ADataSet.Close;
        raise;
      end;
    finally
      Lines.Free;
    end;
  finally
    Source.Free;
  end;
end;

end.
