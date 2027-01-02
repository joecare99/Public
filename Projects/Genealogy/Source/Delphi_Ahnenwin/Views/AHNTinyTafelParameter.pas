unit AHNTinyTafelParameter;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, Grids, DB,
  AHNTextHint;

type
  TOKBottomDlg = class(TForm)
  private
    FAusgabeZeilen: TDataSet;
    FEhen3: TDataSet;
    FPersonen6: TDataSet;
  published
    bvlWert2: TBevel; //2F0
    lblName: TLabel; //2F4
    lblAnschrift1: TLabel; //2F8
    lblAnschrift2: TLabel; //2FC
    lblAnschrift3: TLabel; //300
    lblAnschrift4: TLabel; //304
    lblAnschrift5: TLabel; //308
    lblTelinternat: TLabel; //30C
    lblMail1: TLabel; //310
    lblMail2: TLabel; //314
    lblMail3: TLabel; //318
    lblDF220Param: TLabel; //31C
    lblText1: TLabel; //320
    lblText2: TLabel; //324
    lblText3: TLabel; //328
    edtName: TTextHintEdit; //32C
    edtVorname: TTextHintEdit; //330
    edtWert3: TTextHintEdit; //334
    edtWert4: TTextHintEdit; //338
    edtWert5: TTextHintEdit; //33C
    edtWert6: TTextHintEdit; //340
    edtWert7: TTextHintEdit; //344
    edtWert8: TTextHintEdit; //348
    edtWert9: TTextHintEdit; //34C
    edtWert10: TTextHintEdit; //350
    edtWert11: TTextHintEdit; //354
    edtWert12: TTextHintEdit; //358
    edtWert13: TTextHintEdit; //35C
    edtWert14: TTextHintEdit; //360
    sbtFertig: TSpeedButton; //364
    sbtAbbruch: TSpeedButton; //368
    procedure sbtAbbruchClick(Sender: TObject); //0054F568
    procedure sbtFertigClick(Sender: TObject); //0054E0D4
  public
    procedure BindeDaten(AAusgabeZeilen, AEhen3, APersonen6: TDataSet);
  end;

var
  Form22: TOKBottomDlg;

implementation

{$R ..\Forms\TinyTafelParameter.DFM}

uses
  AHNHauptfenster, AHNDatenmodul, AHNDruckvorschau, AHNGlobals,
  AHNTinyTafelVorschau, AHNHelpers, AHNProgrammUIStrings, AHNTabellenLeerlauf;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TOKBottomDlg.BindeDaten(AAusgabeZeilen, AEhen3,
  APersonen6: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
  FEhen3 := AEhen3;
  FPersonen6 := APersonen6;
end;

procedure TOKBottomDlg.sbtAbbruchClick(Sender: TObject);
begin
  Close;
end;

procedure TOKBottomDlg.sbtFertigClick(Sender: TObject);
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
    gefolgt von 'F ' und dem Programmnamen. Danach wird Table9 (Index 'namgeb')
    dreimal durchlaufen: die Geburts-/Tauf-/Sterbe-/Beginn-Daten und die
    Ehe-Eintraege aus Table15 liefern Jahr-Minimum/Maximum und die
    zugehoerigen Orte; gleiche Namen werden zu einer Zeile
    'sdx(Name) ' + Jahr:Jahr + '  ' + ucase(Name) + '\Ort/Ort'
    zusammengefasst. Der erste Durchlauf zaehlt die Gruppen ('Z  '),
    die beiden anderen schreiben sie. Zum Schluss 'W ' + Datum und
    interne Tiny-Tafel-Vorschau. }
  //0054E0D7-0054E0F3: mov ecx,25 = 37 -> 75 Slots [ebp-4]..[ebp-12C]
  //Nullschleife, push ecx/ebx/esi, Self nach EBX; SEH-Frame
  //(push 54F431), Handler 54F431 -> @HandleFinally.
  if FAusgabeZeilen = nil then
    BindeDaten(DataModule2.AusgabeZeilenDataSet, DataModule2.Ehen3DataSet,
      DataModule2.Personen6DataSet);
  BeginneProgrammarbeit;
  try
    //0054E0F6-0054E100: durchlaufZaehler ([ebp-1C]) := 1, gruppenZaehler ([ebp-20]) := 0.
    durchlaufZaehler := 1;                                         //0054E0F6
    gruppenZaehler := 0;                                       //0054E100
    //0054E102-0054E14A: Table14 [0E0] Open/Close/EmptyTable/Open;
    //Table15 [0E8].Open.
    FAusgabeZeilen.Open;                          //0054E10F
    FAusgabeZeilen.Close;                         //0054E121
    DataModule2.LeereTabelle(FAusgabeZeilen);                    //0054E133
    FAusgabeZeilen.Open;                          //0054E145
    FEhen3.Open;                          //0054E157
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
      if Trim(edtName.Text) <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E1D2
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'N ' + edtName.Text; //0054E1F0 (@LStrCat3)
        FAusgabeZeilen.Post;                      //0054E21C
      end;
      //0054E222-0054E293: Edit2 (330) mit 'A ' (54F478).
      if edtVorname.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E243
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'A ' + edtVorname.Text; //0054E261
        FAusgabeZeilen.Post;                      //0054E28D
      end;
      //0054E293-0054E304: Edit3 (334) mit 'A '.
      if edtWert3.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E2B4
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'A ' + edtWert3.Text; //0054E2D2
        FAusgabeZeilen.Post;                      //0054E2FE
      end;
      //0054E304-0054E375: Edit4 (338) mit 'A '.
      if edtWert4.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E325
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'A ' + edtWert4.Text; //0054E343
        FAusgabeZeilen.Post;                      //0054E36F
      end;
      //0054E375-0054E3E6: Edit5 (33C) mit 'A ' (54F478).
      if edtWert5.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E396
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'A ' + edtWert5.Text; //0054E3B4 (@LStrCat3)
        FAusgabeZeilen.Post;                      //0054E3E0
      end;
      //0054E3E6-0054E457: Edit6 (340) mit 'A '.
      if edtWert6.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E407
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'A ' + edtWert6.Text; //0054E425
        FAusgabeZeilen.Post;                      //0054E451
      end;
      //0054E457-0054E4C8: Edit7 (344) mit 'T ' (54F484).
      if edtWert7.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E478
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'T ' + edtWert7.Text; //0054E496
        FAusgabeZeilen.Post;                      //0054E4C2
      end;
      //0054E4C8-0054E5C2: Edit8 (348), Edit9 (34C), Edit10 (350)
      //je mit 'S ' (54F490).
      if edtWert8.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E4E9
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'S ' + edtWert8.Text; //0054E50D
        FAusgabeZeilen.Post;                      //0054E539
      end;
      if edtWert9.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E566
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'S ' + edtWert9.Text; //0054E58D
        FAusgabeZeilen.Post;                      //0054E5BC
      end;
      if edtWert10.Text <> '' then
      begin
        FAusgabeZeilen.Append;                    //0054E5E9
        FAusgabeZeilen.FieldByName('Zeile').AsString := 'S ' + edtWert10.Text; //0054E610
        FAusgabeZeilen.Post;                      //0054E63F
      end;
      //0054E645-0054E64A: der Dialog schliesst sich (Original ruft
      //Close ueber die globale Instanz [0061EFF4]).
      Close;                                           //0054E64A
      //0054E64F-0054E68A: Abschluss-Kennzeile der Eingabe-Phase.
      FAusgabeZeilen.Append;                      //0054E65C
      FAusgabeZeilen.FieldByName('Zeile').AsString := 'F ' + ProgrammName; //0054E675 (54F49C)
      FAusgabeZeilen.Post;                        //0054E68A
      //0054E690-0054E697: Form1.Label19 (+404) mit 'Tiny-Tafel erstellen'.
      Form1.BearbeitenFrame.ZeigeTinyTafelFortschritt;   //0054E6A2-0054E6AE
      //0054E6B3-0054E6C5: Table9.IndexName := 'namgeb' (54F4D4).
      DataModule2.Sortiere(FPersonen6, soNameGeburt);        //0054E6C5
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
        FPersonen6.First;                      //0054E701
        while (not FPersonen6.EOF) and
              (Trim(FPersonen6.FieldByName('Name').AsString) = '') do
          FPersonen6.Next;                     //0054E708
        if not FPersonen6.EOF then
        begin
          alterName := FPersonen6.FieldByName('Name').AsString;     //0054E74C -> [ebp-4]
          while not FPersonen6.EOF do
          begin
            //0054E766-0054E793: Fortschrittsanzeige (esi div 2).
            Inc(fortschrittIndex);                                  //0054E766
            Form1.BearbeitenFrame.SetzeFortschrittswert(
              IntToStr(fortschrittIndex div 2));                    //0054E77B-0054E7A0
            personenNummer := FPersonen6.FieldByName('Nummer').AsInteger;  //0054E7B7 -> EBX (874)
            aktuellerName := FPersonen6.FieldByName('Name').AsString;   //0054E7B9 -> [ebp-8]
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
                  AhnenSoundex(aktuellerName, textPuffer1);              //0054E83D -> [ebp-0B0]
                  textPuffer2 := UmlautObercase(aktuellerName);            //0054E86D -> [ebp-0B4]
                  zeilenText := textPuffer1 + ' ' + sMax + ':' + sMin + '  ' +
                          textPuffer2 + '\' + textA + '/' + textB; //0054E88E (@LStrCatN)
                  FAusgabeZeilen.Append;         //0054E81B
                  FAusgabeZeilen.FieldByName('Zeile').AsString := zeilenText; //0054E8AD
                  FAusgabeZeilen.Post;           //0054E8C2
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
            if (FPersonen6.FieldByName('Gebort').AsString <> '') and
               (FPersonen6.FieldByName('Gebjahr').AsString <> '') then
            begin
              if FPersonen6.FieldByName('Gebjahr').AsString > sMin then
              begin
                sMin := FPersonen6.FieldByName('Gebjahr').AsString; //0054E974
                textB := FPersonen6.FieldByName('Gebort').AsString;    //0054E989
              end;
              if FPersonen6.FieldByName('Gebjahr').AsString < sMax then
              begin
                sMax := FPersonen6.FieldByName('Gebjahr').AsString; //0054E9C6
                textA := FPersonen6.FieldByName('Gebort').AsString;    //0054E9DB
              end;
            end;
            //0054E9F0-0054EADE: Taufjahr (8AC) / Taufort (8B0).
            if (FPersonen6.FieldByName('Taufort').AsString <> '') and
               (FPersonen6.FieldByName('Taufjahr').AsString <> '') then
            begin
              if FPersonen6.FieldByName('Taufjahr').AsString > sMin then
              begin
                sMin := FPersonen6.FieldByName('Taufjahr').AsString; //0054EA62
                textB := FPersonen6.FieldByName('Taufort').AsString;    //0054EA77
              end;
              if FPersonen6.FieldByName('Taufjahr').AsString < sMax then
              begin
                sMax := FPersonen6.FieldByName('Taufjahr').AsString; //0054EAB4
                textA := FPersonen6.FieldByName('Taufort').AsString;    //0054EAC9
              end;
            end;
            //0054EADE-0054EBCC: Sterbejahr (8C4) / Sterbeort (8C8).
            if (FPersonen6.FieldByName('Stort').AsString <> '') and
               (FPersonen6.FieldByName('Stjahr').AsString <> '') then
            begin
              if FPersonen6.FieldByName('Stjahr').AsString > sMin then
              begin
                sMin := FPersonen6.FieldByName('Stjahr').AsString;   //0054EB50
                textB := FPersonen6.FieldByName('Stort').AsString;      //0054EB65
              end;
              if FPersonen6.FieldByName('Stjahr').AsString < sMax then
              begin
                sMax := FPersonen6.FieldByName('Stjahr').AsString;   //0054EBA2
                textA := FPersonen6.FieldByName('Stort').AsString;      //0054EBB7
              end;
            end;
            //0054EBCC-0054ECBA: Beginnjahr (8D8) / Beginnort (8DC).
            if (FPersonen6.FieldByName('Begort').AsString <> '') and
               (FPersonen6.FieldByName('Begjahr').AsString <> '') then
            begin
              if FPersonen6.FieldByName('Begjahr').AsString > sMin then
              begin
                sMin := FPersonen6.FieldByName('Begjahr').AsString;  //0054EC3E
                textB := FPersonen6.FieldByName('Begort').AsString;     //0054EC53
              end;
              if FPersonen6.FieldByName('Begjahr').AsString < sMax then
              begin
                sMax := FPersonen6.FieldByName('Begjahr').AsString;  //0054EC90
                textA := FPersonen6.FieldByName('Begort').AsString;     //0054ECA5
              end;
            end;
            //0054ECBA-0054ECE3: die Ehe-Eintraege der Person in Table15
            //finden (FindKey([personenNummer]) mit Variant-Temp [ebp-0FC], Typbyte 0
            //= varEmpty statt varInteger - Quirk ohne sichtbare Wirkung).
            if DataModule2.Suche(FEhen3, [personenNummer]) then
            begin
              if FEhen3.FieldByName('Nummer').AsInteger = personenNummer then //0054EEF2
              repeat
                //0054ECEE-0054EDDC: Hjahr (47C) / Hort (480).
                if (FEhen3.FieldByName('Hort').AsString <> '') and
                   (FEhen3.FieldByName('Hjahr').AsString <> '') then
                begin
                  if FEhen3.FieldByName('Hjahr').AsString > sMin then
                  begin
                    sMin := FEhen3.FieldByName('Hjahr').AsString; //0054ED60
                    textB := FEhen3.FieldByName('Hort').AsString;    //0054ED75
                  end;
                  if FEhen3.FieldByName('Hjahr').AsString < sMax then
                  begin
                    sMax := FEhen3.FieldByName('Hjahr').AsString; //0054EDB2
                    textA := FEhen3.FieldByName('Hort').AsString;    //0054EDC7
                  end;
                end;
                //0054EDDC-0054EECA: Sajahr (490) / Saort (494).
                if (FEhen3.FieldByName('Saort').AsString <> '') and
                   (FEhen3.FieldByName('Sajahr').AsString <> '') then
                begin
                  if FEhen3.FieldByName('Sajahr').AsString > sMin then
                  begin
                    sMin := FEhen3.FieldByName('Sajahr').AsString; //0054EE4E
                    textB := FEhen3.FieldByName('Saort').AsString;    //0054EE63
                  end;
                  if FEhen3.FieldByName('Sajahr').AsString < sMax then
                  begin
                    sMax := FEhen3.FieldByName('Sajahr').AsString; //0054EEA0
                    textA := FEhen3.FieldByName('Saort').AsString;    //0054EEB5
                  end;
                end;
                FEhen3.Next;                     //0054EED7
              until FEhen3.EOF or
                    (FEhen3.FieldByName('Nummer').AsInteger <> personenNummer); //0054EF04
            end;
            //0054EF0C-0054EF19: naechster Personensatz (der EOF-Test
            //steht wieder am Schleifenkopf 0054EF1E).
            FPersonen6.Next;                        //0054EF19
          end;
        end;
        //0054EF38-0054EF9E: nur im ERSTEN Durchlauf wird die Anzahl
        //der gruppierten Namen als 'Z  '-Zeile eingetragen.
        if durchlaufZaehler = 1 then
        begin
          FAusgabeZeilen.Append;                    //0054EF4B
          FAusgabeZeilen.FieldByName('Zeile').AsString := 'Z  ' + IntToStr(gruppenZaehler); //0054EF6F (54F520)
          FAusgabeZeilen.Post;                      //0054EF9E
        end;
        Inc(durchlaufZaehler);                                       //0054EFA4
      until durchlaufZaehler = 3;                                    //0054EFAB
      //0054EFB1-0054EFE0: Fortschritts-Labels ausblenden und
      //Tabellen zurueckschalten.
      Form1.BearbeitenFrame.VerbergeFortschritt;         //0054EFC0-0054EFD4
      Form1.tabenab;                                     //0054EFE0
    finally
      //0054EFF2-0054F006: der innere Finally-Koerper setzt nur den
      //Cursor zurueck (TScreen [0061EC3C], xor edx,edx -> crDefault).
      Screen.Cursor := crDefault;                        //0054EFFB
    end;
    //Resume-Punkt 0054F008 hinter dem inneren Frame: Abschlusszeile
    //und Vorbereitung der internen Vorschau.
    FAusgabeZeilen.Append;                        //0054F015
    //0054F01A-0054F047: 'W ' + FormatDateTime('dd mmm yyyy', Date)
    //(Datum via call Date / fstp qword [esp]).
    FAusgabeZeilen.FieldByName('Zeile').AsString :=
      'W ' + FormatDateTime('dd mmm yyyy', Date);      //0054F04C (54F52C/54F540)
    FAusgabeZeilen.Post;                          //0054F076
    FAusgabeZeilen.Close;                         //0054F08C
    FAusgabeZeilen.Open;                          //0054F223
    BereiteTinyTafelVorschauVor(DruckvorschauForm, FAusgabeZeilen,
      gStrWert1, gUntertitel);
    DruckvorschauForm.VerbergeTinyTafelVorschauwerkzeuge;
    DruckvorschauForm.Show;
    DruckvorschauForm.ZeigeTinyTafelVorschauwerkzeuge;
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
    BeendeProgrammarbeit;
  end;
end;


end.
