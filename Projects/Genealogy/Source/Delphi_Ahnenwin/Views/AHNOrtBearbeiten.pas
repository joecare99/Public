unit AHNOrtBearbeiten;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  private
    FOrte: TDataSet;
    FPersonen: TDataSet;
    FEhen: TDataSet;
  published
    dscOrte: TDataSource;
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
  public
    procedure BindeDaten(AOrte, APersonen, AEhen: TDataSet);
  end;

var
  Form33: TForm33;

implementation

{$R ..\Forms\OrtBearbeiten.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm33.BindeDaten(AOrte, APersonen, AEhen: TDataSet);
begin
  FOrte := AOrte;
  FPersonen := APersonen;
  FEhen := AEhen;
  dscOrte.DataSet := FOrte;
end;

procedure TForm33.FormActivate(Sender: TObject);
begin
  if (FOrte = nil) and (DataModule2 <> nil) then
    BindeDaten(DataModule2.OrteDataSet, DataModule2.PersonenDataSet,
      DataModule2.EhenDataSet);
  { The place that was marked in the list of the places is shown. }
  edtName.Text := Form14.lstOrte.Items[Form14.lstOrte.ItemIndex];
end;

procedure TForm33.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { Enter bestaetigt den Dialog direkt; kein PostMessage an das eigene
    Handle, weil KeyPreview sonst WM_CHAR erneut zustellt (Endlosschleife). }
  if Key = #13 then
  begin
    Key := #0;
    bbtFertig.Click;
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
    plz := FOrte.FieldByName('PLZ').AsString;                //A48 -> [ebp-10]
    land := FOrte.FieldByName('Land').AsString;              //A4C -> [ebp-14]
    regbez := FOrte.FieldByName('RegBez').AsString;          //A50 -> [ebp-18]
    gov := FOrte.FieldByName('Gov').AsString;                //A54 -> [ebp-1C]
    bland := FOrte.FieldByName('Bland').AsString;            //A58 -> [ebp-20]
    gde := FOrte.FieldByName('Gde').AsString;                //A5C -> [ebp-24]
    pfr := FOrte.FieldByName('Pfr').AsString;                //A60 -> [ebp-28]
    lkr := FOrte.FieldByName('Lkr').AsString;                //A64 -> [ebp-2C]
    abk := FOrte.FieldByName('Abk').AsString;                //A68 -> [ebp-30]
    lg := FOrte.FieldByName('Lg').AsString;                  //A6C -> [ebp-34]
    bg := FOrte.FieldByName('Bg').AsString;                  //A70 -> [ebp-38]
    maid := FOrte.FieldByName('Maid').AsString;              //A74 -> [ebp-3C]
    //0053A719-0053A72B: IndexName 'ort_' (53B5F0).
    DataModule2.Sortiere(FOrte, soOrt);               //0053A726
    //0053A730-0053A75E: FindKey([Trim(sAlt)]) mit Variant-Temp
    //[ebp-50] (Typbyte 0B); bei je 0053AAC6 -> Append-Zweig.
    if DataModule2.Suche(FOrte, [Trim(sAlt)]) then
    begin
      //0053A764-0053A771: Edit.
      FOrte.Edit;                            //0053A771
      //0053A776-0053AAAC: nur LEERE Felder (Trim(AsString) = '')
      //werden aus den gemerkten Werten aufgefuellt; alle uebrigen
      //bleiben unberuehrt. Reihenfolge A48..A74.
      if Trim(FOrte.FieldByName('PLZ').AsString) = '' then
        FOrte.FieldByName('PLZ').AsString := plz;             //0053A79C
      if Trim(FOrte.FieldByName('Land').AsString) = '' then
        FOrte.FieldByName('Land').AsString := land;           //0053A7DA
      if Trim(FOrte.FieldByName('RegBez').AsString) = '' then
        FOrte.FieldByName('RegBez').AsString := regbez;       //0053A818
      if Trim(FOrte.FieldByName('Gov').AsString) = '' then
        FOrte.FieldByName('Gov').AsString := gov;             //0053A856
      if Trim(FOrte.FieldByName('Bland').AsString) = '' then
        FOrte.FieldByName('Bland').AsString := bland;         //0053A894
      if Trim(FOrte.FieldByName('Gde').AsString) = '' then
        FOrte.FieldByName('Gde').AsString := gde;             //0053A8D8
      if Trim(FOrte.FieldByName('Pfr').AsString) = '' then
        FOrte.FieldByName('Pfr').AsString := pfr;             //0053A922
      if Trim(FOrte.FieldByName('Lkr').AsString) = '' then
        FOrte.FieldByName('Lkr').AsString := lkr;             //0053A96C
      if Trim(FOrte.FieldByName('Abk').AsString) = '' then
        FOrte.FieldByName('Abk').AsString := abk;             //0053A9B6
      if Trim(FOrte.FieldByName('Lg').AsString) = '' then
        FOrte.FieldByName('Lg').AsString := lg;               //0053AA00
      if Trim(FOrte.FieldByName('Bg').AsString) = '' then
        FOrte.FieldByName('Bg').AsString := bg;               //0053AA4A
      if Trim(FOrte.FieldByName('Maid').AsString) = '' then
        FOrte.FieldByName('Maid').AsString := maid;           //0053AA94
      FOrte.Post;                            //0053AAAC (vtbl+248)
    end
    else
    begin
      //0053AAC6-0053AC1F: kein Treffer -> Table13.Append, Ort :=
      //sAlt (ROH, nicht getrimmt), danach alle 12 gemerkten Felder
      //ungeprueft zurueckschreiben, Post.
      FOrte.Append;                          //0053AAD3
      FOrte.FieldByName('Ort').AsString := sAlt;             //0053AAEA (A44)
      FOrte.FieldByName('PLZ').AsString := plz;              //0053AB02
      FOrte.FieldByName('Land').AsString := land;            //0053AB1A
      FOrte.FieldByName('RegBez').AsString := regbez;        //0053AB32
      FOrte.FieldByName('Gov').AsString := gov;              //0053AB4A
      FOrte.FieldByName('Bland').AsString := bland;          //0053AB62
      FOrte.FieldByName('Gde').AsString := gde;              //0053AB7A
      FOrte.FieldByName('Pfr').AsString := pfr;              //0053AB92
      FOrte.FieldByName('Lkr').AsString := lkr;              //0053ABAA
      FOrte.FieldByName('Abk').AsString := abk;              //0053ABC2
      FOrte.FieldByName('Lg').AsString := lg;                //0053ABDA
      FOrte.FieldByName('Bg').AsString := bg;                //0053ABF2
      FOrte.FieldByName('Maid').AsString := maid;            //0053AC0A
      FOrte.Post;                            //0053AC1F
    end;
    //0053AC25-0053B049: RadioButton1 (+35C, vtbl+C4 GetChecked):
    //alle Vorkommen des NEUEN Namens in Table1 (4 Ort-Felder) und
    //Table5 (3 Ort-Felder, Schleife) auf den ALTEN Namen zuruecksetzen.
    if radWert1.Checked then
    begin
      //0053AC3B-0053AE35: Table1 [5C], die vier Felder
      //560/570/588/59C - je Trim(Field) = Trim(sNeu) -> Edit/Set/Post.
      if Trim(FPersonen.FieldByName('Gebort').AsString) = Trim(sNeu) then //0053AC64-0053AC85
      begin
        FPersonen.Edit;                           //0053AC91
        FPersonen.FieldByName('Gebort').AsString := sAlt;         //0053ACA8
        FPersonen.Post;                           //0053ACBA
      end;
      if Trim(FPersonen.FieldByName('Taufort').AsString) = Trim(sNeu) then //0053ACC0-0053AD0A
      begin
        FPersonen.Edit;                           //0053AD16
        FPersonen.FieldByName('Taufort').AsString := sAlt;        //0053AD2D
        FPersonen.Post;                           //0053AD3F
      end;
      if Trim(FPersonen.FieldByName('Stort').AsString) = Trim(sNeu) then //0053AD45-0053AD8F
      begin
        FPersonen.Edit;                           //0053AD9B
        FPersonen.FieldByName('Stort').AsString := sAlt;          //0053ADB2
        FPersonen.Post;                           //0053ADC4
      end;
      if Trim(FPersonen.FieldByName('Begort').AsString) = Trim(sNeu) then //0053ADCA-0053AE14
      begin
        FPersonen.Edit;                           //0053AE20
        FPersonen.FieldByName('Begort').AsString := sAlt;         //0053AE37
        FPersonen.Post;                           //0053AE49
      end;
      //0053AE4F-0053B02F: Table5 [80].First, Schleife ueber alle
      //Saetze; doppelter EOF-Test (0053B02F/0053B043). Die drei
      //Felder 438/424/450 werden nacheinander geprueft.
      FEhen.First;                            //0053AE56
      while not FEhen.EOF do
      begin
        if Trim(FEhen.FieldByName('Saort').AsString) = Trim(sNeu) then //0053AE7E-0053AEB0
        begin
          FEhen.Edit;                         //0053AEBF
          FEhen.FieldByName('Saort').AsString := sAlt;        //0053AED6
          FEhen.Post;                         //0053AEEB
        end;
        if Trim(FEhen.FieldByName('Hort').AsString) = Trim(sNeu) then //0053AEF1-0053AF3B
        begin
          FEhen.Edit;                         //0053AF4A
          FEhen.FieldByName('Hort').AsString := sAlt;         //0053AF61
          FEhen.Post;                         //0053AF76
        end;
        if Trim(FEhen.FieldByName('Schort').AsString) = Trim(sNeu) then //0053AF7C-0053AFC6
        begin
          FEhen.Edit;                         //0053AFD5
          FEhen.FieldByName('Schort').AsString := sAlt;       //0053AFEC
          FEhen.Post;                         //0053B001
        end;
        FEhen.Next;                           //0053B007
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
          if DataModule2.Suche(FOrte, [Trim(sNeu)]) then
            FOrte.Delete;                     //0053B0BC
        end;
        //0053B0C1-0053B0D3: Nummer des jetzt aktuellen Table1-Satzes
        //merken (vtbl+58 AsInteger auf [534]).
        oldNr := FPersonen.FieldByName('Nummer').AsInteger;
        //0053B0D6-0053B0E5: Table1.First und aeussere Schleife (der
        //EOF-Test steht doppelt: 0053B51A/0053B52B).
        FPersonen.First;                            //0053B0DC
        while not FPersonen.EOF do
        begin
          //0053B0EA-0053B2FE: die vier Table1-Ortfelder - bei
          //Uebereinstimmung mit dem neuen Namen Edit/Set/Post.
          if Trim(FPersonen.FieldByName('Gebort').AsString) = Trim(sNeu) then
          begin
            FPersonen.Edit;                         //0053B140
            FPersonen.FieldByName('Gebort').AsString := sAlt;       //0053B157
            FPersonen.Post;                         //0053B169
          end;
          if Trim(FPersonen.FieldByName('Taufort').AsString) = Trim(sNeu) then
          begin
            FPersonen.Edit;                         //0053B1C5
            FPersonen.FieldByName('Taufort').AsString := sAlt;      //0053B1DC
            FPersonen.Post;                         //0053B1EE
          end;
          if Trim(FPersonen.FieldByName('Stort').AsString) = Trim(sNeu) then
          begin
            FPersonen.Edit;                         //0053B24A
            FPersonen.FieldByName('Stort').AsString := sAlt;        //0053B261
            FPersonen.Post;                         //0053B273
          end;
          if Trim(FPersonen.FieldByName('Begort').AsString) = Trim(sNeu) then
          begin
            FPersonen.Edit;                         //0053B2CF
            FPersonen.FieldByName('Begort').AsString := sAlt;       //0053B2E6
            FPersonen.Post;                         //0053B2F8
          end;
          //0053B2FE-0053B4DE: innere Table5-Schleife (ebenfalls
          //doppelter EOF-Test 0053B4DE/0053B4F2), drei Ortfelder.
          FEhen.First;                           //0053B30B
          while not FEhen.EOF do
          begin
            if Trim(FEhen.FieldByName('Saort').AsString) = Trim(sNeu) then
            begin
              FEhen.Edit;                       //0053B36E
              FEhen.FieldByName('Saort').AsString := sAlt;      //0053B385
              FEhen.Post;                       //0053B39A
            end;
            if Trim(FEhen.FieldByName('Hort').AsString) = Trim(sNeu) then
            begin
              FEhen.Edit;                       //0053B3F9
              FEhen.FieldByName('Hort').AsString := sAlt;       //0053B410
              FEhen.Post;                       //0053B425
            end;
            if Trim(FEhen.FieldByName('Schort').AsString) = Trim(sNeu) then
            begin
              FEhen.Edit;                       //0053B484
              FEhen.FieldByName('Schort').AsString := sAlt;     //0053B49B
              FEhen.Post;                       //0053B4B0
            end;
            FEhen.Next;                         //0053B4C3
          end;
          FPersonen.Next;                           //0053B4F8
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
      DataModule2.Suche(FOrte, [oldNr]);                  //0053B56D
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
