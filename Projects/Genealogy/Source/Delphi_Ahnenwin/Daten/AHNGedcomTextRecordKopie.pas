unit AHNGedcomTextRecordKopie;

interface

uses DBTables;

type
  TAhnenGedcomTextDatensatzArt = (gtdaRepository, gtdaNotiz);

  TAhnenGedcomTextDatensatz = record
    Art: TAhnenGedcomTextDatensatzArt;
    Nummer: Integer;
    AlteKennung, Inhalt, Volltext: AnsiString;
  end;

procedure SchreibeAhnenGedcomTextDatensatz(AZiel: TTable;
  const ADatensatz: TAhnenGedcomTextDatensatz);

implementation

procedure SchreibeAhnenGedcomTextDatensatz(AZiel: TTable;
  const ADatensatz: TAhnenGedcomTextDatensatz);
begin
  AZiel.Append;
  AZiel.FieldByName('Nr').AsInteger := ADatensatz.Nummer;
  AZiel.FieldByName('Alt').AsString := ADatensatz.AlteKennung;
  AZiel.FieldByName('Inh').AsString := ADatensatz.Inhalt;
  if ADatensatz.Art = gtdaNotiz then
    AZiel.FieldByName('Inh2').AsString := ADatensatz.Volltext;
  AZiel.Post;
end;

end.
