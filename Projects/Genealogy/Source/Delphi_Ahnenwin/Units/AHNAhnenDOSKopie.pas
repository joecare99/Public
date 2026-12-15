unit AHNAhnenDOSKopie;

interface

uses DB;

type
  TAhnenDOSFeld = (adCode, adName, adVornamen, adGeschlecht, adReligion,
    adBeruf, adLebensorte, adGebtag, adGebmonat, adGebjahr, adGebort,
    adTauftag, adTaufort, adTaufpat, adHtag1, adHmonat1, adHjahr1,
    adHort1, adTrauz1, adHtag2, adHmonat2, adHjahr2, adHort2, adTrauz2,
    adHtag3, adHmonat3, adHjahr3, adHort3, adTrauz3, adSttag, adStmonat,
    adStjahr, adStort, adStalter, adTodesurs, adBegrtag, adBegrort,
    adQuelle, adSonstiges, adKommentar, adTx);

  TAhnenDOSDatensatz = record
    Nummer: Integer;
    Texte: array[TAhnenDOSFeld] of AnsiString;
  end;

procedure LeseAhnenDOSDatensatz(AQuelle: TDataSet;
  out ADatensatz: TAhnenDOSDatensatz);
procedure VerarbeiteAhnenDOSDatensatz(var ADatensatz: TAhnenDOSDatensatz);
procedure SchreibeAhnenDOSDatensatz(AZiel: TDataSet;
  const ADatensatz: TAhnenDOSDatensatz);
procedure KopiereAhnenDOSDatensatz(AQuelle, AZiel: TDataSet);

implementation

uses Windows, SysUtils;

const
  Feldnamen: array[TAhnenDOSFeld] of string = (
    'code', 'name', 'vornamen', 'geschlecht', 'religion', 'beruf',
    'lebensorte', 'gebtag', 'gebmonat', 'gebjahr', 'gebort', 'tauftag',
    'taufort', 'taufpat', 'htag1', 'hmonat1', 'hjahr1', 'hort1', 'trauz1',
    'htag2', 'hmonat2', 'hjahr2', 'hort2', 'trauz2', 'htag3', 'hmonat3',
    'hjahr3', 'hort3', 'trauz3', 'sttag', 'stmonat', 'stjahr', 'stort',
    'stalter', 'todesurs', 'begrtag', 'begrort', 'quelle', 'sonstiges',
    'kommentar', 'tx');
  OEMFelder: set of TAhnenDOSFeld = [adName, adVornamen, adBeruf,
    adLebensorte, adGebort, adTaufort, adTaufpat, adHort1, adTrauz1,
    adHort2, adTrauz2, adHort3, adTrauz3, adStort, adTodesurs, adBegrort,
    adQuelle, adSonstiges, adKommentar];

procedure LeseAhnenDOSDatensatz(AQuelle: TDataSet;
  out ADatensatz: TAhnenDOSDatensatz);
var
  Feld: TAhnenDOSFeld;
begin
  ADatensatz.Nummer := AQuelle.FieldByName('num').AsInteger;
  for Feld := Low(TAhnenDOSFeld) to High(TAhnenDOSFeld) do
    ADatensatz.Texte[Feld] := AQuelle.FieldByName(Feldnamen[Feld]).AsString;
end;

procedure VerarbeiteAhnenDOSDatensatz(var ADatensatz: TAhnenDOSDatensatz);
var
  Feld: TAhnenDOSFeld;
  Text: AnsiString;
begin
  for Feld := Low(TAhnenDOSFeld) to High(TAhnenDOSFeld) do
    if Feld in OEMFelder then
    begin
      Text := ADatensatz.Texte[Feld];
      if Trim(Text) = '' then
        ADatensatz.Texte[Feld] := ''
      else
      begin
        UniqueString(Text);
        if OemToCharA(PChar(Text), PChar(Text)) then
          ADatensatz.Texte[Feld] := Text
        else
          ADatensatz.Texte[Feld] := '';
      end;
    end;
end;

procedure SchreibeAhnenDOSDatensatz(AZiel: TDataSet;
  const ADatensatz: TAhnenDOSDatensatz);
var
  Feld: TAhnenDOSFeld;
begin
  AZiel.Append;
  AZiel.FieldByName('num').AsInteger := ADatensatz.Nummer;
  for Feld := Low(TAhnenDOSFeld) to High(TAhnenDOSFeld) do
    AZiel.FieldByName(Feldnamen[Feld]).AsString := ADatensatz.Texte[Feld];
  AZiel.Post;
end;

procedure KopiereAhnenDOSDatensatz(AQuelle, AZiel: TDataSet);
var
  Datensatz: TAhnenDOSDatensatz;
begin
  LeseAhnenDOSDatensatz(AQuelle, Datensatz);
  VerarbeiteAhnenDOSDatensatz(Datensatz);
  SchreibeAhnenDOSDatensatz(AZiel, Datensatz);
end;

end.
