unit AHNSuche;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, DBGrids, DB,
  AHNSucheAktionen;

type
  TSucheFrame = class(TFrame)
  private
    FAktionen: ISucheAktionen;
    FDialogStarter: ISucheDialogStarter;
  published
    lblSuchTitel: TLabel;
    grdSuchtreffer: TDBGrid;
    dscSuche: TDataSource;
    procedure grdSuchtrefferDblClick(Sender: TObject);
    procedure grdSuchtrefferKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  public
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeSuchAktionen(const AAktionen: ISucheAktionen);
    procedure SetzeDialogStarter(const AStarter: ISucheDialogStarter);
    procedure SetzeTitel(AArt: TSucheTitelArt; const AName, AVorname,
      APartnerName, APartnerVorname: string; AHatPartner: Boolean);
    procedure FokussiereSuchtreffer;
    procedure TabSheet7Enter(Sender: TObject);
    procedure TabSheet7MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  end;

implementation

uses
  AHNSucheVM;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TSucheFrame.BindeDaten(ADataSet: TDataSet);
begin
  dscSuche.DataSet := ADataSet;
end;

procedure TSucheFrame.SetzeSuchAktionen(const AAktionen: ISucheAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TSucheFrame.SetzeDialogStarter(const AStarter: ISucheDialogStarter);
begin
  FDialogStarter := AStarter;
end;

procedure TSucheFrame.SetzeTitel(AArt: TSucheTitelArt; const AName, AVorname,
  APartnerName, APartnerVorname: string; AHatPartner: Boolean);
begin
  lblSuchTitel.Caption := TSucheViewModel.TitelAus(AArt, AName, AVorname,
    APartnerName, APartnerVorname, AHatPartner);
end;

procedure TSucheFrame.FokussiereSuchtreffer;
begin
  if grdSuchtreffer.CanFocus then
    grdSuchtreffer.SetFocus;
end;

procedure TSucheFrame.grdSuchtrefferDblClick(Sender: TObject);
begin
  if Assigned(FAktionen) then FAktionen.SuchtrefferAuswaehlen;
end;

procedure TSucheFrame.grdSuchtrefferKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift = [] then ;
  if FAktionen = nil then Exit;
  case Key of
    13: begin Key := 0; FAktionen.SuchtrefferAuswaehlen; end;
    27: begin Key := 0; FAktionen.SucheAbbrechen; end;
    114: begin Key := 0; FAktionen.SuchfilterOeffnen; end;
  end;
end;

procedure TSucheFrame.TabSheet7Enter(Sender: TObject);
begin
end;

procedure TSucheFrame.TabSheet7MouseDown(
  Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Shift = []) and (X = 0) and (Y = 0) then ;
  if Button <> mbRight then
    Exit;
  if FDialogStarter = nil then
    raise EInvalidOperation.Create(
      'The person-search dialog starter must be provided before right-click selection.');
  FDialogStarter.SuchdialogOeffnen;
end;

end.
