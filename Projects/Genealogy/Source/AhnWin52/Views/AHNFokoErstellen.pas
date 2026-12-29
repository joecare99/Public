unit AHNFokoErstellen;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Controls, Forms, ExtCtrls, StdCtrls, Buttons,
  AHW52FokoAssociationSource;

type
  TForm20 = class(TForm)
    panDaten: TPanel;
    lblVerein: TLabel;
    lblMitgliedsnummer: TLabel;
    lkcVerein: TComboBox;
    edtMitgliedsnummer: TEdit;
    bbtFertig: TBitBtn;
    bbtAbbruch: TBitBtn;
    lblStatus: TLabel;
    procedure lkcVereinChange(Sender: TObject);
    procedure bbtAbbruchClick(Sender: TObject);
  private
    FSource: IAHW52FokoAssociationSource;
  public
    procedure SetAssociationSource(const ASource: IAHW52FokoAssociationSource);
  end;

implementation

uses SysUtils;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm20.SetAssociationSource(
  const ASource: IAHW52FokoAssociationSource);
var
  Values: TStringList;
begin
  FSource := ASource;
  lkcVerein.Clear;
  lkcVerein.Enabled := False;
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
      lkcVerein.Items.Assign(Values);
      lkcVerein.Enabled := Values.Count > 0;
      lblStatus.Caption := 'FOKO-Erstellung ist noch nicht verfügbar.';
    except
      on E: Exception do
        lblStatus.Caption := Format('Vereinsliste nicht verfügbar: %s', [E.Message]);
    end;
  finally
    Values.Free;
  end;
end;

procedure TForm20.lkcVereinChange(Sender: TObject);
begin
  if edtMitgliedsnummer.CanFocus then edtMitgliedsnummer.SetFocus;
end;

procedure TForm20.bbtAbbruchClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
