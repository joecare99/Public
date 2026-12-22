unit AHNAdresse;

interface

uses
  Classes, Forms, StdCtrls, ExtCtrls, DB, DBCtrls, AHNAdresseAktionen,
  AHNTextHint;

type
  TAdresseFrame = class(TFrame)
  private
    FAktionen: IAdresseAktionen;
    FOrtsfeldBetreten: TNotifyEvent;
  published
    dscAdresse: TDataSource;
    lblAdresseTitel: TLabel; //768
    panAdresse: TPanel; //740
    lblAnschrift1: TLabel; //744
    lblAnschrift2: TLabel; //748
    lblPostleitzahl: TLabel; //74C
    lblOrt: TLabel; //750
    lblAdresszusatz: TLabel; //754
    dbeAnschrift1: TTextHintDBEdit; //758
    dbeAnschrift2: TTextHintDBEdit; //75C
    dbePostleitzahl: TTextHintDBEdit; //760
    dbeAdresszusatz: TTextHintDBEdit; //764
    shpAdressrahmen: TShape; //7EC
    lblTelefon: TLabel; //7F0
    lblEmail: TLabel; //7F4
    lblWebAdresse: TLabel; //7F8
    dbeTelefon: TTextHintDBEdit; //7FC (Alias DBEdit1 im Host)
    dbeEmail: TTextHintDBEdit; //800
    dbeWebAdresse: TTextHintDBEdit; //804
    shpKontaktTrennlinie: TShape; //808
    shpKontaktRahmen: TShape; //80C
    lblBeispielEmail: TLabel; //810
    lblBeispielWebAdresse: TLabel; //814
    lblBeispielTelefon: TLabel; //818
    lblBeispielAnschrift1: TLabel; //81C
    lblBeispielAnschrift2: TLabel; //820
    lblBeispielPostleitzahl: TLabel; //824
    lblBeispielOrt: TLabel; //828
    lblBeispielAdresszusatz: TLabel; //82C
    lblBeispiele: TLabel; //830
    cmbAdressort: TTextHintDBComboBox; //8AC (Alias ComboBox26 im Host)
    procedure cmbAdressortExit(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
  public
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeAdresseAktionen(const AAktionen: IAdresseAktionen);
    procedure SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
    procedure ZeigeTitel(const AName, AVorname: AnsiString);
  end;

implementation

uses
  AHNAdresseVM;

{$R ..\Forms\Adresse.dfm}

procedure TAdresseFrame.BindeDaten(ADataSet: TDataSet);
begin
  dscAdresse.DataSet := ADataSet;
  cmbAdressort.DataSource := dscAdresse;
end;

procedure TAdresseFrame.SetzeAdresseAktionen(const AAktionen: IAdresseAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TAdresseFrame.SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
begin
  FOrtsfeldBetreten := ABetreten;
end;

procedure TAdresseFrame.OrtsfeldBetreten(Sender: TObject);
begin
  if Assigned(FOrtsfeldBetreten) then
    FOrtsfeldBetreten(Sender);
end;

procedure TAdresseFrame.ZeigeTitel(const AName, AVorname: AnsiString);
begin
  lblAdresseTitel.Caption := TAdresseViewModel.Titel(AName, AVorname);
end;

procedure TAdresseFrame.cmbAdressortExit(Sender: TObject);
begin
  if Assigned(FAktionen) then
    FAktionen.AdressortVerlassen;
end;

end.
