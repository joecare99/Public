unit AHNAdresse;

interface

uses
  Forms, StdCtrls, ExtCtrls, DB, DBCtrls, AHNAdresseAktionen;

type
  TAdresseFrame = class(TFrame)
  private
    FAktionen: IAdresseAktionen;
  published
    dscAdresse: TDataSource;
    lblAdresseTitel: TLabel; //768
    panAdresse: TPanel; //740
    lblAnschrift1: TLabel; //744
    lblAnschrift2: TLabel; //748
    lblPostleitzahl: TLabel; //74C
    lblOrt: TLabel; //750
    lblAdresszusatz: TLabel; //754
    dbeAnschrift1: TDBEdit; //758
    dbeAnschrift2: TDBEdit; //75C
    dbePostleitzahl: TDBEdit; //760
    dbeAdresszusatz: TDBEdit; //764
    shpAdressrahmen: TShape; //7EC
    lblTelefon: TLabel; //7F0
    lblEmail: TLabel; //7F4
    lblWebAdresse: TLabel; //7F8
    dbeTelefon: TDBEdit; //7FC (Alias DBEdit1 im Host)
    dbeEmail: TDBEdit; //800
    dbeWebAdresse: TDBEdit; //804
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
    cmbAdressort: TDBComboBox; //8AC (Alias ComboBox26 im Host)
    procedure cmbAdressortExit(Sender: TObject);
  public
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeAdresseAktionen(const AAktionen: IAdresseAktionen);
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
