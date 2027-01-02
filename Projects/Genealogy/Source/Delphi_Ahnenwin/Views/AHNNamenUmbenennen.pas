unit AHNNamenUmbenennen;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, AHNTextHint;

type
  TForm34 = class(TForm)
  published
    edtNeuerName: TTextHintEdit; //2F0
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
begin
  DataModule2.NachnameUmbenennen(gStrListAuswahl28, edtNeuerName.Text);
  Close;
  Form1.anzeigen;
end;

end.
