unit AHNSuche;

interface

uses
  Classes, Controls, Forms, StdCtrls, Grids, DBGrids, DB,
  AHNSucheAktionen, AHNSucheVM;

type
  TSucheFrame = class(TFrame)
  private
    FAktionen: ISucheAktionen;
  published
    dscSuche: TDataSource;
    grdSuchtreffer: TDBGrid; //488 (original component address)
    lblSuchTitel: TLabel;    //48C (original component address)
    procedure grdSuchtrefferDblClick(Sender: TObject);
    procedure grdSuchtrefferKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  public
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeSuchAktionen(const AAktionen: ISucheAktionen);
    procedure SetzeTitel(AArt: TSucheTitelArt; const AName, AVorname,
      APartnerName, APartnerVorname: AnsiString; AHatPartner: Boolean);
    procedure FokussiereSuchtreffer;
  end;

implementation

{$R ..\Forms\Suche.dfm}

procedure TSucheFrame.BindeDaten(ADataSet: TDataSet);
begin
  dscSuche.DataSet := ADataSet;
end;

procedure TSucheFrame.SetzeSuchAktionen(const AAktionen: ISucheAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TSucheFrame.SetzeTitel(AArt: TSucheTitelArt; const AName,
  AVorname, APartnerName, APartnerVorname: AnsiString; AHatPartner: Boolean);
begin
  lblSuchTitel.Caption := TSucheViewModel.TitelAus(AArt, AName, AVorname,
    APartnerName, APartnerVorname, AHatPartner);
end;

procedure TSucheFrame.FokussiereSuchtreffer;
begin
  grdSuchtreffer.SetFocus;
end;

procedure TSucheFrame.grdSuchtrefferDblClick(Sender: TObject);
begin
  if Assigned(FAktionen) then
    FAktionen.SuchtrefferAuswaehlen;
end;

procedure TSucheFrame.grdSuchtrefferKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if FAktionen = nil then Exit;
  case Key of
    13: begin Key := 0; FAktionen.SuchtrefferAuswaehlen; end;
    27: begin Key := 0; FAktionen.SucheAbbrechen; end;
    114: begin Key := 0; FAktionen.SuchfilterOeffnen; end;
  end;
end;

end.
