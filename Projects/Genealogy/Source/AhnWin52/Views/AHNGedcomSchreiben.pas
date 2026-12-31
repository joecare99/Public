unit AHNGedcomSchreiben;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, SysUtils, Forms, Controls, StdCtrls, Buttons, ExtCtrls,
  AHW52GedcomExport;

type
  TForm26 = class(TForm)
    grpUmfang: TGroupBox;
    radVorfahren: TRadioButton;
    radNachfahren: TRadioButton;
    radAllePersonen: TRadioButton;
    sbtNichtsDergleichen: TSpeedButton;
    procedure FormActivate(Sender: TObject);
    procedure radVorfahrenClick(Sender: TObject);
    procedure radNachfahrenClick(Sender: TObject);
    procedure radAllePersonenClick(Sender: TObject);
    procedure sbtNichtsDergleichenClick(Sender: TObject);
  private
    FUmfang: TAHW52GedcomUmfang;
  public
    property Umfang: TAHW52GedcomUmfang read FUmfang;
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm26.FormActivate(Sender: TObject);
begin
  radVorfahren.Checked := False;
  radNachfahren.Checked := False;
  radAllePersonen.Checked := False;
end;

procedure TForm26.radVorfahrenClick(Sender: TObject);
begin
  FUmfang := gguVorfahren;
  ModalResult := mrOk;
end;

procedure TForm26.radNachfahrenClick(Sender: TObject);
begin
  FUmfang := gguNachfahren;
  ModalResult := mrOk;
end;

procedure TForm26.radAllePersonenClick(Sender: TObject);
begin
  FUmfang := gguAlle;
  ModalResult := mrOk;
end;

procedure TForm26.sbtNichtsDergleichenClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
