unit AHNAdoptionDatenzugriff;

interface

uses DB, DBClient, AHNAdoptionVertrag;

procedure BaueAdoptionKandidaten(APersonen, AEhen: TDataSet;
  AZiel: TClientDataSet; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean;
  ABerechnen: TAdoptionKandidatenBerechnen);

implementation

uses SysUtils, AHNAdoptionUIStrings;

procedure BaueAdoptionKandidaten(APersonen, AEhen: TDataSet;
  AZiel: TClientDataSet; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean;
  ABerechnen: TAdoptionKandidatenBerechnen);
var
  Personen: TAdoptionsPersonen;
  Ehen: TAdoptionsEhen;
  Kandidaten: TAdoptionsKandidaten;
  Anzahl, I, Nr, Gegen: Integer;
  Beziehung, Anzeige: string;
  Nummer, Vater, Mutter, Name, Vornamen, Gebjahr, Stjahr: TField;
  EheNummer, EhePartner: TField;
  ZielNummer, ZielPerson, ZielBeziehung, ZielRang, ZielReihenfolge: TField;
begin
  Nummer := nil;
  Vater := nil;
  Mutter := nil;
  Name := nil;
  Vornamen := nil;
  Gebjahr := nil;
  Stjahr := nil;
  EheNummer := nil;
  EhePartner := nil;
  ZielNummer := nil;
  ZielPerson := nil;
  ZielBeziehung := nil;
  ZielRang := nil;
  ZielReihenfolge := nil;
  Anzahl := 0;
  APersonen.First;
  while not APersonen.Eof do
  begin
    if Anzahl = 0 then
    begin
      Nummer := APersonen.FieldByName('Nummer');
      Vater := APersonen.FieldByName('Vater');
      Mutter := APersonen.FieldByName('Mutter');
      Name := APersonen.FieldByName('Name');
      Vornamen := APersonen.FieldByName('Vornamen');
      Gebjahr := APersonen.FieldByName('Gebjahr');
      Stjahr := APersonen.FieldByName('Stjahr');
    end;
    if Anzahl = Length(Personen) then
      SetLength(Personen, Anzahl + 128);
    Personen[Anzahl].Nummer := Nummer.AsInteger;
    Personen[Anzahl].Vater := Vater.AsInteger;
    Personen[Anzahl].Mutter := Mutter.AsInteger;
    Personen[Anzahl].Name := Name.AsString;
    Personen[Anzahl].Vornamen := Vornamen.AsString;
    Personen[Anzahl].Gebjahr := Gebjahr.AsString;
    Personen[Anzahl].Stjahr := Stjahr.AsString;
    Inc(Anzahl);
    APersonen.Next;
  end;
  SetLength(Personen, Anzahl);

  Anzahl := 0;
  AEhen.First;
  while not AEhen.Eof do
  begin
    if EheNummer = nil then
    begin
      EheNummer := AEhen.FieldByName('Nummer');
      EhePartner := AEhen.FieldByName('Epnum');
    end;
    Nr := EheNummer.AsInteger;
    Gegen := EhePartner.AsInteger;
    if ((AVater > 0) and ((Nr = AVater) or (Gegen = AVater))) or
       ((AMutter > 0) and ((Nr = AMutter) or (Gegen = AMutter))) then
    begin
      if Anzahl = Length(Ehen) then
        SetLength(Ehen, Anzahl + 128);
      Ehen[Anzahl].Nummer := Nr;
      Ehen[Anzahl].Partner := Gegen;
      Inc(Anzahl);
    end;
    AEhen.Next;
  end;
  SetLength(Ehen, Anzahl);

  AZiel.Close;
  AZiel.FieldDefs.Clear;
  AZiel.FieldDefs.Add('Nummer', ftInteger);
  AZiel.FieldDefs.Add('Person', ftString, 120);
  AZiel.FieldDefs.Add('Beziehung', ftString, 20);
  AZiel.FieldDefs.Add('Rang', ftInteger);
  AZiel.FieldDefs.Add('Reihenfolge', ftInteger);
  AZiel.CreateDataSet;
  Kandidaten := ABerechnen(Personen, Ehen, APerson, AVater, AMutter,
    APaten, AZeitfilter);
  if Length(Kandidaten) > 0 then
  begin
    ZielNummer := AZiel.FieldByName('Nummer');
    ZielPerson := AZiel.FieldByName('Person');
    ZielBeziehung := AZiel.FieldByName('Beziehung');
    ZielRang := AZiel.FieldByName('Rang');
    ZielReihenfolge := AZiel.FieldByName('Reihenfolge');
  end;
  for I := 0 to High(Kandidaten) do
  begin
    case Kandidaten[I].Beziehung of
      abPartner: Beziehung := AdoptionPartner;
      abElterngeschwister: Beziehung := AdoptionElterngeschwister;
      abPate: Beziehung := AdoptionPate;
    else
      Beziehung := '';
    end;
    Anzeige := Trim(Kandidaten[I].Person.Name + ' ' +
      Kandidaten[I].Person.Vornamen) + AdoptionGeburtszeichen +
      Kandidaten[I].Person.Gebjahr + AdoptionSterbezeichen +
      Kandidaten[I].Person.Stjahr;
    AZiel.Append;
    ZielNummer.AsInteger := Kandidaten[I].Person.Nummer;
    ZielPerson.AsString := Anzeige;
    ZielBeziehung.AsString := Beziehung;
    ZielRang.AsInteger := Kandidaten[I].Rang;
    ZielReihenfolge.AsInteger := Kandidaten[I].Reihenfolge;
    AZiel.Post;
  end;
  AZiel.IndexFieldNames := 'Rang;Reihenfolge';
  AZiel.First;
end;

end.
