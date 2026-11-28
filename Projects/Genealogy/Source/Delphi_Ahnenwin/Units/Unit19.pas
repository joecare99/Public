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
    procedure Namgeb(ANR: Integer); //005513EC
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
var
  sl: TStringList;           //[ebp-4]   TStringList der aufzubauenden Zeilen
  s: AnsiString;             //[ebp-8]   Namens-/Datums-Bruchstueck
  datum: AnsiString;         //[ebp-0C]  Datumsschluessel (#15 + J/M/T)
  len: Integer;              //[ebp-10]  Length(gvar_0061F038)
  sechs: AnsiString;         //[ebp-14]  6-Zeichen-Block (Nummer)
  block: AnsiString;         //[ebp-20]  6-Zeichen-Block fuer StrToInt
  tmp: AnsiString;           //[ebp-24]/[ebp-58]/[ebp-8C] Trim-Ergebnisse
  d1, d2, d3: AnsiString;    //[ebp-34..3C]/[ebp-68..70]/[ebp-9C..A4] Datumsteile
  dat, norm: AnsiString;     //[ebp-30]/[ebp-64]/[ebp-98] und [ebp-2C]/[ebp-60]/[ebp-94]
  fj, fm, ft: AnsiString;    //[ebp-40]/[ebp-48]/[ebp-50] Format-Ergebnisse
  i, n: Integer;             //EBX/ESI   Schleifenzaehler / Blockanzahl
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
    //00557650-0055765B: innerer Exception-Frame (push ebp / push 557CF8 /
    //push fs:[eax] / mov fs:[eax],esp); Handler 557CF8 -> @HandleFinally,
    //Resume 557CFD -> 00557CCD. Der Quelltext-try wird beim Abbau
    //00557CC0..00557CF7 dokumentiert (KONVENTION).
    try
      sl := TStringList.Create;                        //0055765E-0055766A (dl=1)
      len := Length(gvar_0061F038);                    //0055766D-00557677 (@LStrLen -> [ebp-10])
      //0055767A-00557688: fild [ebp-10], fdiv [557DB0] = 7:Single, @ROUND
      //-> ESI. Im Gegensatz zur toten Rechnung in nachf (0055820A) wird
      //das Ergebnis hier als Schleifengrenze benutzt.
      n := Round(len / 7);
      //0055768A-0055768C: test esi,esi / jle 00557BAF ueberspringt die
      //Schleife bei n <= 0 (for i := 1 to n hat hier dieselbe Wirkung).
      for i := 1 to n do
      begin
        //00557692: EBX := 1 (i), 00557697/0055769A: @LStrClr([ebp-8]).
        s := '';
        //0055769F-005576AC: @LStrLAsg([ebp-0C], 557DBC). Das Literal ist
        //9 Zeichen: #15 + 8 Leerzeichen (IDA zeigt nur die Leerzeichen;
        //Laengenfeld 557DB8 = 9, spaeter LStrDelete(...,9) bei 00557C86).
        datum := #15 + '        ';
        //005576AC-005576C7: EDI = (i-1)*8-(i-1)+1 = (i-1)*7+1, dann
        //@LStrCopy(gvar_0061F038, EDI, 6) -> [ebp-14].
        sechs := Copy(gvar_0061F038, (i - 1) * 7 + 1, 6);
        //005576CC-005576D9: @LStrCmp([ebp-14],'000000') / je 00557BA7
        //-> eine rein numerische (unbesetzte) Nummer wird ausgelassen.
        if sechs = '000000' then
          Continue;
        //005576DF-005576EF: @LStrCopy(gvar_0061F038, (i-1)*7+1, 6) -> [ebp-20]
        block := Copy(gvar_0061F038, (i - 1) * 7 + 1, 6);
        //005576F4-00557715: StrToInt(block) als Variant (varInteger in
        //[ebp-1C]/[ebp-18]) an Table9.FindKey (DataModule2+9C, ecx=0 =
        //ein Schluesselwert). Die 6 Ziffern sind der Tabellenschluessel.
        DataModule2.Table9.FindKey([StrToInt(block)]);
        //0055771A-0055773E: Table9Gebjahr.AsString (vtbl+60) -> [ebp-28],
        //Trim -> [ebp-24], cmp/jbe 00557874. Leeres Gebjahr fuehrt zur
        //Taufdatum-Pruefung (Teil 2c).
        tmp := Trim(DataModule2.Table9Gebjahr.AsString);
        if tmp <> '' then
        begin
          //00557744-00557793: fuenf @LStrCatN-Argumente in push-Reihenfolge
          //= Ergebnisreihenfolge (Präzedenz nachf 00557F70..DC).
          d1 := DataModule2.Table9Gebtag.AsString;     //[ebp-34]  (+894)
          d2 := DataModule2.Table9Gebmonat.AsString;   //[ebp-38]  (+898)
          d3 := DataModule2.Table9Gebjahr.AsString;    //[ebp-3C]  (+89C)
          dat := d1 + '.' + d2 + '.' + d3;             //00557796-0055779E
          sub_00550DA0(dat, norm);                     //005577A3-005577AE
          s := s + ' * ' + norm;                       //005577AE-005577B9 (@LStrCat3)
          //005577BE-0055786A: push #15 (557DF8) + versteckter
          //Format-Ergebniszeiger @[ebp-40] auf dem Stack; Format('%4s',
          //[jahr]) schreibt nach [ebp-40], '%2s' nach [ebp-48]/[ebp-50];
          //@LStrCatN(4) setzt datum = #15 + jahr + monat + tag ( ueberschreibt
          //den 9-Zeichen-Platzhalter von 0055769F).
          fj := Format('%4s', [DataModule2.Table9Gebjahr.AsString]);
          fm := Format('%2s', [DataModule2.Table9Gebmonat.AsString]);
          ft := Format('%2s', [DataModule2.Table9Gebtag.AsString]);
          datum := #15 + fj + fm + ft;                 //00557862-0055786A
          //0055786F jmp 005579D5 -> direkt zur Sterbedatum-Pruefung.
        end
        else
        begin
          //00557874-00557898: Table9Taufjahr.AsString (+8AC) -> [ebp-5C],
          //Trim -> [ebp-58], cmp/jbe 005579D5 (leer = kein Taufdatum).
          tmp := Trim(DataModule2.Table9Taufjahr.AsString);
          if tmp <> '' then
          begin
            //0055789E-005578F8: tauftag + '.' + taufmonat + '.' + taufjahr
            //(+8A4/+8A8/+8AC), @LStrCatN(5) -> [ebp-64].
            d1 := DataModule2.Table9Tauftag.AsString;     //[ebp-68]
            d2 := DataModule2.Table9Taufmonat.AsString;   //[ebp-6C]
            d3 := DataModule2.Table9Taufjahr.AsString;    //[ebp-70]
            dat := d1 + '.' + d2 + '.' + d3;             //005578F3-005578F8
            sub_00550DA0(dat, norm);                     //00557900-0055790B
            s := s + ' ~ ' + norm;                       //0055790B-00557913 (557E1C)
            //00557918-005579D0: #15 + %4s(taufjahr) + %2s(taufmonat) +
            //%2s(tauftag); Ergebnis [ebp-74]/[ebp-7C]/[ebp-84].
            fj := Format('%4s', [DataModule2.Table9Taufjahr.AsString]);
            fm := Format('%2s', [DataModule2.Table9Taufmonat.AsString]);
            ft := Format('%2s', [DataModule2.Table9Tauftag.AsString]);
            datum := #15 + fj + fm + ft;                 //005579C2-005579D0
          end;
        end;
        //005579D5-00557A05: Table9Stjahr.AsString (+8C4) -> [ebp-90],
        //Trim -> [ebp-8C], cmp/jbe 00557AAB (unabhaengig vom Geb-/Tauf-Zweig).
        tmp := Trim(DataModule2.Table9Stjahr.AsString);
        if tmp <> '' then
        begin
          //00557A0B-00557A82: sttag + '.' + stmonat + '.' + stjahr
          //(+8BC/+8C0/+8C4), @LStrCatN(5) -> [ebp-98].
          d1 := DataModule2.Table9Sttag.AsString;        //[ebp-9C]
          d2 := DataModule2.Table9Stmonat.AsString;      //[ebp-A0]
          d3 := DataModule2.Table9Stjahr.AsString;       //[ebp-A4]
          dat := d1 + '.' + d2 + '.' + d3;              //00557A77-00557A82
          sub_00550DA0(dat, norm);                      //00557A87-00557A93
          //00557A98-00557AA6: @LStrCatN(3) mit s, ' + ', norm (557E28).
          s := s + ' + ' + norm;
        end;
        //00557AAB-00557ABC: gvar_0253692C (aus 61D4E0) mit 'Vorf'
        //vergleichen (@LStrCmp, 557E34), jne 00557B2A.
        if gvar_0253692C = 'Vorf' then
        begin
          //00557ABE-00557B25: @LStrCatN(6) inpush-Reihenfolge =
          //Ergebnisreihenfolge: Table9Name (+880), ' ', Table9Vornamen
          //(+884), datum ([ebp-0C]), s ([ebp-8]), '$' (557E44) -> [ebp-0A8],
          //dann TStringList.Add (vtbl+38). Der 'Nach'-Zweig baut exakt
          //dieselbe Zeile (Original-Quirk: beide lesen +880/+884).
          sl.Add(DataModule2.Table9Name.AsString + ' ' +
            DataModule2.Table9Vornamen.AsString + datum + s + '$');
        end
        //00557B2A-00557B3B: Vergleich mit 'Nach' (557E50), jne 00557BA7.
        else if gvar_0253692C = 'Nach' then
        begin
          //00557B3D-00557BA4: [ebp-0B8] = +880, [ebp-0BC] = +884,
          //Ergebnis [ebp-0B4], Add - identisch zum Vorf-Zweig.
          sl.Add(DataModule2.Table9Name.AsString + ' ' +
            DataModule2.Table9Vornamen.AsString + datum + s + '$');
        end;
        //00557BA7-00557BA9: inc ebx / dec esi / jne 00557697 (naechster
        //Block). Das '$' steht am ENDE der Zeile; der spaetere
        //Copy(Pos('$')+1,19) liefert deshalb leer (siehe Teil 2e).
      end;
      //00557BAF-00557BB9: sl.Sorted := True (dl=1, TStringList.SetSorted).
      sl.Sorted := True;
      //00557BB9-00557BC6: esi := sl.Count - 1 (GetCount vtbl+14);
      //jl 00557CC0 ueberspringt die Ausgabe bei einer leeren Liste.
      //00557BCC-00557BCD: inc esi, ebx := 0.
      for i := 0 to sl.Count - 1 do
      begin
        //00557BCF-00557BDC: s := sl.Strings[i] (Get vtbl+0C -> [ebp-8]).
        s := sl.Strings[i];
        //00557BDC-00557BE9: Table14.Append (DataModule2+0E0).
        DataModule2.Table14.Append;
        //00557BEE-00557C05: zweites Get nach [ebp-0C4] fuer Pos('$').
        //00557C05-00557C33: Copy(sl[i], Pos('$',sl[i])+1, 19) -> [ebp-0C0]
        //(@LStrPos/@LStrCopy, versteckter Ergebniszeiger @[ebp-0C0]).
        //Da das '$' am Ende der Zeile steht (Teil 2d), ist das Ergebnis
        //fuer jede Zeile leer - Original-Quirk, bewusst nicht "korrigiert".
        //00557C38-00557C4D: Table14Nm.AsString := Copy(...) ([eax+1EC], vtbl+0B0).
        DataModule2.Table14Nm.AsString := Copy(sl[i], Pos('$', sl[i]) + 1, 19);
        //00557C53-00557C6A: Delete(s, Pos('$',s), 19) - entfernt das '$'.
        Delete(s, Pos('$', s), 19);
        //00557C6F-00557C86: Delete(s, Pos(#15,s), 9) - entfernt den
        //9-Zeichen-Datumsschluessel (#15 + J/M/T bzw. Platzhalter).
        Delete(s, Pos(#15, s), 9);
        //00557C8B-00557C9D: Table14Zeile.AsString := s ([eax+1E8], vtbl+0B0).
        DataModule2.Table14Zeile.AsString := s;
        //00557CA3-00557CB2: Table14.Post (vtbl+248).
        DataModule2.Table14.Post;
        //00557CB8-00557CBA: inc ebx / dec esi / jne 00557BCF.
      end;
    finally
      //00557CC0-00557CC8: innerer Frame wird abgebaut (xor eax,eax /
      //pop edx / 2x pop ecx / mov fs:[eax],edx / push 557CFF).
      //00557CCD-00557CD8: verschachtelter Exception-Frame (push 557CED);
      //Handler 557CED -> @HandleAnyException, @DoneExcept @00557CF2,
      //Normalende jmp 557CF7. Das entspricht einem try..except mit
      //leerem Except-Koerper um sl.Free. Der aeussere innere Handler
      //00557CF8 -> @HandleFinally, Resume 00557CFD -> 00557CCD.
      try
        sl.Free;                                     //00557CDB-00557CE3 (TObject.Free)
      except
      end;
    end;
    //00557CFF: Sprungziel des CheckBox7-Guards (je 00557546). Ohne
    //gesetzte Box wird nur dieser Rest ausgefuehrt.
    //00557D07-00557D13: Pos('Vor', gvar_0253692C) > 0 (@LStrPos,
    //Literal 557E60), jle 00557D41.
    if Pos('Vor', gvar_0253692C) > 0 then
    begin
      //00557D15-00557D3C: weiteres try..except mit leerem Koerper
      //(Handler 557D37 -> @HandleAnyException, @DoneExcept 00557D3C,
      //Normalende jmp 00557D41). gvar_0061F058 ist in AHNGlobals als
      //Integer deklariert, im Original aber ein Objektzeiger
      //(mov eax,[0061F058] / call TObject.Free) - daher der Cast.
      try
        TObject(Pointer(gvar_0061F058)).Free;        //00557D23-00557D28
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
    //oben als try/finally mit try/except um sl.Free nachgebildet; die
    //W1036 fuer sl ist erwartungskonform, weil die Original-Prolog-
    //Nullschleife [ebp-4] (= sl) auf 0 setzt, bevor Create laeuft.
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

procedure TForm19.Namgeb(ANR: Integer);
var
  s: AnsiString;             //[ebp-8]  Zeilen-Builder (immer wieder ab gvar_0061F034 neu)
  row: AnsiString;           //[ebp-14] Teilstueck der fertigen Zeile
  dat: AnsiString;           //[ebp-30] Tag.Monat.Jahr vor der Normalisierung
  norm: AnsiString;          //[ebp-2C] Ergebnis von sub_00550DA0
  t1, t2, t3: AnsiString;   //Tag/Monat/Jahr der vier Datum-Bloecke
  ort: AnsiString;           //Geb-/Tau-/Sterbe-/Begor(t)
  fld: AnsiString;           //freier Feldwert (Quelle, Quelleg/let/s, Taufpat...)
  tmp: AnsiString;           //Trim-Ergebnis der Gate-Felder
begin
  { (005513EC) Namgeb - Namenszeilen-Geoeffneteinfuegung: baut fuer die
    in Datenbank-Tabelle 9 (gemeinsame Persoentabelle) stehende Person
    aus gvar_0061F034 (Name Vornamen[, Beruf] (Von - Bis)) die einzelnen
    Ausgabeeintraege und haengt sie der Reihe nach in Table14 an; die
    Woerter (Ge-b-/Tau-/Sterbe-/Beginnorte) wandern zusaetzlich
    geordnet in gvar_0061F054. }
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
    //00551416-0055141F: @LStrLAsg([ebp-8], gvar_0061F034): Zeilen-Start.
    s := gvar_0061F034;
    //00551424-0055144F: CheckBox2.GetChecked (ebx+2FC, vtbl+C4), test al;
    //je 005514AF ueberspringt den Qu.-Block. Quelle roh -> [ebp-10],
    //Trim -> [ebp-0C], cmp/jbe4: leer = Block aus.
    if CheckBox2.Checked and (Trim(DataModule2.Table9Quelle.AsString) <> '') then
    begin
      //00551457-005514A9: Table14.Append ([esi+0E0], vtbl+248 Post
      //später). CatN(3): Row := gvar + 'Qu.: ' (551F84) + Quelle;
      //SetAsString auf Table14Zeile ([esi+1E8], vtbl+0B0).
      DataModule2.Table14.Append;
      row := s + 'Qu.: ' + DataModule2.Table9Quelle.AsString;
      DataModule2.Table14Zeile.AsString := row;
      DataModule2.Table14.Post;
    end;
    //005514AF-005515F6: Geburts-Block. Gate: ja 005514F5 (05 je) wenn
    //Trim(Table9Gebjahr.AsString) <> '' ODER Trim(Table9Gebort) <> ''
    //(005514CE/005514EF); leer = Sprung hinter den Block (00551679).
    tmp := Trim(DataModule2.Table9Gebjahr.AsString);
    if tmp = '' then
      tmp := Trim(DataModule2.Table9Gebort.AsString);
    if tmp <> '' then
    begin
      //005514F5-005515EE: CatN(5): dat := Gebtag (894) + '.' (551FA0) +
      //Gebmonat (898) + '.' + Gebjahr (89C); sub_00550DA0 normalisiert,
      //dann CatN(3): s := s + normalisiertes Datum.
      t1 := DataModule2.Table9Gebtag.AsString;
      t2 := DataModule2.Table9Gebmonat.AsString;
      t3 := DataModule2.Table9Gebjahr.AsString;
      dat := t1 + '.' + t2 + '.' + t3;               //00551508-0055154D
      sub_00550DA0(dat, norm);                       //00551553-00551568
      s := s + norm;                                 //00551563 (CatN-3)
      //00551570-0055158B: CatN(3): s := s + ' ' (551FAC) + Gebort (8A0).
      ort := DataModule2.Table9Gebort.AsString;
      s := s + ' ' + ort;
      //00551590-005515D0: erneut CheckBox2; wenn Quelleg (8E0) <> '',
      //dann CatN(4): s := s + ' [' (551FB8) + Quelleg + ']'.
      if CheckBox2.Checked and (Trim(DataModule2.Table9Quelleg.AsString) <> '') then
        s := s + ' [' + DataModule2.Table9Quelleg.AsString + ']';
      //005515F0-005515FD: Table14.Append; 005515FF-00551609:
      //Table14Zeile.SetAsString(s) (Destination [ebp-8], vtbl+0B0).
      DataModule2.Table14.Append;
      DataModule2.Table14Zeile.AsString := s;
      //00551610-0055161A: Table14.Post (vtbl+248).
      DataModule2.Table14.Post;
    end;
    //00551679-00551761: Tauf-Block. Gate: Trim(Taufjahr 8AC) <> '' oder
    //Trim(Taufort 8B0) <> '' (00551694 ja 005516BF; 005516B9 jbe 00551876).
    tmp := Trim(DataModule2.Table9Taufjahr.AsString);
    if tmp = '' then
      tmp := Trim(DataModule2.Table9Taufort.AsString);
    if tmp <> '' then
    begin
      //005516BF-0055171E: CatN(5): dat := Tauftag (8A4) + '.' (551FA0) +
      //Taufmonat (8A8) + '.' + Taufjahr (8AC) - die beiden ueberbleibenden
      //Stapel-Aerzte (gvar_0061F034, '~ ' 551FDC) duerfen hier NICHT rein;
      //der Compiler balanciert den Stack selbst. Der Compiler hat die
      //Literalen vorher fuer das Ergebnis [ebp-74] gepusht.
      t1 := DataModule2.Table9Tauftag.AsString;
      t2 := DataModule2.Table9Taufmonat.AsString;
      t3 := DataModule2.Table9Taufjahr.AsString;
      dat := t1 + '.' + t2 + '.' + t3;
      sub_00550DA0(dat, norm);                     //00551720-0055172B
      //00551725-00551730: CatN(3) mit ueberbleibenden (nicht balancierten)
      //Pushes von 005516BF/005516C5: s := gvar_0061F034 + '~ ' + norm.
      //(Original-Quirk: s wird damit NOCHMALS komplett neu aufgebaut,
      //nicht an die Geburtszeile angehaengt.)
      s := gvar_0061F034 + '~ ' + norm;
      //00551735-0055175E: CatN(3): s := s + ' ' (551FAC) + Taufort (8B0).
      ort := DataModule2.Table9Taufort.AsString;
      s := s + ' ' + ort;
      //00551763-005517D0: wenn CheckBox2 und Trim(Quelle-let 8E4) <> '',
      //dann CatN(4): s := s + ' [' (551FB8) + Quelle-let + ']'.
      if CheckBox2.Checked and (Trim(DataModule2.Table9Quellet.AsString) <> '') then
        s := s + ' [' + DataModule2.Table9Quellet.AsString + ']';
      //005517D5-0055180F: Table14.Append + Zeile.SetAsString(s) + Post.
      DataModule2.Table14.Append;
      DataModule2.Table14Zeile.AsString := s;
      DataModule2.Table14.Post;
      //00551805-00551873: wenn Trim(Taufort) <> '': gvar_0061F054.Add(
      //  Taufort + #15 (551FD0) + gvar_0061F030 ) - Orts-Haenge-Gegner.
      if Trim(DataModule2.Table9Taufort.AsString) <> '' then
        gvar_0061F054.Add(DataModule2.Table9Taufort.AsString + #15 + gvar_0061F030);
    end;
    //00551876-0055191A: Taufpatron-Block (CheckBox13, +318).
    if CheckBox13.Checked and (Trim(DataModule2.Table9Taufpat.AsString) <> '') then
    begin
      //005518B9-0055191A: Table14.Append; CatN(3): row := gvar +
      //'TP: ' (551FE8) + Taufpat; SetAsString; Post.
      DataModule2.Table14.Append;
      row := gvar_0061F034 + 'TP: ' + DataModule2.Table9Taufpat.AsString;
      DataModule2.Table14Zeile.AsString := row;
      DataModule2.Table14.Post;
    end;
    //00551920-00551BA9: Sterbe-Block. Gate: Trim(Stjahr 8C4) <> '' oder
    //Trim(Stort 8C8) <> '' (Sonst jbe 00551BC5 - Ende des Blocks).
    tmp := Trim(DataModule2.Table9Stjahr.AsString);
    if tmp = '' then
      tmp := Trim(DataModule2.Table9Stort.AsString);
    if tmp <> '' then
    begin
      //0055197E-005519F4: CatN(5): dat := Sttag (8BC) + '.' (551FA0) +
      //Stmonat (8C0) + '.' + Stjahr (8C4); danach sub_00550DA0 -> [norm]
      //und CatN(3) mit ueberbleibenden Pushes (gvar, '+ ' 551FF8):
      //s := gvar_0061F034 + '+ ' + norm. (Quirk: s wird neu aufgebaut.)
      t1 := DataModule2.Table9Sttag.AsString;
      t2 := DataModule2.Table9Stmonat.AsString;
      t3 := DataModule2.Table9Stjahr.AsString;
      dat := t1 + '.' + t2 + '.' + t3;
      sub_00550DA0(dat, norm);
      s := gvar_0061F034 + '+ ' + norm;
      //00551A12-00551A3B: CatN(3): s := s + ' ' (551FAC) + Stort (8C8).
      ort := DataModule2.Table9Stort.AsString;
      s := s + ' ' + ort;
      //00551A40-00551AAD: wenn CheckBox6 (+310) und Trim(Todesurs 8CC) <> '',
      //dann CatN(4): s := s + ' (' (552004) + Todesurs + ')' (552010).
      if CheckBox6.Checked and (Trim(DataModule2.Table9Todesurs.AsString) <> '') then
        s := s + ' (' + DataModule2.Table9Todesurs.AsString + ')';
      //00551AB2-00551B1F: wenn CheckBox2 und Trim(Quelles 8E8) <> '',
      //dann CatN(4): s := s + ' [' + Quelles + ']'.
      if CheckBox2.Checked and (Trim(DataModule2.Table9Quelles.AsString) <> '') then
        s := s + ' [' + DataModule2.Table9Quelles.AsString + ']';
      //00551B24-00551B4E: Table14.Append + Zeile.SetAsString(s) + Post.
      DataModule2.Table14.Append;
      DataModule2.Table14Zeile.AsString := s;
      DataModule2.Table14.Post;
      //00551B54-00551BC2: wenn Trim(Stort) <> '': gvar_0061F054.Add(
      //  Stort + #15 (551FD0) + gvar_0061F030 ).
      if Trim(DataModule2.Table9Stort.AsString) <> '' then
        gvar_0061F054.Add(DataModule2.Table9Stort.AsString + #15 + gvar_0061F030);
    end;
    //00551BC5-00551DF5: Beginn-Block. Gate: Trim(Begjahr 8D8) <> '' oder
    //Trim(Begort 8DC) <> '' (jbe 00551DF8 = ueber Table14-Kommentar-Block).
    tmp := Trim(DataModule2.Table9Begjahr.AsString);
    if tmp = '' then
      tmp := Trim(DataModule2.Table9Begort.AsString);
    if tmp <> '' then
    begin
      //00551C23-00551C9F: CatN(5): dat := Begtag (8D0) + '.' + Begmonat
      //(8D4) + '.' + Begjahr (8D8); danach sub_00550DA0 -> norm, dann
      //CatN(3) mit uebriggebliebenen Pushes (gvar, '# ' 55201C):
      //s := gvar_0061F034 + '# ' + norm. (Neu-Aufbau-Quirk wie beim Sterbe-Block.)
      t1 := DataModule2.Table9Begtag.AsString;
      t2 := DataModule2.Table9Begmonat.AsString;
      t3 := DataModule2.Table9Begjahr.AsString;
      dat := t1 + '.' + t2 + '.' + t3;
      sub_00550DA0(dat, norm);
      s := gvar_0061F034 + '# ' + norm;
      //00551CB7-00551CE0: CatN(3): s := s + ' ' (551FAC) + Begort (8DC).
      ort := DataModule2.Table9Begort.AsString;
      s := s + ' ' + ort;
      //00551CE5-00551D52: wenn CheckBox2 und Trim(Quelle-b 8EC) <> '',
      //dann CatN(4): s := s + ' [' + Quelle-b + ']'.
      if CheckBox2.Checked and (Trim(DataModule2.Table9Quelleb.AsString) <> '') then
        s := s + ' [' + DataModule2.Table9Quelleb.AsString + ']';
      //00551D57-00551D81: Table14.Append + Zeile.SetAsString(s) + Post.
      DataModule2.Table14.Append;
      DataModule2.Table14Zeile.AsString := s;
      DataModule2.Table14.Post;
      //00551D87-00551DF5: wenn Trim(Begort) <> '': gvar_0061F054.Add(
      //  Begort + #15 (551FD0) + gvar_0061F030 ).
      if Trim(DataModule2.Table9Begort.AsString) <> '' then
        gvar_0061F054.Add(DataModule2.Table9Begort.AsString + #15 + gvar_0061F030);
    end;
    //00551DF8-00551E9C: Lebensort-Block (CheckBox15, +320).
    if CheckBox15.Checked and (Trim(DataModule2.Table9Lebensort.AsString) <> '') then
    begin
      //00551E3B-00551E9C: Table14.Append; CatN(3): row := gvar +
      //'lebt(e) in ' (552028) + Lebensort; SetAsString; Post.
      DataModule2.Table14.Append;
      row := gvar_0061F034 + 'lebt(e) in ' + DataModule2.Table9Lebensort.AsString;
      DataModule2.Table14Zeile.AsString := row;
      DataModule2.Table14.Post;
    end;
    //00551EA2-00551F27: Kommentar-Block (CheckBox3, +304) - der einzige
    //Block, der ANR als Gate benutzt: if CheckBox3 AND Kommentar <> '' AND
    //ANR = 0, dann Append + Zeile := Kommentar (ohne Praefix gvar!) + Post.
    fld := Trim(DataModule2.Table9Kommentar.AsString);
    if CheckBox3.Checked and (fld <> '') and (ANR = 0) then
    begin
      DataModule2.Table14.Append;
      DataModule2.Table14Zeile.AsString := DataModule2.Table9Kommentar.AsString; //00551EF4-00551F17
      DataModule2.Table14.Post;                                                //00551F1D-00551F27
    end;
    //00551F2D-00551F48: Breite-Abgleich Form1: DBMemo1.Width := Memo1.Width
    //(im Original gelesen via [0061DBD4] = Unit1.Form1-Haengliger).
    Form1.DBMemo1.Width := Form1.Memo1.Width;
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
