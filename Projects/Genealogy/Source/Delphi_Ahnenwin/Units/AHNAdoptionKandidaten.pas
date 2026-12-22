unit AHNAdoptionKandidaten;

interface

uses AHNAdoptionVertrag;

function BerechneAdoptionKandidaten(const APersonen: TAdoptionsPersonen;
  const AEhen: TAdoptionsEhen; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean): TAdoptionsKandidaten;

implementation

uses
  SysUtils, Classes;

type
  TPerson = TAdoptionsPerson;
  TPersonen = TAdoptionsPersonen;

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

function BerechneAdoptionKandidaten(const APersonen: TAdoptionsPersonen;
  const AEhen: TAdoptionsEhen; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean): TAdoptionsKandidaten;
var
  Partner: TStringList;
  I, Anzahl, Rang, Nr, Gegen, KindGebjahr: Integer;
  Eltern: array[0..1] of TPerson;
  HatEltern: array[0..1] of Boolean;
  Beziehung: TAdoptionsBeziehung;
begin
  Anzahl := 0;
  SetLength(Result, 0);
  KindGebjahr := 0;
  FillChar(Eltern, SizeOf(Eltern), 0);
  FillChar(HatEltern, SizeOf(HatEltern), 0);
  for I := 0 to High(APersonen) do
  begin
    with APersonen[I] do
    begin
      if Nummer = APerson then
        if not EindeutigesJahr(Gebjahr, KindGebjahr) then
          KindGebjahr := 0;
      if (Nummer > 0) and (Nummer = AVater) then
      begin
        Eltern[0] := APersonen[I];
        HatEltern[0] := True;
      end;
      if (Nummer > 0) and (Nummer = AMutter) then
      begin
        Eltern[1] := APersonen[I];
        HatEltern[1] := True;
      end;
    end;
  end;

  Partner := TStringList.Create;
  try
    Partner.Sorted := True;
    Partner.Duplicates := dupIgnore;
    for I := 0 to High(AEhen) do
    begin
      Nr := AEhen[I].Nummer;
      Gegen := AEhen[I].Partner;
      if (Nr > 0) and ((Nr = AVater) or (Nr = AMutter)) and (Gegen > 0) then
        Partner.Add(IntToStr(Gegen));
      if (Gegen > 0) and ((Gegen = AVater) or (Gegen = AMutter)) and (Nr > 0) then
        Partner.Add(IntToStr(Nr));
    end;

    for I := 0 to High(APersonen) do
      if (APersonen[I].Nummer > 0) and (APersonen[I].Nummer <> APerson) and
         (not AZeitfilter or LebteImAdoptionszeitraum(APersonen[I], KindGebjahr)) then
      begin
        Rang := 2;
        Beziehung := abKeine;
        if Partner.IndexOf(IntToStr(APersonen[I].Nummer)) >= 0 then
        begin
          Rang := 0;
          Beziehung := abPartner;
        end
        else if (APersonen[I].Nummer <> AVater) and
          (APersonen[I].Nummer <> AMutter) and
          ((HatEltern[0] and GemeinsamesElternteil(APersonen[I], Eltern[0])) or
           (HatEltern[1] and GemeinsamesElternteil(APersonen[I], Eltern[1]))) then
        begin
          Rang := 1;
          Beziehung := abElterngeschwister;
        end
        else if EindeutigerPate(APaten, APersonen[I], APersonen) then
        begin
          Rang := 1;
          Beziehung := abPate;
        end;
        if Anzahl = Length(Result) then
          SetLength(Result, Anzahl + 128);
        Result[Anzahl].Person := APersonen[I];
        Result[Anzahl].Beziehung := Beziehung;
        Result[Anzahl].Rang := Rang;
        Result[Anzahl].Reihenfolge := I;
        Inc(Anzahl);
      end;
    SetLength(Result, Anzahl);
  finally
    Partner.Free;
  end;
end;

end.
