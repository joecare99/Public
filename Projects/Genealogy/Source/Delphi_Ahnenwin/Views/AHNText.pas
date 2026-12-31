unit AHNText;

interface

uses
  Classes, StdCtrls, DB, DBCtrls, Controls, Forms, AHNTextAktionen,
  AHNVirtuelleEditoren;

type
  TTextFrame = class(TFrame)
  private
    FAktionen: ITextAktionen;
  published
    dscKommentar: TDataSource;
    dbmKommentar: TPersonenKommentarMemo; //408 (original component offset)
    lblTextTitel: TLabel;  //420 (original component offset)
    procedure dbmKommentarExit(Sender: TObject);
  public
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeTextAktionen(const AAktionen: ITextAktionen);
    procedure FokussiereKommentar;
    procedure ZeigeTitel(const AName, AVorname, AGebjahr, ATaufjahr,
      AStjahr, ABegjahr: AnsiString);
  end;

implementation

uses
  AHNTextVM;

{$R ..\Forms\Text.dfm}

procedure TTextFrame.BindeDaten(ADataSet: TDataSet);
begin
  dscKommentar.DataSet := ADataSet;
end;

procedure TTextFrame.SetzeTextAktionen(const AAktionen: ITextAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TTextFrame.FokussiereKommentar;
begin
  if dbmKommentar.CanFocus then
    dbmKommentar.SetFocus;
end;

procedure TTextFrame.ZeigeTitel(const AName, AVorname, AGebjahr, ATaufjahr,
  AStjahr, ABegjahr: AnsiString);
begin
  lblTextTitel.Caption := TTextViewModel.Titel(AName, AVorname, AGebjahr,
    ATaufjahr, AStjahr, ABegjahr);
end;

procedure TTextFrame.dbmKommentarExit(Sender: TObject);
begin
  { Original DBMemo1Exit (006180D0); der Host braucht keinen VCL-Sender. }
  if Assigned(FAktionen) then
    FAktionen.KommentarVerlassen;
end;

end.
