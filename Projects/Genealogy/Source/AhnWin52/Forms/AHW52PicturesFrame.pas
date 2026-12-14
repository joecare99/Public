unit AHW52PicturesFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Controls, Forms, StdCtrls, ExtCtrls;

type
  TAHW52PicturesFrame = class(TFrame)
  published
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Image5: TImage;
    Image6: TImage;
    Image7: TImage;
    Image13: TImage;
    Image12: TImage;
    Image11: TImage;
    Image10: TImage;
    Image9: TImage;
    Image8: TImage;
    Image14: TImage;
    Image15: TImage;
    Image16: TImage;
    Image17: TImage;
    Image18: TImage;
    Image19: TImage;
    Image26: TImage;
    Image25: TImage;
    Image24: TImage;
    Image23: TImage;
    Image22: TImage;
    Image21: TImage;
    Image20: TImage;
    Label94: TLabel;
    Label95: TLabel;
    Label96: TLabel;
    Label97: TLabel;
    Label98: TLabel;
    Label72: TLabel;
    procedure ImageClick(Sender: TObject);
  private
    FReadOnlyStatus: TLabel;
  public
    procedure EnableReadOnlyPlaceholder;
    procedure TabSheet9Show(Sender: TObject);
    procedure TabSheet9Exit(Sender: TObject);
  end;

implementation

{$R *.lfm}

procedure TAHW52PicturesFrame.EnableReadOnlyPlaceholder;
var
  I, LineHeight: Integer;
begin
  if FReadOnlyStatus <> nil then Exit;
  for I := 0 to ControlCount - 1 do
  begin
    if Controls[I] is TImage then
      TImage(Controls[I]).Picture.Clear;
    Controls[I].Enabled := False;
    Controls[I].Visible := False;
  end;
  LineHeight := Abs(Screen.MenuFont.Height);
  if LineHeight < 12 then LineHeight := 16;
  FReadOnlyStatus := TLabel.Create(Self);
  FReadOnlyStatus.Name := 'ReadOnlyPicturesStatus';
  FReadOnlyStatus.Parent := Self;
  FReadOnlyStatus.Font.Assign(Screen.MenuFont);
  FReadOnlyStatus.AutoSize := False;
  FReadOnlyStatus.WordWrap := True;
  FReadOnlyStatus.Align := alTop;
  FReadOnlyStatus.BorderSpacing.Left := LineHeight;
  FReadOnlyStatus.BorderSpacing.Top := LineHeight;
  FReadOnlyStatus.Height := LineHeight * 3;
  FReadOnlyStatus.Caption := 'Bilder sind im Lesemodus noch nicht verfügbar.';
end;

procedure TAHW52PicturesFrame.ImageClick(Sender: TObject);
begin
end;

procedure TAHW52PicturesFrame.TabSheet9Show(Sender: TObject);
begin
end;

procedure TAHW52PicturesFrame.TabSheet9Exit(Sender: TObject);
begin
end;

end.
