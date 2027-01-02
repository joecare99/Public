unit AHNFamilienblattParameter;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNFamilienblattParameter (formerly Unit17) - TForm17, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit17.pas and the original resource
  Source\Projects_AhnenWin\Form17.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Buttons, ExtCtrls, StdCtrls, Forms, Controls, Grids, DB, AHNDatenmodul, AHNGlobals, AHNHauptfenster, StrUtils, AHNDruckvorschau;

type
  TForm17 = class(TForm)
  published
    bbtFertig: TBitBtn; //2F0
    bbtAbbruch: TBitBtn; //2F4
    panWert1: TPanel; //2F8
    shpWert1: TShape; //2FC
    chkIDs: TCheckBox; //300
    chkQuellen: TCheckBox; //304
    chkTexte: TCheckBox; //308
    chkTaufpaten: TCheckBox; //30C
    chkBilderKinder: TCheckBox; //310
    chkTrauzeugen: TCheckBox; //314
    chkBekenntnis: TCheckBox; //318
    chkTodesursachen: TCheckBox; //31C
    chkBeruf: TCheckBox; //320
    chkEhenKinder: TCheckBox; //324
    chkHofname: TCheckBox; //328
    chkAndereSchreibweisen: TCheckBox; //32C
    chkSterbeAlter: TCheckBox; //330
    chkBilder: TCheckBox; //334
    radAllemarkieren: TRadioButton; //338
    radAllel246schen: TRadioButton; //33C
    chkDatensatzNr: TCheckBox; //340
    chkUID: TCheckBox;
    chkLetzteAenderung: TCheckBox;
    procedure radAllemarkierenClick(Sender: TObject); //00545014
    procedure fambeltern(AIn: AnsiString); //0053FD18
    procedure FormShow(Sender: TObject); //00545204
    procedure radAllel246schenClick(Sender: TObject); //0054510C
    procedure nam2(AIn: AnsiString); //0053CC38
    procedure bbtFertigClick(Sender: TObject); //005405C4
    procedure bbtAbbruchClick(Sender: TObject); //005405A0
    procedure gebstvn(AIn: AnsiString; AFlag: Integer); //0053D358, AFlag (ECX): alle 4 Aufrufe übergeben 0, im Body nie gelesen (toter Parameter)
    procedure gebst(AIn: AnsiString); //0053E878
  private
    FFamilienblattZeilen: TStringList;
    FAusgabeZeilen: TDataSet;
    FPersonen2: TDataSet;
    FPersonen7: TDataSet;
    FPersonen: TDataSet;
    FEhen2: TDataSet;
    FEhen3: TDataSet;
    FEhen4: TDataSet;
    FGedcomQuellenTitel: TDataSet;
    FAdoptionen: TDataSet;
    FOrte: TDataSet;
    procedure SicherstellenDaten;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BindeDaten(AAusgabeZeilen, APersonen2, APersonen7, APersonen,
      AEhen2, AEhen3, AEhen4, AGedcomQuellenTitel, AAdoptionen,
      AOrte: TDataSet);
    procedure UebertrageFamilienblattTextzeilen(AQuelle: TDataSet;
      AFeld: TField; AZiel: TStrings);
    property FamilienblattZeilen: TStringList read FFamilienblattZeilen;
  end;

var
  Form17: TForm17;

implementation

uses AHNVirtuelleFelder, AHNHelpers;

{$R ..\Forms\FamilienblattParameter.DFM}

constructor TForm17.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFamilienblattZeilen := TStringList.Create;
end;

destructor TForm17.Destroy;
begin
  FFamilienblattZeilen.Free;
  inherited Destroy;
end;

procedure TForm17.BindeDaten(AAusgabeZeilen, APersonen2, APersonen7, APersonen,
  AEhen2, AEhen3, AEhen4, AGedcomQuellenTitel, AAdoptionen,
  AOrte: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
  FPersonen2 := APersonen2;
  FPersonen7 := APersonen7;
  FPersonen := APersonen;
  FEhen2 := AEhen2;
  FEhen3 := AEhen3;
  FEhen4 := AEhen4;
  FGedcomQuellenTitel := AGedcomQuellenTitel;
  FAdoptionen := AAdoptionen;
  FOrte := AOrte;
end;

procedure TForm17.SicherstellenDaten;
begin
  if FAusgabeZeilen = nil then
    BindeDaten(DataModule2.AusgabeZeilenDataSet, DataModule2.Personen2DataSet,
      DataModule2.Personen7DataSet, DataModule2.PersonenDataSet,
      DataModule2.Ehen2DataSet, DataModule2.Ehen3DataSet,
      DataModule2.Ehen4DataSet, DataModule2.GedcomQuellenTitelDataSet,
      DataModule2.AdoptionenDataSet, DataModule2.OrteDataSet);
end;

procedure TForm17.UebertrageFamilienblattTextzeilen(AQuelle: TDataSet;
  AFeld: TField; AZiel: TStrings);
var
  Zeilen: TStringList;
  i: Integer;
begin
  Zeilen := TStringList.Create;
  try
    try
      AQuelle.First;
      while not AQuelle.EOF do
      begin
        Zeilen.Add(AFeld.AsString);
        AQuelle.Next;
      end;
    except
      { Preserve the prefix already copied by the original loop on read errors. }
      for i := 0 to Zeilen.Count - 1 do
        AZiel.Add(Zeilen[i]);
      raise;
    end;
    for i := 0 to Zeilen.Count - 1 do
      AZiel.Add(Zeilen[i]);
  finally
    Zeilen.Free;
  end;
end;


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm17.radAllemarkierenClick(Sender: TObject);
begin
  { (00545014) "alle markieren" - every checkbox of the parameters is checked. }
  chkIDs.Checked  := True;
  chkQuellen.Checked  := True;
  chkTexte.Checked  := True;
  chkTaufpaten.Checked  := True;
  chkBilderKinder.Checked  := True;
  chkTrauzeugen.Checked  := True;
  chkBekenntnis.Checked  := True;
  chkTodesursachen.Checked  := True;
  chkDatensatzNr.Checked  := True;
  chkBeruf.Checked := True;
  chkEhenKinder.Checked := True;
  chkHofname.Checked := True;
  chkAndereSchreibweisen.Checked := True;
  chkSterbeAlter.Checked := True;
  chkBilder.Checked := True;
  chkUID.Checked := True;
  chkLetzteAenderung.Checked := True;
end;

procedure sub_0053D06C(ALine: AnsiString; var AErgebnis: AnsiString);
var
  i: Integer;
  s: AnsiString;
begin
  { 0053D06C: Twin of sub_00576FF8 (Unit3) - date normalizer of the
    Familienblatt. Evaluates the prefixes ("..", "HK ", "vor...",
    "nach..."), strips leading dots/blanks, then the remaining dots. }
  AErgebnis := ALine;
  s := ALine;
  if Trim(s) = '..' then
  begin
    AErgebnis := '';
    Exit;
  end;
  if Copy(s, 1, 2) = 'HK' then
  begin
    AErgebnis := 'HK ' + Copy(s, 4, 7);
    Exit;
  end;
  if Pos('vo.r', s) > 0 then
  begin
    AErgebnis := Copy(s, 1, 2) + Copy(s, 4, 1) + ' ' + RightStr(s, 4);
    Exit;
  end;
  if Pos('na.ch', s) > 0 then
  begin
    AErgebnis := Copy(s, 1, 2) + Copy(s, 4, 2) + ' ' + RightStr(s, 4);
    Exit;
  end;
  if Trim(s) = '' then
    Exit;
  AErgebnis := '';
  while (Length(s) > 0) and ((s[1] = '.') or (s[1] = ' ')) do
    s := Copy(s, 2, 9);
  AErgebnis := s;
  if (Length(s) > 0) and (s[1] > '9') then
  begin
    AErgebnis := '';
    for i := 1 to Length(s) do
      if s[i] <> '.' then
        AErgebnis := AErgebnis + s[i];
    if Length(AErgebnis) > 0 then
      for i := 1 to Length(AErgebnis) do
        if AErgebnis[i] < ':' then
        begin
          Insert(' ', AErgebnis, i);
          Break;
        end;
  end;
end;

procedure TForm17.fambeltern(AIn: AnsiString);
var
  v: Integer;
  s, nn, dat: AnsiString;
begin
  SicherstellenDaten;
  { 0053FD18: Writes the parents' section of the Familienblatt into
    Table14 (Zeile [1E8]): one empty row per existing parent pair
    (then "Vater : "/"Mutter: " name lines via nam2/gebst), then walks
    Table10 ('num' index, FindKey on Table1Vater) where Epnum =
    Table1Mutter emits spouse lines 'oo (S) ', 'oo (K) ', 'oo' or
    '(o-o)' with normalized dates; unconditional Table14.Post per
    matching row. gSachZeilenZaehler counts rows (+1 pair, +3 per parent). }
  if (FPersonen.FieldByName('Vater').AsInteger > 0) or
    (FPersonen.FieldByName('Mutter').AsInteger > 0) then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.Post;
    Inc(gSachZeilenZaehler);
  end;
  if FPersonen.FieldByName('Vater').AsInteger > 0 then
  begin
    v := FPersonen.FieldByName('Vater').AsInteger;
    DataModule2.Suche(FPersonen2, [v]);
    s := AIn + 'Vater : ';                                  {0053FDC8 CatN3}
    nam2(s);
    s := AIn + '           ';                               {0053FDEA CatN3}
    gebst(s);
    Inc(gSachZeilenZaehler, 3);
  end;
  DataModule2.Sortiere(FEhen2, soNummer);                   {0053FE0D}
  v := FPersonen.FieldByName('Vater').AsInteger;
  if DataModule2.Suche(FEhen2, [v]) then
    while not FEhen2.Eof do                    {005403BF loop}
    begin
      if FEhen2.FieldByName('Epnum').AsInteger =               {0053FE45..63}
        FPersonen.FieldByName('Mutter').AsInteger then
      begin
        FAusgabeZeilen.Append;                         {0053FE71}
        if Pos('Ehes', FEhen2.FieldByName('Verbind').AsString) > 0 then {0053FE8E}
        begin
          if (FEhen2.FieldByName('Saort').AsString <> '') or   {0053FE9B..FEAF}
            (FEhen2.FieldByName('Sajahr').AsString <> '') then
          begin
            DataModule2.Suche(FOrte, [FEhen2.FieldByName('Saort').AsString]);
            if FEhen2.FieldByName('Sajahr').AsString <> '' then {0053FF07}
            begin
              dat := FEhen2.FieldByName('Satag').AsString + '.' +   {0053FF5F CatN5}
                FEhen2.FieldByName('Samonat').AsString + '.' +
                FEhen2.FieldByName('Sajahr').AsString;
              sub_0053D06C(dat, nn);                        {0053FF6F}
              FAusgabeZeilen.FieldByName('Zeile').AsString :=          {0053FFA8 CatN4}
                AIn + '           oo (S) ' + nn +
                TrimRight(' ' + FEhen2.FieldByName('Saort').AsString);
            end;
          end
          else if (FEhen2.FieldByName('Hort').AsString <> '') or  {0053FFD7/ED}
            (FEhen2.FieldByName('Hjahr').AsString <> '') then
          begin
            DataModule2.Suche(FOrte, [FEhen2.FieldByName('Hort').AsString]);
            if FEhen2.FieldByName('Hjahr').AsString <> '' then {0054003A}
            begin
              dat := FEhen2.FieldByName('Htag').AsString + '.' +
                FEhen2.FieldByName('Hmonat').AsString + '.' +
                FEhen2.FieldByName('Hjahr').AsString;         {005400B1 CatN5}
              sub_0053D06C(dat, nn);                        {005400C1}
              if FEhen2.FieldByName('Htag').AsString = 'HK' then {00540058}
                FAusgabeZeilen.FieldByName('Zeile').AsString :=        {005401F1 CatN4}
                  AIn + '           oo ' + nn +
                  TrimRight(' ' + FEhen2.FieldByName('Hort').AsString)
              else
                FAusgabeZeilen.FieldByName('Zeile').AsString :=        {00540105 CatN4}
                  AIn + '           oo (K) ' + nn +
                  TrimRight(' ' + FEhen2.FieldByName('Hort').AsString);
            end;
          end
          else
            FAusgabeZeilen.FieldByName('Zeile').AsString :=            {0054021F CatN3}
              AIn + '            oo';
        end
        else                                                {0054023F o-o}
        begin
          DataModule2.Suche(FOrte, [FEhen2.FieldByName('Hort').AsString]);
          if Trim(FEhen2.FieldByName('Verbind').AsString) <> '' then {0054029C}
          begin
            dat := FEhen2.FieldByName('Htag').AsString + '.' +
              FEhen2.FieldByName('Hmonat').AsString + '.' +
              FEhen2.FieldByName('Hjahr').AsString;             {00540305 CatN5}
            sub_0053D06C(dat, nn);                           {0054031B}
            FAusgabeZeilen.FieldByName('Zeile').AsString :=             {00540371 CatN5}
              AIn + '           (o-o ' + nn +
              TrimRight(' ' + FEhen2.FieldByName('Hort').AsString) + ')';
          end;
        end;
        FAusgabeZeilen.Post;                           {00540391 vtbl+248}
      end;
      FEhen2.Next;                             {005403A9}
    end;
  if FPersonen.FieldByName('Mutter').AsInteger > 0 then            {005403E3}
  begin
    v := FPersonen.FieldByName('Mutter').AsInteger;
    DataModule2.Suche(FPersonen2, [v]);
    s := AIn + 'Mutter: ';                                  {00540422 CatN3}
    nam2(s);
    s := AIn + '           ';                               {00540445 CatN3}
    gebst(s);
    Inc(gSachZeilenZaehler, 3);
  end;
end;

procedure TForm17.FormShow(Sender: TObject);
begin
  SicherstellenDaten;
  { (00545204) The table of the parameters of the family chart is opened
    with the index 'tit' and positioned on the first record. }
  FGedcomQuellenTitel.Open;
  DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);
  FGedcomQuellenTitel.First;
end;

procedure TForm17.radAllel246schenClick(Sender: TObject);
begin
  { (0054510C) "alle l'oschen" - every checkbox of the parameters is unchecked. }
  chkIDs.Checked  := False;
  chkQuellen.Checked  := False;
  chkTexte.Checked  := False;
  chkTaufpaten.Checked  := False;
  chkBilderKinder.Checked  := False;
  chkTrauzeugen.Checked  := False;
  chkBekenntnis.Checked  := False;
  chkTodesursachen.Checked  := False;
  chkDatensatzNr.Checked  := False;
  chkBeruf.Checked := False;
  chkEhenKinder.Checked := False;
  chkHofname.Checked := False;
  chkAndereSchreibweisen.Checked := False;
  chkSterbeAlter.Checked := False;
  chkBilder.Checked := False;
  chkUID.Checked := False;
  chkLetzteAenderung.Checked := False;
end;

procedure TForm17.nam2(AIn: AnsiString);
var
  s, t: AnsiString;
begin
  SicherstellenDaten;
  { 0053CC38: Builds the name output line "s" for the family sheet
    from the caller's name text AIn plus the current Table3 person,
    gated by the sheet's checkboxes; writes both strings to Table14.
    AIn is cleared in two listing-faithful edge cases (see below). }
  s := '';
  if chkDatensatzNr.Checked then
  begin
    t := UmlautObercase(FPersonen2.FieldByName('Name').AsString);
    s := AIn + t + ' ' + FPersonen2.FieldByName('Vornamen').AsString +
      ' (DS ' + IntToStr(FPersonen2.FieldByName('Nummer').AsInteger) + ')';
  end
  else if Pos('                oo ', AIn) > 0 then
  begin
    t := UmlautObercase(FPersonen2.FieldByName('Name').AsString);
    s := AIn + #13#10 + '                    ' + t + ' ' +
      FPersonen2.FieldByName('Vornamen').AsString;
  end
  else
  begin
    t := UmlautObercase(FPersonen2.FieldByName('Name').AsString);
    s := AIn + t + ' ' + FPersonen2.FieldByName('Vornamen').AsString;
  end;
  if chkIDs.Checked then
    if FPersonen2.FieldByName('IDNR').AsString <> '' then
      s := s + ' (ID: ' + FPersonen2.FieldByName('IDNR').AsString + ')';
  if chkBeruf.Checked then
    if FPersonen2.FieldByName('Beruf').AsString <> '' then
      s := s + ', ' + FPersonen2.FieldByName('Beruf').AsString;
  if chkHofname.Checked then
    if FPersonen2.FieldByName('Hausname').AsString <> '' then
      s := s + ', ' + FPersonen2.FieldByName('Hausname').AsString;
  if chkBekenntnis.Checked then
    if FPersonen2.FieldByName('Religion').AsString <> '' then
      s := s + ', ' + FPersonen2.FieldByName('Religion').AsString;
  if Copy(AIn, 1, 5) = '     ' then
    AIn := Copy(AIn, 1, Length(AIn) - Length(TrimLeft(AIn)))
  else if Trim(AIn) <> '' then
    AIn := ''; {0053CF57: verbatim - nonempty AIn is cleared here
      (LStrClr [ebp-4]); listing-faithful. }
  if s <> '' then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := s;
    FAusgabeZeilen.FieldByName('Nm2').AsString := AIn;
    FAusgabeZeilen.Post;
  end;
  s := PersonenfelderFuerAusgabe(FPersonen2.FieldByName('Kommentar').AsString,
    chkUID.Checked, chkLetzteAenderung.Checked);
  if s <> '' then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := AIn + s;
    FAusgabeZeilen.Post;
    Inc(gSachZeilenZaehler);
  end;
end;

{ *************************************************************** }
{ TForm17.BitBtn1Click                                            }
{ AHNENWIN 5.1 - Familienblatt-Report (listenerisch nach         }
{ Projects_AhnenWin/Unit17.pas, Original 005405C4..00544A67).    }
{ Listing-faithful: Verhalten wie das Original, keine Byte-      }
{ genaue Uebersetzung; Angaben 0054xxxx = Originaladressen; }
{ Aenderungen/Quirks sind als Kommentare dokumentiert.           }
{ *************************************************************** }
procedure TForm17.bbtFertigClick(Sender: TObject);
var
  s1, s2, s3, s4, t, u: AnsiString;  { Sammelpuffer, Temp; s3/s4 neu [ebp-x aj] }
  geschH: AnsiString;                 { Geschlecht Hauptperson [ebp-0C] }
  n, nrMain, nrPartner, nrKind, r, k, chI, cm, nAdop: Integer; { Loop-Zaehler/FindKeys }
  kidFlg: Integer;                      { Kind-Fundflag [ebp-2C] }
  row, nrSave: Integer;                 { Kinderschleifen-Index [edi],
                                          gespeicherte Table3-Nummer [ebp-34] }
  kommentarZeilen: TStringList;
  hatEhezeile: Boolean;
begin
  SicherstellenDaten;
  { 005405EE: Nur wenn gModus = 'Fbml' (Familienblatt im
    Html-Container), wird hier weitergemacht; ansonsten faellt
    dieUnit in den Html-Abruch (FamblHTML mit ModalResult 2). }
  if gModus = 'Fbml' then
  begin
    ModalResult := 2;                        { 00540606: FModalResult[esi+24C] }
    Form1.FamblHTML;                         { 00540619: vollstaendiger Html-Weg }
    Exit;                                    { 0054061E: jmp 00544A67 }
  end;

  { 00540623: Flag gIntWert17 setzen, Formular ausblenden,
    Anzeige aktualisieren, Ausgabedatei (Table14) oeffnen. }
  gIntWert17 := 1;                        { 00540629: ds:[61EFD0] := 1 }
  Self.Visible := False;                     { 0054062D: TCustomForm.SetVisible }
  Form1.Refresh;                             { 00540640: TControl.Refresh }
  FAusgabeZeilen.Open;                  { 0054064D: TDataSet.Open ([0061EF08]+0E8) }
  gSachZeilenZaehler := 0;                        { 00540654: Sach-Reset (Zeilenzaehler) }
  n := 0;                                    { 0054065B: Kind-Zaehler [ebp-30] := 0 }
  s1 := '';                                  { 00540661: LStrClr [ebp-10] }
  s2 := '';                                  { 00540666: LStrClr [ebp-4] }

  nrMain := FPersonen.FieldByName('Nummer').AsInteger;  { 00540670: Feld 534 (Table1) }
  DataModule2.Sortiere(FPersonen2, soStandard);        { 00540685: TTable.SetIndexName('') }
  DataModule2.Suche(FPersonen2, [nrMain]);     { 0054069E: FindKey-Schluesselpuffer [ebp-44] }
  geschH := UpperCase(FPersonen2.FieldByName('Geschlecht').AsString); { 005406A3: [ebp-0C] }
  gStrWert1 := 'Familienblatt';          { 005406BE: @LStrAsg }

  { 005406CD: Kopfzeilen-Name; bei CheckBox9 mit DS-Nummer
    (CatN 6 Argumente), sonst kurz (CatN 3 Argumente). }
  t := '';
  t := UmlautObercase(FPersonen2.FieldByName('Name').AsString);      { 005406DF: Name (610) }
  if chkDatensatzNr.Checked then                     { 005406D5 }
    gUntertitel := t + ' ' + FPersonen2.FieldByName('Vornamen').AsString +
      ' (DS ' + IntToStr(FPersonen2.FieldByName('Nummer').AsInteger) + ')'
  else                                          { 0054074F }
    gUntertitel := t + ' ' + FPersonen2.FieldByName('Vornamen').AsString;   { CatN 3 }

  { 0054079B / 00540801: IDNR (CB1) als " (ID: …)" anhängen. }
  if chkIDs.Checked and
     (FPersonen2.FieldByName('IDNR').AsString <> '') then   { 005407BD: cmp String<>nil }
    gUntertitel := gUntertitel + ' (ID: ' +
      Trim(FPersonen2.FieldByName('IDNR').AsString) + ')';

  { 00540801 / 00540857: Beruf (CB11) und Hausname (CB13)
    jeweils mit Voransatz ", " anhängen. }
  if chkBeruf.Checked and
     (FPersonen2.FieldByName('Beruf').AsString <> '') then   { 00540813: Beruf (620) }
    gUntertitel := gUntertitel + ', ' + FPersonen2.FieldByName('Beruf').AsString;
  if chkHofname.Checked and
     (FPersonen2.FieldByName('Hausname').AsString <> '') then { 00540869: Hausname (698) }
    gUntertitel := gUntertitel + ', ' + FPersonen2.FieldByName('Hausname').AsString;
  if chkBekenntnis.Checked and
     (FPersonen2.FieldByName('Religion').AsString <> '') then { 005408BF: Religion (61C) }
    gUntertitel := gUntertitel + ', ' + FPersonen2.FieldByName('Religion').AsString;

  { 0054090F: Klammer "(gebJahr - stJahr)":
    QUIRK: die Testbedingung liest Table1-Gebjahr (55C),
    der angehängte Wert kommt aber von Table3-Gebjahr (62C). }
  if FPersonen.FieldByName('Gebjahr').AsString <> '' then   { 00540915: QUIRK 55C }
    gUntertitel := gUntertitel + ' (' + FPersonen2.FieldByName('Gebjahr').AsString + ' - '
  else                                       { 00540966 }
    gUntertitel := gUntertitel + ' ( - ';
  if FPersonen2.FieldByName('Stjahr').AsString <> '' then    { 00540980: Stjahr (654) }
    gUntertitel := gUntertitel + FPersonen2.FieldByName('Stjahr').AsString + ')'
  else                                       { 005409CC }
    gUntertitel := gUntertitel + ')';

  { 005409E0: Quelle (CB2): wenn die Quellennummer von
    gIntReserve172 abweicht und in Table38 gefunden wird,
    wird Zeile "Qu.: <Titel>." an s2 angehaengt. }
  if chkQuellen.Checked and
     (FPersonen2.FieldByName('Quelle').AsString <> IntToStr(gIntReserve172)) and
     DataModule2.Suche(FGedcomQuellenTitel, [FPersonen2.FieldByName('Quelle').AsString]) then
    s2 := s2 + 'Qu.: ' + FGedcomQuellenTitel.FieldByName('Titel').AsString + '.' + #13#10;

  { 00540AA1: Schreibw. (CB14): "Schreibw.: <Namex>" per Zeile. }
  if chkAndereSchreibweisen.Checked and
     (FPersonen2.FieldByName('Namex').AsString <> '') then
    s2 := s2 + 'Schreibw.: ' + Trim(FPersonen2.FieldByName('Namex').AsString) + #13#10;

  { 00540B29: Geburtszeile: "* <Tag>.<Monat>.<Jahr>" (gekomprimiert
    ueber sub_0053D06C). QUIRK: CatN(5) wurde mit 5 der 7
    gepushten Argumente aufgerufen; die beiden uebrig
    bleibenden ("s2" und "* ") fliessen als CatN(3)-Argumente
    des naechsten Calls mit ein (siehe Original). }
  t := FPersonen2.FieldByName('Gebtag').AsString + '.' + FPersonen2.FieldByName('Gebmonat').AsString + '.' +
    FPersonen2.FieldByName('Gebjahr').AsString;
  u := '';                                     { sub-Ziel vor CatN(3) }
  sub_0053D06C(t, u);
  s2 := s2 + '* ' + u;                       { CatN(3) + Datum }

  { 00540BBA: Geburtsort (630) als Leerraum-Zusatz an s2. }
  if FPersonen2.FieldByName('Gebort').AsString <> '' then   { 00540BD4 }
    s2 := s2 + ' ' + FPersonen2.FieldByName('Gebort').AsString;

  { 00540C04: Quelle2 (CB2) mit Quelleg (670): Quelle in
    eckige Klammern, wenn Quellennummer abweicht und
    Table38-Satz gefunden wird. }
  if chkQuellen.Checked and
     (FPersonen2.FieldByName('Quelleg').AsString <> IntToStr(gIntReserve172)) and
     DataModule2.Suche(FGedcomQuellenTitel, [FPersonen2.FieldByName('Quelleg').AsString]) then
    s2 := s2 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';

  { 00540CBB: Table14 zuruecksetzen (Close/EmptyTable/Open) und
    den ersten Satz mit der Zeile s2 posten; Zeilenzaehler + 1. }
  FAusgabeZeilen.Close;                 { 00540CC2: TDataSet.Close }
  DataModule2.LeereTabelle(FAusgabeZeilen);            { 00540CD0: TTable.EmptyTable }
  FAusgabeZeilen.Open;                  { 00540CDA: TDataSet.Open }
  FAusgabeZeilen.Append;                { 00540CEA: TDataSet.Append }
  FAusgabeZeilen.FieldByName('Zeile').AsString := s2;   { 00540CEF: Zeile (1E8) }
  FAusgabeZeilen.Post;                  { 00540D02: TDataSet.Post }
  Inc(gSachZeilenZaehler);                        { 00540D12: Zeilenzaehler }

  { 00540D2B: Taufe-Zeile, falls Tauftag oder (gehandelt) Taufort
    angegeben ist; das Datum geht durch sub_0053D06C. Die Zeile
    beginnt mit '~ ' und ueberschreibt s2 (Cat3-Quirk). }
  s2 := '';
  if (FPersonen2.FieldByName('Tauftag').AsString <> '') or
     (FPersonen2.FieldByName('Taufmonat').AsString <> '') or
     (FPersonen2.FieldByName('Taufjahr').AsString <> '') or
     (Trim(FPersonen2.FieldByName('Taufort').AsString) <> '') then
  begin
    t := FPersonen2.FieldByName('Tauftag').AsString + '.' + FPersonen2.FieldByName('Taufmonat').AsString +
      '.' + FPersonen2.FieldByName('Taufjahr').AsString;
    { 00540DE1: QUIRK @LStrCat3 ueberschreibt s2 vollstaendig
      (kein Anhaengen!) - Qu./Schreibzeilen stehen schon in
      Table14; s2 beginnt die neue Taufe-Zeile. }
    u := '';
    sub_0053D06C(t, u);
    s2 := '~ ' + u;
    if FPersonen2.FieldByName('Taufort').AsString <> '' then   { 00540DF4: Taufort (640) }
      s2 := s2 + ' ' + FPersonen2.FieldByName('Taufort').AsString;
  end;

  { 00540E3F: Quelle3 (CB2) mit Quelle-B-Stand; s2 += ' [Titel]'. }
  if (s2 <> '') and chkQuellen.Checked and
     (FPersonen2.FieldByName('Quellet').AsString <> IntToStr(gIntReserve172)) and
     DataModule2.Suche(FGedcomQuellenTitel, [FPersonen2.FieldByName('Quellet').AsString]) then
    s2 := s2 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';

  { 00540EEF: Taufe-Zeile (falls aktiviert) nach Table14. }
  if s2 <> '' then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := s2;
    FAusgabeZeilen.Post;
    Inc(gSachZeilenZaehler);
  end;

  { 00540F25: Taufpaten (CB4): neue Zeile "TP: <Taufpat>" (Cat3-
    Ueberschreib-Quirk) und gehaengter Table14-Satz. }
  if chkTaufpaten.Checked and (FPersonen2.FieldByName('Taufpat').AsString <> '') then  { 00540F4A }
  begin
    s2 := 'TP: ' + FPersonen2.FieldByName('Taufpat').AsString;       { 00540F66: @LStrCat3 (K20) }
    FAusgabeZeilen.Append;                { 00540F79: TDataSet.Append }
    FAusgabeZeilen.FieldByName('Zeile').AsString := s2;   { 00540F86: Zeile (1E8) }
    FAusgabeZeilen.Post;                  { 00540FA3: TDataSet.Post }
    Inc(gSachZeilenZaehler);                        { 00540FA9 }
  end;

  { 00540FA F: Sterbezeile (Sterbedatum) mit Ersatzüfung Stort. }
  s2 := '';
  if (FPersonen2.FieldByName('Sttag').AsString <> '') or
     (FPersonen2.FieldByName('Stmonat').AsString <> '') or
     (FPersonen2.FieldByName('Stjahr').AsString <> '') or
     (Trim(FPersonen2.FieldByName('Stort').AsString) <> '') then
  begin
    t := FPersonen2.FieldByName('Sttag').AsString + '.' + FPersonen2.FieldByName('Stmonat').AsString +
      '.' + FPersonen2.FieldByName('Stjahr').AsString;
      u := '';
    sub_0053D06C(t, u);
    s2 := '+ ' + u;                         { 00541080: Cat3-Quirk }
    if FPersonen2.FieldByName('Stort').AsString <> '' then  { 0054108B: Stort (658) }
      s2 := s2 + ' ' + FPersonen2.FieldByName('Stort').AsString;
  end;

  { 005410C F: Alter (CB15) und Todesursache (CB8) je in
    Klammern an s2 haengen. }
  if chkSterbeAlter.Checked and (FPersonen2.FieldByName('Alter').AsString <> '') then
    s2 := s2 + ' (' + FPersonen2.FieldByName('Alter').AsString + ')';
  if chkTodesursachen.Checked and (FPersonen2.FieldByName('Todesurs').AsString <> '') then
    s2 := s2 + ' (' + FPersonen2.FieldByName('Todesurs').AsString + ')';

  { 00541191: Quelle4 (CB2) mit Quelles (678): Quelle in
    eckige Klammern an s2 haengen. }
  if (s2 <> '') and chkQuellen.Checked and
     (FPersonen2.FieldByName('Quelles').AsString <> IntToStr(gIntReserve172)) and
     DataModule2.Suche(FGedcomQuellenTitel, [FPersonen2.FieldByName('Quelles').AsString]) then
    s2 := s2 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';

  { 00541247: Sterbezeile (falls aktiviert) nach Table14. }
  if s2 <> '' then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := s2;
    FAusgabeZeilen.Post;
    Inc(gSachZeilenZaehler);
  end;

  { 0054127E: Beerdigungszeile mit Ersatzprüfung Begort, dann
    neue Zeile "# <Datum>" (Cat3-Quirk), Beginn an Stort. }
  s2 := '';
  if (FPersonen2.FieldByName('Begtag').AsString <> '') or
     (FPersonen2.FieldByName('Begmonat').AsString <> '') or
     (FPersonen2.FieldByName('Begjahr').AsString <> '') or
     (Trim(FPersonen2.FieldByName('Begort').AsString) <> '') then
  begin
    t := FPersonen2.FieldByName('Begtag').AsString + '.' + FPersonen2.FieldByName('Begmonat').AsString +
      '.' + FPersonen2.FieldByName('Begjahr').AsString;
    u := '';
    sub_0053D06C(t, u);
    s2 := '# ' + u;                         { 0054134A: Cat3 (K3C) }
    if FPersonen2.FieldByName('Begort').AsString <> '' then  { 00541356: Begort (66C) }
      s2 := s2 + ' ' + FPersonen2.FieldByName('Begort').AsString;
  end;

  { 0054139E: Quelle5 (CB2) mit Quelleb (67C): ' [Titel]'. }
  if (s2 <> '') and chkQuellen.Checked and
     (FPersonen2.FieldByName('Quelleb').AsString <> IntToStr(gIntReserve172)) and
     DataModule2.Suche(FGedcomQuellenTitel, [FPersonen2.FieldByName('Quelleb').AsString]) then
    s2 := s2 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';

  { 00541455: Beerdigungszeile (falls aktiviert) nach Table14. }
  if s2 <> '' then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := s2;
    FAusgabeZeilen.Post;
    Inc(gSachZeilenZaehler);
  end;

  { 0054148B: lebt(e) in <Lebensort>-Zeile (nur bei Lebensort). }
  if Trim(FPersonen2.FieldByName('Lebensort').AsString) <> '' then
  begin
    FAusgabeZeilen.Append;             { 005414BE: TDataSet.Append }
    FAusgabeZeilen.FieldByName('Zeile').AsString := 'lebt(e) in ' +
      Trim(FPersonen2.FieldByName('Lebensort').AsString);     { 005414EE: Cat3 }
    FAusgabeZeilen.Post;                { 0054150E: TDataSet.Post }
    Inc(gSachZeilenZaehler);                      { 00541514 }
  end;

  { 0054151A: Memo1 an der DBMemo1-Breite/ Größe ausrichten und leeren. }
  Form1.BearbeitenFrame.memKommentar.Width := Form1.TextFrame.dbmKommentar.Width;      { 00541531: TControl.SetWidth }
  Form1.BearbeitenFrame.memKommentar.Font.Size := Form1.TextFrame.dbmKommentar.Font.Size; { 0054155A: TFont.SetSize }
  Form1.BearbeitenFrame.memKommentar.Clear;                             { 00541577: TMemo.Clear }

  { 0054157D: Kommentar-Rohzeile (CB3): ohne Umbruch, BLOESSELKommentar
    ungekuerzt ausgeben (eigener Table14-Satz). }
  DataModule2.Suche(FPersonen2, [nrMain]);
  s1 := PersonenfelderFuerAusgabe(FPersonen2.FieldByName('Kommentar').AsString,
    chkUID.Checked, chkLetzteAenderung.Checked);
  if s1 <> '' then
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := s1;
    FAusgabeZeilen.Post;
    Inc(gSachZeilenZaehler);
  end;
  if chkTexte.Checked then
  begin
    DataModule2.Suche(FPersonen2, [nrMain]);   { 005415A0: FindKey-Schluessel }
    if Trim(SichtbarerKommentar(FPersonen2.FieldByName('Kommentar').AsString)) <> '' then
    begin
      FAusgabeZeilen.Append;             { 005415D9: TDataSet.Append }
      FAusgabeZeilen.FieldByName('Zeile').AsString :=
        SichtbarerKommentar(FPersonen2.FieldByName('Kommentar').AsString);
      FAusgabeZeilen.Post;               { TDataSet.Post }
      Inc(gSachZeilenZaehler);
    end;
  end;

  { 00541625: Adoptions-1: Zeile "adoptiert von <Vater> [und <Mutter>]"
    aus den Adoptiveltern (Table31-Zeilen Av/Am), nur wenn
    Kistat != 0. }
  s1 := '';                                  { 00541628: LStrClr [ebp-14] }
  FPersonen7.Open;                   { 00541633: TDataSet.Open }
  DataModule2.Sortiere(FPersonen7, soStandard);        { 00541644 }
  DataModule2.Suche(FPersonen7, [nrMain]);      { 00541660 }
  if FPersonen7.FieldByName('Kistat').AsString <> '' then      { 0054167F: Kistat (9D4) }
  begin
    FAdoptionen.Open;                 { 0054168D }
    DataModule2.Sortiere(FAdoptionen, soStandard);      { 0054169A }
    if DataModule2.Suche(FAdoptionen, [nrMain]) then       { 005416BF: Test al }
    begin
      if DataModule2.Suche(FPersonen7, [FAdoptionen.FieldByName('Av').AsInteger]) then  { 005416D9 }
      begin
        s1 := FPersonen7.FieldByName('Name').AsString + ' ' + FPersonen7.FieldByName('Vornamen').AsString;
        if FPersonen7.FieldByName('Beruf').AsString <> '' then   { 00541751: Beruf (960) }
          s1 := s1 + ', ' + FPersonen7.FieldByName('Beruf').AsString;
      end;
      if DataModule2.Suche(FPersonen7, [FAdoptionen.FieldByName('Am').AsInteger]) then  { 00541795 }
      begin
        if s1 <> '' then
          s1 := s1 + ' und ';                 { 005417B3: nur wenn s1 nicht leer }
        s1 := s1 + FPersonen7.FieldByName('Name').AsString + ' ' +
          FPersonen7.FieldByName('Vornamen').AsString;
        if FPersonen7.FieldByName('Beruf').AsString <> '' then   { 00541823: Beruf (960) }
          s1 := s1 + ', ' + FPersonen7.FieldByName('Beruf').AsString;
      end;
      if s1 <> '' then                        { 00541857 }
      begin
        FAusgabeZeilen.Append;           { 00541861 }
        { 0054186F: Cat3-Quirk: 'adoptiert von ' + s1 (kein Alt-Anhaengen) }
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'adoptiert von ' + s1;
        FAusgabeZeilen.Post;             { 00541897 }
        Inc(gSachZeilenZaehler);                   { 0054189F }
      end;
    end;
  end;

  { 005418A9: Adoptionsschleife 2 - weitere Adoptiveltern in s1:
    Index je Geschlecht der Hauptperson (adopv/adopm), dann
    ueber Table31 Zeilen laufen und namen in s1 collects. }
  s1 := '';                                   { 005418A9 }
  FAdoptionen.Open;                   { 005418B5 }
  t := UpperCase(FPersonen.FieldByName('Geschlecht').AsString);  { 548: Geschlecht }
  if t = 'M' then
    DataModule2.Sortiere(FAdoptionen, soAdoptionVater)   { 005418F8 }
  else if t = 'W' then
    DataModule2.Sortiere(FAdoptionen, soAdoptionMutter);  { 00541940 }
  if DataModule2.Suche(FAdoptionen, [nrMain]) then          { 00541977 }
  begin
    nAdop := 1;                                { 0054194A }
    while not FAdoptionen.EOF do
    begin
      if (FAdoptionen.FieldByName('Av').AsInteger = nrMain) or
         (FAdoptionen.FieldByName('Am').AsInteger = nrMain) then   { 00541A72/96 }
      begin
        if DataModule2.Suche(FPersonen7, [FAdoptionen.FieldByName('Nummer').AsInteger]) then
        begin
          if nAdop > 1 then
            s1 := s1 + '; ';                   { 005419B8: Separator ab Satz 2 }
          s1 := s1 + FPersonen7.FieldByName('Name').AsString + ' ' +
            FPersonen7.FieldByName('Vornamen').AsString;
          if FPersonen7.FieldByName('Beruf').AsString <> '' then
            s1 := s1 + ', ' + FPersonen7.FieldByName('Beruf').AsString;
        end;
        nAdop := nAdop + 1;
      end;
      FAdoptionen.Next;                { 00541A5C }
    end;
    if s1 <> '' then                           { 00541ABA }
    begin
      FAusgabeZeilen.Append;              { 00541AC4 }
      FAusgabeZeilen.FieldByName('Zeile').AsString := 'adoptierte: ' + s1;   { 00541AD6: Cat3 (CC8) }
      FAusgabeZeilen.Post;                { 00541AFA }
      Inc(gSachZeilenZaehler);                      { 00541B06 }
    end;
  end;

  { 00541B0C: Hauptsatz wiederfinden und Elternzeile aufrufen. }
  DataModule2.Suche(FPersonen2, [nrMain]);       { 00541B20 }
  fambeltern('');                             { 00541B29: TForm17.fambeltern }

  { 00541B2E: Ehe-Block nur ausgeben, wenn Grid1 already belegt ist. }
  FAusgabeZeilen.Open;                   { 00541B36 }
  if Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(0, nrPartner) then
  begin
    r := Form1.BearbeitenFrame.grdVerbindungen.RowCount;          { 00541B80..96 }
    if r > 0 then                             { 00541B8F: jl 00543FF3 }
    begin
      k := 0;                                  { 00541B99: Zeilenindex }
      while r > 0 do
      begin
        if not Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(k, nrPartner) then
        begin
          Inc(k);
          Dec(r);
          Continue;
        end;
        FAusgabeZeilen.Append;            { 00541BA2 }
        FAusgabeZeilen.FieldByName('Zeile').AsString := '---------------------------'; { 00541BB5 }
        FAusgabeZeilen.Post;              { 00541BCC }
        Inc(gSachZeilenZaehler);                    { 00541BD2 }
        DataModule2.Sortiere(FEhen2, soNummer);                   { 00541C14 }
        DataModule2.Suche(FEhen2, [nrMain]);                    { 00541C30 }
        { << innere Table10-Schleife; wurde in diesem Bereich
            _decodiert und ersetzt diese Zeichenfolge >>
          Der Schleifenkopf 00542688 prueft Nummer = mainNr;
          der Rueckfall 0054269E (Partner reposition) loest die
          Ehe-/Partner-Zeile nach der Schleife aus. ⇒} 
        { Wie im Listing: nur Datensaetze der Hauptperson Nutzen. }
        while not FEhen2.EOF do
        begin
          if FEhen2.FieldByName('Nummer').AsInteger = nrMain then
          begin
            s4 := '';                                      { 00541C3A }
            { 00541C42: nur Eheschliessungen dieses Partners }
            if FEhen2.FieldByName('Epnum').AsInteger = nrPartner then
            begin
              if Pos('Ehes', FEhen2.FieldByName('Verbind').AsString) > 0 then
                s4 := 'oo'
              else
                s4 := 'o-o';                  { 00541C5B/41C8C }
              hatEhezeile := False;
              if (FEhen2.FieldByName('Satag').AsString <> '') or
                 (FEhen2.FieldByName('Samonat').AsString <> '') or
                 (FEhen2.FieldByName('Sajahr').AsString <> '') or
                 (Trim(FEhen2.FieldByName('Saort').AsString) <> '') then
              begin
                u := '';
                sub_0053D06C(FEhen2.FieldByName('Satag').AsString + '.' +
                  FEhen2.FieldByName('Samonat').AsString + '.' +
                  FEhen2.FieldByName('Sajahr').AsString, u);
                s4 := 'oo (S) ' + u;
                if FEhen2.FieldByName('Saort').AsString <> '' then
                  s4 := s4 + ' ' + FEhen2.FieldByName('Saort').AsString;
                if chkQuellen.Checked and
                   (FEhen2.FieldByName('Saqu').AsString <> IntToStr(gIntReserve172)) and
                   DataModule2.Suche(FGedcomQuellenTitel, [FEhen2.FieldByName('Saqu').AsString]) then
                  s4 := s4 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';
                FAusgabeZeilen.Append;
                FAusgabeZeilen.FieldByName('Zeile').AsString := s4;
                FAusgabeZeilen.Post;
                if (Pos('Ehes', FEhen2.FieldByName('Verbind').AsString) > 0) and
                   chkTrauzeugen.Checked and
                   (FEhen2.FieldByName('Satrauz').AsString <> '') then
                begin
                  FAusgabeZeilen.Append;
                  FAusgabeZeilen.FieldByName('Zeile').AsString := 'TZ: ' +
                    FEhen2.FieldByName('Satrauz').AsString;
                  FAusgabeZeilen.Post;
                end;
                hatEhezeile := True;
              end;
              { Familienzeile H/oo/o-o: Geb.platz der Familie }
              if ((FEhen2.FieldByName('Htag').AsString <> '') and
                  (FEhen2.FieldByName('Htag').AsString <> 'HK')) or
                 (FEhen2.FieldByName('Hmonat').AsString <> '') or
                 (FEhen2.FieldByName('Hjahr').AsString <> '') or
                 (Trim(FEhen2.FieldByName('Hort').AsString) <> '') then
              begin
                if Pos('Ehes', FEhen2.FieldByName('Verbind').AsString) > 0 then
                begin
                  if FEhen2.FieldByName('Htag').AsString <> 'HK' then
                  begin
                    u := '';
                    sub_0053D06C(FEhen2.FieldByName('Htag').AsString + '.' +
                      FEhen2.FieldByName('Hmonat').AsString + '.' +
                      FEhen2.FieldByName('Hjahr').AsString, u);
                    s4 := 'oo (K) ' + u;
                  end
                  else
                  begin
                    u := '';
                    sub_0053D06C(FEhen2.FieldByName('Htag').AsString + '.' +
                      FEhen2.FieldByName('Hmonat').AsString + '.' +
                      FEhen2.FieldByName('Hjahr').AsString, u);
                    s4 := 'oo ' + u;
                  end;
                end
                else if Pos('ande', FEhen2.FieldByName('Verbind').AsString) > 0 then
                begin
                  u := '';
                  sub_0053D06C(FEhen2.FieldByName('Htag').AsString + '.' +
                    FEhen2.FieldByName('Hmonat').AsString + '.' +
                    FEhen2.FieldByName('Hjahr').AsString, u);
                  s4 := 'o-o ' + u;
                end;
                if FEhen2.FieldByName('Hort').AsString <> '' then
                  s4 := s4 + ' ' + FEhen2.FieldByName('Hort').AsString;
                if chkQuellen.Checked and
                   (FEhen2.FieldByName('Hqu').AsString <> IntToStr(gIntReserve172)) and
                   DataModule2.Suche(FGedcomQuellenTitel, [FEhen2.FieldByName('Hqu').AsString]) then
                  s4 := s4 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';
                FAusgabeZeilen.Append;
                FAusgabeZeilen.FieldByName('Zeile').AsString := s4;
                FAusgabeZeilen.Post;
                if (Pos('Ehes', FEhen2.FieldByName('Verbind').AsString) > 0) and
                   chkTrauzeugen.Checked and
                   (FEhen2.FieldByName('Trauz').AsString <> '') then
                begin
                  FAusgabeZeilen.Append;
                  FAusgabeZeilen.FieldByName('Zeile').AsString := 'TZ: ' +
                    FEhen2.FieldByName('Trauz').AsString;
                  FAusgabeZeilen.Post;
                end;
                hatEhezeile := True;
              end;
              if not hatEhezeile then
              begin
                FAusgabeZeilen.Append;
                FAusgabeZeilen.FieldByName('Zeile').AsString := s4;
                FAusgabeZeilen.Post;
              end;
                if (FEhen2.FieldByName('Schjahr').AsString <> '') or
                   (Trim(FEhen2.FieldByName('Schort').AsString) <> '') then
                begin
                  u := '';
                  sub_0053D06C(FEhen2.FieldByName('Schtag').AsString + '.' +
                    FEhen2.FieldByName('Schmonat').AsString + '.' +
                    FEhen2.FieldByName('Schjahr').AsString, u);
                  s4 := 'o|o ' + u;
                  if FEhen2.FieldByName('Schort').AsString <> '' then
                    s4 := s4 + ' ' + FEhen2.FieldByName('Schort').AsString;
                  if chkQuellen.Checked and
                     (FEhen2.FieldByName('Schqu').AsString <> IntToStr(gIntReserve172)) and
                     DataModule2.Suche(FGedcomQuellenTitel, [FEhen2.FieldByName('Schqu').AsString]) then
                    s4 := s4 + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']';
                  FAusgabeZeilen.Append;
                  FAusgabeZeilen.FieldByName('Zeile').AsString := s4;
                  FAusgabeZeilen.Post;
              end;
            end;
          end;
          { 0054266A: Satz-Rueckfall → naechster Satz }
          FEhen2.Next;
        end;

        { 0054269E: Rueckfall der inneren Schleife: der Ehepartnersatz }
        { wird durch den Index-Rueckfall aufgehoben und die       }
        { Partnerzeile geschrieben. }
        DataModule2.Sortiere(FEhen2, soStandard);         { 0054269F }
        DataModule2.Suche(FEhen2, [nrPartner]);    { 005426AF }
        if not DataModule2.Suche(FPersonen2, [nrPartner]) then
          raise Exception.CreateFmt('Familienblatt: Partnerperson %d wurde nicht gefunden.',
            [nrPartner]);
        nam2('   ');                                 { 005426C4: TForm17.nam2 }
        gebst('        ');                            { 005426D2: TForm17.gebst }
        if Trim(FPersonen2.FieldByName('Lebensort').AsString) <> '' then
        begin
          FAusgabeZeilen.Append;               { 0054270B }
          { 00542731: Cat3 – neun Leerzeichen + Text }
          FAusgabeZeilen.FieldByName('Zeile').AsString := '         lebt(e) in ' +
            Trim(FPersonen2.FieldByName('Lebensort').AsString);
          FAusgabeZeilen.Post;                  { 00542761 }
          Inc(gSachZeilenZaehler);                       { 00542767 }
        end;

        { FindKeys wieder herstellen (Uebergabe an Folgeblöcke). }
        DataModule2.Suche(FPersonen, [nrPartner]);    { 00542777 }
        DataModule2.Suche(FPersonen, [nrMain]);       { 00542790 }
        DataModule2.Suche(FPersonen2, [nrPartner]);    { 005427A9 }

        { Anzeigen-Justage fuer den Textbereich. }
        Form1.BearbeitenFrame.memKommentar.Clear;
        Form1.BearbeitenFrame.memKommentar.Width := Form1.TextFrame.dbmKommentar.Width;
        Form1.BearbeitenFrame.memKommentar.Font.Size := Form1.TextFrame.dbmKommentar.Font.Size;

        { 0054281B: Kommentar-Zeilen (CB3) der Partnerperson
          Zeile je Memo1.GetLines[i] ausgeben. }
        if chkTexte.Checked and
           (SichtbarerKommentar(FPersonen2.FieldByName('Kommentar').AsString) <> '') then
        begin
          kommentarZeilen := TStringList.Create;
          try
            kommentarZeilen.Text :=
              SichtbarerKommentar(FPersonen2.FieldByName('Kommentar').AsString);
            for cm := 0 to kommentarZeilen.Count - 1 do
            begin
              FAusgabeZeilen.Append;
              FAusgabeZeilen.FieldByName('Zeile').AsString := '   ' +
                kommentarZeilen[cm];
              FAusgabeZeilen.Post;
            end;
          finally
            kommentarZeilen.Free;
          end;
        end;

        { 00542914: Adoptionsblock der Partnerperson (Table17/Table31). }
        s1 := '';                                  { 00542914: LStrClr }
        FPersonen7.Open;                   { 0054291E: TDataSet.Open }
        DataModule2.Sortiere(FPersonen7, soStandard);        { 00542933: SetIndexName }
        DataModule2.Suche(FPersonen7, [nrPartner]);  { 0054294F }
        { QUIRK: Kistat-Prufung als roher String-Leer-Vergleich (jbe). }
        if FPersonen7.FieldByName('Kistat').AsString <> '' then { 0054295C/6E }
        begin
          FAdoptionen.Open;                 { 0054297C: TDataSet.Open }
          DataModule2.Sortiere(FAdoptionen, soStandard);        { 00542989 }
          if DataModule2.Suche(FAdoptionen, [nrPartner]) then { 0054299A/AE, je 42B42 }
          begin
            if DataModule2.Suche(FPersonen7,           { 005429CB, je 42A70 }
                [FAdoptionen.FieldByName('Av').AsInteger]) then
            begin
              s1 := FPersonen7.FieldByName('Name').AsString + ' ' + { 00542A13/21: CatN3 }
                FPersonen7.FieldByName('Vornamen').AsString;
              { QUIRK: Av/Am gehoeren zu Table17, nicht zu Table3. }
              if FPersonen7.FieldByName('Beruf').AsString <> '' then { 00542A26/40 }
                s1 := s1 + ', ' + FPersonen7.FieldByName('Beruf').AsString; { 00542A45/6B }
            end;
            if DataModule2.Suche(FPersonen7,           { 00542A84/91, je 42B42 }
                [FAdoptionen.FieldByName('Am').AsInteger]) then
            begin
              if s1 <> '' then
                s1 := s1 + ' und ';               { 00542AAA..AC: LStrCat }
              s1 := s1 + FPersonen7.FieldByName('Name').AsString + ' ' + { 00542AB1: CatN4 }
                FPersonen7.FieldByName('Vornamen').AsString;
              if FPersonen7.FieldByName('Beruf').AsString <> '' then { 00542AF8/12 }
                s1 := s1 + ', ' + FPersonen7.FieldByName('Beruf').AsString; { 00542B35/3D }
            end;
            if s1 <> '' then                        { 00542B42/46 }
            begin
              FAusgabeZeilen.Append;               { 00542B50 }
              FAusgabeZeilen.FieldByName('Zeile').AsString := ' '; { 00542B5D }
              FAusgabeZeilen.Post;                 { 00542B74 }
              FAusgabeZeilen.Append;               { 00542B82 }
              FAusgabeZeilen.FieldByName('Zeile').AsString := '   adoptiert von ' + s1; { 00542B8D/95 }
              FAusgabeZeilen.Post;                 { 00542BB8 }
              Inc(gSachZeilenZaehler);                       { 00542BC0 }
            end;
          end;
        end;

        { 00542BC6: Adoptierte Kinder der Partnerperson (Indizes adopv/adopm,
          Indexwahl nach Geschlecht der Partnerperson: zwei getrennte
          UpperCase-Passes, kein true-else-if ueber Mischwerte). }
        s1 := '';                                  { 00542BC6: LStrClr }
        FAdoptionen.Open;                   { 00542BD6: TDataSet.Open }
        DataModule2.Suche(FPersonen7, [nrPartner]);  { 00542BE5..2BF2 }
        t := UpperCase(FPersonen7.FieldByName('Geschlecht').AsString); { 00542BF7..16 }
        if t = 'M' then
          DataModule2.Sortiere(FAdoptionen, soAdoptionVater)   { 00542C2B..3A }
        else if t = 'W' then
          DataModule2.Sortiere(FAdoptionen, soAdoptionMutter);  { 00542C6E..82 }
        chI := 1;                                    { 00542C87 }
        if DataModule2.Suche(FAdoptionen, 
            [FPersonen7.FieldByName('Nummer').AsInteger]) then { 00542CA0..B2, je 42E7B }
        begin
          while not FAdoptionen.EOF do
          begin
            { Adoptionsfenster: blaue Zeilen nur, solange Av/Am =
              Nummer der Partnerperson; sonst Schleifenende. }
            if (FAdoptionen.FieldByName('Av').AsInteger <>
                  FPersonen7.FieldByName('Nummer').AsInteger) and
               (FAdoptionen.FieldByName('Am').AsInteger <>
                  FPersonen7.FieldByName('Nummer').AsInteger) then { 00542DAF..D1, Else-Aus }
              Break;
            if DataModule2.Suche(FPersonen7,                  { 00542CD3, je 42D91 }
                [FAdoptionen.FieldByName('Nummer').AsInteger]) then
            begin
              if chI > 1 then
                s1 := s1 + '; ';                    { 00542CED/FA: LStrCat }
              s1 := s1 + FPersonen7.FieldByName('Name').AsString + ' ' + { 00542CFF/41: CatN4 }
                FPersonen7.FieldByName('Vornamen').AsString;
              if FPersonen7.FieldByName('Beruf').AsString <> '' then { 00542D56/60 }
                s1 := s1 + ', ' + FPersonen7.FieldByName('Beruf').AsString; { 00542D83/8B }
              chI := chI + 1;                       { 00542D90 }
            end;
            FAdoptionen.Next;               { 00542D93 }
          end;
          if s1 <> '' then                           { 00542DF7/DFB }
          begin
            FAusgabeZeilen.Append;               { 00542E05 }
            FAusgabeZeilen.FieldByName('Zeile').AsString := ' '; { 00542E12 }
            FAusgabeZeilen.Post;                 { 00542E27 }
            FAusgabeZeilen.Append;               { 00542E37 }
            FAusgabeZeilen.FieldByName('Zeile').AsString := '   adoptierte: ' + s1; { 00542E42/4F }
            FAusgabeZeilen.Post;                 { 00542E65 }
            Inc(gSachZeilenZaehler);                       { 00542E75 }
          end;
        end;

        { 00542E7B: FindKeys des Partners wiederherstellen, Elternblock
          mit 5 Leerzeichen Praefix, dann eigene Ehe(n) der Partnerperson
          (Table18 'num') als oo/o-o-Zeile, posteriert. }
        DataModule2.Suche(FPersonen, [nrPartner]);    { 00542E85/8F }
        fambeltern('     ');                       { 00542E94/9B }
        DataModule2.Suche(FPersonen, [nrMain]);       { 00542EA0..EB4 }
        DataModule2.Suche(FPersonen2, [nrPartner]);    { 00542EC6..ECD }
        FEhen4.Open;                   { 00542ED2..EDA }
        DataModule2.Sortiere(FEhen4, soNummer);     { 00542EE7/2EC }
        DataModule2.Sortiere(FPersonen7, soStandard);         { 00542EF9/2FB }
        t := '';                                    { 00542F00/2F03: LStrClr [ebp-18] }
        if DataModule2.Suche(FEhen4, [nrPartner]) then { 00542F12/1F, je 43283 }
        begin
          while not FEhen4.EOF do
          begin
            { Adoptionsfenster der Ehepunkt-Verwandschaft: nur Zeilen der
              Partnerperson selbst. }
            if FEhen4.FieldByName('Nummer').AsInteger <>        { 0054326D/77 }
                nrPartner then
              Break;
            { Hauptperson-Satz ueberspringen: Epnum = Hauptnummer
              (gemeinsame Ehe, bereits im Hauptblock abgedruckt). }
            if FEhen4.FieldByName('Epnum').AsInteger =
                FPersonen.FieldByName('Nummer').AsInteger then   { 00542F31..4F }
            begin
              FEhen4.Next;             { 00542F4F }
              Continue;                              { 00543251/6D }
            end;
            { Trauer-Satz (S) bevorzugt: Zeile 'ooS Datum Ort: '
              (sub_0053D06C liest Datum inkl. Marker-Vorsatz). }
            if (Trim(FEhen4.FieldByName('Sajahr').AsString) <> '') or { 00542F55/80 }
               (Trim(FEhen4.FieldByName('Saort').AsString) <> '') then { 00542F82/AD }
            begin
              s2 := 'ooS ' + FEhen4.FieldByName('Satag').AsString + '.' + { 00542FB3..0D }
                FEhen4.FieldByName('Samonat').AsString + '.' +
                FEhen4.FieldByName('Sajahr').AsString;  { CatN5 inkl. Base }
              u := '';
              sub_0053D06C(s2, u);                    { 0054301D..29 }
              t := u + ' ' + FEhen4.FieldByName('Saort').AsString +   { 00543034/5F: CatN5 }
                ': ';
            end
            else                                      { 00543069 }
            begin
              t := '';                              { 00543069: LStrClr }
              if Pos('Ehes', FEhen4.FieldByName('Verbind').AsString) > 0 then { 00543071/96 }
                t := 'oo '                           { 00543098..A0: LStrLAsg }
              else if Pos('and', FEhen4.FieldByName('Verbind').AsString) > 0 then { 005430A7/CC }
                t := 'o-o ';                         { 005430CE..D6: LStrLAsg }
              u := '';
              sub_0053D06C(t + FEhen4.FieldByName('Htag').AsString + '.' + { 005430DB..13E }
                FEhen4.FieldByName('Hmonat').AsString + '.' +
                FEhen4.FieldByName('Hjahr').AsString, u); { 00543143..4F }
              t := u + ' ' + FEhen4.FieldByName('Hort').AsString +   { 00543154/85: CatN5 }
                ': ';
            end;
            DataModule2.Suche(FPersonen7,              { 00543197..1AB }
              [FEhen4.FieldByName('Epnum').AsInteger]);
            FAusgabeZeilen.Append;               { 005431B8 }
            s2 := UmlautObercase(FPersonen7.FieldByName('Name').AsString); { 005431DE..EB }
            FAusgabeZeilen.FieldByName('Zeile').AsString := '   [' + t + s2 + ' ' +
              FPersonen7.FieldByName('Vornamen').AsString + ']';  { 005431BD..24: CatN6 }
            FAusgabeZeilen.Post;                 { 00543247 }
            FEhen4.Next;               { 00543251 }
          end;
        end;
        { 00543283: Loop-Join -> Kind(er)-Block }

        { 00543289: Ober-Gate Kind(er)-Block: nur bei gefuellter Grid-Zelle (1,0) }
        if Form1.KinderZustand.Sprungdaten.Nummer(0, nrKind) then
        begin
          FAusgabeZeilen.Append;                      { 005432C9 }
          FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';        { 005432CE..EB }
          FAusgabeZeilen.Post;                        { 005432ED }
          FAusgabeZeilen.Append;                      { 005432FB }
          FAusgabeZeilen.FieldByName('Zeile').AsString := '     Kind(er): '; { 00543308..1F }
          FAusgabeZeilen.Post;                        { 0054331F }
          { 00543325: Schleifenzaehler = RowCount (dec/test/jl zum Kopf) }
          for row := 0 to Form1.BearbeitenFrame.grdKinder.RowCount-1 do
          begin
            { 00543349: kidFlg := 0 }
            kidFlg := 0;                                   { 0054334C }
            { 0054334C: Grid-Zahl als Table3-Schluessel }
            if not Form1.KinderZustand.Sprungdaten.Nummer(row, nrKind) or
              not DataModule2.Suche(FPersonen2, [nrKind]) then
              Continue;
            if (geschH='M') and
               (FPersonen2.FieldByName('Vater').AsInteger=nrMain) and
               (FPersonen2.FieldByName('Mutter').AsInteger=nrPartner) then
            begin
              n := n+1;
              kidFlg := 1;
              nam2('        '+Format('%2s',
                [IntToStr(n)])+'. ');
              gebstvn('             ',0);
            end
            else if (geschH='W') and
               (FPersonen2.FieldByName('Mutter').AsInteger=nrMain) and
               (FPersonen2.FieldByName('Vater').AsInteger=nrPartner) then
            begin
              n := n+1;                                    { 005434D3 }
              kidFlg := 1;                                 { 005434D6 }
              nam2('        '+Format('%2s',
                [IntToStr(n)])+'. ');                      { 005434DD..29 }
              gebstvn('             ',0);                  { 0054353B..44 }
              { 00543549: CheckBox4/Taufpat - tote Cmp (Ergebnis nie getestet);
                ersetzt durch harmlose Leerschreibung (Taufpat-Feld existiert im
                Rebuild nicht) }
              if chkTaufpaten.Checked then
                s4 := '';
            end;
            { 00543575: kein Kind-Text geschrieben? => Zeile ueberspringen }
            if kidFlg<>1 then
              Continue;                                    { 0054357F }
            { 0054357F: Tauf-/Selbstnachweisfreigabe? => Zeile ueberspringen }
            if not chkEhenKinder.Checked then
              Continue;                                    { 0054357F..8F }
            { 00543595: Table15-Index auf 'num' stellen }
            FEhen3.Open;
            DataModule2.Sortiere(FEhen3, soNummer);        { 00543595..A2 }
            { 005435A7: Zelleninhalt muss > ' ' sein (Quirk: jbe-Zeichenvergleich) }
            { 005435DD: Table15.Schluessel suchen, sonst ueberspringen }
            if not DataModule2.Suche(FEhen3, [nrKind]) then Continue;
            { 00543629: jmp 43F9B -> umbedingte while-Schleifesiehe unten }

            { 00543F9B: while-Schleife, Bedingung zuerst }
            while nrKind = FEhen3.FieldByName('Nummer').AsInteger do
            begin
              { 0054362E: Datum komplett zuruecksetzen }
              s3 := '';                                       { 0054362E..31 }
              { 00543636: Todes-Guard: Sajahr oder Saort, sonst Heirats-Guard }
              if (FEhen3.FieldByName('Sajahr').AsString<>'') or
                 (Trim(FEhen3.FieldByName('Saort').AsString)<>'') then { 0054364C..7D }
              begin
                { 00543683: Datum aus Stuecken (CatN5) }
                s2 := FEhen3.FieldByName('Satag').AsString + '.' +
                  FEhen3.FieldByName('Samonat').AsString + '.' +
                  FEhen3.FieldByName('Sajahr').AsString;
                u := '';
                sub_0053D06C(s2, u);                          { 005436E8 }
                s3 := '(S) ' + u;                             { 00543702 }
                if Trim(FEhen3.FieldByName('Saort').AsString)<>'' then
                  s3 := s3 + ' ' + FEhen3.FieldByName('Saort').AsString; { 0054370C..66 }
                { 0054376B: jmp 438E7 }
              end
              else
              { 00543770: Heirats-Guard: Hjahr oder (Hort<>'') }
              if (FEhen3.FieldByName('Hjahr').AsString<>'') or
                 (Trim(FEhen3.FieldByName('Hort').AsString)<>'') then { 00543770..B7 }
              begin
                { 005437BD: Hcatn (CatN5) }
                s2 := FEhen3.FieldByName('Htag').AsString + '.' +
                  FEhen3.FieldByName('Hmonat').AsString + '.' +
                  FEhen3.FieldByName('Hjahr').AsString;
                sub_0053D06C(s2, s3);                        { 0054381D+ }
                if Trim(FEhen3.FieldByName('Hort').AsString)<>'' then
                  s3 := s3 + ' ' + FEhen3.FieldByName('Hort').AsString; { 00543830..86 }
                if (Pos('Ehes', FEhen3.FieldByName('Verbind').AsString)>0) and
                   (FEhen3.FieldByName('Htag').AsString<>'HK') then { 0054388B..D5 }
                  s3 := '(K) ' + s3;                         { 005438D7..E2 }
              end;
              { 005438E7: Original-Nummer sichern, Table3-Index loeschen }
              nrSave := FPersonen2.FieldByName('Nummer').AsInteger;   { 005438ED }
              DataModule2.Sortiere(FPersonen2, soStandard);             { 005438FE }
              DataModule2.Suche(FPersonen2, 
                [FEhen3.FieldByName('Epnum').AsInteger]);        { 00543905..21 }
              if Pos('Ehes', FEhen3.FieldByName('Verbind').AsString)>0 then { 00543926..4B }
              begin                                            { oo-Zweig mit Klammern }
                nam2('                oo '+s3+': ');         { 00543951..76 }
                DataModule2.Sortiere(FPersonen2, soStandard);           { 0054397B: Duplikat }
                DataModule2.Suche(FPersonen2,                    { 00543987: Duplikat }
                  [FEhen3.FieldByName('Epnum').AsInteger]);
                if (FPersonen2.FieldByName('Vater').AsInteger>0) or
                   (FPersonen2.FieldByName('Mutter').AsInteger>0) then { 005439B7..CA }
                begin
                  { 005439D0: Vater-Anteil }
                  if FPersonen2.FieldByName('Vater').AsInteger>0 then { 005439DF }
                  begin
                    DataModule2.Suche(FPersonen2,               { 005439E5..A5 }
                      [FPersonen2.FieldByName('Vater').AsInteger]);
                    t := '';
                    t := UmlautObercase(FPersonen2.FieldByName('Name').AsString);
                    { 00543A08: '                   <'+ucase(Name)+' '+Vornamen (CatN4) }
                    s2 := '                   <' + t + ' ' +
                      Trim(FPersonen2.FieldByName('Vornamen').AsString);
                    if Trim(FPersonen2.FieldByName('Beruf').AsString)<>'' then
                      s2 := s2 + ', ' + Trim(FPersonen2.FieldByName('Beruf').AsString) + '/' { 43AA7 }
                    else
                      s2 := s2 + '/';                        { 00543AED..F5 }
                  end;
                  { 00543AFA: Partner wieder herstellen }
                  DataModule2.Suche(FPersonen2, 
                    [FEhen3.FieldByName('Epnum').AsInteger]);    { 00543AFA..B1 }
                  { 00543B1F: Mutter-Anteil }
                  if FPersonen2.FieldByName('Mutter').AsInteger>0 then { 00543B2C }
                  begin
                    DataModule2.Suche(FPersonen2,               { 00543B32..50 }
                      [FPersonen2.FieldByName('Mutter').AsInteger]);
                    t := '';
                    t := UmlautObercase(FPersonen2.FieldByName('Name').AsString);
                    s2 := s2 + t + ' ' +
                      Trim(FPersonen2.FieldByName('Vornamen').AsString); { 00543B55..C0 }
                    if Trim(FPersonen2.FieldByName('Beruf').AsString)<>'' then
                      s2 := s2 + ', ' + Trim(FPersonen2.FieldByName('Beruf').AsString) + '>' { 43BF2 }
                    else
                      s2 := s2 + '>';                        { 00543C38..C40 }
                  end;
                  FAusgabeZeilen.Append;                 { 00543C45 }
                  FAusgabeZeilen.FieldByName('Zeile').AsString := s2;    { 00543C52..6F }
                  FAusgabeZeilen.Post;                   { 00543C6D }
                  DataModule2.Suche(FPersonen2,                  { 00543C75 dup }
                    [FEhen3.FieldByName('Epnum').AsInteger]);
                end;                                          { 00543C98: jmp 43F33 }
              end
              else
                begin                                          { o-o-Zweig 43C9D }
                  nam2('                o-o '+s3+': ');        { 00543C9D..CC4 }
                  DataModule2.Suche(FPersonen2,                  { 00543CC7..CE2 }
                    [FEhen3.FieldByName('Epnum').AsInteger]);    { IndexName nicht zurueckgestellt }
                  if (FPersonen2.FieldByName('Vater').AsInteger>0) or
                     (FPersonen2.FieldByName('Mutter').AsInteger>0) then { 00543CF1..D0A }
                    { 00543D10: Vater-Anteil (rohe Felder) }
                    if FPersonen2.FieldByName('Vater').AsInteger>0 then { 00543D1F }
                    begin
                      DataModule2.Suche(FPersonen2,             { 00543D25..43 }
                        [FPersonen2.FieldByName('Vater').AsInteger]);
                      s2 := '                   <' +
                        FPersonen2.FieldByName('Name').AsString + ' ' +
                        FPersonen2.FieldByName('Vornamen').AsString; { 00543D48..D8C }
                      if Trim(FPersonen2.FieldByName('Beruf').AsString)<>'' then
                        s2 := s2 + ', ' + Trim(FPersonen2.FieldByName('Beruf').AsString) + '/' { 43D91 }
                      else
                        s2 := s2 + '/';                      { 00543E04..0C }
                    end;                                     { 43E02: jmp }
                  { 00543E11: FindKey([Epnum]) immer, Mutter danach }
                  DataModule2.Suche(FPersonen2, 
                    [FEhen3.FieldByName('Epnum').AsInteger]);    { 00543E1B..2F }
                  if FPersonen2.FieldByName('Mutter').AsInteger>0 then { 00543E34 }
                  begin
                    DataModule2.Suche(FPersonen2,               { 00543E49..67 }
                      [FPersonen2.FieldByName('Mutter').AsInteger]);
                    s2 := s2 + FPersonen2.FieldByName('Name').AsString + ' ' +
                      FPersonen2.FieldByName('Vornamen').AsString;    { raw, CatN4 }
                    if Trim(FPersonen2.FieldByName('Beruf').AsString)<>'' then
                      s2 := s2 + ', ' + Trim(FPersonen2.FieldByName('Beruf').AsString) + '>' { 43EE0 }
                    else
                      s2 := s2 + '>';                        { 00543F26..2E }
                  end;
                  { s4 tot: o-o erzeugt keine Ausgabe (kein Append/Post), Quirk } end;
              { 00543F33: gemeinsame Rueckkehr }
              DataModule2.Suche(FPersonen2,                     { 00543F33..51 }
                [FEhen3.FieldByName('Epnum').AsInteger]);
              gebstvn('                   ',0);                { 00543F56..5F }
              DataModule2.Suche(FPersonen2, [nrSave]);           { 00543F64..78 }
              FEhen3.Next;                       { 00543F7D }
              if FEhen3.EOF then
                Break;                                        { 00543F9B }
            end;                                               { 00543F9B: while Ende }
          end;                                                 { 00543FE1: for Ende }
        end;                                                   { 005432C1: Ober-Gate }
        { 00543FE7: while r>0 (Original: unten geprueft, dec r; jne 41BA0) }
        k := k+1;                                              { 00543FE7 }
        r := r-1;                                              { 00543FEA }
        end;                                                   { end: while r>0 }
        end;                                                   { end: if r>0 }
        end;                                                   { end: Grid-Gate StringGrid1 }

        { 00543FF3: Nicht-Ehelichen-Abschnitt: nur bei gefuellter Grid2-Zelle (1,0).
          Die restlichen Zeilen laufen aus dem married-loop heraus weiter. }
        if Form1.KinderZustand.Sprungdaten.Nummer(0, nrKind) then
        begin
          { 0054403E: 1. RowCount-Check: RowCount<=0 -> Sprung 4413B }
          if Form1.BearbeitenFrame.grdKinder.RowCount>0 then        { 00544045: jl 4413B; signed-Test }
          begin
            { 00544053: Spalten-5-Scan - die erste leere Spalte-5-Zelle loest den
              Kopfblock aus; nichtleere Zeilen werden uebersprungen (jne 44131). }
            for row := 0 to Form1.BearbeitenFrame.grdKinder.RowCount-1 do
              if TrimRight(Form1.BearbeitenFrame.grdKinder.Cells[5,row])='' then { 0054408B: Fallin }
              begin                                          { Spacer-Block 00544091..44129 }
                { 44091/440A8: Append/Post ohne Zeile-Assignment (Quirk: Leerzeile) }
                FAusgabeZeilen.Append;
                FAusgabeZeilen.Post;
                FAusgabeZeilen.Append;
                FAusgabeZeilen.FieldByName('Zeile').AsString := '---------------------------'; { 440CA }
                FAusgabeZeilen.Post;                    { 440DA }
                FAusgabeZeilen.Append;
                FAusgabeZeilen.FieldByName('Zeile').AsString := 'Nichteheliche(s) Kind(er): '; { 440FC }
                FAusgabeZeilen.Post;                    { 4410C }
                { 44112/44129: Append/Post ohne Zeile-Assignment (Quirk: Leerzeile) }
                FAusgabeZeilen.Append;
                FAusgabeZeilen.Post;
                Break;                                       { 0054412F: Sprung nach 4413B }
              end;                                          { jne = weiter (Leerzellen-Scanner) }
          end;
          { 00544148: 2. RowCount-Check (doppelt, Quirk: der erste reichte schon) }
          if Form1.BearbeitenFrame.grdKinder.RowCount>0 then        { 0054414F: jl 4475C }
          begin
            for row := 0 to Form1.BearbeitenFrame.grdKinder.RowCount-1 do
            begin
              { 0054415D: Spalte-5-Scan: nichtleere Zellen ueberspringen (jne 44752) }
              if TrimRight(Form1.BearbeitenFrame.grdKinder.Cells[5,row])<>'' then
                Continue;
              { 0054419B: Table3-Eintrag des Kinds: sonst ueberspringen (je 44752) }
              if not Form1.KinderZustand.Sprungdaten.Nummer(row, nrKind) or
                not DataModule2.Suche(FPersonen2, [nrKind]) then
                Continue;                                    { 005441DC..441DE }
              n := n+1;                                      { 005441E4: Kind-Zaehler [ebp-30] }
              { 005441EC..4421D: CatN3(544DBC='        ', IntToStr(n), 544EA4='. ') }
              nam2('        '+IntToStr(n)+'. ');
              gebstvn('               ',0);                  { 0054422B: 544F9C = 15 Leerzeichen }
              { 00544230: Mutter-Zeile nur bei Hauptperson 'M' und Mutter>0 }
              if (geschH='M') and
                 (FPersonen2.FieldByName('Mutter').AsInteger>0) then { 00544238..4424E }
              begin
                DataModule2.Suche(FPersonen2, 
                  [FPersonen2.FieldByName('Mutter').AsInteger]);    { 0054425A..4426E }
                nam2('            Mutter: ');                 { 00544273: 544FB4 }
                gebstvn('                  ',0);               { 00544284: 544FD4 = 18 Leerzeichen }
              end;
              { 0054428B: Vater-Zeile nur bei Hauptperson 'W' und Vater>0
                (Quirk: der W-Zweig druckt das 'Vater:'-Label) }
              if (geschH='W') and
                 (FPersonen2.FieldByName('Vater').AsInteger>0) then { 00544293..442A9 }
              begin
                DataModule2.Suche(FPersonen2, 
                  [FPersonen2.FieldByName('Vater').AsInteger]);     { 005442B5..442C9 }
                nam2('            Vater: ');                  { 005442CE: 544FF0 }
                gebstvn('                  ',0);              { 005442DF }
              end;
              { 005442E6: Tauf-/Selbstnachweisfreigabe? sonst ueberspringen }
              if not chkEhenKinder.Checked then
                Continue;                                    { 005442F6: je 44752 }
              FEhen3.Open;
              DataModule2.Sortiere(FEhen3, soNummer);        { 005442FC }
              { 00544334: Zelleninhalt muss > ' ' sein (Quirk: jbe-Zeichenvergleich) }
              { 00544344: Table15-Schluessel suchen, sonst ueberspringen }
              if not DataModule2.Suche(FEhen3, [nrKind]) then
                Continue;                                    { 0054438A: je 44752 }
              { 00544710: Schleifenbedingung - Gleichheit Tabelle/Position }
            while nrKind = FEhen3.FieldByName('Nummer').AsInteger do

            begin                                            { 00544395 }
              s3 := '';                                      { 00544398: @LStrClr [ebp-8] }
              { 005443C9: Sterbe-Guard: Sajahr oder Saort, sonst Heirats-Guard }
              if (FEhen3.FieldByName('Sajahr').AsString<>'') or
                 (Trim(FEhen3.FieldByName('Saort').AsString)<>'') then { 005443AD..443E4 }
              begin
                { 005443EA..4444F: Datum aus Stuecken (CatN5: 488+48C+490 mit '.') }
                s2 := FEhen3.FieldByName('Satag').AsString + '.' +
                  FEhen3.FieldByName('Samonat').AsString + '.' +
                  FEhen3.FieldByName('Sajahr').AsString;
                u := '';                                     { sub-Ziel vor CatN(3) }
                sub_0053D06C(s2, u);                        { 00544455 }
                s3 := '(S) ' + u;                           { 00544466: @LStrCat3 }
                if Trim(FEhen3.FieldByName('Saort').AsString)<>'' then
                  s3 := s3 + ' ' + FEhen3.FieldByName('Saort').AsString; { 00544486..444CD }
                { 005444D2: jmp 44629 }
              end
              else
              { 005444D7: Heirats-Guard: Hjahr oder (Trim Hort<>'') }
              if (FEhen3.FieldByName('Hjahr').AsString<>'') or
                 (Trim(FEhen3.FieldByName('Hort').AsString)<>'') then { 005444D7..4451E }
              begin
                s2 := FEhen3.FieldByName('Htag').AsString + '.' +
                  FEhen3.FieldByName('Hmonat').AsString + '.' +
                  FEhen3.FieldByName('Hjahr').AsString;         { 00544524..44584: CatN5 }
                sub_0053D06C(s2, s3);                       { 0054458F }
                if Trim(FEhen3.FieldByName('Hort').AsString)<>'' then
                  s3 := s3 + ' ' + FEhen3.FieldByName('Hort').AsString; { 005445A7..445ED }
                if Pos('Ehes', FEhen3.FieldByName('Verbind').AsString)>0 then { 005445F8..44617 }
                  s3 := '(K) ' + s3;                        { 00544619: @LStrCat3, kein HK-Vorgriff }
              end;
              nrSave := FPersonen2.FieldByName('Nummer').AsInteger; { 00544631 }
              DataModule2.Suche(FPersonen2, 
                [FEhen3.FieldByName('Epnum').AsInteger]);       { 00544643..44657 }
              if Pos('Ehes', FEhen3.FieldByName('Verbind').AsString)>0 then { 00544662..44681 }
              begin                                          { oo-Zweig }
                nam2('                oo '+s3+': ');         { 00544683..446A8: CatN3 544EE8 }
                { 005446AD: jmp 446D9 }
              end
              else
                begin                                        { o-o-Zweig @446AF }
                  nam2('                o-o '+s3+': ');       { 005446B4..446D4: CatN3 544F3C }
                end;
              DataModule2.Suche(FPersonen2, [nrSave]);          { 005446D9..446ED }
              FEhen3.Next;                      { 005446F2 }
              if FEhen3.EOF then
                Break;                                       { 0054470E: jne 44752 - Eof-Break }
            end;                                             { 00544710: while Ende }
          end;                                               { 00544756: for row Ende }
        end;                                                 { 0054414F: 2. RowCount-Check }
        end;                                                 { 0054402B: Gate Nicht-Ehelichen }
        { 0054475C: Abschluss-Leerzeile }
        FAusgabeZeilen.Append;
        FAusgabeZeilen.Post;                          { 00544773: TOC+248 }
        DruckvorschauForm.SetzeVorschaustandard;
        FFamilienblattZeilen.Clear;
        FAusgabeZeilen.Open;                          { 0054481E }
        UebertrageFamilienblattTextzeilen(FAusgabeZeilen,
          FAusgabeZeilen.FieldByName('Zeile'), FFamilienblattZeilen);
        FAusgabeZeilen.Close;                         { 0054489A }
        DataModule2.SetzeTabellenName(FAusgabeZeilen, 'outp.db');        { 005448AC: TTable.SetTableName }
        FAusgabeZeilen.Open;                          { 005449D5 }
end;  { TForm17.BitBtn1Click - Ende (kein Epilogue uebernommen) }


procedure TForm17.bbtAbbruchClick(Sender: TObject);
begin
  { (005405A0) "Abbruch" - the form is closed with the value 2 in
    TCustomForm.FModalResult (mrCancel); the flag that the family chart
    was requested is cleared; the person is shown again. }
  ModalResult := 2;
  gIntWert17 := 0;
  Form1.anzeigen;
end;

procedure TForm17.gebstvn(AIn: AnsiString; AFlag: Integer);
var
  s, dat, nn: AnsiString;
begin
  SicherstellenDaten;
  { 0053D358: Schreibt die Geburts-, Tauf-, Taufpaten-, Sterbe- und
    Beerdigungszeilen der aktuellen Table3-Person nach Table14
    (Zeile [1E8]); angehängt wird nur, wenn s > AIn ist. AIn ([ebp-4])
    ist der Namenspräfix des Aufrufers (alle 4 Aufrufe stehen in
    BitBtn1Click), s = [ebp-8]; AFlag = 2. Registerparameter (ECX),
    Prolog sichert ihn per push ecx vor der Frame-Nullschleife und holt
    ihn per xchg ecx,[ebp-4] zurück - danach wird ECX nur noch
    selbst gesetzt (xor ecx,ecx / VMT-Load), der Eingabewert nie
    gelesen; alle Aufrufer übergeben xor ecx,ecx (toter Parameter);
    ESI = Self, EBX = DataModule2.
    Der erste Abschnitt (" Qu.: "/" Schreibweisen: ") läuft immer, die
    Zeilenblöcke nur bei gStrWert1 = 'Familienblatt' und CheckBox15.
    Dort hängt der Familienblatt-Zweig die Geburtszeile an (s := s + ...),
    der andere Zweig überschreibt s; die Taufzeile überschreibt s in
    beiden Zweigen. }
  s := '';                                              {0053D391 LStrClr}
  if gStrWert1 = 'Familienblatt' then               {0053D3A2 LStrCmp}
    if chkQuellen.Checked and                           {0053D3BD je}
      (FPersonen2.FieldByName('Quelle').AsString <>            {0053D3D3}
        IntToStr(gIntReserve172)) and                    {0053D3E8 LStrCmp}
      DataModule2.Suche(FGedcomQuellenTitel, [                    {0053D41D je, High = 0}
        FPersonen2.FieldByName('Quelle').AsString]) then
      s := AIn + ' Qu.: ' +                            {0053D447 CatN5, überschreibt s}
        FGedcomQuellenTitel.FieldByName('Titel').AsString + '. ' + #13#10;
  if Form17.chkAndereSchreibweisen.Checked and                     {0053D451 [0061EFC8] statt Self}
    (Trim(FPersonen2.FieldByName('Namex').AsString) <> '') then {0053D47E Trim}
    s := s + AIn + ' Schreibweisen: ' +                {0053D4BA CatN5}
      Trim(FPersonen2.FieldByName('Namex').AsString) + #13#10; {0053D4AA Trim}
  if (gStrWert1 = 'Familienblatt') and              {0053D4D0 LStrCmp}
    chkSterbeAlter.Checked then                             {0053D4EB je}
  begin
    { Familienblatt: erst die Geburtszeile, dann die Taufzeile,
      jede Zeile mit eigenem Post. }
    if (FPersonen2.FieldByName('Gebjahr').AsString <> '') or    {0053D505 ja}
      (FPersonen2.FieldByName('Gebort').AsString <> '') then    {0053D51B jbe, roh}
    begin
      dat := FPersonen2.FieldByName('Gebtag').AsString + '.' +  {0053D572 CatN5}
        FPersonen2.FieldByName('Gebmonat').AsString + '.' +
        FPersonen2.FieldByName('Gebjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053D582}
      s := s + AIn + ' * ' + nn;                        {0053D58D CatN4}
      if Trim(FPersonen2.FieldByName('Gebort').AsString) <> '' then {0053D5AD Trim}
        s := s + ' ' + FPersonen2.FieldByName('Gebort').AsString;    {0053D5D6 CatN3, roh}
      if chkQuellen.Checked and                         {0053D5F0 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053D61B LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053D650 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053D675 CatN4}
      if s > AIn then                                   {0053D685 LStrCmp}
      begin
        FAusgabeZeilen.Append;                     {0053D694}
        FAusgabeZeilen.FieldByName('Zeile').AsString := s;         {0053D6A6}
        FAusgabeZeilen.Post;                       {0053D6B6}
      end;
    end;
    if (FPersonen2.FieldByName('Taufjahr').AsString <> '') or  {0053D6D0 ja}
      (FPersonen2.FieldByName('Taufort').AsString <> '') then   {0053D6E6 jbe, roh}
    begin
      dat := FPersonen2.FieldByName('Tauftag').AsString + '.' + {0053D740 CatN5}
        FPersonen2.FieldByName('Taufmonat').AsString + '.' +
        FPersonen2.FieldByName('Taufjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053D750}
      s := AIn + ' ~ ' + nn;                            {0053D75B CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Taufort').AsString) <> '' then {0053D784 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Taufort').AsString;   {0053D7B6 CatN3, roh}
      if chkQuellen.Checked and                         {0053D7D0 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053D807 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053D842 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053D86D CatN4}
      if s > AIn then                                   {0053D87D LStrCmp}
      begin
        FAusgabeZeilen.Append;                     {0053D890}
        FAusgabeZeilen.FieldByName('Zeile').AsString := s;         {0053D8A2}
        FAusgabeZeilen.Post;                       {0053D8B2}
      end;
    end;                                                {0053D8B8 jmp 0053DCE4}
  end
  else
  begin
    { ohne Familienblatt: Geburts- und Taufzeile laufen nacheinander,
      jede Zeile überschreibt s neu. }
    if (FPersonen2.FieldByName('Gebjahr').AsString <> '') or    {0053D8D7 ja}
      (FPersonen2.FieldByName('Gebort').AsString <> '') then    {0053D8F3 jbe, roh}
    begin
      dat := FPersonen2.FieldByName('Gebtag').AsString + '.' +  {0053D95C CatN5}
        FPersonen2.FieldByName('Gebmonat').AsString + '.' +
        FPersonen2.FieldByName('Gebjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053D972}
      s := AIn + ' * ' + nn;                            {0053D980 CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Gebort').AsString) <> '' then {0053D9A9 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Gebort').AsString;    {0053D9DB CatN3, roh}
      if chkQuellen.Checked and                         {0053D9F5 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053DA2C LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053DA67 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053DA92 CatN4}
      if s > AIn then                                   {0053DAA2 LStrCmp}
      begin
        FAusgabeZeilen.Append;                     {0053DAB1}
        FAusgabeZeilen.FieldByName('Zeile').AsString := s;         {0053DAC3}
        FAusgabeZeilen.Post;                       {0053DAD3}
      end;
    end;
    if (FPersonen2.FieldByName('Taufjahr').AsString <> '') or  {0053DAF3 ja}
      (FPersonen2.FieldByName('Taufort').AsString <> '') then   {0053DB0F jbe, roh}
    begin
      dat := FPersonen2.FieldByName('Tauftag').AsString + '.' + {0053DB78 CatN5}
        FPersonen2.FieldByName('Taufmonat').AsString + '.' +
        FPersonen2.FieldByName('Taufjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053DB8E}
      s := AIn + ' ~ ' + nn;                            {0053DB9C CatN3, überschreibt s}
      if FPersonen2.FieldByName('Taufort').AsString <> '' then {0053DBB9 jbe, roh - kein Trim}
        s := s + ' ' + FPersonen2.FieldByName('Taufort').AsString;   {0053DBE6 CatN3, roh}
      if chkQuellen.Checked and                         {0053DC00 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053DC37 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053DC72 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053DC9D CatN4}
      if s > AIn then                                   {0053DCAD LStrCmp}
      begin
        FAusgabeZeilen.Append;                     {0053DCBC}
        FAusgabeZeilen.FieldByName('Zeile').AsString := s;         {0053DCCE}
        FAusgabeZeilen.Post;                       {0053DCDE}
      end;
    end;
  end;
  if chkTaufpaten.Checked and                             {0053DCF4 je}
    (FPersonen2.FieldByName('Taufpat').AsString <> '') then     {0053DD14 jbe, roh}
  begin
    s := s + 'TP: ' + FPersonen2.FieldByName('Taufpat').AsString; {0053DD36 Cat3 - Quirk: s
      wird gleich danach gelöscht, die Zuweisung ist wirkungslos }
    FAusgabeZeilen.Append;                         {0053DD48}
    FAusgabeZeilen.FieldByName('Zeile').AsString :=                {0053DD74 CatN3}
      AIn + 'TP: ' + FPersonen2.FieldByName('Taufpat').AsString;
    FAusgabeZeilen.Post;                           {0053DD9E}
  end;
  s := '';                                              {0053DDA7 LStrClr}
  if (gStrWert1 = 'Familienblatt') and              {0053DDB8 LStrCmp}
    chkSterbeAlter.Checked then                             {0053DDD3 je}
  begin
    { Familienblatt: Sterbezeile mit eigenem Post, danach s leeren
      und die Beerdigungszeile bauen. }
    if (FPersonen2.FieldByName('Stjahr').AsString <> '') or    {0053DDF3 ja}
      (FPersonen2.FieldByName('Stort').AsString <> '') then    {0053DE0F jbe, roh}
    begin
      if Trim(s) = '' then                              {0053DE1E Trim}
        s := AIn;                                       {0053DE32 LStrLAsg}
      dat := FPersonen2.FieldByName('Sttag').AsString + '.' +  {0053DE9A CatN5}
        FPersonen2.FieldByName('Stmonat').AsString + '.' +
        FPersonen2.FieldByName('Stjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053DEB0}
      s := s + ' + ' + nn;                              {0053DEBE CatN3}
      if Trim(FPersonen2.FieldByName('Stort').AsString) <> '' then {0053DEE7 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Stort').AsString;    {0053DF19 CatN3, roh}
      if chkTodesursachen.Checked and                         {0053DF33 je}
        (FPersonen2.FieldByName('Todesurs').AsString <> '') then {0053DF4F jbe, roh}
        s := s + ' (' + FPersonen2.FieldByName('Todesurs').AsString + ')'; {0053DF7A CatN4, roh}
      if chkQuellen.Checked and                         {0053DF94 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053DFCB LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053E006 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053E031 CatN4}
    end;
    if Trim(s) <> '' then                              {0053E044 Trim, jbe 0053E082}
    begin
      FAusgabeZeilen.Append;                       {0053E05A}
      FAusgabeZeilen.FieldByName('Zeile').AsString := s;           {0053E06C}
      FAusgabeZeilen.Post;                         {0053E07C}
    end;
    s := '';                                            {0053E085 LStrClr}
    if (FPersonen2.FieldByName('Begjahr').AsString <> '') or   {0053E0A4 ja}
      (Trim(FPersonen2.FieldByName('Begort').AsString) <> '') then {0053E0C5 Trim, jbe 0053E6F7}
    begin
      dat := FPersonen2.FieldByName('Begtag').AsString + '.' + {0053E13A CatN5}
        FPersonen2.FieldByName('Begmonat').AsString + '.' +
        FPersonen2.FieldByName('Begjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053E150}
      s := AIn + ' # ' + nn;                            {0053E15E CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Begort').AsString) <> '' then {0053E187 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Begort').AsString;   {0053E1B9 CatN3, roh}
      if chkQuellen.Checked and                         {0053E1D3 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053E20A LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053E249 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053E278 CatN4}
    end;                                                {0053E282 jmp 0053E6F7}
  end
  else
  begin
    { ohne Familienblatt: Sterbe- ODER Beerdigungszeile (else-if). }
    if (FPersonen2.FieldByName('Stjahr').AsString <> '') or    {0053E2A1 ja}
      (Trim(FPersonen2.FieldByName('Stort').AsString) <> '') then {0053E2C2 Trim, jbe 0053E507}
    begin
      if Trim(s) = '' then                              {0053E2DD Trim}
        s := AIn;                                       {0053E2F1 LStrLAsg}
      dat := FPersonen2.FieldByName('Sttag').AsString + '.' +  {0053E359 CatN5}
        FPersonen2.FieldByName('Stmonat').AsString + '.' +
        FPersonen2.FieldByName('Stjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053E36F}
      s := s + ' + ' + nn;                              {0053E37D CatN3}
      if Trim(FPersonen2.FieldByName('Stort').AsString) <> '' then {0053E3A6 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Stort').AsString;    {0053E3D8 CatN3, roh}
      if chkTodesursachen.Checked and                         {0053E3F2 je}
        (FPersonen2.FieldByName('Todesurs').AsString <> '') then {0053E40E jbe, roh}
        s := s + ' (' + FPersonen2.FieldByName('Todesurs').AsString + ')'; {0053E439 CatN4, roh}
      if chkQuellen.Checked and                         {0053E453 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053E48A LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053E4C9 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053E4F8 CatN4}
    end                                                 {0053E502 jmp 0053E6F7}
    else if (FPersonen2.FieldByName('Begjahr').AsString <> '') or {0053E521 ja}
      (Trim(FPersonen2.FieldByName('Begort').AsString) <> '') then {0053E542 Trim, jbe 0053E6F7}
    begin
      dat := FPersonen2.FieldByName('Begtag').AsString + '.' + {0053E5B7 CatN5}
        FPersonen2.FieldByName('Begmonat').AsString + '.' +
        FPersonen2.FieldByName('Begjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053E5CD}
      s := AIn + ' # ' + nn;                            {0053E5DB CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Begort').AsString) <> '' then {0053E604 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Begort').AsString;   {0053E636 CatN3, roh}
      if chkQuellen.Checked and                         {0053E650 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053E687 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053E6C2 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053E6ED CatN4}
    end;
  end;
  if s > AIn then                                       {0053E6FD LStrCmp, jbe 0053E734}
  begin
    FAusgabeZeilen.Append;                         {0053E70C}
    FAusgabeZeilen.FieldByName('Zeile').AsString := s;             {0053E71E}
    FAusgabeZeilen.Post;                           {0053E72E}
  end;
end;

procedure TForm17.gebst(AIn: AnsiString);
var
  s, dat, nn: AnsiString;
begin
  SicherstellenDaten;
  { 0053E878: Zwilling von gebstvn, aber ohne den Taufpaten-Block und
    ohne die "Qu.: "-Zeile des zweiten Abschnitts - im Gegenteil: hier
    werden die Zeilen mit "s > AIn" und mit "Trim(s) <> ''" geprüft,
    die Ortsprüfungen aller vier Zeilen laufen über Trim (gebstvn prüft
    die Ortsfelder der Geburts-/Taufzeilen roh), und vor der Sterbezeile
    steht ein zweites "Alter"-Stück (0053F383), das es dort nicht gibt.
    Außerdem wird vor der Sterbezeile mit Length(s) = 0 geprüft,
    gebstvn dagegen mit Trim(s) = ''.
    AIn ([ebp-4]) ist der Namenspräfix des Aufrufers, s = [ebp-8];
    ESI = Self, EBX = DataModule2. }
  s := '';                                              {0053E8AD LStrClr}
  if gStrWert1 = 'Familienblatt' then               {0053E8BE LStrCmp}
    if chkQuellen.Checked and                           {0053E8D9 je}
      (FPersonen2.FieldByName('Quelle').AsString <>            {0053E8EF}
        IntToStr(gIntReserve172)) and                    {0053E904 LStrCmp}
      DataModule2.Suche(FGedcomQuellenTitel, [                    {0053E939 je, High = 0}
        FPersonen2.FieldByName('Quelle').AsString]) then
      s := AIn + ' Qu.: ' +                            {0053E963 CatN5, überschreibt s}
        FGedcomQuellenTitel.FieldByName('Titel').AsString + '. ' + #13#10;
  if Form17.chkAndereSchreibweisen.Checked and                     {0053E96D [0061EFC8] statt Self}
    (Trim(FPersonen2.FieldByName('Namex').AsString) <> '') then {0053E99A Trim}
    s := s + AIn + ' Schreibweisen: ' +                {0053E9D6 CatN5}
      Trim(FPersonen2.FieldByName('Namex').AsString) + #13#10; {0053E9C6 Trim}
  if (gStrWert1 = 'Familienblatt') and              {0053E9EC LStrCmp}
    chkSterbeAlter.Checked then                             {0053EA07 je}
  begin
    { Familienblatt: Geburtszeile, Post, s leeren, Taufzeile. }
    if (FPersonen2.FieldByName('Gebjahr').AsString <> '') or    {0053EA21 ja}
      (Trim(FPersonen2.FieldByName('Gebort').AsString) <> '') then {0053EA39 Trim, jbe 0053EBA6}
    begin
      dat := FPersonen2.FieldByName('Gebtag').AsString + '.' +  {0053EA99 CatN5}
        FPersonen2.FieldByName('Gebmonat').AsString + '.' +
        FPersonen2.FieldByName('Gebjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053EAA9}
      s := s + AIn + ' * ' + nn;                        {0053EAB4 CatN4}
      if Trim(FPersonen2.FieldByName('Gebort').AsString) <> '' then {0053EAD4 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Gebort').AsString;    {0053EAFD CatN3, roh}
      if chkQuellen.Checked and                         {0053EB17 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053EB42 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053EB77 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053EB9C CatN4}
    end;
    if Trim(s) <> '' then                              {0053EBAC Trim, jbe 0053EBE7}
    begin
      FAusgabeZeilen.Append;                       {0053EBBF}
      FAusgabeZeilen.FieldByName('Zeile').AsString := s;           {0053EBD1}
      FAusgabeZeilen.Post;                         {0053EBE1}
    end;
    s := '';                                            {0053EBEA LStrClr}
    if (FPersonen2.FieldByName('Taufjahr').AsString <> '') or  {0053EC03 ja}
      (Trim(FPersonen2.FieldByName('Taufort').AsString) <> '') then {0053EC1B Trim, jbe 0053F1C1}
    begin
      dat := FPersonen2.FieldByName('Tauftag').AsString + '.' + {0053EC8D CatN5}
        FPersonen2.FieldByName('Taufmonat').AsString + '.' +
        FPersonen2.FieldByName('Taufjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053ECA0}
      s := AIn + ' ~ ' + nn;                            {0053ECAB CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Taufort').AsString) <> '' then {0053ECD4 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Taufort').AsString;   {0053ED06 CatN3, roh}
      if chkQuellen.Checked and                         {0053ED20 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053ED57 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053ED96 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053EDC5 CatN4}
    end;                                                {0053EDCF jmp 0053F1C1}
  end
  else
  begin
    { ohne Familienblatt: Geburt ODER Tauf (else-if). }
    if (FPersonen2.FieldByName('Gebjahr').AsString <> '') or    {0053EDEE ja}
      (Trim(FPersonen2.FieldByName('Gebort').AsString) <> '') then {0053EE0F Trim, jbe 0053EFD1}
    begin
      dat := FPersonen2.FieldByName('Gebtag').AsString + '.' +  {0053EE84 CatN5}
        FPersonen2.FieldByName('Gebmonat').AsString + '.' +
        FPersonen2.FieldByName('Gebjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053EE9A}
      s := AIn + ' * ' + nn;                            {0053EEA8 CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Gebort').AsString) <> '' then {0053EED1 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Gebort').AsString;    {0053EF03 CatN3, roh}
      if chkQuellen.Checked and                         {0053EF1D je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053EF54 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053EF93 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053EFC2 CatN4}
    end                                                 {0053EFCC jmp 0053F1C1}
    else if (FPersonen2.FieldByName('Taufjahr').AsString <> '') or {0053EFEB ja}
      (Trim(FPersonen2.FieldByName('Taufort').AsString) <> '') then {0053F00C Trim, jbe 0053F1C1}
    begin
      dat := FPersonen2.FieldByName('Tauftag').AsString + '.' + {0053F081 CatN5}
        FPersonen2.FieldByName('Taufmonat').AsString + '.' +
        FPersonen2.FieldByName('Taufjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053F097}
      s := AIn + ' ~ ' + nn;                            {0053F0A5 CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Taufort').AsString) <> '' then {0053F0CE Trim}
        s := s + ' ' + FPersonen2.FieldByName('Taufort').AsString;   {0053F100 CatN3, roh}
      if chkQuellen.Checked and                         {0053F11A je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053F151 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053F18C je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053F1B7 CatN4}
    end;
  end;
  if s > AIn then                                       {0053F1C7 LStrCmp, jbe 0053F1FE}
  begin
    FAusgabeZeilen.Append;                         {0053F1D6}
    FAusgabeZeilen.FieldByName('Zeile').AsString := s;             {0053F1E8}
    FAusgabeZeilen.Post;                           {0053F1F8}
  end;
  s := '';                                              {0053F201 LStrClr}
  if (gStrWert1 = 'Familienblatt') and              {0053F212 LStrCmp}
    chkSterbeAlter.Checked then                             {0053F22D je}
  begin
    { Familienblatt: Sterbezeile mit eigenem Post, danach s leeren
      und die Beerdigungszeile bauen. }
    if (FPersonen2.FieldByName('Stjahr').AsString <> '') or    {0053F24D ja}
      (Trim(FPersonen2.FieldByName('Stort').AsString) <> '') then {0053F26E Trim, jbe 0053F4FC}
    begin
      if Length(s) = 0 then                             {0053F283 LStrLen}
        s := AIn;                                       {0053F292 LStrLAsg}
      dat := FPersonen2.FieldByName('Sttag').AsString + '.' +  {0053F2FA CatN5}
        FPersonen2.FieldByName('Stmonat').AsString + '.' +
        FPersonen2.FieldByName('Stjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053F310}
      s := s + ' + ' + nn;                              {0053F31E CatN3}
      if Trim(FPersonen2.FieldByName('Stort').AsString) <> '' then {0053F347 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Stort').AsString;    {0053F379 CatN3, roh}
      if chkSterbeAlter.Checked and                         {0053F393 je - Quirk: CB15 ist
        hier schon nachgewiesen, geprüft wird es noch einmal }
        (FPersonen2.FieldByName('Alter').AsString <> '') then    {0053F3AF jbe, roh}
        s := s + ' (' + FPersonen2.FieldByName('Alter').AsString + ')'; {0053F3DA CatN4, roh}
      if chkTodesursachen.Checked and                         {0053F3F4 je}
        (FPersonen2.FieldByName('Todesurs').AsString <> '') then {0053F410 jbe, roh}
        s := s + ' (' + FPersonen2.FieldByName('Todesurs').AsString + ')'; {0053F43B CatN4, roh}
      if chkQuellen.Checked and                         {0053F455 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053F48C LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053F4C7 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053F4F2 CatN4}
    end;
    if Trim(s) <> '' then                              {0053F505 Trim, jbe 0053F543}
    begin
      FAusgabeZeilen.Append;                       {0053F51B}
      FAusgabeZeilen.FieldByName('Zeile').AsString := s;           {0053F52D}
      FAusgabeZeilen.Post;                         {0053F53D}
    end;
    s := '';                                            {0053F546 LStrClr}
    if (FPersonen2.FieldByName('Begjahr').AsString <> '') or   {0053F565 ja}
      (Trim(FPersonen2.FieldByName('Begort').AsString) <> '') then {0053F586 Trim, jbe 0053FBA8}
    begin
      dat := FPersonen2.FieldByName('Begtag').AsString + '.' + {0053F5FB CatN5}
        FPersonen2.FieldByName('Begmonat').AsString + '.' +
        FPersonen2.FieldByName('Begjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053F611}
      s := AIn + ' # ' + nn;                            {0053F61F CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Begort').AsString) <> '' then {0053F648 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Begort').AsString;   {0053F67A CatN3, roh}
      if chkQuellen.Checked and                         {0053F694 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053F6CB LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053F70A je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053F739 CatN4}
    end;                                                {0053F743 jmp 0053FBA8}
  end
  else
  begin
    { ohne Familienblatt: Sterbe- ODER Beerdigungszeile (else-if). }
    if (FPersonen2.FieldByName('Stjahr').AsString <> '') or    {0053F762 ja}
      (Trim(FPersonen2.FieldByName('Stort').AsString) <> '') then {0053F783 Trim, jbe 0053F9BD}
    begin
      if Length(s) = 0 then                             {0053F798 LStrLen}
        s := AIn;                                       {0053F7A7 LStrLAsg}
      dat := FPersonen2.FieldByName('Sttag').AsString + '.' +  {0053F80F CatN5}
        FPersonen2.FieldByName('Stmonat').AsString + '.' +
        FPersonen2.FieldByName('Stjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053F825}
      s := s + ' + ' + nn;                              {0053F833 CatN3}
      if Trim(FPersonen2.FieldByName('Stort').AsString) <> '' then {0053F85C Trim}
        s := s + ' ' + FPersonen2.FieldByName('Stort').AsString;    {0053F88E CatN3, roh}
      if chkTodesursachen.Checked and                         {0053F8A8 je}
        (FPersonen2.FieldByName('Todesurs').AsString <> '') then {0053F8C4 jbe, roh}
        s := s + ' (' + FPersonen2.FieldByName('Todesurs').AsString + ')'; {0053F8EF CatN4, roh}
      if chkQuellen.Checked and                         {0053F909 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053F940 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053F97F je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053F9AE CatN4}
    end                                                 {0053F9B8 jmp 0053FBA8}
    else if (FPersonen2.FieldByName('Begjahr').AsString <> '') or {0053F9D7 ja}
      (Trim(FPersonen2.FieldByName('Begort').AsString) <> '') then {0053F9F8 Trim, jbe 0053FBA8}
    begin
      dat := FPersonen2.FieldByName('Begtag').AsString +       {0053FA68 CatN4 - Quirk: der
        erste Punkt der Geburts-/Sterbedatumsbildung fehlt, nur zwischen
        Monat und Jahr steht ein Punkt }
        FPersonen2.FieldByName('Begmonat').AsString + '.' +
        FPersonen2.FieldByName('Begjahr').AsString;
      sub_0053D06C(dat, nn);                            {0053FA7E}
      s := AIn + ' # ' + nn;                            {0053FA8C CatN3, überschreibt s}
      if Trim(FPersonen2.FieldByName('Begort').AsString) <> '' then {0053FAB5 Trim}
        s := s + ' ' + FPersonen2.FieldByName('Begort').AsString;   {0053FAE7 CatN3, roh}
      if chkQuellen.Checked and                         {0053FB01 je}
        (FPersonen2.FieldByName('Quelle').AsString <>
          IntToStr(gIntReserve172)) and                  {0053FB38 LStrCmp}
        DataModule2.Suche(FGedcomQuellenTitel, [
          FPersonen2.FieldByName('Quelle').AsString]) then      {0053FB73 je}
        s := s + ' [' + FGedcomQuellenTitel.FieldByName('Titel').AsString + ']'; {0053FB9E CatN4}
    end;
  end;
  if s > AIn then                                       {0053FBAE LStrCmp, jbe 0053FBE5}
  begin
    FAusgabeZeilen.Append;                         {0053FBBD}
    FAusgabeZeilen.FieldByName('Zeile').AsString := s;             {0053FBCF}
    FAusgabeZeilen.Post;                           {0053FBDF}
  end;
end;


end.
