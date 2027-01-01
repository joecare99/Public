unit AHNVerwandtschaftsLayout;

interface

uses SysUtils;

type
  IAHNGrafikBild = interface
    ['{EC2C4E60-1662-4F95-B8D3-3FE8C38BEB40}']
    function Laden: TBytes;
  end;
  TChartRow = array[0..101] of Integer;
  TChartRows = array[0..9999] of TChartRow;
  TChartTextRow = array[0..19] of AnsiString;
  TChartTexts = array of TChartTextRow;
  TChartPerson = record
    ID, Geschlecht: AnsiString;
    Bild: IAHNGrafikBild;
    VaterZuordnung, MutterZuordnung, PartnerZuordnung: Boolean;
  end;
  TChartPersons = array of TChartPerson;

procedure VerschiebeUeberlappendeNachfahren(var ARaster: TChartRows; AGenerationen, AAnzahl: Integer);
procedure VerschiebeVorfahrenVertikal(var ARaster: TChartRows; AAnzahl, ABoxZeilen, AZeilenHoehe, AAbstand, AOffset: Integer; var AAnzeigeMax: Integer);
procedure VerschiebeVorfahrenHorizontal(var ARaster: TChartRows; AGenerationen, AAnzahl, ABoxBreite, AAbstand: Integer);
procedure OrdneVorfahrenAbstand(var ARaster: TChartRows; AGenerationen, AAnzahl, ABoxBreite, AAbstand: Integer);
procedure ZentriereVorfahren(var ARaster: TChartRows; AAnzahl, AModus, AGenerationen, ABoxBreite, AAbstand: Integer; var AAnzeigeMax: Integer);
procedure OrdneVorfahrenVersetzt(var ARaster: TChartRows; AGenerationen, AAnzahl, ABoxBreite, AAbstand: Integer);
procedure NormalisiereVertikaleVorfahren(var ARaster: TChartRows);
procedure NormalisiereHorizontaleVorfahren(var ARaster: TChartRows);
procedure OrdneVorfahrenZentriert(var ARaster: TChartRows);
procedure OrdneVorfahrenLueckenfuellung(var ARaster: TChartRows;
  AHalbspalten: Integer);
procedure OrdneHorizontaleVorfahren(var ARaster: TChartRows);
procedure OrdneNachfahren(var ARaster: TChartRows; AAnzahl: Integer;
  Vertikal: Boolean; AZentriert: Boolean = False;
  AHalbspalten: Integer = 0);

implementation

uses Math;

type
  TZentriertKontur = record
    Hoehe: Integer;
    Min: array[0..20] of Integer;
    Max: array[0..20] of Integer;
  end;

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

procedure VerschiebeUeberlappendeNachfahren(var ARaster: TChartRows; AGenerationen, AAnzahl: Integer);
var
  generation, anzahlDurchlaeufe, zeile, zellWert: Integer;
begin
  { 0056CAD4: horizontal push variant for the 'Nachgr2' layout -
    same conditional slot-right-shift as nr1's push passes, but on
    the x/d0 columns: anchor eax = 11AE370 = row R + 20 (d5); thus
    [eax] = d5(row), [eax-14] = d0(row), [eax+198] = d5(next row),
    [eax+184] = d0(next row). One push pass over the row pairs for
    every level anzahlDurchlaeufe = 328-1 (levels 2..328-1); nothing is written
    in-place beyond next-row d0. Flat index convention:
    RasterWert(ARaster, 102*zeile + 5) = d5, RasterWert(ARaster, 102*zeile) = d0. }
  if AGenerationen < 2 then                                        //0056CAD6-D
    Exit;                                                          //0056CADD
  anzahlDurchlaeufe := AGenerationen - 2;                                      //0056CADF-E5
  if anzahlDurchlaeufe < 0 then                                                //0056CAE8
    Exit;
  anzahlDurchlaeufe := anzahlDurchlaeufe + 1;                                              //0056CAEA
  generation := 2;                                                        //0056CAEB
  repeat
    if AAnzahl > 1 then begin                                //0056CAF0-F7
      zeile := 1;                                                      //0056CAFB
      repeat
        zellWert := RasterWert(ARaster, 102 * zeile + 5);                            //0056CB00-C
        if (generation = zellWert) and                                         //0056CB02-C
           (zellWert = RasterWert(ARaster, 102 * (zeile + 1) + 5)) then
        begin
          zellWert := RasterWert(ARaster, 102 * zeile);                              //0056CB0E
          if zellWert >= RasterWert(ARaster, 102 * (zeile + 1)) then begin           //0056CB11-F
            zellWert := zellWert + 1;                                        //0056CB19
            SetzeRasterWert(ARaster, 102 * (zeile + 1), zellWert);                     //0056CB1A
          end;
        end;
        zeile := zeile + 1;                                                //0056CB20-26
      until zeile > AAnzahl - 1;
    end;
    generation := generation + 1;                                                //0056CB28
    anzahlDurchlaeufe := anzahlDurchlaeufe - 1;                                            //0056CB29-2A
  until anzahlDurchlaeufe <= 0;
end;

procedure VerschiebeVorfahrenVertikal(var ARaster: TChartRows; AAnzahl, ABoxZeilen, AZeilenHoehe, AAbstand, AOffset: Integer; var AAnzeigeMax: Integer);
var
  maxWert, zeilenIndex, dwordWert, spaltenIndex, schiebIndex, quellIndex, basisIndex: Integer;
begin
  { 00568528: first scan grid B rows (while row[r].dword[2] > 0,
    anchor [zeilenIndex*8+19764CC] = flat idx 102*zeilenIndex+2) to find maxWert = the
    maximum of row dword[5]; then for schiebIndex = 1 .. maxWert-1 walk all rows
    and shift row dword[1] ([zeilenIndex-8] on the 1976668 anchor = row[r][3]): }
  AAnzeigeMax := 0;                                 //0056852C-2E
  maxWert := 0;
  zeilenIndex := 1;                                           //00568535
  while ARaster[zeilenIndex][2] > 0 do                  //00568550-5B
  begin
    if maxWert < ARaster[zeilenIndex][5] then               //0056853C-48
      maxWert := ARaster[zeilenIndex][5];
    Inc(zeilenIndex);
  end;
  quellIndex := maxWert - 1;                                     //0056855D-F
  while quellIndex > 0 do                                    //00568560-20
  begin
    schiebIndex := 1;                                         //00568568
    for dwordWert := 1 to AAnzahl do                  //0056856D-18
    begin
      if ARaster[dwordWert][3] > 0 then               //00568580-83
      begin
        if schiebIndex = ARaster[dwordWert][5] then           //00568589-8C
        begin
          spaltenIndex := ARaster[dwordWert][6];               //0056858E
          if spaltenIndex > 0 then                             //00568591-93
            ARaster[dwordWert][1] :=                  //00568595-9F
              RasterWert(ARaster, 102 * spaltenIndex + 1)
          else
          begin
            spaltenIndex := ARaster[dwordWert][7];             //005685A4
            if spaltenIndex > 0 then
              ARaster[dwordWert][1] :=                //005685A4-B5
                RasterWert(ARaster, 102 * spaltenIndex + 1);
          end;
        end
        else if (ARaster[dwordWert][6] = 0) and       //005685BA-C4
                (ARaster[dwordWert][7] = 0) and
                (maxWert > ARaster[dwordWert][5]) and     //005685C6-C9 jle
                (ARaster[dwordWert][5] = ARaster[dwordWert - 1][5]) and //005685CD-D3
                (ARaster[dwordWert][3] > 0) and       //005685D5-D8
                (ARaster[dwordWert - 1][3] > 0) and   //005685DA-E1
                (ARaster[dwordWert - 1][4] >= ARaster[dwordWert][1]) then //005685E3-EC jl
        begin
          basisIndex := ARaster[dwordWert - 1][4];           //005685E3
          spaltenIndex := ABoxZeilen * AZeilenHoehe +       //005685EE-607
                 AZeilenHoehe + AAbstand +
                 AOffset + basisIndex;
          ARaster[dwordWert][1] := spaltenIndex;               //0056860D-0F
        end;
      end;
    end;
    Dec(quellIndex);                                         //0056861F
  end;
end;

procedure VerschiebeVorfahrenHorizontal(var ARaster: TChartRows; AGenerationen, AAnzahl, ABoxBreite, AAbstand: Integer);
var
  anzahlDurchlaeufe, schiebIndex, zeilenIndex, zellWert, zielIndex: Integer;
begin
  { 0056862C: like schieb_vm1, but the outer count is 011AE328-1 and
    the row dword[0] ([zeilenBasis-0C]) is shifted instead of dword[1]. }
  anzahlDurchlaeufe := AGenerationen - 1;                           //0056862F-35
  while anzahlDurchlaeufe > 0 do
  begin
    schiebIndex := 1;                                         //0056863E
    for zeilenIndex := 1 to AAnzahl do                  //00568643-DB
    begin
      if ARaster[zeilenIndex][3] > 0 then               //00568656-59
      begin
        if schiebIndex = ARaster[zeilenIndex][5] then           //0056865B-5E
        begin
          zellWert := ARaster[zeilenIndex][6];               //00568660
          if zellWert > 0 then
            ARaster[zeilenIndex][0] :=                  //00568667-71
              RasterWert(ARaster, 102 * zellWert)
          else
          begin
            zellWert := ARaster[zeilenIndex][7];             //00568676
            if zellWert > 0 then
              ARaster[zeilenIndex][0] :=                //00568676-87
                RasterWert(ARaster, 102 * zellWert);
          end;
        end
        else if (ARaster[zeilenIndex][6] = 0) and       //0056868C-96
                (ARaster[zeilenIndex][7] = 0) and
                (ARaster[zeilenIndex][5] < AGenerationen) and    //00568698-A1 jge
                (ARaster[zeilenIndex][5] = ARaster[zeilenIndex - 1][5]) and //005686A3-A9
                (ARaster[zeilenIndex][3] > 0) and       //005686AB-AE
                (ARaster[zeilenIndex - 1][3] > 0) and   //005686B0-B7
                (ARaster[zeilenIndex - 1][0] >= ARaster[zeilenIndex][0]) then //005686B9-C2 jl
        begin
          zielIndex := ARaster[zeilenIndex - 1][0];           //005686B9
          ARaster[zeilenIndex][0] := zielIndex +              //005686C4-D2
            ABoxBreite + AAbstand;
        end;
      end;
    end;
    Dec(anzahlDurchlaeufe);                                         //005686E2
  end;
end;

procedure OrdneVorfahrenAbstand(var ARaster: TChartRows; AGenerationen, AAnzahl, ABoxBreite, AAbstand: Integer);
var
  durchlaufIndex, spaltenWert, zeilenBasis, generation: Integer;
begin
  { 005686F0: for durchlaufIndex = AGenerationen-1 downto 1, walk rows on the
    1976670 anchor = grid B row[r] dword[5] ([zeilenBasis-14] = [r][0],
    [zeilenBasis-1AC] = [r-1][0], [zeilenBasis-8] = [r][3], [zeilenBasis-1A0] = [r-1][3],
    [zeilenBasis+190] = [r+1][3], [zeilenBasis+8] = [r][7], [zeilenBasis+0C] = [r][8]): }
  durchlaufIndex := AGenerationen - 1;                            //005686F7-FA
  while durchlaufIndex >= 1 do
  begin
    for spaltenWert := 1 to AAnzahl do                   //005686FF-68
    begin
      zeilenBasis := spaltenWert;  // anchor 1976670 = row(r) dword[5]
      generation := ARaster[zeilenBasis][5];                    //0056870E
      if (generation < AGenerationen) and                     //00568710-12 jge
         (ARaster[zeilenBasis - 1][5] = generation) and         //00568714-1A jne
         (ARaster[zeilenBasis][3] > 0) and               //0056871C-20
         (ARaster[zeilenBasis - 1][3] > 0) and           //00568722-29
         (ARaster[zeilenBasis + 1][3] > 0) and           //0056872B-32
         (ARaster[zeilenBasis][0] <= ARaster[zeilenBasis - 1][0]) and //00568734-3D jg
         (ARaster[zeilenBasis][7] = 0) and               //0056873F-43
         (ARaster[zeilenBasis][8] = 0) then              //00568745-49
      begin
        generation := ABoxBreite + AAbstand;          //0056874B-51
        generation := generation + generation;                              //00568757
        ARaster[zeilenBasis][0] := generation +                 //00568759-5F
          ARaster[zeilenBasis - 1][0];
      end;
    end;
    Dec(durchlaufIndex);                                          //0056876A-6D
  end;
end;

procedure ZentriereVorfahren(var ARaster: TChartRows; AAnzahl, AModus, AGenerationen, ABoxBreite, AAbstand: Integer; var AAnzeigeMax: Integer);
var
  zeile, zeilenIndex, zellBasis, zellWert, generation, nummer: Integer;
begin
  { 00568834: two backward row walks over grid B (ARaster),
    from row AAnzahl downto 1 (Step $198).
    Grid B local offsets at the [zeilenIndex][5] anchor ebx:
      [ebx] = [zeilenIndex][5], [ebx+8] = [zeilenIndex][7], [ebx+0C] = [zeilenIndex][8],
      [ebx-14] = [zeilenIndex][0]; the second walk anchors at [zeilenIndex][7]:
      [zellBasis-8] = [zeilenIndex][5], [zellBasis-10] = [zeilenIndex][3], [zellBasis-1A0] = [zeilenIndex-1][5],
      [zellBasis-1A8] = [zeilenIndex-1][3], [zellBasis-1B4] = [zeilenIndex-1][0],
      [zellBasis-1C] = [zeilenIndex][0]. Row-index terms [T*8 + 19764C4] translate
    to flat dword index 2*T (ChartBFlat). ABoxBreite and
    AAbstand are read as plain dword integers throughout. }

  { Part 1 (00568847-905). }
  for zeile := AAnzahl downto 1 do
  begin
    zeilenIndex := zeile;
    if AModus > 2 then                            //00568851-58
    begin
      if ARaster[zeilenIndex][5] < AGenerationen then      //0056885E-66 jge
      begin
        nummer := ARaster[zeilenIndex][7];                    //00568897
        if (nummer > 0) and (ARaster[zeilenIndex][8] > 0) then //0056889A-A2
        begin
          //005688A4-D5: midpoint move
          zellBasis := Round((RasterWert(ARaster, 102 * ARaster[zeilenIndex][8]) -
                        RasterWert(ARaster, 102 * ARaster[zeilenIndex][7])) / 2.0) +
                 RasterWert(ARaster, 102 * nummer);
          ARaster[zeilenIndex][0] := zellBasis;                  //005688D5
        end;
        zellBasis := ARaster[zeilenIndex][0];                    //005688E4
        generation := zellBasis div (ABoxBreite + AAbstand);  //005688E8-E8 idiv
        if generation > AAnzeigeMax then                      //005688EF-F5 jle
          AAnzeigeMax := generation - 1;                      //005688F7-F8
      end;
    end;
  end;

  { Part 2 (0056889D-971). }
  for zeile := AAnzahl downto 1 do
  begin
    zeilenIndex := zeile;
    if (ARaster[zeilenIndex][7] = 0) and                   //00568923-25
       (ARaster[zeilenIndex][8] = 0) then                  //00568927-2B
    begin
      zellWert := ARaster[zeilenIndex][5];                      //0056892D
      if (zellWert < AGenerationen) and                       //00568930-36 jge
         (zellWert = ARaster[zeilenIndex - 1][5]) and           //00568938-3E jne
         (ARaster[zeilenIndex][3] > 0) and                 //00568940-44
         (ARaster[zeilenIndex - 1][3] > 0) and             //00568946-4D
         (ARaster[zeilenIndex - 1][0] >= ARaster[zeilenIndex][0]) then //0056894F-58 jl
      begin
        zellWert := ARaster[zeilenIndex - 1][0];                //0056894F
        ARaster[zeilenIndex][0] := zellWert + ABoxBreite +    //0056895A-66
          AAbstand;
      end;
    end;
  end;
end;

procedure OrdneVorfahrenVersetzt(var ARaster: TChartRows; AGenerationen, AAnzahl, ABoxBreite, AAbstand: Integer);
var
  generation, durchlaufIndex, zellWert, zellBasis, zeilenIndex: Integer;
begin
  { 00568774: counter trap makes EXACTLY two row walks (durchlaufIndex = V-1-V =
    -1; the bottom dec generation/inc durchlaufIndex pair drives generation = V-1 then V-2).
    Conditions like kek_ord but keyed on generation: [r][5] and [r-1][5]
    must both equal generation. Then [r][0] := [r-1][0] + sum, and [r-1][0]
    is nudged +/- sum depending on the parity of [r][2]
    ([zellBasis-0C] = row[r] dword[2]; and 80000001 idiom = sign-corrected
    odd test). }
  generation := AGenerationen;                                //0056877C
  durchlaufIndex := -1;                                           //0056877E-83
  while durchlaufIndex <> 0 do
  begin
    for zellWert := 1 to AAnzahl do                   //0056878A-1F
    begin
      zellBasis := zellWert;
      zeilenIndex := ARaster[zellBasis][5];                    //0056879D
      if (zeilenIndex < AGenerationen) and                     //0056879F-A1 jge
         (generation = ARaster[zellBasis][5]) and             //005687A3-A5
         (generation = ARaster[zellBasis - 1][5]) and         //005687A7-AD
         (ARaster[zellBasis][3] > 0) and               //005687AF-B3
         (ARaster[zellBasis - 1][3] > 0) then          //005687B5-BC
      begin
        ARaster[zellBasis][0] :=                       //005687BE-D0
          ARaster[zellBasis - 1][0] +
          ABoxBreite + AAbstand;
        zeilenIndex := ARaster[zellBasis][2] and 80000001;     //005687D3-E2
        if zeilenIndex = 0 then                                //005687E3-E5 jne
          ARaster[zellBasis - 1][0] :=                 //005687E7-F9
            ARaster[zellBasis - 1][0] +
            ABoxBreite + AAbstand
        else
          ARaster[zellBasis - 1][0] :=                 //00568801-13
            ARaster[zellBasis - 1][0] -
            ABoxBreite - AAbstand;
      end;
    end;
    Dec(generation);                                          //00568825
    Inc(durchlaufIndex);                                          //00568826
  end;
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
  daten := nil;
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

procedure OrdneVorfahrenZentriert(var ARaster: TChartRows);
var
  LetzteZeile, Zeile, MinPos: Integer;
  Versatz, Pos2: array of Integer;
  WurzelKontur: TZentriertKontur;

  function IstVorhanden(ARow: Integer): Boolean;
  begin
    Result := (ARow > 0) and (ARow <= LetzteZeile) and
      (ARaster[ARow][2] > 0) and (ARaster[ARow][3] > 0);
  end;

  function Kontur(ARow: Integer): TZentriertKontur;
  var
    VaterRow, MutterRow, d, common, need, sep, half, h, mn, mx: Integer;
    LF, LM: TZentriertKontur;
    HatVater, HatMutter: Boolean;
  begin
    Result := Default(TZentriertKontur);
    VaterRow := ARaster[ARow][7];
    MutterRow := ARaster[ARow][8];
    HatVater := IstVorhanden(VaterRow);
    HatMutter := IstVorhanden(MutterRow);
    if not HatVater and not HatMutter then
    begin
      Result.Hoehe := 0;
      Result.Min[0] := 0;
      Result.Max[0] := 0;
      Exit;
    end;
    if HatVater and not HatMutter then
    begin
      LF := Kontur(VaterRow);
      Versatz[VaterRow] := 0;
      Result.Hoehe := LF.Hoehe + 1;
      Result.Min[0] := 0;
      Result.Max[0] := 0;
      for d := 0 to LF.Hoehe do
      begin
        Result.Min[d + 1] := LF.Min[d];
        Result.Max[d + 1] := LF.Max[d];
      end;
      Exit;
    end;
    if HatMutter and not HatVater then
    begin
      LM := Kontur(MutterRow);
      Versatz[MutterRow] := 0;
      Result.Hoehe := LM.Hoehe + 1;
      Result.Min[0] := 0;
      Result.Max[0] := 0;
      for d := 0 to LM.Hoehe do
      begin
        Result.Min[d + 1] := LM.Min[d];
        Result.Max[d + 1] := LM.Max[d];
      end;
      Exit;
    end;
    LF := Kontur(VaterRow);
    LM := Kontur(MutterRow);
    sep := 2;
    common := LF.Hoehe;
    if LM.Hoehe < common then common := LM.Hoehe;
    for d := 0 to common do
    begin
      need := LF.Max[d] - LM.Min[d] + 2;
      if need > sep then sep := need;
    end;
    if Odd(sep) then Inc(sep);
    half := sep div 2;
    Versatz[VaterRow] := -half;
    Versatz[MutterRow] := half;
    h := LF.Hoehe;
    if LM.Hoehe > h then h := LM.Hoehe;
    Result.Hoehe := h + 1;
    Result.Min[0] := 0;
    Result.Max[0] := 0;
    for d := 0 to h do
    begin
      mn := MaxInt;
      mx := -MaxInt;
      if d <= LF.Hoehe then
      begin
        if LF.Min[d] - half < mn then mn := LF.Min[d] - half;
        if LF.Max[d] - half > mx then mx := LF.Max[d] - half;
      end;
      if d <= LM.Hoehe then
      begin
        if LM.Min[d] + half < mn then mn := LM.Min[d] + half;
        if LM.Max[d] + half > mx then mx := LM.Max[d] + half;
      end;
      Result.Min[d + 1] := mn;
      Result.Max[d + 1] := mx;
    end;
  end;

  procedure SetzePosition(ARow, ABase2: Integer);
  var
    VaterRow, MutterRow: Integer;
  begin
    Pos2[ARow] := ABase2;
    VaterRow := ARaster[ARow][7];
    MutterRow := ARaster[ARow][8];
    if IstVorhanden(VaterRow) then
      SetzePosition(VaterRow, ABase2 + Versatz[VaterRow]);
    if IstVorhanden(MutterRow) then
      SetzePosition(MutterRow, ABase2 + Versatz[MutterRow]);
  end;

begin
  Versatz := nil;
  Pos2 := nil;
  LetzteZeile := 0;
  while (LetzteZeile < High(ARaster)) and
    (ARaster[LetzteZeile + 1][2] > 0) do
    Inc(LetzteZeile);
  if LetzteZeile <= 0 then Exit;
  SetLength(Versatz, LetzteZeile + 1);
  SetLength(Pos2, LetzteZeile + 1);
  for Zeile := 0 to LetzteZeile do
  begin
    Versatz[Zeile] := 0;
    Pos2[Zeile] := 0;
  end;
  if not IstVorhanden(1) then Exit;
  WurzelKontur := Kontur(1);
  if WurzelKontur.Hoehe < 0 then Exit;
  SetzePosition(1, 0);
  MinPos := MaxInt;
  for Zeile := 1 to LetzteZeile do
    if IstVorhanden(Zeile) and (Pos2[Zeile] < MinPos) then
      MinPos := Pos2[Zeile];
  if MinPos = MaxInt then Exit;
  for Zeile := 1 to LetzteZeile do
    if IstVorhanden(Zeile) then
      ARaster[Zeile][0] := Pos2[Zeile] - MinPos + 2;
end;

procedure OrdneVorfahrenLueckenfuellung(var ARaster: TChartRows;
  AHalbspalten: Integer);
var
  LetzteZeile, Zeile, I, J, N, K, Gen, MaxGen, Quelle, Ziel, Gewicht: Integer;
  Zeilen, Idx, ChildRow, Head: array of Integer;
  KantenZiel, KantenNaechste, KantenGewicht: array of Integer;
  KantenAnzahl: Integer;
  Dist: array of Integer;
  Benutzt: array of Boolean;
  HeapKnoten, HeapDist: array of Integer;
  HeapAnzahl: Integer;
  GenZeilen: array of Integer;

  procedure AddEdge(AVon, ANach, AGewicht: Integer);
  begin
    if KantenAnzahl >= Length(KantenZiel) then
    begin
      SetLength(KantenZiel, KantenAnzahl * 2 + 16);
      SetLength(KantenNaechste, KantenAnzahl * 2 + 16);
      SetLength(KantenGewicht, KantenAnzahl * 2 + 16);
    end;
    KantenZiel[KantenAnzahl] := ANach;
    KantenGewicht[KantenAnzahl] := AGewicht;
    KantenNaechste[KantenAnzahl] := Head[AVon];
    Head[AVon] := KantenAnzahl;
    Inc(KantenAnzahl);
  end;

  procedure HeapPush(AKnoten, ADist: Integer);
  var
    i, p, tK, tD: Integer;
  begin
    if HeapAnzahl >= Length(HeapKnoten) then
    begin
      SetLength(HeapKnoten, HeapAnzahl * 2 + 16);
      SetLength(HeapDist, HeapAnzahl * 2 + 16);
    end;
    i := HeapAnzahl;
    Inc(HeapAnzahl);
    HeapKnoten[i] := AKnoten;
    HeapDist[i] := ADist;
    while i > 0 do
    begin
      p := (i - 1) div 2;
      if HeapDist[p] <= HeapDist[i] then Break;
      tK := HeapKnoten[p];
      tD := HeapDist[p];
      HeapKnoten[p] := HeapKnoten[i];
      HeapDist[p] := HeapDist[i];
      HeapKnoten[i] := tK;
      HeapDist[i] := tD;
      i := p;
    end;
  end;

  function HeapPop(out AKnoten, ADist: Integer): Boolean;
  var
    i, l, r, smallest, tK, tD: Integer;
  begin
    Result := HeapAnzahl > 0;
    if not Result then Exit;
    AKnoten := HeapKnoten[0];
    ADist := HeapDist[0];
    Dec(HeapAnzahl);
    if HeapAnzahl > 0 then
    begin
      HeapKnoten[0] := HeapKnoten[HeapAnzahl];
      HeapDist[0] := HeapDist[HeapAnzahl];
      i := 0;
      while True do
      begin
        l := 2 * i + 1;
        if l >= HeapAnzahl then Break;
        r := l + 1;
        smallest := l;
        if (r < HeapAnzahl) and (HeapDist[r] < HeapDist[l]) then
          smallest := r;
        if HeapDist[i] <= HeapDist[smallest] then Break;
        tK := HeapKnoten[i];
        tD := HeapDist[i];
        HeapKnoten[i] := HeapKnoten[smallest];
        HeapDist[i] := HeapDist[smallest];
        HeapKnoten[smallest] := tK;
        HeapDist[smallest] := tD;
        i := smallest;
      end;
    end;
  end;

begin
  Zeilen := nil;
  Idx := nil;
  ChildRow := nil;
  Head := nil;
  KantenZiel := nil;
  KantenNaechste := nil;
  KantenGewicht := nil;
  Dist := nil;
  Benutzt := nil;
  HeapKnoten := nil;
  HeapDist := nil;
  GenZeilen := nil;
  NormalisiereHorizontaleVorfahren(ARaster);
  if AHalbspalten <= 0 then Exit;
  LetzteZeile := 0;
  while (LetzteZeile < High(ARaster)) and
    (ARaster[LetzteZeile + 1][2] > 0) do
    Inc(LetzteZeile);
  if LetzteZeile <= 0 then Exit;
  SetLength(Idx, LetzteZeile + 1);
  SetLength(ChildRow, LetzteZeile + 1);
  for Zeile := 0 to LetzteZeile do
  begin
    Idx[Zeile] := -1;
    ChildRow[Zeile] := 0;
  end;
  N := 0;
  SetLength(Zeilen, 0);
  for Zeile := 1 to LetzteZeile do
    if ARaster[Zeile][3] > 0 then
    begin
      SetLength(Zeilen, N + 1);
      Zeilen[N] := Zeile;
      Idx[Zeile] := N;
      Inc(N);
    end;
  if N = 0 then Exit;
  for I := 0 to N - 1 do
  begin
    Zeile := Zeilen[I];
    if (ARaster[Zeile][7] > 0) and (ARaster[Zeile][7] <= LetzteZeile) and
      (ARaster[ARaster[Zeile][7]][3] > 0) then
      ChildRow[ARaster[Zeile][7]] := Zeile;
    if (ARaster[Zeile][8] > 0) and (ARaster[Zeile][8] <= LetzteZeile) and
      (ARaster[ARaster[Zeile][8]][3] > 0) then
      ChildRow[ARaster[Zeile][8]] := Zeile;
  end;
  SetLength(Head, N + 1);
  for I := 0 to N do Head[I] := -1;
  SetLength(KantenZiel, 0);
  SetLength(KantenNaechste, 0);
  SetLength(KantenGewicht, 0);
  KantenAnzahl := 0;
  for I := 0 to N - 1 do
  begin
    Zeile := Zeilen[I];
    Gewicht := 2 * (ARaster[Zeile][0] - 1);
    if Gewicht < 0 then Gewicht := 0;
    AddEdge(N, I, Gewicht);
    if ChildRow[Zeile] > 0 then
    begin
      J := Idx[ChildRow[Zeile]];
      if J >= 0 then
      begin
        AddEdge(J, I, AHalbspalten);
        AddEdge(I, J, 0);
      end;
    end;
  end;
  MaxGen := 0;
  for I := 0 to N - 1 do
    if ARaster[Zeilen[I]][5] > MaxGen then
      MaxGen := ARaster[Zeilen[I]][5];
  for Gen := 1 to MaxGen do
  begin
    K := 0;
    SetLength(GenZeilen, 0);
    for I := 0 to N - 1 do
      if ARaster[Zeilen[I]][5] = Gen then
      begin
        SetLength(GenZeilen, K + 1);
        GenZeilen[K] := Zeilen[I];
        Inc(K);
      end;
    for I := 1 to K - 1 do
    begin
      Zeile := GenZeilen[I];
      J := I - 1;
      while (J >= 0) and (ARaster[GenZeilen[J]][0] > ARaster[Zeile][0]) do
      begin
        GenZeilen[J + 1] := GenZeilen[J];
        Dec(J);
      end;
      GenZeilen[J + 1] := Zeile;
    end;
    for I := 1 to K - 1 do
    begin
      Gewicht := ARaster[GenZeilen[I]][0] -
        ARaster[GenZeilen[I - 1]][0] - 1;
      if Gewicht < 0 then Gewicht := 0;
      AddEdge(Idx[GenZeilen[I - 1]], Idx[GenZeilen[I]], 2 * Gewicht);
    end;
  end;
  SetLength(Dist, N + 1);
  SetLength(Benutzt, N + 1);
  for I := 0 to N do
  begin
    Dist[I] := MaxInt div 4;
    Benutzt[I] := False;
  end;
  Dist[N] := 0;
  SetLength(HeapKnoten, 16);
  SetLength(HeapDist, 16);
  HeapAnzahl := 0;
  HeapPush(N, 0);
  while HeapPop(Quelle, Gewicht) do
  begin
    if Benutzt[Quelle] then Continue;
    if Gewicht <> Dist[Quelle] then Continue;
    Benutzt[Quelle] := True;
    K := Head[Quelle];
    while K >= 0 do
    begin
      Ziel := KantenZiel[K];
      if (not Benutzt[Ziel]) and
        (Gewicht + KantenGewicht[K] < Dist[Ziel]) then
      begin
        Dist[Ziel] := Gewicht + KantenGewicht[K];
        HeapPush(Ziel, Dist[Ziel]);
      end;
      K := KantenNaechste[K];
    end;
  end;
  for I := 0 to N - 1 do
  begin
    Zeile := Zeilen[I];
    ARaster[Zeile][0] := 2 * ARaster[Zeile][0] - Dist[I];
  end;
end;

procedure OrdneNachfahren(var ARaster: TChartRows; AAnzahl: Integer;
  Vertikal: Boolean; AZentriert: Boolean; AHalbspalten: Integer);
var
  daten: array of TLayoutZeile;
  anzahl, i, vater, mutter, gruppe, partner, Generation, Querachse,
    Zeile, J, Alt, Abstand, MaximumGeneration, BreitesteGeneration,
    Minimum, Maximum, BreitesteBreite, Zielmitte, Verschiebung,
    GlobalMinimum: Integer;
  Zeilen, AltPositionen, NeuePositionen, Minima, Maxima: array of Integer;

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
  daten := nil;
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

  if not AZentriert and (AHalbspalten <= 0) then Exit;
  if AHalbspalten < 0 then AHalbspalten := 0
  else if AHalbspalten > 2 then AHalbspalten := 2;
  if Vertikal then Querachse := 0
  else Querachse := 1;
  MaximumGeneration := 0;
  for i := 1 to anzahl do
    if (ARaster[i][3] > 0) and
       (ARaster[i][5] > MaximumGeneration) then
      MaximumGeneration := ARaster[i][5];
  SetLength(Minima, MaximumGeneration + 1);
  SetLength(Maxima, MaximumGeneration + 1);
  SetLength(Zeilen, anzahl + 1);
  SetLength(AltPositionen, anzahl + 1);
  SetLength(NeuePositionen, anzahl + 1);
  BreitesteGeneration := 0;
  BreitesteBreite := -1;
  for Generation := 1 to MaximumGeneration do
  begin
    J := 0;
    for i := 1 to anzahl do
      if (ARaster[i][3] > 0) and (ARaster[i][5] = Generation) then
      begin
        Zeilen[J] := i;
        AltPositionen[J] := ARaster[i][Querachse];
        Inc(J);
      end;
    if J = 0 then Continue;
    for i := 1 to J - 1 do
    begin
      Zeile := Zeilen[i];
      Alt := AltPositionen[i];
      partner := i - 1;
      while (partner >= 0) and (AltPositionen[partner] > Alt) do
      begin
        Zeilen[partner + 1] := Zeilen[partner];
        AltPositionen[partner + 1] := AltPositionen[partner];
        Dec(partner);
      end;
      Zeilen[partner + 1] := Zeile;
      AltPositionen[partner + 1] := Alt;
    end;
    NeuePositionen[0] := 2 * AltPositionen[0];
    for i := 1 to J - 1 do
    begin
      Abstand := AltPositionen[i] - AltPositionen[i - 1];
      if Abstand < 1 then Abstand := 1;
      Abstand := 2 * Abstand - AHalbspalten;
      if Abstand < 2 then Abstand := 2;
      NeuePositionen[i] := NeuePositionen[i - 1] + Abstand;
    end;
    Minimum := NeuePositionen[0];
    Maximum := NeuePositionen[J - 1];
    Minima[Generation] := Minimum;
    Maxima[Generation] := Maximum;
    if Maximum - Minimum >= BreitesteBreite then
    begin
      BreitesteBreite := Maximum - Minimum;
      BreitesteGeneration := Generation;
    end;
    for i := 0 to J - 1 do
      ARaster[Zeilen[i]][Querachse] := NeuePositionen[i];
  end;
  if AZentriert and (BreitesteGeneration > 0) then
  begin
    Zielmitte := Minima[BreitesteGeneration] + Maxima[BreitesteGeneration];
    GlobalMinimum := MaxInt;
    for Generation := 1 to MaximumGeneration do
      if Maxima[Generation] >= Minima[Generation] then
      begin
        Verschiebung :=
          (Zielmitte - Minima[Generation] - Maxima[Generation]) div 2;
        for i := 1 to anzahl do
          if (ARaster[i][3] > 0) and (ARaster[i][5] = Generation) then
          begin
            Inc(ARaster[i][Querachse], Verschiebung);
            if ARaster[i][Querachse] < GlobalMinimum then
              GlobalMinimum := ARaster[i][Querachse];
          end;
      end;
    if GlobalMinimum < 2 then
      for i := 1 to anzahl do
        if ARaster[i][3] > 0 then
          Inc(ARaster[i][Querachse], 2 - GlobalMinimum);
  end;
end;

end.
