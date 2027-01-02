unit AHNListenParameter;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNListenParameter (formerly Unit19) - TForm19, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit19.pas and the original resource
  Source\Projects_AhnenWin\Form19.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Buttons, ExtCtrls, StdCtrls, Forms, Controls, Grids, DB;

type
  TForm19 = class(TForm)
  private
    FNachfahrenZeilen: TStringList;
    FAusgabeZeilen: TDataSet;
    FPersonen: TDataSet;
    FPersonen5: TDataSet;
    FPersonen6: TDataSet;
    FPersonen7: TDataSet;
    FEhen2: TDataSet;
    FEhen3: TDataSet;
    FEhen4: TDataSet;
    FGedcomQuellen: TDataSet;
    FOrte: TDataSet;
    procedure SicherstellenDaten;
    procedure SchreibeAusgabe(const AText, ANummer: AnsiString);
  public
    Mode: Integer; //24C  vom Original ueber Offset 24C adressiert
    procedure BindeDaten(AAusgabeZeilen, APersonen, APersonen5, APersonen6,
      APersonen7, AEhen2, AEhen3, AEhen4, AGedcomQuellen, AOrte: TDataSet);
    procedure ZeigeKekNummernEingabe;
    procedure BereiteVorfahrenlistenLayoutVor;
    procedure BereiteVorfahrenlistenAuswahlVor;
    procedure RichteVorfahrenlistenFuerListenEin;
    procedure RichteNachfahrenlistenFuerListenEin;
  published
    bbtFertig: TBitBtn; //2F0
    bbtAbbruch: TBitBtn; //2F4
    panQuellenOptionen: TPanel; //2F8
    chkQuellen: TCheckBox; //2FC
    chkIDs: TCheckBox; //300
    chkTexte: TCheckBox; //304
    chkBeruf: TCheckBox; //308
    chkBekenntnis: TCheckBox; //30C
    chkTodesursachen: TCheckBox; //310
    chkHofname: TCheckBox; //314
    chkTaufpaten: TCheckBox; //318
    chkTrauzeugen: TCheckBox; //31C
    chkLebensorte: TCheckBox; //320
    chkBuergerorte: TCheckBox; //324
    panListenoptionen: TPanel; //328
    chkAlphabetisch: TCheckBox; //32C
    chkAhnenschwund: TCheckBox; //330
    chkNichtehelich: TCheckBox; //334
    panGenerationen: TPanel; //338
    panMarkierung: TPanel; //33C
    lblGenerationen: TLabel; //340
    radAlleMarkieren: TRadioButton; //344
    radMarkierungenLoeschen: TRadioButton; //348
    edtGenerationen: TEdit; //34C
    btnGenerationWeniger: TButton; //350
    btnGenerationMehr: TButton; //354
    panListenart: TPanel; //358
    cmbListenart: TComboBox; //35C
    lblListenart: TLabel; //360
    lblKekNr: TLabel; //364
    edtKekNr: TEdit; //368
    btnKekWeniger: TButton; //36C
    btnKekMehr: TButton; //370
    chkAndereSchreibweise: TCheckBox; //374
    chkDatensatzNr: TCheckBox; //378
    chkGrossbuchstaben: TCheckBox; //37C
    chkUID: TCheckBox;
    chkLetzteAenderung: TCheckBox;
    procedure btnKekMehrClick(Sender: TObject); //005588F4
    procedure voralph; //005574EC
    procedure vorf; //00557E64
    procedure btnKekWenigerClick(Sender: TObject); //00558850
    procedure vorchron; //005574B4
    procedure namgv; //0055748C
    procedure chkLebensorteClick(Sender: TObject); //00558A00
    procedure alphlist; //00557514
    procedure cmbListenartChange(Sender: TObject); //00558964
    procedure nachf; //00557E8C
    procedure radMarkierungenLoeschenClick(Sender: TObject); //005511C0
    procedure btnGenerationWenigerClick(Sender: TObject); //005512D8
    procedure bbtAbbruchClick(Sender: TObject); //0055108C
    procedure radAlleMarkierenClick(Sender: TObject); //005510A8
    procedure btnGenerationMehrClick(Sender: TObject); //0055137C
    procedure Namgeb(ANR: Integer); //005513EC
    procedure FormShow(Sender: TObject); //005587E0
    procedure bbtFertigClick(Sender: TObject); //00558730
    procedure Nachliste; //00552034
    procedure NachfahrenGeneration;
  end;

var
  Form19: TForm19;

implementation

uses
  AHNHauptfenster, AHNDatenmodul, AHNDruckvorschau, AHNGlobals, AHNHelpers, AHNViewModel, AHNListenParameterVM, StrUtils, Dialogs, AHNInterneBerichtOptionen, AHNVirtuelleFelder, AHNTabellenLeerlauf;

{$R ..\Forms\ListenParameter.DFM}

procedure sub_00550AB8(AValue: Integer; var AResult: AnsiString);
begin
  //00550AB8: Zahl auf 6 Stellen mit fuehrenden Nullen formatieren.
  AResult := AHNHelpers.Zahl6(AValue);
end;

procedure sub_00550B5C(AValue: Integer; var AResult: AnsiString);
var
  s: AnsiString;
begin
  //00550B5C: Zahl auf 3 Stellen mit fuehrenden Leerzeichen formatieren.
  s := '   ' + IntToStr(AValue);
  AResult := Copy(s, Length(s) - 2, 3);
end;

procedure sub_00550BFC(AIn: AnsiString; var AOut: AnsiString);
begin
  //00550BFC: Grossbuchstaben inkl. deutscher Umlaute, Zeichen fuer Zeichen.
  AOut := AHNHelpers.UmlautObercase(AIn);
end;

procedure sub_00550DA0(const AIn: AnsiString; var AOut: AnsiString);
begin
  //00550DA0: Datums-/Sternzeichen-Normalisierer (Schwester von sub_00545A0C).
  AOut := AHNHelpers.DatumNormalisiertUnit19(AIn);
end;

{ Gemeinsamer Helfer fuer alle Datumszeilen: baut 'TT.MM.JJJJ' aus
  den drei Feldern und normalisiert den String mit dem Original-
  Helfer 00550DA0. Er ersetzt die zwolf identischen Bloecke in
  Nachliste und stellt die dort fehlenden Normalisierungen wieder
  her. }
function datumAusFeldern(tag, monat, jahr: AnsiString): AnsiString;
begin
  Result := TForm19ViewModel.DatumAusFeldern(tag, monat, jahr, True);
end;

procedure TForm19.BindeDaten(AAusgabeZeilen, APersonen, APersonen5, APersonen6,
  APersonen7, AEhen2, AEhen3, AEhen4, AGedcomQuellen, AOrte: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
  FPersonen := APersonen;
  FPersonen5 := APersonen5;
  FPersonen6 := APersonen6;
  FPersonen7 := APersonen7;
  FEhen2 := AEhen2;
  FEhen3 := AEhen3;
  FEhen4 := AEhen4;
  FGedcomQuellen := AGedcomQuellen;
  FOrte := AOrte;
end;

procedure TForm19.SicherstellenDaten;
begin
  if FAusgabeZeilen = nil then
    BindeDaten(DataModule2.AusgabeZeilenDataSet, DataModule2.PersonenDataSet,
      DataModule2.Personen5DataSet, DataModule2.Personen6DataSet,
      DataModule2.Personen7DataSet, DataModule2.Ehen2DataSet,
      DataModule2.Ehen3DataSet, DataModule2.Ehen4DataSet,
      DataModule2.GedcomQuellenDataSet, DataModule2.OrteDataSet);
end;

procedure TForm19.SchreibeAusgabe(const AText, ANummer: AnsiString);
var
  zeile: string;
begin
  SicherstellenDaten;
  if FNachfahrenZeilen <> nil then
  begin
    zeile := AText;
    if (Trim(ANummer) <> '') and (Trim(ANummer) <> Trim(AText)) then
      zeile := Trim(ANummer) + ' ' + zeile;
    FNachfahrenZeilen.Add(zeile);
  end
  else
  begin
    FAusgabeZeilen.Append;
    FAusgabeZeilen.FieldByName('Zeile').AsString := AText;
    if ANummer <> '' then FAusgabeZeilen.FieldByName('Nm').AsString := ANummer;
    FAusgabeZeilen.Post;
  end;
end;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm19.ZeigeKekNummernEingabe;
begin
  edtKekNr.Show;                                    //00607E4D
  edtKekNr.Top := 88;                               //00607E64
  btnKekWeniger.Show;                               //00607E76
  btnKekWeniger.Top := 90;                          //00607E8D
  btnKekMehr.Show;                                  //00607E9F
  btnKekMehr.Top := 90;                             //00607EB6
  lblKekNr.Show;                                    //00607EC8
  lblKekNr.Top := 63;                               //00607EDF
end;

procedure TForm19.BereiteVorfahrenlistenLayoutVor;
begin
  panListenoptionen.Height := 55;                   //00607DF6
  panListenoptionen.Top := 55;                      //00607E0D
  panGenerationen.Height := 73;                     //00607E3B
  ZeigeKekNummernEingabe;
end;

procedure TForm19.BereiteVorfahrenlistenAuswahlVor;
begin
  Caption := 'Parameter f' + #252 + 'r Vorfahrenlisten'; //00607D8C
  cmbListenart.Items.Clear;
  cmbListenart.Items.Add('chronologisch');               //00607DAE
  cmbListenart.Items.Add('alphabetisch');                //00607DCD
  chkNichtehelich.Visible := False;                     //00607DDF
end;

procedure TForm19.RichteVorfahrenlistenFuerListenEin;
begin
  BereiteVorfahrenlistenAuswahlVor;
  chkAndereSchreibweise.Visible := False;
  panListenoptionen.Hide;
  panListenoptionen.Height := 85;
  panListenart.Top := 85;
  panGenerationen.Top := 134;
  panGenerationen.Height := 115;
  ZeigeKekNummernEingabe;
end;

procedure TForm19.RichteNachfahrenlistenFuerListenEin;
begin
  Caption := 'Parameter f' + #252 + 'r Nachfahrenlisten';
  cmbListenart.Items.Clear;
  cmbListenart.Items.Add('Nachfahrenliste');
  cmbListenart.Items.Add('Stammliste');
  chkNichtehelich.Show;
  chkAndereSchreibweise.Show;
  panListenoptionen.Height := 127;
  panListenart.Top := 127;
  panGenerationen.Top := 176;
  panGenerationen.Height := 73;
  edtKekNr.Visible := False;
  btnKekWeniger.Visible := False;
  btnKekMehr.Visible := False;
  lblKekNr.Visible := False;
end;

procedure TForm19.btnKekMehrClick(Sender: TObject);
begin
  { 005588F4: Schrittzaehler erhohen. }
  edtKekNr.Text := IntToStr(StrToInt(edtKekNr.Text) + 1);
end;

procedure TForm19.voralph;
begin
  { 005574EC: Leere Routine (Kopf ohne Inhalt). }
end;

procedure TForm19.vorf;
begin
  { 00557E64: Leere Routine (Kopf ohne Inhalt). }
end;

procedure TForm19.btnKekWenigerClick(Sender: TObject);
begin
  { 00558850: Schrittzaehler herabsetzen, aber nicht unter 1. }
  if StrToInt(edtKekNr.Text) > 1 then
    edtKekNr.Text := IntToStr(StrToInt(edtKekNr.Text) - 1);
end;

procedure TForm19.vorchron;
begin
  { 005574B4: Vorlaeufig chronologische Liste. Die Methode setzt
    den Handcursor zurueck auf den Default. }
  Screen.Cursor := crDefault;
end;

procedure TForm19.namgv;
begin
  { 0055748C: Leere Routine (Kopf ohne Inhalt), wie voralph/vorf.
    Die 36 Bytes bestehen nur aus Prolog, SEH-Frame (Aufbau 0055748F..
    0055749A, sofortiger Abbau 0055749D..005574A2 ohne Raeumung),
    Finally-Paar (push 005574B2 / ret = Normalpfad; Handler 005574AB ->
    @HandleFinally, Fortsetzung 005574B0 -> 005574AA) und Epilog.
    Aufgerufen wird sie an fuenf Stellen (005528F7, 00553189, 00554A14,
    00555466, 00556F45) - im Original tut sie nichts (toter Code). }
end;

procedure TForm19.chkLebensorteClick(Sender: TObject);
begin
  { 00558A00: chkLebensorte wird gesetzt. }
  chkLebensorte.Checked := True;
end;

procedure TForm19.alphlist;
var
  zeilenListe: TStringList;           //[ebp-4]   TStringList der aufzubauenden Zeilen
  zeilenText: AnsiString;             //[ebp-8]   Namens-/Datums-Bruchstueck
  sortierSchluessel: AnsiString;         //[ebp-0C]  Datumsschluessel (#15 + J/M/T)
  kettenLaenge: Integer;              //[ebp-10]  Length(gStrWert19)
  nummerBlock: AnsiString;         //[ebp-14]  6-Zeichen-Block (Nummer)
  schluesselBlock: AnsiString;         //[ebp-20]  6-Zeichen-Block fuer StrToInt
  feldText: AnsiString;           //[ebp-24]/[ebp-58]/[ebp-8C] Trim-Ergebnisse
  tagText, monatText, jahrText: AnsiString;    //[ebp-34..3C]/[ebp-68..70]/[ebp-9C..A4] Datumsteile
  datumRoh, datumNormalisiert: AnsiString;     //[ebp-30]/[ebp-64]/[ebp-98] und [ebp-2C]/[ebp-60]/[ebp-94]
  jahrFormatiert, monatFormatiert, tagFormatiert: AnsiString;    //[ebp-40]/[ebp-48]/[ebp-50] Format-Ergebnisse
  blockIndex, blockAnzahl: Integer;             //EBX/ESI   Schleifenzaehler / Blockanzahl
begin
  SicherstellenDaten;
  { (00557514) Alphabetische Liste: wenn chkAlphabetisch gesetzt ist, werden
    zuerst vier Zeilen in Table14 eingefuegt (zwei Leerzeilen, die
    Ueberschrift "Alphabetische Liste: ", noch eine Leerzeile). Danach
    zerlegt die Methode gStrWert19 in Blöcke und schreibt die
    sortierten Namen aus gSortierteNamen/54 in die Tabelle (Teil 2). }
  //00557517-0055753E: Prolog mit Frame-Nullschleife (mov ecx,19 = 25;
  //2 push 0 je Lauf + push ecx = 51 Slots [ebp-4]..[ebp-CC], danach
  //push ebx/esi/edi, Self nach ebx) und aeusserem Exception-Frame
  //(push ebp / push 557D74 / push fs:[eax] / mov fs:[eax],esp);
  //Handler 557D74 -> jmp @HandleFinally, Resume 557D7B. Das Original
  //hatte keinen Quelltext-try; der Finally-Koerper @00557D4E-00557D73
  //raeumt nur verwaltete Lokale (siehe finally unten).
  try
    //00557536-00557546: chkAlphabetisch.GetChecked (vtbl+C4), test al,al;
    //je 557CFF ueberspringt den Kopf, wenn die Box nicht gesetzt ist.
    if chkAlphabetisch.Checked then
    begin
      SchreibeAusgabe(' ', '');
      SchreibeAusgabe(' ', '');
      SchreibeAusgabe('Alphabetische Liste: ', '');
      SchreibeAusgabe(' ', '');
    end;
    //00557650-0055765B: innerer Exception-Frame (push ebp / push 557CF8 /
    //push fs:[eax] / mov fs:[eax],esp); Handler 557CF8 -> @HandleFinally,
    //Resume 557CFD -> 00557CCD. Der Quelltext-try wird beim Abbau
    //00557CC0..00557CF7 dokumentiert (KONVENTION).
    zeilenListe := nil; { Falls Create fehlschlaegt, bleibt Free sicher. }
    try
      zeilenListe := TStringList.Create;                        //0055765E-0055766A (dl=1)
      kettenLaenge := Length(gStrWert19);                    //0055766D-00557677 (@LStrLen -> [ebp-10])
      //0055767A-00557688: fild [ebp-10], fdiv [557DB0] = 7:Single, @ROUND
      //-> ESI. Im Gegensatz zur toten Rechnung in nachf (0055820A) wird
      //das Ergebnis hier als Schleifengrenze benutzt.
      blockAnzahl := Round(kettenLaenge / 7);
      //0055768A-0055768C: test esi,esi / jle 00557BAF ueberspringt die
      //Schleife bei blockAnzahl <= 0 (for blockIndex := 1 to blockAnzahl hat hier dieselbe Wirkung).
      for blockIndex := 1 to blockAnzahl do
      begin
        //00557692: EBX := 1 (blockIndex), 00557697/0055769A: @LStrClr([ebp-8]).
        zeilenText := '';
        //0055769F-005576AC: @LStrLAsg([ebp-0C], 557DBC). Das Literal ist
        //9 Zeichen: #15 + 8 Leerzeichen (IDA zeigt nur die Leerzeichen;
        //Laengenfeld 557DB8 = 9, spaeter LStrDelete(...,9) bei 00557C86).
        sortierSchluessel := #15 + '        ';
        //005576AC-005576C7: EDI = (blockIndex-1)*8-(blockIndex-1)+1 = (blockIndex-1)*7+1, dann
        //@LStrCopy(gStrWert19, EDI, 6) -> [ebp-14].
        nummerBlock := Copy(gStrWert19, (blockIndex - 1) * 7 + 1, 6);
        //005576CC-005576D9: @LStrCmp([ebp-14],'000000') / je 00557BA7
        //-> eine rein numerische (unbesetzte) Nummer wird ausgelassen.
        if nummerBlock = '000000' then
          Continue;
        //005576DF-005576EF: @LStrCopy(gStrWert19, (blockIndex-1)*7+1, 6) -> [ebp-20]
        schluesselBlock := Copy(gStrWert19, (blockIndex - 1) * 7 + 1, 6);
        //005576F4-00557715: StrToInt(schluesselBlock) als Variant (varInteger in
        //[ebp-1C]/[ebp-18]) an Table9.FindKey (DataModule2+9C, ecx=0 =
        //ein Schluesselwert). Die 6 Ziffern sind der Tabellenschluessel.
        DataModule2.Suche(FPersonen6, [StrToInt(schluesselBlock)]);
        //0055771A-0055773E: Table9Gebjahr.AsString (vtbl+60) -> [ebp-28],
        //Trim -> [ebp-24], cmp/jbe 00557874. Leeres Gebjahr fuehrt zur
        //Taufdatum-Pruefung (Teil 2c).
        feldText := Trim(FPersonen6.FieldByName('Gebjahr').AsString);
        if feldText <> '' then
        begin
          //00557744-00557793: fuenf @LStrCatN-Argumente in push-Reihenfolge
          //= Ergebnisreihenfolge (Präzedenz nachf 00557F70..DC).
          tagText := FPersonen6.FieldByName('Gebtag').AsString;     //[ebp-34]  (+894)
          monatText := FPersonen6.FieldByName('Gebmonat').AsString;   //[ebp-38]  (+898)
          jahrText := FPersonen6.FieldByName('Gebjahr').AsString;    //[ebp-3C]  (+89C)
          datumRoh := tagText + '.' + monatText + '.' + jahrText;             //00557796-0055779E
          sub_00550DA0(datumRoh, datumNormalisiert);                     //005577A3-005577AE
          zeilenText := zeilenText + ' * ' + datumNormalisiert;                       //005577AE-005577B9 (@LStrCat3)
          //005577BE-0055786A: push #15 (557DF8) + versteckter
          //Format-Ergebniszeiger @[ebp-40] auf dem Stack; Format('%4s',
          //[jahr]) schreibt nach [ebp-40], '%2s' nach [ebp-48]/[ebp-50];
          //@LStrCatN(4) setzt sortierSchluessel = #15 + jahr + monat + tag ( ueberschreibt
          //den 9-Zeichen-Platzhalter von 0055769F).
          jahrFormatiert := Format('%4s', [FPersonen6.FieldByName('Gebjahr').AsString]);
          monatFormatiert := Format('%2s', [FPersonen6.FieldByName('Gebmonat').AsString]);
          tagFormatiert := Format('%2s', [FPersonen6.FieldByName('Gebtag').AsString]);
          sortierSchluessel := #15 + jahrFormatiert + monatFormatiert + tagFormatiert;                 //00557862-0055786A
          //0055786F jmp 005579D5 -> direkt zur Sterbedatum-Pruefung.
        end
        else
        begin
          //00557874-00557898: Table9Taufjahr.AsString (+8AC) -> [ebp-5C],
          //Trim -> [ebp-58], cmp/jbe 005579D5 (leer = kein Taufdatum).
          feldText := Trim(FPersonen6.FieldByName('Taufjahr').AsString);
          if feldText <> '' then
          begin
            //0055789E-005578F8: tauftag + '.' + taufmonat + '.' + taufjahr
            //(+8A4/+8A8/+8AC), @LStrCatN(5) -> [ebp-64].
            tagText := FPersonen6.FieldByName('Tauftag').AsString;     //[ebp-68]
            monatText := FPersonen6.FieldByName('Taufmonat').AsString;   //[ebp-6C]
            jahrText := FPersonen6.FieldByName('Taufjahr').AsString;    //[ebp-70]
            datumRoh := tagText + '.' + monatText + '.' + jahrText;             //005578F3-005578F8
            sub_00550DA0(datumRoh, datumNormalisiert);                     //00557900-0055790B
            zeilenText := zeilenText + ' ~ ' + datumNormalisiert;                       //0055790B-00557913 (557E1C)
            //00557918-005579D0: #15 + %4s(taufjahr) + %2s(taufmonat) +
            //%2s(tauftag); Ergebnis [ebp-74]/[ebp-7C]/[ebp-84].
            jahrFormatiert := Format('%4s', [FPersonen6.FieldByName('Taufjahr').AsString]);
            monatFormatiert := Format('%2s', [FPersonen6.FieldByName('Taufmonat').AsString]);
            tagFormatiert := Format('%2s', [FPersonen6.FieldByName('Tauftag').AsString]);
            sortierSchluessel := #15 + jahrFormatiert + monatFormatiert + tagFormatiert;                 //005579C2-005579D0
          end;
        end;
        //005579D5-00557A05: Table9Stjahr.AsString (+8C4) -> [ebp-90],
        //Trim -> [ebp-8C], cmp/jbe 00557AAB (unabhaengig vom Geb-/Tauf-Zweig).
        feldText := Trim(FPersonen6.FieldByName('Stjahr').AsString);
        if feldText <> '' then
        begin
          //00557A0B-00557A82: sttag + '.' + stmonat + '.' + stjahr
          //(+8BC/+8C0/+8C4), @LStrCatN(5) -> [ebp-98].
          tagText := FPersonen6.FieldByName('Sttag').AsString;        //[ebp-9C]
          monatText := FPersonen6.FieldByName('Stmonat').AsString;      //[ebp-A0]
          jahrText := FPersonen6.FieldByName('Stjahr').AsString;       //[ebp-A4]
          datumRoh := tagText + '.' + monatText + '.' + jahrText;              //00557A77-00557A82
          sub_00550DA0(datumRoh, datumNormalisiert);                      //00557A87-00557A93
          //00557A98-00557AA6: @LStrCatN(3) mit zeilenText, ' + ', datumNormalisiert (557E28).
          zeilenText := zeilenText + ' + ' + datumNormalisiert;
        end;
        //00557AAB-00557ABC: gModus (aus 61D4E0) mit 'Vorf'
        //vergleichen (@LStrCmp, 557E34), jne 00557B2A.
        if gModus = 'Vorf' then
        begin
          //00557ABE-00557B25: @LStrCatN(6) inpush-Reihenfolge =
          //Ergebnisreihenfolge: Table9Name (+880), ' ', Table9Vornamen
          //(+884), sortierSchluessel ([ebp-0C]), zeilenText ([ebp-8]), '$' (557E44) -> [ebp-0A8],
          //dann TStringList.Add (vtbl+38). Der 'Nach'-Zweig baut exakt
          //dieselbe Zeile (Original-Quirk: beide lesen +880/+884).
          zeilenListe.Add(FPersonen6.FieldByName('Name').AsString + ' ' +
            FPersonen6.FieldByName('Vornamen').AsString + sortierSchluessel + zeilenText + '$');
        end
        //00557B2A-00557B3B: Vergleich mit 'Nach' (557E50), jne 00557BA7.
        else if gModus = 'Nach' then
        begin
          //00557B3D-00557BA4: [ebp-0B8] = +880, [ebp-0BC] = +884,
          //Ergebnis [ebp-0B4], Add - identisch zum Vorf-Zweig.
          zeilenListe.Add(FPersonen6.FieldByName('Name').AsString + ' ' +
            FPersonen6.FieldByName('Vornamen').AsString + sortierSchluessel + zeilenText + '$');
        end;
        //00557BA7-00557BA9: inc ebx / dec esi / jne 00557697 (naechster
        //Block). Das '$' steht am ENDE der Zeile; der spaetere
        //Copy(Pos('$')+1,19) liefert deshalb leer (siehe Teil 2e).
      end;
      //00557BAF-00557BB9: zeilenListe.Sorted := True (dl=1, TStringList.SetSorted).
      zeilenListe.Sorted := True;
      //00557BB9-00557BC6: esi := zeilenListe.Count - 1 (GetCount vtbl+14);
      //jl 00557CC0 ueberspringt die Ausgabe bei einer leeren Liste.
      //00557BCC-00557BCD: inc esi, ebx := 0.
      for blockIndex := 0 to zeilenListe.Count - 1 do
      begin
        //00557BCF-00557BDC: zeilenText := zeilenListe.Strings[blockIndex] (Get vtbl+0C -> [ebp-8]).
        zeilenText := zeilenListe.Strings[blockIndex];
        //00557BDC-00557BE9: Table14.Append (DataModule2+0E0).
        //00557BEE-00557C05: zweites Get nach [ebp-0C4] fuer Pos('$').
        //00557C05-00557C33: Copy(zeilenListe[blockIndex], Pos('$',zeilenListe[blockIndex])+1, 19) -> [ebp-0C0]
        //(@LStrPos/@LStrCopy, versteckter Ergebniszeiger @[ebp-0C0]).
        //Da das '$' am Ende der Zeile steht (Teil 2d), ist das Ergebnis
        //fuer jede Zeile leer - Original-Quirk, bewusst nicht "korrigiert".
        //00557C38-00557C4D: Table14Nm.AsString := Copy(...) ([eax+1EC], vtbl+0B0).
        schluesselBlock := Copy(zeilenListe[blockIndex], Pos('$', zeilenListe[blockIndex]) + 1, 19);
        //00557C53-00557C6A: Delete(zeilenText, Pos('$',zeilenText), 19) - entfernt das '$'.
        Delete(zeilenText, Pos('$', zeilenText), 19);
        //00557C6F-00557C86: Delete(zeilenText, Pos(#15,zeilenText), 9) - entfernt den
        //9-Zeichen-Datumsschluessel (#15 + J/M/T bzw. Platzhalter).
        Delete(zeilenText, Pos(#15, zeilenText), 9);
        //00557C8B-00557C9D: Table14Zeile.AsString := zeilenText ([eax+1E8], vtbl+0B0).
        SchreibeAusgabe(zeilenText, schluesselBlock);
        //00557CB8-00557CBA: inc ebx / dec esi / jne 00557BCF.
      end;
    finally
      //00557CC0-00557CC8: innerer Frame wird abgebaut (xor eax,eax /
      //pop edx / 2x pop ecx / mov fs:[eax],edx / push 557CFF).
      //00557CCD-00557CD8: verschachtelter Exception-Frame (push 557CED);
      //Handler 557CED -> @HandleAnyException, @DoneExcept @00557CF2,
      //Normalende jmp 557CF7. Das entspricht einem try..except mit
      //leerem Except-Koerper um zeilenListe.Free. Der aeussere innere Handler
      //00557CF8 -> @HandleFinally, Resume 00557CFD -> 00557CCD.
      try
        zeilenListe.Free;                                     //00557CDB-00557CE3 (TObject.Free)
      except
      end;
    end;
    //00557CFF: Sprungziel des chkAlphabetisch-Guards (je 00557546). Ohne
    //gesetzte Box wird nur dieser Rest ausgefuehrt.
    //00557D07-00557D13: Pos('Vor', gModus) > 0 (@LStrPos,
    //Literal 557E60), jle 00557D41.
    if Pos('Vor', gModus) > 0 then
    begin
      //00557D15-00557D3C: weiteres try..except mit leerem Koerper
      //(Handler 557D37 -> @HandleAnyException, @DoneExcept 00557D3C,
      //Normalende jmp 00557D41). gIntReserve192 ist in AHNGlobals als
      //Integer deklariert, im Original aber ein Objektzeiger
      //(mov eax,[0061F058] / call TObject.Free) - daher der Cast.
      try
        TObject(Pointer(gIntReserve192)).Free;        //00557D23-00557D28
      except
      end;
    end;
  finally
    //00557D4E-00557D73: @LStrArrayClr([ebp-C8],2B) = C8..20,
    //@LStrClr([ebp-14]), @LStrArrayClr([ebp-C],2) = 0C/08 - nur
    //verwaltete Lokale. Exception-Pfad 557D74 -> @HandleFinally ->
    //jmp 557D4E, Resume 557D7B, Epilog 00557D7B-00557D81
    //(pop edi/esi/ebx, mov esp,ebp, pop ebp, ret). Der innere
    //Exception-Frame @00557650 (Handler 557CF8, Resume 557CFD) wurde
    //oben als try/finally mit try/except um zeilenListe.Free nachgebildet.
  end;
end;

procedure TForm19.cmbListenartChange(Sender: TObject);
begin
  { 00558964: Bei einer Auswahl wird geprueft, ob die Liste 'alph' (also
    alphabetisch) sein soll; wenn nicht, erscheinen die beiden
    CheckBoxen fuer weitere Sortieroptionen. }
  chkAlphabetisch.Visible := True;
  chkAhnenschwund.Visible := True;
  if Pos('alph', cmbListenart.Text) = 0 then
  begin
    chkAlphabetisch.Visible := False;
    chkAhnenschwund.Visible := False;
  end;
end;

procedure TForm19.nachf;
var
  gen: Integer;              //[ebp-8] letzte aufbereitete Generation
  berufpart: AnsiString;     //[ebp-0C] ', ' + Beruf oder leer
  nm: AnsiString;            //[ebp-20] Table1Name in Versalien
  startnummerText: AnsiString;            //[ebp-38] 6-stellige Startnummer
  roemtext: AnsiString;      //[ebp-40] Roemer-Ziffer der Generation
  startNummer: Integer;          //ESI: Table1Nummer.AsInteger
  generationenAnzahl: Integer;              //EDI: Generationen-Anzahl aus edtGenerationen
  blockIndex: Integer;                //ESI: Schleifenzaehler
  zeilenVorschau: TStringList;
  zeilenText, nummerText: string;
  alterFilter5, alterFilter6: string;
  gefiltert5, gefiltert6, filterGesichert: Boolean;
  nachfahrenliste: Boolean;
  alteNamen, alteOrte, laufNamen, laufOrte: TStringList;
  zaehlerVorher: Integer;
begin
  SicherstellenDaten;
  { (00557E8C) Nachfahren-Lauf: die in edtGenerationen eingestellte Anzahl von
    Generationen wird als blockIndex = 1..generationenAnzahl ueber Nachliste abgearbeitet
    (Startnummer 6-stellig aus Table1Nummer, pro Iteration die
    Roemer-Ziffer nach gStrTextWert192). Vorher werden die Ueberschriften
    gListenTitel ("<ComboBoxText> von ") und gUntertitel
    ("<NAME> <Vornamen>[, <Beruf>] (<Gebjahr> - <Stjahr>)") gebaut, die
    Arbeits-Globals zurueckgesetzt, zwei sortierte Listen
    (gSortierteNamen/54) angelegt, die Tabellen 8/9/15/17/18 geoeffnet
    und Table14 geleert; am Ende alphlist und eine Meldung
    "X Generation(en) / Y Personen gefunden." }
  //00557E8C-00557EB5: Prolog mit Frame-Nullschleife (mov ecx,0B;
  //je Lauf push 0/push 0 + abschliessend push ecx = 23 Slots
  //[ebp-4]..[ebp-5C], darunter ebx/esi/edi, Self nach [ebp-4]) und
  //Exception-Frame (push ebp / push 558664 / push fs:[eax] / mov
  //fs:[eax],esp); Handler 558664 -> jmp @HandleFinally, Resume 55866B.
  //Das Original hatte hier keinen Quelltext-try; der Finally-Koerper
  //@0055860C raeumt nur die verwalteten Lokale (siehe finally unten).
  //Ohne Schleifendurchlauf wurden keine Generationen aufbereitet.
  generationenAnzahl := StrToIntDef(edtGenerationen.Text, 0);
  if generationenAnzahl < 1 then
  begin
    ShowMessage('Bitte eine positive Generationenzahl eingeben.');
    Exit;
  end;
  startNummer := FPersonen.FieldByName('Nummer').AsInteger;
  if (startNummer < 1) or (startNummer > 999999) then
  begin
    ShowMessage('Die Personennummer liegt ausserhalb des unterstuetzten Bereichs.');
    Exit;
  end;
  gen := 0;
  nachfahrenliste := cmbListenart.ItemIndex = 0;
  alteNamen := gSortierteNamen;
  alteOrte := gSortierteKekZeilen;
  laufNamen := nil;
  laufOrte := nil;
  filterGesichert := False;
  gefiltert5 := False;
  gefiltert6 := False;
  BeginneProgrammarbeit;
  try
    Screen.Cursor := crHourGlass;                  //00557EB6-00557EC1 (dx=0FFF5)
    startNummer := FPersonen.FieldByName('Nummer').AsInteger; //00557EC6-00557ED8 (vtbl+58)
    gListenTitel := cmbListenart.Text + ' von ';      //00557EDA-00557EF8 (@LStrCat3)
    berufpart := '';                               //00557EFD-00557F00 (@LStrClr)
    if Trim(FPersonen.FieldByName('Beruf').AsString) <> '' then //00557F05-00557F29 (jbe 557F50)
      berufpart := ', ' + FPersonen.FieldByName('Beruf').AsString; //00557F2B-00557F4B
    sub_00550BFC(FPersonen.FieldByName('Name').AsString, nm); //00557F50-00557F6B
    gUntertitel := nm + ' ' + FPersonen.FieldByName('Vornamen').AsString +
      berufpart + ' (' + FPersonen.FieldByName('Gebjahr').AsString + ' - ' +
      FPersonen.FieldByName('Stjahr').AsString + ')';      //00557F70-00557FDC (@LStrCatN 9)
    gPersonenZaehler := 0;                            //00557FE1-00557FE3
    gStrWert19 := '';                           //00557FE8-00557FED
    gEheKetten := '';                           //00557FF2-00557FF7
    gStrTextWert19 := '';                           //00557FFC-00558001
    gNummernKette := '';                           //00558006-0055800B
    gStartNummerText := '';                           //00558010-00558015
    gGenerationsText := '';                           //0055801A-0055801F
    gStrTextWert192 := '0';                          //00558024-0055802E
    gStrTextWert193 := '';                           //00558033-00558038
    gIntWert19 := 0;                            //0055803D-0055803F
    gSuchKette := '';                           //00558044-00558049
    laufNamen := TStringList.Create;
    gSortierteNamen := laufNamen;                    //0055804E-0055805A
    gSortierteNamen.Sorted := True;                  //0055805F-00558066
    gSortierteNamen.Duplicates := dupIgnore;         //0055806B-00558070 ([eax+1D])
    laufOrte := TStringList.Create;
    gSortierteKekZeilen := laufOrte;                 //00558074-00558080
    gSortierteKekZeilen.Sorted := True;                  //00558085-0055808C
    gSortierteKekZeilen.Duplicates := dupIgnore;         //00558091-00558096 ([eax+1D])
    FPersonen5.Open;                       //005580B5-005580C2
    DataModule2.Sortiere(FPersonen5, soStandard);            //005580C7-005580D6 (xor edx)
    FPersonen6.Open;                       //005580DB-005580E8
    DataModule2.Sortiere(FPersonen6, soStandard);            //005580ED-005580FC
    alterFilter5 := FPersonen5.Filter;
    alterFilter6 := FPersonen6.Filter;
    gefiltert5 := FPersonen5.Filtered;
    gefiltert6 := FPersonen6.Filtered;
    filterGesichert := True;
    FPersonen5.Filtered := False;
    FPersonen6.Filtered := False;
    if gJahresFilter > 1 then
    begin
      FPersonen6.Filter := jahrFilterText(gJahresFilter);
      FPersonen6.Filtered := True;
    end;
    FEhen3.Open;                      //00558101-0055810E
    DataModule2.Sortiere(FEhen3, soNummer);        //00558113-00558125
    FPersonen7.Open;                      //0055812A-00558137
    DataModule2.Sortiere(FPersonen7, soStandard);           //0055813C-0055814B
    FEhen4.Open;                      //00558150-0055815D
    DataModule2.Sortiere(FEhen4, soNummer);        //00558162-00558174
    if nachfahrenliste then
      FNachfahrenZeilen := TStringList.Create
    else
    begin
      FAusgabeZeilen.Close;
      DataModule2.LeereTabelle(FAusgabeZeilen);
      DataModule2.Sortiere(FAusgabeZeilen, soStandard);
      FAusgabeZeilen.Open;
    end;
    sub_00550AB8(startNummer, startnummerText);                     //005581AF-005581B4
    gStartNummerText := startnummerText;                           //005581B9-005581C1
    for blockIndex := 1 to generationenAnzahl do                           //005581C6-0055824C (test/jle, inc/dec/jne)
    begin
      if Trim(gStartNummerText) <> '' then            //005581D3-005581E4 (jbe 55824A)
      begin
        RoemischeZahl(blockIndex, roemtext);                 //005581E6-005581F2
        gStrTextWert192 := roemtext;                 //005581F7-005581FF
        gIntWert19 := blockIndex;                        //00558204
        //0055820A-00558224: tote Rechnung - das Original berechnete
        //Round(Length(gStartNummerText)/6) (fild / fdiv dword 6 / @ROUND)
        //und ueberschrieb EAX und EDX unmittelbar danach mit den
        //naechsten beiden Anweisungen; eine Quelltext-Anweisung kann D7
        //dazu nicht kompiliieren (bare Round(...) -> E2014), deshalb
        //steht die Berechnung hier nur als Kommentar und bleibt ohne
        //Wirkung.
        gNummernKette := gStartNummerText;            //00558225-00558230
        gStartNummerText := '';                       //00558235-0055823A
        zaehlerVorher := gPersonenZaehler;
        if nachfahrenliste then
          NachfahrenGeneration
        else
          Nachliste;
        if gPersonenZaehler > zaehlerVorher then
          gen := blockIndex;
      end
      else
        Break;
    end;
    if not nachfahrenliste or chkAlphabetisch.Checked then
      alphlist;
    Screen.Cursor := crDefault;                    //00558256-0055825F (edx=0)
    zaehlerVorher := gPersonenZaehler;
    ShowMessage(IntToStr(gen) + ' Generation(en) / ' +
      IntToStr(zaehlerVorher) + ' Personen gefunden.');
    //005582A2-00558605: Berichts-Vorbereitung. EBX ist die Form15-Instanz
    //(gForm15Zeiger), Self steht auf [ebp-4]. Die Form15-Komponenten werden
    //ueber die in Unit15 dokumentierten Feld-Offsets adressiert (f2F0
    //QuickRep1, f2F4 QRBand1, f2F8 QRLabel1, f2FC QRLabel2, f300 QRShape1,
    //f304 QRShape3, f308 QRBand3, f310 QRMemo1, f358 QRBand4, f350/354
    //QRDBText1/2, f368 QRLabel3); die Form16-Offsets (f34C SpeedButton3,
    //f350 SpeedButton6, f358 Button9, f35C Label5) stehen in Unit16.
    if nachfahrenliste then
    begin
      Form1.SetzeListenVorschaustandard;
      DruckvorschauForm.ZeigeListenschriftUndWerkzeuge;
      gStrWert192 := cmbListenart.Text;
      if FNachfahrenZeilen.Count = 0 then
        ShowMessage('Die Nachfahrenliste enthaelt keine ausgebbaren Daten.')
      else
      begin
        DruckvorschauForm.BereiteListenVorschauVor(gListenTitel, FNachfahrenZeilen,
          gUntertitel, 1, True, 'Nachfahren');
        ZeigeInterneBerichtOptionen(DruckvorschauForm, nil);
        DruckvorschauForm.Show;
      end;
    end
    else
    begin
    FAusgabeZeilen.Open;                       //0055831F-0055832C
    FAusgabeZeilen.First;                      //00558331-0055833E
    Form1.SetzeListenVorschaustandard;               //0055835D-00558366
    FAusgabeZeilen.Open;                       //00558567-00558574
    DruckvorschauForm.ZeigeListenschriftUndWerkzeuge;        //00558579-005585C4
    gStrWert192 := cmbListenart.Text;                //005585E1-005585FA (GetText -> [ebp-5C], @LStrAsg)
    zeilenVorschau := TStringList.Create;
    try
      FAusgabeZeilen.First;
      while not FAusgabeZeilen.Eof do
      begin
        zeilenText := FAusgabeZeilen.FieldByName('Zeile').AsString;
        nummerText := Trim(FAusgabeZeilen.FieldByName('Nm').AsString);
        if (nummerText <> '') and (nummerText <> Trim(zeilenText)) then
          zeilenText := nummerText + ' ' + zeilenText;
        zeilenVorschau.Add(zeilenText);
        FAusgabeZeilen.Next;
      end;
      if zeilenVorschau.Count = 0 then
        ShowMessage('Die Nachfahrenliste enthaelt keine ausgebbaren Daten.')
      else
      begin
        DruckvorschauForm.BereiteListenVorschauVor(gListenTitel, zeilenVorschau,
          gUntertitel, 1, True, 'Nachfahren');
        ZeigeInterneBerichtOptionen(DruckvorschauForm, nil);
        DruckvorschauForm.Show;
      end;
    finally
      zeilenVorschau.Free;
    end;
    end;
  finally
    Screen.Cursor := crDefault;
    if nachfahrenliste then
    begin
      FreeAndNil(FNachfahrenZeilen);
    end;
    gSortierteNamen := alteNamen;
    gSortierteKekZeilen := alteOrte;
    laufNamen.Free;
    laufOrte.Free;
    if filterGesichert then
    begin
      FPersonen5.Filtered := False;
      FPersonen6.Filtered := False;
      FPersonen5.Filter := alterFilter5;
      FPersonen6.Filter := alterFilter6;
      FPersonen5.Filtered := gefiltert5;
      FPersonen6.Filtered := gefiltert6;
    end;
    //00558607-00558663: Frame abbauen (xor eax / pop edx / pop ecx /
    //pop ecx / mov fs:[eax],edx), Resume-Adresse push 55866B. Der
    //Finally-Koerper enthaelt ausschliesslich die compilergenerierte
    //Raeumung der 20 verwalteten Lokale: @LStrClr([ebp-5C]),
    //@LStrClr([ebp-58]), @LStrClr([ebp-54]),
    //@LStrArrayClr([ebp-50],3) = 50/4C/48, @LStrArrayClr([ebp-40],3)
    //= 40/3C/38, @LStrClr([ebp-34]), @LStrArrayClr([ebp-30],8) =
    //30..14, @LStrClr([ebp-10]), @LStrClr([ebp-0C]); [ebp-4]/[ebp-8]/
    //[ebp-44] bleiben ungeraeumt (Self bzw. Integer-Slots).
    //Exception-Pfad 558664 -> @HandleFinally -> jmp 55860C ueber
    //denselben Block; Epilog 0055866B-00558671. Die Slots 54/58/5C
    //belegt erst Teil 2.
    BeendeProgrammarbeit;
  end;
end;

procedure TForm19.NachfahrenGeneration;
var
  i, personenNr, kindNr, partnerNr, fund, ende: Integer;
  nummer6, nameText, zeilenText, referenz, partnerText, elternText: AnsiString;
  kinder: TStringList;

  function PersonenAnzeige(ANummer: Integer): AnsiString;
  begin
    Result := '';
    if ANummer <= 0 then Exit;
    if DataModule2.Suche(FPersonen7, [ANummer]) then
      Result := Trim(FPersonen7.FieldByName('Name').AsString + ' ' +
        FPersonen7.FieldByName('Vornamen').AsString)
    else
      Result := '[Person ' + IntToStr(ANummer) + ' fehlt]';
  end;

  procedure SchreibeZeile(const AText, ANummer: AnsiString);
  begin
    SchreibeAusgabe(AText, ANummer);
  end;

  procedure SammleKinder(ASortierung: TSortierung);
  begin
    DataModule2.Sortiere(FPersonen5, ASortierung);
    if not DataModule2.Suche(FPersonen5, [personenNr]) then Exit;
    while not FPersonen5.Eof do
    begin
      if ASortierung = soVater then
      begin
        if FPersonen5.FieldByName('Vater').AsInteger <> personenNr then Break;
      end
      else if FPersonen5.FieldByName('Mutter').AsInteger <> personenNr then
        Break;
      kindNr := FPersonen5.FieldByName('Nummer').AsInteger;
      if (kindNr < 1) or (kindNr > 999999) then
        raise Exception.Create('Die Personennummer liegt ausserhalb des unterstuetzten Bereichs.');
      nummer6 := AHNHelpers.Zahl6(kindNr);
      if kinder.IndexOf(string(nummer6)) < 0 then
      begin
        kinder.Add(string(nummer6));
        gStartNummerText := gStartNummerText + nummer6;
      end;
      FPersonen5.Next;
    end;
  end;

begin
  SicherstellenDaten;
  kinder := TStringList.Create;
  try
    DataModule2.Sortiere(FPersonen6, soStandard);
    for i := 1 to Length(gNummernKette) div 6 do
    begin
      personenNr := StrToInt(Copy(gNummernKette, (i - 1) * 6 + 1, 6));
      if not DataModule2.Suche(FPersonen6, [personenNr]) then Continue;
      nummer6 := AHNHelpers.Zahl6(personenNr);
      referenz := gStrTextWert192 + '.' + IntToStr(i);
      fund := Pos(nummer6 + '#', gSuchKette);
      nameText := FPersonen6.FieldByName('Name').AsString;
      if chkGrossbuchstaben.Checked then
        sub_00550BFC(nameText, nameText);
      if chkAndereSchreibweise.Checked and
         (Trim(FPersonen6.FieldByName('Namex').AsString) <> '') then
        nameText := nameText + ' [' + FPersonen6.FieldByName('Namex').AsString + ']';
      nameText := Trim(nameText + ' ' + FPersonen6.FieldByName('Vornamen').AsString);
      SchreibeZeile(' ', '');
      Inc(gPersonenZaehler);
      if chkAhnenschwund.Checked and (fund > 0) then
      begin
        ende := fund + 7;
        while (ende <= Length(gSuchKette)) and (gSuchKette[ende] <> '|') do
          Inc(ende);
        SchreibeZeile(nameText + ' s. ' +
          Copy(gSuchKette, fund + 7, ende - fund - 7), referenz);
        Continue;
      end;
      gSuchKette := gSuchKette + nummer6 + '#' + referenz + '|';
      gStrWert19 := gStrWert19 + nummer6 + '#';
      zeilenText := nameText;
      if chkIDs.Checked and (Trim(FPersonen6.FieldByName('IDNR').AsString) <> '') then
        zeilenText := zeilenText + ' [ID: ' + FPersonen6.FieldByName('IDNR').AsString + ']';
      if chkDatensatzNr.Checked then
        zeilenText := zeilenText + ' [DS: ' + IntToStr(personenNr) + ']';
      if chkBeruf.Checked and (Trim(FPersonen6.FieldByName('Beruf').AsString) <> '') then
        zeilenText := zeilenText + ', ' + FPersonen6.FieldByName('Beruf').AsString;
      if chkBekenntnis.Checked and (Trim(FPersonen6.FieldByName('Religion').AsString) <> '') then
        zeilenText := zeilenText + ', ' + FPersonen6.FieldByName('Religion').AsString;
      if chkHofname.Checked and (Trim(FPersonen6.FieldByName('Hausname').AsString) <> '') then
        zeilenText := zeilenText + ', ' + FPersonen6.FieldByName('Hausname').AsString;
      SchreibeZeile(zeilenText, referenz);
      if gIntWert19 > 1 then
      begin
        elternText := PersonenAnzeige(FPersonen6.FieldByName('Vater').AsInteger);
        partnerText := PersonenAnzeige(FPersonen6.FieldByName('Mutter').AsInteger);
        if (elternText <> '') and (partnerText <> '') then
          elternText := elternText + ' / ' + partnerText
        else if elternText = '' then
          elternText := partnerText;
        if elternText <> '' then SchreibeZeile('  Eltern: ' + elternText, '');
      end;
      gNamensZeile := '  ';
      gStrTextWert193 := referenz;
      Namgeb(0);

      if DataModule2.Suche(FEhen3, [personenNr]) then
        while not FEhen3.Eof do
        begin
          if FEhen3.FieldByName('Nummer').AsInteger <> personenNr then Break;
          if (Pos('Ehes', FEhen3.FieldByName('Verbind').AsString) > 0) or
             chkNichtehelich.Checked then
          begin
            partnerNr := FEhen3.FieldByName('Epnum').AsInteger;
            if Pos('Ehes', FEhen3.FieldByName('Verbind').AsString) > 0 then
              partnerText := '  oo '
            else
              partnerText := '  Partnerschaft: ';
            partnerText := partnerText + PersonenAnzeige(partnerNr);
            SchreibeZeile(Trim(partnerText), '');
            if (Trim(FEhen3.FieldByName('Sajahr').AsString) <> '') or
               (Trim(FEhen3.FieldByName('Saort').AsString) <> '') then
            begin
              partnerText := '  oo (S) ' +
                datumAusFeldern(FEhen3.FieldByName('Satag').AsString,
                  FEhen3.FieldByName('Samonat').AsString,
                  FEhen3.FieldByName('Sajahr').AsString) + ' ' +
                FEhen3.FieldByName('Saort').AsString;
              if chkTrauzeugen.Checked and
                 (Trim(FEhen3.FieldByName('Satrauz').AsString) <> '') then
                partnerText := partnerText + ' [TZ: ' +
                  FEhen3.FieldByName('Satrauz').AsString + ']';
              if chkQuellen.Checked and
                 (Trim(FEhen3.FieldByName('Saqu').AsString) <> '') then
                partnerText := partnerText + ' [' +
                  FEhen3.FieldByName('Saqu').AsString + ']';
              SchreibeZeile(Trim(partnerText), '');
            end;
            if (Trim(FEhen3.FieldByName('Hjahr').AsString) <> '') or
               (Trim(FEhen3.FieldByName('Hort').AsString) <> '') then
            begin
              partnerText := '  oo ' +
                datumAusFeldern(FEhen3.FieldByName('Htag').AsString,
                  FEhen3.FieldByName('Hmonat').AsString,
                  FEhen3.FieldByName('Hjahr').AsString) + ' ' +
                FEhen3.FieldByName('Hort').AsString;
              if chkTrauzeugen.Checked and
                 (Trim(FEhen3.FieldByName('Trauz').AsString) <> '') then
                partnerText := partnerText + ' [TZ: ' +
                  FEhen3.FieldByName('Trauz').AsString + ']';
              if chkQuellen.Checked and
                 (Trim(FEhen3.FieldByName('Hqu').AsString) <> '') then
                partnerText := partnerText + ' [' +
                  FEhen3.FieldByName('Hqu').AsString + ']';
              SchreibeZeile(Trim(partnerText), '');
            end;
            if (Pos('geschieden', FEhen3.FieldByName('Verbind').AsString) > 0) or
               (Pos('getrennt', FEhen3.FieldByName('Verbind').AsString) > 0) then
            begin
              if Pos('geschieden', FEhen3.FieldByName('Verbind').AsString) > 0 then
                partnerText := '  o-o '
              else
                partnerText := '  o|o ';
              partnerText := partnerText +
                datumAusFeldern(FEhen3.FieldByName('Schtag').AsString,
                  FEhen3.FieldByName('Schmonat').AsString,
                  FEhen3.FieldByName('Schjahr').AsString) + ' ' +
                FEhen3.FieldByName('Schort').AsString;
              if chkQuellen.Checked and
                 (Trim(FEhen3.FieldByName('Schqu').AsString) <> '') then
                partnerText := partnerText + ' [' +
                  FEhen3.FieldByName('Schqu').AsString + ']';
              SchreibeZeile(Trim(partnerText), '');
            end;
          end;
          FEhen3.Next;
        end;

      kinder.Clear;
      SammleKinder(soVater);
      SammleKinder(soMutter);
    end;
  finally
    kinder.Free;
    DataModule2.Sortiere(FPersonen5, soStandard);
  end;
end;

procedure TForm19.radMarkierungenLoeschenClick(Sender: TObject);
begin
  //005511C0: alle Selektions-CheckBoxen abwaehlen.
  chkIDs.Checked := False;
  chkQuellen.Checked := False;
  chkTexte.Checked := False;
  chkBeruf.Checked := False;
  chkBekenntnis.Checked := False;
  chkTodesursachen.Checked := False;
  chkAlphabetisch.Checked := False;
  chkAhnenschwund.Checked := False;
  chkAndereSchreibweise.Checked := False;
  chkDatensatzNr.Checked := False;
  chkNichtehelich.Checked := False;
  chkHofname.Checked := False;
  chkTaufpaten.Checked := False;
  chkTrauzeugen.Checked := False;
  chkLebensorte.Checked := False;
  chkBuergerorte.Checked := False;
  chkGrossbuchstaben.Checked := False;
  chkUID.Checked := False;
  chkLetzteAenderung.Checked := False;
end;

procedure TForm19.btnGenerationWenigerClick(Sender: TObject);
begin
  //005512D8: Positionszahl in edtGenerationen um 1 verkleinern (unter 1 nicht).
  if edtGenerationen.Text > '1' then
    edtGenerationen.Text := IntToStr(StrToInt(edtGenerationen.Text) - 1);
end;

procedure TForm19.bbtAbbruchClick(Sender: TObject);
begin
  //0055108C: Form19.Mode := 2 und Form1 anzeige neu aufbauen.
  { gForm19Zeiger ist hier Form19; Form1 global per gForm1Zeiger^. }
  Form19.Mode := 2;
  Form1.anzeigen;
end;

procedure TForm19.radAlleMarkierenClick(Sender: TObject);
begin
  //005510A8: alle Selektions-CheckBoxen anwaehlen.
  chkIDs.Checked := True;
  chkQuellen.Checked := True;
  chkTexte.Checked := True;
  chkBeruf.Checked := True;
  chkBekenntnis.Checked := True;
  chkTodesursachen.Checked := True;
  chkAlphabetisch.Checked := True;
  chkAhnenschwund.Checked := True;
  chkAndereSchreibweise.Checked := True;
  chkDatensatzNr.Checked := True;
  chkNichtehelich.Checked := True;
  chkHofname.Checked := True;
  chkTaufpaten.Checked := True;
  chkTrauzeugen.Checked := True;
  chkLebensorte.Checked := True;
  chkBuergerorte.Checked := True;
  chkGrossbuchstaben.Checked := True;
  chkUID.Checked := True;
  chkLetzteAenderung.Checked := True;
end;

procedure TForm19.btnGenerationMehrClick(Sender: TObject);
begin
  //0055137C: Positionszahl in edtGenerationen um 1 vergroessern.
  edtGenerationen.Text := IntToStr(StrToInt(edtGenerationen.Text) + 1);
end;

procedure TForm19.Namgeb(ANR: Integer);
var
  zeilenText: AnsiString;             //[ebp-8]  Zeilen-Builder (immer wieder ab gNamensZeile neu)
  zeilenRest: AnsiString;           //[ebp-14] Teilstueck der fertigen Zeile
  datumRoh: AnsiString;           //[ebp-30] Tag.Monat.Jahr vor der Normalisierung
  datumNormalisiert: AnsiString;          //[ebp-2C] Ergebnis von sub_00550DA0
  tagText, monatText, jahrText: AnsiString;   //Tag/Monat/Jahr der vier Datum-Bloecke
  ortText: AnsiString;           //Geb-/Tau-/Sterbe-/Begor(t)
  feldWert: AnsiString;           //freier Feldwert (Quelle, Quelleg/let/zeilenText, Taufpat...)
  feldText: AnsiString;           //Trim-Ergebnis der Gate-Felder
begin
  SicherstellenDaten;
  { (005513EC) Namgeb - Namenszeilen-Geoeffneteinfuegung: baut fuer die
    in Datenbank-Tabelle 9 (gemeinsame Persoentabelle) stehende Person
    aus gNamensZeile (Name Vornamen[, Beruf] (Von - Bis)) die einzelnen
    Ausgabeeintraege und haengt sie der Reihe nach in Table14 an; die
    Woerter (Ge-b-/Tau-/Sterbe-/Beginnorte) wandern zusaetzlich
    geordnet in gSortierteKekZeilen. }
  //005513EF-005513FF: Prolog: mov ecx,2Ch = 44; 2x(push 0) je Lauf =
  //88 Slots [ebp-4]..[ebp-160] Nullschleife (unterstuetzt verwaltete
  //Lokale), danach push ebx/esi. mov [ebp-4],edx kopiert den einzigen
  //Integer-Parameter (D2er Codegen: Parameter in EDX) - wird im letzten
  //Block als Gate benutzt (00551EE1). ANR heisst daher: Nummer/Flag des
  //Aufrufers (in unserer Quelle nicht belegt).
  //00551402-00551413: SEH-Frame (push ebp / push 551F6D / push fs:[eax] /
  //mov fs:[eax],esp); Handler 551F6D -> @HandleFinally. Der Finally-Koerper
  //00551F57-00551F73 raeumt die verwalteten Lokale (@LStrArrayClr
  //[ebp-160],57 = -160..-0E0) - hier als kommentarbewehrtes finally.
  try
    //00551416-0055141F: @LStrLAsg([ebp-8], gNamensZeile): Zeilen-Start.
    zeilenText := gNamensZeile;
    //00551424-0055144F: chkQuellen.GetChecked (ebx+2FC, vtbl+C4), test al;
    //je 005514AF ueberspringt den Qu.-Block. Quelle roh -> [ebp-10],
    //Trim -> [ebp-0C], cmp/jbe4: leer = Block aus.
    if chkQuellen.Checked and (Trim(FPersonen6.FieldByName('Quelle').AsString) <> '') then
    begin
      //00551457-005514A9: Table14.Append ([esi+0E0], vtbl+248 Post
      //später). CatN(3): Row := gvar + 'Qu.: ' (551F84) + Quelle;
      //SetAsString auf Table14Zeile ([esi+1E8], vtbl+0B0).
      zeilenRest := zeilenText + 'Qu.: ' + FPersonen6.FieldByName('Quelle').AsString;
      SchreibeAusgabe(zeilenRest, '');
    end;
    //005514AF-005515F6: Geburts-Block. Gate: ja 005514F5 (05 je) wenn
    //Trim(Table9Gebjahr.AsString) <> '' ODER Trim(Table9Gebort) <> ''
    //(005514CE/005514EF); leer = Sprung hinter den Block (00551679).
    feldText := Trim(FPersonen6.FieldByName('Gebjahr').AsString);
    if feldText = '' then
      feldText := Trim(FPersonen6.FieldByName('Gebort').AsString);
    if feldText <> '' then
    begin
      //005514F5-005515EE: CatN(5): datumRoh := Gebtag (894) + '.' (551FA0) +
      //Gebmonat (898) + '.' + Gebjahr (89C); sub_00550DA0 normalisiert,
      //dann CatN(3): zeilenText := zeilenText + normalisiertes Datum.
      tagText := FPersonen6.FieldByName('Gebtag').AsString;
      monatText := FPersonen6.FieldByName('Gebmonat').AsString;
      jahrText := FPersonen6.FieldByName('Gebjahr').AsString;
      datumRoh := tagText + '.' + monatText + '.' + jahrText;               //00551508-0055154D
      sub_00550DA0(datumRoh, datumNormalisiert);                       //00551553-00551568
      zeilenText := zeilenText + '* ' + datumNormalisiert;                          //00551563 (CatN-3)
      //00551570-0055158B: CatN(3): zeilenText := zeilenText + ' ' (551FAC) + Gebort (8A0).
      ortText := FPersonen6.FieldByName('Gebort').AsString;
      zeilenText := zeilenText + ' ' + ortText;
      //00551590-005515D0: erneut chkQuellen; wenn Quelleg (8E0) <> '',
      //dann CatN(4): zeilenText := zeilenText + ' [' (551FB8) + Quelleg + ']'.
      if chkQuellen.Checked and (Trim(FPersonen6.FieldByName('Quelleg').AsString) <> '') then
        zeilenText := zeilenText + ' [' + FPersonen6.FieldByName('Quelleg').AsString + ']';
      //005515F0-005515FD: Table14.Append; 005515FF-00551609:
      //Table14Zeile.SetAsString(zeilenText) (Destination [ebp-8], vtbl+0B0).
      SchreibeAusgabe(zeilenText, '');
    end;
    //00551679-00551761: Tauf-Block. Gate: Trim(Taufjahr 8AC) <> '' oder
    //Trim(Taufort 8B0) <> '' (00551694 ja 005516BF; 005516B9 jbe 00551876).
    feldText := Trim(FPersonen6.FieldByName('Taufjahr').AsString);
    if feldText = '' then
      feldText := Trim(FPersonen6.FieldByName('Taufort').AsString);
    if feldText <> '' then
    begin
      //005516BF-0055171E: CatN(5): datumRoh := Tauftag (8A4) + '.' (551FA0) +
      //Taufmonat (8A8) + '.' + Taufjahr (8AC) - die beiden ueberbleibenden
      //Stapel-Aerzte (gNamensZeile, '~ ' 551FDC) duerfen hier NICHT rein;
      //der Compiler balanciert den Stack selbst. Der Compiler hat die
      //Literalen vorher fuer das Ergebnis [ebp-74] gepusht.
      tagText := FPersonen6.FieldByName('Tauftag').AsString;
      monatText := FPersonen6.FieldByName('Taufmonat').AsString;
      jahrText := FPersonen6.FieldByName('Taufjahr').AsString;
      datumRoh := tagText + '.' + monatText + '.' + jahrText;
      sub_00550DA0(datumRoh, datumNormalisiert);                     //00551720-0055172B
      //00551725-00551730: CatN(3) mit ueberbleibenden (nicht balancierten)
      //Pushes von 005516BF/005516C5: zeilenText := gNamensZeile + '~ ' + datumNormalisiert.
      //(Original-Quirk: zeilenText wird damit NOCHMALS komplett neu aufgebaut,
      //nicht an die Geburtszeile angehaengt.)
      zeilenText := gNamensZeile + '~ ' + datumNormalisiert;
      //00551735-0055175E: CatN(3): zeilenText := zeilenText + ' ' (551FAC) + Taufort (8B0).
      ortText := FPersonen6.FieldByName('Taufort').AsString;
      zeilenText := zeilenText + ' ' + ortText;
      //00551763-005517D0: wenn chkQuellen und Trim(Quelle-let 8E4) <> '',
      //dann CatN(4): zeilenText := zeilenText + ' [' (551FB8) + Quelle-let + ']'.
      if chkQuellen.Checked and (Trim(FPersonen6.FieldByName('Quellet').AsString) <> '') then
        zeilenText := zeilenText + ' [' + FPersonen6.FieldByName('Quellet').AsString + ']';
      //005517D5-0055180F: Table14.Append + Zeile.SetAsString(zeilenText) + Post.
      SchreibeAusgabe(zeilenText, '');
      //00551805-00551873: wenn Trim(Taufort) <> '': gSortierteKekZeilen.Add(
      //  Taufort + #15 (551FD0) + gStrTextWert193 ) - Orts-Haenge-Gegner.
      if Trim(FPersonen6.FieldByName('Taufort').AsString) <> '' then
        gSortierteKekZeilen.Add(FPersonen6.FieldByName('Taufort').AsString + #15 + gStrTextWert193);
    end;
    //00551876-0055191A: Taufpatron-Block (chkTaufpaten, +318).
    if chkTaufpaten.Checked and (Trim(FPersonen6.FieldByName('Taufpat').AsString) <> '') then
    begin
      //005518B9-0055191A: Table14.Append; CatN(3): zeilenRest := gvar +
      //'TP: ' (551FE8) + Taufpat; SetAsString; Post.
      zeilenRest := gNamensZeile + 'TP: ' + FPersonen6.FieldByName('Taufpat').AsString;
      SchreibeAusgabe(zeilenRest, '');
    end;
    //00551920-00551BA9: Sterbe-Block. Gate: Trim(Stjahr 8C4) <> '' oder
    //Trim(Stort 8C8) <> '' (Sonst jbe 00551BC5 - Ende des Blocks).
    feldText := Trim(FPersonen6.FieldByName('Stjahr').AsString);
    if feldText = '' then
      feldText := Trim(FPersonen6.FieldByName('Stort').AsString);
    if feldText <> '' then
    begin
      //0055197E-005519F4: CatN(5): datumRoh := Sttag (8BC) + '.' (551FA0) +
      //Stmonat (8C0) + '.' + Stjahr (8C4); danach sub_00550DA0 -> [datumNormalisiert]
      //und CatN(3) mit ueberbleibenden Pushes (gvar, '+ ' 551FF8):
      //zeilenText := gNamensZeile + '+ ' + datumNormalisiert. (Quirk: zeilenText wird neu aufgebaut.)
      tagText := FPersonen6.FieldByName('Sttag').AsString;
      monatText := FPersonen6.FieldByName('Stmonat').AsString;
      jahrText := FPersonen6.FieldByName('Stjahr').AsString;
      datumRoh := tagText + '.' + monatText + '.' + jahrText;
      sub_00550DA0(datumRoh, datumNormalisiert);
      zeilenText := gNamensZeile + '+ ' + datumNormalisiert;
      //00551A12-00551A3B: CatN(3): zeilenText := zeilenText + ' ' (551FAC) + Stort (8C8).
      ortText := FPersonen6.FieldByName('Stort').AsString;
      zeilenText := zeilenText + ' ' + ortText;
      //00551A40-00551AAD: wenn chkTodesursachen (+310) und Trim(Todesurs 8CC) <> '',
      //dann CatN(4): zeilenText := zeilenText + ' (' (552004) + Todesurs + ')' (552010).
      if chkTodesursachen.Checked and (Trim(FPersonen6.FieldByName('Todesurs').AsString) <> '') then
        zeilenText := zeilenText + ' (' + FPersonen6.FieldByName('Todesurs').AsString + ')';
      //00551AB2-00551B1F: wenn chkQuellen und Trim(Quelles 8E8) <> '',
      //dann CatN(4): zeilenText := zeilenText + ' [' + Quelles + ']'.
      if chkQuellen.Checked and (Trim(FPersonen6.FieldByName('Quelles').AsString) <> '') then
        zeilenText := zeilenText + ' [' + FPersonen6.FieldByName('Quelles').AsString + ']';
      //00551B24-00551B4E: Table14.Append + Zeile.SetAsString(zeilenText) + Post.
      SchreibeAusgabe(zeilenText, '');
      //00551B54-00551BC2: wenn Trim(Stort) <> '': gSortierteKekZeilen.Add(
      //  Stort + #15 (551FD0) + gStrTextWert193 ).
      if Trim(FPersonen6.FieldByName('Stort').AsString) <> '' then
        gSortierteKekZeilen.Add(FPersonen6.FieldByName('Stort').AsString + #15 + gStrTextWert193);
    end;
    //00551BC5-00551DF5: Beginn-Block. Gate: Trim(Begjahr 8D8) <> '' oder
    //Trim(Begort 8DC) <> '' (jbe 00551DF8 = ueber Table14-Kommentar-Block).
    feldText := Trim(FPersonen6.FieldByName('Begjahr').AsString);
    if feldText = '' then
      feldText := Trim(FPersonen6.FieldByName('Begort').AsString);
    if feldText <> '' then
    begin
      //00551C23-00551C9F: CatN(5): datumRoh := Begtag (8D0) + '.' + Begmonat
      //(8D4) + '.' + Begjahr (8D8); danach sub_00550DA0 -> datumNormalisiert, dann
      //CatN(3) mit uebriggebliebenen Pushes (gvar, '# ' 55201C):
      //zeilenText := gNamensZeile + '# ' + datumNormalisiert. (Neu-Aufbau-Quirk wie beim Sterbe-Block.)
      tagText := FPersonen6.FieldByName('Begtag').AsString;
      monatText := FPersonen6.FieldByName('Begmonat').AsString;
      jahrText := FPersonen6.FieldByName('Begjahr').AsString;
      datumRoh := tagText + '.' + monatText + '.' + jahrText;
      sub_00550DA0(datumRoh, datumNormalisiert);
      zeilenText := gNamensZeile + '# ' + datumNormalisiert;
      //00551CB7-00551CE0: CatN(3): zeilenText := zeilenText + ' ' (551FAC) + Begort (8DC).
      ortText := FPersonen6.FieldByName('Begort').AsString;
      zeilenText := zeilenText + ' ' + ortText;
      //00551CE5-00551D52: wenn chkQuellen und Trim(Quelle-b 8EC) <> '',
      //dann CatN(4): zeilenText := zeilenText + ' [' + Quelle-b + ']'.
      if chkQuellen.Checked and (Trim(FPersonen6.FieldByName('Quelleb').AsString) <> '') then
        zeilenText := zeilenText + ' [' + FPersonen6.FieldByName('Quelleb').AsString + ']';
      //00551D57-00551D81: Table14.Append + Zeile.SetAsString(zeilenText) + Post.
      SchreibeAusgabe(zeilenText, '');
      //00551D87-00551DF5: wenn Trim(Begort) <> '': gSortierteKekZeilen.Add(
      //  Begort + #15 (551FD0) + gStrTextWert193 ).
      if Trim(FPersonen6.FieldByName('Begort').AsString) <> '' then
        gSortierteKekZeilen.Add(FPersonen6.FieldByName('Begort').AsString + #15 + gStrTextWert193);
    end;
    //00551DF8-00551E9C: Lebensort-Block (chkLebensorte, +320).
    if chkLebensorte.Checked and (Trim(FPersonen6.FieldByName('Lebensort').AsString) <> '') then
    begin
      //00551E3B-00551E9C: Table14.Append; CatN(3): zeilenRest := gvar +
      //'lebt(e) in ' (552028) + Lebensort; SetAsString; Post.
      zeilenRest := gNamensZeile + 'lebt(e) in ' + FPersonen6.FieldByName('Lebensort').AsString;
      SchreibeAusgabe(zeilenRest, '');
    end;
    //00551EA2-00551F27: Kommentar-Block (chkTexte, +304) - der einzige
    //Block, der ANR als Gate benutzt: if chkTexte AND Kommentar <> '' AND
    //ANR = 0, dann Append + Zeile := Kommentar (ohne Praefix gvar!) + Post.
    feldWert := PersonenfelderFuerAusgabe(FPersonen6.FieldByName('Kommentar').AsString,
      chkUID.Checked, chkLetzteAenderung.Checked);
    if feldWert <> '' then SchreibeAusgabe(feldWert, '');
    if chkTexte.Checked and (ANR = 0) then
    begin
      feldWert := SichtbarerKommentar(FPersonen6.FieldByName('Kommentar').AsString);
      if Trim(feldWert) <> '' then
      begin
        SchreibeAusgabe(feldWert, '');
      end;
    end;
    //00551F2D-00551F48: Breite-Abgleich Form1: DBMemo1.Width := Memo1.Width
    //(im Original gelesen via [0061DBD4] = Unit1.Form1-Haengliger).
    Form1.TextFrame.dbmKommentar.Width := Form1.BearbeitenFrame.memKommentar.Width;
  finally
    //00551F4F-00551F79: Epilog - xor eax,eax / restore frames (mov fs:[eax]
    //aus dem alten edx, die gepushten Frame-Dinger revidieren) - der
    //Finally-Koerper beginnt bei 00551F57: @LStrArrayClr([ebp-160], 57)
    //(edx = 57 = 0x39, wurde 00551F62 gezoegert) raeumt die verwalteten
    //Lokale [ebp-160]..[ebp-0E0]. Reines SEH-Aufraeumen: deshalb
    //comment- Kommentar, INHALTsleer pro KONVENTION.
  end;
end;

procedure TForm19.FormShow(Sender: TObject);
begin
  SicherstellenDaten;
  { 005587E0: Beim Aufmachen des Dialogs wird die erste Auswahl in
    der ComboBox uebernommen und Table29 ohne Index eroeffnet. }
  cmbListenart.ItemIndex := 0;
  DataModule2.Sortiere(FGedcomQuellen, soStandard);
end;

procedure TForm19.bbtFertigClick(Sender: TObject);
begin
  SicherstellenDaten;
  { 00558730: Nachfahren-Liste erzeugen, falls der Modus 'Nach'
    gesetzt ist. Bei alphabetischer Sortierung werden die beiden
    CheckBoxen zurueckgesetzt. }
  if gModus = 'Nach' then
    nachf;
  if Pos('alph', cmbListenart.Text) = 0 then
  begin
    chkAlphabetisch.Checked := False;
    chkAhnenschwund.Checked := False;
  end;
end;

procedure TForm19.Nachliste;
var
  nummernIndex, personenAnzahl, personenNr, kindNr: Integer;             //[ebp-4]/[-34]/[-14]/[-24]
  nameText, zusatzText, nummerBlock, zeilenText, filterText, nummer6: AnsiString; //[-28]/[-30]/[-58]/[-4C]
  bereitsAufgefuehrt: Boolean;

  procedure SammleKinder(ASortierung: TSortierung);
  var
    kindNummer: string;
    i: Integer;
    enthalten: Boolean;
  begin
    DataModule2.Sortiere(FPersonen5, ASortierung);
    if not DataModule2.Suche(FPersonen5, [personenNr]) then Exit;
    while not FPersonen5.Eof do
    begin
      if ASortierung = soVater then
      begin
        if FPersonen5.FieldByName('Vater').AsInteger <> personenNr then Break;
      end
      else if FPersonen5.FieldByName('Mutter').AsInteger <> personenNr then Break;
      kindNr := FPersonen5.FieldByName('Nummer').AsInteger;
      if (kindNr < 1) or (kindNr > 999999) then
        raise Exception.Create('Die Personennummer liegt ausserhalb des unterstuetzten Bereichs.');
      kindNummer := AHNHelpers.Zahl6(kindNr);
      enthalten := False;
      for i := 0 to Length(gStartNummerText) div 6 - 1 do
        if Copy(gStartNummerText, i * 6 + 1, 6) = kindNummer then
          enthalten := True;
      if not enthalten then
        gStartNummerText := gStartNummerText + kindNummer;
      FPersonen5.Next;
    end;
  end;
begin
  SicherstellenDaten;
  { (00552034..005571D4) Nachfahrenliste: verarbeitet die in
    gNummernKette abgelegte Nummernkette (6 Zeichen pro Nummer)
    und schreibt die Nachkommen in Table14 (0E0). Der Frame
    hat 246 verwaltete Slots, Handler 005571C4; der finally-
    Koerper raeumt nur Strings -> leerer finally. }
  try
    //0055205C-00552069: Table13 (0CC) mit Index 'ort_'.
    DataModule2.Sortiere(FOrte, soOrt);          //00552069
    //0055207F-005520A5: Anzahl der Nummern aus der Kette.
    personenAnzahl := Round(Length(gNummernKette) / 6);       //00552095
    if personenAnzahl > 0 then
    begin
      //005520B2-00552179: Nummer der nummernIndex-ten Person lesen,
      //FindKey in Table9 (9C), Jahresfilter wie ueblich.
      for nummernIndex := 1 to personenAnzahl do
      begin
        nummerBlock := Copy(gNummernKette, (nummernIndex - 1) * 6 + 1, 6); //005520CC
        personenNr := StrToInt(nummerBlock);                           //005520D4
        DataModule2.Suche(FPersonen6, [personenNr]);              //005520F3
        if gJahresFilter > 1 then                      //00552100
        begin
          filterText := jahrFilterText(gJahresFilter);    //00552138
          FPersonen6.Filter := filterText;        //0055214A
          FPersonen6.Filtered := True;         //0055215C
          Form1.AdresseFrame.dbeTelefon.Color := $FFFF;                //00552174 (7B4)
        end;
        if not DataModule2.Suche(FPersonen6, [personenNr]) then
          Continue;
        Inc(gPersonenZaehler);
        //00552195-005521D3: chkAhnenschwund markiert Person mit '#'
        //im Suchstring gSuchKette.
        sub_00550AB8(personenNr, nummer6);
        bereitsAufgefuehrt := chkAhnenschwund.Checked and
          (Pos(nummer6 + '#', gSuchKette) > 0);
        if bereitsAufgefuehrt then
        begin
        FAusgabeZeilen.Append;
        FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';
        FAusgabeZeilen.Post;
        //0055220B-0055237F: Namenszeile aufbauen.
        FAusgabeZeilen.Append;                    //00552213
        zusatzText := '';                                 //0055221B
        if chkAndereSchreibweise.Checked and
           (Trim(FPersonen6.FieldByName('Namex').AsString) <> '') then //00552230/[-51]
          zusatzText := '[' + FPersonen6.FieldByName('Namex').AsString + '] '; //00552278
        if chkGrossbuchstaben.Checked then                     //0055228D
        begin
          sub_00550BFC(FPersonen6.FieldByName('Name').AsString, nameText); //005522A5
          zeilenText := nameText + zusatzText + ' ' +
            FPersonen6.FieldByName('Vornamen').AsString;       //005522D0 (@LStrCatN 4)
        end
        else
          zeilenText := FPersonen6.FieldByName('Name').AsString + zusatzText + ' ' +
            FPersonen6.FieldByName('Vornamen').AsString;       //0055230D
        //00552312-0055237F: ' s. ' + 6-stellige Nummer
        //aus dem Suchstring gSuchKette anhaengen.
        sub_00550AB8(personenNr, nummer6);
        zeilenText := zeilenText + ' s. ' + Copy(gSuchKette,
          Pos(nummer6, gSuchKette) + 7, 10); //0055236D
        FAusgabeZeilen.FieldByName('Zeile').AsString := Trim(zeilenText); //0055237F
        //00552385-005523DA: laufende Nummer in Nm (1EC)
        //schreiben und den Suchstring gSuchKette um '#'
        //und die formatierte Nummer ergaenzern.
        FAusgabeZeilen.FieldByName('Nm').AsString := gStrTextWert192 + '.' + IntToStr(nummernIndex); //005523AF
        FAusgabeZeilen.Post;                       //005523D4
        end;
        //005523E1-00552467: Suchstring mit '#' und der
        //10-stelligen Nummer (Format '%10s') erweitern.
        sub_00550AB8(personenNr, nummer6);
        gSuchKette := gSuchKette + nummer6 + '#' +
          Format('%10s', [gStrTextWert192 + '.' + IntToStr(nummernIndex)]) + '*';
        if not bereitsAufgefuehrt then
        begin
        gAktuellePersonNr := personenNr;                            //00552479
        FAusgabeZeilen.Append;
        FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';
        FAusgabeZeilen.Post;
        //005524B0-005525DA: Namenszeile (wie oben, aber
        //mit Nm/Zeile der fortlaufenden Nummer).
        zusatzText := '';                                  //005524B3
        if chkAndereSchreibweise.Checked and
           (Trim(FPersonen6.FieldByName('Namex').AsString) <> '') then
          zusatzText := '[' + FPersonen6.FieldByName('Namex').AsString + '] '; //00552522
        if chkGrossbuchstaben.Checked then
        begin
          sub_00550BFC(FPersonen6.FieldByName('Name').AsString, nameText);
          zeilenText := nameText + ' ' + zusatzText +
            FPersonen6.FieldByName('Vornamen').AsString;        //0055258C
        end
        else
          zeilenText := FPersonen6.FieldByName('Name').AsString + ' ' + zusatzText +
            FPersonen6.FieldByName('Vornamen').AsString;
        //005525DA-005528F7: [ID: ...], [DS: ...], Religion,
        //Beruf und Geburts-/Tauf-/Sterbedaten der Person.
        if chkIDs.Checked and
           (Trim(FPersonen6.FieldByName('IDNR').AsString) <> '') then
          zeilenText := zeilenText + ' [ID: ' + FPersonen6.FieldByName('IDNR').AsString + ']'; //00552763
        if chkDatensatzNr.Checked then
          zeilenText := zeilenText + ' [DS: ' + IntToStr(personenNr) + ']';  //005527A8
        FAusgabeZeilen.Append;
        FAusgabeZeilen.FieldByName('Zeile').AsString := Trim(zeilenText);
        FAusgabeZeilen.FieldByName('Nm').AsString := gStrTextWert192 + '.' + IntToStr(nummernIndex);
        FAusgabeZeilen.Post;
        end;
        //00552900-005532FF: Vater/Mutter (Index 'vat'/'mut')
        //und Namgeb (005513EC) fuer Elternzeilen.
        DataModule2.Sortiere(FPersonen6, soVater);          //0055293F
        if DataModule2.Suche(FPersonen6, [personenNr]) then
          Namgeb(FPersonen6.FieldByName('Vater').AsInteger);    //005528F7
        DataModule2.Sortiere(FPersonen6, soMutter);          //00552987
        if DataModule2.Suche(FPersonen6, [personenNr]) then
          Namgeb(FPersonen6.FieldByName('Mutter').AsInteger);   //00552AB2
        DataModule2.Sortiere(FPersonen6, soStandard);
        DataModule2.Suche(FPersonen6, [personenNr]);
        //005532FF-00554C54: Ehen der Person aus Table15 (46C).
        //Je nach Verbind (49C) werden 'oo (S) ', 'oo ',
        //'oo (K) ' (HK), 'o-o ', 'o|o ' und 'oo : ' als
        //Zeilen in Table14 geschrieben, mit Datum, Ort,
        //Trauzeugen (TZ:) und Quellen in '[...]'.
        gNamensZeile := '';                            //00553406
        if (Pos('Ehes', FEhen3.FieldByName('Verbind').AsString) > 0) or
           chkNichtehelich.Checked then                       //00553430/00553442
        begin
          FAusgabeZeilen.Append;                   //00553450
          FAusgabeZeilen.FieldByName('Zeile').AsString := ' ';     //00553464
          FAusgabeZeilen.Post;                     //00553474
          //0055347A-005534AD: Suchstring um '*' und die
          //6-stellige Epnummer erweitern.
          sub_00550AB8(FEhen3.FieldByName('Epnum').AsInteger, nummer6);
          gEheKetten := gEheKetten + nummer6 + '*';    //005534AD
          if (Trim(FEhen3.FieldByName('Sajahr').AsString) <> '') or
             (Trim(FEhen3.FieldByName('Saort').AsString) <> '') then //0055350E/0055353B
          begin
            if Pos('Ehe', FEhen3.FieldByName('Verbind').AsString) > 0 then
            begin
              zusatzText := 'oo (S) ' +
                datumAusFeldern(FEhen3.FieldByName('Satag').AsString,
                  FEhen3.FieldByName('Samonat').AsString,
                  FEhen3.FieldByName('Sajahr').AsString) + ' ' +
                FEhen3.FieldByName('Saort').AsString;      //005535CC/005535DD
              if chkHofname.Checked and
                 (Trim(FEhen3.FieldByName('Satrauz').AsString) <> '') then
                zusatzText := zusatzText + ' [TZ: ' +
                  FEhen3.FieldByName('Satrauz').AsString + ']'; //0055385F
              FAusgabeZeilen.FieldByName('Zeile').AsString := zusatzText;
              FAusgabeZeilen.Post;
            end
            else
            begin
              //005538B3-00553E73: 'oo ' mit Tauf-/Geburtsdaten
              //des Ehepartners und Quellen.
              zusatzText := 'oo ' +
                datumAusFeldern(FEhen3.FieldByName('Satag').AsString,
                  FEhen3.FieldByName('Samonat').AsString,
                  FEhen3.FieldByName('Sajahr').AsString) + ' ' +
                FEhen3.FieldByName('Saort').AsString;
              if chkHofname.Checked and
                 (Trim(FEhen3.FieldByName('Satrauz').AsString) <> '') then
                zusatzText := zusatzText + ' [TZ: ' +
                  FEhen3.FieldByName('Satrauz').AsString + ']'; //00553E14
              FAusgabeZeilen.FieldByName('Zeile').AsString := zusatzText;
              FAusgabeZeilen.Post;
            end;
          end;
          //00553E73-00554002: HK-Kennung -> 'oo (K) '.
          if FEhen3.FieldByName('Htag').AsString = 'HK' then //00553BAC
          begin
            FAusgabeZeilen.Append;
            FAusgabeZeilen.FieldByName('Zeile').AsString := 'oo (K) ' +
              datumAusFeldern(FEhen3.FieldByName('Htag').AsString,
                FEhen3.FieldByName('Hmonat').AsString,
                FEhen3.FieldByName('Hjahr').AsString) + ' ' +
              FEhen3.FieldByName('Hort').AsString;          //00553B6A/00553D30
            FAusgabeZeilen.Post;
          end
          else if Trim(FEhen3.FieldByName('Hjahr').AsString) <> '' then
          begin
            FAusgabeZeilen.Append;
            FAusgabeZeilen.FieldByName('Zeile').AsString := 'oo ' +
              FEhen3.FieldByName('Hjahr').AsString + ' ' +
              FEhen3.FieldByName('Hort').AsString;          //00553BB6
            FAusgabeZeilen.Post;
          end;
          //00553F50-00554002: Scheidung 'o-o ' und
          //getrennt 'o|o ' aus Schtag/Schmonat/Schjahr.
          if Pos('geschieden', FEhen3.FieldByName('Verbind').AsString) > 0 then
          begin
            FAusgabeZeilen.Append;
            FAusgabeZeilen.FieldByName('Zeile').AsString := 'o-o ' +
              datumAusFeldern(FEhen3.FieldByName('Schtag').AsString,
                FEhen3.FieldByName('Schmonat').AsString,
                FEhen3.FieldByName('Schjahr').AsString) + ' ' +
              FEhen3.FieldByName('Schort').AsString;        //00553F42/00553FCA
            FAusgabeZeilen.Post;
          end;
          if Pos('getrennt', FEhen3.FieldByName('Verbind').AsString) > 0 then
          begin
            FAusgabeZeilen.Append;
            FAusgabeZeilen.FieldByName('Zeile').AsString := 'o|o ' +
              datumAusFeldern(FEhen3.FieldByName('Schtag').AsString,
                FEhen3.FieldByName('Schmonat').AsString,
                FEhen3.FieldByName('Schjahr').AsString) + ' ' +
              FEhen3.FieldByName('Schort').AsString;        //00556019/00554261
            FAusgabeZeilen.Post;
          end;
        end;
        FPersonen6.Next;                        //005532E5
        //00554C22-0055673D: Stammliste (Stamm) - die Vorfahren
        //der Nachkommen werden mit '      '-eingerueckten
        //Ehe-/Geburtszeilen und 'Nichtehelich: ' ergaenzt.
        DataModule2.Suche(FPersonen6, [personenNr]);                //00554C3E
        gGenerationsText := '';                             //00554C4F
        //00554C59-00554D29: Ehepartner-Vergleich ueber
        //Vater/Mutter (7A8/7AC) und Table15Nummer (46C).
        if (UpperCase(FPersonen6.FieldByName('Geschlecht').AsString) = 'M') then
        begin
          DataModule2.Sortiere(FPersonen6, soVater);        //00554D33
          if DataModule2.Suche(FPersonen6, [personenNr]) then
            Namgeb(FPersonen6.FieldByName('Vater').AsInteger);  //00554DFC
        end
        else
        begin
          DataModule2.Sortiere(FPersonen6, soMutter);        //00554D29
          if DataModule2.Suche(FPersonen6, [personenNr]) then
            Namgeb(FPersonen6.FieldByName('Mutter').AsInteger);
        end;
        DataModule2.Sortiere(FPersonen6, soStandard);
        DataModule2.Suche(FPersonen6, [personenNr]);
        Namgeb(personenNr);
        FEhen2.Open;
        DataModule2.Sortiere(FEhen2, soNummer);
        //005555E3-00555CAB: Ehen im Stamm-Modus mit
        //'oo (S) ', 'oo (K) ', 'oo ', 'o-o ', 'o|o ' und
        //'eingebrueckten' Varianten ('      oo (K) ' etc.).
        if Pos('Ehes', FEhen3.FieldByName('Verbind').AsString) > 0 then //005559E5
        begin
          FAusgabeZeilen.Append;
          FAusgabeZeilen.FieldByName('Zeile').AsString := 'oo (S) ' +
            datumAusFeldern(FEhen3.FieldByName('Satag').AsString,
              FEhen3.FieldByName('Samonat').AsString,
              FEhen3.FieldByName('Sajahr').AsString) + ': ' +
            FEhen3.FieldByName('Saort').AsString;          //00555659/005555E3
          FAusgabeZeilen.Post;
        end;
        if FEhen3.FieldByName('Htag').AsString = 'HK' then //00555B6F
        begin
          FAusgabeZeilen.Append;
          FAusgabeZeilen.FieldByName('Zeile').AsString := '      oo (K) ' +
            FEhen3.FieldByName('Hjahr').AsString + ': ' +
            FEhen3.FieldByName('Hort').AsString;           //00555AD0
          FAusgabeZeilen.Post;
        end;
        if Pos('ande', FEhen3.FieldByName('Verbind').AsString) > 0 then //00555E30
        begin
          FAusgabeZeilen.Append;
          FAusgabeZeilen.FieldByName('Zeile').AsString := 'oo : ' +
            FEhen3.FieldByName('Hjahr').AsString + ' ' +
            FEhen3.FieldByName('Hort').AsString;           //00556398
          FAusgabeZeilen.Post;
        end;
        if Pos('geschieden', FEhen3.FieldByName('Verbind').AsString) > 0 then
        begin
          FAusgabeZeilen.Append;
          FAusgabeZeilen.FieldByName('Zeile').AsString := '      o-o ' +
            datumAusFeldern(FEhen3.FieldByName('Schtag').AsString,
              FEhen3.FieldByName('Schmonat').AsString,
              FEhen3.FieldByName('Schjahr').AsString) + ': ' +
            FEhen3.FieldByName('Schort').AsString;          //00555F17/00555F40
          FAusgabeZeilen.Post;
        end;
        //00556947-00556FA1: 'Nichtehelich: ' mit Nummern aus
        //Table (98, Index 'num') und 'vat'/'mut'.
        if Trim(FPersonen6.FieldByName('Namex').AsString) <> '' then
        begin
          FAusgabeZeilen.Append;
          FAusgabeZeilen.FieldByName('Zeile').AsString := 'Nichtehelich: ' +
            FPersonen6.FieldByName('Namex').AsString;           //00556947
          FAusgabeZeilen.Post;
        end;
        DataModule2.Sortiere(FPersonen6, soStandard);
        DataModule2.Suche(FPersonen6, [personenNr]);                //00556A20
        DataModule2.Sortiere(FPersonen6, soVater);           //00556AB3
        if DataModule2.Suche(FPersonen6, [personenNr]) then
          Namgeb(FPersonen6.FieldByName('Vater').AsInteger);
        DataModule2.Sortiere(FPersonen6, soStandard);
        DataModule2.Suche(FPersonen6, [personenNr]);
        if not bereitsAufgefuehrt then
        begin
          SammleKinder(soVater);
          SammleKinder(soMutter);
        end;
      end;
    end;
  finally
    DataModule2.Sortiere(FPersonen5, soStandard);
    //00556FA1-005571C3: aeusserer Frame raeumt nur verwaltete
    //Slots (@LStrArrayClr/@LStrClr) - gemaess KONVENTION als
    //leerer finally dokumentiert (Handler 005571C4 ->
    //@HandleFinally, Resume 005571C9 -> 00556FA1).
  end;
end;


end.
