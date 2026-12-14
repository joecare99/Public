unit AHNBerufUmbenennen;

{-------------------------------------------------------------------------------
  AHNBerufUmbenennen (formerly Unit37) - TForm37, the "Berufe-Verwaltung" (occupation management) dialog.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit37.pas and the original resource
  Source\Projects_AhnenWin\Form37.dfm.

  The dialog is the counterpart of Unit34 ("Namens-Verwaltung"): it renames
  an occupation throughout the database.

    * the occupation list (Table35) gets the new entry, the old one is
      removed,
    * all persons with the old occupation are renamed as well,
    * the person list is repositioned on the person that was displayed
      before the rename.

  Method addresses (original binary):
    00574D20  BitBtn1Click   (abort)
    00574D2C  BitBtn2Click   (apply)
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls;

type
  TForm37 = class(TForm)
  published
    lblNeuerBeruf: TLabel; //2F0
    shpTrennlinieUnten: TShape; //2F4
    shpTrennlinieOben: TShape; //2F8
    lblHinweis: TLabel; //2FC
    edtNeuerBeruf: TEdit; //300
    bbtAbbruch: TBitBtn; //304
    bbtFertig: TBitBtn; //308
    lblAktuellerBeruf: TLabel; //30C
    procedure bbtFertigClick(Sender: TObject); //00574D2C
    procedure bbtAbbruchClick(Sender: TObject); //00574D20
  end;

var
  Form37: TForm37;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul;

{$R ..\Forms\BerufUmbenennen.DFM}

// 00574D20
procedure TForm37.bbtAbbruchClick(Sender: TObject);
begin
  { The abort button only closes the dialog. }
  Close;
end;

// 00574D2C
procedure TForm37.bbtFertigClick(Sender: TObject);
var
  OldJob, NewJob: string;
  PersonNr: Integer;
begin
  { The number of the person that is currently displayed is read first, so
    that the person list can be positioned on it again at the end. The
    listing reads it through the field Table1Nummer (offset $534) and
    keeps it in edi. }
  PersonNr := DataModule2.tblPersonenNummer.AsInteger;

  { The old occupation is taken from the global string gStrListIndex36, the
    new one from the edit field. }
  OldJob := gStrListIndex36;
  NewJob := edtNeuerBeruf.Text;

  { The occupation list is maintained under the index "ber": the old entry
    is removed and the new one is added if it does not exist yet. An empty
    new occupation is not added - the listing trims the text and skips the
    append when the result is empty. }
  DataModule2.tblBerufe.Open;
  DataModule2.tblBerufe.IndexName := 'ber';
  if DataModule2.tblBerufe.FindKey([OldJob]) then
    DataModule2.tblBerufe.Delete;
  if not DataModule2.tblBerufe.FindKey([NewJob]) then
  begin
    if Trim(NewJob) <> '' then
    begin
      DataModule2.tblBerufe.Append;
      DataModule2.tblBerufeOcc.AsString := NewJob;
      DataModule2.tblBerufe.Post;
    end;
  end;

  { All persons with the old occupation are renamed as well. }
  if edtNeuerBeruf.Text <> OldJob then
  begin
    DataModule2.tblPersonen.Open;
    DataModule2.tblPersonen.DisableControls;
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof do
    begin
      if DataModule2.tblPersonenBeruf.AsString = OldJob then
      begin
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenBeruf.AsString := edtNeuerBeruf.Text;
        DataModule2.tblPersonen.Post;
      end;
      DataModule2.tblPersonen.Next;
    end;
    { The person list is positioned on the person that was displayed
      before the rename - the listing looks the number up with FindKey. }
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([PersonNr]);
    DataModule2.tblPersonen.EnableControls;
  end;

  { All tables that show occupations are refreshed. }
  DataModule2.tblPersonen2.Refresh;
  DataModule2.tblPersonen3.Refresh;
  DataModule2.tblPersonen4.Refresh;
  DataModule2.tblPersonen5.Refresh;
  DataModule2.tblPersonen6.Refresh;

  Close;
  Form1.anzeigen;
end;

end.
