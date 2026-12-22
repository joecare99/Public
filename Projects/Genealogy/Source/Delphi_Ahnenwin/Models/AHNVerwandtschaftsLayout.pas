unit AHNVerwandtschaftsLayout;

interface

type
  TChartRow = array[0..101] of Integer;
  TChartRows = array[0..9999] of TChartRow;

procedure OrdneHorizontaleVorfahren(var ARaster: TChartRows);
procedure OrdneNachfahren(var ARaster: TChartRows; AAnzahl: Integer;
  Vertikal: Boolean);

implementation

uses Math;

type
  TLayoutZeile = record
    ErsterPartner, LetzterPartner, NaechsterPartner: Integer;
    ErstesKind, LetztesKind, NaechstesKind, Gruppe: Integer;
    Breite, Gruppenbreite, Beginn, Offset, Position: Integer;
    Aktiv, Partnerzeile, Platzhalter: Boolean;
  end;

function LayoutKinderbreite(const ADaten: array of TLayoutZeile;
  AGruppe: Integer): Integer;
var
  k: Integer;
begin
  Result := 0;
  k := ADaten[AGruppe].ErstesKind;
  while k > 0 do
  begin
    Inc(Result, ADaten[k].Breite);
    k := ADaten[k].NaechstesKind;
  end;
end;

function LayoutLetzteKindposition(const ADaten: array of TLayoutZeile;
  AGruppe, ABeginn: Integer): Integer;
var
  k, position: Integer;
begin
  Result := ABeginn;
  position := ABeginn;
  k := ADaten[AGruppe].ErstesKind;
  while k > 0 do
  begin
    Result := Max(Result, position + ADaten[k].Offset);
    Inc(position, ADaten[k].Breite);
    k := ADaten[k].NaechstesKind;
  end;
end;

procedure LayoutPlatziereKinder(var ADaten: array of TLayoutZeile;
  AGruppe, ABeginn: Integer);
var
  k, position: Integer;
begin
  position := ABeginn;
  k := ADaten[AGruppe].ErstesKind;
  while k > 0 do
  begin
    ADaten[k].Beginn := position;
    Inc(position, ADaten[k].Breite);
    k := ADaten[k].NaechstesKind;
  end;
end;

procedure LayoutGrundgruppe(var ADaten: array of TLayoutZeile;
  AGruppe: Integer);
begin
  ADaten[AGruppe].Gruppenbreite := LayoutKinderbreite(ADaten, AGruppe);
  ADaten[AGruppe].Offset := 0;
  if ADaten[AGruppe].Gruppenbreite > 0 then
    ADaten[AGruppe].Offset := LayoutLetzteKindposition(ADaten, AGruppe, 0);
  ADaten[AGruppe].Breite := Max(ADaten[AGruppe].Gruppenbreite,
    ADaten[AGruppe].Offset + 1);
end;

procedure BerechneFamilienlayout(var ADaten: array of TLayoutZeile);
var
  i, partner, breite, cursor, frei, letzteKindPosition,
    letzterKindPartner, grenze, vorher, erstesKind, zweitesKind: Integer;
begin
  for i := High(ADaten) downto 1 do
    if ADaten[i].Aktiv and not ADaten[i].Partnerzeile then
    begin
      LayoutGrundgruppe(ADaten, i);
      cursor := ADaten[i].Gruppenbreite;
      breite := ADaten[i].Offset;
      grenze := -1;
      letzterKindPartner := 0;
      partner := ADaten[i].ErsterPartner;
      while partner > 0 do
      begin
        ADaten[partner].Gruppenbreite := LayoutKinderbreite(ADaten, partner);
        if ADaten[partner].Gruppenbreite > 0 then
          letzterKindPartner := partner;
        partner := ADaten[partner].NaechsterPartner;
      end;
      partner := ADaten[i].ErsterPartner;
      while partner > 0 do
      begin
        if (grenze >= 0) and (ADaten[partner].Gruppenbreite > 0) then
          cursor := Max(cursor, grenze + 1);
        ADaten[partner].Beginn := cursor;
        letzteKindPosition := LayoutLetzteKindposition(ADaten, partner, cursor);
        Inc(cursor, ADaten[partner].Gruppenbreite);
        vorher := breite;
        Inc(breite);
        if (ADaten[partner].Gruppenbreite > 0) and
           (partner <> letzterKindPartner) then
          breite := Max(breite, letzteKindPosition);
        ADaten[partner].Offset := breite;
        if ADaten[partner].Gruppenbreite > 0 then
          grenze := Max(grenze, Max(letzteKindPosition, (vorher + breite) div 2));
        partner := ADaten[partner].NaechsterPartner;
      end;
      ADaten[i].Breite := Max(cursor, breite + 1);
    end;

  frei := 1;
  for i := 1 to High(ADaten) do
    if ADaten[i].Aktiv and not ADaten[i].Partnerzeile and
       (ADaten[i].Gruppe = 0) then
    begin
      ADaten[i].Beginn := frei;
      Inc(frei, ADaten[i].Breite);
    end;
  for i := 1 to High(ADaten) do
    if ADaten[i].Aktiv and not ADaten[i].Partnerzeile and
       (ADaten[i].Beginn > 0) then
    begin
      ADaten[i].Position := ADaten[i].Beginn + ADaten[i].Offset;
      LayoutPlatziereKinder(ADaten, i, ADaten[i].Beginn);
      erstesKind := ADaten[i].ErstesKind;
      if erstesKind > 0 then
      begin
        zweitesKind := ADaten[erstesKind].NaechstesKind;
        if (zweitesKind > 0) and ADaten[erstesKind].Platzhalter and
           not ADaten[zweitesKind].Platzhalter then
          ADaten[erstesKind].Beginn := ADaten[zweitesKind].Beginn +
            ADaten[zweitesKind].Offset - 1
        else if (zweitesKind > 0) and ADaten[zweitesKind].Platzhalter and
                not ADaten[erstesKind].Platzhalter then
          ADaten[zweitesKind].Beginn := ADaten[erstesKind].Beginn +
            ADaten[erstesKind].Offset + 1;
      end;
      partner := ADaten[i].ErsterPartner;
      while partner > 0 do
      begin
        LayoutPlatziereKinder(ADaten, partner,
          ADaten[i].Beginn + ADaten[partner].Beginn);
        ADaten[partner].Position := ADaten[i].Beginn + ADaten[partner].Offset;
        partner := ADaten[partner].NaechsterPartner;
      end;
    end;
end;

procedure OrdneHorizontaleVorfahren(var ARaster: TChartRows);
var
  daten: array of TLayoutZeile;
  letzteZeile, zeile, vater, mutter: Integer;
begin
  letzteZeile := 0;
  while (letzteZeile < 9999) and
    (ARaster[letzteZeile + 1][2] > 0) do
    Inc(letzteZeile);
  if letzteZeile = 0 then Exit;
  SetLength(daten, letzteZeile + 1);
  daten[1].Aktiv := True;
  for zeile := 1 to letzteZeile do
    if daten[zeile].Aktiv and (ARaster[zeile][3] > 0) then
    begin
      vater := zeile * 2;
      mutter := vater + 1;
      if vater <= letzteZeile then
      begin
        daten[zeile].ErstesKind := vater;
        daten[vater].Aktiv := True;
        daten[vater].Gruppe := zeile;
        daten[vater].Platzhalter := ARaster[vater][3] = 0;
        if (mutter <= letzteZeile) and
          ((ARaster[vater][3] > 0) or
           (ARaster[mutter][3] > 0)) then
        begin
          daten[zeile].ErstesKind := mutter;
          daten[mutter].NaechstesKind := vater;
          daten[mutter].Aktiv := True;
          daten[mutter].Gruppe := zeile;
          daten[mutter].Platzhalter := ARaster[mutter][3] = 0;
        end;
      end;
    end;
  BerechneFamilienlayout(daten);
  for zeile := letzteZeile downto 1 do
  begin
    vater := zeile * 2;
    mutter := vater + 1;
    if (mutter <= letzteZeile) and daten[vater].Aktiv and daten[mutter].Aktiv and
       (ARaster[vater][3] > 0) and (ARaster[mutter][3] > 0) then
    begin
      if (ARaster[vater][7] = 0) and (ARaster[vater][8] = 0) and
         ((ARaster[mutter][7] > 0) or (ARaster[mutter][8] > 0)) then
        daten[vater].Position := daten[mutter].Position + 1
      else if (ARaster[mutter][7] = 0) and (ARaster[mutter][8] = 0) and
              ((ARaster[vater][7] > 0) or (ARaster[vater][8] > 0)) then
        daten[mutter].Position := daten[vater].Position - 1;
    end;
    if (vater <= letzteZeile) and daten[vater].Aktiv then
      daten[zeile].Position := daten[vater].Position;
  end;
  for zeile := 1 to letzteZeile do
  begin
    if daten[zeile].Aktiv and (daten[zeile].Position > 0) then
    begin
      ARaster[zeile][1] := daten[1].Breite + 1 - daten[zeile].Position;
      ARaster[zeile][0] := ARaster[zeile][5] + 2;
    end
    else
    begin
      ARaster[zeile][0] := 0;
      ARaster[zeile][1] := 0;
    end;
  end;
end;

procedure OrdneNachfahren(var ARaster: TChartRows; AAnzahl: Integer;
  Vertikal: Boolean);
var
  daten: array of TLayoutZeile;
  anzahl, i, vater, mutter, gruppe, partner: Integer;

  function Gueltig(AZeile: Integer): Boolean;
  begin
    Result := (AZeile > 0) and (AZeile <= anzahl) and
      (ARaster[AZeile][3] > 0);
  end;

  procedure SetzePosition(AZeile, APosition: Integer);
  begin
    if Vertikal then
    begin
      ARaster[AZeile][0] := APosition;
      ARaster[AZeile][1] := ARaster[AZeile][5];
    end
    else
    begin
      ARaster[AZeile][0] := ARaster[AZeile][5];
      ARaster[AZeile][1] := APosition;
    end;
  end;

begin
  anzahl := Min(AAnzahl - 1, High(ARaster));
  if anzahl < 1 then Exit;
  SetLength(daten, anzahl + 1);
  for i := 1 to anzahl do
  begin
    daten[i].Aktiv := True;
    daten[i].Partnerzeile := ARaster[i][11] > 0;
  end;
  for i := 1 to anzahl do
    if ARaster[i][11] > 0 then
    begin
      partner := ARaster[i][10];
      if Gueltig(partner) and
         (ARaster[partner][5] = ARaster[i][5]) then
      begin
        if daten[partner].ErsterPartner = 0 then
          daten[partner].ErsterPartner := i
        else
          daten[daten[partner].LetzterPartner].NaechsterPartner := i;
        daten[partner].LetzterPartner := i;
      end;
    end;

  for i := 1 to anzahl do
    if ARaster[i][11] = 0 then
    begin
      vater := ARaster[i][7];
      mutter := ARaster[i][8];
      if not Gueltig(vater) or
         (ARaster[vater][5] <> ARaster[i][5] - 1) then vater := 0;
      if not Gueltig(mutter) or
         (ARaster[mutter][5] <> ARaster[i][5] - 1) then mutter := 0;
      gruppe := 0;
      if (vater > 0) and (mutter > 0) then
      begin
        if (ARaster[vater][11] > 0) and
           (ARaster[vater][10] = mutter) then gruppe := vater
        else if (ARaster[mutter][11] > 0) and
                (ARaster[mutter][10] = vater) then gruppe := mutter;
      end;
      if gruppe = 0 then
      begin
        if (vater > 0) and (ARaster[vater][11] = 0) then gruppe := vater
        else if (mutter > 0) and (ARaster[mutter][11] = 0) then gruppe := mutter
        else if vater > 0 then gruppe := vater
        else if mutter > 0 then gruppe := mutter;
      end;
      if gruppe > 0 then
      begin
        daten[i].Gruppe := gruppe;
        if daten[gruppe].ErstesKind = 0 then
          daten[gruppe].ErstesKind := i
        else
          daten[daten[gruppe].LetztesKind].NaechstesKind := i;
        daten[gruppe].LetztesKind := i;
      end;
    end;

  BerechneFamilienlayout(daten);
  for i := 1 to anzahl do
    if daten[i].Position > 0 then
      SetzePosition(i, daten[i].Position);
end;

end.
