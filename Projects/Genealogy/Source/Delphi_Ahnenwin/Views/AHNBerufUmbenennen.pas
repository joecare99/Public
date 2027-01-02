unit AHNBerufUmbenennen;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls, AHNTextHint;

type
  TForm37 = class(TForm)
  published
    lblNeuerBeruf: TLabel; //2F0
    shpTrennlinieUnten: TShape; //2F4
    shpTrennlinieOben: TShape; //2F8
    lblHinweis: TLabel; //2FC
    edtNeuerBeruf: TTextHintEdit; //300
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
begin
  DataModule2.BerufUmbenennen(gStrListIndex36, edtNeuerBeruf.Text);
  Close;
  Form1.anzeigen;
end;

end.
