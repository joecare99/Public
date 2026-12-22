unit AHNVerwandtschaftsLayout;

interface

type
  TChartRow = array[0..101] of Integer;
  TChartRows = array[0..9999] of TChartRow;

procedure NormalisiereVertikaleVorfahren(var ARaster: TChartRows);
procedure NormalisiereHorizontaleVorfahren(var ARaster: TChartRows);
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

function RasterWert(var ARaster: TChartRows; I: Integer): Integer;
begin
  Result := PInteger(PAnsiChar(@ARaster) + 4 * I)^;
end;

procedure SetzeRasterWert(var ARaster: TChartRows; I, AValue: Integer);
begin
  PInteger(PAnsiChar(@ARaster) + 4 * I)^ := AValue;
end;

procedure GleicheVertikaleVorfahrenAus(var ARaster: TChartRows; AValue: Integer);
var
  generationenAnzahl, durchlaeufe, generation, zeilenIndex, zielSpalte, nachbarWert, differenz: Integer;
begin
  { 0056897C: generationenAnzahl-passed normalizer on the grid-A "hi dword" pair
    (offsets -194/-184/+4 like sub_00568C9C), but comparing with
    jge/jle and running generationenAnzahl full durchlaeufe over the level loop. The
    propagation condition compares the level dword with generation+1. }
  generationenAnzahl := AValue;
  if generationenAnzahl <= 0 then
    exit;
  durchlaeufe := generationenAnzahl;                                   //0056898B-96
  while durchlaeufe > 0 do
  begin
    generation := generationenAnzahl - 1;                                //0056899A-A0
    while generation > 1 do
    begin
      zeilenIndex := Round(Power(2.0, generation - 1));         //005689A7-CA
      while RasterWert(ARaster, 102 * zeilenIndex + 1) = 0 do     //005689CF-DD skipper
        Inc(zeilenIndex);
      repeat                                     //00568AD7-E2
        if RasterWert(ARaster, 102 * zeilenIndex + 5) = generation then  //00568AD8-E2
        begin
          if RasterWert(ARaster, 132 * zeilenIndex + 1) > 0 then  //005689E4-F3
          begin
            nachbarWert := RasterWert(ARaster, 132 * zeilenIndex + 1);    //005689F5-FC
            if nachbarWert < RasterWert(ARaster, 102 * zeilenIndex + 1) then        //00568A03-A6 jge
            begin
              differenz := RasterWert(ARaster, 102 * zeilenIndex + 1) - nachbarWert;    //00568A10-A28
              SetzeRasterWert(ARaster, 132 * zeilenIndex + 1,
                RasterWert(ARaster, 102 * zeilenIndex + 1));              //00568A2C-A3B
              zielSpalte := 2 * zeilenIndex + 1;                        //00568A2C-A30
              while RasterWert(ARaster, 66 * zielSpalte + 5) = generation + 1 do  //00568A5A-69
              begin
                if RasterWert(ARaster, 66 * zielSpalte + 1) > 0 then     //00568A44-4C
                  SetzeRasterWert(ARaster, 66 * zielSpalte + 1,
                    RasterWert(ARaster, 66 * zielSpalte + 1) + differenz);   //00568A4E-52
                Inc(zielSpalte);                                //00568A59
              end;
            end;
          end
          else if RasterWert(ARaster, 132 * zeilenIndex + 103) > 0 then   //00568A6D-72
          begin
            nachbarWert := RasterWert(ARaster, 102 * zeilenIndex + 1);            //00568A74
            if nachbarWert > RasterWert(ARaster, 132 * zeilenIndex + 102) then    //00568A7B-7E jle
            begin
              differenz := nachbarWert - RasterWert(ARaster, 132 * zeilenIndex + 103); //00568A80-95
              SetzeRasterWert(ARaster, 132 * zeilenIndex + 103, nachbarWert);       //00568A99-AAA
              zielSpalte := 2 * zeilenIndex + 2;                        //00568A99-A9D
              while RasterWert(ARaster, 66 * zielSpalte + 5) = generation + 1 do  //00568AC6-D5
              begin
                if RasterWert(ARaster, 66 * zielSpalte + 1) > 0 then     //00568AB0-B8
                  SetzeRasterWert(ARaster, 66 * zielSpalte + 1,
                    RasterWert(ARaster, 66 * zielSpalte + 1) + differenz);   //00568ABA-BE
                Inc(zielSpalte);                                //00568AC5
              end;
            end;
          end;
          Inc(zeilenIndex);                                      //00568AD7
        end
        else
        begin
          Dec(generation);                                      //00568AE8
          Break;                                         //00568AE9-EC / AF2
        end;
      until False;
    end;
    Dec(durchlaeufe);                                         //00568AF2-F6
  end;
end;

procedure GleicheHorizontaleVorfahrenAus(var ARaster: TChartRows; AValue: Integer);
var
  generationenAnzahl, durchlaeufe, generation, zeilenIndex, zielSpalte, differenz: Integer;
begin
  { 00568B04: same normalizer as sub_0056897C, one dword lower in the
    cell (offsets -198/-184/bare) like sub_00568E3C vs 968C9C. }
  generationenAnzahl := AValue;
  if generationenAnzahl <= 0 then
    exit;
  durchlaeufe := generationenAnzahl;                                   //00568B13-18
  while durchlaeufe > 0 do
  begin
    generation := generationenAnzahl - 1;                                //00568B22-25
    while generation > 1 do
    begin
      zeilenIndex := Round(Power(2.0, generation - 1));         //00568B2F-52
      while RasterWert(ARaster, 102 * zeilenIndex) = 0 do         //00568B57-65 skipper
        Inc(zeilenIndex);
      repeat                                     //00568C6D-78
        if RasterWert(ARaster, 102 * zeilenIndex + 5) = generation then  //00568C6E-78
        begin
          if RasterWert(ARaster, 204 * zeilenIndex) > 0 then      //00568B6C-7C
          begin
            if RasterWert(ARaster, 204 * zeilenIndex) <
               RasterWert(ARaster, 102 * zeilenIndex) then        //00568B7E-8C jge
            begin
              differenz := RasterWert(ARaster, 102 * zeilenIndex) -
                       RasterWert(ARaster, 204 * zeilenIndex);    //00568B92-A5
              SetzeRasterWert(ARaster, 204 * zeilenIndex,
                RasterWert(ARaster, 102 * zeilenIndex));          //00568BAE-BBF
              zielSpalte := 2 * zeilenIndex + 1;                //00568BA9-BAD
              while RasterWert(ARaster, 102 * zielSpalte + 5) = generation + 1 do  //00568BDE-ED
              begin
                if RasterWert(ARaster, 102 * zielSpalte) > 0 then         //00568BC8-D0
                  SetzeRasterWert(ARaster, 102 * zielSpalte,
                    RasterWert(ARaster, 102 * zielSpalte) + differenz);       //00568BD2-D6
                Inc(zielSpalte);                                //00568BDD
              end;
            end;
          end
          else if RasterWert(ARaster, 204 * zeilenIndex + 102) > 0 then   //00568BF1-FC
          begin
            if RasterWert(ARaster, 102 * zeilenIndex) >
               RasterWert(ARaster, 204 * zeilenIndex + 102) then          //00568BFE-0F jle
            begin
              differenz := RasterWert(ARaster, 102 * zeilenIndex) -
                       RasterWert(ARaster, 204 * zeilenIndex + 102);      //00568C11-25
              SetzeRasterWert(ARaster, 204 * zeilenIndex + 102,
                RasterWert(ARaster, 102 * zeilenIndex));                 //00568C29-41
              zielSpalte := 2 * zeilenIndex + 2;                       //00568C29-C2D
              while RasterWert(ARaster, 102 * zielSpalte + 5) = generation + 1 do  //00568C5C-6B
              begin
                if RasterWert(ARaster, 102 * zielSpalte) > 0 then        //00568C46-4E
                  SetzeRasterWert(ARaster, 102 * zielSpalte,
                    RasterWert(ARaster, 102 * zielSpalte) + differenz);      //00568C50-54
                Inc(zielSpalte);                               //00568C5B
              end;
            end;
          end;
          Inc(zeilenIndex);                                     //00568C6D
        end
        else
        begin
          Dec(generation);                                     //00568C7E
          Break;                                        //00568C7F-82 / C88
        end;
      until False;
    end;
    Dec(durchlaeufe);                                        //00568C88-8C
  end;
end;

{ Addressing for the vertical walker below uses flat dword indexes of
  grid A via ChartAFlat/SetChartAFlat:
  every term [esi + T*8 + K] with esi = 011AE35C = base + $198 becomes
  index 2*T + 102 + (K div 4). With T = $21*ebx = 51*ebx (set by
  "imul eax,ebx,33") the indexes 102*ebx+c address row ebx dword c,
  and with T = $66*ebx = 102*ebx ("add eax,eax; imul ...,33") the
  indexes 204*ebx+c address the corresponding fields of the paired
  "doubling" row; the propagation loops walk T = $33*eax = 51*eax,
  i.e. index 102*eax+c. The "Power" call idiom is the Pascal-convention
  build of Power(2.0, N) with N = level-1 (first push = 2.0 exponent
  high/low, last = base N), so Round(Power(2.0, lvl-1)) = 2^(lvl-1). }

procedure OrdneVertikaleVorfahrenAlt(var ARaster: TChartRows; AValue: Integer);
var
  generationenAnzahl, generation, zeilenIndex, folgendeZeile, wertLinks, differenz: Integer;
begin
  { 00568C9C. }
  generationenAnzahl := AValue;
  generation := generationenAnzahl - 1;
  while generation >= 1 do
  begin
    zeilenIndex := Round(Power(2.0, generation - 1));          //00568CB8-DDB
    while RasterWert(ARaster, 102 * zeilenIndex + 1) = 0 do      //00568CE2-F0 skipper
      Inc(zeilenIndex);
    repeat                                      //00568E17-E2B
      if RasterWert(ARaster, 102 * zeilenIndex + 5) = generation then   //00568E18-E22
      begin
        if RasterWert(ARaster, 102 * zeilenIndex + 1) > 0 then   //00568CF7-FF
        begin
          if (RasterWert(ARaster, 102 * zeilenIndex + 103) > 0) and        //00568D05-0D
             (RasterWert(ARaster, 132 * zeilenIndex + 1) <> 0) and         //00568D0F-1E
             (RasterWert(ARaster, 132 * zeilenIndex + 103) <> 0) then      //00568D20-2C
            GleicheVertikaleVorfahrenAus(ARaster, generationenAnzahl);                              //00568D2E-31
        end;
        wertLinks := RasterWert(ARaster, 132 * zeilenIndex + 1);                  //00568D36-3D
        if wertLinks > 0 then                                    //00568D44-46
        begin
          if wertLinks <> RasterWert(ARaster, 102 * zeilenIndex + 1) then         //00568D48-56
          begin
            differenz := wertLinks - RasterWert(ARaster, 102 * zeilenIndex + 1);      //00568D5C-6F
            SetzeRasterWert(ARaster, 102 * zeilenIndex + 1, wertLinks);             //00568D73-7A
            folgendeZeile := zeilenIndex + 1;                               //00568D81
            while RasterWert(ARaster, 66 * folgendeZeile + 5) = generation do       //00568D84-A6
            begin
              if RasterWert(ARaster, 66 * folgendeZeile + 1) > 0 then        //00568D86-8E
                SetzeRasterWert(ARaster, 66 * folgendeZeile + 1,
                  RasterWert(ARaster, 66 * folgendeZeile + 1) + differenz);      //00568D90-94
              Inc(folgendeZeile);                                   //00568D9B
            end;
          end;
        end
        else if RasterWert(ARaster, 132 * zeilenIndex + 103) > 0 then      //00568DAA-AF
        begin
          if RasterWert(ARaster, 102 * zeilenIndex + 1) <>
             RasterWert(ARaster, 132 * zeilenIndex + 103) then             //00568DB1-C3
          begin
            differenz := RasterWert(ARaster, 132 * zeilenIndex + 103) -
                     RasterWert(ARaster, 102 * zeilenIndex + 1);           //00568DC5-DA
            SetzeRasterWert(ARaster, 102 * zeilenIndex + 1,
              RasterWert(ARaster, 132 * zeilenIndex + 103));               //00568DDE-E9
            folgendeZeile := zeilenIndex + 1;                               //00568DF0
            while RasterWert(ARaster, 66 * folgendeZeile + 5) = generation do       //00568DF3-15
            begin
              if RasterWert(ARaster, 66 * folgendeZeile + 1) > 0 then        //00568DF5-FD
                SetzeRasterWert(ARaster, 66 * folgendeZeile + 1,
                  RasterWert(ARaster, 66 * folgendeZeile + 1) + differenz);      //00568DFF-03
              Inc(folgendeZeile);                                   //00568E0A
            end;
          end;
        end;
        Inc(zeilenIndex);                                         //00568E17
      end
      else
      begin
        Dec(generation);                                         //00568E28
        Break;                                            //00568E29-2B / CB8
      end;
    until False;
  end;
end;

procedure OrdneHorizontaleVorfahrenAlt(var ARaster: TChartRows; AValue: Integer);
var
  generationenAnzahl, generation, zeilenIndex, folgendeZeile, wertLinks, differenz: Integer;
begin
  { 00568E3C: same walker as sub_00568C9C, one dword lower in every
    8-byte cell (offsets -198/-184/bare instead of -194/-184/+4) and
    calling sub_00568B04 instead of sub_0056897C. }
  generationenAnzahl := AValue;
  generation := generationenAnzahl - 1;
  while generation >= 1 do
  begin
    zeilenIndex := Round(Power(2.0, generation - 1));          //00568E58-7B
    while RasterWert(ARaster, 102 * zeilenIndex) = 0 do          //00568E82-90 skipper
      Inc(zeilenIndex);
    repeat                                      //00568FB1-FC5
      if RasterWert(ARaster, 102 * zeilenIndex + 5) = generation then   //00568FB2-BC
      begin
        if RasterWert(ARaster, 102 * zeilenIndex) > 0 then       //00568E97-9F
        begin
          if (RasterWert(ARaster, 102 * zeilenIndex + 102) > 0) and        //00568EA5-AC
             (RasterWert(ARaster, 204 * zeilenIndex) = 0) and              //00568EAE-BD
             (RasterWert(ARaster, 204 * zeilenIndex + 102) = 0) then       //00568EBF-CA
            GleicheHorizontaleVorfahrenAus(ARaster, generationenAnzahl);                              //00568ECC-F0
        end;
        wertLinks := RasterWert(ARaster, 204 * zeilenIndex);                      //00568ED4-E2
        if wertLinks > 0 then                                    //00568EE2-E4
        begin
          if wertLinks <> RasterWert(ARaster, 102 * zeilenIndex) then             //00568EED-F4
          begin
            differenz := wertLinks - RasterWert(ARaster, 102 * zeilenIndex);          //00568EFA-0D
            SetzeRasterWert(ARaster, 102 * zeilenIndex, wertLinks);                 //00568F11-18
            folgendeZeile := zeilenIndex + 1;                               //00568F1F
            while RasterWert(ARaster, 102 * folgendeZeile + 5) = generation do       //00568F22-44
            begin
              if RasterWert(ARaster, 102 * folgendeZeile) > 0 then            //00568F24-2C
                SetzeRasterWert(ARaster, 102 * folgendeZeile,
                  RasterWert(ARaster, 102 * folgendeZeile) + differenz);          //00568F2E-32
              Inc(folgendeZeile);                                   //00568F39
            end;
          end;
        end
        else if RasterWert(ARaster, 204 * zeilenIndex + 102) > 0 then      //00568F48-4C
        begin
          if RasterWert(ARaster, 102 * zeilenIndex) <>
             RasterWert(ARaster, 204 * zeilenIndex + 102) then             //00568F4E-5F
          begin
            differenz := RasterWert(ARaster, 204 * zeilenIndex + 102) -
                     RasterWert(ARaster, 102 * zeilenIndex);               //00568F61-75
            SetzeRasterWert(ARaster, 102 * zeilenIndex,
              RasterWert(ARaster, 204 * zeilenIndex + 102));               //00568F79-83
            folgendeZeile := zeilenIndex + 1;                               //00568F8A
            while RasterWert(ARaster, 102 * folgendeZeile + 5) = generation do       //00568F8D-AF
            begin
              if RasterWert(ARaster, 102 * folgendeZeile) > 0 then            //00568F8F-97
                SetzeRasterWert(ARaster, 102 * folgendeZeile,
                  RasterWert(ARaster, 102 * folgendeZeile) + differenz);          //00568F99-9D
              Inc(folgendeZeile);                                   //00568FA4
            end;
          end;
        end;
        Inc(zeilenIndex);                                         //00568FB1
      end
      else
      begin
        Dec(generation);                                         //00568FC2
        Break;                                            //00568FC3-5 / E58
      end;
    until False;
  end;
end;

procedure NormalisiereVertikaleVorfahren(var ARaster: TChartRows);
var
  best, r: Integer;
begin
  best := 0;
  r := 1;
  while ARaster[r][2] > 0 do
  begin
    if ARaster[r][5] > best then best := ARaster[r][5];
    Inc(r);
  end;
  OrdneVertikaleVorfahrenAlt(ARaster, best);
end;

procedure NormalisiereHorizontaleVorfahren(var ARaster: TChartRows);
var
  best, r: Integer;
begin
  best := 0;
  r := 1;
  while ARaster[r][2] > 0 do
  begin
    if ARaster[r][5] > best then best := ARaster[r][5];
    Inc(r);
  end;
  OrdneHorizontaleVorfahrenAlt(ARaster, best);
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
