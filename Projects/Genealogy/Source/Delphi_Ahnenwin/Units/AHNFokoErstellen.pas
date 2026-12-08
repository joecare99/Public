unit AHNFokoErstellen;

{-------------------------------------------------------------------------------
  AHNFokoErstellen (formerly Unit20) - TForm20, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit20.pas and the original resource
  Source\Projects_AhnenWin\Form20.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, DBCtrls, Buttons, Forms, Controls, Grids, DB, AHNDatenmodul;

type
  TForm20 = class(TForm)
  published
    panDaten: TPanel; //2F0
    lblVerein: TLabel; //2F4
    lblMitgliedsnummer: TLabel; //2F8
    lkcVerein: TDBLookupComboBox; //2FC
    edtMitgliedsnummer: TEdit; //300
    bbtFertig: TBitBtn; //304
    bbtAbbruch: TBitBtn; //308
    procedure BitBtn2Click(Sender: TObject); //005CC5CC
    procedure BitBtn1Click(Sender: TObject); //005CC5DC
    procedure dblookupcombobox1Click(Sender: TObject); //005CC5A4
    procedure FormActivate(Sender: TObject); //005CC5B0
  end;

var
  Form20: TForm20;

implementation

{$R ..\Forms\FokoErstellen.DFM}

uses
  AHNHauptfenster, AHNFokoBearbeiten;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm20.BitBtn2Click(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TForm20.BitBtn1Click(Sender: TObject);
var
  oldNum: Integer;                   //[ebp-20] Table1Nummer (534) merken
  total, i, n: Integer;              //[ebp-28]/[ebp-24]/ESI RecordCounts und Zaehler
  prozentText: AnsiString;                   //[ebp-2C] Prozent-Text
  jahrMin, jahrMax: AnsiString;          //[ebp-10]/[ebp-18] '9999' / '    '
  gruppenSchluessel: AnsiString;                  //[ebp-0C] Name+Ort als Gruppen-Schluessel
  nameText, ortText: AnsiString;           //[ebp-4]/[ebp-8] letzter Name/Ort
  jahrText, jahrText2: AnsiString;               //[ebp-14]/[ebp-1C] gemerkte Jahr-Schlusswerte
begin
  { (005CC5DC) FOKO-Datei erzeugen: aus allen Table1-Personen und den
    Table5-Eheeintraegen werden die Orts-/Zeit-Paare in Table21
    (FOKO-Rohdaten) geschrieben; danach fasst eine zweite Schleife
    gleiche Name+Ort-Kombinationen zusammen und schreibt das Ergebnis
    in Table20 (FOKO-Datei), inkl. Land/PLZ/Territorium aus Table13. }
  //005CC5DF-005CC5F2: mov ecx,31 = 49 -> 99 Slots [ebp-4]..[ebp-18C]
  //Nullschleife, push ebx/esi; gDataModuleZeiger (DataModule2) nach EBX.
  //005CC5F5-005CC5FE: SEH-Frame (push 5CD672), Handler 5CD672 ->
  //@HandleFinally; Finally-Koerper 005CD644-005CD671 raeumt nur
  //verwaltete Slots (siehe unten).
  try
    //005CC601-005CC608: Form1.Refresh ([0061DBD4] = Form1).
    Form1.Refresh;
    //005CC60D-005CC61A: Nummer der aktuellen Person merken (vtbl+58).
    oldNum := DataModule2.Table1Nummer.AsInteger;
    //005CC61D-005CC63B: Table13.Open, IndexName := '' (xor edx,edx).
    DataModule2.Table13.Open;                          //005CC632
    DataModule2.Table13.IndexName := '';               //005CC634
    //005CC639-005CC69C: Table20 [158] und Table21 [198] leeren:
    //Open/Close/EmptyTable/Open; danach Table21.IndexName := 'NamOrt'.
    DataModule2.Table20.Open;                          //005CC641
    DataModule2.Table20.Close;                         //005CC64E
    DataModule2.Table20.EmptyTable;                    //005CC65B
    DataModule2.Table20.Open;                          //005CC668
    DataModule2.Table21.Open;                          //005CC675
    DataModule2.Table21.Close;                         //005CC682
    DataModule2.Table21.EmptyTable;                    //005CC68F
    DataModule2.Table21.Open;                          //005CC69C
    DataModule2.Table21.IndexName := 'NamOrt';         //005CC6AE (5CD688)
    //005CC6B3-005CC6BE: Screen.Cursor := crHourGlass (dx=0FFF5).
    Screen.Cursor := crHourGlass;
    //005CC6C3-005CC726: Table1.First und Fortschritts-UI.
    DataModule2.Table1.First;                          //005CC6C8
    Form1.lab18ein;                                    //005CC6D4
    Form1.Label18.Caption := '0 %';                    //005CC6EB (5CD698)
    Form1.Label18.Refresh;                             //005CC6F0
    Form1.Label19.Caption := 'FOKO erstellen       ';  //005CC714 (5CD6A4)
    Form1.Label19.Refresh;                             //005CC726
    //005CC72B-005CC740: total := Table1.RecordCount (vtbl+14C), i := 0,
    //Sprung zum Schleifenkopf 005CCFA3 (doppelter EOF-Test).
    total := DataModule2.Table1.RecordCount;           //005CC738
    i := 0;                                            //005CC73D
    while not DataModule2.Table1.EOF do
    begin
      //005CC745-005CC791: Fortschritt Round(i/total*100) (fild/fild/
      //fdivp/fmul 100:Single/@ROUND) -> IntToStr + ' %' (5CD6C8)
      //-> Label18.Caption + Refresh.
      prozentText := IntToStr(Round(i / total * 100)) + ' %';  //005CC745-005CC76A
      Form1.Label18.Caption := prozentText;                    //005CC77F
      Form1.Label18.Refresh;                           //005CC791
      //005CC796-005CC8D1: Geburtsort-Zeile. Gate: Name (540) getrimmt
      //nicht leer UND <> 'NN' (5CD6D4), Gebort (560) und Gebjahr (55C)
      //getrimmt nicht leer; Append in Table21 und Name/Religion/Ort/
      //Jahr; Post.
      if (Trim(DataModule2.Table1Name.AsString) <> '') and
         (DataModule2.Table1Name.AsString <> 'NN') and
         (Trim(DataModule2.Table1Gebort.AsString) <> '') and
         (Trim(DataModule2.Table1Gebjahr.AsString) <> '') then
      begin
        DataModule2.Table21.Append;                    //005CC82A
        DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CC852
        DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CC875
        DataModule2.Table21Ort.AsString := DataModule2.Table1Gebort.AsString; //005CC898
        DataModule2.Table21Zeit.AsString := DataModule2.Table1Gebjahr.AsString; //005CC8BB
        DataModule2.Table21.Post;                      //005CC8CB
      end;
      //005CC8D1-005CC9C4: Taufort-Zeile (570/56C), ohne 'NN'-Test.
      if (Trim(DataModule2.Table1Taufort.AsString) <> '') and
         (Trim(DataModule2.Table1Taufjahr.AsString) <> '') then
      begin
        DataModule2.Table21.Append;                    //005CC923
        DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CC945
        DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CC968
        DataModule2.Table21Ort.AsString := DataModule2.Table1Taufort.AsString; //005CC98B
        DataModule2.Table21Zeit.AsString := DataModule2.Table1Taufjahr.AsString; //005CC9AE
        DataModule2.Table21.Post;                      //005CC9BE
      end;
      //005CC9C4-005CCADB: Sterbeort-Zeile (588/584).
      if (Trim(DataModule2.Table1Stort.AsString) <> '') and
         (Trim(DataModule2.Table1Stjahr.AsString) <> '') then
      begin
        DataModule2.Table21.Append;                    //005CCA22
        DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CCA4A
        DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CCA73
        DataModule2.Table21Ort.AsString := DataModule2.Table1Stort.AsString; //005CCA9C
        DataModule2.Table21Zeit.AsString := DataModule2.Table1Stjahr.AsString; //005CCAC5
        DataModule2.Table21.Post;                      //005CCAD5
      end;
      //005CCADB-005CCBFE: Beginnort-Zeile (59C/598).
      if (Trim(DataModule2.Table1Begort.AsString) <> '') and
         (Trim(DataModule2.Table1Begjahr.AsString) <> '') then
      begin
        DataModule2.Table21.Append;                    //005CCB45
        DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CCB6D
        DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CCB96
        DataModule2.Table21Ort.AsString := DataModule2.Table1Begort.AsString; //005CCBBF
        DataModule2.Table21Zeit.AsString := DataModule2.Table1Begjahr.AsString; //005CCBE8
        DataModule2.Table21.Post;                      //005CCBF8
      end;
      //005CCBFE-005CCF81: Table5 [80] - RecordCount nach ESI holen
      //(vtbl+14C) und genau n-mal denselben Satz verarbeiten: das
      //Original hat in dieser Schleife KEIN Table5.Next (Quirk).
      n := DataModule2.Table5.RecordCount;              //005CCC0E
      if n > 0 then
      begin
        while n > 0 do
        begin
          //005CCC18-005CCD3B: Heiratsort (424/420).
          if (Trim(DataModule2.Table5Hort.AsString) <> '') and
             (Trim(DataModule2.Table5Hjahr.AsString) <> '') then
          begin
            DataModule2.Table21.Append;                //005CCC82
            DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CCCAA
            DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CCCD3
            DataModule2.Table21Ort.AsString := DataModule2.Table5Hort.AsString; //005CCCFC
            DataModule2.Table21Zeit.AsString := DataModule2.Table5Hjahr.AsString; //005CCD25
            DataModule2.Table21.Post;                  //005CCD35
          end;
          //005CCD3B-005CCE5E: Saeuglings-/Taufort (438/434).
          if (Trim(DataModule2.Table5Saort.AsString) <> '') and
             (Trim(DataModule2.Table5Sajahr.AsString) <> '') then
          begin
            DataModule2.Table21.Append;                //005CCDA5
            DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CCDCD
            DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CCDF6
            DataModule2.Table21Ort.AsString := DataModule2.Table5Saort.AsString; //005CCE1F
            DataModule2.Table21Zeit.AsString := DataModule2.Table5Sajahr.AsString; //005CCE48
            DataModule2.Table21.Post;                  //005CCE58
          end;
          //005CCE5E-005CCF81: Schulort (450/44C).
          if (Trim(DataModule2.Table5Schort.AsString) <> '') and
             (Trim(DataModule2.Table5Schjahr.AsString) <> '') then
          begin
            DataModule2.Table21.Append;                //005CCEC8
            DataModule2.Table21Name.AsString := DataModule2.Table1Name.AsString; //005CCEF0
            DataModule2.Table21Bekenn.AsString := DataModule2.Table1Religion.AsString; //005CCF19
            DataModule2.Table21Ort.AsString := DataModule2.Table5Schort.AsString; //005CCF42
            DataModule2.Table21Zeit.AsString := DataModule2.Table5Schjahr.AsString; //005CCF6B
            DataModule2.Table21.Post;                  //005CCF7B
          end;
          Dec(n);                                      //005CCF81
        end;
      end;
      //005CCF88-005CCFA3: Zaehler erhoehen und Table1.Next; der
      //Schleifenkopf prueft EOF erneut (005CCFA3/005CCFAF).
      Inc(i);                                          //005CCF88
      DataModule2.Table1.Next;                         //005CCF90
    end;
    //005CCFB5-005CD025: Gruppierungsphase. Table21.First; die
    //Jahr-Grenzen starten mit '9999' (5CD6E0) und vier Leerzeichen
    //(5CD6F0); der Schluessel ist Name + Ort (Cat3, [ebp-0C]).
    DataModule2.Table21.First;                         //005CCFBD
    jahrMin := '9999';                                   //005CCFCA
    jahrMax := '    ';                                   //005CCFD7
    gruppenSchluessel := DataModule2.Table21Name.AsString +
            DataModule2.Table21Ort.AsString;           //005CD013 (@LStrCat3)
    DataModule2.Table13.IndexName := 'ort_';           //005CD025 (5CD700)
    //005CD02A-005CD438: Schleife ueber Table21 (doppelter EOF-Test
    //005CD429/005CD438).
    while not DataModule2.Table21.EOF do
    begin
      nameText := DataModule2.Table21Name.AsString;       //005CD0A9 -> [ebp-4]
      ortText := DataModule2.Table21Ort.AsString;         //005CD0B9 -> [ebp-8]
      //005CD03F-005CD096: aktueller Schluessel Name+Ort ([ebp-124],
      //@LStrCat) mit dem gemerkten gruppenSchluessel vergleichen.
      if (DataModule2.Table21Name.AsString +
          DataModule2.Table21Ort.AsString) = gruppenSchluessel then
      begin
        //005CD0E9-005CD184: gleiche Gruppe - Jahr (Zeit, 1A8)
        //getrimmt nicht leer: kleiner als '9999' -> neues Minimum,
        //groesser als '    ' -> neues Maximum. Die Namen sind im
        //Original vertauscht (jahrMin startet hoch, jahrMax niedrig).
        if (Trim(DataModule2.Table21Zeit.AsString) <> '') and
           (DataModule2.Table21Zeit.AsString < jahrMin) then
          jahrMin := DataModule2.Table21Zeit.AsString;   //005CD10C
        if (Trim(DataModule2.Table21Zeit.AsString) <> '') and
           (DataModule2.Table21Zeit.AsString > jahrMax) then
          jahrMax := DataModule2.Table21Zeit.AsString;   //005CD174
      end
      else
      begin
        //005CD189-005CD2B9: Gruppenwechsel - zuerst die abgeschlossene
        //Gruppe nach Table20 schreiben.
        DataModule2.Table20.Append;                    //005CD191
        DataModule2.Table20NAME.AsString := nameText;     //005CD1A3 ([168])
        DataModule2.Table20BEKENN.AsString := DataModule2.Table21Bekenn.AsString; //005CD1CC ([16C])
        DataModule2.Table20ORT.AsString := ortText;       //005CD1DF ([178])
        //005CD1E5-005CD283: den Ortsnamen in Table13 (Index 'ort_')
        //nachschlagen und Land/PLZ/Bundesland uebernehmen.
        if DataModule2.Table13.FindKey([ortText]) then
        begin
          DataModule2.Table20STAAT.AsString := DataModule2.Table13Land.AsString; //005CD231 ([170] <- A4C)
          DataModule2.Table20PLZ_KZ.AsString := DataModule2.Table13PLZ.AsString; //005CD25A ([174] <- A48)
          DataModule2.Table20TER.AsString := DataModule2.Table13Bland.AsString;  //005CD283 ([17C] <- A58)
        end;
        DataModule2.Table20VON.AsString := jahrMin;      //005CD296 ([184])
        DataModule2.Table20BIS.AsString := jahrMax;      //005CD2A9 ([188])
        DataModule2.Table20.Post;                      //005CD2B9
        //005CD2BF-005CD406: fuer die NEUE Gruppe Name/Ort merken,
        //Jahr-Grenzen zuruecksetzen und aus dem aktuellen Satz neu
        //setzen (Minimum/Maximum wie oben).
        nameText := DataModule2.Table21Name.AsString;     //005CD2CC
        ortText := DataModule2.Table21Ort.AsString;       //005CD2DC
        jahrMin := '9999';                               //005CD2E7
        jahrMax := '    ';                               //005CD2F4
        if (Trim(DataModule2.Table21Zeit.AsString) <> '') and
           (DataModule2.Table21Zeit.AsString < jahrMin) then
          jahrMin := DataModule2.Table21Zeit.AsString;   //005CD349
        if (Trim(DataModule2.Table21Zeit.AsString) <> '') and
           (DataModule2.Table21Zeit.AsString > jahrMax) then
          jahrMax := DataModule2.Table21Zeit.AsString;   //005CD3B6
        //005CD3B9-005CD3F0: neuen Schluessel Name+Ort bauen und die
        //Jahr-Grenzen in [ebp-14]/[ebp-1C] sichern (die werden beim
        //letzten Satz nach der Schleife benutzt).
        gruppenSchluessel := DataModule2.Table21Name.AsString +
                DataModule2.Table21Ort.AsString;       //005CD3F0 (@LStrCat3)
        jahrText := jahrMin;                                   //005CD3FB
        jahrText2 := jahrMax;                                  //005CD406
      end;
      DataModule2.Table21.Next;                        //005CD40B
    end;
    //005CD43E-005CD58E: die letzte Gruppe (die nach der Schleife
    //noch nicht geschrieben wurde) nach Table20 - diesmal mit den
    //gesicherten Jahr-Grenzen [ebp-14]/[ebp-1C].
    nameText := DataModule2.Table21Name.AsString;         //005CD44B
    ortText := DataModule2.Table21Ort.AsString;           //005CD45B
    DataModule2.Table20.Append;                        //005CD466
    DataModule2.Table20NAME.AsString := nameText;         //005CD478
    DataModule2.Table20BEKENN.AsString := DataModule2.Table21Bekenn.AsString; //005CD4A1
    DataModule2.Table20ORT.AsString := ortText;           //005CD4B4
    if DataModule2.Table13.FindKey([ortText]) then
    begin
      DataModule2.Table20STAAT.AsString := DataModule2.Table13Land.AsString; //005CD506
      DataModule2.Table20PLZ_KZ.AsString := DataModule2.Table13PLZ.AsString; //005CD52F
      DataModule2.Table20TER.AsString := DataModule2.Table13Bland.AsString;  //005CD558
    end;
    DataModule2.Table20VON.AsString := jahrText;             //005CD56B ([184])
    DataModule2.Table20BIS.AsString := jahrText2;            //005CD57E ([188])
    DataModule2.Table20.Post;                          //005CD58E
    //005CD594-005CD5B6: Table21 wird nochmals geleert (Open/Close/
    //EmptyTable) - als Arbeitstabelle fuer die spaetere Bearbeitung.
    DataModule2.Table21.Open;                          //005CD59C
    DataModule2.Table21.Close;                         //005CD5A9
    DataModule2.Table21.EmptyTable;                    //005CD5B6
    //005CD5BB-005CD5E8: Cursor zurueck, Fortschritts-Labels ausblenden.
    Screen.Cursor := crDefault;                        //005CD5C4
    Form1.Label18.Hide;                                //005CD5D6
    Form1.Label19.Hide;                                //005CD5E8
    //005CD5ED-005CD60A: zur gemerkten Person zurueckkehren
    //(FindKey(Table1, [oldNum]) mit Variant-Temp, Typbyte 0 statt
    //varInteger - Quirk ohne sichtbare Wirkung).
    DataModule2.Table1.FindKey([oldNum]);              //005CD60A
    //005CD60F-005CD617: Table21.First.
    DataModule2.Table21.First;                         //005CD617
    //005CD61C-005CD625: Form21.ShowModal (vtbl+E8, Präzedenz
    //Unit1.FOKODateieditieren1Click 005FC6C3).
    Form21.ShowModal;                                  //005CD625
    //005CD62B-005CD632: Form1.anzeigen.
    Form1.anzeigen;                                    //005CD632
  finally
    //005CD637-005CD67E: Frame abbauen + Finally-Koerper 005CD644-005CD671
    //(@LStrArrayClr([ebp-188],15), ([ebp-144],47), ([ebp-1C],7)) -
    //reines SEH-Aufraeumen, kommentarbewehrter leerer finally (KONVENTION);
    //Epilog 005CD679-005CD67E.
  end;
end;

procedure TForm20.dblookupcombobox1Click(Sender: TObject);
begin
  { The field for the name gets the input.  The original uses
    SetActiveControl, which is private in Delphi 9. }
  edtMitgliedsnummer.SetFocus;
end;

procedure TForm20.FormActivate(Sender: TObject);
begin
  lkcVerein.ListSource := DataModule2.DataSource19;
end;


end.
