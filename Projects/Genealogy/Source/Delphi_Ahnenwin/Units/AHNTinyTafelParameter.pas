unit AHNTinyTafelParameter;

{-------------------------------------------------------------------------------
  AHNTinyTafelParameter (formerly Unit22) - TOKBottomDlg, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit22.pas and the original resource
  Source\Projects_AhnenWin\OKBottomDlg.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, Grids, DB;

type
  TOKBottomDlg = class(TForm)
  published
    Bevel2: TBevel; //2F0
    Label1: TLabel; //2F4
    Label2: TLabel; //2F8
    Label3: TLabel; //2FC
    Label4: TLabel; //300
    Label5: TLabel; //304
    Label6: TLabel; //308
    Label7: TLabel; //30C
    Label8: TLabel; //310
    Label9: TLabel; //314
    Label10: TLabel; //318
    Label11: TLabel; //31C
    Label12: TLabel; //320
    Label13: TLabel; //324
    Label14: TLabel; //328
    Edit1: TEdit; //32C
    Edit2: TEdit; //330
    Edit3: TEdit; //334
    Edit4: TEdit; //338
    Edit5: TEdit; //33C
    Edit6: TEdit; //340
    Edit7: TEdit; //344
    Edit8: TEdit; //348
    Edit9: TEdit; //34C
    Edit10: TEdit; //350
    Edit11: TEdit; //354
    Edit12: TEdit; //358
    Edit13: TEdit; //35C
    Edit14: TEdit; //360
    SpeedButton1: TSpeedButton; //364
    SpeedButton2: TSpeedButton; //368
    procedure SpeedButton2Click(Sender: TObject); //0054F568
    procedure SpeedButton1Click(Sender: TObject); //0054E0D4
  end;

var
  Form22: TOKBottomDlg;

implementation

{$R ..\Forms\TinyTafelParameter.DFM}

uses
  AHNHauptfenster, AHNDatenmodul, AHNZentralerBericht, AHNDruckvorschau, AHNGlobals;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TOKBottomDlg.SpeedButton2Click(Sender: TObject);
begin
  Close;
end;

procedure TOKBottomDlg.SpeedButton1Click(Sender: TObject);
var
  durchlaufZaehler: Integer;                     //[ebp-1C] = 1 (Durchlauf-Zaehler, 1..3)
  fortschrittIndex: Integer;                      //ESI = 0 (Fortschritt: IntToStr(fortschrittIndex div 2))
  gruppenZaehler: Integer;                   //[ebp-20] = 0 (Gezaehlte Gruppen, 'Z  '-Zeile)
  personenNummer: Integer;                       //EBX = Table9Nummer (874) je Satz
  sMax, sMin: AnsiString;            //[ebp-0C] '9999' / [ebp-10] '0000'
  textA, textB: AnsiString;                //[ebp-14]/[ebp-18] geleert
  alterName, aktuellerName: AnsiString;            //[ebp-4]/[ebp-8] vorheriger/aktueller Name
  textPuffer1, textPuffer2: AnsiString;          //[ebp-0B0]/[ebp-0B4] sdx/ucase-Temps
  zeilenText: AnsiString;                  //[ebp-0AC] @LStrCatN(11)-Ergebnis
begin
  { (0054E0D4) OK-Schalter des Tiny-Tafel-Dialogs: die zehn Eingabezeilen
    werden mit den Praefixen 'N ' (Edit1), 'A ' (Edit2..6), 'T ' (Edit7)
    und 'S ' (Edit8..10) in die vorher geleerte Table14 geschrieben,
    gefolgt von 'F AHNENWIN 5.1'. Danach wird Table9 (Index 'namgeb')
    dreimal durchlaufen: die Geburts-/Tauf-/Sterbe-/Beginn-Daten und die
    Ehe-Eintraege aus Table15 liefern Jahr-Minimum/Maximum und die
    zugehoerigen Orte; gleiche Namen werden zu einer Zeile
    'sdx(Name) ' + Jahr:Jahr + '  ' + ucase(Name) + '\Ort/Ort'
    zusammengefasst. Der erste Durchlauf zaehlt die Gruppen ('Z  '),
    die beiden anderen schreiben sie. Zum Schluss 'W ' + Datum und
    QuickReport-Vorschau (in der Kompatibilitaetsschicht ausgelassen). }
  //0054E0D7-0054E0F3: mov ecx,25 = 37 -> 75 Slots [ebp-4]..[ebp-12C]
  //Nullschleife, push ecx/ebx/esi, Self nach EBX; SEH-Frame
  //(push 54F431), Handler 54F431 -> @HandleFinally.
  try
    //0054E0F6-0054E100: durchlaufZaehler ([ebp-1C]) := 1, gruppenZaehler ([ebp-20]) := 0.
    durchlaufZaehler := 1;                                         //0054E0F6
    gruppenZaehler := 0;                                       //0054E100
    //0054E102-0054E14A: Table14 [0E0] Open/Close/EmptyTable/Open;
    //Table15 [0E8].Open.
    DataModule2.Table14.Open;                          //0054E10F
    DataModule2.Table14.Close;                         //0054E121
    DataModule2.Table14.EmptyTable;                    //0054E133
    DataModule2.Table14.Open;                          //0054E145
    DataModule2.Table15.Open;                          //0054E157
    //0054E15C-0054E167: Screen.Cursor := crHourGlass (dx=0FFF5).
    Screen.Cursor := crHourGlass;
    //0054E16C-0054E177: INNERER Exception-Frame (push 54F001,
    //Handler 54F001 -> @HandleFinally); der Quelltext-try beginnt
    //erst danach.
    try
      //0054E17A-0054E1A4: sMax := '9999' (54F44C), sMin := '0000'
      //(54F45C), textA/textB := '' und ESI := 0.
      sMax := '9999';                                  //0054E182
      sMin := '0000';                                  //0054E18F
      textA := '';                                        //0054E197
      textB := '';                                        //0054E19F
      fortschrittIndex := 0;                                        //0054E1A4 (ESI)
      //0054E1A6-0054E222: Edit1 (32C): wenn Trim(Text) <> '',
      //Table14.Append, Zeile (1E8) := 'N ' (54F46C) + Text, Post.
      if Trim(Edit1.Text) <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E1D2
        DataModule2.Table14Zeile.AsString := 'N ' + Edit1.Text; //0054E1F0 (@LStrCat3)
        DataModule2.Table14.Post;                      //0054E21C
      end;
      //0054E222-0054E293: Edit2 (330) mit 'A ' (54F478).
      if Edit2.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E243
        DataModule2.Table14Zeile.AsString := 'A ' + Edit2.Text; //0054E261
        DataModule2.Table14.Post;                      //0054E28D
      end;
      //0054E293-0054E304: Edit3 (334) mit 'A '.
      if Edit3.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E2B4
        DataModule2.Table14Zeile.AsString := 'A ' + Edit3.Text; //0054E2D2
        DataModule2.Table14.Post;                      //0054E2FE
      end;
      //0054E304-0054E375: Edit4 (338) mit 'A '.
      if Edit4.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E325
        DataModule2.Table14Zeile.AsString := 'A ' + Edit4.Text; //0054E343
        DataModule2.Table14.Post;                      //0054E36F
      end;
      //0054E375-0054E3E6: Edit5 (33C) mit 'A ' (54F478).
      if Edit5.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E396
        DataModule2.Table14Zeile.AsString := 'A ' + Edit5.Text; //0054E3B4 (@LStrCat3)
        DataModule2.Table14.Post;                      //0054E3E0
      end;
      //0054E3E6-0054E457: Edit6 (340) mit 'A '.
      if Edit6.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E407
        DataModule2.Table14Zeile.AsString := 'A ' + Edit6.Text; //0054E425
        DataModule2.Table14.Post;                      //0054E451
      end;
      //0054E457-0054E4C8: Edit7 (344) mit 'T ' (54F484).
      if Edit7.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E478
        DataModule2.Table14Zeile.AsString := 'T ' + Edit7.Text; //0054E496
        DataModule2.Table14.Post;                      //0054E4C2
      end;
      //0054E4C8-0054E5C2: Edit8 (348), Edit9 (34C), Edit10 (350)
      //je mit 'S ' (54F490).
      if Edit8.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E4E9
        DataModule2.Table14Zeile.AsString := 'S ' + Edit8.Text; //0054E50D
        DataModule2.Table14.Post;                      //0054E539
      end;
      if Edit9.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E566
        DataModule2.Table14Zeile.AsString := 'S ' + Edit9.Text; //0054E58D
        DataModule2.Table14.Post;                      //0054E5BC
      end;
      if Edit10.Text <> '' then
      begin
        DataModule2.Table14.Append;                    //0054E5E9
        DataModule2.Table14Zeile.AsString := 'S ' + Edit10.Text; //0054E610
        DataModule2.Table14.Post;                      //0054E63F
      end;
      //0054E645-0054E64A: der Dialog schliesst sich (Original ruft
      //Close ueber die globale Instanz [0061EFF4]).
      Close;                                           //0054E64A
      //0054E64F-0054E68A: Abschluss-Kennzeile der Eingabe-Phase.
      DataModule2.Table14.Append;                      //0054E65C
      DataModule2.Table14Zeile.AsString := 'F AHNENWIN 5.1'; //0054E675 (54F49C)
      DataModule2.Table14.Post;                        //0054E68A
      //0054E690-0054E697: Form1.Label19 (+404) mit 'Tiny-Tafel erstellen'.
      Form1.Label19.Caption := 'Tiny-Tafel erstellen';  //0054E6A2 (54F4B4)
      Form1.lab18ein;                                  //0054E6AE
      //0054E6B3-0054E6C5: Table9.IndexName := 'namgeb' (54F4D4).
      DataModule2.Table9.IndexName := 'namgeb';        //0054E6C5
      //0054E6CA-0054EFAB: drei Durchlaeufe (durchlaufZaehler = 1..3). Der erste
      //zaehlt die Gruppen nur, die beiden anderen schreiben die Zeilen.
      repeat
        //0054E6CA-0054E6EF: Jahr-Grenzen und Ortspaare zuruecksetzen.
        sMax := '9999';                                //0054E6D2
        sMin := '0000';                                //0054E6DF
        textA := '';                                      //0054E6E7
        textB := '';                                      //0054E6EF
        //0054E6F4-0054E74A: Table9.First; Saetze mit leerem Namen
        //werden NUR AM ANFANG des Durchlaufs uebersprungen (Quirk).
        DataModule2.Table9.First;                      //0054E701
        while (not DataModule2.Table9.EOF) and
              (Trim(DataModule2.Table9Name.AsString) = '') do
          DataModule2.Table9.Next;                     //0054E708
        if not DataModule2.Table9.EOF then
        begin
          alterName := DataModule2.Table9Name.AsString;     //0054E74C -> [ebp-4]
          while not DataModule2.Table9.EOF do
          begin
            //0054E766-0054E793: Fortschrittsanzeige (esi div 2).
            Inc(fortschrittIndex);                                  //0054E766
            Form1.Label18.Caption := IntToStr(fortschrittIndex div 2); //0054E77B (+400)
            Form1.Label18.Refresh;                     //0054E7A0
            personenNummer := DataModule2.Table9Nummer.AsInteger;  //0054E7B7 -> EBX (874)
            aktuellerName := DataModule2.Table9Name.AsString;   //0054E7B9 -> [ebp-8]
            //0054E7D4-0054E8D3: bei Namenswechsel wird die abgeschlossene
            //Gruppe (wenn sie Datumsbereich UND Ortspaar hat) geschrieben
            //bzw. im ersten Durchlauf nur gezaehlt.
            if aktuellerName <> alterName then
            begin
              if ((sMax < '9999') or (sMin > '0000')) and
                 ((textA <> '') or (textB <> '')) then
              begin
                if durchlaufZaehler > 1 then
                begin
                  //0054E82D-0054E888: @LStrCatN(11), Push-Reihenfolge
                  //= sdx + ' ' + sMax + ':' + sMin + '  ' + ucase +
                  //'\' + textA + '/' + textB (sMax haelt das MINIMUM,
                  //sMin das MAXIMUM - vertauschte Namen wie in Unit20).
                  Form1.sdx(aktuellerName, textPuffer1);              //0054E83D -> [ebp-0B0]
                  Form1.ucase(aktuellerName, textPuffer2);            //0054E86D -> [ebp-0B4]
                  zeilenText := textPuffer1 + ' ' + sMax + ':' + sMin + '  ' +
                          textPuffer2 + '\' + textA + '/' + textB; //0054E88E (@LStrCatN)
                  DataModule2.Table14.Append;         //0054E81B
                  DataModule2.Table14Zeile.AsString := zeilenText; //0054E8AD
                  DataModule2.Table14.Post;           //0054E8C2
                end
                else
                  Inc(gruppenZaehler);                         //0054E8CA
              end;
              alterName := aktuellerName;                            //0054E8CD (@LStrLAsg)
              sMax := '9999';                          //0054E8E0
              sMin := '0000';                          //0054E8ED
              textA := '';                                //0054E8F5
              textB := '';                                //0054E8FD
            end;
            //0054E902-0054E9F0: Geburtsjahr (89C) / Geburtsort (8A0).
            //sMin speichert das groesste, sMax das kleinste Jahr; die
            //jeweiligen Orte wandern nach textB bzw. textA (Namen vertauscht).
            if (DataModule2.Table9Gebort.AsString <> '') and
               (DataModule2.Table9Gebjahr.AsString <> '') then
            begin
              if DataModule2.Table9Gebjahr.AsString > sMin then
              begin
                sMin := DataModule2.Table9Gebjahr.AsString; //0054E974
                textB := DataModule2.Table9Gebort.AsString;    //0054E989
              end;
              if DataModule2.Table9Gebjahr.AsString < sMax then
              begin
                sMax := DataModule2.Table9Gebjahr.AsString; //0054E9C6
                textA := DataModule2.Table9Gebort.AsString;    //0054E9DB
              end;
            end;
            //0054E9F0-0054EADE: Taufjahr (8AC) / Taufort (8B0).
            if (DataModule2.Table9Taufort.AsString <> '') and
               (DataModule2.Table9Taufjahr.AsString <> '') then
            begin
              if DataModule2.Table9Taufjahr.AsString > sMin then
              begin
                sMin := DataModule2.Table9Taufjahr.AsString; //0054EA62
                textB := DataModule2.Table9Taufort.AsString;    //0054EA77
              end;
              if DataModule2.Table9Taufjahr.AsString < sMax then
              begin
                sMax := DataModule2.Table9Taufjahr.AsString; //0054EAB4
                textA := DataModule2.Table9Taufort.AsString;    //0054EAC9
              end;
            end;
            //0054EADE-0054EBCC: Sterbejahr (8C4) / Sterbeort (8C8).
            if (DataModule2.Table9Stort.AsString <> '') and
               (DataModule2.Table9Stjahr.AsString <> '') then
            begin
              if DataModule2.Table9Stjahr.AsString > sMin then
              begin
                sMin := DataModule2.Table9Stjahr.AsString;   //0054EB50
                textB := DataModule2.Table9Stort.AsString;      //0054EB65
              end;
              if DataModule2.Table9Stjahr.AsString < sMax then
              begin
                sMax := DataModule2.Table9Stjahr.AsString;   //0054EBA2
                textA := DataModule2.Table9Stort.AsString;      //0054EBB7
              end;
            end;
            //0054EBCC-0054ECBA: Beginnjahr (8D8) / Beginnort (8DC).
            if (DataModule2.Table9Begort.AsString <> '') and
               (DataModule2.Table9Begjahr.AsString <> '') then
            begin
              if DataModule2.Table9Begjahr.AsString > sMin then
              begin
                sMin := DataModule2.Table9Begjahr.AsString;  //0054EC3E
                textB := DataModule2.Table9Begort.AsString;     //0054EC53
              end;
              if DataModule2.Table9Begjahr.AsString < sMax then
              begin
                sMax := DataModule2.Table9Begjahr.AsString;  //0054EC90
                textA := DataModule2.Table9Begort.AsString;     //0054ECA5
              end;
            end;
            //0054ECBA-0054ECE3: die Ehe-Eintraege der Person in Table15
            //finden (FindKey([personenNummer]) mit Variant-Temp [ebp-0FC], Typbyte 0
            //= varEmpty statt varInteger - Quirk ohne sichtbare Wirkung).
            if DataModule2.Table15.FindKey([personenNummer]) then
            begin
              if DataModule2.Table15Nummer.AsInteger = personenNummer then //0054EEF2
              repeat
                //0054ECEE-0054EDDC: Hjahr (47C) / Hort (480).
                if (DataModule2.Table15Hort.AsString <> '') and
                   (DataModule2.Table15Hjahr.AsString <> '') then
                begin
                  if DataModule2.Table15Hjahr.AsString > sMin then
                  begin
                    sMin := DataModule2.Table15Hjahr.AsString; //0054ED60
                    textB := DataModule2.Table15Hort.AsString;    //0054ED75
                  end;
                  if DataModule2.Table15Hjahr.AsString < sMax then
                  begin
                    sMax := DataModule2.Table15Hjahr.AsString; //0054EDB2
                    textA := DataModule2.Table15Hort.AsString;    //0054EDC7
                  end;
                end;
                //0054EDDC-0054EECA: Sajahr (490) / Saort (494).
                if (DataModule2.Table15Saort.AsString <> '') and
                   (DataModule2.Table15Sajahr.AsString <> '') then
                begin
                  if DataModule2.Table15Sajahr.AsString > sMin then
                  begin
                    sMin := DataModule2.Table15Sajahr.AsString; //0054EE4E
                    textB := DataModule2.Table15Saort.AsString;    //0054EE63
                  end;
                  if DataModule2.Table15Sajahr.AsString < sMax then
                  begin
                    sMax := DataModule2.Table15Sajahr.AsString; //0054EEA0
                    textA := DataModule2.Table15Saort.AsString;    //0054EEB5
                  end;
                end;
                DataModule2.Table15.Next;                     //0054EED7
              until DataModule2.Table15.EOF or
                    (DataModule2.Table15Nummer.AsInteger <> personenNummer); //0054EF04
            end;
            //0054EF0C-0054EF19: naechster Personensatz (der EOF-Test
            //steht wieder am Schleifenkopf 0054EF1E).
            DataModule2.Table9.Next;                        //0054EF19
          end;
        end;
        //0054EF38-0054EF9E: nur im ERSTEN Durchlauf wird die Anzahl
        //der gruppierten Namen als 'Z  '-Zeile eingetragen.
        if durchlaufZaehler = 1 then
        begin
          DataModule2.Table14.Append;                    //0054EF4B
          DataModule2.Table14Zeile.AsString := 'Z  ' + IntToStr(gruppenZaehler); //0054EF6F (54F520)
          DataModule2.Table14.Post;                      //0054EF9E
        end;
        Inc(durchlaufZaehler);                                       //0054EFA4
      until durchlaufZaehler = 3;                                    //0054EFAB
      //0054EFB1-0054EFE0: Fortschritts-Labels ausblenden und
      //Tabellen zurueckschalten.
      Form1.Label18.Visible := False;                    //0054EFC0
      Form1.Label19.Visible := False;                    //0054EFD4
      Form1.tabenab;                                     //0054EFE0
    finally
      //0054EFF2-0054F006: der innere Finally-Koerper setzt nur den
      //Cursor zurueck (TScreen [0061EC3C], xor edx,edx -> crDefault).
      Screen.Cursor := crDefault;                        //0054EFFB
    end;
    //Resume-Punkt 0054F008 hinter dem inneren Frame: Abschlusszeile
    //und Vorbereitung der QuickReport-Vorschau.
    DataModule2.Table14.Append;                        //0054F015
    //0054F01A-0054F047: 'W ' + FormatDateTime('dd mmm yyyy', Date)
    //(Datum via call Date / fstp qword [esp]).
    DataModule2.Table14Zeile.AsString :=
      'W ' + FormatDateTime('dd mmm yyyy', Date);      //0054F04C (54F52C/54F540)
    DataModule2.Table14.Post;                          //0054F076
    DataModule2.Table14.Close;                         //0054F08C
    //0054F08E-0054F1A5: Form15 auf die fertige Tabelle 14 umstellen -
    //dieselbe Konfiguration wie in Unit1/Unit3 (nur hier ohne
    //QRDBText2.DataField-Zuweisung).
    Form15.QuickRep1.DataSet := DataModule2.Table14;    //0054F09B
    Form15.QRDBText1.DataSet := DataModule2.Table14;    //0054F0B4
    PByte(Integer(Form15.QRDBText1)+$0E0)^ := 0;        //0054F0CC (vtbl+0E0, edx=0)
    Form15.QRMemo1.Lines.Clear;                        //0054F0F8 ([310]+258, vtbl+44)
    Form15.QRDBText1.DataField := 'zeile';             //0054F10D (54F54C)
    Form15.QRDBText1.Font.Size := 10;                  //0054F127
    Form15.QRDBText2.DataSet := nil;                   //0054F13B
    Form15.QRDBText1.Left := 10;                       //0054F152
    Form15.QRDBText1.Width := 258;                     //0054F169 (mov edx,258)
    Form15.QRDBText1.Enabled := True;                  //0054F17F (vtbl+64, dl=1)
    Form15.QRDBText2.Left := 0;                        //0054F191
    Form15.QRDBText2.Width := 0;                       //0054F1A5
    Form15.QRLabel1.Caption := gStrWert1;          //0054F1BF
    Form15.QRLabel3.Caption := 'Tiny-Tafel';           //0054F1D6 (54F55C)
    Form15.QRBand1.Height := 20;                       //0054F1ED (mov edx,20)
    if gUntertitel <> '' then                        //0054F1FA
      Form15.QRLabel2.Caption := gUntertitel;        //0054F211
    DataModule2.Table14.Open;                          //0054F223
    Form15.QuickRep1.Page.Columns := 1;                //0054F240
    //0054F245-0054F288: Hilfscontrols ausblenden.
    Form15.QRShape3.Hide;                              //0054F252
    Form16.Button9.Hide;                               //0054F264 (+358)
    Form16.SpeedButton1.Hide;                          //0054F276 (+350)
    Form16.Label5.Hide;                                //0054F288 (+35C)
    //0054F28D-0054F2A8: OnPreview auf Form1.showpreview; die
    //Kompatibilitaetsschicht kennt weder Event noch Preview-Methode.
    { Form15.QuickRep1.OnPreview := Form1.showpreview }
    { Form15.QuickRep1.Preview; - die Vorschau ist in der
      Kompatibilitaetsschicht nicht implementiert. }
    //0054F2BD-0054F305: nach der Vorschau wird nur ein Teil der
    //Controls wieder eingeblendet - Form16.SpeedButton1 (+350) bleibt
    //ausgeblendet (Original-Quirk).
    Form15.QRBand1.Height := 37;                       //0054F2CF
    Form15.QRShape3.Show;                              //0054F2E1
    Form16.Button9.Show;                               //0054F2F3
    Form16.Label5.Show;                                //0054F305
  finally
    //0054F30A-0054F440: aeusserer Frame-Abbau (xor eax / 3x pop /
    //mov fs:[eax],edx), Resume-Push 54F43B. Der aeussere
    //Finally-Koerper 0054F317-0054F430 raeumt ausschliesslich
    //verwaltete Slots auf: @LStrArrayClr([ebp-12C],12),
    //([ebp-0F4],22), @LStrClr([ebp-9C]), ([ebp-98]),
    //@LStrArrayClr([ebp-94],2), @LStrClr([ebp-8C]),
    //@LStrArrayClr([ebp-88],2), @LStrClr([ebp-80]),
    //@LStrArrayClr([ebp-7C],2), @LStrClr([ebp-74]),
    //@LStrArrayClr([ebp-70],2), @LStrClr([ebp-68]),
    //@LStrArrayClr([ebp-64],2), @LStrClr([ebp-5C]),
    //@LStrArrayClr([ebp-58],2), @LStrClr([ebp-50]),
    //@LStrArrayClr([ebp-4C],2), @LStrClr([ebp-44]),
    //@LStrArrayClr([ebp-40],2), @LStrClr([ebp-38]),
    //@LStrArrayClr([ebp-34],2), @LStrClr([ebp-2C]),
    //@LStrClr([ebp-28]), @LStrClr([ebp-24]),
    //@LStrArrayClr([ebp-18],6) - reines SEH-Aufraeumen, deshalb
    //kommentarbewehrter leerer finally (KONVENTION).
    //Handler 54F431 -> @HandleFinally, Rueckweg 54F436 -> 0054F317,
    //Epilog 0054F43B-0054F440.
  end;
end;


end.
