unit AHNVerwandtschaftsLinien;

interface

uses AHNVerwandtschaftsLayout;

type
  TGrafikLinie = procedure(X1, Y1, X2, Y2: Integer) of object;

procedure ErzeugeNachfahrenLinien(const ARaster: TChartRows; AAnzahl,
  ABoxBreite, ABoxHoehe, AAbstandX, AAbstandY: Integer;
  Vertikal: Boolean; ALinie: TGrafikLinie);
procedure ErzeugeVorfahrenLinien(const ARaster: TChartRows; const APersonen: TChartPersons; AGenerationen,
  ABoxBreite, ABoxHoehe, AEinzug, AAbstandX, AAbstandY: Integer;
  ASkala: Extended; AVertikal, AVorschau: Boolean; ALinie: TGrafikLinie);

implementation

uses Math;

procedure ErzeugeVorfahrenLinien(const ARaster: TChartRows; const APersonen: TChartPersons; AGenerationen,
  ABoxBreite, ABoxHoehe, AEinzug, AAbstandX, AAbstandY: Integer;
  ASkala: Extended; AVertikal, AVorschau: Boolean; ALinie: TGrafikLinie);
var
  Zeile, Eltern, Seite, X1, X2, XMitte, Y1, Y2: Integer;
begin
  Zeile := 1;
  if AVertikal then
    while ARaster[Zeile][2] > 0 do
    begin
      if ARaster[Zeile][3] > 0 then
      begin
        X1 := Round((ARaster[Zeile][0] + ABoxBreite / 2) * ASkala);
        if (ARaster[Zeile][5] < AGenerationen) and
          ((ARaster[Zeile][7] > 0) or (ARaster[Zeile][8] > 0)) then
          ALinie(X1, Round(ARaster[Zeile][1] * ASkala), X1,
            Round((ARaster[Zeile][1] - AAbstandY / 2) * ASkala));
        if (Zeile > 1) and (APersonen[Zeile].Geschlecht = 'W') then
          ALinie(X1, Round((ARaster[Zeile][1] + ABoxHoehe) * ASkala) +
            AEinzug - 1, X1,
            Round((ARaster[Zeile][1] + ABoxHoehe + AAbstandY / 2) *
            ASkala) + AEinzug);
      end;
      Inc(Zeile);
    end;
  Zeile := 1;
  while ARaster[Zeile][2] > 0 do
  begin
    for Seite := 7 to 8 do
    begin
      Eltern := ARaster[Zeile][Seite];
      if (ARaster[Zeile][5] >= AGenerationen) or (Eltern <= 0) then Continue;
      if AVertikal then
      begin
        X1 := Round((ARaster[Zeile][0] + ABoxBreite / 2) * ASkala);
        Y1 := Round((ARaster[Zeile][1] - AAbstandY / 2) * ASkala);
        X2 := Round((ARaster[Eltern][0] + ABoxBreite / 2) * ASkala);
        Y2 := Round((ARaster[Eltern][1] + ABoxHoehe +
          AAbstandY / 2 + AEinzug) * ASkala);
        ALinie(X1, Y1, X2, Y2);
        Y1 := Round((ARaster[Eltern][1] + ABoxHoehe) * ASkala - 1 +
          AEinzug * ASkala);
        if (Seite = 8) and not AVorschau then Inc(Y1);
        ALinie(X2, Y2, X2, Y1);
      end
      else
      begin
        X1 := Round((ARaster[Zeile][0] + ABoxBreite) * ASkala);
        XMitte := Round((ARaster[Zeile][0] + ABoxBreite +
          AAbstandX / 2) * ASkala);
        X2 := Round(ARaster[Eltern][0] * ASkala);
        Y1 := Round(ASkala * (ARaster[Zeile][1] +
          (AEinzug * ASkala + ABoxHoehe) / 2));
        Y2 := Round(ASkala * (ARaster[Eltern][1] +
          (AEinzug * ASkala + ABoxHoehe) / 2));
        ALinie(X1, Y1, XMitte, Y1);
        ALinie(XMitte, Y1, XMitte, Y2);
        ALinie(XMitte, Y2, X2, Y2);
      end;
    end;
    Inc(Zeile);
  end;
end;

procedure ErzeugeNachfahrenLinien(const ARaster: TChartRows; AAnzahl,
  ABoxBreite, ABoxHoehe, AAbstandX, AAbstandY: Integer;
  Vertikal: Boolean; ALinie: TGrafikLinie);
var
  zeile, vater, mutter, partner, haupt: Integer;
  anzahlPartner, rangPartner, vorgaenger, letzterPartner: array of Integer;

  function Gueltig(AZeile: Integer): Boolean;
  begin
    Result := (AZeile > 0) and (AZeile < AAnzahl) and
      (ARaster[AZeile][3] > 0);
  end;

  function VorherigerPartner(APartner: Integer): Integer;
  begin
    Result := vorgaenger[APartner];
  end;

  function Partnerspur(APartner: Integer): Integer;
  var
    haupt, abstand: Integer;
  begin
    haupt := ARaster[APartner][10];
    { Earlier branches leave on the outside of later partnership lines. }
    if Vertikal then
    begin
      abstand := Min((anzahlPartner[haupt] - rangPartner[APartner] - 1) * 4,
        Max(0, ABoxHoehe div 2 - 4));
      Result := ARaster[APartner][1] + ABoxHoehe div 2 + abstand;
    end
    else
    begin
      abstand := Min((anzahlPartner[haupt] - rangPartner[APartner] - 1) * 4,
        Max(0, ABoxBreite div 2 - 4));
      Result := ARaster[APartner][0] + ABoxBreite div 2 + abstand;
    end;
  end;

  procedure Paarlinie(AHaupt, APartner: Integer);
  var
    vorher, aktuell, spur: Integer;
  begin
    spur := Partnerspur(APartner);
    aktuell := APartner;
    while aktuell <> AHaupt do
    begin
      vorher := VorherigerPartner(aktuell);
      if not Gueltig(vorher) or (vorher >= aktuell) then Break;
      if Vertikal then
        ALinie(ARaster[vorher][0] + ABoxBreite, spur,
          ARaster[aktuell][0], spur)
      else
        ALinie(spur, ARaster[vorher][1] + ABoxHoehe,
          spur, ARaster[aktuell][1]);
      aktuell := vorher;
    end;
  end;

  procedure Kindlinie(AElter, AKind, APaar: Integer);
  var
    x1, y1, x2, y2, achse: Integer;
  begin
    if Vertikal then
    begin
      if APaar > 0 then
      begin
        x1 := (ARaster[VorherigerPartner(APaar)][0] +
          ABoxBreite + ARaster[APaar][0]) div 2;
        y1 := Partnerspur(APaar);
      end
      else
      begin
        x1 := ARaster[AElter][0] + ABoxBreite div 2;
        y1 := ARaster[AElter][1] + ABoxHoehe;
      end;
      x2 := ARaster[AKind][0] + ABoxBreite div 2;
      y2 := ARaster[AKind][1];
      achse := (ARaster[AKind][1] -
        AAbstandY div 2);
      ALinie(x1, y1, x1, achse);
      ALinie(x1, achse, x2, achse);
      ALinie(x2, achse, x2, y2);
    end
    else
    begin
      if APaar > 0 then
      begin
        x1 := Partnerspur(APaar);
        y1 := (ARaster[VorherigerPartner(APaar)][1] +
          ABoxHoehe + ARaster[APaar][1]) div 2;
      end
      else
      begin
        x1 := ARaster[AElter][0] + ABoxBreite;
        y1 := ARaster[AElter][1] + ABoxHoehe div 2;
      end;
      x2 := ARaster[AKind][0];
      y2 := ARaster[AKind][1] + ABoxHoehe div 2;
      achse := ARaster[AKind][0] - AAbstandX div 2;
      ALinie(x1, y1, achse, y1);
      ALinie(achse, y1, achse, y2);
      ALinie(achse, y2, x2, y2);
    end;
  end;

begin
  anzahlPartner := nil;
  rangPartner := nil;
  vorgaenger := nil;
  letzterPartner := nil;
  SetLength(anzahlPartner, AAnzahl);
  SetLength(rangPartner, AAnzahl);
  SetLength(vorgaenger, AAnzahl);
  SetLength(letzterPartner, AAnzahl);
  for zeile := 1 to AAnzahl - 1 do
  begin
    haupt := ARaster[zeile][10];
    if (ARaster[zeile][11] > 0) and Gueltig(haupt) and
       (ARaster[haupt][5] = ARaster[zeile][5]) then
    begin
      vorgaenger[zeile] := letzterPartner[haupt];
      if vorgaenger[zeile] = 0 then vorgaenger[zeile] := haupt;
      rangPartner[zeile] := anzahlPartner[haupt];
      Inc(anzahlPartner[haupt]);
      letzterPartner[haupt] := zeile;
    end;
  end;
  for zeile := 1 to AAnzahl - 1 do
  begin
    haupt := ARaster[zeile][10];
    if (ARaster[zeile][11] > 0) and Gueltig(haupt) and
       (ARaster[haupt][5] = ARaster[zeile][5]) then
      Paarlinie(haupt, zeile);
  end;
  for zeile := 1 to AAnzahl - 1 do
  begin
    vater := ARaster[zeile][7];
    mutter := ARaster[zeile][8];
    if not Gueltig(vater) then vater := 0;
    if not Gueltig(mutter) then mutter := 0;
    partner := 0;
    if (vater > 0) and (mutter > 0) then
    begin
      if (ARaster[vater][11] > 0) and
         (ARaster[vater][10] = mutter) then
        partner := vater
      else if (ARaster[mutter][11] > 0) and
              (ARaster[mutter][10] = vater) then
        partner := mutter;
    end;
    if partner > 0 then
      Kindlinie(0, zeile, partner)
    else
    begin
      if vater > 0 then Kindlinie(vater, zeile, 0);
      if (mutter > 0) and (mutter <> vater) then Kindlinie(mutter, zeile, 0);
    end;
  end;
end;

end.
