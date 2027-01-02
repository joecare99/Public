unit AHNFokoVergleichParameter;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
    lblName: TLabel; //2F0
    lblVornamen: TLabel; //2F4
    shpWert1: TShape; //2F8
    bbtWert1: TBitBtn; //2FC
    bbtWert2: TBitBtn; //300
    bbtOK: TBitBtn; //304
    bbtAbbruch: TBitBtn; //308
    chkGeburtsjahr: TCheckBox; //30C
    chkGeburtsort: TCheckBox; //310
    chkTaufjahr: TCheckBox; //314
    chkTaufort: TCheckBox; //318
    chkSterbejahr: TCheckBox; //31C
    chkSterbeort: TCheckBox; //320
    chkBestattungsjahr: TCheckBox; //324
    chkBestattungsort: TCheckBox; //328
    chkBeruf: TCheckBox; //32C
    shpWert2: TShape; //330
    radAllemarkieren: TRadioButton; //334
    radMarkierungenl246schen: TRadioButton; //338
    chkID: TCheckBox; //33C
    procedure radAllemarkierenClick(Sender: TObject); //005CF834
    procedure radMarkierungenl246schenClick(Sender: TObject); //005CF8FC
    procedure bbtAbbruchClick(Sender: TObject); //005CF590
    procedure bbtOKClick(Sender: TObject); //005CF5AC
  end;

var
  Form35: TForm35;

implementation

uses
  AHNGlobals;

{$R ..\Forms\FokoVergleichParameter.DFM}

// 005CF590
procedure TForm35.bbtAbbruchClick(Sender: TObject);
begin
  { "Abbruch" - the flag that tells the caller that the dialog was
    cancelled is cleared, and the dialog is closed with the cancel result. }
  gIntWert150 := 0;
  ModalResult := 2;
end;

// 005CF5AC
procedure TForm35.bbtOKClick(Sender: TObject);
begin
  { "OK" - the flag that tells the caller that the dialog was confirmed is
    set, the criterion string is rebuilt from the check boxes, and the
    dialog is closed with the cancel result (the caller reads the flags,
    not the modal result). }
  gIntWert150 := 1;
  gStrTextWert117 := '';

  if chkID.Checked then
  begin
    gIntWert149 := 1;
    gStrTextWert117 := gStrTextWert117 + ', ID';
  end;
  if chkBeruf.Checked then
  begin
    gIntWert148 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Beruf';
  end;
  if chkGeburtsjahr.Checked then
  begin
    gIntWert140 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Geb.Jahr';
  end;
  if chkGeburtsort.Checked then
  begin
    gIntWert141 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Geb.Ort';
  end;
  if chkTaufjahr.Checked then
  begin
    gIntWert142 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Taufjahr';
  end;
  if chkTaufort.Checked then
  begin
    gIntWert143 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Taufort';
  end;
  if chkSterbejahr.Checked then
  begin
    gIntWert144 := 1;
    gStrTextWert117 := gStrTextWert117 + ', St.Jahr';
  end;
  if chkSterbeort.Checked then
  begin
    gIntWert145 := 1;
    gStrTextWert117 := gStrTextWert117 + ', St. Ort';
  end;
  if chkBestattungsjahr.Checked then
  begin
    gIntWert146 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Best.Jahr';
  end;
  if chkBestattungsort.Checked then
  begin
    gIntWert147 := 1;
    gStrTextWert117 := gStrTextWert117 + ', Best.Ort';
  end;

  ModalResult := 2;
end;

// 005CF834
procedure TForm35.radAllemarkierenClick(Sender: TObject);
begin
  { "alle markieren" - all ten check boxes are checked, and the two radio
    buttons are reset, because they are only action buttons. }
  chkGeburtsjahr.Checked := True;
  chkGeburtsort.Checked := True;
  chkTaufjahr.Checked := True;
  chkTaufort.Checked := True;
  chkSterbejahr.Checked := True;
  chkSterbeort.Checked := True;
  chkBestattungsjahr.Checked := True;
  chkBestattungsort.Checked := True;
  chkBeruf.Checked := True;
  chkID.Checked := True;
  radAllemarkieren.Checked := False;
  radMarkierungenl246schen.Checked := False;
end;

// 005CF8FC
procedure TForm35.radMarkierungenl246schenClick(Sender: TObject);
begin
  { "Markierungen loeschen" - all ten check boxes are cleared, and the two
    radio buttons are reset. }
  chkGeburtsjahr.Checked := False;
  chkGeburtsort.Checked := False;
  chkTaufjahr.Checked := False;
  chkTaufort.Checked := False;
  chkSterbejahr.Checked := False;
  chkSterbeort.Checked := False;
  chkBestattungsjahr.Checked := False;
  chkBestattungsort.Checked := False;
  chkBeruf.Checked := False;
  chkID.Checked := False;
  radAllemarkieren.Checked := False;
  radMarkierungenl246schen.Checked := False;
end;

end.
