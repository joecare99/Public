unit AHNHofnamenUmbenennen;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, AHNTextHint;

type
  TForm40 = class(TForm)
  published
    lblNeuerHofname: TLabel; //2F0
    shpTrennlinieUnten: TShape; //2F4
    shpTrennlinieOben: TShape; //2F8
    lblHinweis: TLabel; //2FC
    edtNeuerHofname: TTextHintEdit; //300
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
begin
  DataModule2.HofnameUmbenennen(gStrListIndex39, edtNeuerHofname.Text);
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
