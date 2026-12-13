unit AHNBearbeiten;

  { Oberflaeche des Tabs "Bearbeiten". Die gemeinsame DataSource wird vom
  Hauptformular injiziert; die bestehenden VCL-Handler bleiben am Host. }

interface

uses
  Classes, Controls, Forms, StdCtrls, ExtCtrls, Grids, FileCtrl,
  DB, DBCtrls, DBGrids, ComCtrls;

type
  TBearbeitenFrame = class(TFrame)
  published
    dscBearbeitenPerson: TDataSource;
    Label1: TLabel; //358
    Label2: TLabel; //35C
    Label5: TLabel; //36C
    Label6: TLabel; //378
    Label7: TLabel; //37C
    Shape2: TShape; //380
    Label8: TLabel; //384
    Shape3: TShape; //39C
    Label11: TLabel; //3A0
    Label12: TLabel; //3A4
    Label13: TLabel; //3B8
    Label15: TLabel; //3CC
    Label16: TLabel; //3DC
    Label17: TLabel; //3EC
    Label18: TLabel; //400
    Label19: TLabel; //404
    Label20: TLabel; //41C
    Label22: TLabel; //44C
    Label23: TLabel; //450
    Label24: TLabel; //454
    Label25: TLabel; //458
    Label28: TLabel; //490
    Image1: TImage; //6B8
    Label3: TLabel; //360
    Label10: TLabel; //390
    Label4: TLabel; //3B4
    Label79: TLabel; //778
    DBText1: TDBText; //7B4
    Label80: TLabel; //7DC
    Label81: TLabel; //7E8
    Edit7: TEdit; //8E8
    FileListBox2: TFileListBox; //848
    FileListBox1: TFileListBox; //6FC
    Memo1: TMemo; //40C
    DBNavigator1: TDBNavigator; //354
    DBEdit2: TDBEdit; //364
    DBEdit3: TDBEdit; //368
    StringGrid1: TStringGrid; //370
    StringGrid2: TStringGrid; //374
    DBEdit5: TDBEdit; //388
    DBEdit6: TDBEdit; //394
    Edit1: TEdit; //3A8
    Edit2: TEdit; //3AC
    DBEdit7: TDBEdit; //3B0
    DBEdit8: TDBEdit; //3BC
    DBEdit9: TDBEdit; //3C0
    DBEdit10: TDBEdit; //3C4
    DBEdit12: TDBEdit; //3D0
    DBEdit13: TDBEdit; //3D4
    DBEdit14: TDBEdit; //3D8
    DBEdit16: TDBEdit; //3E0
    DBEdit17: TDBEdit; //3E4
    DBEdit18: TDBEdit; //3E8
    DBEdit20: TDBEdit; //3F0
    DBEdit21: TDBEdit; //3F4
    DBEdit22: TDBEdit; //3F8
    DBEdit4: TDBEdit; //448
    DBCheckBox1: TDBCheckBox; //62C
    UpDown1: TUpDown; //6C0
    DBEdit69: TDBEdit; //790
    DBComboBox2: TDBComboBox; //7D0
    DBGrid3: TDBGrid; //7E0
    DBComboBox3: TDBComboBox; //7D4
    ComboBox4: TComboBox; //858
    ComboBox6: TComboBox; //85C
    ComboBox7: TComboBox; //860
    ComboBox8: TComboBox; //864
    ComboBox9: TComboBox; //868
    StringGrid5: TStringGrid; //674
    Edit3: TEdit; //8E4
    Edit11: TEdit; //8EC
    Edit12: TEdit; //8F0
    Edit16: TEdit; //8F4
    Button1: TButton; //9C8
  public
    procedure BindePersonenDaten(ADataSet: TDataSet);
  end;

implementation

{$R ..\Forms\Bearbeiten.dfm}

procedure TBearbeitenFrame.BindePersonenDaten(ADataSet: TDataSet);
begin
  dscBearbeitenPerson.DataSet := ADataSet;
  DBText1.DataSource := dscBearbeitenPerson;
  DBNavigator1.DataSource := dscBearbeitenPerson;
  DBEdit2.DataSource := dscBearbeitenPerson;
  DBEdit3.DataSource := dscBearbeitenPerson;
  DBEdit5.DataSource := dscBearbeitenPerson;
  DBEdit6.DataSource := dscBearbeitenPerson;
  DBEdit7.DataSource := dscBearbeitenPerson;
  DBEdit8.DataSource := dscBearbeitenPerson;
  DBEdit9.DataSource := dscBearbeitenPerson;
  DBEdit10.DataSource := dscBearbeitenPerson;
  DBEdit12.DataSource := dscBearbeitenPerson;
  DBEdit13.DataSource := dscBearbeitenPerson;
  DBEdit14.DataSource := dscBearbeitenPerson;
  DBEdit16.DataSource := dscBearbeitenPerson;
  DBEdit17.DataSource := dscBearbeitenPerson;
  DBEdit18.DataSource := dscBearbeitenPerson;
  DBEdit20.DataSource := dscBearbeitenPerson;
  DBEdit21.DataSource := dscBearbeitenPerson;
  DBEdit22.DataSource := dscBearbeitenPerson;
  DBEdit4.DataSource := dscBearbeitenPerson;
  DBCheckBox1.DataSource := dscBearbeitenPerson;
  DBEdit69.DataSource := dscBearbeitenPerson;
  DBComboBox2.DataSource := dscBearbeitenPerson;
  DBComboBox3.DataSource := dscBearbeitenPerson;
end;

end.
