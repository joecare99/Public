unit AHNImportExport;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNImportExport (formerly Unit3) - TForm3, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit3.pas and the original resource
  Source\Projects_AhnenWin\Form3.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  Windows, SysUtils, StrUtils, Classes, Graphics, StdCtrls, Buttons, 
Dialogs, Forms, Controls, Grids, DB, AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNDruckvorschau, AHNOrtsliste, AHNOFBParameter, AHNNamensliste, AHNQuellenliste, AHNBerufsliste, 
AHNHofnamenliste, AHNGedcomSchreiben, AHNGedcomParameter,
AHNGedcomNoteRecordKopie, AHNGedcomPersonEreignisQuelleKopie, AHNTextHint;

type
  TForm3 = class(TForm)
  private
    FAusgabeZeilen: TDataSet;
    FOFBArbeit: TDataSet;
    FEhen3: TDataSet;
    FEhen4: TDataSet;
    FEhen: TDataSet;
    FPersonen: TDataSet;
    FPersonen7: TDataSet;
    FGedcomQuellen: TDataSet;
    FGedcomQuellenTitel: TDataSet;
    FVorfahren: TDataSet;
    FImportQuelle: TDataSet;
    FPaare: TDataSet;
    FOrte: TDataSet;
    procedure SicherstellenDaten;
    procedure ZeigeAhnenDOSKommentar(const AText: AnsiString);
    procedure ZeigeImportFortschritt(AZaehler, AMaxNummer: Integer);
    procedure ZeigeAdressenFortschritt(ASatz: Integer);
    procedure ZeigeGedcomVorbereitungFortschritt(ANummer: Integer);
    procedure ZeigeGedcomPaarFortschritt(ANummer, AGesamt: Integer);
    procedure ImportiereGedcomZweistufig;
  published
    lblNameOder: TLabel; //2F0
    lblDatensatzNr: TLabel; //2F4
    lblVornamen: TLabel; //2F8
    edtNameOderNummer: TTextHintEdit; //2FC
    bbtSchonGefunden: TBitBtn; //300
    edtVornamen: TTextHintEdit; //304
    btnSuchen: TButton; //308
    dlgOeffnen: TOpenDialog; //310
    dlgSpeichern: TSaveDialog; //314
    procedure ofb2; //0058CB84
    procedure gedein_5; //005BFB94
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //00584254
    procedure edtVornamenKeyPress(Sender: TObject; var Key: Char); //00584224
    procedure edtNameOderNummerKeyPress(Sender: TObject; var Key: Char); //005841F4
    procedure showpreview; //00583D38
    procedure FormCreate(Sender: TObject); //0058426C
    procedure edtVornamenExit(Sender: TObject); //005841EC
    procedure bbtSchonGefundenClick(Sender: TObject); //00584080
    procedure FormActivate(Sender: TObject); //00584054
    procedure btnSuchenClick(Sender: TObject); //00583D74
    procedure edtNameOderNummerExit(Sender: TObject); //005840EC
    procedure edtVornamenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005840D0
    procedure edtNameOderNummerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005840B4
    procedure adrschreib; //005B3A3C
    procedure gedausv; //005B5224
    procedure osbein; //005B229C
    procedure ahndosein; //005AFB9C
    procedure OList; //00595FB4
    procedure NList; //00595720
    procedure gedaus; //005A7C40
  public
    procedure BindeDaten(AAusgabeZeilen, AOFBArbeit, AEhen3, AEhen4, AEhen,
      APersonen, APersonen7, AGedcomQuellen, AGedcomQuellenTitel, AVorfahren,
      AImportQuelle, APaare, AOrte: TDataSet);
  end;

procedure BereiteOFBVorschauVor(AVorschau: TDruckvorschauForm;
  ADaten: TDataSet; const ATitel, AUeberschrift: string);

var
  Form3: TForm3;
  GedcomProtokollOeffner: function(const ADatei: string): Boolean = nil;

implementation

uses
  AHNHelpers, AHNPersonenNummern, AHNAhnenDOSKopie,
  AHNOSBKopie, AHNGedcomEheKopie,
  AHNGedcomPhase3EheKopie, AHNGedcomTextRecordKopie,
  AHNGedcomPersonStartKopie, AHNGedcomExtendedLocationKopie,
  AHNGedcomSourceTitleRecordKopie, AHNGedcomPlaceRecordKopie,
  AHNGedcomPersonContactKopie, AHNGedcomPersonAddressKopie,
  AHNGedcomPersonSourceKopie, AHNGedcomImportAblauf,
  AHNGedcomBDEImport, AHNGedcomProtokoll, ShellAPI,
  AHNInterneBerichtOptionen, AHNVirtuelleFelder, AHNAuswahlVM, AHNImportExportUIStrings,
  AHNOFBVorschauDaten, AHNOFBOrte, AHNOFBRegister, AHNOFBLebenslinienVM, AHNAdressenExport,
  AHNImportExportFormatStrings, AHNOFBFilterModell, AHNGedcomExportSchreiber,
  AHNGedcomExportModell, AHNGedcomExportVertrag,
  AHNGedcomExportDienst, AHNOFBFilterDienst, AHNRegisterDienst, AHNZeichenHelfer,
  AHNGedcomFamilienModell, AHNOFBArbeitsvertrag, AHNOFBArbeitsmodell,
  AHNTabellenLeerlauf;

{$R ..\Forms\ImportExport.DFM}



function OFBUeberschrift(var AWert: AnsiString): Boolean;
var
  Eingabe: string;
begin
  Eingabe := AWert;
  Result := InputQuery(IEOFBUeberschriftTitel, IEOFBUeberschriftFrage, Eingabe);
  if Result then AWert := Eingabe;
end;

function OFBPersonenfelder(const AKommentar: string): string;
var
  MitUID, MitAenderung: Boolean;
begin
  MitUID := False;
  MitAenderung := False;
  if Form24 <> nil then
  begin
    MitUID := Form24.chkUID.Checked;
    MitAenderung := Form24.chkLetzteAenderung.Checked;
  end;
  Result := PersonenfelderFuerAusgabe(AKommentar, MitUID, MitAenderung);
end;

procedure SchreibeGedcomFormAbsender(ADatei: TGedcomDatei);
var
  Absender: TGedcomAbsender;
begin
  Absender.Name := Form27.edtName.Text;
  Absender.Vorname := Form27.edtVorname.Text;
  Absender.PLZ := Form27.edtWert3.Text;
  Absender.Ort := Form27.edtWert5.Text;
  Absender.Telefon := Form27.edtWert4.Text;
  Absender.Email := Form27.edtWert6.Text;
  SchreibeGedcomAbsender(ADatei, Absender, gIntWert35 = 1);
end;

procedure SchreibeGedcomFormKopf(ADatei: TGedcomDatei);
begin
  SchreibeGedcomKopf(ADatei, Form1.dlgWert1.FileName,
    Form27.radANSI.Checked, Form27.radUTF8.Checked, Form27.radUnicode.Checked,
    gIntWert36, gIntWert35, gIntWert37);
end;

{ Local helpers of the original, unit level (not members of TForm3). }

procedure BereiteOFBVorschauVor(AVorschau: TDruckvorschauForm;
  ADaten: TDataSet; const ATitel, AUeberschrift: string);
var
  Zeilen: TStringList;
begin
  if (AVorschau = nil) or AVorschau.Visible then
    raise Exception.Create(IEOFBVorschauNichtVerfuegbar);
  Zeilen := TStringList.Create;
  try
    if not LeseOFBVorschauZeilen(ADaten, Zeilen) then
      Zeilen.Add(IEOFBKeineEintraege);
    AVorschau.SetzeVorschaustandard;
    AVorschau.BereiteListenVorschauVor(AUeberschrift, Zeilen, ATitel, 1,
      False, 'OFB');
    ZeigeInterneBerichtOptionen(AVorschau, nil);
    AVorschau.sbtWert6.Enabled := True;
    AVorschau.sbtWert6.Visible := True;
  finally
    Zeilen.Free;
  end;
end;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm3.BindeDaten(AAusgabeZeilen, AOFBArbeit, AEhen3, AEhen4, AEhen,
  APersonen, APersonen7, AGedcomQuellen, AGedcomQuellenTitel, AVorfahren,
  AImportQuelle, APaare, AOrte: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
  FOFBArbeit := AOFBArbeit;
  FEhen3 := AEhen3;
  FEhen4 := AEhen4;
  FEhen := AEhen;
  FPersonen := APersonen;
  FPersonen7 := APersonen7;
  FGedcomQuellen := AGedcomQuellen;
  FGedcomQuellenTitel := AGedcomQuellenTitel;
  FVorfahren := AVorfahren;
  FImportQuelle := AImportQuelle;
  FPaare := APaare;
  FOrte := AOrte;
end;

procedure TForm3.SicherstellenDaten;
begin
  if FPersonen = nil then
    BindeDaten(DataModule2.AusgabeZeilenDataSet, DataModule2.OFBArbeitDataSet,
      DataModule2.Ehen3DataSet, DataModule2.Ehen4DataSet,
      DataModule2.EhenDataSet, DataModule2.PersonenDataSet,
      DataModule2.Personen7DataSet, DataModule2.GedcomQuellenDataSet,
      DataModule2.GedcomQuellenTitelDataSet, DataModule2.VorfahrenDataSet,
      DataModule2.ImportQuelleDataSet, DataModule2.PaareDataSet,
      DataModule2.OrteDataSet);
end;

procedure TForm3.ofb2;
var
  krg: Integer;                                 {0058CBBE [ebp-8] Table1.Nummer}
  OFBFilter: TOFBFilter;
  FilterDienst: TOFBFilterDienst;
  OFBRegeln: TOFBArbeitsregeln;
  gueltig: Boolean;                             {0058CD39 [ebp-60]}
  eheIndex: Integer;                                 {0058D79E esi Table18-Ehenzaehler}
  s, u: AnsiString;                    {00576EB0-Ergebnisse / [ebp-114] toter Copy / [ebp-48]}
  i: Integer;                                   {0058CD7D [ebp-64] Loop-Zaehler / 005904AF Ehen-Rest}
  leseMarke: TBookmark;                               {0058EA2D vtbl+150 GetBookmark [ebp-34]}
  prevName: AnsiString;                         {0058F4CB [ebp-44] Namens-Vergleich}
  textPuffer: AnsiString;                              {0058F4DD [ebp-4C] Body-Temp}
  s50: AnsiString;                              {0058F4E5 [ebp-50] Body-Temp}
  eli: Integer;                                 {0059257D [ebp-38] Marker-Flag Kind (tblOFBArbeit/gesp. Haupt)}
  t1Num: Integer;                               {0058F5B4 [ebp-10] Table1-Nummer}
  n1C: Integer;                                 {0058F568 [ebp-1C] Zaehler}
  v: AnsiString;                                {0058FDB5 sub_00576FF8-Ergebnis}
  iEh: Integer;                                 {005904B2 [ebp-14] Ehen-Index}
  n20: Integer;                                 {005904B9 [ebp-20] Ehen-Reset-Zaehler}
  epNummer: Integer;                                {00590570 [ebp-30] Epnum-Kopie}
  partnerNummer: Integer;                                {00590ED2 edi Partner-Nummer}
  k: Integer;                                   {00591C62 [ebp-18] Kommentar-Loop-Zaehler}
  ofbSortierung: TSortierung;
begin
  SicherstellenDaten;
  BeginneProgrammarbeit;
  try
  if (DruckvorschauForm = nil) or DruckvorschauForm.Visible then
    raise Exception.Create(IEOFBVorschauNichtVerfuegbar);
  { 0058CB84: OFB-Report ofb2 - zweite Variante des Ortsfamilienbuch-Reports.
    Aehnlich ofb3, aber die Ehen laufen ueber Table15 [0E8] ('num'-Index)
    statt Table18; Setup sammelt Form24-Filterstrings und oeffnet
    Table1/Table18/Table15. Chunk 1 = Prolog (0058CB84..0058CEF8). }
  krg := FPersonen.FieldByName('Nummer').AsInteger;                 {0058CBAC..BE [534]+58}
  gStrTextWert39 := '';                                       {0058CBC1..C6 @LStrClr}
  Form1.BearbeitenFrame.ZeigeOFBErstellung;                    {0058CBCB..CC03}
  Form1.Refresh;                                             {0058CC08..11}
  Screen.Cursor := crHourGlass;                              {0058CC14..1F 0FFF5}
  gStrWert162 := TStringList.Create;                       {0058CC24..30}
  gStrWert162.Sorted := True;                              {0058CC35..3C SetSorted dl=1}
  PByte(Integer(gStrWert162)+$1D)^ := 0;                   {0058CC41..46}
  gStrWert163 := TStringList.Create;                       {0058CC4A..56}
  gStrWert163.Sorted := True;                              {0058CC5B..62}
  PByte(Integer(gStrWert163)+$1D)^ := 0;                   {0058CC67..6C}
  FOFBArbeit.Open;                                          {0058CC70..82 [8B8] — 1x Open, kein 2.}
  DataModule2.LeereTabelle(FOFBArbeit);                                  {0058CC89..94}
  FOFBArbeit.DisableControls;                               {0058CC9B..A1}
  FPersonen.Open;                                   {0058CCAD..B5 [5C]}
  DataModule2.Sortiere(FPersonen, soStandard);                        {0058CCBC..C1 xor edx,edx = nil}
  FPersonen.First;                                  {0058CCD0..D5}
  FPersonen.DisableControls;                        {0058CCDC..E4}
  FEhen4.Open;                                  {0058CCED..F6 [140]}
  DataModule2.Sortiere(FEhen4, soNummer);                    {0058CCFD..58CD08 5953AC}
  FEhen4.First;                                 {0058CD14..1A}
  FEhen4.DisableControls;                       {0058CD24..2C}
  OFBFilter := ErstelleOFBFilter(Form24.lstWert3.Items,
    Form24.lstWert4.Items, Form24.lstWert6.Items);
  gueltig := OFBFilter.NurHofnamen;
  if gueltig then                                            {0058CEAA..CF cmp [ebp-60],0 je->CECF}
  begin
    Form24.radHeiratsDatum.Visible := True;                     {0058CEB8..CF [38C] +0C8 SetVisible}
  end;
  FEhen3.Open;                                  {0058CECF..E1 [0E8] TTable}
  DataModule2.Sortiere(FEhen3, soNummer);                    {0058CEE8..F3 5953AC}
  { 0058CEF8 jmp 0058DA45 - Schleifen-Condition }
  FilterDienst := TOFBFilterDienst.Create(DataModule2, OFBFilter);
  try
    OFBRegeln := StandardOFBArbeitsregeln;
    DataModule2.ErstelleOFBMaenner(FilterDienst.Passt, gIntWert2416 <> 0,
      gIntWert243 = 1, gIntWert24 = 1, gIntWert242 = 1, OFBRegeln);
    DataModule2.Sortiere(FPersonen, soStandard);                            {0058DA5C..68 xor edx,edx}
    FPersonen.First;                                      {0058DA6D..77}
    if gueltig then                                                {0058DA7C..A5 je->E996}
    begin
      Form24.radHeiratsDatum.Visible := True;                         {0058DA8E..A5 [38C] +0C8 SetVisible}
    end;
    { 0058DAA5 jmp 0058E996 - Schleifen-Condition 2. Table1-Pass (W-Zweig) }
    DataModule2.ErstelleOFBFrauen(FilterDienst.Passt, gIntWert2416 <> 0,
      gIntWert243 = 1, gIntWert24 = 1, gIntWert242 = 1, OFBRegeln);
  finally
    FilterDienst.Free;
  end;
  DataModule2.BereiteOFBArbeitsdatenVor(gueltig, gIntWert2416 <> 0);
  { 0058F401: Output-Setup }
  DataModule2.AktualisiereIndexDefs(FOFBArbeit);                                    {0058F401..F413 GetIndexDefs+Update}
  DataModule2.Sortiere(FOFBArbeit, soOFBName);                                   {0058F418..F42A [59543C]}
  if gueltig then                                                  {0058F42F..F433 je->F44C}
    DataModule2.Sortiere(FOFBArbeit, soOFBHeirat);                               {0058F435..F447 [595448]}
  DataModule2.Sortiere(FPersonen, soStandard);                              {0058F44C..F458 xor edx,edx}
  FOFBArbeit.First;                                               {0058F45D..F46A}
  FAusgabeZeilen.Open;                                        {0058F46F..F47C [0E0]}
  FAusgabeZeilen.Close;                                       {0058F481..F48E}
  DataModule2.LeereTabelle(FAusgabeZeilen);                                  {0058F493..F4A0}
  FAusgabeZeilen.Open;                                        {0058F4A5..F4B2}
  eheIndex := 0;                                                        {0058F4B7 xor esi,esi}
  FOFBArbeit.First;                                               {0058F4B9..F4C6}
  prevName := ' ';                                                 {0058F4CB..F4D3 [ebp-44] 595458}
  while not FOFBArbeit.Eof do                                     {0058F4D8 jmp->00594B8B / 00594B9F je->F4DD}
  begin
    textPuffer := '';                                                     {0058F4DD..F4E4 LStrClr [ebp-4C]}
    s50 := '';                                                     {0058F4E5..F4EC LStrClr [ebp-50]}
    if Trim(FOFBArbeit.FieldByName('Prob').AsString) = '' then                    {0058F4ED..F51D [910]+60 Trim jbe->00594B63}
    begin
      FOFBArbeit.Next;                                            {00594B63 = Loop-Bottom}
      Continue;
    end;
    if eheIndex > 0 then                                                {0058F523 test esi,esi jle->F568}
    begin
      FAusgabeZeilen.Append;                                  {0058F527..F536 [0E0]}
      FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';                     {0058F539..F54D [1E8]+0B0 595458}
      FAusgabeZeilen.Post;                                    {0058F553..F562 +248}
    end;
    n1C := 0;                                                      {0058F568..F56A [ebp-1C]}
    DataModule2.Suche(FPersonen, [StrToInt(FOFBArbeit.FieldByName('Prob').AsString)]); {0058F56D..F5AF [5C] ohne Test}
    t1Num := FPersonen.FieldByName('Nummer').AsInteger;                   {0058F5B4..F5C3 [534]+58 -> [ebp-10]}
    if FPersonen.FieldByName('Name').AsString <> prevName then            {0058F5C9..F5EF [540]+60 je->F6FA}
    begin
      FAusgabeZeilen.Append;                                  {0058F5F5..F602}
      FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';                     {0058F607..F61B}
      FAusgabeZeilen.Post;                                    {0058F621..F630}
      FAusgabeZeilen.Append;                                  {0058F636..F643}
      FAusgabeZeilen.FieldByName('Zeile').AsString :=                         {0058F648..F689 ucase [540]+60}
        UCaseOSB(FPersonen.FieldByName('Name').AsString);
      FAusgabeZeilen.Post;                                    {0058F68F..F69E}
      FAusgabeZeilen.Append;                                  {0058F6A4..F6B1}
      FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';                     {0058F6B6..F6CA}
      FAusgabeZeilen.Post;                                    {0058F6D0..F6DF}
      prevName := FPersonen.FieldByName('Name').AsString;                 {0058F6E5..F6F7 -> [ebp-44]}
    end;
    gStrTextWert36 := '';                                           {0058F6FA..F6FC ebx=@gStrTextWert36}
    Inc(eheIndex);                                                      {0058F701}
    FAusgabeZeilen.Append;                                    {0058F702..F70F}
    FAusgabeZeilen.FieldByName('Nm').AsString := IntToStr(eheIndex);               {0058F714..F736 [1EC]+0B0}
    gStrTextWert32 := ' ';                                          {0058F73C..F746 @LStrAsg 595458}
    if Trim(FPersonen.FieldByName('Namex').AsString) <> '' then           {0058F74B..F77B [5BC] Trim jbe->F7C5}
      gStrTextWert32 := gStrTextWert32 + ' (' +                      {0058F77D..F7C0 CatN edx=3}
        Trim(FPersonen.FieldByName('Namex').AsString) + ') ';
    gStrTextWert36 := UCaseOSB(FPersonen.FieldByName('Name').AsString) +      {0058F7C5..F822 CatN edx=3 -> ebx}
      gStrTextWert32 + FPersonen.FieldByName('Vornamen').AsString;
    if Trim(FPersonen.FieldByName('Name').AsString) <> '' then            {0058F827..F857 Trim jbe->FAD9}
    begin
      if gIntWert2417 = 1 then                                    {0058F85D..F864 cmp1 jne->F8A1}
        gStrTextWert36 := gStrTextWert36 + ' [DS ' +                 {0058F866..F89C CatN edx=4 ebx}
          IntToStr(FPersonen.FieldByName('Nummer').AsInteger) + ']';
      u := ZahlRechts6(eheIndex);
      gStrWert162.Add(OFBRegisterPerson(
        FPersonen.FieldByName('Name').AsString, FPersonen.FieldByName('Vornamen').AsString,
        FPersonen.FieldByName('Gebjahr').AsString, gIntWert2414 = 1,
        gIntWert2415 = 1, False, eheIndex));
    end; { 0058F827..FAD6 if Trim(Name) }
    if not gueltig then                                         {0058FAD9..FADF cmp [ebp-60]0 jne->FB30 = skip wenn gueltig}
      if FOFBArbeit.FieldByName('Aus').AsInteger > 0 then                      {0058FADF..FB0E [920]+58 test jle->FB30}
        gStrTextWert36 := gStrTextWert36 + ' [aus ' +             {0058FAF5..FB2B CatN edx=4 ebx}
          IntToStr(FOFBArbeit.FieldByName('Aus').AsInteger) + '] ';
    if gIntWert2410 = 1 then                                   {0058FB30..FB37 jne->FB9C}
      if Trim(FPersonen.FieldByName('Religion').AsString) <> '' then   {0058FB39..FB69 [54C] Trim jbe->FB9C}
        gStrTextWert36 := gStrTextWert36 + ', ' +                 {0058FB6B..FB97 CatN edx=3 ebx}
          FPersonen.FieldByName('Religion').AsString;
    if gIntWert245 = 1 then                                   {0058FB9C..FBA3 jne->FC6F}
    begin
      if Trim(FPersonen.FieldByName('Beruf').AsString) <> '' then      {0058FBA9..FBD9 [550] Trim jbe->FC0C}
        gStrTextWert36 := gStrTextWert36 + ', ' +                 {0058FBDB..FC07 CatN edx=3 ebx}
          FPersonen.FieldByName('Beruf').AsString;
      if Trim(FPersonen.FieldByName('Hausname').AsString) <> '' then   {0058FC0C..FC3C [5C8] Trim jbe->FC6F}
        gStrTextWert36 := gStrTextWert36 + ', ' +                 {0058FC3E..FC6A CatN edx=3 ebx}
          FPersonen.FieldByName('Hausname').AsString;
    end;
    if Trim(FPersonen.FieldByName('Lebensort').AsString) <> '' then    {0058FC6F..FC9F [578] Trim jbe->FCD2}
      gStrTextWert36 := gStrTextWert36 + ' in ' +                 {0058FCA1..FCCD CatN edx=3 ebx}
        FPersonen.FieldByName('Lebensort').AsString;
    if (Trim(FPersonen.FieldByName('Gebjahr').AsString) <> '') or       {0058FCD2..FD02 [55C] ja->FD3A}
       (Trim(FPersonen.FieldByName('Gebort').AsString) <> '') then      {0058FD04..FD34 [560] jbe->FEDD}
    begin
      OFBDatumNormalisieren(FPersonen.FieldByName('Gebtag').AsString + '.' +     {0058FD3A..FDB0 inner CatN ebp-384 edx=5}
        FPersonen.FieldByName('Gebmonat').AsString + '.' +              {0058FDB5..FDC1 -> [ebp-380]}
        FPersonen.FieldByName('Gebjahr').AsString, v);
      gStrTextWert36 := gStrTextWert36 + ' * ' + v;                {0058FD3A..FDD3 CatN edx=3 ebx}
      if gIntWert2413 = 1 then                                  {0058FDD8..FDDF jne->FE51}
      begin
        if Trim(FPersonen.FieldByName('Gebort').AsString) <> '' then    {0058FDE1..FE11 [560] Trim jbe->FE82}
        begin
          ErgaenzeOFBOrt(FPersonen.FieldByName('Gebort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);            {0058FE13..FE3A eax=[ebp-4]}
          gStrTextWert39 := gStrTextWert39 + u;                    {0058FE3F..FE4A LStrCat}
        end;
      end
      else
        gStrTextWert36 := gStrTextWert36 + ' ' +                   {0058FE51..FE7D CatN edx=3 ebx}
          FPersonen.FieldByName('Gebort').AsString;
      u := ZahlRechts6(eheIndex);                                      {0058FEA5..FEAD eax=esi}
      gStrWert163.Add(FPersonen.FieldByName('Gebort').AsString + '' + u); {0058FE82..FED5 CatN ebp-3A8 edx=3}
    end                                                          {0058FED8 jmp 005900E3 ueberspringt Tauf-Block}
    else
    begin
      if (Trim(FPersonen.FieldByName('Taufjahr').AsString) <> '') or    {0058FEDD..FF0D [56C] ja->FF45}
         (Trim(FPersonen.FieldByName('Taufort').AsString) <> '') then   {0058FF0F..FF3F [570] jbe->005900E3}
      begin
        OFBDatumNormalisieren(FPersonen.FieldByName('Tauftag').AsString + '.' +  {0058FF45..FFBB inner ebp-3C8 edx=5}
          FPersonen.FieldByName('Taufmonat').AsString + '.' +           {0058FFC0..FFCC -> [ebp-3C4]}
          FPersonen.FieldByName('Taufjahr').AsString, v);
        gStrTextWert36 := gStrTextWert36 + ' ~ ' + v;              {0058FF45..FFDE CatN edx=3 ebx}
        if gIntWert2413 = 1 then                                {0058FFE3..FFEA jne->0059005C}
        begin
          if Trim(FPersonen.FieldByName('Taufort').AsString) <> '' then {0058FFEC..001C [570] Trim jbe->0059008D}
          begin
            ErgaenzeOFBOrt(FPersonen.FieldByName('Taufort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);         {0059001E..0045}
            gStrTextWert39 := gStrTextWert39 + u;                  {0059004A..0055 LStrCat}
          end;
        end
        else
          gStrTextWert36 := gStrTextWert36 + ' ' +                 {0059005C..0088 CatN edx=3 ebx}
            FPersonen.FieldByName('Taufort').AsString;
        u := ZahlRechts6(eheIndex);                                    {005900B0..00B8}
        gStrWert163.Add(FPersonen.FieldByName('Taufort').AsString + '' + u); {0059008D..00E0 CatN ebp-3EC edx=3}
      end;
    end;
    if (Trim(FPersonen.FieldByName('Stjahr').AsString) <> '') or        {005900E3..0113 [584] ja->014B}
       (Trim(FPersonen.FieldByName('Stort').AsString) <> '') then       {00590115..0145 [588] jbe->03CB}
    begin
      OFBDatumNormalisieren(FPersonen.FieldByName('Sttag').AsString + '.' +      {0059014B..01C1 inner ebp-40C edx=5}
        FPersonen.FieldByName('Stmonat').AsString + '.' +               {005901C6..01D2 -> [ebp-408]}
        FPersonen.FieldByName('Stjahr').AsString, v);
      gStrTextWert36 := gStrTextWert36 + ' + ' + v;                {0059014B..01E4 CatN edx=3 ebx}
      if gIntWert2413 = 1 then                                  {005901E9..01F0 jne->0262}
      begin
        if Trim(FPersonen.FieldByName('Stort').AsString) <> '' then     {005901F2..0222 [588] Trim jbe->0293}
        begin
          ErgaenzeOFBOrt(FPersonen.FieldByName('Stort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);             {00590224..024B}
          gStrTextWert39 := gStrTextWert39 + u;                    {00590250..025B LStrCat}
        end;
      end
      else
        gStrTextWert36 := gStrTextWert36 + ' ' +                   {00590262..028E CatN edx=3 ebx}
          FPersonen.FieldByName('Stort').AsString;
      u := ZahlRechts6(eheIndex);                                      {005902B6..02BE}
      gStrWert163.Add(FPersonen.FieldByName('Stort').AsString + '' + u); {00590293..02D4 CatN ebp-430 edx=3}
    end;
    if gIntWert247 = 1 then                                   {005902E9..02F0 jne->035A}
      if Trim(FPersonen.FieldByName('Todesurs').AsString) <> '' then   {005902F2..0322 [58C] Trim jbe->035A}
        gStrTextWert36 := gStrTextWert36 + ' (' +                 {00590324..0355 CatN edx=4 ebx}
          FPersonen.FieldByName('Todesurs').AsString + ')';
    if gIntWert244 = 1 then                                   {0059035A..0361 jne->03CB}
      if Trim(FPersonen.FieldByName('Alter').AsString) <> '' then      {00590363..0393 [5EC] Trim jbe->03CB}
        gStrTextWert36 := gStrTextWert36 + ' (' +                 {00590395..03C6 CatN edx=4 ebx}
          FPersonen.FieldByName('Alter').AsString + ')';
    v := OFBPersonenfelder(FPersonen.FieldByName('Kommentar').AsString);
    if v <> '' then gStrTextWert36 := gStrTextWert36 + #13#10 + v;
    if gIntWert246 = 1 then                                   {005903CB..03D2 jne->0437}
      if Trim(SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString)) <> '' then
        gStrTextWert36 := gStrTextWert36 + #13#10 +               {00590406..0432 CatN edx=3 ebx 595518}
          SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString);
    if Trim(FOFBArbeit.FieldByName('Eh').AsString) <> '' then                  {00590437..0467 [914]+60 jbe->005944D1}
    begin
      i := Round(Length(FOFBArbeit.FieldByName('Eh').AsString) / 7);            {0059046D..04AF LStrLen fdiv 7 @ROUND [ebp-64]}
      if i > 0 then                                              {005904A7..04A9 test jle->005944D1}
      begin
        iEh := 1;                                                {005904B2 [ebp-14]}
        repeat                                                   {005904B9 = Loop-Head}
          n20 := 0;                                              {005904B9..04BB xor eax [ebp-20]}
          DataModule2.Suche(FEhen4,                            {005904BE..04F2 [140] ohne Test}
            [FPersonen.FieldByName('Nummer').AsInteger]);
          while FEhen4.FieldByName('Nummer').AsInteger =           {00594497..44BF je->005904FC}
                FPersonen.FieldByName('Nummer').AsInteger do
          begin
            if StrToInt(Copy(FOFBArbeit.FieldByName('Eh').AsString,             {005904FC..0558 LStrCopy+StrToInt vs [4CC]}
              (iEh - 1) * 7 + 1, 6)) =
              FEhen4.FieldByName('Epnum').AsInteger then
            begin                                                {jne->005943D7 = Tail}
              epNummer := FEhen4.FieldByName('Epnum').AsInteger;         {0059055E..0570 [4CC]+58 [ebp-30]}
              if Pos('Ehes', FEhen4.FieldByName('Verbind').AsString) > 0 then {00590573..059D [4F8] jle->0C0B}
              begin
                if Trim(FEhen4.FieldByName('Sajahr').AsString) <> '' then     {005905A3..05D3 [4EC] jbe->0635}
                begin
                  FOFBArbeit.Edit;                                {005905D5..05E2 [8B8]}
                  if not gueltig then                              {005905E7..05EB [ebp-60] jne->0620}
                    FOFBArbeit.FieldByName('Hei').AsString :=                     {005905ED..061A [924] <- [4EC] Sajahr}
                      FEhen4.FieldByName('Sajahr').AsString;
                  FOFBArbeit.Post;                                {00590620..062F +248}
                end;
                if (Trim(FEhen4.FieldByName('Sajahr').AsString) <> '') or   {00590635..0665 [4EC] ja->069D}
                   (Trim(FEhen4.FieldByName('Saort').AsString) <> '') then  {00590667..0697 [4F0] jbe->08C3}
                begin
                  u := FEhen4.FieldByName('Satag').AsString + '.' +    {0059069D..071D inner CatN ebp-49C edx=5}
                       FEhen4.FieldByName('Samonat').AsString + '.' +
                       FEhen4.FieldByName('Sajahr').AsString;
                  OFBDatumNormalisieren(u, v);                              {00590722..072E [ebp-498]}
                  gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + {0059069D..0740 CatN edx=5 ebx}
                    '- oo ' + v;                                   {00595538}
                  if gIntWert2413 = 1 then                        {00590745..074C jne->07BE}
                  begin
                    if Trim(FEhen4.FieldByName('Saort').AsString) <> '' then {0059074E..077E [4F0] jbe->07EF}
                    begin
                      ErgaenzeOFBOrt(FEhen4.FieldByName('Saort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);  {00590780..07A7 eax=[ebp-4]}
                      gStrTextWert39 := gStrTextWert39 + u;          {005907AC..07B7 LStrCat}
                    end;
                  end
                  else
                    gStrTextWert36 := gStrTextWert36 + ' ' +         {005907BE..07EA CatN edx=3 ebx}
                      FEhen4.FieldByName('Saort').AsString;
                  u := ZahlRechts6(eheIndex);                            {00590818..081A eax=esi}
                  gStrWert163.Add(FEhen4.FieldByName('Saort').AsString + '' + u); {005907EF..0842 CatN ebp-4C0 edx=3}
                  if gIntWert248 = 1 then                        {00590845..084C jne->0BFD}
                    if Trim(FEhen4.FieldByName('Satrauz').AsString) <> '' then {00590852..0882 [4F4] jbe->0BFD}
                      gStrTextWert36 := gStrTextWert36 + ' (TZ: ' + {00590888..08B9 CatN edx=4 ebx}
                        FEhen4.FieldByName('Satrauz').AsString + ')';
                end
                else if (Trim(FEhen4.FieldByName('Hjahr').AsString) <> '') or   {005908C3..08F3 [4D8] ja->092B}
                        (Trim(FEhen4.FieldByName('Hort').AsString) <> '') then  {005908F5..0925 [4DC] jbe->0BE0}
                begin
                  u := FEhen4.FieldByName('Htag').AsString + '.' +    {0059092B..09AB inner CatN ebp-4EC edx=5}
                       FEhen4.FieldByName('Hmonat').AsString + '.' +
                       FEhen4.FieldByName('Hjahr').AsString;
                  OFBDatumNormalisieren(u, v);                              {005909B0..09BC [ebp-4E8]}
                  gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + {0059092B..09CE CatN edx=5 ebx}
                    '- oo ' + v;
                  if gIntWert2413 = 1 then                        {005909D3..09DA jne->0AE2}
                  begin
                    if Trim(FEhen4.FieldByName('Hjahr').AsString) <> '' then {005909E0..0A10 [4D8] jbe->0A72}
                    begin
                      FOFBArbeit.Edit;                            {00590A12..0A1F [8B8]}
                      if not gueltig then                          {00590A24..0A28 [ebp-60] jne->0A5D}
                        FOFBArbeit.FieldByName('Hei').AsString :=                 {00590A2A..0A57 [924] <- [4D8] Hjahr}
                          FEhen4.FieldByName('Hjahr').AsString;
                      FOFBArbeit.Post;                            {00590A5D..0A6C +248}
                    end;
                    if Trim(FEhen4.FieldByName('Hort').AsString) <> '' then {00590A72..0AA2 [4DC] jbe->0B13}
                    begin
                      ErgaenzeOFBOrt(FEhen4.FieldByName('Hort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);    {00590AA4..0ACB}
                      gStrTextWert39 := gStrTextWert39 + u;           {00590AD0..0ADB LStrCat}
                    end;
                  end
                  else
                    gStrTextWert36 := gStrTextWert36 + ' ' +          {00590AE2..0B0E CatN edx=3 ebx}
                      FEhen4.FieldByName('Hort').AsString;
                  u := ZahlRechts6(eheIndex);                             {00590B3C..0B3E eax=esi}
                  gStrWert163.Add(FEhen4.FieldByName('Hort').AsString + '' + u); {00590B13..0B66 CatN ebp-51C edx=3}
                  if gIntWert248 = 1 then                         {00590B69..0B70 jne->0BFD}
                    if Trim(FEhen4.FieldByName('Trauz').AsString) <> '' then {00590B76..0BA6 [4E0] jbe->0BFD}
                      gStrTextWert36 := gStrTextWert36 + ' (TZ: ' +  {00590BA8..0BD9 CatN edx=4 ebx}
                        FEhen4.FieldByName('Trauz').AsString + ')';
                end
                else
                  gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + '- oo'; {00590BE0..0BF8 CatN edx=4 ebx}
                gStrTextWert36 := gStrTextWert36 + ': ';              {00590BFD..0C04 LStrCat 595568}
              end                                                   {00590C09 jmp 00590C54}
              else
              begin
                if Pos('Bezie', FEhen4.FieldByName('Verbind').AsString) > 0 then {00590C0B..0C35 [4F8] jle->0C54}
                  gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + {00590C37..0C4F CatN edx=4 ebx}
                    '- o-o : ';                                     {00595584}
              end;
              DataModule2.Suche(FPersonen,                           {00590C54..0C85 [5C] ohne Test}
                [FEhen4.FieldByName('Epnum').AsInteger]);
              gStrTextWert36 := gStrTextWert36 +                     {00590C8A..0CE8 CatN edx=4 ebx}
                UCaseOSB(FPersonen.FieldByName('Name').AsString) + ' ' +      {00590CB0 ucase eax=[ebp-4]}
                FPersonen.FieldByName('Vornamen').AsString;
              leseMarke := TBookmark(PChar(FOFBArbeit.Bookmark));        {00590CED..0D02 vtbl+150 [ebp-3C]}
              DataModule2.Sortiere(FOFBArbeit, soOFBPro);                       {00590D05..0D17 [595418]}
              if (FPersonen.FieldByName('Vater').AsInteger > 0) and        {00590D1C..0D30 [538] jle->108E}
                 (FPersonen.FieldByName('Mutter').AsInteger > 0) then      {00590D36..0D4A [53C] jle->108E}
              begin
                if gueltig then                                     {00590D50..0D54 [ebp-60] jne->0EC0}
                begin
                  partnerNummer := FPersonen.FieldByName('Nummer').AsInteger;      {00590EC0..0ED2 [534]+58 -> edi}
                  FPersonen7.Open;                        {00590ED4..0EE5 [13C]}
                  DataModule2.Sortiere(FPersonen7, soStandard);             {00590EE6..0EF5 SetIndexName ''/0}
                  DataModule2.Suche(FPersonen7, [partnerNummer]);             {00590EFA..0F1C self}
                  DataModule2.Suche(FPersonen7,                     {00590F21..0F55 [948] Vater}
                    [FPersonen7.FieldByName('Vater').AsInteger]);
                  gStrTextWert36 := gStrTextWert36 + ' <' +          {00590F5A..0FAE CatN edx=6 ebx}
                    FPersonen7.FieldByName('Name').AsString + ' ' +       {00590F61..0F76 [950]}
                    FPersonen7.FieldByName('Vornamen').AsString + '/';    {00590F84..0F99 [954]}
                  DataModule2.Suche(FPersonen7, [partnerNummer]);             {00590FB3..0FD5 self}
                  DataModule2.Suche(FPersonen7,                     {00590FDA..100E [94C] Mutter}
                    [FPersonen7.FieldByName('Mutter').AsInteger]);
                  gStrTextWert36 := gStrTextWert36 +                 {00591013..1062 CatN edx=5 ebx}
                    FPersonen7.FieldByName('Name').AsString + ' ' +       {00591015..102A [950]}
                    FPersonen7.FieldByName('Vornamen').AsString + '>';    {00591038..104D [954]}
                  DataModule2.Suche(FPersonen7, [partnerNummer]);             {00591067..1089 self}
                end
                else
                begin
                  u := Zahl6(FPersonen.FieldByName('Vater').AsInteger); {00590D5A..0D77 [538] -> [ebp-544]}
                  if DataModule2.Suche(FOFBArbeit, [u]) then                 {00590D7D..0DA7 [8B8] jne->0E7C else->108E}
                  begin
                    while StrToInt(FOFBArbeit.FieldByName('Prob').AsString) =     {00590E7C..0E9C [910] je->0DB4 else->108E}
                      FPersonen.FieldByName('Vater').AsInteger do
                    begin
                      u := Zahl6(FPersonen.FieldByName('Mutter').AsInteger); {00590DB4..0DEB [53C] -> [ebp-54C]}
                      if Pos(u + '*', FOFBArbeit.FieldByName('Eh').AsString) > 0 then {00590DF0..0E0E [914] jle->0E50}
                      begin
                        gStrTextWert36 := gStrTextWert36 + ' [aus ' + {00590E10..0E46 CatN edx=4 ebx}
                          IntToStr(FOFBArbeit.FieldByName('Nm').AsInteger) + '] ';  {00590E29..0E3A [90C]}
                        Break;                                       {00590E4B jmp ->108E}
                      end;
                      FOFBArbeit.Next;                              {00590E50..0E5D}
                      if FOFBArbeit.Eof then Break;                 {00590E62..0E76 jne->108E}
                    end;
                  end;
                end;
              end;
              DataModule2.Sortiere(FOFBArbeit, soOFBName);                            {0059108E..10A0 [59543C]}
              if gueltig then                                           {005910A5..10A9 [ebp-60] je->10C2}
                DataModule2.Sortiere(FOFBArbeit, soOFBHeirat);                        {005910AB..10BD [595448]}
              FOFBArbeit.GotoBookmark(leseMarke);                            {005910C2..10D4 vtbl+1A0}
              if Trim(FPersonen.FieldByName('Name').AsString) <> '' then       {005910DA..110A Trim jbe->138C}
              begin
                if gIntWert2417 = 1 then                               {00591110..1117 jne->1154}
                  gStrTextWert36 := gStrTextWert36 + ' [DS ' +            {00591119..114F CatN edx=4 ebx}
                    IntToStr(FPersonen.FieldByName('Nummer').AsInteger) + ']';
                u := ZahlRechts6(eheIndex);
                gStrWert162.Add(OFBRegisterPerson(
                  FPersonen.FieldByName('Name').AsString, FPersonen.FieldByName('Vornamen').AsString,
                  FPersonen.FieldByName('Gebjahr').AsString, gIntWert2414 = 1,
                  gIntWert2415 = 1, False, eheIndex));
              end; { 005910DA..138C if Trim(Name) }
              if gIntWert2410 = 1 then                                 {0059138C..1393 jne->13F8}
                if Trim(FPersonen.FieldByName('Religion').AsString) <> '' then {00591395..13C5 [54C] jbe->13F8}
                  gStrTextWert36 := gStrTextWert36 + ', ' +               {005913C7..13F3 CatN edx=3 ebx}
                    FPersonen.FieldByName('Religion').AsString;
              if gIntWert245 = 1 then                                 {005913F8..13FF jne->14CB}
              begin
                if Trim(FPersonen.FieldByName('Beruf').AsString) <> '' then    {00591405..1435 [550] jbe->1468}
                  gStrTextWert36 := gStrTextWert36 + ', ' +               {00591437..1463 CatN edx=3 ebx}
                    FPersonen.FieldByName('Beruf').AsString;
                if Trim(FPersonen.FieldByName('Hausname').AsString) <> '' then {00591468..1498 [5C8] jbe->14CB}
                  gStrTextWert36 := gStrTextWert36 + ', ' +               {0059149A..14C6 CatN edx=3 ebx}
                    FPersonen.FieldByName('Hausname').AsString;
              end;
              if (Trim(FPersonen.FieldByName('Gebjahr').AsString) <> '') or    {005914CB..14FB [55C] ja->1533}
                 (Trim(FPersonen.FieldByName('Gebort').AsString) <> '') then   {005914FD..152D [560] jbe->16D6}
              begin
                OFBDatumNormalisieren(FPersonen.FieldByName('Gebtag').AsString + '.' +  {00591533..15AE inner CatN ebp-5F0 edx=5}
                  FPersonen.FieldByName('Gebmonat').AsString + '.' +
                  FPersonen.FieldByName('Gebjahr').AsString, v);
                gStrTextWert36 := gStrTextWert36 + ' * ' + v;            {005915BF..15CC CatN edx=3 ebx}
                if gIntWert2413 = 1 then                               {005915D1..15D8 jne->164A}
                begin
                  if Trim(FPersonen.FieldByName('Gebort').AsString) <> '' then {005915DA..160A [560] jbe->167B}
                  begin
                    ErgaenzeOFBOrt(FPersonen.FieldByName('Gebort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);         {0059160C..1633 eax=[ebp-4]}
                    gStrTextWert39 := gStrTextWert39 + u;                 {00591638..1643 LStrCat}
                  end;
                end
                else
                  gStrTextWert36 := gStrTextWert36 + ' ' +                {0059164A..1676 CatN edx=3 ebx}
                    FPersonen.FieldByName('Gebort').AsString;
                u := ZahlRechts6(eheIndex);                                   {0059169E..16AB eax=esi}
                gStrWert163.Add(FPersonen.FieldByName('Gebort').AsString + '' + u); {0059167B..16CE CatN ebp-614 edx=3}
              end
              else if (Trim(FPersonen.FieldByName('Taufjahr').AsString) <> '') or {005916D6..1706 [56C] ja->173E}
                      (Trim(FPersonen.FieldByName('Taufort').AsString) <> '') then {00591708..1738 [570] jbe->18DC}
              begin
                OFBDatumNormalisieren(FPersonen.FieldByName('Tauftag').AsString + '.' + {0059173E..17B4 inner CatN ebp-634 edx=5}
                  FPersonen.FieldByName('Taufmonat').AsString + '.' +
                  FPersonen.FieldByName('Taufjahr').AsString, v);
                gStrTextWert36 := gStrTextWert36 + ' ~ ' + v;             {005917CA..17D7 CatN edx=3 ebx}
                if gIntWert2413 = 1 then                                {005917DC..17E3 jne->1855}
                begin
                  if Trim(FPersonen.FieldByName('Taufort').AsString) <> '' then  {005917E5..1815 [570] jbe->1886}
                  begin
                    ErgaenzeOFBOrt(FPersonen.FieldByName('Taufort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);          {00591817..183E}
                    gStrTextWert39 := gStrTextWert39 + u;
                  end;
                end
                else
                  gStrTextWert36 := gStrTextWert36 + ' ' +                  {00591855..1881 CatN edx=3 ebx}
                    FPersonen.FieldByName('Taufort').AsString;
                u := ZahlRechts6(eheIndex);                                     {005918A9..18B1 eax=esi}
                gStrWert163.Add(FPersonen.FieldByName('Taufort').AsString + '' + u); {00591886..18D9}
              end;
              if (Trim(FPersonen.FieldByName('Stjahr').AsString) <> '') or      {005918DC..190C [584] ja->1944}
                 (Trim(FPersonen.FieldByName('Stort').AsString) <> '') then     {0059190E..193E [588] jbe->1BC4}
              begin
                OFBDatumNormalisieren(FPersonen.FieldByName('Sttag').AsString + '.' +    {00591944..19BA inner CatN ebp-678 edx=5}
                  FPersonen.FieldByName('Stmonat').AsString + '.' +
                  FPersonen.FieldByName('Stjahr').AsString, v);
                gStrTextWert36 := gStrTextWert36 + ' + ' + v;              {005919D0..19DD CatN edx=3 ebx}
                if gIntWert2413 = 1 then                                 {005919E2..19E9 jne->1A5B}
                begin
                  if Trim(FPersonen.FieldByName('Stort').AsString) <> '' then    {005919EB..1A1B [588] jbe->1A8C}
                  begin
                    ErgaenzeOFBOrt(FPersonen.FieldByName('Stort').AsString, gStrTextWert36, u, DataModule2.LeseOFBOrt);            {00591A1D..1A44}
                    gStrTextWert39 := gStrTextWert39 + u;
                  end;
                end
                else
                  gStrTextWert36 := gStrTextWert36 + ' ' +                  {00591A5B..1A87 CatN edx=3 ebx}
                    FPersonen.FieldByName('Stort').AsString;
                u := ZahlRechts6(eheIndex);                                      {00591AAF..1AB7 eax=esi}
                gStrWert163.Add(FPersonen.FieldByName('Stort').AsString + '' + u); {00591A8C..1ADF}
              end;
              if gIntWert247 = 1 then                                    {00591AE2..1AE9 jne->1B53}
                if Trim(FPersonen.FieldByName('Todesurs').AsString) <> '' then    {00591AEB..1B1B [58C] jbe->1B53}
                  gStrTextWert36 := gStrTextWert36 + ' (' +                  {00591B1D..1B4E CatN edx=4 ebx}
                    FPersonen.FieldByName('Todesurs').AsString + ')';
              if gIntWert244 = 1 then                                    {00591B53..1B5A jne->1BC4}
                if Trim(FPersonen.FieldByName('Alter').AsString) <> '' then      {00591B5C..1B8C [5EC] jbe->1BC4}
                  gStrTextWert36 := gStrTextWert36 + ' (' +                  {00591B8E..1BBF CatN edx=4 ebx}
                    FPersonen.FieldByName('Alter').AsString + ')';
              v := OFBPersonenfelder(FPersonen.FieldByName('Kommentar').AsString);
              if v <> '' then gStrTextWert36 := gStrTextWert36 + #13#10 + v;
              if gIntWert246 = 1 then                                    {00591BC4..1BCB jne->1CBC}
                if Trim(SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString)) <> '' then
                begin
                  Form1.BearbeitenFrame.memKommentar.Clear;                                       {00591C07..1C16 [40C] vtbl+0DC}
                  Form1.BearbeitenFrame.memKommentar.Lines.Add(
                    SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString));
                  if Form1.BearbeitenFrame.memKommentar.Lines.Count > 0 then                      {00591C41..1C5C Count-1 jl->1CBC}
                    for k := 0 to Form1.BearbeitenFrame.memKommentar.Lines.Count - 1 do           {00591C5E..1C62 [ebp-18]}
                      gStrTextWert36 := gStrTextWert36 + #13#10 +           {00591C69..1CB7 CatN edx=3 ebx}
                        Trim(Form1.BearbeitenFrame.memKommentar.Lines[k]);
                end;
              DataModule2.Sortiere(FPersonen, soStandard);                          {00591CBC..1CC8 SetIndexName 0}
              FPersonen.First;                                    {00591CCD..1CD7}
              DataModule2.Suche(FPersonen, [t1Num]);                         {00591CDC..1CFE [ebp-10]}
              if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) <> 'M' then {00591D03..1D3C jne->310B}
              begin
                s50 := '';                                       {0059314A..4D LStrClr [ebp-50]}
                DataModule2.Sortiere(FPersonen, soMutter);           {00593152..61 [595424]}
                FPersonen.First;                        {00593166..70}
                if DataModule2.Suche(FPersonen, [t1Num]) then
                begin
                  while FPersonen.FieldByName('Mutter').AsInteger = t1Num do begin {005943BC..CE je->005931A9}
                    if FPersonen.FieldByName('Vater').AsInteger = epNummer then begin    {005931A9..BE je->005931C4; jne->0059434C}
                    begin
                      Inc(n1C);                                   {005931C4 / C7}
                      Inc(n20);                                   {005931C7}
                      if n20 = 1 then                             {005931CA..CE jne->005931ED}
                        gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + 'Kind(er): '; {005931D0..E8 CatN ebx edx=4}
                      if Form24.chkKindertabellarisch.Checked then           {005931F6..FC je->005935C9}
                      begin
                        gStrTextWert32 := ' ';                     {0059320A..14}
                        if gIntWert2418 = 1 then                {00593219..20 jne->0059329C}
                          if Trim(FPersonen.FieldByName('Namex').AsString) <> '' then {00593222..4B jbe->0059329C}
                            gStrTextWert32 := gStrTextWert32 + ' (' + Trim(FPersonen.FieldByName('Namex').AsString) + ') '; {00593254..97 CatN 253643C edx=3}
                        gStrTextWert36 := gStrTextWert36 + ' - ' + IntToStr(n1C) + '. ' + {0059329C..BF CatN ebx edx=7}
                          FPersonen.FieldByName('Name').AsString + gStrTextWert32 + FPersonen.FieldByName('Vornamen').AsString;
                      end else
                      begin
                        gStrTextWert32 := ' ';                     {005935C9..D3}
                        if gIntWert2418 = 1 then                {005935D8..DF jne->0059365B}
                          if Trim(FPersonen.FieldByName('Namex').AsString) <> '' then {005935E1..F6 jbe->0059365B}
                            gStrTextWert32 := gStrTextWert32 + ' (' + Trim(FPersonen.FieldByName('Namex').AsString) + ') '; {00593613..56 CatN 253643C edx=3}
                        gStrTextWert36 := gStrTextWert36 + ' - ' + IntToStr(n1C) + '. ' + {0059365B..C4 CatN ebx edx=7}
                          FPersonen.FieldByName('Name').AsString + gStrTextWert32 + FPersonen.FieldByName('Vornamen').AsString;
                      end;                                        {005936F9 Trim-Test teilt beide Arms}
                      if Trim(FPersonen.FieldByName('Name').AsString) <> '' then begin {0059333F jbe->0059397B}
                        if gIntWert2417 = 1 then                {005936F2..99 jne->00593743}
                          gStrTextWert36 := gStrTextWert36 + ' [DS ' + IntToStr(FPersonen.FieldByName('Nummer').AsInteger) + ']'; {00593708..3E CatN ebx edx=4}
                        v := ZahlRechts6(eheIndex);
                        gStrWert162.Add(OFBRegisterPerson(
                          FPersonen.FieldByName('Name').AsString, FPersonen.FieldByName('Vornamen').AsString,
                          FPersonen.FieldByName('Gebjahr').AsString, gIntWert2414 = 1,
                          gIntWert2415 = 1, True, eheIndex));
                        {005938AA/25 Arms Ende - jmp 0059397B}
                      end;
                      {0059397B [38]=0 + tblOFBArbeit-Marker/Scan/Restore (W)}
                      eli := 0;                                    {0059397D [ebp-38]}
                      ofbSortierung := DataModule2.AktuelleSortierung(FOFBArbeit);      {00593980..A3}
                      leseMarke := TBookmark(PChar(FOFBArbeit.Bookmark)); {005939A8..BD vtbl+150}
                      DataModule2.Sortiere(FOFBArbeit, soOFBPro);              {005939C0..D2}
                      FOFBArbeit.First;                           {005939D7..E4}
                      if gueltig then begin                        {005939E9 je->skip}
                        u := '';
                        u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {005939ED..F6}
                        if DataModule2.Suche(FOFBArbeit, [u]) then begin    {00593A02 hopp else koerper}
                          gStrTextWert36 := gStrTextWert36 + ' [' + IntToStr(FOFBArbeit.FieldByName('Nm').AsInteger) + ']'; {00593A44..7A CatN edx=4}
                          eli := 1;                               {00593A7F}
                        end;
                        FOFBArbeit.First;                         {00593A86..98}
                        while not FOFBArbeit.Eof do begin         {00593AA0 je->tail}
                          u := '';
                          u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {00593ACB..D6}
                          u := u + '*';
                          if Pos(u, FOFBArbeit.FieldByName('Eh').AsString) > 0 then begin {00593AF0 je->...}
                            gStrTextWert36 := gStrTextWert36 + ' [oo ' + IntToStr(FOFBArbeit.FieldByName('Nm').AsInteger) + ']'; {00593B50..2F CatN edx=4}
                            eli := 1;                             {00593B34}
                          end;
                          FOFBArbeit.Next;                         {00593B39..48}
                        end;
                      end;                                        {00593B63..77}
                      DataModule2.Sortiere(FOFBArbeit, ofbSortierung);      {00593B7D..90}
                      FOFBArbeit.GotoBookmark(leseMarke);               {00593BA5..B7 vtbl+1A0}
                      if eli = 0 then begin                          {00593BB1..BE jne->0059439A}
                        if gIntWert2410 = 1 then                  {00593BC0..E2 jne->00593C23}
                        begin
                          if Trim(FPersonen.FieldByName('Religion').AsString) <> '' then {00593BC5..F0 jbe->3C23}
                            gStrTextWert36 := gStrTextWert36 + ', ' + FPersonen.FieldByName('Religion').AsString; {00593BF2..1E CatN ebx edx=3}
                        end;
                        if gIntWert245 = 1 then                  {00593C23..2A jne->00593CF6}
                        begin
                          if Trim(FPersonen.FieldByName('Beruf').AsString) <> '' then {00593C30..60 jbe->3C93}
                            gStrTextWert36 := gStrTextWert36 + ', ' + FPersonen.FieldByName('Beruf').AsString; {00593C62..8E CatN ebx edx=3}
                        end;
                        if Trim(FPersonen.FieldByName('Hausname').AsString) <> '' then {00593C93..FBC jbe->3CF6}
                          gStrTextWert36 := gStrTextWert36 + ', ' + FPersonen.FieldByName('Hausname').AsString; {00593CC5..F1 CatN ebx edx=3}
                        if (Trim(FPersonen.FieldByName('Gebjahr').AsString) <> '') or
                           (Trim(FPersonen.FieldByName('Gebort').AsString) <> '') then begin {00593CF6..D26 je->3D5E}
                          gStrTextWert36 := gStrTextWert36 + ' * ' + Trim(FPersonen.FieldByName('Gebtag').AsString) + '.' + Trim(FPersonen.FieldByName('Gebmonat').AsString) + '.' + Trim(FPersonen.FieldByName('Gebjahr').AsString); {00593F41..1C CatN ebx edx=3}
                          OFBDatumNormalisieren(FPersonen.FieldByName('Gebtag').AsString + '.' + FPersonen.FieldByName('Gebmonat').AsString + '.' + FPersonen.FieldByName('Gebjahr').AsString, v); {00593DF5..1A}
                          gStrTextWert36 := gStrTextWert36 + v;
                          if gIntWert2413 = 1 then begin          {00593DFC..03 jne->3E7C}
                            if Trim(FPersonen.FieldByName('Gebort').AsString) <> '' then begin {00593E05..35 jbe->F3D3}
                              ErgaenzeOFBOrt(FPersonen.FieldByName('Gebort').AsString, gStrTextWert36, v, DataModule2.LeseOFBOrt); {00593E4B..62}
                              gStrTextWert39 := gStrTextWert39 + v;
                            end;
                          end
                        else
                          gStrTextWert36 := gStrTextWert36 + ' ' + FPersonen.FieldByName('Gebort').AsString;
                        v := ZahlRechts6(eheIndex);                       {00593E9A..AA}
                        gStrWert163.Add(FPersonen.FieldByName('Gebort').AsString + '' + v); {00593EAA..D2}
                        end else begin
                          if (Trim(FPersonen.FieldByName('Taufjahr').AsString) <> '') or
                             (Trim(FPersonen.FieldByName('Taufort').AsString) <> '') then begin {00593ED7..F7 jbe->F3D3}
                            gStrTextWert36 := gStrTextWert36 + ' ~ ' + Trim(FPersonen.FieldByName('Tauftag').AsString) + '.' + Trim(FPersonen.FieldByName('Taufmonat').AsString) + '.' + Trim(FPersonen.FieldByName('Taufjahr').AsString); {00593F3F..E3 CatN ebx edx=5}
                            OFBDatumNormalisieren(FPersonen.FieldByName('Tauftag').AsString + '.' + FPersonen.FieldByName('Taufmonat').AsString + '.' + FPersonen.FieldByName('Taufjahr').AsString, v); {00593FCA..03}
                            gStrTextWert36 := gStrTextWert36 + v + ' ' + FPersonen.FieldByName('Taufort').AsString; {00593FFB..4B CatN ebx edx=5}
                            if gIntWert2413 = 1 then begin       {00594000..07 jne->3DB5}
                              if Trim(FPersonen.FieldByName('Taufort').AsString) <> '' then begin {00594009..39 jbe->F3D3}
                                ErgaenzeOFBOrt(FPersonen.FieldByName('Taufort').AsString, gStrTextWert36, v, DataModule2.LeseOFBOrt); {0059403F..56}
                                gStrTextWert39 := gStrTextWert39 + v;
                              end;
                            end
                          else
                            gStrTextWert36 := gStrTextWert36 + ' ' + FPersonen.FieldByName('Taufort').AsString;
                        end;
                        v := ZahlRechts6(eheIndex);                       {005940A0..B8}
                        gStrWert163.Add(FPersonen.FieldByName('Taufort').AsString + '' + v); {005940B3..D1}
                      end;
                    if gIntWert249 = 1 then                     {005940D3..DA jne->00594144}
                    begin
                      if Trim(FPersonen.FieldByName('Taufpat').AsString) <> '' then {005940DC..0E0 jbe}
                        gStrTextWert36 := gStrTextWert36 + ' (TP: ' + FPersonen.FieldByName('Taufpat').AsString + ')'; {0059410E..3F CatN ebx edx=4}
                    end;
                    if (Trim(FPersonen.FieldByName('Stjahr').AsString) <> '') or
                       (Trim(FPersonen.FieldByName('Stort').AsString) <> '') then begin {00594144..D26 je->AC}
                      gStrTextWert36 := gStrTextWert36 + ' + ' + Trim(FPersonen.FieldByName('Sttag').AsString) + '.' + Trim(FPersonen.FieldByName('Stmonat').AsString) + '.' + Trim(FPersonen.FieldByName('Stjahr').AsString); {005941AC..E3 CatN ebx edx=3}
                      OFBDatumNormalisieren(FPersonen.FieldByName('Sttag').AsString + '.' + FPersonen.FieldByName('Stmonat').AsString + '.' + FPersonen.FieldByName('Stjahr').AsString, v); {00594233..53}
                      gStrTextWert36 := gStrTextWert36 + v;
                      if gIntWert2413 = 1 then begin          {00594251..57 jne->3F9F}
                        if Trim(FPersonen.FieldByName('Stort').AsString) <> '' then begin {00594253..83 jbe->F4}
                          ErgaenzeOFBOrt(FPersonen.FieldByName('Stort').AsString, gStrTextWert36, v, DataModule2.LeseOFBOrt); {00594285..AC}
                          gStrTextWert39 := gStrTextWert39 + v;
                        end;
                      end
                    else
                      gStrTextWert36 := gStrTextWert36 + ' ' + FPersonen.FieldByName('Stort').AsString;
                    v := ZahlRechts6(eheIndex);                       {005942C3..DC}
                    gStrWert163.Add(FPersonen.FieldByName('Stort').AsString + '' + v); {005942F4..12}
                    end;                                        {0059434A jmp 0059439A}
                  end;
                    end;
                    end
                    else
                  if FPersonen.FieldByName('Vater').AsInteger = 0 then begin   {0059434C..60 jne->0059439A}
                    u := '';
                    u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {00594362..7D}
                    s50 := s50 + u + '*';                           {00594382..95 CatN [ebp-50] edx=3}
                  end;
                  FPersonen.Next;                        {0059439A..A4}
                  if FPersonen.Eof then Break;           {005943B3..BA jne->005943D7}
                end;
              end
            end
            else
            begin
              textPuffer := '';                                       {00591D42..1D45 LStrClr [ebp-4C]}
              DataModule2.Sortiere(FPersonen, soVater);           {00591D4A..1D59}
              FPersonen.First;                        {00591D5E..1D68}
              if epNummer > 0 then                                 {00591D6D..1D71 jle->0059309D}
              begin
                if DataModule2.Suche(FPersonen, [t1Num]) then
                begin
                  while FPersonen.FieldByName('Vater').AsInteger = t1Num do begin {00593082..897 je->00591DAB; jne->0059309D}
                    if FPersonen.FieldByName('Mutter').AsInteger = epNummer then begin {00591DB2..C0 je->Koerper; jne->00593012}
                    begin
                      Inc(n1C);                                 {00591DC6}
                      Inc(n20);                                 {00591DC9}
                      if n20 = 1 then                           {00591DCC..D0 jne->00591DEF}
                        gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + 'Kind(er): '; {00591DD2..EA CatN ebx edx=4}
                      if Form24.chkKindertabellarisch.Checked then       {00591DEF..E06 je->005921CB}
                      begin
                        gStrTextWert32 := ' ';                   {00591E0C..16}
                        if gIntWert2418 = 1 then              {00591E1B..22 jne->00591E9E}
                          if Trim(FPersonen.FieldByName('Namex').AsString) <> '' then {00591E24..4B jbe->00591E9E}
                            gStrTextWert32 := gStrTextWert32 + ' (' + Trim(FPersonen.FieldByName('Namex').AsString) + ') '; {00591E56..99 CatN 253643C edx=3}
                        gStrTextWert36 := gStrTextWert36 + #13#10 + ' - ' + IntToStr(n1C) + '. ' + {00591E9E..F05 CatN ebx edx=8}
                          FPersonen.FieldByName('Name').AsString + gStrTextWert32 + FPersonen.FieldByName('Vornamen').AsString;
                      end else
                      begin
                        gStrTextWert32 := ' ';                   {005921CB..D5}
                        if gIntWert2418 = 1 then              {005921DA..E1 jne->0059225D}
                          if Trim(FPersonen.FieldByName('Namex').AsString) <> '' then {005921E3..FB jbe->0059225D}
                            gStrTextWert32 := gStrTextWert32 + ' (' + Trim(FPersonen.FieldByName('Namex').AsString) + ') '; {00592215..58 CatN 253643C edx=3}
                        gStrTextWert36 := gStrTextWert36 + ' - ' + IntToStr(n1C) + '. ' + {0059225D..BF CatN ebx edx=7}
                          FPersonen.FieldByName('Name').AsString + gStrTextWert32 + FPersonen.FieldByName('Vornamen').AsString;
                      end;
                      if Trim(FPersonen.FieldByName('Name').AsString) <> '' then begin {00591F41 jbe->0059257D}
                        if gIntWert2417 = 1 then              {00591F47..4E jne->00591F8B}
                          gStrTextWert36 := gStrTextWert36 + ' [DS ' + IntToStr(FPersonen.FieldByName('Nummer').AsInteger) + ']'; {00591F50..86 CatN ebx edx=4}
                        v := ZahlRechts6(eheIndex);
                        gStrWert162.Add(OFBRegisterPerson(
                          FPersonen.FieldByName('Name').AsString, FPersonen.FieldByName('Vornamen').AsString,
                          FPersonen.FieldByName('Gebjahr').AsString, gIntWert2414 = 1,
                          gIntWert2415 = 1, True, eheIndex));
                      end;                                      {005922C6 / 005920ED jmp -> 0059257D}
                      { 0059257Dff [38]=0 + tblOFBArbeit-Marker/Scan/Restore + gesp. Haupt (M) }
                      eli := 0;                                {0059257F [ebp-38]}
                      ofbSortierung := DataModule2.AktuelleSortierung(FOFBArbeit);   {00592582..A3}
                      leseMarke := TBookmark(PChar(FOFBArbeit.Bookmark)); {005925AA..BF vtbl+150}
                      DataModule2.Sortiere(FOFBArbeit, soOFBPro);           {005925C2..D4}
                      FOFBArbeit.First;                        {005925D9..E6}
                      if gueltig then begin                    {005925EB je->skip 0059268B}
                        u := '';
                        u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {005925F8..10}
                        if DataModule2.Suche(FOFBArbeit, [u]) then begin {00592607..43 je->skip}
                          gStrTextWert36 := gStrTextWert36 + ' [' + IntToStr(FOFBArbeit.FieldByName('Nm').AsInteger) + ']'; {00592649..7F CatN edx=4}
                          eli := 1;                           {00592684 [ebp-38]}
                        end;
                        FOFBArbeit.First;                      {0059268B..98}
                        while not FOFBArbeit.Eof do begin    {tail 005926A4 je->0059278F; jmp 00592775}
                          u := '';
                          u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {005926C7..F6}
                          u := u + '*';
                          if Pos(u, FOFBArbeit.FieldByName('Eh').AsString) > 0 then begin {00592702 jle->0059274D}
                            gStrTextWert36 := gStrTextWert36 + ' [oo ' + IntToStr(FOFBArbeit.FieldByName('Nm').AsInteger) + ']'; {0059270B..41 CatN edx=4}
                            eli := 1;                          {00592746}
                          end;
                          FOFBArbeit.Next;                      {0059274D..5A}
                        end;
                      end;                                     {E-Bel 0059269D..AA}
                      DataModule2.Sortiere(FOFBArbeit, ofbSortierung);  {0059278F..A2}
                      FOFBArbeit.GotoBookmark(leseMarke);           {005927A7..B9 vtbl+1A0}
                      if eli = 0 then begin                    {005927BF..C3 jne->00593012}
                        if gIntWert2410 = 1 then              {005927C9..D0 jne->00592835}
                        begin
                          if Trim(FPersonen.FieldByName('Religion').AsString) <> '' then {005927D2..02 jbe->00592835}
                            gStrTextWert36 := gStrTextWert36 + ', ' + FPersonen.FieldByName('Religion').AsString; {00592804..30CatN ebx edx=3}
                        end;
                        if gIntWert245 = 1 then              {00592835..3C jne->005928A5}
                        begin
                          if Trim(FPersonen.FieldByName('Beruf').AsString) <> '' then {00592842..72 jbe->005928A5}
                            gStrTextWert36 := gStrTextWert36 + ', ' + FPersonen.FieldByName('Beruf').AsString; {00592874..A0 CatN ebx edx=3}
                        end;
                        if Trim(FPersonen.FieldByName('Hausname').AsString) <> '' then {005928A5..D5 jbe->00592908}
                          gStrTextWert36 := gStrTextWert36 + ', ' + FPersonen.FieldByName('Hausname').AsString; {005928D7..03 CatN ebx edx=3}
                        if (Trim(FPersonen.FieldByName('Gebjahr').AsString) <> '') or
                           (Trim(FPersonen.FieldByName('Gebort').AsString) <> '') then begin {00592908..38 je->00592970}
                          gStrTextWert36 := gStrTextWert36 + ' * ' + Trim(FPersonen.FieldByName('Gebtag').AsString) + '.' + Trim(FPersonen.FieldByName('Gebmonat').AsString) + '.' + Trim(FPersonen.FieldByName('Gebjahr').AsString); {00592970..C9 CatN ebp-800 edx=5}
                          OFBDatumNormalisieren(FPersonen.FieldByName('Gebtag').AsString + '.' + FPersonen.FieldByName('Gebmonat').AsString + '.' + FPersonen.FieldByName('Gebjahr').AsString, v); {005929EB..23}
                          gStrTextWert36 := gStrTextWert36 + v;
                          if gIntWert2413 = 1 then begin     {00592A0E..15 jne->00592A87}
                            if Trim(FPersonen.FieldByName('Gebort').AsString) <> '' then begin {00592A17..47 jbe->00592AB8}
                              ErgaenzeOFBOrt(FPersonen.FieldByName('Gebort').AsString, gStrTextWert36, v, DataModule2.LeseOFBOrt); {00592A49..62}
                              gStrTextWert39 := gStrTextWert39 + v;
                            end;
                          end
                        else
                          gStrTextWert36 := gStrTextWert36 + ' ' + FPersonen.FieldByName('Gebort').AsString; {00592A87..AF CatN ebx edx=3}
                          v := ZahlRechts6(eheIndex);                 {00592ABD..CD}
                          gStrWert163.Add(FPersonen.FieldByName('Gebort').AsString + '' + v); {00592AD6..E0}
                        end else begin                          {St-Tag r 00592B13}
                          if (Trim(FPersonen.FieldByName('Taufjahr').AsString) <> '') or
                             (Trim(FPersonen.FieldByName('Taufort').AsString) <> '') then begin {00592B13..75 ja->00592B7B nein->00592D19}
                            gStrTextWert36 := gStrTextWert36 + ' ~ ' + Trim(FPersonen.FieldByName('Tauftag').AsString) + '.' + Trim(FPersonen.FieldByName('Taufmonat').AsString) + '.' + Trim(FPersonen.FieldByName('Taufjahr').AsString); {00592B7B..C0 CatN ebp-800 edx=5}
                            OFBDatumNormalisieren(FPersonen.FieldByName('Tauftag').AsString + '.' + FPersonen.FieldByName('Taufmonat').AsString + '.' + FPersonen.FieldByName('Taufjahr').AsString, v); {00592BF6..0D}
                            gStrTextWert36 := gStrTextWert36 + v;
                            if gIntWert2413 = 1 then begin   {00592C19..20 jne->00592C92}
                              if Trim(FPersonen.FieldByName('Taufort').AsString) <> '' then begin {00592C22..52 jbe->00592CC3}
                                ErgaenzeOFBOrt(FPersonen.FieldByName('Taufort').AsString, gStrTextWert36, v, DataModule2.LeseOFBOrt); {00592C54..5D}
                                gStrTextWert39 := gStrTextWert39 + v;
                              end;
                            end
                          else
                            gStrTextWert36 := gStrTextWert36 + ' ' + FPersonen.FieldByName('Taufort').AsString; {00592C92..BA}
                            v := ZahlRechts6(eheIndex);                 {00592CC3..D4}
                            gStrWert163.Add(FPersonen.FieldByName('Taufort').AsString + '' + v); {00592CD6..08}
                          end;
                        end;
                        if gIntWert249 = 1 then                {00592D19..20 jne->00592D8A}
                        begin
                          if Trim(FPersonen.FieldByName('Taufpat').AsString) <> '' then {00592D22..52 jbe->00592D8A}
                            gStrTextWert36 := gStrTextWert36 + ' (TP: ' + FPersonen.FieldByName('Taufpat').AsString + ')'; {00592D54..05 CatN ebx edx=4}
                        end;
                        if (Trim(FPersonen.FieldByName('Stjahr').AsString) <> '') or
                           (Trim(FPersonen.FieldByName('Stort').AsString) <> '') then begin {00592D8A..FB ja->00592DEA nein->00592F90}
                          gStrTextWert36 := gStrTextWert36 + ' + ' + Trim(FPersonen.FieldByName('Sttag').AsString) + '.' + Trim(FPersonen.FieldByName('Stmonat').AsString) + '.' + Trim(FPersonen.FieldByName('Stjahr').AsString); {00592DEA..699 CatN ebp-894 edx=5}
                          OFBDatumNormalisieren(FPersonen.FieldByName('Sttag').AsString + '.' + FPersonen.FieldByName('Stmonat').AsString + '.' + FPersonen.FieldByName('Stjahr').AsString, v); {00592E6E..93}
                          gStrTextWert36 := gStrTextWert36 + v;
                          if gIntWert2413 = 1 then begin     {00592E9E..05}
                            if Trim(FPersonen.FieldByName('Stort').AsString) <> '' then begin {00592EAC..29 jbe->00592F3A}
                              ErgaenzeOFBOrt(FPersonen.FieldByName('Stort').AsString, gStrTextWert36, v, DataModule2.LeseOFBOrt); {00592ED1..EE}
                              gStrTextWert39 := gStrTextWert39 + v;
                            end;
                          end
                        else
                          gStrTextWert36 := gStrTextWert36 + ' ' + FPersonen.FieldByName('Stort').AsString; {00592F83..A4}
                          v := ZahlRechts6(eheIndex);                 {00592FB1..CB}
                          gStrWert163.Add(FPersonen.FieldByName('Stort').AsString + '' + v); {00592FBE..34}
                        end;
                        v := OFBPersonenfelder(FPersonen.FieldByName('Kommentar').AsString);
                        if v <> '' then
                          gStrTextWert36 := gStrTextWert36 + ' (' +
                            StringReplace(v, #13#10, '; ', [rfReplaceAll]) + ')';
                        if gIntWert246 = 1 then                {00592F98..A5 jne->00593012}
                        begin
                          if Trim(SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString)) <> '' then
                            gStrTextWert36 := gStrTextWert36 + ' (' +
                              SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString) + ')';
                        end;
                      end;                                     {end if eli=0 (M)}
                    end;                                         {end if Mutter=epNummer}
                    end;                                         {end if Mutter=epNummer inner}
                    if FPersonen.FieldByName('Mutter').AsInteger = 0 then begin {00593024 eax=test jne->00593060}
                      u := '';
                      u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {00593026..3D}
                      textPuffer := textPuffer + u + '*';                   {00593048..5M CatN [ebp-4C] edx=3}
                    end;
                    FPersonen.Next;                   {00593060..6F}
                    if FPersonen.Eof then Break;      {00593079 jne->0059309D}
                  end;
                end;
              end;
              if Trim(textPuffer) <> '' then                          {0059309D..B2 [ebp-8D8] Trim jbe->005930E6}
              begin
                ErzeugeOFBPersonenlinie(textPuffer, eheIndex, s);                           {005930C7..CFA}
                gStrTextWert36 := gStrTextWert36 + #13#10 + IEOFBMutterUnbekannt + s; {005930D4..01 CatN ebx edx=4}
              end;
              DataModule2.Sortiere(FPersonen, soStandard);              {005930E6..F2}
              FPersonen.First;                        {005930F7..01}
            end;
            end; {schließt if Copy=Epnum @3624}
            if Trim(s50) <> '' then                             {005943D7..43EC [ebp-50] Trim jbe->4420}
            begin
              ErzeugeOFBPersonenlinie(s50, eheIndex, s);                               {005943EE..4409 eax=Self edx=s50 ecx=esi=eheIndex}
              gStrTextWert36 := gStrTextWert36 + #13#10 +        {005943EE..441B CatN edx=4 ebx}
                IEOFBVaterUnbekannt + s;                     {00595634}
            end;
            s50 := '';                                           {00594420..4426 LStrClr [ebp-50]}
            DataModule2.Sortiere(FPersonen, soStandard);                  {00594428..4434 [5C] xor edx}
            FPersonen.First;                            {00594439..4444}
            DataModule2.Suche(FPersonen, [t1Num]);                 {00594448..446A [ebp-88] [5C]}
            FEhen4.Next;                            {0059446F..447C [140]}
            if FEhen4.Eof then Break;               {00594481..4495 [eax+0A1] jne->44C5}
          end;
          Inc(iEh);                                              {005944C5 [ebp-14]}
          Dec(i);                                                {005944C8 [ebp-64]}
        until i = 0;                                             {005944CB jne->005904B9}
      end;
    end;
    { 005944D1: Table14-Zeilen-Schreibblock - Chunk 7e.
      Zeile mit dem bisherigen gStrTextWert36 fuellen, je nach Geschlecht
      den 'vat'- bzw. 'mut'-Index waehlen, die Kind(er)-Ehen ohne Mutter
      bzw. Vater anhaengen, dann Post. Endet mit dem While-Bottom
      (tblOFBArbeit.Next -> 00594B75/4B8B -> 0058F4DD bzw. 00594BA5). }
    FAusgabeZeilen.FieldByName('Zeile').AsString := gStrTextWert36;         {005944D1..44E2 [1E8]+0B0 edx=[ebx]}
    DataModule2.Sortiere(FPersonen, soStandard);                         {005944E8..44F4 [5C] xor edx}
    FPersonen.First;                                   {005944F9..4503}
    DataModule2.Suche(FPersonen, [t1Num]);                        {00594508..452A [ebp-10] ohne Test}
    if Trim(FOFBArbeit.FieldByName('Eh').AsString) = '000000*' then            {0059452F..568 [914]+60 jne->00594B26}
    begin
      if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) = 'M' then begin {0059456E..5BD [548]}
        DataModule2.Sortiere(FPersonen, soVater);                  {005945A9..5B8 [595430]}
      end else
      if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) = 'W' then begin {005945BF..609}
        DataModule2.Sortiere(FPersonen, soMutter);                  {005945FA..609 [595424]}
      end;
      if DataModule2.IstSortiert(FPersonen, soVater) then begin        {0059460E..633 jne->0059489A}
        if DataModule2.Suche(FPersonen, [t1Num]) then             {00594639..662 je->0059489A}
        begin
          while FPersonen.FieldByName('Vater').AsInteger = t1Num do begin {0059487F je->0059466D}
            if FPersonen.FieldByName('Mutter').AsInteger = 0 then begin    {0059466D..681 jne->0059485D}
              eli := 0;                                          {00594687..689 [ebp-38]}
              ofbSortierung := DataModule2.AktuelleSortierung(FOFBArbeit);            {0059468C..6AF}
              leseMarke := TBookmark(PChar(FOFBArbeit.Bookmark));     {005946C1..C9 vtbl+150 -> [ebp-34]}
              DataModule2.Sortiere(FOFBArbeit, soOFBPro);                    {005946D9..DE [595418]}
              FOFBArbeit.First;                                 {005946E3..F0}
              u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {005946F5..70E [534]+58}
              if DataModule2.Suche(FOFBArbeit, [u]) then                   {00594712..744 je->0059474D}
                eli := 1;                                        {00594746}
              DataModule2.Sortiere(FOFBArbeit, ofbSortierung);            {0059474D..760}
              FOFBArbeit.GotoBookmark(leseMarke);                     {00594765..77D vtbl+1A0}
              if eli = 1 then                                    {0059477D..781 jne->0059485D}
              begin
                if Pos(IEOFBMutterUnbekannt, gStrTextWert36) = 0 then {00594787..795 jne->00594800}
                begin
                  u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {005947AF..7C7}
                  u := u + '*';                                  {005947CC..7D7 @LStrCat [5953B8]}
                  ErzeugeOFBPersonenlinie(u, eheIndex, s);                              {005947DC..7E7 eax=[ebp-4] Self}
                  gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + {00594797..7F9 CatN ebx edx=5}
                    IEOFBKinderMutterUnbekannt + s;    {005947A3 [595654]}
                end else
                begin
                  u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {0059480E..82B}
                  u := u + '*';                                  {0059482B..836}
                  ErzeugeOFBPersonenlinie(u, eheIndex, s);                              {0059483B..846}
                  gStrTextWert36 := gStrTextWert36 + ' - ' + s;    {00594800..858 CatN ebx edx=3 [5955D0]}
                end;
              end;
            end;
            FPersonen.Next;                             {0059485D..867}
            if FPersonen.Eof then Break;                {0059486C..87D jne->0059489A}
          end;
        end;
      end;
      if DataModule2.IstSortiert(FPersonen, soMutter) then begin        {0059489A..8BF jne->00594B26}
        if DataModule2.Suche(FPersonen, [t1Num]) then             {005948C5..8EE je->00594B26}
        begin
          while FPersonen.FieldByName('Mutter').AsInteger = t1Num do begin {00594B0B je->005948F9}
            if FPersonen.FieldByName('Vater').AsInteger = 0 then begin    {005948F9..90D jne->00594AE9}
              eli := 0;                                          {00594913..915 [ebp-38]}
              ofbSortierung := DataModule2.AktuelleSortierung(FOFBArbeit);            {00594918..93B}
              leseMarke := TBookmark(PChar(FOFBArbeit.Bookmark));     {00594940..955 vtbl+150 -> [ebp-34]}
              DataModule2.Sortiere(FOFBArbeit, soOFBPro);                    {00594958..96A}
              FOFBArbeit.First;                                 {0059496F..97C}
              u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {00594981..99E}
              if DataModule2.Suche(FOFBArbeit, [u]) then                   {0059499E..9D0 je->005949D9}
                eli := 1;                                        {005949D2}
              DataModule2.Sortiere(FOFBArbeit, ofbSortierung);            {005949D9..9EC}
              FOFBArbeit.GotoBookmark(leseMarke);                     {005949F1..A03 vtbl+1A0}
              if eli = 1 then                                    {00594A09..A0D jne->00594AE9}
              begin
                if Pos(IEOFBVaterUnbekannt, gStrTextWert36) = 0 then {00594A13..A21 jne->00594A8C}
                begin
                  u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {00594A23..A4A}
                  u := u + '*';                                  {00594A58..A63}
                  ErzeugeOFBPersonenlinie(u, eheIndex, s);                              {00594A68..A73}
                  gStrTextWert36 := gStrTextWert36 + #13#10 + #13#10 + {00594A23..A85 CatN ebx edx=5}
                    IEOFBKinderVaterUnbekannt + s;    {00594A2F [595680]}
                end else
                begin
                  u := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); {00594A9A..AB2}
                  u := u + '*';                                  {00594AB7..AC2}
                  ErzeugeOFBPersonenlinie(u, eheIndex, s);                              {00594AC7..AD2}
                  gStrTextWert36 := gStrTextWert36 + ' - ' + s;    {00594A8C..AE4 CatN ebx edx=3 [5955D0]}
                end;
              end;
            end;
            FPersonen.Next;                             {00594AE9..AF3}
            if FPersonen.Eof then Break;                {00594AF8..B09 jne->00594B26}
          end;
        end;
      end;
    end;
    FAusgabeZeilen.FieldByName('Zeile').AsString := gStrTextWert36;         {00594B26..B37 [1E8]+0B0 edx=[ebx]}
    FAusgabeZeilen.Post;                                    {00594B3D..B4C [0E0]+248}
    DataModule2.Sortiere(FPersonen, soStandard);                          {00594B52..B5E [5C] xor edx}
    FOFBArbeit.Next;                                            {00594B63..B70} {00594B75/4B8B = while-Bottom}
  end;
  { --- Chunk 8: Epilog (00594BA5..00595388) ---
    EnableControls + krg-FindKey + Cursor/Label19 +
    gStrTextWert39-'ort_'-Sortierung + Vorschau-Setup.
    Die SEH-Rahmen 00594D8E..4EBE (Table13-Schleife, Handler
    00594EB9 jmp @HandleAnyException + @DoneExcept) und der Prozedur-
    Epilog 005952BA..5388 (12x @LStrArrayClr + jmp @HandleFinally bei
    00595378) sind compilergeneriert und werden - wie beim ofb3-Zwilling
    (C3q, Zeile 2744ff) - nicht transkribiert. }
  FPersonen.EnableControls;                        {00594BA5..BAF [5C]}
  FEhen4.EnableControls;                       {00594BB4..BC1 [140]}
  FOFBArbeit.EnableControls;                               {00594BC6..BD3 [8B8]}
  DataModule2.Sortiere(FPersonen, soStandard);                       {00594BD8..BE4 [5C] xor edx}
  DataModule2.Suche(FPersonen, [krg]);                        {00594BE9..C0B [ebp-8] ohne Result-Test}
  Screen.Cursor := crDefault;                               {00594C10..C19 TScreen xor edx}
  Form1.BearbeitenFrame.lblWert19.Visible := False;                           {00594C1E..C2D [404]}
  DataModule2.ErgaenzeOFBOrtsverzeichnis(gStrTextWert39,
    IEOFBOrtsabkuerzungen, OFBOrtsregisterZeile);
  DataModule2.LeereTabelle(FOFBArbeit);                                 {00594EC3..ED0 [8B8]}
  gStrWert16 := '';                                      {00594EFD..F02 @LStrClr}
  if OFBUeberschrift(gStrWert16) then {00594F07..F1D je->005952BA}
  begin
    FAusgabeZeilen.Open;                               {005950A1..50AE [0E0]}
    BereiteOFBVorschauVor(DruckvorschauForm, FAusgabeZeilen,
      gStrWert16, '(OFB) ' + gStrWert16);
    DruckvorschauForm.Show;
  end;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm3.ImportiereGedcomZweistufig;
var
  Ablauf: TGedcomImportAblauf;
  Ergebnis: TGedcomImportErgebnis;
  Fehlerprotokoll: TGedcomProtokoll;
  procedure ProtokollAnzeigen(AProtokoll: TGedcomProtokoll; const AText: string);
  var Datei: string; Geoeffnet: Boolean;
  begin
    Screen.Cursor := crDefault;
    try
      Datei := AProtokoll.Speichern(dlgOeffnen.FileName);
    except
      on E: Exception do
      begin
        ShowMessage(AText + #13#10#13#10 +
          IEGedcomProtokollSpeicherfehler + E.Message);
        Exit;
      end;
    end;
    if Application.MessageBox(PChar(AText + #13#10#13#10 +
      IEGedcomProtokollPfad + Datei + #13#10 +
      IEGedcomProtokollOeffnen),
      IEGedcomProtokollTitel,
      MB_YESNO or MB_ICONINFORMATION or MB_DEFBUTTON2) = IDYES then
    begin
      if Assigned(GedcomProtokollOeffner) then
        Geoeffnet := GedcomProtokollOeffner(Datei)
      else
        Geoeffnet := ShellExecute(Application.Handle, 'open', PChar(Datei),
          nil, nil, SW_SHOWNORMAL) > 32;
      if not Geoeffnet then
        ShowMessage(IEGedcomProtokollOeffnenFehler + Datei);
    end;
  end;
begin
  BeginneProgrammarbeit;
  try
  dlgOeffnen.Filter := IEGedcomDateifilter;
  if not dlgOeffnen.Execute then Exit;
  Ablauf := TGedcomImportAblauf.Create;
  Ergebnis := nil;
  Screen.Cursor := crHourGlass;
  try
    try
      Ablauf.LadeDatei(dlgOeffnen.FileName);
      try
        Ergebnis := Ablauf.Importieren(False);
      except
        on E: EBDEZeichenverlust do
          if Application.MessageBox(PChar(E.Message + #13#10#13#10 +
            IEGedcomZeichenverlustFrage), IEGedcomImportTitel,
            MB_YESNO or MB_ICONWARNING or MB_DEFBUTTON2) = IDYES then
            Ergebnis := Ablauf.Importieren(True)
          else
            Exit;
      end;
      ProtokollAnzeigen(Ergebnis.Protokoll, Ergebnis.Meldung + #13#10 +
        Format(IEGedcomPruefhinweise,
          [Ergebnis.Protokoll.Eintraege.Count]));
    except
      on E: Exception do
      begin
        Fehlerprotokoll := TGedcomProtokoll.Create;
        try
          Fehlerprotokoll.Abbruch(E.ClassName + ': ' + E.Message);
          ProtokollAnzeigen(Fehlerprotokoll,
            IEGedcomAbgebrochen + E.ClassName + ': ' + E.Message +
            #13#10 + IEGedcomTeilimportPruefen);
        finally
          Fehlerprotokoll.Free;
        end;
      end;
    end;
  finally
    Ergebnis.Free;
    Ablauf.Free;
    Screen.Cursor := crDefault;
  end;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm3.gedein_5;
begin
  ImportiereGedcomZweistufig;
end;

procedure TForm3.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key =   $1B then
    Close;
end;

procedure TForm3.edtVornamenKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    SelectNext(nil, True, True);
    Key := #0;
  end;
end;

procedure TForm3.edtNameOderNummerKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    SelectNext(nil, True, True);
    Key := #0;
  end;
end;

procedure TForm3.showpreview;
var
  i: Integer;
begin
  { Preview hook of the reports: hands the page to the Form16 preview and
    shows the Form16. Called by the QuickReport OnPageAvailable of the
    reports. }
  i := gSeitenZahl;
  DruckvorschauForm.SetzeSeitenanzahl(i);
  DruckvorschauForm.panVorschau.Update;
  DruckvorschauForm.Show;
end;

procedure TForm3.FormCreate(Sender: TObject);
begin
  { Scales the form to the screen size (up to 800x600 or 400x300
    depending on the available resolution). }
  Scaled := True;
  if Screen.Height > 300 then
  begin
    Height := Height * Screen.Height div 300;
    Width := Width * Screen.Height div 300;
    Position := poScreenCenter;
  end;
  if Screen.Height < 300 then
  begin
    Height := Height * Screen.Height div 300;
    Width := Width * Screen.Height div 300;
    Position := poScreenCenter;
  end;
end;

procedure TForm3.edtVornamenExit(Sender: TObject);
begin
  btnSuchenClick(Sender);
end;

procedure TForm3.bbtSchonGefundenClick(Sender: TObject);
begin
  { The "Abbrechen" button: in the "Verwandte suchen" mode the original
    leaves the dialog result unchanged, otherwise it sets the cancel
    result. }
  if gModus <> 'Verw' then
    ModalResult := mrCancel;
end;

procedure TForm3.FormActivate(Sender: TObject);
begin
  SicherstellenDaten;
  edtNameOderNummer.Text := '';
  edtVornamen.Text := '';
  ActiveControl := edtNameOderNummer;
end;

procedure TForm3.btnSuchenClick(Sender: TObject);
var
  s, t: AnsiString;
  n: Integer;
begin
  { "OK": if a number was entered the person is searched in Table9
    (index ''), otherwise the GEDCOM name fields are combined lower-case
    and the closest match is searched in the index "geba". The form is
    closed in any case. }
  try
    n := StrToInt(edtNameOderNummer.Text);
    if n > 0 then
    begin
      DataModule2.SucheAuswahlNummer(n);
    end;
  except
    if Trim(edtNameOderNummer.Text) <> '' then
    begin
      s := TAuswahlViewModel.Namensteil(edtNameOderNummer.Text);
      t := TAuswahlViewModel.Namensteil(edtVornamen.Text);
      DataModule2.SucheAuswahlNamen('geba', s, t);
    end;
  end;
  Close;
end;

procedure TForm3.edtNameOderNummerExit(Sender: TObject);
var
  n: Integer;
begin
  { A person number has been entered: register it, close this
    dialog and reposition the people table (Table9) on that number. }
  try
    n := StrToInt(edtNameOderNummer.Text);
    if n > 0 then
    begin
      gIntWert14 := n;
      Close;
      DataModule2.SucheAuswahlNummer(StrToInt(edtNameOderNummer.Text));
    end;
  except
  end;
end;

procedure TForm3.edtVornamenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $1B then
    ModalResult := mrCancel;
end;

procedure TForm3.edtNameOderNummerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $1B then
    ModalResult := mrCancel;
end;

procedure TForm3.ZeigeAdressenFortschritt(ASatz: Integer);
begin
  Form1.BearbeitenFrame.lblWert18.Caption := IntToStr(ASatz);
  Form1.BearbeitenFrame.lblWert18.Refresh;
end;

procedure TForm3.adrschreib;
var
  f: TextFile;                {005B3B59 [ebp-1D8] Ausgabedatei (Text)}
  anzahlAdressen: Integer;                {005B3C8A [edi] geschriebene Adressen}
  Schreiber: TAdressenExportSchreiber;
begin
  BeginneProgrammarbeit;
  try
  { 005B3A3C: adrschreib - schreibt die als lebend markierten Personen
    (Table17Lebt='j') als Tab-getrennte Textdatei mit 9 Spalten; der Ort
    wird ueber Table13 nachgeschlagen. Quelle: Table17, Index 'namgeb',
    optional gefiltert auf gebjahr/taufjahr <= gJahresFilter.
    SEH-Rahmen/Prolog-Teardown (@LStrArrayClr 13/5/4/3, @HandleFinally) -
    nicht transkribiert. }

  {005B3A3C..5B3A4E Prolog: ecx=4A, je Iteration 2x push 0 -> 0x250 Bytes
   Lokalspeicher (tiefster Platz [ebp-250]), ebx := Self}
  {005B3A50..5B3A5E SEH-Rahmen fs:[0] -> Handler 005B40D6}
  Form1.dlgWert1.DefaultExt := 'txt';                            {005B3A5E..5B3A73 [3FC]+74}
  Form1.dlgWert1.Filter := IETextDateifilter;         {005B3A78..5B3A8D [3FC]+60}
  if not Form1.dlgWert1.Execute then                             {005B3A92..5B3AA6 vtbl+3C -> 5B408B}
    Exit;
  if Form1.dlgWert1.FileName = '' then                           {005B3AAC..5B3ACB GetFileName -> 5B408B}
    Exit;
  if Pos('.txt', Form1.dlgWert1.FileName) = 0 then               {005B3AD1..5B3AFB LStrPos}
    Form1.dlgWert1.FileName :=                                  {005B3AFD..5B3B30 [3FC]+78 LStrCat3}
      Form1.dlgWert1.FileName + '.txt';
  AssignFile(f, Form1.dlgWert1.FileName);                        {005B3B35..5B3B59 @Assign}
  Rewrite(f);                                                       {005B3B5E..5B3B64 @RewritText}
  if IOResult <> 0 then                                             {005B3B69..5B3B70 -> 5B408B}
    Exit;

  if gJahresFilter > 1 then                                         {005B3B76..5B3B7E jle -> 5B3C17}
  begin
    DataModule2.SetzeAdressenExportJahresfilter(gJahresFilter);
    Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;                                   {005B3C00..5B3C12 [7B4] SetColor 0FFFF}
  end;
  DataModule2.OeffneAdressenExportPersonen;
  Screen.Cursor := crHourGlass;                                     {005B3C40..5B3C4B 0FFF5 = -11}
  DataModule2.PositioniereAdressenExport;
  Form1.BearbeitenFrame.lblWert19.Caption := IEAdressenSchreiben;                    {005B3C62..5B3C74 [404] SetText}
  Form1.lab18ein;                                                   {005B3C79..5B3C80}
  Schreiber := TAdressenExportSchreiber.Create(f);
  try
    DataModule2.DurchlaufeAdressenExport(Schreiber.Schreibe,
      ZeigeAdressenFortschritt);
    anzahlAdressen := Schreiber.Anzahl;
  finally
    Schreiber.Free;
  end;
  CloseFile(f);                                                     {005B400C..5B4017 @Close+IOTest}
  Form1.BearbeitenFrame.lblWert18.Hide;                                               {005B401C..5B4029 [400]}
  Form1.BearbeitenFrame.lblWert19.Hide;                                               {005B402E..5B403B [404]}
  Screen.Cursor := crDefault;                                       {005B4040..5B4049 xor edx,edx}
  ShowMessage(IntToStr(anzahlAdressen) + IEAdressenGeschrieben +
    #13#10 + IEAdressenNurLebende);
  {005B408B..5B40E3 Epilog: SEH-Unload + 4x @LStrArrayClr (13/5/4/3) +
   ret - nicht transkribiert}
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm3.gedausv;
var
  Ereignis: TGedcomPersonEreignis;
  Person: TGedcomExportPerson;
  krg: Integer;
  u, st1, st3, st4: AnsiString;
  uLoc: AnsiString;         {C6: [ebp-18] Copy-Slot st1 / [ebp-978] Table38N-Extrakt}
  personNr, proz: Integer;
  uNr: Integer;
  notizIndex: Integer;        {Form1.Memo1-Lines-Loop-Index (Original [esi])}
  notizMerker: Integer;             {NOTES-Merker (erstr. '1 NOTE' / folg. '2 CONT')}
  familienIndex: Integer;            {FAMS/FAM/FAMC-Loop-Index (Original [esi])}
  childIdx: Integer;        {CHIL-Loop-Index, [ebp-0C] personNr-Slot-Reuse}
  Ausgabe: TGedcomStreamDatei;
  AltPersonen, AltVorfahren, AltQuellen, AltQuellenTitel: TDataSet;
  ExportGestartet: Boolean;
begin
  SicherstellenDaten;
  Ausgabe := nil;
  ExportGestartet := False;
  AltPersonen := nil;
  AltVorfahren := nil;
  AltQuellen := nil;
  AltQuellenTitel := nil;
  BeginneProgrammarbeit;
  try
  { 005B5224: GEDCOM-Export "v" (GEDCOM 5.5.1) - stellt alle Daten der
    geöffneten Datenbank als GED-Datei neu zusammen (Aufruf nach
    Reparatur/Export). Chunk C1: Quellenmonster-String
    gStrTextWert37 ('qu'-Indexlauf über Table24), Export-Datei öffnen
    (SaveDialog1, Rewrite), 0 HEAD-Block inkl. BOM/CHAR-Variante
    (Form27 RadioButtons), SOUR/DEST/GEDC/PLAC-Kopfzeilen,
    '1 DATE '-Zeile über sub_00582C24 (Datum der Übersetzung),
    '1 FILE '-Zeile und die @S0@ SUBM-Blöcke mit dem Inhalt der
    Form27-Edits (im Unicode-Zweig via AnsiToUtf8). C2: INDIVIDUAL-Record-
    Kopf; C3: SEX/OCCU/RELI/IDNO/SOUR/BIRT/CHR/_GODP/DEAT/CAUS/BURI/RESI/
    NOTES; C4: FAMS/FAMC-Loops, 0 @F-Records, CHIL; C5: Paar-Positionierung,
    MARR/DIV/(CIVIL/RELI)/not-marr. C6: PLAC-Ref-Export (@P _LOC-Records aus
    st1), SOUR-Section (@S-Records aus st3 ueber Table38 'tit', Konkordat
    245er-Blaetterung der Bemerkung), 0 TRLR/Closing (Recon-Stub), Freel +
    UI-Reset und Neupositionierung auf den Start-Personendatensatz. }
  krg := FPersonen.FieldByName('Nummer').AsInteger;                  {005B5274}
  Form26.Hide;                                               {005B5281}
  Form26.ModalResult := 2;                                   {005B528D}
  AltPersonen := FPersonen;
  AltVorfahren := FVorfahren;
  AltQuellen := FGedcomQuellen;
  AltQuellenTitel := FGedcomQuellenTitel;
  DataModule2.BeginneGedcomExport;
  ExportGestartet := True;
  FPersonen := DataModule2.GedcomExportPersonenDataSet;
  FVorfahren := DataModule2.GedcomExportVorfahrenDataSet;
  FGedcomQuellen := DataModule2.GedcomExportQuellenDataSet;
  FGedcomQuellenTitel := DataModule2.GedcomExportQuellenTitelDataSet;
  gStrTextWert37 := '';                                       {005B5299}
  st1 := '';                                                   {005B5252..5265 LStrClr [ebp-14/-1C/-28]}
  st3 := '';
  DataModule2.Sortiere(FGedcomQuellen, soQuelle);                     {005B52AB}
  gStrTextWert37 := DataModule2.LeseGedcomVorfahrenAuswahl;
  st4 := Form1.dlgWert1.FileName;                         {005B5323 GetFileName +3FC}
  Form1.dlgWert1.DefaultExt := 'ged';                       {005B534B..5350 +74 @LStrAsg}
  Form1.dlgWert1.Filter := IEGedcomDateifilter;  {005B5365..536A +60 @LStrAsg}
  Form1.dlgWert1.Options := [ofHideReadOnly];               {005B537C..5382 dword +5C := 2}
  Ausgabe := TGedcomStreamDatei.CreateDatei(st4);
  SchreibeGedcomFormKopf(Ausgabe);
  SchreibeGedcomFormAbsender(Ausgabe);
  Form27.Visible := False;                                   {005B5E39 TCustomForm.SetVisible(False)}
  Form1.BearbeitenFrame.ZeigeGedcomSchreibfortschritt('0 %'); {005B5E4D-005B5EB3}
  Form1.StarteGedcomExportFortschritt;
  gNumWert3 := FVorfahren.RecordCount;          {005B5EC2 vtbl+14C}
  DataModule2.Sortiere(FPersonen, soStandard);                        {005B5ED4 +5C SetIndexName('')}
  DataModule2.Sortiere(FVorfahren, soStandard);                       {005B5EE3 +1D0 SetIndexName('')}
  FVorfahren.First;                                 {005B5EF0}
  FGedcomQuellen.Open;                                  {005B5EFD +248}
  DataModule2.Sortiere(FGedcomQuellen, soQuelle);                     {005B5F0F +248 'qu'}
  personNr := 1;                                             {005B5F14 [ebp-0C]}
  gStrSortierListe3 := TStringList.Create;
  gStrSortierListe32 := TStringList.Create;
  DataModule2.ErstelleGedcomVorfahrenFamilien(gStrTextWert37,
    gStrSortierListe3, gStrSortierListe32, GedcomPersonGewaehlt,
    GedcomPaarNeu);                                                  {005B5F25}
  DataModule2.Sortiere(FVorfahren, soStandard);                       {005B5F34}
  FVorfahren.First;                                 {005B5F41; jmp in while-Bedingung 005B8B7D}
  while not FVorfahren.Eof do                       {005B8B7D Bedingung}
  begin
    if gNumWert3 > 0 then
      proz := Round(personNr / gNumWert3 * 100)
    else
      proz := 0;
    Form1.ZeigeGedcomExportFortschritt(IntToStr(proz) + ' %');
    notizMerker := 0;                                                  {005B5FA8 xor notizMerker notizMerker - NOTES-Merker}
    SchreibeGedcomPersonKennung(Ausgabe, personNr);
    uNr := FVorfahren.FieldByName('Nummer').AsInteger;
    DataModule2.PositionierePerson(uNr);
    Person := DataModule2.LeseGedcomExportPerson;
    SchreibeGedcomPersonFelder(Ausgabe, Person, gIntWert35 = 1, True);
    if Trim(Person.Quelle) <> '' then
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, Ausgabe,
        Person.Quelle, True, @st3);
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeGeburt);
    if SchreibeGedcomPersonEreigniskopf(Ausgabe, Ereignis) then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Ausgabe,
        Ereignis.Ort, st1, gIntWert35 = 1);
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, Ausgabe,
        Person.Geburtsquelle, False, @st3);
    end;
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeTaufe);
    if SchreibeGedcomPersonEreigniskopf(Ausgabe, Ereignis,
      Trim(Person.Taufpaten) <> '') then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Ausgabe,
        Ereignis.Ort, st1, gIntWert35 = 1);
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, Ausgabe,
        Person.Taufquelle, False, @st3);
    end;
    SchreibeGedcomTaufpaten(Ausgabe, Person, gIntWert35 = 1);
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeTod);
    if SchreibeGedcomPersonEreigniskopf(Ausgabe, Ereignis,
      Trim(Person.Todesursache) <> '') then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Ausgabe,
        Ereignis.Ort, st1, gIntWert35 = 1);
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, Ausgabe,
        Person.Sterbequelle, False, @st3);
    end;
    SchreibeGedcomTodesursache(Ausgabe, Person, gIntWert35 = 1);
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeBestattung);
    if SchreibeGedcomPersonEreigniskopf(Ausgabe, Ereignis) then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Ausgabe,
        Ereignis.Ort, st1, gIntWert35 = 1);
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, Ausgabe,
        Person.Bestattungsquelle, False, @st3);
    end;
    SchreibeGedcomWohnsitz(Ausgabe, Person, gIntWert35 = 1, True);
    SchreibeGedcomPersonZusatzNotizen(Ausgabe, Person, notizMerker,
      gIntWert35 = 1, True);
    if not Form27.chkTexteausschlie223en.Checked then
      if DataModule2.HatGedcomPersonKommentar then
    begin
      Form1.BearbeitenFrame.memKommentar.Clear;
      DataModule2.LeseGedcomPersonKommentar(
        Form1.BearbeitenFrame.memKommentar.Lines);
      SchreibeGedcomKommentar(Ausgabe, Form1.BearbeitenFrame.memKommentar.Lines,
        notizMerker, notizIndex, gIntWert35 = 1, True);
    end;
    if (gStrSortierListe3.Count > 0) or (gStrSortierListe32.Count > 0) then
      SchreibeGedcomVorfahrenFamilienverweise(Ausgabe, gStrSortierListe3,
        gStrSortierListe32, DataModule2.LeseGedcomVorfahrenLaufnummer);
    personNr := personNr + 1;                                     {005B8B3A inc [ebp-0C]}
    FVorfahren.Next;                                     {005B8B67}
  end;                                                            {while not Table24.Eof - Kopf 005B8B7D/8B8C}
  {Familien-Export: 'lfn'-Index, HUSB/WIFE/CHIL pro Paar-Eintrag}
  DataModule2.Sortiere(FVorfahren, soLFN);                         {005B8B9F}
  FVorfahren.First;                                      {005B8BAC}
  notizIndex := gStrSortierListe3.Count;                                {005B8BB1 [ebp-30]}
  for familienIndex := 0 to notizIndex - 1 do                                {005B8BC4..005BA0DA}
  begin
    SchreibeGedcomVorfahrenFamilienkopf(Ausgabe,
      gStrSortierListe3[familienIndex]);
    {--- C5 (005B8EF9..005BA1B8): Paar-Positionierung, MARR-RELI, MARR-CIVIL, DIV, not-marr ---}
    u := Copy(gStrSortierListe3[familienIndex], 1, 6);                     {005B8EF9..8F32}
    u := Copy(gStrSortierListe3[familienIndex], 7, 6);                     {005B8F3D..8F76}
    if (u <> '000000') and (Copy(gStrSortierListe3[familienIndex], 1, 6) <> '000000') then  {005B8F32..8F7B beide je-Endstuecke}
    begin
      DataModule2.PositioniereGedcomVorfahrenEhe(
        gStrSortierListe3[familienIndex], notizIndex);
      SchreibeGedcomVorfahrenEhe(DataModule2, Ausgabe,
        DataModule2.LeseGedcomExportEhe, gStrSortierListe3[familienIndex],
        st1, st3, gIntWert35 = 1);
    end;                                                       {Pa-Eintrag - Ende (FAM-Loop-Body)}
    {--- C6 (005BA1B8..005BBCC5): PLAC-Ref-Export (@P... _LOC-Records aus
      st1), SOUR-Section (@S-Records aus st3 ueber Table38, Index 'tit'),
      0 TRLR, CloseFile, Freel der SListen und UI-Reset ---}
    {PLAC-Block: @P-Records ueber die st1-Sammel-StringList}
    if Trim(st1) <> '' then                                    {005BA1B8..BA1CD}
    begin
      notizIndex := Round(Length(st1) / 7);                      {005BA1D3..BA1F4 [ebp-30]}
      if notizIndex > 0 then                                     {005BA1F4 jle -> 005BA87F}
      begin
        childIdx := 1;                                         {005BA1FD [ebp-0C]}
        repeat                                                 {005BA204..BA879}
          uLoc := Copy(st1, childIdx * 7 - 6, 6);              {005BA208..BA21C LStrCopy}
          DataModule2.PositioniereGedcomEreignisOrt(StrToInt(uLoc)); {005BA26E..BA282 SetRecNo}
          SchreibeGedcomOrt(Ausgabe, StrToInt(uLoc),
            DataModule2.LeseGedcomExportOrt, gIntWert35 = 1, True);
          Inc(childIdx);                                     {005BA873 [ebp-0C]}
          Dec(notizIndex);                                     {005BA876 [ebp-30]}
        until notizIndex = 0;                                  {005BA879 jne -> 005BA204}
      end;
    end;
    {SOUR-Section (005BA87F..005BB3F5): Table38 (Index 'tit'), je Quelle ein
    0 @S-Record mit Titel/Abk/Ereignis/Zeitraum/Standort/Publ/Bestand/Bem/Med}
    FGedcomQuellenTitel.Open;                                {005BA87F..BA88C}
    DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);                  {005BA894..BA89E vtbl+360}
    FGedcomQuellenTitel.First;                               {005BA89E..BA8AB}
    notizIndex := FGedcomQuellenTitel.RecordCount;             {005BA8AB..BA8BD vtbl+14C [ebp-30]}
    while notizIndex > 0 do                                    {005BA8BD jle -> 005BB3F5}
    begin
      uLoc := Zahl6(FGedcomQuellenTitel.FieldByName('N').AsInteger);    {005BA8C8..BA8DD vtbl+150 + 00576EB0}
      uLoc := uLoc + '*';                                    {005BA8DD..BA8E8 LStrCat [ebp-978]}
      if Pos(uLoc, st3) > 0 then                             {005BA8ED..BA8FD LStrPos - jle -> 005BB3C2 (Next)}
      begin
        SchreibeGedcomQuelle(Ausgabe, DataModule2.LeseGedcomExportQuelle,
          gIntWert35 = 1, True);
      end;
      FGedcomQuellenTitel.Next;                              {005BB3CA}
      if FGedcomQuellenTitel.Eof then                        {005BB3D7..BB3F5}
        break;                                               {005BB3DE jne -> 005BB3F5 - Eof-Rechtsende}
    end;
    {Abschluss (005BB3F5..005BB4A3): UI-Reset, 0 TRLR, CloseFile, Freel, anzeigen}
    st3 := '';                                               {005BB3F5..BB3FD LStrClr [ebp-28]}
    Form1.BearbeitenFrame.lblWert18.Hide;                                      {005BB402..BB40A Form1+400}
    Form1.BearbeitenFrame.lblWert19.Hide;                                      {005BB416..BB41C Form1+404}
    Ausgabe.SchreibeZeile('0 TRLR');                        {005BB421..BB43A}
    Ausgabe.Schliesse;                                {005BB43A..BB444}
    gStrSortierListe3.Free;                                      {005BB444..BB44E}
    gStrSortierListe32.Free;                                      {005BB44E..BB458}
    Form1.Refresh;                                           {005BB45D..BB464}
    DataModule2.Sortiere(AltPersonen, soStandard);                      {005BB469..BB475 [5C]}
    u := IntToStr(krg);                                      {005BB475..BB492 [ebp-168] VarType 0B}
    DataModule2.Suche(AltPersonen, [krg]);                       {005BB485..BB497 [5C]}
    Form1.anzeigen;                                          {005BB49E TForm1.anzeigen}
  end;
  finally
    if ExportGestartet then
    begin
      FPersonen := AltPersonen;
      FVorfahren := AltVorfahren;
      FGedcomQuellen := AltQuellen;
      FGedcomQuellenTitel := AltQuellenTitel;
      DataModule2.BeendeGedcomExport;
    end;
    FreeAndNil(Ausgabe);
    BeendeProgrammarbeit;
  end;
end;

procedure TForm3.ZeigeImportFortschritt(AZaehler, AMaxNummer: Integer);
begin
  Form1.BearbeitenFrame.SetzeFortschrittswert(
    IntToStr(Round(AZaehler / AMaxNummer * 100)) + ' %');
end;

procedure TForm3.osbein;
var
  maxNummer: Integer;
begin
  SicherstellenDaten;
  { Imports the OSB file kibu.dbf (directory taken from OpenDialog1.FileName,
    file name is stripped by 8 characters) into Table1; up to 4 marriages go
    into Table5. New record numbers are offset by gIntWert119 (the last
    existing Table1.Nummer), afterwards gIntWert120 is refreshed.
    Label18 shows the progress in %, Label19 the text "OSB lesen". }
  DataModule2.OeffneAltImportQuellen;
  gIntWert33 := 1;                                          //005B22F8
  DataModule2.ErmittleAltImportOffset(gIntWert119);
  Form1.Refresh;                                               //005B2352
  maxNummer := DataModule2.OeffneOSBImportQuelle(Form1.dlgWert12.FileName);
  Form1.BearbeitenFrame.ZeigeOSBLeseFortschritt;                   //005B243E..24A6
  KopiereOSBImport(FImportQuelle, FPersonen,
    FEhen, Form1.BearbeitenFrame.memKommentar.Lines,
    gIntWert119, maxNummer, ZeigeImportFortschritt);
  FImportQuelle.Close;                                  //005B366B
  Form1.listen_akt;                                           //005B367D
  Form1.BearbeitenFrame.lblWert18.Hide;                                         //005B3689
  Form1.BearbeitenFrame.lblWert19.Hide;                                         //005B369B
  DataModule2.PositioniereNachAltImport(gIntWert120);
  { Epilogue: the outer SEH frame is unwound and the string temporaries are
    released - compiler generated, not transcribed:
      @LStrArrayClr 0x54 slots from [ebp-16C], 3 slots from [ebp-1C],
      @LStrClr [ebp-10] }                                     //005B36E5..3717
end;

procedure TForm3.ZeigeAhnenDOSKommentar(const AText: AnsiString);
begin
  ShowMessage(AText);
end;

procedure TForm3.ahndosein;
var
  maxNummer: Integer;
  local: TDataSet;
begin
  SicherstellenDaten;
  { Imports the AHNEN-DOS export ahnen.dbf (directory taken from
    OpenDialog1.FileName, file name stripped by 9 characters). The records
    are first copied into a locally created Paradox table 'ahntab'
    (TableType ttParadox, 43 field defs, primary index on 'n', working
    index 'ein'), afterwards every record is transferred to Table1; up to
    3 marriages, read from positions 13/18/23 of the 'code' key, go into
    Table5 ('00000' = no marriage). 19 string copies use the original
    DOS-to-ANSI conversion, the record numbers are offset by gIntWert119 (the last
    existing Table1.Nummer), afterwards gIntWert120 is refreshed.
    Label18 shows the progress in %, Label19 the text "AHNEN DOS lesen".
    SEH-Rahmen/Prolog-Teardown (@LStrArrayClr 0x64/0x35/3, @LStrClr,
    @HandleFinally) - nicht transkribiert. }
  DataModule2.OeffneAltImportQuellen;
  gIntWert33 := 1;                                          //005AFBFA
  { 005AFC04..5AFF3B: Hilfstabelle 'ahntab' im Datenmodul anlegen lassen
    (dortige TTable.Create mit 43 FieldDefs). }
  local := DataModule2.ErstelleAhnenDOSHilfstabelle(gDatenPfad); //005AFC04..13
  DataModule2.OeffneAhnenDOSImportQuelle(Form1.dlgWert12.FileName);
  { 005B0047..5B0B6F: 42 Felder je Datensatz von Table23 in die
    Hilfstabelle, davon 19 mit DOS-zu-ANSI-Umwandlung. }
  KopiereAhnenDOSQuelle(FImportQuelle, local);
  DataModule2.ErmittleAltImportOffset(gIntWert119);
  local.First;                                                 //005B0BD9..DC
  maxNummer := local.RecordCount;                                 //005B0BE1..EC
  Form1.BearbeitenFrame.SetzeAhnenDOSStartanzeige;              //005B0BF4..C41
  Form1.lab18ein;                                              //005B0C46..4D
  { 005B0C57..5B1D70: Schleife ueber die Hilfstabelle - eine Person nach
    Table1, Indizes aus Geb- oder Taufdatum, Kommentar aus dem Memo-
    Feld und den Orten sonstiges/quelle, danach bis zu 3 Ehen nach
    Table5. }
  KopiereAhnenDOSImport(local, FPersonen,
    FEhen, Form1.BearbeitenFrame.memKommentar.Lines,
    gIntWert119, maxNummer, ZeigeImportFortschritt, ZeigeAhnenDOSKommentar);
  DataModule2.SchliesseAhnenDOSHilfstabelle;                   //005B1D76..D81
  Form1.listen_akt;                                            //005B1D86..D8D
  Form1.BearbeitenFrame.lblWert18.Hide;                                          //005B1D92..D9F
  Form1.BearbeitenFrame.lblWert19.Hide;                                          //005B1DA4..DB1
  DataModule2.PositioniereNachAltImport(gIntWert120);
  { Epilogue: the outer SEH frame is unwound and the string temporaries are
    released - compiler generated, not transcribed:
      @LStrArrayClr 0x64 slots from [ebp-288], 0x35 slots from [ebp-0F8],
      3 slots from [ebp-24], @LStrClr [ebp-14] }               //005B1DEE..E30
end;

procedure ZeigeRegisterVorschau(const ATitel, ABezug: string);
var
  Zeilen: TStringList;
  AlterModus: string;
begin
  if (DruckvorschauForm = nil) or DruckvorschauForm.Visible then
    raise Exception.Create(IERegisterVorschauGeoeffnet);
  Zeilen := TStringList.Create;
  try
    DataModule2.LeseRegisterVorschauZeilen(Zeilen);
    DruckvorschauForm.SetzeVorschaustandard;
    DruckvorschauForm.BereiteListenVorschauVor(ATitel, Zeilen, ABezug, 2, True);
    ZeigeInterneBerichtOptionen(DruckvorschauForm, nil);
    AlterModus := gModus;
    gModus := 'Register';
    try
      DruckvorschauForm.ShowModal;
    finally
      gModus := AlterModus;
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure TForm3.NList;
begin
  BeginneProgrammarbeit;
  try
  { Builds the print report "Namens-Register" (Form15): the surname list in
    gStrWert162 (entries "surname<sep>forenames", separated by the
    character #15) is condensed into Table22 (No = surname, Zus = the list
    of forenames, combined with ", " when the surname is the same) and
    printed in two columns. }
  Screen.Cursor := crHourGlass;
  if gModus = 'Vorf' then
    gStrWert16 := IEVorfahrenVon;
  if gModus = 'Nach' then
    gStrWert16 := IENachfahrenVon;
  BereiteRegisterVor(DataModule2, gStrWert162, True);
  if gSortierteNamen = gStrWert162 then
    gSortierteNamen := nil;
  FreeAndNil(gStrWert162);
  DruckvorschauForm.ZeigeListenschriftUndWerkzeuge;
  Screen.Cursor := crDefault;
  ZeigeRegisterVorschau(IENamensregisterTitel, gStrWert16);
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm3.OList;
begin
  BeginneProgrammarbeit;
  try
  { Builds the print report "Orts-Register" (Form15): identical layout to
    NList, but the place list in gStrWert163 (entries
    " Place<sep>additions") is condensed into Table22 and printed with
    2 columns. //00595FB4 }
  Screen.Cursor := crHourGlass;
  if gModus = 'Vorf' then
    gStrWert16 := IEVorfahrenVon;
  if gModus = 'Nach' then
    gStrWert16 := IENachfahrenVon;
  BereiteRegisterVor(DataModule2, gStrWert163, False);
  if gSortierteKekZeilen = gStrWert163 then
    gSortierteKekZeilen := nil;
  FreeAndNil(gStrWert163);
  DruckvorschauForm.ZeigeListenschriftUndWerkzeuge;
  Screen.Cursor := crDefault;
  ZeigeRegisterVorschau(IEOrtsregisterTitel, gStrWert16);
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm3.ZeigeGedcomVorbereitungFortschritt(ANummer: Integer);
begin
  Form1.ZeigeGedcomExportFortschritt(IntToStr(ANummer));
end;

procedure TForm3.ZeigeGedcomPaarFortschritt(ANummer, AGesamt: Integer);
begin
  if AGesamt > 0 then
    Form1.ZeigeGedcomExportFortschritt(
      IntToStr(Round(ANummer / AGesamt * 100 / 2)) + ' %');
end;

procedure TForm3.gedaus;
var
  Ereignis: TGedcomPersonEreignis;
  Person: TGedcomExportPerson;
  Paar: TGedcomExportPaar;
  f: TGedcomStreamDatei;        {005A7C5B [ebp-20C] Export-Stream (lokal)}
  fname: AnsiString;            {005A7D73 [ebp-210] SaveDialog1.FileName}
  dead2: AnsiString;            {005A8E0B [ebp-24] toter String (einziges Vorkommen := '')}
  dead3: AnsiString;            {005A8E4C [ebp-34] toter String (einziges Vorkommen := '')}
  FamilienverweisSchreiber: TGedcomFamilienverweisSchreiber;
  zeile: AnsiString;                {005A7FFE [ebp-214] '1 DATE '-Zeile}
  anzahl: Integer;                 {005A891C [ebp-10] Table1.RecordCount}
  nummerRettung: Integer;                 {005A892C [ebp-20] Start-Record (Table1Nummer)}
  personenZaehler: Integer;                  {005A8E04 [ebp-8] Person-Zaehler (Start 1)}
  locList: AnsiString;          {005A8E44 [ebp-30] '*'-Liste der _LOC-Nummern}
  notizMerker: Integer;               {005A8EE0 [ebp-14] Merker pro Person (Start 0; gedausv haelt ihn in edi)}
  AltPersonen, AltPaare, AltOrte, AltQuellenTitel: TDataSet;
  ExportGestartet: Boolean;
  gesamtPersonen: Integer;
  ortNummer: Integer;
begin
  SicherstellenDaten;
  f := nil;
  ExportGestartet := False;
  AltPersonen := nil;
  AltPaare := nil;
  AltOrte := nil;
  AltQuellenTitel := nil;
  BeginneProgrammarbeit;
  try
  { 005A7C40: gedaus - GEDCOM-Export (5.5.1) in die ueber SaveDialog1
    gewaehlte Datei. Zuerst wertet die Form26-Radiogruppe die Sortierung aus
    (Table24/Index 'dsn', Table1 ohne Index), dann folgen der
    SaveDialog-Dialog-Setup (DefaultExt/Filter/Options) mit Rewrite(f), der
    HEAD-/CHAR-Block (Form27-Radios steuern gIntWert36/6650), die
    Kopfzeilen SOUR/VERS/DEST/DATE/FILE/SUBM/GEDC/PLAC/LANG und der
    SUBM-Adressblock aus den Form27-Edits (UTF-8-Zweig via AnsiToUtf8).
    Danach UI-Status, Vorbereitung ("andere Beziehung"-Vorlauf ueber
    Table10, optionaler Jahresfilter) und der Personenschleifen-Lauf.
    SEH-Rahmen/Prolog-Teardown (@LStrArrayClr/@LStrClr ab 005AE7B3) - nicht
    transkribiert. }

  //005A7C6F..C79 DataModule2.Table1Nummer.AsInteger - Ergebnis ungenutzt
  Form1.Invalidate;                                  //005A7C7C..C85 TControl.Invalidate vtbl+7C
  if Form26.radVorfahren.Checked then                //005A7C88..C9F Checked vtbl+0C4
    DataModule2.Sortiere(FVorfahren, soDatensatz);
  if Form26.radAllePersonen.Checked then                //005A7CE8..CFF
    DataModule2.Sortiere(FPersonen, soStandard);
  Form26.Hide;                                       //005A7D1C..D23 TCustomForm.Hide
  Form26.ModalResult := 2;                           //005A7D28..D2F [24C] FModalResult
  Form1.Refresh;                                     //005A7D39..D40 TControl.Refresh
  anzahl := FPersonen.RecordCount;                //005A891C..8929 vtbl+14C [ebp-10]
  gesamtPersonen := anzahl;
  nummerRettung := FPersonen.FieldByName('Nummer').AsInteger;            //005A892C..8939 vtbl+58 [ebp-20]
  AltPersonen := FPersonen;
  AltPaare := FPaare;
  AltOrte := FOrte;
  AltQuellenTitel := FGedcomQuellenTitel;
  DataModule2.BeginneGedcomExport;
  ExportGestartet := True;
  FPersonen := DataModule2.GedcomExportPersonenDataSet;
  FPaare := DataModule2.GedcomExportPaareDataSet;
  FOrte := DataModule2.GedcomExportOrteDataSet;
  FGedcomQuellenTitel := DataModule2.GedcomExportQuellenTitelDataSet;
  fname := Form1.dlgWert1.FileName;               //005A7D73..D86 GetFileName +3FC
  Form1.dlgWert1.DefaultExt := 'ged';             //005A7D98..DAD [74]
  Form1.dlgWert1.Filter := IEGedcomDateifilter; //005A7DB2..DC7 [60]
  Form1.dlgWert1.Options := [ofHideReadOnly];     //005A7DCC..DDF [5C] := 2
  f := TGedcomStreamDatei.CreateDatei(fname);
  SchreibeGedcomFormKopf(f);
  SchreibeGedcomFormAbsender(f);
  Form27.Visible := False;                                 //005A8894..889D SetVisible(0)
  Form1.BearbeitenFrame.ZeigeGedcomSchreibfortschritt(' '); //005A88A2-005A8917
  Form1.StarteGedcomExportFortschritt;
  DataModule2.BereiteGedcomElternBeziehungenVor(ZeigeGedcomVorbereitungFortschritt);
  DataModule2.Sortiere(FPersonen, soStandard);                   //005A8C86..8C8D
  FPersonen.First;                             //005A8C92
  if gJahresFilter > 1 then                             //005A8C9C..CA4 jle->8D9F
  begin
    { Jahresfilter: nur Personen bis zum eingestellten Jahr }
    DataModule2.SetzeGedcomExportJahresfilter(gJahresFilter);
    Form1.BearbeitenFrame.dbtNummer.Color := clYellow;                    //005A8D88..8D9A $0000FFFF
  end;
  DataModule2.Suche(FPersonen, [nummerRettung]);                    //005A8D9F..8DBC [ebp-20]
  Form1.BearbeitenFrame.lblWert18.Caption := ' ';                         //005A8DC1..8DD3 SetText
  Form1.BearbeitenFrame.lblWert18.Update;                                 //005A8DD8..8DE7 vtbl+88
  Form1.BearbeitenFrame.lblWert18.Caption := '0 %';                       //005A8DED..8DFF
  personenZaehler := 1;                                              //005A8E04 [ebp-8]
  dead2 := '';                                          //005A8E0B [ebp-24] toter String
  DataModule2.ErstelleGedcomPaare(gStrTextWert38, ZeigeGedcomPaarFortschritt);
  FOrte.Open;                             //005A8E1B [0CC]
  DataModule2.Sortiere(FOrte, soOrt);              //005A8E28
  FPersonen.First;                             //005A8E3A
  locList := '';                                        //005A8E44 [ebp-30]
  dead3 := '';                                          //005A8E4C [ebp-34] toter String
  FGedcomQuellenTitel.Open;                             //005A8E54 [530]
  DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);               //005A8E61
  { 005A8E73: Sprung zur Schleifenbedingung am Blockende (005ABEEC) -
    Personenschleife ueber Table1 (Kopf = Fortschrittsanzeige). }
  while not FPersonen.Eof do                   //005A8E73 jmp->ABEEC
  begin
    if gesamtPersonen > 0 then
      zeile := IntToStr(Round(personenZaehler / gesamtPersonen * 100 / 2) + 50) + ' %'
    else
      zeile := '50 %';
    Form1.ZeigeGedcomExportFortschritt(zeile);
    notizMerker := 0;                                          //005A8EDE..8EE0 [ebp-14]
    Person := DataModule2.LeseGedcomExportPerson;
    SchreibeGedcomPersonKennung(f, Person.Nummer);
    SchreibeGedcomPersonFelder(f, Person, gIntWert35 = 1, False);
    if Trim(Person.Quelle) <> '' then
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, f,
        Person.Quelle, True, nil);
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeGeburt);
    if SchreibeGedcomPersonEreigniskopf(f, Ereignis) then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, f, Ereignis.Ort,
        locList, gIntWert35 = 1);
      if Trim(Person.Geburtsquelle) <> '' then
        SchreibeGefundenenGedcomQuellenverweis(DataModule2, f,
          Person.Geburtsquelle, False, nil);
    end;
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeTaufe);
    if SchreibeGedcomPersonEreigniskopf(f, Ereignis,
      Trim(Person.Taufpaten) <> '') then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, f, Ereignis.Ort,
        locList, gIntWert35 = 1);
      if Trim(Person.Taufquelle) <> '' then
        SchreibeGefundenenGedcomQuellenverweis(DataModule2, f,
          Person.Taufquelle, False, nil);
    end;
    SchreibeGedcomTaufpaten(f, Person, gIntWert35 = 1);
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeTod);
    if SchreibeGedcomPersonEreigniskopf(f, Ereignis,
      Trim(Person.Todesursache) <> '') then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, f, Ereignis.Ort,
        locList, gIntWert35 = 1);
      if Trim(Person.Sterbequelle) <> '' then
        SchreibeGefundenenGedcomQuellenverweis(DataModule2, f,
          Person.Sterbequelle, False, nil);
      SchreibeGedcomTodesursache(f, Person, gIntWert35 = 1);
    end;                                                    // DEAT-Ende vor A510
    Ereignis := DataModule2.LeseGedcomPersonEreignis(gpeBestattung);
    if SchreibeGedcomPersonEreigniskopf(f, Ereignis) then
    begin
      SchreibeGedcomEreignisOrtMitVerweis(DataModule2, f, Ereignis.Ort,
        locList, gIntWert35 = 1);
    end;                                                    // BURI-Ende vor A891
    if Trim(Person.Bestattungsquelle) <> '' then
      SchreibeGefundenenGedcomQuellenverweis(DataModule2, f,
        Person.Bestattungsquelle, False, nil);
    SchreibeGedcomWohnsitz(f, Person, gIntWert35 = 1, False);
    SchreibeGedcomPersonZusatzNotizen(f, Person, notizMerker,
      gIntWert35 = 1, False);
    if not Form27.chkTexteausschlie223en.Checked then
      if DataModule2.HatGedcomPersonKommentar then
    begin
      Form1.BearbeitenFrame.memKommentar.Clear;
      anzahl := 1;
      DataModule2.LeseGedcomPersonKommentar(
        Form1.BearbeitenFrame.memKommentar.Lines);
      SchreibeGedcomKommentar(f, Form1.BearbeitenFrame.memKommentar.Lines,
        notizMerker, anzahl, gIntWert35 = 1, False);
    end;
    FamilienverweisSchreiber := TGedcomFamilienverweisSchreiber.Create(f);
    try
      DataModule2.DurchlaufeGedcomFamilienverweise(FamilienverweisSchreiber.Schreibe);
    finally
      FamilienverweisSchreiber.Free;
    end;
    personenZaehler := personenZaehler + 1;                               {005ABDBC inc [ebp-8]: personenZaehler-Slot-
                                                    Wiederverwendung als Schleifenzaehler}
    {ADOPT-Pruefung: gStrTextWert38 (Asterisk-Liste der Adoptiv-Familien)}
    if Trim(gStrTextWert38) <> '' then                       //005ABDBF..BDD6 jbe->ABED4
    begin
      zeile := Zahl6(FPersonen.FieldByName('Nummer').AsInteger); //005ABDDC..BDEF zeile = eigene 6er-Nr
      if Pos(zeile + '*', gStrTextWert38) > 0 then             //005ABE04..BE17 jle->ABED4
      begin
        f.SchreibeZeile('1 ADOP');                             //005ABE1D..E2E
        f.SchreibeZeile('2 FAMC @F' +                            //005ABE33..ECF (Push Lit, CatN3)
          IntToStr(StrToInt(Copy(gStrTextWert38,
            Pos(zeile + '*', gStrTextWert38) + 7, 6))) + '@');
      end;
    end;
    {005ABED4: Tabellenende - Eof-Test der offenen Personenschleife;
      der je->8E78Zulauf zum while-Kopf (005A8E73) bleibt offen}
    FPersonen.Next;                              //005ABED4..BEEA jne->BEFE (Eof-Exit)
  end;                                                     // Schleifen-Ende: Kopf 005A8E73 jmp->BEEC; Weiter //005ABEEC..BEF8 je->8E78 (Body 005A8E78)
  DataModule2.Sortiere(FPaare, soStandard);                     //005ABEFE..BF08 (Eof-Weg NACH der Schleife)
  FPaare.First;                               //005ABF0D..BF1A jmp->D2C3 (Chunk8); Folgeblock 005ABF1F //005ABF8C je->BFEE
  while not FPaare.Eof do                   //005AD2C3..D2D2 je->BF1F (Kopf-Test, First-Entry)
  begin
    Paar := DataModule2.LeseGedcomExportPaar;
    SchreibeGedcomPaarFamilienkopf(f, Paar);
    SchreibeGedcomPaarEreignisse(DataModule2, f, Paar, locList, gIntWert35 = 1);
    FPaare.Next;                             //005AD2A5..D2AD
    if FPaare.Eof then Break;                //005AD2B2..D2C1 jne->D2D8
  end;                                                    // While-Ende: Kopf je->BF1F
  FPaare.Close;                              //005AD2D8..D2E0
  if Trim(locList) <> '' then                             //005AD2E5..D2FA jbe->DC3D
    { Das Original zaehlte hier Round(Length/7)-1 und liess damit den
      letzten _LOC-Satz ungeschrieben (verwaister @P-Verweis). Fuer die
      vollstaendige Ausgabe werden alle gesammelten Nummern geschrieben. }
    for personenZaehler := 1 to                                        //005AD300..D324
      Round(Length(locList) / 7) do
    begin
      ortNummer := StrToInt(Copy(locList, 7 * (personenZaehler - 1) + 1, 6));
      DataModule2.PositioniereGedcomEreignisOrt(ortNummer);             //005AD398..D3AC SetRecNo
      SchreibeGedcomOrt(f, ortNummer,
        DataModule2.LeseGedcomExportOrt, gIntWert35 = 1, False);
    end;                                                  //005ADC33..DC37 jne->D331 (Danach 005ADC3D)
  FGedcomQuellenTitel.Open;                                //005ADC3D..DC45 TDataSet.Open
  DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);                  //005ADC4A..DC57 SetIndexName 'tit'
  FGedcomQuellenTitel.First;                               //005ADC5C..DC64 TDataSet.First
  if FGedcomQuellenTitel.RecordCount > 0 then              //005ADC69..DC7B jle->E727 v14C GetRecordCount
    while not FGedcomQuellenTitel.Eof do                   //005ADC81 jmp->E712
    begin
      SchreibeGedcomQuelle(f, DataModule2.LeseGedcomExportQuelle,
        gIntWert35 = 1, False);
      FGedcomQuellenTitel.Next;                            //005AE6F4..E6FC TDataSet.Next
    end;                                                   //005AE701..E710 jne->E727 //005AE712..E721 je->DC86 (Kopf)
  Form1.BearbeitenFrame.lblWert18.Hide;                                     //005AE727..E734 [400] TControl.Hide
  Form1.BearbeitenFrame.lblWert19.Hide;                                     //005AE739..E746 [404] TControl.Hide
  f.SchreibeZeile('0 TRLR');                                   //005AE74B..E75C
  f.Schliesse;                                           //005AE761..E768 @Close + @_IOTest
  Form1.Refresh;                                          //005AE76D..E774 TControl.Refresh
  DataModule2.Sortiere(AltPersonen, soStandard);                     //005AE779..E780 [5C] xor edx = ''
  DataModule2.Suche(AltPersonen, [nummerRettung]);                      //005AE785..E7A2 [5C] offener Array-Index 0, Result ungenutzt
  Form1.anzeigen;                                         //005AE7A7..E7AE
  finally
    if ExportGestartet then
    begin
      FPersonen := AltPersonen;
      FPaare := AltPaare;
      FOrte := AltOrte;
      FGedcomQuellenTitel := AltQuellenTitel;
      DataModule2.BeendeGedcomExport;
    end;
    FreeAndNil(f);
    BeendeProgrammarbeit;
  end;
end;

end.



