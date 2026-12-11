unit AHNOFBParameter;

{-------------------------------------------------------------------------------
  AHNOFBParameter (formerly Unit24) - TForm24, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit24.pas and the original resource
  Source\Projects_AhnenWin\Form24.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Buttons, Forms, Controls, Grids, DB, Dialogs, AHNGlobals, AHNHauptfenster;

type
  TForm24 = class(TForm)
  published
    Label1: TLabel; //2F0
    Label2: TLabel; //2F4
    ListBox1: TListBox; //2F8
    ListBox2: TListBox; //2FC
    ListBox3: TListBox; //300
    ListBox4: TListBox; //304
    Button2: TButton; //308
    Button3: TButton; //30C
    Button4: TButton; //310
    Button5: TButton; //314
    Button6: TButton; //318
    Button7: TButton; //31C
    Panel1: TPanel; //320
    Shape1: TShape; //324
    Panel2: TPanel; //328
    Button9: TButton; //32C
    CheckBox4: TCheckBox; //330
    CheckBox5: TCheckBox; //334
    CheckBox6: TCheckBox; //338
    CheckBox7: TCheckBox; //33C
    CheckBox8: TCheckBox; //340
    CheckBox9: TCheckBox; //344
    Panel3: TPanel; //348
    RadioButton4: TRadioButton; //34C
    RadioButton5: TRadioButton; //350
    SpeedButton1: TSpeedButton; //354
    SpeedButton2: TSpeedButton; //358
    CheckBox2: TCheckBox; //35C
    CheckBox10: TCheckBox; //360
    ListBox5: TListBox; //364
    ListBox6: TListBox; //368
    Button1: TButton; //36C
    Button8: TButton; //370
    Button10: TButton; //374
    Label4: TLabel; //378
    CheckBox1: TCheckBox; //37C
    Panel4: TPanel; //380
    Label3: TLabel; //384
    RadioButton1: TRadioButton; //388
    RadioButton2: TRadioButton; //38C
    RadioButton3: TRadioButton; //390
    CheckBox14: TCheckBox; //394
    CheckBox16: TCheckBox; //398
    CheckBox15: TCheckBox; //39C
    CheckBox17: TCheckBox; //3A0
    Label5: TLabel; //3A4
    CheckBox18: TCheckBox; //3A8
    CheckBox3: TCheckBox; //3AC
    CheckBox11: TCheckBox; //3B0
    procedure RadioButton5Click(Sender: TObject); //0055F5E0
    procedure SpeedButton1Click(Sender: TObject); //0055F698
    procedure SpeedButton2Click(Sender: TObject); //0055F78C
    procedure ListBox4DblClick(Sender: TObject); //0055F11C
    procedure FormClose(sender:tobject;var action:tcloseaction); //0055F144
    procedure RadioButton4Click(Sender: TObject); //0055F528
    procedure Button8Click(Sender: TObject); //0055F8C4
    procedure Button10Click(Sender: TObject); //0055F920
    procedure ListBox5DblClick(Sender: TObject); //0055F954
    procedure CheckBox17Click(Sender: TObject); //0055F7BC
    procedure CheckBox18Click(Sender: TObject); //0055F7E4
    procedure Button1Click(Sender: TObject); //0055F80C
    procedure Button2Click(Sender: TObject); //0055EEAC
    procedure Button4Click(Sender: TObject); //0055EF20
    procedure Button6Click(Sender: TObject); //0055EF48
    procedure Button9Click(Sender: TObject); //0055EE60
    procedure FormShow(Sender: TObject); //0055EE78
    procedure listanz; //0055EC64
    procedure ListBox1DblClick(Sender: TObject); //0055F00C
    procedure ListBox2DblClick(Sender: TObject); //0055F080
    procedure ListBox3DblClick(Sender: TObject); //0055F0F4
    procedure Button3Click(Sender: TObject); //0055EF5C
    procedure Button5Click(Sender: TObject); //0055EFD0
    procedure Button7Click(Sender: TObject); //0055EFF8
  end;

var
  Form24: TForm24;

implementation

uses
  AHNDatenmodul;

{$R ..\Forms\OFBParameter.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm24.RadioButton5Click(Sender: TObject);
begin
  { None of the kinds of the relations is wanted. }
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
end;

procedure TForm24.SpeedButton1Click(Sender: TObject);
begin
  { The print of the family chart is started.  The user gets a warning
    when nothing was selected at all. }
  if (ListBox3.Items.Count = 0) and (ListBox4.Items.Count = 0) and
     (ListBox6.Items.Count = 0) then
    Application.MessageBox('Weder Name noch Ort noch Hofname ausgew' + #228 + 'hlt',
      'OFB-Druck', 0);
  gStrTextWert113 := 'butt1';
  ModalResult := mrCancel;
end;

procedure TForm24.SpeedButton2Click(Sender: TObject);
begin
  gStrTextWert113 := 'butt8';
  ModalResult := mrCancel;
end;

procedure TForm24.ListBox4DblClick(Sender: TObject);
begin
  { The marked entry is removed. }
  ListBox4.Items.Delete(ListBox4.ItemIndex);
end;

procedure TForm24.FormClose(sender: tobject; var action: tcloseaction);
var
  I: Integer;
begin
  //0055F144: Listeninhalte und Auswahlstatus in die globalen
  //Suchkriterien rueberkopieren ( '%' getrennte Bitmasken-Zustaende ).
  gStrTextWert24 := '';
  for I := 0 to ListBox3.Count - 1 do
    gStrTextWert24 := gStrTextWert24 + ListBox3.Items[I] + '%';
  gStrTextWert242 := '';
  for I := 0 to ListBox4.Count - 1 do
    gStrTextWert242 := gStrTextWert242 + ListBox4.Items[I] + '%';
  gIntWert24 := 0; gIntWert242 := 0; gIntWert243 := 0;
  gIntWert244 := 0; gIntWert245 := 0; gIntWert246 := 0;
  gIntWert247 := 0; gIntWert248 := 0; gIntWert249 := 0;
  gIntWert2410 := 0; gIntWert2411 := 0; gIntWert2412 := 0;
  gIntWert2413 := 0; gIntWert2414 := 0; gIntWert2415 := 0;
  gIntWert2416 := 0; gIntWert2417 := 0; gIntWert2418 := 0;
  if RadioButton1.Checked then gIntWert24 := 1;
  if RadioButton2.Checked then gIntWert242 := 1;
  if RadioButton3.Checked then gIntWert243 := 1;
  if CheckBox1.Checked then gIntWert2416 := 1;
  if CheckBox2.Checked then gIntWert2411 := 1;
  if CheckBox3.Checked then gIntWert2417 := 1;
  if CheckBox4.Checked then gIntWert244 := 1;
  if CheckBox5.Checked then gIntWert245 := 1;
  if CheckBox6.Checked then gIntWert246 := 1;
  if CheckBox7.Checked then gIntWert247 := 1;
  if CheckBox8.Checked then gIntWert248 := 1;
  if CheckBox9.Checked then gIntWert249 := 1;
  if CheckBox10.Checked then gIntWert2410 := 1;
  if CheckBox11.Checked then gIntWert2418 := 1;
  if CheckBox14.Checked then gIntWert2412 := 1;
  if CheckBox16.Checked then gIntWert2413 := 1;
  if CheckBox17.Checked then gIntWert2414 := 1;
  if CheckBox18.Checked then gIntWert2415 := 1;
end;

procedure TForm24.RadioButton4Click(Sender: TObject);
begin
  { All the kinds of the relations are wanted. }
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
end;

procedure TForm24.Button8Click(Sender: TObject);
begin
  { The marked entry is removed from the list of the persons. }
  ListBox6.Items.Delete(ListBox6.ItemIndex);
  if ListBox6.Items.Count = 0 then
  begin
    RadioButton1.Enabled := True;
    RadioButton3.Enabled := True;
  end;
end;

procedure TForm24.Button10Click(Sender: TObject);
begin
  { The list of the persons is cleared. }
  ListBox6.Clear;
  RadioButton1.Enabled := True;
  RadioButton3.Enabled := True;
end;

procedure TForm24.ListBox5DblClick(Sender: TObject);
begin
  { (0055F954) The marked Hofname is moved from ListBox5 into ListBox6.
    The user gets a warning if more than one Hofname is already selected.
    The two choices (RadioButton1 / RadioButton2) are then reset. }
  if ListBox6.Items.Count > 0 then
    ShowMessage('Es kann nur 1 Hofname ausgew' + #228 + 'hlt werden, ' + #13 + #10 +
                'sonst gibt es Durcheinand' + #228 + 'nder.');
  ListBox6.Items.Add(ListBox5.Items[ListBox5.ItemIndex]);
  if ListBox6.Items.Count > 0 then
  begin
    RadioButton1.Enabled := False;
    RadioButton2.Checked := True;
    RadioButton3.Enabled := False;
  end;
end;

procedure TForm24.CheckBox17Click(Sender: TObject);
begin
  { The two choices exclude each other. }
  if not CheckBox17.Checked then
    CheckBox18.Checked := True;
end;

procedure TForm24.CheckBox18Click(Sender: TObject);
begin
  { The two choices exclude each other. }
  if not CheckBox17.Checked then
    CheckBox18.Checked := True;
end;

procedure TForm24.Button1Click(Sender: TObject);
begin
  { (0055F80C) The marked Hofname is moved from ListBox5 into ListBox6.
    This is the same effect as a double click in ListBox5.
    The two choices (RadioButton1 / RadioButton2) are then reset. }
  ListBox6.Items.Add(ListBox5.Items[ListBox5.ItemIndex]);
  if ListBox6.Items.Count > 0 then
  begin
    RadioButton1.Enabled := False;
    RadioButton2.Checked := True;
    RadioButton3.Enabled := False;
  end;
end;

procedure TForm24.Button2Click(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  ListBox3.Items.Add(ListBox1.Items[ListBox1.ItemIndex]);
end;

procedure TForm24.Button4Click(Sender: TObject);
begin
  { The marked entry is removed. }
  ListBox3.Items.Delete(ListBox3.ItemIndex);
end;

procedure TForm24.Button6Click(Sender: TObject);
begin
  { The list is cleared. }
  ListBox3.Clear;
end;

procedure TForm24.Button9Click(Sender: TObject);
begin
  { The lists are rebuilt. }
  Form1.listen_akt;
  listanz;
end;

procedure TForm24.FormShow(Sender: TObject);
begin
  { The lists are filled; the two choices are enabled. }
  listanz;
  RadioButton1.Enabled := True;
  RadioButton3.Enabled := True;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  ListBox1.SetFocus;
end;

procedure TForm24.listanz;
begin
  //0055EC64: Alle sechs Listen werden geleert und aus drei Tabellen neu
  //befuellt: Table12 (Namen) -> ListBox1, Table13 (Orte) -> ListBox2,
  //Table37 (Hofnamen) -> ListBox5; leere Feldwerte bleiben draussen.
  //0055EC79: Exception-Frame (Handler 55EE52 -> jmp @HandleFinally,
  //Resume 55EE59); das Original hatte hier keinen Quelltext-try.
  try
    //0055EC87-55ECDA: ListBox1..6 leeren (vtbl+0D4 = Clear).
    ListBox1.Clear;
    ListBox2.Clear;
    ListBox3.Clear;
    ListBox4.Clear;
    ListBox5.Clear;
    ListBox6.Clear;

    //0055ECDB-55ED4D: Schleife ueber Table12, fuellt ListBox1.
    DataModule2.Table12.Open;                               //0055ECDB
    DataModule2.Table12.First;                              //0055ECE8
    //0055ECF5: jmp zum Schleifen-Test 0055ED3E-55ED4D (FEOF).
    while not DataModule2.Table12.EOF do
    begin
      //0055ECF7-55ED0B: AsString frisch holen, leer -> jbe 55ED31
      //ueberspringt das Add; der Einfueg-Aufruf holt den Wert ein zweites
      //Mal (zwei GetAsString-Temps [ebp-4]/[ebp-8]).
      if DataModule2.Table12Name.AsString <> '' then       //0055ECF7-55ED0B
        ListBox1.Items.Add(DataModule2.Table12Name.AsString); //0055ED0D-55ED30
      DataModule2.Table12.Next;                             //0055ED31
    end;

    //0055ED4F-55EDC1: Schleife ueber Table13, fuellt ListBox2.
    DataModule2.Table13.Open;                               //0055ED4F
    DataModule2.Table13.First;                              //0055ED5C
    //0055ED69: jmp zum Schleifen-Test 0055EDB2-55EDC1 (FEOF).
    while not DataModule2.Table13.EOF do
    begin
      if DataModule2.Table13Ort.AsString <> '' then        //0055ED6B-55ED7F
        ListBox2.Items.Add(DataModule2.Table13Ort.AsString); //0055ED81-55EDA4
      DataModule2.Table13.Next;                             //0055EDA5
    end;

    //0055EDC3-55EE35: Schleife ueber Table37, fuellt ListBox5.
    DataModule2.Table37.Open;                               //0055EDC3
    DataModule2.Table37.First;                              //0055EDD0
    //0055EDDD: jmp zum Schleifen-Test 0055EE26-55EE35 (FEOF).
    while not DataModule2.Table37.EOF do
    begin
      if DataModule2.Table37Hofname.AsString <> '' then    //0055EDDF-55EDF3
        ListBox5.Items.Add(DataModule2.Table37Hofname.AsString); //0055EDF5-55EE18
      DataModule2.Table37.Next;                             //0055EE19
    end;
  finally
    //0055EE37-55EE43: Frame abbauen (xor eax / pop edx / pop ecx /
    //pop ecx / mov fs:[eax],edx), Resume-Adresse push 55EE59. Der
    //Finally-Koerper enthaelt ausschliesslich die compilergenerierte
    //Raeumung der sechs verwalteten AsString-Temps
    //(@LStrArrayClr([ebp-18],6), 0055EE44-55EE51); Exception-Pfad
    //55EE52 -> @HandleFinally -> jmp 55EE44 ueber denselben Block.
    //Epilog 0055EE59-55EE5F (pop esi / pop ebx / mov esp,ebp / pop ebp).
  end;
end;

procedure TForm24.ListBox1DblClick(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  ListBox3.Items.Add(ListBox1.Items[ListBox1.ItemIndex]);
end;

procedure TForm24.ListBox2DblClick(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  ListBox4.Items.Add(ListBox2.Items[ListBox2.ItemIndex]);
end;

procedure TForm24.ListBox3DblClick(Sender: TObject);
begin
  { The marked entry is removed. }
  ListBox3.Items.Delete(ListBox3.ItemIndex);
end;

procedure TForm24.Button3Click(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  ListBox4.Items.Add(ListBox2.Items[ListBox2.ItemIndex]);
end;

procedure TForm24.Button5Click(Sender: TObject);
begin
  { The marked entry is removed. }
  ListBox4.Items.Delete(ListBox4.ItemIndex);
end;

procedure TForm24.Button7Click(Sender: TObject);
begin
  { The list is cleared. }
  ListBox4.Clear;
end;


end.
