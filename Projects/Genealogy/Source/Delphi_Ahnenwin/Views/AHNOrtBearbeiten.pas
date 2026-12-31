unit AHNOrtBearbeiten;

{-------------------------------------------------------------------------------
  AHNOrtBearbeiten (formerly Unit33) - TForm33, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit33.pas and the original resource
  Source\Projects_AhnenWin\Form33.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, DBCtrls, StdCtrls, ExtCtrls, Buttons, Forms, Controls, Grids, DB, Windows, Messages, AHNHauptfenster, AHNOrtsliste, AHNFokoAbkuerzungen, AHNDatenmodul, AHNGlobals, AHNTextHint;

type
  TForm33 = class(TForm)
  published
    dbeAbk: TTextHintDBEdit; //2F0
    dbeGde: TTextHintDBEdit; //2F4
    dbeLkr: TTextHintDBEdit; //2F8
    dbeBland: TTextHintDBEdit; //2FC
    dbeLand: TTextHintDBEdit; //300
    dbePfr: TTextHintDBEdit; //304
    lblAbk252rzung: TLabel; //308
    lblNeuerOrtsName: TLabel; //30C
    lblGemeinde: TLabel; //310
    lblLandkreis: TLabel; //314
    lblBundesLand: TLabel; //318
    lblLandinternat: TLabel; //31C
    lblPfarreiKirchspiel: TLabel; //320
    dbeLg: TTextHintDBEdit; //324
    dbeBg: TTextHintDBEdit; //328
    lblL228ngengrad: TLabel; //32C
    lblBreitengrad: TLabel; //330
    lblRegBezirk: TLabel; //334
    dbeRegBez: TTextHintDBEdit; //338
    lblPLZ: TLabel; //33C
    dbePLZ: TTextHintDBEdit; //340
    shpWert1: TShape; //344
    bbtFertig: TBitBtn; //348
    lblWert12: TLabel; //34C
    shpWert2: TShape; //350
    shpWert3: TShape; //354
    panWert1: TPanel; //358
    radWert1: TRadioButton; //35C
    radAlleVorkommen228ndern: TRadioButton; //360
    bbtAbbruch: TBitBtn; //364
    edtName: TTextHintEdit; //368
    lblGOV: TLabel; //36C
    dbeGov: TTextHintDBEdit; //370
    shpWert4: TShape; //374
    lblTabellezuTerrbzwLandsHilfeda: TLabel; //378
    dbeMaid: TTextHintDBEdit; //37C
    lblMaidenhead: TLabel; //380
    procedure FormActivate(Sender: TObject); //0053B630
    procedure FormKeyPress(Sender: TObject; var Key: Char); //0053B6A4
    procedure bbtFertigClick(Sender: TObject); //0053A598
    procedure bbtAbbruchClick(Sender: TObject); //0053B5F8
  end;

var
  Form33: TForm33;

implementation

{$R ..\Forms\OrtBearbeiten.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm33.FormActivate(Sender: TObject);
begin
  { The place that was marked in the list of the places is shown. }
  edtName.Text := Form14.lstOrte.Items[Form14.lstOrte.ItemIndex];
end;

procedure TForm33.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key is passed on to the form. }
  if Key = #13 then
  begin
    Key := #0;
    PostMessage(Handle, WM_KEYDOWN, VK_RETURN, 0);
  end;
end;

procedure TForm33.bbtFertigClick(Sender: TObject);
var
  sAlt: AnsiString;                  //[ebp-4]   Edit1.Text (alter Ortsname)
  sNeu: AnsiString;                  //[ebp-8]   TrimRight(Copy(Label12, Pos(':')+2, 50))
  sParsed: AnsiString;               //[ebp-40]  Copy-Ergebnis vor TrimRight
  sLabel: AnsiString;                //[ebp-44]  Label12.Caption
  plz, land, regbez, gov, bland, gde, pfr, lkr, abk, lg, bg, maid: AnsiString;
                                     //[ebp-10]..[ebp-3C] die 12 gemerkten
                                     //Table13-Felder (A48..A74)
  oldNr: Integer;                    //[ebp-0C] Table1Nummer (534)
begin
  { (0053A598) Ortsname umbenennen: der neue Ortsname steht im Label12
    hinter dem Doppelpunkt (und wird rechts getrimmt), der alte in Edit1.
    Table13 wird ueber den Index 'ort_' mit dem alten Namen gesucht und
    entweder um die leeren Felder ergaenzt oder neu angelegt. Danach
    werden alle Vorkommen des alten Namens in Table1/Table5 auf den
    neuen Namen umgestellt (RadioButton1) bzw. der alte Ort geloescht
    und die Verweise auf den neuen Ort umgeschrieben (RadioButton2). }
  //0053A59B-0053A5BA: mov ecx,2B = 43 -> 87 Slots [ebp-4]..[ebp-2B4?]
  //(die High-Slots werden vom Frame mit genullt), push ecx/ebx, Self
  //nach EBX. 0053A5AD-0053A5B6: aeusserer SEH-Frame, Handler 53B5CD
  //-> @HandleFinally; der Finally-Koerper 0053B595-0053B5CC raeumt
  //nur verwaltete Slots (siehe unten).
  try
    Form38.Close;                                          //0053A5B9
    //0053A5C5-0053A61D: sAlt := Edit1.Text; sLabel := Label12.Caption;
    //sParsed := Copy(sLabel, Pos(':',sLabel)+2, 50) (ecx=32 hex = 50);
    //sNeu := TrimRight(sParsed).
    sAlt := edtName.Text;                                    //0053A5C5
    sLabel := lblWert12.Caption;                             //0053A5DA
    sParsed := Copy(sLabel, Pos(':', sLabel) + 2, 50);     //0053A5E8-0053A60D
    sNeu := TrimRight(sParsed);                            //0053A612-0053A61D
    //0053A61D-0053A716: die 12 Orts-Felder von Table13 in lokale Slots
    //merken (jeweils GetAsString, vtbl+60).
    plz := DataModule2.tblOrtePLZ.AsString;                //A48 -> [ebp-10]
    land := DataModule2.tblOrteLand.AsString;              //A4C -> [ebp-14]
    regbez := DataModule2.tblOrteRegBez.AsString;          //A50 -> [ebp-18]
    gov := DataModule2.tblOrteGov.AsString;                //A54 -> [ebp-1C]
    bland := DataModule2.tblOrteBland.AsString;            //A58 -> [ebp-20]
    gde := DataModule2.tblOrteGde.AsString;                //A5C -> [ebp-24]
    pfr := DataModule2.tblOrtePfr.AsString;                //A60 -> [ebp-28]
    lkr := DataModule2.tblOrteLkr.AsString;                //A64 -> [ebp-2C]
    abk := DataModule2.tblOrteAbk.AsString;                //A68 -> [ebp-30]
    lg := DataModule2.tblOrteLg.AsString;                  //A6C -> [ebp-34]
    bg := DataModule2.tblOrteBg.AsString;                  //A70 -> [ebp-38]
    maid := DataModule2.tblOrteMaid.AsString;              //A74 -> [ebp-3C]
    //0053A719-0053A72B: IndexName 'ort_' (53B5F0).
    DataModule2.tblOrte.IndexName := 'ort_';               //0053A726
    //0053A730-0053A75E: FindKey([Trim(sAlt)]) mit Variant-Temp
    //[ebp-50] (Typbyte 0B); bei je 0053AAC6 -> Append-Zweig.
    if DataModule2.tblOrte.FindKey([Trim(sAlt)]) then
    begin
      //0053A764-0053A771: Edit.
      DataModule2.tblOrte.Edit;                            //0053A771
      //0053A776-0053AAAC: nur LEERE Felder (Trim(AsString) = '')
      //werden aus den gemerkten Werten aufgefuellt; alle uebrigen
      //bleiben unberuehrt. Reihenfolge A48..A74.
      if Trim(DataModule2.tblOrtePLZ.AsString) = '' then
        DataModule2.tblOrtePLZ.AsString := plz;             //0053A79C
      if Trim(DataModule2.tblOrteLand.AsString) = '' then
        DataModule2.tblOrteLand.AsString := land;           //0053A7DA
      if Trim(DataModule2.tblOrteRegBez.AsString) = '' then
        DataModule2.tblOrteRegBez.AsString := regbez;       //0053A818
      if Trim(DataModule2.tblOrteGov.AsString) = '' then
        DataModule2.tblOrteGov.AsString := gov;             //0053A856
      if Trim(DataModule2.tblOrteBland.AsString) = '' then
        DataModule2.tblOrteBland.AsString := bland;         //0053A894
      if Trim(DataModule2.tblOrteGde.AsString) = '' then
        DataModule2.tblOrteGde.AsString := gde;             //0053A8D8
      if Trim(DataModule2.tblOrtePfr.AsString) = '' then
        DataModule2.tblOrtePfr.AsString := pfr;             //0053A922
      if Trim(DataModule2.tblOrteLkr.AsString) = '' then
        DataModule2.tblOrteLkr.AsString := lkr;             //0053A96C
      if Trim(DataModule2.tblOrteAbk.AsString) = '' then
        DataModule2.tblOrteAbk.AsString := abk;             //0053A9B6
      if Trim(DataModule2.tblOrteLg.AsString) = '' then
        DataModule2.tblOrteLg.AsString := lg;               //0053AA00
      if Trim(DataModule2.tblOrteBg.AsString) = '' then
        DataModule2.tblOrteBg.AsString := bg;               //0053AA4A
      if Trim(DataModule2.tblOrteMaid.AsString) = '' then
        DataModule2.tblOrteMaid.AsString := maid;           //0053AA94
      DataModule2.tblOrte.Post;                            //0053AAAC (vtbl+248)
    end
    else
    begin
      //0053AAC6-0053AC1F: kein Treffer -> Table13.Append, Ort :=
      //sAlt (ROH, nicht getrimmt), danach alle 12 gemerkten Felder
      //ungeprueft zurueckschreiben, Post.
      DataModule2.tblOrte.Append;                          //0053AAD3
      DataModule2.tblOrteOrt.AsString := sAlt;             //0053AAEA (A44)
      DataModule2.tblOrtePLZ.AsString := plz;              //0053AB02
      DataModule2.tblOrteLand.AsString := land;            //0053AB1A
      DataModule2.tblOrteRegBez.AsString := regbez;        //0053AB32
      DataModule2.tblOrteGov.AsString := gov;              //0053AB4A
      DataModule2.tblOrteBland.AsString := bland;          //0053AB62
      DataModule2.tblOrteGde.AsString := gde;              //0053AB7A
      DataModule2.tblOrtePfr.AsString := pfr;              //0053AB92
      DataModule2.tblOrteLkr.AsString := lkr;              //0053ABAA
      DataModule2.tblOrteAbk.AsString := abk;              //0053ABC2
      DataModule2.tblOrteLg.AsString := lg;                //0053ABDA
      DataModule2.tblOrteBg.AsString := bg;                //0053ABF2
      DataModule2.tblOrteMaid.AsString := maid;            //0053AC0A
      DataModule2.tblOrte.Post;                            //0053AC1F
    end;
    //0053AC25-0053B049: RadioButton1 (+35C, vtbl+C4 GetChecked):
    //alle Vorkommen des NEUEN Namens in Table1 (4 Ort-Felder) und
    //Table5 (3 Ort-Felder, Schleife) auf den ALTEN Namen zuruecksetzen.
    if radWert1.Checked then
    begin
      //0053AC3B-0053AE35: Table1 [5C], die vier Felder
      //560/570/588/59C - je Trim(Field) = Trim(sNeu) -> Edit/Set/Post.
      if Trim(DataModule2.tblPersonenGebort.AsString) = Trim(sNeu) then //0053AC64-0053AC85
      begin
        DataModule2.tblPersonen.Edit;                           //0053AC91
        DataModule2.tblPersonenGebort.AsString := sAlt;         //0053ACA8
        DataModule2.tblPersonen.Post;                           //0053ACBA
      end;
      if Trim(DataModule2.tblPersonenTaufort.AsString) = Trim(sNeu) then //0053ACC0-0053AD0A
      begin
        DataModule2.tblPersonen.Edit;                           //0053AD16
        DataModule2.tblPersonenTaufort.AsString := sAlt;        //0053AD2D
        DataModule2.tblPersonen.Post;                           //0053AD3F
      end;
      if Trim(DataModule2.tblPersonenStort.AsString) = Trim(sNeu) then //0053AD45-0053AD8F
      begin
        DataModule2.tblPersonen.Edit;                           //0053AD9B
        DataModule2.tblPersonenStort.AsString := sAlt;          //0053ADB2
        DataModule2.tblPersonen.Post;                           //0053ADC4
      end;
      if Trim(DataModule2.tblPersonenBegort.AsString) = Trim(sNeu) then //0053ADCA-0053AE14
      begin
        DataModule2.tblPersonen.Edit;                           //0053AE20
        DataModule2.tblPersonenBegort.AsString := sAlt;         //0053AE37
        DataModule2.tblPersonen.Post;                           //0053AE49
      end;
      //0053AE4F-0053B02F: Table5 [80].First, Schleife ueber alle
      //Saetze; doppelter EOF-Test (0053B02F/0053B043). Die drei
      //Felder 438/424/450 werden nacheinander geprueft.
      DataModule2.tblEhen.First;                            //0053AE56
      while not DataModule2.tblEhen.EOF do
      begin
        if Trim(DataModule2.tblEhenSaort.AsString) = Trim(sNeu) then //0053AE7E-0053AEB0
        begin
          DataModule2.tblEhen.Edit;                         //0053AEBF
          DataModule2.tblEhenSaort.AsString := sAlt;        //0053AED6
          DataModule2.tblEhen.Post;                         //0053AEEB
        end;
        if Trim(DataModule2.tblEhenHort.AsString) = Trim(sNeu) then //0053AEF1-0053AF3B
        begin
          DataModule2.tblEhen.Edit;                         //0053AF4A
          DataModule2.tblEhenHort.AsString := sAlt;         //0053AF61
          DataModule2.tblEhen.Post;                         //0053AF76
        end;
        if Trim(DataModule2.tblEhenSchort.AsString) = Trim(sNeu) then //0053AF7C-0053AFC6
        begin
          DataModule2.tblEhen.Edit;                         //0053AFD5
          DataModule2.tblEhenSchort.AsString := sAlt;       //0053AFEC
          DataModule2.tblEhen.Post;                         //0053B001
        end;
        DataModule2.tblEhen.Next;                           //0053B007
      end;
    end;
    //0053B049-0053B059: RadioButton2 (+360, vtbl+C4 GetChecked).
    if radAlleVorkommen228ndern.Checked then
    begin
      //0053B05F-0053B06A: INNERER Exception-Frame (push 53B54D,
      //Handler 53B54D -> @HandleFinally, Resume-Push 53B554). Der
      //Quelltext-try beginnt erst NACH dem Frame-Hook.
      try
        //0053B06D-0053B078: Screen.Cursor := crHourGlass (mov dx,0FFF5).
        Screen.Cursor := crHourGlass;
        //0053B07D-0053B0C1: wenn der neue Name vom alten abweicht,
        //wird der bereits vorhandene Ort mit dem NEUEN Namen geloescht
        //(FindKey auf Table13 + Delete); sonst bleibt er stehen.
        if Trim(sNeu) <> Trim(sAlt) then
        begin
          if DataModule2.tblOrte.FindKey([Trim(sNeu)]) then
            DataModule2.tblOrte.Delete;                     //0053B0BC
        end;
        //0053B0C1-0053B0D3: Nummer des jetzt aktuellen Table1-Satzes
        //merken (vtbl+58 AsInteger auf [534]).
        oldNr := DataModule2.tblPersonenNummer.AsInteger;
        //0053B0D6-0053B0E5: Table1.First und aeussere Schleife (der
        //EOF-Test steht doppelt: 0053B51A/0053B52B).
        DataModule2.tblPersonen.First;                            //0053B0DC
        while not DataModule2.tblPersonen.EOF do
        begin
          //0053B0EA-0053B2FE: die vier Table1-Ortfelder - bei
          //Uebereinstimmung mit dem neuen Namen Edit/Set/Post.
          if Trim(DataModule2.tblPersonenGebort.AsString) = Trim(sNeu) then
          begin
            DataModule2.tblPersonen.Edit;                         //0053B140
            DataModule2.tblPersonenGebort.AsString := sAlt;       //0053B157
            DataModule2.tblPersonen.Post;                         //0053B169
          end;
          if Trim(DataModule2.tblPersonenTaufort.AsString) = Trim(sNeu) then
          begin
            DataModule2.tblPersonen.Edit;                         //0053B1C5
            DataModule2.tblPersonenTaufort.AsString := sAlt;      //0053B1DC
            DataModule2.tblPersonen.Post;                         //0053B1EE
          end;
          if Trim(DataModule2.tblPersonenStort.AsString) = Trim(sNeu) then
          begin
            DataModule2.tblPersonen.Edit;                         //0053B24A
            DataModule2.tblPersonenStort.AsString := sAlt;        //0053B261
            DataModule2.tblPersonen.Post;                         //0053B273
          end;
          if Trim(DataModule2.tblPersonenBegort.AsString) = Trim(sNeu) then
          begin
            DataModule2.tblPersonen.Edit;                         //0053B2CF
            DataModule2.tblPersonenBegort.AsString := sAlt;       //0053B2E6
            DataModule2.tblPersonen.Post;                         //0053B2F8
          end;
          //0053B2FE-0053B4DE: innere Table5-Schleife (ebenfalls
          //doppelter EOF-Test 0053B4DE/0053B4F2), drei Ortfelder.
          DataModule2.tblEhen.First;                           //0053B30B
          while not DataModule2.tblEhen.EOF do
          begin
            if Trim(DataModule2.tblEhenSaort.AsString) = Trim(sNeu) then
            begin
              DataModule2.tblEhen.Edit;                       //0053B36E
              DataModule2.tblEhenSaort.AsString := sAlt;      //0053B385
              DataModule2.tblEhen.Post;                       //0053B39A
            end;
            if Trim(DataModule2.tblEhenHort.AsString) = Trim(sNeu) then
            begin
              DataModule2.tblEhen.Edit;                       //0053B3F9
              DataModule2.tblEhenHort.AsString := sAlt;       //0053B410
              DataModule2.tblEhen.Post;                       //0053B425
            end;
            if Trim(DataModule2.tblEhenSchort.AsString) = Trim(sNeu) then
            begin
              DataModule2.tblEhen.Edit;                       //0053B484
              DataModule2.tblEhenSchort.AsString := sAlt;     //0053B49B
              DataModule2.tblEhen.Post;                       //0053B4B0
            end;
            DataModule2.tblEhen.Next;                         //0053B4C3
          end;
          DataModule2.tblPersonen.Next;                           //0053B4F8
        end;
      finally
        //0053B53E-0053B54C: der Finally-Koerper des inneren Frames
        //setzt nur den Cursor zurueck (xor edx,edx -> crDefault).
        Screen.Cursor := crDefault;
      end;
      //0053B554-0053B56D: Resume-Punkt hinter dem inneren Frame:
      //FindKey(Table13, [oldNr]) mit Variant-Temp [ebp-50]; das
      //Original setzt dabei das Typbyte auf 0 (varEmpty) statt 3 -
      //Quirk ohne sichtbare Wirkung, hier als Integer-FindKey.
      DataModule2.tblOrte.FindKey([oldNr]);                  //0053B56D
    end;
    //0053B572-0053B588: Abschluss - Form33 schliesst sich (Original
    //ruft Close ueber die globale Form33-Instanz [0061EFAC]) und
    //Form1.anzeigen wird ausgefuehrt ([0061DBD4] = Form1-Zeiger).
    Close;                                                   //0053B577
    Form1.anzeigen;                                          //0053B583
  finally
    //0053B588-0053B5D8: Frame abbauen + Finally-Koerper 0053B595-0053B5CC
    //(@LStrArrayClr([ebp-15C],43), ([ebp-48],3), ([ebp-3C],12),
    //([ebp-8],2)) - reines SEH-Aufraeumen, kommentarbewehrter leerer
    //finally (KONVENTION); Epilog 0053B5D4-0053B5D8.
  end;
end;

procedure TForm33.bbtAbbruchClick(Sender: TObject);
begin
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
  Close;
  Form38.Close;
end;


end.
