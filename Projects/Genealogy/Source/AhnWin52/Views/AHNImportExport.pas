unit AHNImportExport;

{$mode objfpc}{$H+}
{$codepage utf8}

{ Portierter Auswahl-/Suchdialog TForm3 aus AHNImportExport. Der Dialog
  uebernimmt die Referenzkomponenten und die Suchmethoden; die nicht
  benoetigten Import-/Exportkomponenten (qryAuswahl, dlgOeffnen,
  dlgSpeichern) sind nicht gestreamt. }

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, Buttons,
  AHNDatenmodul, AHNTextHint;

type
  TForm3 = class(TForm)
    lblNameOder: TLabel;
    lblDatensatzNr: TLabel;
    lblVornamen: TLabel;
    edtNameOderNummer: TTextHintEdit;
    bbtSchonGefunden: TBitBtn;
    edtVornamen: TTextHintEdit;
    btnSuchen: TButton;
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edtVornamenKeyPress(Sender: TObject; var Key: Char);
    procedure edtNameOderNummerKeyPress(Sender: TObject; var Key: Char);
    procedure FormCreate(Sender: TObject);
    procedure edtVornamenExit(Sender: TObject);
    procedure bbtSchonGefundenClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure btnSuchenClick(Sender: TObject);
    procedure edtNameOderNummerExit(Sender: TObject);
    procedure edtVornamenKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edtNameOderNummerKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    FDataModule: TDataModule2;
  public
    procedure BindeDaten(AModule: TDataModule2);
  end;

implementation

uses
  AHNAuswahlVM, AHNGrafikoptionen, LCLType;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm3.BindeDaten(AModule: TDataModule2);
begin
  FDataModule := AModule;
end;

procedure TForm3.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift = [] then ;
  if Key = VK_ESCAPE then
    Close;
end;

procedure TForm3.edtVornamenKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    SelectNext(nil, True, True);
    Key := #0;
  end;
end;

procedure TForm3.edtNameOderNummerKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    SelectNext(nil, True, True);
    Key := #0;
  end;
end;

procedure TForm3.FormCreate(Sender: TObject);
begin
  Position := poScreenCenter;
end;

procedure TForm3.edtVornamenExit(Sender: TObject);
begin
  btnSuchenClick(Sender);
end;

procedure TForm3.bbtSchonGefundenClick(Sender: TObject);
begin
  { In der Verwandtschaftssuche schliesst der Abort-Knopf den Dialog mit
    seinem BitBtn-Standardwert; ausserhalb wird explizit abgebrochen. }
  if AHNGrafikoptionen.gModus <> 'Verw' then
    ModalResult := mrCancel
  else
    ModalResult := mrAbort;
end;

procedure TForm3.FormActivate(Sender: TObject);
begin
  edtNameOderNummer.Text := '';
  edtVornamen.Text := '';
  ActiveControl := edtNameOderNummer;
end;

procedure TForm3.btnSuchenClick(Sender: TObject);
var
  s, t: AnsiString;
  n: Integer;
begin
  try
    n := StrToInt(edtNameOderNummer.Text);
    if n > 0 then
    begin
      if FDataModule <> nil then
        FDataModule.SucheAuswahlNummer(n);
    end;
  except
    if (Trim(edtNameOderNummer.Text) <> '') and (FDataModule <> nil) then
    begin
      s := TAuswahlViewModel.Namensteil(edtNameOderNummer.Text);
      t := TAuswahlViewModel.Namensteil(edtVornamen.Text);
      FDataModule.SucheAuswahlNamen('geba', s, t);
    end;
  end;
  Close;
end;

procedure TForm3.edtNameOderNummerExit(Sender: TObject);
var
  n: Integer;
begin
  try
    n := StrToInt(edtNameOderNummer.Text);
    if n > 0 then
    begin
      if FDataModule <> nil then
        FDataModule.SucheAuswahlNummer(n);
      Close;
    end;
  except
  end;
end;

procedure TForm3.edtVornamenKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift = [] then ;
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

procedure TForm3.edtNameOderNummerKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift = [] then ;
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

end.
