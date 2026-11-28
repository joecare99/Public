unit Unit19;

{-------------------------------------------------------------------------------
  Unit19 - TForm19, reconstructed from the IDR disassembly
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
  public
    Mode: Integer; //24C  vom Original ueber Offset 24C adressiert
  published
    BitBtn1: TBitBtn; //2F0
    BitBtn2: TBitBtn; //2F4
    Panel1: TPanel; //2F8
    CheckBox2: TCheckBox; //2FC
    CheckBox1: TCheckBox; //300
    CheckBox3: TCheckBox; //304
    CheckBox4: TCheckBox; //308
    CheckBox5: TCheckBox; //30C
    CheckBox6: TCheckBox; //310
    CheckBox12: TCheckBox; //314
    CheckBox13: TCheckBox; //318
    CheckBox14: TCheckBox; //31C
    CheckBox15: TCheckBox; //320
    CheckBox16: TCheckBox; //324
    Panel2: TPanel; //328
    CheckBox7: TCheckBox; //32C
    CheckBox8: TCheckBox; //330
    CheckBox11: TCheckBox; //334
    Panel3: TPanel; //338
    Panel4: TPanel; //33C
    Label1: TLabel; //340
    RadioButton1: TRadioButton; //344
    RadioButton2: TRadioButton; //348
    Edit1: TEdit; //34C
    Button1: TButton; //350
    Button2: TButton; //354
    Panel5: TPanel; //358
    ComboBox1: TComboBox; //35C
    Label2: TLabel; //360
    Label3: TLabel; //364
    Edit2: TEdit; //368
    Button3: TButton; //36C
    Button4: TButton; //370
    CheckBox9: TCheckBox; //374
    CheckBox10: TCheckBox; //378
    CheckBox17: TCheckBox; //37C
    procedure Button4Click(Sender: TObject); //005588F4
    procedure voralph; //005574EC
    procedure vorf; //00557E64
    procedure Button3Click(Sender: TObject); //00558850
    procedure vorchron; //005574B4
    procedure namgv; //0055748C
    procedure CheckBox15Click(Sender: TObject); //00558A00
    procedure alphlist; //00557514
    procedure ComboBox1Change(Sender: TObject); //00558964
    procedure nachf; //00557E8C
    procedure RadioButton2Click(Sender: TObject); //005511C0
    procedure Button1Click(Sender: TObject); //005512D8
    procedure BitBtn2Click(Sender: TObject); //0055108C
    procedure RadioButton1Click(Sender: TObject); //005510A8
    procedure Button2Click(Sender: TObject); //0055137C
    procedure Namgeb; //005513EC
    procedure FormShow(Sender: TObject); //005587E0
    procedure BitBtn1Click(Sender: TObject); //00558730
    procedure Nachliste; //00552034
  end;

var
  Form19: TForm19;

implementation

uses
  Unit1, Unit2, Unit15, Unit16, AHNGlobals, StrUtils, Dialogs;

{$R ..\Forms\Form19.DFM}

procedure sub_00550AB8(AValue: Integer; var AResult: AnsiString);
var
  s: AnsiString;
begin
  //00550AB8: Zahl auf 6 Stellen mit fuehrenden Nullen formatieren.
  s := '000000' + IntToStr(AValue);
  AResult := Copy(s, Length(s) - 5, 6);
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
var
  i: Integer;
  c: AnsiChar;
begin
  //00550BFC: Grossbuchstaben inkl. deutscher Umlaute, Zeichen fuer Zeichen.
  AOut := '';
  for i := 1 to Length(AIn) do
  begin
    c := AnsiChar(AIn[i]);
    if (c = #$E4) or (c = #$F6) or (c = #$FC) then
    begin
      if c = #$E4 then
        AOut := AOut + #$C4
      else if c = #$F6 then
        AOut := AOut + #$D6
      else
        AOut := AOut + #$DC;
    end
    else
      AOut := AOut + UpperCase(string(c));
  end;
end;

procedure sub_00550DA0(const AIn: AnsiString; var AOut: AnsiString);
var
  s: AnsiString;
  i, n: Integer;
begin
  //00550DA0: Datums-/Sternzeichen-Normalisierer (Schwester von sub_00545A0C).
  AOut := AIn;
  s := Trim(AIn);
  if s = '..' then
  begin
    AOut := '';
    Exit;
  end;
  if Copy(AIn, 1, 2) = 'HK' then
  begin
    AOut := 'HK ' + Copy(AIn, 4, 7);
    Exit;
  end;
  if Pos('vo.r', AIn) > 0 then
  begin
    AOut := Copy(AIn, 1, 2) + Copy(AIn, 4, 1) + ' ' + RightStr(AIn, 4);
    Exit;
  end;
  if Pos('na.ch', AIn) > 0 then
  begin
    AOut := Copy(AIn, 1, 2) + Copy(AIn, 4, 2) + ' ' + RightStr(AIn, 4);
    Exit;
  end;
  s := Trim(AIn);
  if s = '' then
    Exit;
  while Pos(Copy(s, 1, 1), '. ') > 0 do
    s := Copy(s, 2, 9);
  AOut := s;
  if Length(AIn) > 39 then
  begin
    AOut := '';
    for i := 1 to Length(AIn) do
      if AIn[i] <> '.' then
        AOut := AOut + AIn[i];
    n := Length(AOut);
    for i := 1 to n do
    begin
      if AnsiChar(AOut[i]) < ':' then
      begin
        Insert(' ', AOut, i);
        Break;
      end;
    end;
  end;
end;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm19.Button4Click(Sender: TObject);
begin
  { 005588F4: Schrittzaehler erhohen. }
  Edit2.Text := IntToStr(StrToInt(Edit2.Text) + 1);
end;

procedure TForm19.voralph;
begin
  { 005574EC: Leere Routine (Kopf ohne Inhalt). }
end;

procedure TForm19.vorf;
begin
  { 00557E64: Leere Routine (Kopf ohne Inhalt). }
end;

procedure TForm19.Button3Click(Sender: TObject);
begin
  { 00558850: Schrittzaehler herabsetzen, aber nicht unter 1. }
  if StrToInt(Edit2.Text) > 1 then
    Edit2.Text := IntToStr(StrToInt(Edit2.Text) - 1);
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

procedure TForm19.CheckBox15Click(Sender: TObject);
begin
  { 00558A00: CheckBox15 wird gesetzt. }
  CheckBox15.Checked := True;
end;

procedure TForm19.alphlist;
begin
  { (00557514) Alphabetische Liste: wenn CheckBox7 gesetzt ist, werden
    zuerst vier Zeilen in Table14 eingefuegt (zwei Leerzeilen, die
    Ueberschrift "Alphabetische Liste: ", noch eine Leerzeile). Danach
    zerlegt die Methode gvar_0061F038 in Blöcke und schreibt die
    sortierten Namen aus gvar_0061F050/54 in die Tabelle (Teil 2). }
  //00557517-0055753E: Prolog mit Frame-Nullschleife (mov ecx,19 = 25;
  //2 push 0 je Lauf + push ecx = 51 Slots [ebp-4]..[ebp-CC], danach
  //push ebx/esi/edi, Self nach ebx) und aeusserem Exception-Frame
  //(push ebp / push 557D74 / push fs:[eax] / mov fs:[eax],esp);
  //Handler 557D74 -> jmp @HandleFinally, Resume 557D7B. Das Original
  //hatte keinen Quelltext-try; der Finally-Koerper @00557D4E-00557D73
  //raeumt nur verwaltete Lokale (siehe finally unten).
  try
    //00557536-00557546: CheckBox7.GetChecked (vtbl+C4), test al,al;
    //je 557CFF ueberspringt den Kopf, wenn die Box nicht gesetzt ist.
    if CheckBox7.Checked then
    begin
      DataModule2.Table14.Append;                 //0055754C-00557559
      DataModule2.Table14Zeile.AsString := ' ';   //0055755E-00557572 (vtbl+0B0)
      DataModule2.Table14.Post;                   //00557578-00557587 (vtbl+248)
      DataModule2.Table14.Append;                 //0055758D-0055759A
      DataModule2.Table14Zeile.AsString := ' ';   //0055759F-005575B3
      DataModule2.Table14.Post;                   //005575B9-005575C8
      DataModule2.Table14.Append;                 //005575CE-005575DB
      DataModule2.Table14Zeile.AsString := 'Alphabetische Liste: '; //005575E0-005575F4
      DataModule2.Table14.Post;                   //005575FA-00557609
      DataModule2.Table14.Append;                 //0055760F-0055761C
      DataModule2.Table14Zeile.AsString := ' ';   //00557621-00557635
      DataModule2.Table14.Post;                   //0055763B-0055764A
    end;
    { TODO: Listing fehlt noch - Teil 2 ab 00557650 }
  finally
    //00557D4E-00557D73: @LStrArrayClr([ebp-C8],2B) = C8..20,
    //@LStrClr([ebp-14]), @LStrArrayClr([ebp-C],2) = 0C/08 - nur
    //verwaltete Lokale. Exception-Pfad 557D74 -> @HandleFinally ->
    //jmp 557D4E, Resume 557D7B, Epilog 00557D7B-00557D81
    //(pop edi/esi/ebx, mov esp,ebp, pop ebp, ret). Der innere
    //Exception-Frame @00557650 (Handler 557CF8) kommt mit Teil 2.
  end;
end;

procedure TForm19.ComboBox1Change(Sender: TObject);
begin
  { 00558964: Bei einer Auswahl wird geprueft, ob die Liste 'alph' (also
    alphabetisch) sein soll; wenn nicht, erscheinen die beiden
    CheckBoxen fuer weitere Sortieroptionen. }
  CheckBox7.Visible := True;
  CheckBox8.Visible := True;
  if Pos('alph', ComboBox1.Text) = 0 then
  begin
    CheckBox7.Visible := False;
    CheckBox8.Visible := False;
  end;
end;

procedure TForm19.nachf;
var
  gen: Integer;              //[ebp-8] letzte aufbereitete Generation
  berufpart: AnsiString;     //[ebp-0C] ', ' + Beruf oder leer
  nm: AnsiString;            //[ebp-20] Table1Name in Versalien
  s6: AnsiString;            //[ebp-38] 6-stellige Startnummer
  roemtext: AnsiString;      //[ebp-40] Roemer-Ziffer der Generation
  startnr: Integer;          //ESI: Table1Nummer.AsInteger
  anz: Integer;              //EDI: Generationen-Anzahl aus Edit1
  i: Integer;                //ESI: Schleifenzaehler
begin
  { (00557E8C) Nachfahren-Lauf: die in Edit1 eingestellte Anzahl von
    Generationen wird als i = 1..anz ueber Nachliste abgearbeitet
    (Startnummer 6-stellig aus Table1Nummer, pro Iteration die
    Roemer-Ziffer nach gvar_0061F02C). Vorher werden die Ueberschriften
    gvar_0061F028 ("<ComboBoxText> von ") und gvar_02536934
    ("<NAME> <Vornamen>[, <Beruf>] (<Gebjahr> - <Stjahr>)") gebaut, die
    Arbeits-Globals zurueckgesetzt, zwei sortierte Listen
    (gvar_0061F050/54) angelegt, die Tabellen 8/9/15/17/18 geoeffnet
    und Table14 geleert; am Ende alphlist und eine Meldung
    "X Generation(en) / Y Personen gefunden." }
  //00557E8C-00557EB5: Prolog mit Frame-Nullschleife (mov ecx,0B;
  //je Lauf push 0/push 0 + abschliessend push ecx = 23 Slots
  //[ebp-4]..[ebp-5C], darunter ebx/esi/edi, Self nach [ebp-4]) und
  //Exception-Frame (push ebp / push 558664 / push fs:[eax] / mov
  //fs:[eax],esp); Handler 558664 -> jmp @HandleFinally, Resume 55866B.
  //Das Original hatte hier keinen Quelltext-try; der Finally-Koerper
  //@0055860C raeumt nur die verwalteten Lokale (siehe finally unten).
  //Die Nullschleife fuellt auch gen mit 0 (Original: [ebp-8]; im
  //eigenen Build liegt gen auf [ebp-14] und gehoert mit zur Fuellung
  //19 Slots [ebp-4]..[ebp-4C], im Build unter 00586390 geprueft) -
  //ShowMessage liest gen nach der Schleife bedingungslos, auch wenn
  //die Schleife es nie zugewiesen hat (W1036 ist deshalb erwartet).
  try
    Screen.Cursor := crHourGlass;                  //00557EB6-00557EC1 (dx=0FFF5)
    startnr := DataModule2.Table1Nummer.AsInteger; //00557EC6-00557ED8 (vtbl+58)
    gvar_0061F028 := ComboBox1.Text + ' von ';      //00557EDA-00557EF8 (@LStrCat3)
    berufpart := '';                               //00557EFD-00557F00 (@LStrClr)
    if Trim(DataModule2.Table1Beruf.AsString) <> '' then //00557F05-00557F29 (jbe 557F50)
      berufpart := ', ' + DataModule2.Table1Beruf.AsString; //00557F2B-00557F4B
    sub_00550BFC(DataModule2.Table1Name.AsString, nm); //00557F50-00557F6B
    gvar_02536934 := nm + ' ' + DataModule2.Table1Vornamen.AsString +
      berufpart + ' (' + DataModule2.Table1Gebjahr.AsString + ' - ' +
      DataModule2.Table1Stjahr.AsString + ')';      //00557F70-00557FDC (@LStrCatN 9)
    gvar_0061F048 := 0;                            //00557FE1-00557FE3
    gvar_0061F038 := '';                           //00557FE8-00557FED
    gvar_0061F014 := '';                           //00557FF2-00557FF7
    gvar_0061F018 := '';                           //00557FFC-00558001
    gvar_0061F01C := '';                           //00558006-0055800B
    gvar_0061F020 := '';                           //00558010-00558015
    gvar_0061F024 := '';                           //0055801A-0055801F
    gvar_0061F02C := '0';                          //00558024-0055802E
    gvar_0061F030 := '';                           //00558033-00558038
    gvar_0061F04C := 0;                            //0055803D-0055803F
    gvar_0061F040 := '';                           //00558044-00558049
    gvar_0061F050 := TStringList.Create;           //0055804E-0055805A
    gvar_0061F050.Sorted := True;                  //0055805F-00558066
    gvar_0061F050.Duplicates := dupIgnore;         //0055806B-00558070 ([eax+1D])
    gvar_0061F054 := TStringList.Create;           //00558074-00558080
    gvar_0061F054.Sorted := True;                  //00558085-0055808C
    gvar_0061F054.Duplicates := dupIgnore;         //00558091-00558096 ([eax+1D])
    anz := StrToInt(Edit1.Text);                   //0055809A-005580B3
    DataModule2.Table8.Open;                       //005580B5-005580C2
    DataModule2.Table8.IndexName := '';            //005580C7-005580D6 (xor edx)
    DataModule2.Table9.Open;                       //005580DB-005580E8
    DataModule2.Table9.IndexName := '';            //005580ED-005580FC
    DataModule2.Table15.Open;                      //00558101-0055810E
    DataModule2.Table15.IndexName := 'num';        //00558113-00558125
    DataModule2.Table17.Open;                      //0055812A-00558137
    DataModule2.Table17.IndexName := '';           //0055813C-0055814B
    DataModule2.Table18.Open;                      //00558150-0055815D
    DataModule2.Table18.IndexName := 'num';        //00558162-00558174
    DataModule2.Table14.Close;                     //00558179-00558186
    DataModule2.Table14.EmptyTable;                //0055818B-00558198
    DataModule2.Table14.Open;                      //0055819D-005581AA
    sub_00550AB8(startnr, s6);                     //005581AF-005581B4
    gvar_0061F020 := s6;                           //005581B9-005581C1
    for i := 1 to anz do                           //005581C6-0055824C (test/jle, inc/dec/jne)
    begin
      if Trim(gvar_0061F020) <> '' then            //005581D3-005581E4 (jbe 55824A)
      begin
        Form1.roem(i, roemtext);                   //005581E6-005581F2
        gvar_0061F02C := roemtext;                 //005581F7-005581FF
        gvar_0061F04C := i;                        //00558204
        //0055820A-00558224: tote Rechnung - das Original berechnete
        //Round(Length(gvar_0061F020)/6) (fild / fdiv dword 6 / @ROUND)
        //und ueberschrieb EAX und EDX unmittelbar danach mit den
        //naechsten beiden Anweisungen; eine Quelltext-Anweisung kann D7
        //dazu nicht kompiliieren (bare Round(...) -> E2014), deshalb
        //steht die Berechnung hier nur als Kommentar und bleibt ohne
        //Wirkung.
        gvar_0061F01C := gvar_0061F020;            //00558225-00558230
        gvar_0061F020 := '';                       //00558235-0055823A
        Nachliste;                                 //0055823F-00558242
        gen := i;                                  //00558247
      end;
    end;
    alphlist;                                      //0055824E-00558251
    Screen.Cursor := crDefault;                    //00558256-0055825F (edx=0)
    ShowMessage(IntToStr(gen) + ' Generation(en) / ' +
      IntToStr(gvar_0061F048 + 1) + ' Personen gefunden.'); //00558264-0055829D (@LStrCatN 4)
    //005582A2-00558605: Berichts-Vorbereitung. EBX ist die Form15-Instanz
    //(gvar_0061EF10), Self steht auf [ebp-4]. Die Form15-Komponenten werden
    //ueber die in Unit15 dokumentierten Feld-Offsets adressiert (f2F0
    //QuickRep1, f2F4 QRBand1, f2F8 QRLabel1, f2FC QRLabel2, f300 QRShape1,
    //f304 QRShape3, f308 QRBand3, f310 QRMemo1, f358 QRBand4, f350/354
    //QRDBText1/2, f368 QRLabel3); die Form16-Offsets (f34C SpeedButton3,
    //f350 SpeedButton6, f358 Button9, f35C Label5) stehen in Unit16.
    Form15.QRMemo1.Enabled := True;                 //005582A2-005582AE (vtbl+64)
    Form15.QRMemo1.Left := 5;                       //005582B1-005582BE
    Form15.QRMemo1.Width := Form1.DBMemo1.Width;    //005582C3-005582D3 (Form1+408, +48 = Width)
    Form15.QRMemo1.Font.Size := Form1.Memo1.Font.Size; //005582E0-00558307 (Form1+40C Memo1, +68 Font)
    Form15.QRMemo1.Lines.Clear;                     //0055830C-0055831C (QRMemo+258, vtbl+44)
    DataModule2.Table14.Open;                       //0055831F-0055832C
    DataModule2.Table14.First;                      //00558331-0055833E
    Form15.QuickRep1.DataSet := DataModule2.Table14; //00558343-00558363 (TQuickRep.SetDataSet)
    Form1.QRDefault;                                //0055835D-00558366
    Form15.QRBand1.Height := $37;                   //00558369-00558376 (55)
    Form15.QRBand3.Height := $14;                   //0055837B-00558388 (20)
    Form15.QRBand4.Height := $18;                   //0055838D-0055839A (24)
    Form15.QRShape1.Enabled := True;                //0055839F-005583AB (vtbl+64)
    Form15.QRShape3.Enabled := True;                //005583AE-005583BA (vtbl+64)
    Form15.QRLabel2.Visible := True;                //005583BD-005583C8
    Form15.QRLabel2.Enabled := True;                //005583CC-005583D8 (vtbl+64)
    Form15.QRShape3.Visible := True;                //005583DB-005583E6
    Form15.QRLabel3.Caption := ComboBox1.Text;      //005583EA-0055840B (GetText -> [ebp-54])
    Form15.QRDBText1.DataSet := DataModule2.Table14; //0055840B-00558420
    Form15.QRDBText2.DataSet := DataModule2.Table14; //00558425-0055843A
    Form15.QRDBText1.DataField := 'zeile';          //0055843F-0055844C (Literal 55871C)
    Form15.QRDBText2.DataField := 'nm';             //00558451-0055845E (Literal 55872C)
    Form15.QRDBText1.Font.Size := 10;               //00558463-00558473
    Form15.QRDBText2.Font.Size := 10;               //00558478-00558488
    Form15.QRDBText1.Alignment := taLeftJustify;    //0055848D-00558499 (vtbl+E0, edx=0)
    Form15.QRDBText2.Alignment := taLeftJustify;    //0055849F-005584AB (vtbl+E0, edx=0)
    Form15.QRDBText1.Left := $41;                   //005584B1-005584BE (65)
    Form15.QRDBText1.Width := $280;                 //005584C3-005584D0 (640)
    Form15.QRDBText1.Enabled := True;               //005584D5-005584E1 (vtbl+64)
    Form15.QRDBText2.Enabled := True;               //005584E4-005584F0 (vtbl+64)
    Form15.QRDBText2.Left := 10;                    //005584F3-00558500
    Form15.QRDBText2.Width := 50;                   //00558505-00558512
    Form15.QRMemo1.Lines.Clear;                     //00558517-00558527 (zweites Clear)
    Form15.QRLabel1.Caption := gvar_0061F028;       //0055852A-00558538
    if Trim(gvar_02536934) <> '' then               //0055853D-00558550 (jbe 558567)
      Form15.QRLabel2.Caption := gvar_02536934;     //00558552-00558562
    DataModule2.Table14.Open;                       //00558567-00558574
    Form16.Label5.Visible := True;                  //00558579-00558588
    Form16.Button9.Visible := True;                 //0055858D-0055859C
    Form16.SpeedButton3.Visible := True;            //005585A1-005585B0
    Form16.SpeedButton6.Visible := False;           //005585B5-005585C4 (xor edx)
    Form15.QuickRep1.Page.Columns := 1;             //005585C9-005585DC (QuickRep+2BC, TQRPage.SetColumns)
    gvar_02536434 := ComboBox1.Text;                //005585E1-005585FA (GetText -> [ebp-5C], @LStrAsg)
  finally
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
  end;
end;

procedure TForm19.RadioButton2Click(Sender: TObject);
begin
  //005511C0: alle Selektions-CheckBoxen abwaehlen.
  CheckBox1.Checked := False;
  CheckBox2.Checked := False;
  CheckBox3.Checked := False;
  CheckBox4.Checked := False;
  CheckBox5.Checked := False;
  CheckBox6.Checked := False;
  CheckBox7.Checked := False;
  CheckBox8.Checked := False;
  CheckBox9.Checked := False;
  CheckBox10.Checked := False;
  CheckBox11.Checked := False;
  CheckBox12.Checked := False;
  CheckBox13.Checked := False;
  CheckBox14.Checked := False;
  CheckBox15.Checked := False;
  CheckBox16.Checked := False;
  CheckBox17.Checked := False;
end;

procedure TForm19.Button1Click(Sender: TObject);
begin
  //005512D8: Positionszahl in Edit1 um 1 verkleinern (unter 1 nicht).
  if Edit1.Text > '1' then
    Edit1.Text := IntToStr(StrToInt(Edit1.Text) - 1);
end;

procedure TForm19.BitBtn2Click(Sender: TObject);
begin
  //0055108C: Form19.Mode := 2 und Form1 anzeige neu aufbauen.
  { gvar_0061F010 ist hier Form19; Form1 global per gvar_02536908^. }
  Form19.Mode := 2;
  Form1.anzeigen;
end;

procedure TForm19.RadioButton1Click(Sender: TObject);
begin
  //005510A8: alle Selektions-CheckBoxen anwaehlen.
  CheckBox1.Checked := True;
  CheckBox2.Checked := True;
  CheckBox3.Checked := True;
  CheckBox4.Checked := True;
  CheckBox5.Checked := True;
  CheckBox6.Checked := True;
  CheckBox7.Checked := True;
  CheckBox8.Checked := True;
  CheckBox9.Checked := True;
  CheckBox10.Checked := True;
  CheckBox11.Checked := True;
  CheckBox12.Checked := True;
  CheckBox13.Checked := True;
  CheckBox14.Checked := True;
  CheckBox15.Checked := True;
  CheckBox16.Checked := True;
  CheckBox17.Checked := True;
end;

procedure TForm19.Button2Click(Sender: TObject);
begin
  //0055137C: Positionszahl in Edit1 um 1 vergroessern.
  Edit1.Text := IntToStr(StrToInt(Edit1.Text) + 1);
end;

procedure TForm19.Namgeb;
begin
  { TODO: Listing fehlt noch - Originaladresse siehe Deklaration. }
end;

procedure TForm19.FormShow(Sender: TObject);
begin
  { 005587E0: Beim Aufmachen des Dialogs wird die erste Auswahl in
    der ComboBox uebernommen und Table29 ohne Index eroeffnet. }
  ComboBox1.Text := ComboBox1.Items[0];
  DataModule2.Table29.IndexName := '';
end;

procedure TForm19.BitBtn1Click(Sender: TObject);
begin
  { 00558730: Nachfahren-Liste erzeugen, falls der Modus 'Nach'
    gesetzt ist. Bei alphabetischer Sortierung werden die beiden
    CheckBoxen zurueckgesetzt. }
  if gvar_0253692C = 'Nach' then
    nachf;
  if Pos('alph', ComboBox1.Text) = 0 then
  begin
    CheckBox7.Checked := False;
    CheckBox8.Checked := False;
  end;
end;

procedure TForm19.Nachliste;
begin
  { TODO: Listing fehlt noch - Originaladresse siehe Deklaration. }
end;


end.
