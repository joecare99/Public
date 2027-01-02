unit AHNHofnamenliste;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNHofnamenliste (formerly Unit39) - TForm39, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit39.pas and the original resource
  Source\Projects_AhnenWin\Form39.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, Buttons, ExtCtrls, Forms, Controls, Grids, DB;

type
  TForm39 = class(TForm)
  published
    btnSuchen: TButton; //2F0
    chkGenau: TCheckBox; //2F4
    bbtFertig: TBitBtn; //2F8
    shpTrennlinie: TShape; //2FC
    lstHofnamen: TListBox; //300
    btnSpeichern: TButton; //304
    procedure FormActivate(Sender: TObject); //00576840
    procedure lstHofnamenClick(Sender: TObject); //00576944
    procedure btnSpeichernClick(Sender: TObject); //0057695C
    procedure btnSuchenClick(Sender: TObject); //005761A8
    procedure bbtFertigClick(Sender: TObject); //0057674C
    procedure lstHofnamenDblClick(Sender: TObject); //00576774
  end;

var
  Form39: TForm39;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNHofnamenUmbenennen,
  AHNListenfilter, AHNPersonenDaten;

{$R ..\Forms\Hofnamenliste.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm39.FormActivate(Sender: TObject);
begin
  { The list of the estates is filled; the estate that was marked is
    marked again. }
  if lstHofnamen.ItemIndex + 1 > 0 then
    gIntListIndex39 := lstHofnamen.ItemIndex;
  lstHofnamen.Clear;
  DataModule2.LeseHofnamenliste(lstHofnamen.Items);
  lstHofnamen.ItemIndex := gIntListIndex39;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstHofnamen.SetFocus;
end;

procedure TForm39.lstHofnamenClick(Sender: TObject);
begin
  { The number of the marked estate is remembered. }
  gIntListIndex39 := lstHofnamen.ItemIndex;
end;

procedure TForm39.btnSpeichernClick(Sender: TObject);
begin
  { The list of the estates is written into a text file. }
  Form1.Lb_speich(Form39);
end;

procedure TForm39.btnSuchenClick(Sender: TObject);
var
  hofname: string;
  Filter: TListenfilter;
begin
  { The persons whose estate is the same as the marked entry of the list
    are collected in the grid of the main form. }
  hofname := Copy(lstHofnamen.Items[lstHofnamen.ItemIndex], 1, 32);
  if hofname <> '' then
  begin
    Filter := TListenfilter.Create(hofname, chkGenau.Checked);
    try
      Form1.BearbeitenFrame.BereiteSuchlisteVor('Hofname: ' + hofname);
      DataModule2.ScannePersonensuchfeld(psfHausname, Filter.Passt,
        Form1.BearbeitenFrame.ZeigeSuchlistentreffer);
    finally
      Filter.Free;
    end;
    Close;
  end;
end;

procedure TForm39.bbtFertigClick(Sender: TObject);
begin
  { The list is closed; no estate is marked any more. }
  gIntListIndex39 := 0;
  lstHofnamen.ItemIndex := 0;
  ModalResult := mrCancel;
end;

procedure TForm39.lstHofnamenDblClick(Sender: TObject);
begin
  { The estate that was clicked is taken over; the dialog for the estate
    is shown. }
  gStrListIndex39 := lstHofnamen.Items[lstHofnamen.ItemIndex];
  Form40.lblAktuellerHofname.Caption := 'Aktueller Hofname:    ' + gStrListIndex39;
  Form40.Show;
end;


end.
