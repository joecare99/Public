unit AHNHofnamenUmbenennen;

{-------------------------------------------------------------------------------
  AHNHofnamenUmbenennen (formerly Unit40) - TForm40, the "Hofnamen-Verwaltung" (farm name management) dialog.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit40.pas and the original resource
  Source\Projects_AhnenWin\Form40.dfm.

  The dialog is the third of the three name management forms and works
  exactly like Unit34 (names) and Unit37 (occupations):

    * the farm name list (Table37 = ndh.db) gets the new entry, the old one
      is removed,
    * all persons with the old farm name are renamed as well - the listing
      compares the field Table1Hausname (offset $5C8) of Table1,
    * the person list is positioned on the person that was displayed before
      the rename.

  Method addresses (original binary):
    00575C7C  BitBtn1Click   (abort)
    00575C88  BitBtn2Click   (apply)
    00575F0C  FormActivate
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls;

type
  TForm40 = class(TForm)
  published
    lblNeuerHofname: TLabel; //2F0
    shpTrennlinieUnten: TShape; //2F4
    shpTrennlinieOben: TShape; //2F8
    lblHinweis: TLabel; //2FC
    edtNeuerHofname: TEdit; //300
    bbtAbbruch: TBitBtn; //304
    bbtFertig: TBitBtn; //308
    lblAktuellerHofname: TLabel; //30C
    procedure FormActivate(Sender: TObject); //00575F0C
    procedure bbtFertigClick(Sender: TObject); //00575C88
    procedure bbtAbbruchClick(Sender: TObject); //00575C7C
  end;

var
  Form40: TForm40;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul;

{$R ..\Forms\HofnamenUmbenennen.DFM}

// 00575C7C
procedure TForm40.bbtAbbruchClick(Sender: TObject);
begin
  { The abort button only closes the dialog. }
  Close;
end;

// 00575C88
procedure TForm40.bbtFertigClick(Sender: TObject);
var
  OldName, NewName: string;
  PersonNr: Integer;
begin
  { The number of the person that is currently displayed is read first, so
    that the person list can be positioned on it again at the end. }
  PersonNr := DataModule2.tblPersonenNummer.AsInteger;

  { The old farm name is taken from the global string gStrListIndex39, the
    new one from the edit field. }
  OldName := gStrListIndex39;
  NewName := edtNeuerHofname.Text;

  { The farm name list is maintained under the primary index: the old entry
    is removed and the new one is added if it does not exist yet. An empty
    new name is not added - the listing trims the text and skips the append
    when the result is empty. }
  DataModule2.tblHofnamen.Open;
  DataModule2.tblHofnamen.IndexName := '';
  if DataModule2.tblHofnamen.FindKey([OldName]) then
    DataModule2.tblHofnamen.Delete;
  if not DataModule2.tblHofnamen.FindKey([NewName]) then
  begin
    if Trim(NewName) <> '' then
    begin
      DataModule2.tblHofnamen.Append;
      DataModule2.tblHofnamenHofname.AsString := NewName;
      DataModule2.tblHofnamen.Post;
    end;
  end;

  { All persons with the old farm name are renamed as well. }
  if edtNeuerHofname.Text <> OldName then
  begin
    DataModule2.tblPersonen.Open;
    DataModule2.tblPersonen.DisableControls;
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof do
    begin
      if DataModule2.tblPersonenHausname.AsString = OldName then
      begin
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenHausname.AsString := edtNeuerHofname.Text;
        DataModule2.tblPersonen.Post;
      end;
      DataModule2.tblPersonen.Next;
    end;
    { The person list is positioned on the person that was displayed
      before the rename. }
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([PersonNr]);
    DataModule2.tblPersonen.EnableControls;
  end;

  { All tables that show farm names are refreshed. }
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.Refresh;
  DataModule2.tblPersonen2.Refresh;
  DataModule2.tblPersonen3.Refresh;
  DataModule2.tblPersonen4.Refresh;
  DataModule2.tblPersonen5.Refresh;
  DataModule2.tblPersonen6.Refresh;

  Close;
  Form1.anzeigen;
end;

// 00575F0C
procedure TForm40.FormActivate(Sender: TObject);
begin
  { The farm name that is to be changed is taken from the global string
    gStrListIndex39, which the calling form has filled. }
  edtNeuerHofname.Text := gStrListIndex39;
end;

end.
