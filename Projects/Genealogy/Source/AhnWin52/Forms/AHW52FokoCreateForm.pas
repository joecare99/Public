unit AHW52FokoCreateForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Controls, Forms, ExtCtrls, StdCtrls, Buttons,
  AHW52FokoAssociationSource;

type
  TAHW52FokoCreateForm = class(TForm)
    panDaten: TPanel;
    lblVerein: TLabel;
    lblMitgliedsnummer: TLabel;
    cmbVerein: TComboBox;
    edtMitgliedsnummer: TEdit;
    bbtFertig: TBitBtn;
    bbtAbbruch: TBitBtn;
    lblStatus: TLabel;
    procedure cmbVereinChange(Sender: TObject);
    procedure bbtAbbruchClick(Sender: TObject);
  private
    FSource: IAHW52FokoAssociationSource;
  public
    procedure SetAssociationSource(const ASource: IAHW52FokoAssociationSource);
  end;

implementation

uses SysUtils;

{$R *.lfm}

procedure TAHW52FokoCreateForm.SetAssociationSource(
  const ASource: IAHW52FokoAssociationSource);
var
  Values: TStringList;
begin
  FSource := ASource;
  cmbVerein.Clear;
  cmbVerein.Enabled := False;
  bbtFertig.Enabled := False;
  if FSource = nil then
  begin
    lblStatus.Caption := 'Keine Vereinsliste verfügbar. FOKO-Erstellung ist noch nicht verfügbar.';
    Exit;
  end;
  Values := TStringList.Create;
  try
    try
      FSource.ReadAssociations(Values);
      cmbVerein.Items.Assign(Values);
      cmbVerein.Enabled := Values.Count > 0;
      lblStatus.Caption := 'FOKO-Erstellung ist noch nicht verfügbar.';
    except
      on E: Exception do
        lblStatus.Caption := Format('Vereinsliste nicht verfügbar: %s', [E.Message]);
    end;
  finally
    Values.Free;
  end;
end;

procedure TAHW52FokoCreateForm.cmbVereinChange(Sender: TObject);
begin
  if edtMitgliedsnummer.CanFocus then edtMitgliedsnummer.SetFocus;
end;

procedure TAHW52FokoCreateForm.bbtAbbruchClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
