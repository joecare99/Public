unit AHNNamensliste;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNNamensliste (formerly Unit28) - TForm28, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit28.pas and the original resource
  Source\Projects_AhnenWin\Form28.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Buttons, ExtCtrls, StdCtrls, Forms, Controls, Grids, DB;

type
  TForm28 = class(TForm)
  published
    bbtFertig: TBitBtn; //2F0
    shpTrennlinie: TShape; //2F4
    btnSuchen: TButton; //2F8
    chkGenau: TCheckBox; //2FC
    lstNamen: TListBox; //300
    btnSpeichern: TButton; //304
    procedure FormActivate(Sender: TObject); //005749AC
    procedure lstNamenClick(Sender: TObject); //00574AA0
    procedure btnSpeichernClick(Sender: TObject); //00574AB8
    procedure lstNamenDblClick(Sender: TObject); //005748EC
    procedure bbtFertigClick(Sender: TObject); //00574124
    procedure btnSuchenClick(Sender: TObject); //00574220
    procedure lstNamenKeyPress(Sender: TObject; var Key: Char); //005747C0
  end;

var
  Form28: TForm28;

implementation

uses
  Dialogs, AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNNamenUmbenennen,
  AHNListenfilter, AHNPersonenDaten;

{$R ..\Forms\Namensliste.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm28.FormActivate(Sender: TObject);
begin
  { The list of the names is filled; the name that was marked is marked
    again. }
  if lstNamen.ItemIndex + 1 > 0 then
    gIntListIndex28 := lstNamen.ItemIndex;
  lstNamen.Clear;
  DataModule2.LeseNachnamenliste(lstNamen.Items);
  lstNamen.ItemIndex := gIntListIndex28;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstNamen.SetFocus;
end;

procedure TForm28.lstNamenClick(Sender: TObject);
begin
  { The number of the marked name is remembered. }
  gIntListIndex28 := lstNamen.ItemIndex;
end;

procedure TForm28.btnSpeichernClick(Sender: TObject);
begin
  { The list of the names is written into a text file. }
  Form1.Lb_speich(Form28);
end;

procedure TForm28.lstNamenDblClick(Sender: TObject);
begin
  { The name that was clicked is taken over; the dialog for the name is
    shown. }
  gStrListAuswahl28 := lstNamen.Items[gIntListIndex28];
  Form34.lblAktuellerName.Caption := 'Aktueller Name: ' + gStrListAuswahl28;
  Form34.Show;
end;

procedure TForm28.bbtFertigClick(Sender: TObject);
begin
  { A new name is created: the list gets a blank entry at the end. }
  DataModule2.ErgaenzeLeerenNachnamen;
  gIntListIndex28 := 0;
  lstNamen.ItemIndex := 0;
  ModalResult := mrCancel;
end;

procedure TForm28.btnSuchenClick(Sender: TObject);
var
  name: string;
  Filter: TListenfilter;
begin
  { The persons whose name is the same as the marked entry of the list are
    collected in the grid of the main form.  The first row of the grid
    shows the name that was searched for. }
  name := Copy(lstNamen.Items[lstNamen.ItemIndex], 1, 32);
  if name <> '' then
  begin
    Filter := TListenfilter.Create(name, chkGenau.Checked);
    try
      Form1.BearbeitenFrame.BereiteSuchlisteVor('Name: ' + name);
      DataModule2.ScannePersonensuchfeld(psfName, Filter.Passt,
        Form1.BearbeitenFrame.ZeigeSuchlistentreffer);
    finally
      Filter.Free;
    end;
    Close;
  end;
end;

procedure TForm28.lstNamenKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key has the same effect as a double click. }
  if Key = #13 then
  begin
    gStrListAuswahl28 := lstNamen.Items[lstNamen.ItemIndex];
    if Trim(gStrListAuswahl28) = '' then
    begin
      ShowMessage('Der leere Eintrag kann nicht ge' + #228 + 'ndert werden.');
      Exit;
    end;
    Form34.lblAktuellerName.Caption := 'Aktueller Name: ' + gStrListAuswahl28;
    Form34.Show;
  end;
end;


end.
