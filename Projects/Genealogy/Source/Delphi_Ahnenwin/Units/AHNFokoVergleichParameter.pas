unit AHNFokoVergleichParameter;

{-------------------------------------------------------------------------------
  AHNFokoVergleichParameter (formerly Unit35) - TForm35, the "Vergleichs-Parameter" dialog of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit35.pas and the original resource
  Source\Projects_AhnenWin\Form35.dfm.

  The dialog collects the criteria by which the FOKO list is compared. Every
  criterion has its own flag in a global variable, and the selected
  criteria are additionally collected in one string (gStrTextWert117) that the
  list uses as the ORDER BY clause:

    CheckBox1  Geb.Jahr    -> gIntWert140
    CheckBox2  Geb.Ort     -> gIntWert141
    CheckBox3  Taufjahr    -> gIntWert142
    CheckBox4  Taufort     -> gIntWert143
    CheckBox5  St.Jahr     -> gIntWert144
    CheckBox6  St.Ort      -> gIntWert145
    CheckBox7  Best.Jahr   -> gIntWert146
    CheckBox8  Best.Ort    -> gIntWert147
    CheckBox9  Beruf       -> gIntWert148
    CheckBox10 ID          -> gIntWert149

  The flag gIntWert150 tells the caller whether the dialog was confirmed
  (1) or cancelled (0).

  Method addresses (original binary):
    005CF590  BitBtn4Click       (abort)
    005CF5AC  BitBtn3Click       (apply)
    005CF834  RadioButton1Click  ("alle markieren")
    005CF8FC  RadioButton2Click  ("Markierungen loeschen")
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls;

type
  TForm35 = class(TForm)
  published
    Label1: TLabel; //2F0
    Label2: TLabel; //2F4
    Shape1: TShape; //2F8
    BitBtn1: TBitBtn; //2FC
    BitBtn2: TBitBtn; //300
    BitBtn3: TBitBtn; //304
    BitBtn4: TBitBtn; //308
    CheckBox1: TCheckBox; //30C
    CheckBox2: TCheckBox; //310
    CheckBox3: TCheckBox; //314
    CheckBox4: TCheckBox; //318
    CheckBox5: TCheckBox; //31C
    CheckBox6: TCheckBox; //320
    CheckBox7: TCheckBox; //324
    CheckBox8: TCheckBox; //328
    CheckBox9: TCheckBox; //32C
    Shape2: TShape; //330
    RadioButton1: TRadioButton; //334
    RadioButton2: TRadioButton; //338
    CheckBox10: TCheckBox; //33C
    procedure RadioButton1Click(Sender: TObject); //005CF834
    procedure RadioButton2Click(Sender: TObject); //005CF8FC
    procedure BitBtn4Click(Sender: TObject); //005CF590
    procedure BitBtn3Click(Sender: TObject); //005CF5AC
  end;

var
  Form35: TForm35;

implementation

uses
  AHNGlobals;

{$R ..\Forms\FokoVergleichParameter.DFM}

// 005CF590
procedure TForm35.BitBtn4Click(Sender: TObject);
begin
  { "Abbruch" - the flag that tells the caller that the dialog was
    cancelled is cleared, and the dialog is closed with the cancel result. }
  gIntWert150 := 0;
  ModalResult := 2;
end;

// 005CF5AC
procedure TForm35.BitBtn3Click(Sender: TObject);
begin
  { "OK" - the flag that tells the caller that the dialog was confirmed is
    set, the criterion string is rebuilt from the check boxes, and the
    dialog is closed with the cancel result (the caller reads the flags,
    not the modal result). }
  gIntWert150 := 1;
  gStrTextWert117 := '';

  if CheckBox10.Checked then
  begin
    gIntWert149 := 1;
    gStrTextWert117 := gStrTextWert117 + ', ID';
  end;
  if CheckBox9.Checked then
  begin
    gIntWert148 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Beruf';
  end;
  if CheckBox1.Checked then
  begin
    gIntWert140 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Geb.Jahr';
  end;
  if CheckBox2.Checked then
  begin
    gIntWert141 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Geb.Ort';
  end;
  if CheckBox3.Checked then
  begin
    gIntWert142 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Taufjahr';
  end;
  if CheckBox4.Checked then
  begin
    gIntWert143 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Taufort';
  end;
  if CheckBox5.Checked then
  begin
    gIntWert144 := 1;
    gStrTextWert117 := gStrTextWert117 + ', St.Jahr';
  end;
  if CheckBox6.Checked then
  begin
    gIntWert145 := 1;
    gStrTextWert117 := gStrTextWert117 + ', St. Ort';
  end;
  if CheckBox7.Checked then
  begin
    gIntWert146 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Best.Jahr';
  end;
  if CheckBox8.Checked then
  begin
    gIntWert147 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Best.Ort';
  end;

  ModalResult := 2;
end;

// 005CF834
procedure TForm35.RadioButton1Click(Sender: TObject);
begin
  { "alle markieren" - all ten check boxes are checked, and the two radio
    buttons are reset, because they are only action buttons. }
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
  RadioButton1.Checked := False;
  RadioButton2.Checked := False;
end;

// 005CF8FC
procedure TForm35.RadioButton2Click(Sender: TObject);
begin
  { "Markierungen loeschen" - all ten check boxes are cleared, and the two
    radio buttons are reset. }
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
  RadioButton1.Checked := False;
  RadioButton2.Checked := False;
end;

end.
