unit AHNGedcomNoteRecordKopie;

interface

uses DBClient;

type
  TAhnenGedcomNotizDatensatz = record
    Kennung: AnsiString;
    Nummer: Integer;
    AlteKennung: AnsiString;
    Inhalt: AnsiString;
    Neu: Boolean;
    HatFortsetzung: Boolean;
  end;

procedure BeginneAhnenGedcomNotiz(AQuelle: TClientDataSet;
  const AKennung: AnsiString; ANummer: Integer;
  const AAlteKennung: AnsiString;
  var ADatensatz: TAhnenGedcomNotizDatensatz);
procedure LeseAhnenGedcomNotizfortsetzung(
  var ADatensatz: TAhnenGedcomNotizDatensatz;
  const AZeile: AnsiString);
procedure SchreibeAhnenGedcomNotiz(AQuelle: TClientDataSet;
  const ADatensatz: TAhnenGedcomNotizDatensatz);

implementation

procedure BeginneAhnenGedcomNotiz(AQuelle: TClientDataSet;
  const AKennung: AnsiString; ANummer: Integer;
  const AAlteKennung: AnsiString;
  var ADatensatz: TAhnenGedcomNotizDatensatz);
begin
  ADatensatz.Kennung := AKennung;
  ADatensatz.Nummer := ANummer;
  ADatensatz.AlteKennung := AAlteKennung;
  ADatensatz.Neu := not AQuelle.FindKey([AKennung]);
  ADatensatz.HatFortsetzung := False;
  if ADatensatz.Neu then
    ADatensatz.Inhalt := AKennung
  else
    ADatensatz.Inhalt := AQuelle.FieldByName('inh').AsString;
end;

procedure LeseAhnenGedcomNotizfortsetzung(
  var ADatensatz: TAhnenGedcomNotizDatensatz;
  const AZeile: AnsiString);
begin
  ADatensatz.Inhalt := ADatensatz.Inhalt + #13#10 +
    Copy(AZeile, 8, Length(AZeile));
  ADatensatz.HatFortsetzung := True;
end;

procedure SchreibeAhnenGedcomNotiz(AQuelle: TClientDataSet;
  const ADatensatz: TAhnenGedcomNotizDatensatz);
begin
  if not (ADatensatz.Neu or ADatensatz.HatFortsetzung) then
    Exit;

  if AQuelle.FindKey([ADatensatz.Kennung]) then
    AQuelle.Edit
  else
  begin
    AQuelle.Append;
    AQuelle.FieldByName('nr').AsInteger := ADatensatz.Nummer;
    AQuelle.FieldByName('alt').AsString := ADatensatz.AlteKennung;
  end;
  AQuelle.FieldByName('inh').AsString := ADatensatz.Inhalt;
  AQuelle.Post;
end;

end.
