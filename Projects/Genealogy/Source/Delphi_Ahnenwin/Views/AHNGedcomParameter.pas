unit AHNGedcomParameter;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNGedcomParameter (formerly Unit27) - TOKBottomDlg1, the "GEDCOM output" dialog of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit27.pas and the original resource
  Source\Projects_AhnenWin\OKBottomDlg1.dfm.

  The dialog collects the parameters of a GEDCOM export; the actual export
  is done by TForm3 (Unit3), which is called from the OK button.

  Method addresses (original binary):
    0054DBDC  FormShow
    0054DC00  SpeedButton1Click
    0054DD2C  SpeedButton2Click
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, AHNTextHint;

type
  TOKBottomDlg1 = class(TForm)
  published
    bvlWert1: TBevel; //2F0
    lblIhrName: TLabel; //2F4
    lblAnschrift: TLabel; //2F8
    lblPLZ: TLabel; //2FC
    lblInternatTel: TLabel; //300
    edtName: TTextHintEdit; //304
    edtVorname: TTextHintEdit; //308
    edtWert3: TTextHintEdit; //30C
    edtWert4: TTextHintEdit; //310
    panWert1: TPanel; //314
    chkTexteausschlie223en: TCheckBox; //318
    sbtFertig: TSpeedButton; //31C
    sbtAbbruch: TSpeedButton; //320
    panCodierung: TPanel; //324
    radANSI: TRadioButton; //328
    radUTF8: TRadioButton; //32C
    lblCodierung: TLabel; //330
    radUnicode: TRadioButton; //334
    lblBitteunbedingtangeben: TLabel; //338
    lblOrt: TLabel; //33C
    edtWert5: TTextHintEdit; //340
    lblEmail: TLabel; //344
    edtWert6: TTextHintEdit; //348
    procedure sbtAbbruchClick(Sender: TObject); //0054DD2C
    procedure sbtFertigClick(Sender: TObject); //0054DC00
    procedure FormShow(Sender: TObject); //0054DBDC
  end;

var
  Form27: TOKBottomDlg1;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNImportExport, AHNGedcomSchreiben;

{$R ..\Forms\GedcomParameter.DFM}

// 0054DBDC
procedure TOKBottomDlg1.FormShow(Sender: TObject);
begin
  { The listing sets the second radio button via the virtual SetChecked
    (VMT slot $C8) with dl = 1, and then makes Edit1 the active control. }
  radUTF8.Checked := True;
  ActiveControl := edtName;
end;

// 0054DC00
procedure TOKBottomDlg1.sbtFertigClick(Sender: TObject);
begin
  { The listing shows the hour glass cursor for the duration of the export.
    The value $FFF5 in the cursor register is -11, which is crHourGlass. }
  Screen.Cursor := crHourGlass;
  try
    { The main form is refreshed so that the user sees the effect of the
      change before the export starts. }
    Form1.Refresh;
    Hide;

    { The global string at $0061F008 holds the kind of the export. }
    if gStrTextWert26 = 'Alle' then
      Form3.gedaus
    else if gStrTextWert26 = 'vorged' then
      Form3.gedausv
    else if gStrTextWert26 = 'nachged' then
      Form3.gedausv;

    { The global string at $0061EFE0 holds the "overwrite" flag. }
    if gStrTextWert18 = 'over' then
      Form3.gedausv;
  finally
    Screen.Cursor := crDefault;
    { The value 2 in the ModalResult field is idCancel - the dialog is
      closed with the cancel result, the export itself has already run. }
    ModalResult := 2;
  end;
end;

// 0054DD2C
procedure TOKBottomDlg1.sbtAbbruchClick(Sender: TObject);
begin
  { The cancel button closes the GEDCOM dialog (Unit26) and then the dialog
    itself. }
  Form26.Close;
  Close;
end;

end.
