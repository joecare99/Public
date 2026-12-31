unit AHNGedcomParameter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, SysUtils, Forms, Controls, StdCtrls, Buttons, ExtCtrls,
  AHNGedcomExportSchreiber, AHNTextHint;

type
  TOKBottomDlg1 = class(TForm)
    bvlWert1: TBevel;
    lblIhrName: TLabel;
    lblAnschrift: TLabel;
    lblPLZ: TLabel;
    lblInternatTel: TLabel;
    edtName: TTextHintEdit;
    edtVorname: TTextHintEdit;
    edtWert3: TTextHintEdit;
    edtWert4: TTextHintEdit;
    panWert1: TPanel;
    chkTexteausschliessen: TCheckBox;
    sbtFertig: TSpeedButton;
    sbtAbbruch: TSpeedButton;
    panCodierung: TPanel;
    radANSI: TRadioButton;
    radUTF8: TRadioButton;
    lblCodierung: TLabel;
    radUnicode: TRadioButton;
    lblBitteunbedingtangeben: TLabel;
    lblOrt: TLabel;
    edtWert5: TTextHintEdit;
    lblEmail: TLabel;
    edtWert6: TTextHintEdit;
    procedure FormShow(Sender: TObject);
    procedure sbtFertigClick(Sender: TObject);
    procedure sbtAbbruchClick(Sender: TObject);
  public
    function Absender: TGedcomAbsender;
    function Utf8: Boolean;
    function TexteAusschliessen: Boolean;
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

procedure TOKBottomDlg1.FormShow(Sender: TObject);
begin
  radUTF8.Checked := True;
  ActiveControl := edtName;
end;

procedure TOKBottomDlg1.sbtFertigClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TOKBottomDlg1.sbtAbbruchClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function TOKBottomDlg1.Absender: TGedcomAbsender;
begin
  Result := Default(TGedcomAbsender);
  Result.Name := AnsiString(edtName.Text);
  Result.Vorname := AnsiString(edtVorname.Text);
  Result.PLZ := AnsiString(edtWert3.Text);
  Result.Ort := AnsiString(edtWert5.Text);
  Result.Telefon := AnsiString(edtWert4.Text);
  Result.Email := AnsiString(edtWert6.Text);
end;

function TOKBottomDlg1.Utf8: Boolean;
begin
  Result := not radANSI.Checked;
end;

function TOKBottomDlg1.TexteAusschliessen: Boolean;
begin
  Result := chkTexteausschliessen.Checked;
end;

end.
