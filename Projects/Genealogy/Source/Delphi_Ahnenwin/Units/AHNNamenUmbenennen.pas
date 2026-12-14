unit AHNNamenUmbenennen;

{-------------------------------------------------------------------------------
  AHNNamenUmbenennen (formerly Unit34) - TForm34, the "Namens-Verwaltung" (name management) dialog.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit34.pas and the original resource
  Source\Projects_AhnenWin\Form34.dfm.

  The dialog renames a name throughout the database:

    * the name list (Table12 = NM.db) gets the new entry, the old one is
      removed,
    * the person that is currently displayed is renamed if it carries the
      old name,
    * all persons with the same name (index "namgeb" of Table17) are
      renamed as well.

  TForm28 opens the dialog: it puts the selected name into the global
  string gStrListAuswahl28 and shows the form.

  Method addresses (original binary):
    00573B88  BitBtn1Click   (abort)
    00573B94  FormActivate
    00573BA8  BitBtn2Click   (apply)
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls;

type
  TForm34 = class(TForm)
  published
    edtNeuerName: TEdit; //2F0
    lblNeuerName: TLabel; //2F4
    shpTrennlinieUnten: TShape; //2F8
    shpTrennlinieOben: TShape; //2FC
    lblHinweis: TLabel; //300
    bbtAbbruch: TBitBtn; //304
    bbtFertig: TBitBtn; //308
    lblAktuellerName: TLabel; //30C
    procedure bbtFertigClick(Sender: TObject); //00573BA8
    procedure FormActivate(Sender: TObject); //00573B94
    procedure bbtAbbruchClick(Sender: TObject); //00573B88
  end;

var
  Form34: TForm34;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul;

{$R ..\Forms\NamenUmbenennen.DFM}

// 00573B88
procedure TForm34.bbtAbbruchClick(Sender: TObject);
begin
  { The abort button only closes the dialog. }
  Close;
end;

// 00573B94
procedure TForm34.FormActivate(Sender: TObject);
begin
  { The name that is to be changed is taken from the global string
    gStrListAuswahl28, which TForm28 has filled with the selected list entry. }
  edtNeuerName.Text := gStrListAuswahl28;
end;

// 00573BA8
procedure TForm34.bbtFertigClick(Sender: TObject);
var
  OldName, NewName: string;
begin
  { The old name is the one that was selected in TForm28, the new name is
    what the user typed into the edit field. }
  OldName := gStrListAuswahl28;
  NewName := edtNeuerName.Text;

  { The name list (NM.db) is maintained under the index "nam_": the old
    entry is removed and the new one is added if it does not exist yet. }
  DataModule2.tblNachnamen.Open;
  DataModule2.tblNachnamen.IndexName := 'nam_';
  if DataModule2.tblNachnamen.FindKey([OldName]) then
    DataModule2.tblNachnamen.Delete;
  if not DataModule2.tblNachnamen.FindKey([NewName]) then
  begin
    DataModule2.tblNachnamen.Append;
    DataModule2.tblNachnamenName.AsString := NewName;
    DataModule2.tblNachnamen.Post;
  end;

  { The person that is currently shown in the main form is renamed when it
    carries the old name. The listing reads the name field of the current
    record of Table1 - the record is the one the main form displays. }
  if edtNeuerName.Text <> OldName then
  begin
    if DataModule2.tblPersonenName.AsString = OldName then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenName.AsString := edtNeuerName.Text;
      DataModule2.tblPersonen.Post;
    end;
  end;

  { All persons with the same name are renamed as well. The index "namgeb"
    of Table17 contains the name together with the year of birth, so that
    the persons with the same name are found in one pass. }
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := 'namgeb';
  DataModule2.tblPersonen7.First;
  while DataModule2.tblPersonen7.FindKey([OldName]) do
  begin
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Name.AsString := NewName;
    DataModule2.tblPersonen7.Post;
  end;
  DataModule2.tblPersonen7.IndexName := '';

  { All tables that show names are refreshed. }
  DataModule2.tblPersonen.Refresh;
  DataModule2.tblPersonen2.Refresh;
  DataModule2.tblPersonen3.Refresh;
  DataModule2.tblPersonen4.Refresh;
  DataModule2.tblPersonen5.Refresh;
  DataModule2.tblPersonen6.Refresh;

  Close;
  Form1.anzeigen;
end;

end.
