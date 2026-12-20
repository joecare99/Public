unit AHNAdoptionKandidaten;

interface

uses
  Classes, DB, DBClient;

procedure BaueAdoptionKandidaten(APersonen, AEhen: TDataSet;
  AZiel: TClientDataSet; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean);

implementation

uses
  SysUtils;

type
  TPerson = record
    Nummer, Vater, Mutter: Integer;
    Name, Vornamen, Gebjahr, Stjahr: string;
  end;
  TPersonen = array of TPerson;

function NamenGleich(const AText: string; const APerson: TPerson): Boolean;
var
  N, V: string;
begin
  N := Trim(APerson.Name);
  V := Trim(APerson.Vornamen);
  Result := (N <> '') and (V <> '') and
    (SameText(Trim(AText), V + ' ' + N) or
     SameText(Trim(AText), N + ' ' + V) or
     SameText(Trim(AText), N + ', ' + V));
end;

function PatenTextEnthaelt(const AText: string; const APerson: TPerson): Boolean;
var
  I, Start: Integer;
begin
  Result := NamenGleich(AText, APerson);
  if Result then Exit;
  Start := 1;
  for I := 1 to Length(AText) + 1 do
    if (I > Length(AText)) or (AText[I] in [',', ';']) then
    begin
      if NamenGleich(Copy(AText, Start, I - Start), APerson) then
      begin
        Result := True;
        Exit;
      end;
      Start := I + 1;
    end;
end;

function EindeutigerPate(const AText: string; const APerson: TPerson;
  const APersonen: TPersonen): Boolean;
var
  I, Treffer: Integer;
begin
  Result := False;
  if not PatenTextEnthaelt(AText, APerson) then Exit;
  Treffer := 0;
  for I := 0 to High(APersonen) do
    if (SameText(Trim(APersonen[I].Name), Trim(APerson.Name))) and
       (SameText(Trim(APersonen[I].Vornamen), Trim(APerson.Vornamen))) then
      Inc(Treffer);
  Result := Treffer = 1;
end;

function GemeinsamesElternteil(const A, B: TPerson): Boolean;
begin
  Result := ((A.Vater > 0) and ((A.Vater = B.Vater) or (A.Vater = B.Mutter))) or
    ((A.Mutter > 0) and ((A.Mutter = B.Vater) or (A.Mutter = B.Mutter)));
end;

function EindeutigesJahr(const AText: string; out AJahr: Integer): Boolean;
var
  I: Integer;
  S: string;
begin
  S := Trim(AText);
  Result := False;
  if (Length(S) = 0) or (Length(S) > 4) then Exit;
  for I := 1 to Length(S) do
    if not (S[I] in ['0'..'9']) then Exit;
  Result := TryStrToInt(S, AJahr) and (AJahr > 0);
end;

function LebteImAdoptionszeitraum(const APerson: TPerson;
  AKindGebjahr: Integer): Boolean;
var
  Gebjahr, Stjahr: Integer;
  HatGebjahr, HatStjahr: Boolean;
begin
  Result := True;
  if AKindGebjahr = 0 then Exit;
  HatGebjahr := EindeutigesJahr(APerson.Gebjahr, Gebjahr);
  HatStjahr := EindeutigesJahr(APerson.Stjahr, Stjahr);
  if HatGebjahr and HatStjahr and (Stjahr < Gebjahr) then Exit;
  if HatGebjahr and (Gebjahr > AKindGebjahr + 30) then Result := False;
  if HatStjahr and (Stjahr < AKindGebjahr) then Result := False;
end;

procedure BaueAdoptionKandidaten(APersonen, AEhen: TDataSet;
  AZiel: TClientDataSet; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean);
var
  Personen: TPersonen;
  Partner: TStringList;
  I, Anzahl, Rang, Nr, Gegen, KindGebjahr: Integer;
  Eltern: array[0..1] of TPerson;
  HatEltern: array[0..1] of Boolean;
  Beziehung, Anzeige: string;
begin
  Anzahl := 0;
  KindGebjahr := 0;
  SetLength(Personen, 0);
  FillChar(Eltern, SizeOf(Eltern), 0);
  FillChar(HatEltern, SizeOf(HatEltern), 0);
  APersonen.First;
  while not APersonen.Eof do
  begin
    if Anzahl = Length(Personen) then
      SetLength(Personen, Anzahl + 128);
    with Personen[Anzahl] do
    begin
      Nummer := APersonen.FieldByName('Nummer').AsInteger;
      Vater := APersonen.FieldByName('Vater').AsInteger;
      Mutter := APersonen.FieldByName('Mutter').AsInteger;
      Name := APersonen.FieldByName('Name').AsString;
      Vornamen := APersonen.FieldByName('Vornamen').AsString;
      Gebjahr := APersonen.FieldByName('Gebjahr').AsString;
      Stjahr := APersonen.FieldByName('Stjahr').AsString;
      if Nummer = APerson then
        if not EindeutigesJahr(Gebjahr, KindGebjahr) then
          KindGebjahr := 0;
      if (Nummer > 0) and (Nummer = AVater) then
      begin
        Eltern[0] := Personen[Anzahl];
        HatEltern[0] := True;
      end;
      if (Nummer > 0) and (Nummer = AMutter) then
      begin
        Eltern[1] := Personen[Anzahl];
        HatEltern[1] := True;
      end;
    end;
    Inc(Anzahl);
    APersonen.Next;
  end;
  SetLength(Personen, Anzahl);

  Partner := TStringList.Create;
  try
    Partner.Sorted := True;
    Partner.Duplicates := dupIgnore;
    AEhen.First;
    while not AEhen.Eof do
    begin
      Nr := AEhen.FieldByName('Nummer').AsInteger;
      Gegen := AEhen.FieldByName('Epnum').AsInteger;
      if (Nr > 0) and ((Nr = AVater) or (Nr = AMutter)) and (Gegen > 0) then
        Partner.Add(IntToStr(Gegen));
      if (Gegen > 0) and ((Gegen = AVater) or (Gegen = AMutter)) and (Nr > 0) then
        Partner.Add(IntToStr(Nr));
      AEhen.Next;
    end;

    AZiel.Close;
    AZiel.FieldDefs.Clear;
    AZiel.FieldDefs.Add('Nummer', ftInteger);
    AZiel.FieldDefs.Add('Person', ftString, 120);
    AZiel.FieldDefs.Add('Beziehung', ftString, 20);
    AZiel.FieldDefs.Add('Rang', ftInteger);
    AZiel.FieldDefs.Add('Reihenfolge', ftInteger);
    AZiel.CreateDataSet;
    for I := 0 to High(Personen) do
      if (Personen[I].Nummer > 0) and (Personen[I].Nummer <> APerson) and
         (not AZeitfilter or LebteImAdoptionszeitraum(Personen[I], KindGebjahr)) then
      begin
        Rang := 2;
        Beziehung := '';
        if Partner.IndexOf(IntToStr(Personen[I].Nummer)) >= 0 then
        begin
          Rang := 0;
          Beziehung := 'Ehe/Partner';
        end
        else if (Personen[I].Nummer <> AVater) and
          (Personen[I].Nummer <> AMutter) and
          ((HatEltern[0] and GemeinsamesElternteil(Personen[I], Eltern[0])) or
           (HatEltern[1] and GemeinsamesElternteil(Personen[I], Eltern[1]))) then
        begin
          Rang := 1;
          Beziehung := 'Onkel/Tante';
        end
        else if EindeutigerPate(APaten, Personen[I], Personen) then
        begin
          Rang := 1;
          Beziehung := 'Pate (Name)';
        end;
        Anzeige := Trim(Personen[I].Name + ' ' + Personen[I].Vornamen) +
          ' * ' + Personen[I].Gebjahr + ', + ' + Personen[I].Stjahr;
        AZiel.Append;
        AZiel.FieldByName('Nummer').AsInteger := Personen[I].Nummer;
        AZiel.FieldByName('Person').AsString := Anzeige;
        AZiel.FieldByName('Beziehung').AsString := Beziehung;
        AZiel.FieldByName('Rang').AsInteger := Rang;
        AZiel.FieldByName('Reihenfolge').AsInteger := I;
        AZiel.Post;
      end;
    AZiel.IndexFieldNames := 'Rang;Reihenfolge';
    AZiel.First;
  finally
    Partner.Free;
  end;
end;

end.
