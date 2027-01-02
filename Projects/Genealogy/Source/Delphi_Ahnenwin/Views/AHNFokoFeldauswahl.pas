unit AHNFokoFeldauswahl;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNFokoFeldauswahl (formerly Unit31) - TForm31, the FOKO list field selection of AHNENWIN 5.1.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit31.pas and the original resource
  Source\Projects_AhnenWin\Form31.dfm.

  The dialog selects the fields that the FOKO list is to contain. Two of the
  check boxes are action buttons:

    CheckBox9  "alle markieren"   - marks all the other fifteen
    CheckBox10 "alle loeschen"    - clears all the other fifteen

  Both leave their own state untouched - the listing of the two handlers
  contains the other fifteen check boxes and not the respective one.

  Method addresses (original binary):
    00562F00  CheckBox9Click    (alle markieren)
    00562FF8  CheckBox10Click   (alle loeschen)
    005630F0  BitBtn1Click      (Fertig)
    005630FC  BitBtn2Click      (close)
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Forms, Controls;

type
  TForm31 = class(TForm)
  published
    bbtFertig: TBitBtn; //2F0
    bbtWert2: TBitBtn; //2F4
    panQuellen: TPanel; //2F8
    chkQuellen: TCheckBox; //2FC
    chkIDs: TCheckBox; //300
    chkTexte: TCheckBox; //304
    chkBeruf: TCheckBox; //308
    chkBekenntnis: TCheckBox; //30C
    chkTodesursachen: TCheckBox; //310
    chkHausname: TCheckBox; //314
    chkTaufpaten: TCheckBox; //318
    chkTrauzeugen: TCheckBox; //31C
    chkLebensorte: TCheckBox; //320
    chkB252rgerorte: TCheckBox; //324
    panAlphabetischeListe: TPanel; //328
    chkAlphabetischeListe: TCheckBox; //32C
    chkAhnenschwundber252cks: TCheckBox; //330
    chkNichtehelNachkommen: TCheckBox; //334
    panAllemarkieren: TPanel; //338
    chkAllemarkieren: TCheckBox; //33C
    chkAllel246schen: TCheckBox; //340
    procedure bbtFertigClick(Sender: TObject); //005630F0
    procedure bbtWert2Click(Sender: TObject); //005630FC
    procedure chkAllemarkierenClick(Sender: TObject); //00562F00
    procedure chkAllel246schenClick(Sender: TObject); //00562FF8
  end;

var
  Form31: TForm31;

implementation

{$R ..\Forms\FokoFeldauswahl.DFM}

// 00562F00
procedure TForm31.chkAllemarkierenClick(Sender: TObject);
begin
  { "alle markieren" - all the field check boxes are marked. The check box
    itself is not part of the list, the listing touches fifteen boxes. }
  chkIDs.Checked := True;
  chkQuellen.Checked := True;
  chkTexte.Checked := True;
  chkBeruf.Checked := True;
  chkBekenntnis.Checked := True;
  chkTodesursachen.Checked := True;
  chkAlphabetischeListe.Checked := True;
  chkAhnenschwundber252cks.Checked := True;
  chkNichtehelNachkommen.Checked := True;
  chkHausname.Checked := True;
  chkTaufpaten.Checked := True;
  chkTrauzeugen.Checked := True;
  chkLebensorte.Checked := True;
  chkB252rgerorte.Checked := True;
  chkAllel246schen.Checked := True;
end;

// 00562FF8
procedure TForm31.chkAllel246schenClick(Sender: TObject);
begin
  { "alle loeschen" - all the field check boxes are cleared. As above, the
    check box itself is not part of the list. }
  chkIDs.Checked := False;
  chkQuellen.Checked := False;
  chkTexte.Checked := False;
  chkBeruf.Checked := False;
  chkBekenntnis.Checked := False;
  chkTodesursachen.Checked := False;
  chkAlphabetischeListe.Checked := False;
  chkAhnenschwundber252cks.Checked := False;
  chkAllemarkieren.Checked := False;
  chkNichtehelNachkommen.Checked := False;
  chkHausname.Checked := False;
  chkTaufpaten.Checked := False;
  chkTrauzeugen.Checked := False;
  chkLebensorte.Checked := False;
  chkB252rgerorte.Checked := False;
end;

// 005630F0
procedure TForm31.bbtFertigClick(Sender: TObject);
begin
  { "Fertig" - the dialog is hidden, the selection is read by the caller
    when the form is shown again. }
  Hide;
end;

// 005630FC
procedure TForm31.bbtWert2Click(Sender: TObject);
begin
  { The second button closes the dialog. }
  Close;
end;

end.
