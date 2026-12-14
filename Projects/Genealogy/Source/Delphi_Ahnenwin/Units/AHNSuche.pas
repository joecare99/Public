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

end.
