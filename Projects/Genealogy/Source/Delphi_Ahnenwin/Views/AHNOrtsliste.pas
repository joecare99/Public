unit AHNOrtsliste;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNOrtsliste (formerly Unit14) - TForm14, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit14.pas and the original resource
  Source\Projects_AhnenWin\Form14.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Buttons, ExtCtrls, StdCtrls, Forms, Controls, Grids, DB, Dialogs;

type
  TForm14 = class(TForm)
  published
    bbtFertig: TBitBtn; //2F0
    shpTrennlinie: TShape; //2F4
    btnSuchen: TButton; //2F8
    chkGenau: TCheckBox; //2FC
    lstOrte: TListBox; //300
    btnSpeichern: TButton; //304
    procedure FormActivate(Sender: TObject); //0053C738
    procedure lstOrteClick(Sender: TObject); //0053C850
    procedure btnSpeichernClick(Sender: TObject); //0053C868
    procedure lstOrteKeyPress(Sender: TObject; var Key: Char); //0053C5C0
    procedure btnSuchenClick(Sender: TObject); //0053B964
    procedure bbtFertigClick(Sender: TObject); //0053C430
    procedure lstOrteDblClick(Sender: TObject); //0053C454
  end;

var
  Form14: TForm14;

implementation

uses
  AHNGlobals, AHNHauptfenster, AHNDatenmodul, AHNOrtBearbeiten;

{$R ..\Forms\Ortsliste.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm14.FormActivate(Sender: TObject);
begin
  { The list of the places is filled; the place that was marked is
    marked again. }
  if lstOrte.ItemIndex + 1 > 0 then
    gListBoxItemIndex := lstOrte.ItemIndex;
  lstOrte.Clear;
  DataModule2.LeseOrtsliste(lstOrte.Items);
  lstOrte.ItemIndex := gListBoxItemIndex;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstOrte.SetFocus;
end;

procedure TForm14.lstOrteClick(Sender: TObject);
begin
  { The number of the marked place is remembered. }
  gListBoxItemIndex := lstOrte.ItemIndex;
end;

procedure TForm14.btnSpeichernClick(Sender: TObject);
begin
  { The list of the places is written into a text file. }
  Form1.Lb_speich(Form14);
end;

procedure TForm14.lstOrteKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key has the same effect as a double click. }
  if Key = #13 then
  begin
    gListBoxText := lstOrte.Items[lstOrte.ItemIndex];
    if Trim(gListBoxText) <> '' then
      DataModule2.PositioniereListenort(gListBoxText);
    if Trim(gListBoxText) = '' then
    begin
      ShowMessage('Der leere Eintrag kann nicht ge' + #228 + 'ndert werden.');
      Exit;
    end;
    Form33.BindeDaten(DataModule2.OrteDataSet, DataModule2.PersonenDataSet,
      DataModule2.EhenDataSet);
    Form33.lblWert12.Caption := 'Aktueller Orts-Name: ' + gListBoxText;
    Form33.Show;
  end;
end;

procedure TForm14.btnSuchenClick(Sender: TObject);
begin
  { Die Liste der Orte in eine Datei schreiben. }
  Form1.Lb_speich(Form14);
end;

procedure TForm14.bbtFertigClick(Sender: TObject);
begin
  { The list is closed; no place is marked any more. }
  gListBoxItemIndex := 0;
  lstOrte.ItemIndex := 0;
  Close;
end;

procedure TForm14.lstOrteDblClick(Sender: TObject);
begin
  { The place that was clicked is taken over into the list of the
    places and the dialog for the place is shown. }
  gListBoxText := lstOrte.Items[lstOrte.ItemIndex];
  if Trim(gListBoxText) <> '' then
    DataModule2.PositioniereListenort(gListBoxText);
  if Trim(gListBoxText) = '' then
  begin
    ShowMessage('Der leere Eintrag kann nicht ge' + #228 + 'ndert werden.');
    Exit;
  end;
  Form33.BindeDaten(DataModule2.OrteDataSet, DataModule2.PersonenDataSet,
    DataModule2.EhenDataSet);
  Form33.lblWert12.Caption := 'Aktueller Orts-Name: ' + gListBoxText;
  Form33.Show;
end;


end.
