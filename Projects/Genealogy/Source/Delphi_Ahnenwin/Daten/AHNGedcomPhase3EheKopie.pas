unit AHNGedcomPhase3EheKopie;

interface

uses DB;

type
  TAhnenGedcomPhase3Familie = record
    Ehemann, Ehefrau: Integer;
    Verbindung: AnsiString;
    ReliTag, ReliMonat, ReliJahr, ReliOrt, ReliQuelle: AnsiString;
    ZivilTag, ZivilMonat, ZivilJahr, ZivilOrt, ZivilQuelle: AnsiString;
    ZivilZeugen: AnsiString;
    ScheidungTag, ScheidungMonat, ScheidungJahr: AnsiString;
    ScheidungOrt, ScheidungQuelle, Trauzeugen: AnsiString;
    Kommentar: AnsiString;
  end;

procedure SchreibeAhnenGedcomPhase3Ehepaar(AEhen, Personen: TDataSet;
  const AFamilie: TAhnenGedcomPhase3Familie);

implementation

uses SysUtils, AHNDatenmodul;

procedure SchreibePersonenkommentar(Personen: TDataSet; ANummer: Integer;
  const AKommentar: AnsiString);
begin
  TDataModule2.DataSetFindKey(Personen, [ANummer]);
  Personen.Edit;
  if Trim(AKommentar) <> '' then
    Personen.FieldByName('Kommentar').AsString :=
      Personen.FieldByName('Kommentar').AsString + AKommentar + #13#10;
  try
    Personen.Post;
  except
  end;
  Personen.Edit;
end;

procedure SchreibeAhnenGedcomPhase3Ehe(AEhen, Personen: TDataSet;
  ANummer, APartner: Integer; const AFamilie: TAhnenGedcomPhase3Familie);
begin
  AEhen.Append;
  AEhen.FieldByName('Nummer').AsInteger := ANummer;
  if APartner > 0 then
    AEhen.FieldByName('Epnum').AsInteger := APartner
  else
    AEhen.FieldByName('Epnum').AsInteger := 0;
  if APartner > 0 then
  begin
    AEhen.Edit;
    AEhen.FieldByName('Verbind').AsString := AFamilie.Verbindung;
    AEhen.FieldByName('Htag').AsString := AFamilie.ReliTag;
    AEhen.FieldByName('Hmonat').AsString := AFamilie.ReliMonat;
    AEhen.FieldByName('Hjahr').AsString := AFamilie.ReliJahr;
    AEhen.FieldByName('Hort').AsString := AFamilie.ReliOrt;
    AEhen.FieldByName('Hqu').AsString := AFamilie.ReliQuelle;
    AEhen.FieldByName('Satag').AsString := AFamilie.ZivilTag;
    AEhen.FieldByName('Samonat').AsString := AFamilie.ZivilMonat;
    AEhen.FieldByName('Sajahr').AsString := AFamilie.ZivilJahr;
    AEhen.FieldByName('Saort').AsString := AFamilie.ZivilOrt;
    AEhen.FieldByName('Saqu').AsString := AFamilie.ZivilQuelle;
    AEhen.FieldByName('Satrauz').AsString := AFamilie.ZivilZeugen;
    AEhen.FieldByName('Schtag').AsString := AFamilie.ScheidungTag;
    AEhen.FieldByName('Schmonat').AsString := AFamilie.ScheidungMonat;
    AEhen.FieldByName('Schjahr').AsString := AFamilie.ScheidungJahr;
    AEhen.FieldByName('Schort').AsString := AFamilie.ScheidungOrt;
    AEhen.FieldByName('Schqu').AsString := AFamilie.ScheidungQuelle;
    AEhen.FieldByName('Trauz').AsString := AFamilie.Trauzeugen;
    SchreibePersonenkommentar(Personen, ANummer, AFamilie.Kommentar);
    if AEhen.FieldByName('Hjahr').AsString <> '' then
    begin
      AEhen.FieldByName('Indj').AsString := AEhen.FieldByName('Hjahr').AsString;
      AEhen.FieldByName('Indm').AsString := AEhen.FieldByName('Hmonat').AsString;
    end
    else
    begin
      AEhen.FieldByName('Indj').AsString := AEhen.FieldByName('Sajahr').AsString;
      AEhen.FieldByName('Indm').AsString := AEhen.FieldByName('Samonat').AsString;
    end;
  end;
  AEhen.Post;
end;

procedure SchreibeAhnenGedcomPhase3Ehepaar(AEhen, Personen: TDataSet;
  const AFamilie: TAhnenGedcomPhase3Familie);
begin
  if (AFamilie.Ehemann <= 0) or (AFamilie.Ehefrau <= 0) then Exit;
  SchreibeAhnenGedcomPhase3Ehe(AEhen, Personen, AFamilie.Ehefrau,
    AFamilie.Ehemann, AFamilie);
  SchreibeAhnenGedcomPhase3Ehe(AEhen, Personen, AFamilie.Ehemann,
    AFamilie.Ehefrau, AFamilie);
end;

end.
