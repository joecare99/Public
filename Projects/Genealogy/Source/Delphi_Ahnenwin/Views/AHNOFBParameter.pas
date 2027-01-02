unit AHNOFBParameter;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNOFBParameter (formerly Unit24) - TForm24, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit24.pas and the original resource
  Source\Projects_AhnenWin\Form24.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Buttons, Forms, Controls, Grids, DB, Dialogs, AHNGlobals, AHNHauptfenster;

type
  TForm24 = class(TForm)
  published
    lblNamen: TLabel; //2F0
    lblOrte: TLabel; //2F4
    lstWert1: TListBox; //2F8
    lstWert2: TListBox; //2FC
    lstWert3: TListBox; //300
    lstWert4: TListBox; //304
    btnWert2: TButton; //308
    btnWert3: TButton; //30C
    btnWert4: TButton; //310
    btnWert5: TButton; //314
    btnWert6: TButton; //318
    btnWert7: TButton; //31C
    panAlter: TPanel; //320
    shpWert1: TShape; //324
    panOFBDruck: TPanel; //328
    btnListenaktualisieren: TButton; //32C
    chkAlter: TCheckBox; //330
    chkBeruf: TCheckBox; //334
    chkText: TCheckBox; //338
    chkTodesursache: TCheckBox; //33C
    chkTrauzeugen: TCheckBox; //340
    chkTaufpaten: TCheckBox; //344
    panAllemarkieren: TPanel; //348
    radAllemarkieren: TRadioButton; //34C
    radMarkierungenentfernen: TRadioButton; //350
    sbtOFBDruck: TSpeedButton; //354
    sbtAbbruch: TSpeedButton; //358
    chkNichtehelKinder: TCheckBox; //35C
    chkBekenntnis: TCheckBox; //360
    lstWert5: TListBox; //364
    lstWert6: TListBox; //368
    btnWert1: TButton; //36C
    btnWert8: TButton; //370
    btnWert10: TButton; //374
    lblHofnamen: TLabel; //378
    chkAuchEinzelpersonen: TCheckBox; //37C
    panSortiertnach: TPanel; //380
    lblSortiertnach: TLabel; //384
    radGeburtsDatum: TRadioButton; //388
    radHeiratsDatum: TRadioButton; //38C
    radNameVorname: TRadioButton; //390
    chkKindertabellarisch: TCheckBox; //394
    chkOrteabk252rzen: TCheckBox; //398
    chkAuchEinzelpersonen2: TCheckBox; //39C
    chkMitVornamen: TCheckBox; //3A0
    lblNamenListe: TLabel; //3A4
    chkMitGebJahr: TCheckBox; //3A8
    chkDatensatzNr: TCheckBox; //3AC
    chkAndSchreibw: TCheckBox; //3B0
    chkUID: TCheckBox;
    chkLetzteAenderung: TCheckBox;
    procedure radMarkierungenentfernenClick(Sender: TObject); //0055F5E0
    procedure sbtOFBDruckClick(Sender: TObject); //0055F698
    procedure sbtAbbruchClick(Sender: TObject); //0055F78C
    procedure lstWert4DblClick(Sender: TObject); //0055F11C
    procedure FormClose(sender:tobject;var action:tcloseaction); //0055F144
    procedure radAllemarkierenClick(Sender: TObject); //0055F528
    procedure btnWert8Click(Sender: TObject); //0055F8C4
    procedure btnWert10Click(Sender: TObject); //0055F920
    procedure lstWert5DblClick(Sender: TObject); //0055F954
    procedure chkMitVornamenClick(Sender: TObject); //0055F7BC
    procedure chkMitGebJahrClick(Sender: TObject); //0055F7E4
    procedure btnWert1Click(Sender: TObject); //0055F80C
    procedure btnWert2Click(Sender: TObject); //0055EEAC
    procedure btnWert4Click(Sender: TObject); //0055EF20
    procedure btnWert6Click(Sender: TObject); //0055EF48
    procedure btnListenaktualisierenClick(Sender: TObject); //0055EE60
    procedure FormShow(Sender: TObject); //0055EE78
    procedure listanz; //0055EC64
    procedure lstWert1DblClick(Sender: TObject); //0055F00C
    procedure lstWert2DblClick(Sender: TObject); //0055F080
    procedure lstWert3DblClick(Sender: TObject); //0055F0F4
    procedure btnWert3Click(Sender: TObject); //0055EF5C
    procedure btnWert5Click(Sender: TObject); //0055EFD0
    procedure btnWert7Click(Sender: TObject); //0055EFF8
  end;

var
  Form24: TForm24;

implementation

uses
  AHNDatenmodul;

{$R ..\Forms\OFBParameter.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm24.radMarkierungenentfernenClick(Sender: TObject);
begin
  { None of the kinds of the relations is wanted. }
  chkAuchEinzelpersonen.Checked := False;
  chkNichtehelKinder.Checked := False;
  chkDatensatzNr.Checked := False;
  chkAlter.Checked := False;
  chkBeruf.Checked := False;
  chkText.Checked := False;
  chkTodesursache.Checked := False;
  chkTrauzeugen.Checked := False;
  chkTaufpaten.Checked := False;
  chkBekenntnis.Checked := False;
  chkAndSchreibw.Checked := False;
  chkUID.Checked := False;
  chkLetzteAenderung.Checked := False;
end;

procedure TForm24.sbtOFBDruckClick(Sender: TObject);
begin
  { The print of the family chart is started.  The user gets a warning
    when nothing was selected at all. }
  if (lstWert3.Items.Count = 0) and (lstWert4.Items.Count = 0) and
     (lstWert6.Items.Count = 0) then
    Application.MessageBox('Weder Name noch Ort noch Hofname ausgew' + #228 + 'hlt',
      'OFB-Druck', 0);
  gStrTextWert113 := 'butt1';
  ModalResult := mrCancel;
end;

procedure TForm24.sbtAbbruchClick(Sender: TObject);
begin
  gStrTextWert113 := 'butt8';
  ModalResult := mrCancel;
end;

procedure TForm24.lstWert4DblClick(Sender: TObject);
begin
  { The marked entry is removed. }
  lstWert4.Items.Delete(lstWert4.ItemIndex);
end;

procedure TForm24.FormClose(sender: tobject; var action: tcloseaction);
var
  I: Integer;
begin
  //0055F144: Listeninhalte und Auswahlstatus in die globalen
  //Suchkriterien rueberkopieren ( '%' getrennte Bitmasken-Zustaende ).
  gStrTextWert24 := '';
  for I := 0 to lstWert3.Count - 1 do
    gStrTextWert24 := gStrTextWert24 + lstWert3.Items[I] + '%';
  gStrTextWert242 := '';
  for I := 0 to lstWert4.Count - 1 do
    gStrTextWert242 := gStrTextWert242 + lstWert4.Items[I] + '%';
  gIntWert24 := 0; gIntWert242 := 0; gIntWert243 := 0;
  gIntWert244 := 0; gIntWert245 := 0; gIntWert246 := 0;
  gIntWert247 := 0; gIntWert248 := 0; gIntWert249 := 0;
  gIntWert2410 := 0; gIntWert2411 := 0; gIntWert2412 := 0;
  gIntWert2413 := 0; gIntWert2414 := 0; gIntWert2415 := 0;
  gIntWert2416 := 0; gIntWert2417 := 0; gIntWert2418 := 0;
  if radGeburtsDatum.Checked then gIntWert24 := 1;
  if radHeiratsDatum.Checked then gIntWert242 := 1;
  if radNameVorname.Checked then gIntWert243 := 1;
  if chkAuchEinzelpersonen.Checked then gIntWert2416 := 1;
  if chkNichtehelKinder.Checked then gIntWert2411 := 1;
  if chkDatensatzNr.Checked then gIntWert2417 := 1;
  if chkAlter.Checked then gIntWert244 := 1;
  if chkBeruf.Checked then gIntWert245 := 1;
  if chkText.Checked then gIntWert246 := 1;
  if chkTodesursache.Checked then gIntWert247 := 1;
  if chkTrauzeugen.Checked then gIntWert248 := 1;
  if chkTaufpaten.Checked then gIntWert249 := 1;
  if chkBekenntnis.Checked then gIntWert2410 := 1;
  if chkAndSchreibw.Checked then gIntWert2418 := 1;
  if chkKindertabellarisch.Checked then gIntWert2412 := 1;
  if chkOrteabk252rzen.Checked then gIntWert2413 := 1;
  if chkMitVornamen.Checked then gIntWert2414 := 1;
  if chkMitGebJahr.Checked then gIntWert2415 := 1;
end;

procedure TForm24.radAllemarkierenClick(Sender: TObject);
begin
  { All the kinds of the relations are wanted. }
  chkAuchEinzelpersonen.Checked := True;
  chkNichtehelKinder.Checked := True;
  chkDatensatzNr.Checked := True;
  chkAlter.Checked := True;
  chkBeruf.Checked := True;
  chkText.Checked := True;
  chkTodesursache.Checked := True;
  chkTrauzeugen.Checked := True;
  chkTaufpaten.Checked := True;
  chkBekenntnis.Checked := True;
  chkAndSchreibw.Checked := True;
  chkUID.Checked := True;
  chkLetzteAenderung.Checked := True;
end;

procedure TForm24.btnWert8Click(Sender: TObject);
begin
  { The marked entry is removed from the list of the persons. }
  lstWert6.Items.Delete(lstWert6.ItemIndex);
  if lstWert6.Items.Count = 0 then
  begin
    radGeburtsDatum.Enabled := True;
    radNameVorname.Enabled := True;
  end;
end;

procedure TForm24.btnWert10Click(Sender: TObject);
begin
  { The list of the persons is cleared. }
  lstWert6.Clear;
  radGeburtsDatum.Enabled := True;
  radNameVorname.Enabled := True;
end;

procedure TForm24.lstWert5DblClick(Sender: TObject);
begin
  { (0055F954) The marked Hofname is moved from ListBox5 into ListBox6.
    The user gets a warning if more than one Hofname is already selected.
    The two choices (RadioButton1 / RadioButton2) are then reset. }
  if lstWert6.Items.Count > 0 then
    ShowMessage('Es kann nur 1 Hofname ausgew' + #228 + 'hlt werden, ' + #13 + #10 +
                'sonst gibt es Durcheinand' + #228 + 'nder.');
  lstWert6.Items.Add(lstWert5.Items[lstWert5.ItemIndex]);
  if lstWert6.Items.Count > 0 then
  begin
    radGeburtsDatum.Enabled := False;
    radHeiratsDatum.Checked := True;
    radNameVorname.Enabled := False;
  end;
end;

procedure TForm24.chkMitVornamenClick(Sender: TObject);
begin
  { The two choices exclude each other. }
  if not chkMitVornamen.Checked then
    chkMitGebJahr.Checked := True;
end;

procedure TForm24.chkMitGebJahrClick(Sender: TObject);
begin
  { The two choices exclude each other. }
  if not chkMitVornamen.Checked then
    chkMitGebJahr.Checked := True;
end;

procedure TForm24.btnWert1Click(Sender: TObject);
begin
  { (0055F80C) The marked Hofname is moved from ListBox5 into ListBox6.
    This is the same effect as a double click in ListBox5.
    The two choices (RadioButton1 / RadioButton2) are then reset. }
  lstWert6.Items.Add(lstWert5.Items[lstWert5.ItemIndex]);
  if lstWert6.Items.Count > 0 then
  begin
    radGeburtsDatum.Enabled := False;
    radHeiratsDatum.Checked := True;
    radNameVorname.Enabled := False;
  end;
end;

procedure TForm24.btnWert2Click(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  lstWert3.Items.Add(lstWert1.Items[lstWert1.ItemIndex]);
end;

procedure TForm24.btnWert4Click(Sender: TObject);
begin
  { The marked entry is removed. }
  lstWert3.Items.Delete(lstWert3.ItemIndex);
end;

procedure TForm24.btnWert6Click(Sender: TObject);
begin
  { The list is cleared. }
  lstWert3.Clear;
end;

procedure TForm24.btnListenaktualisierenClick(Sender: TObject);
begin
  { The lists are rebuilt. }
  Form1.listen_akt;
  listanz;
end;

procedure TForm24.FormShow(Sender: TObject);
begin
  { The lists are filled; the two choices are enabled. }
  listanz;
  radGeburtsDatum.Enabled := True;
  radNameVorname.Enabled := True;
  { The original uses SetActiveControl, which is private in Delphi 9. }
  lstWert1.SetFocus;
end;

procedure TForm24.listanz;
begin
  lstWert1.Clear;
  lstWert2.Clear;
  lstWert3.Clear;
  lstWert4.Clear;
  lstWert5.Clear;
  lstWert6.Clear;
  DataModule2.LeseOFBAuswahllisten(lstWert1.Items, lstWert2.Items,
    lstWert5.Items);
end;

procedure TForm24.lstWert1DblClick(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  lstWert3.Items.Add(lstWert1.Items[lstWert1.ItemIndex]);
end;

procedure TForm24.lstWert2DblClick(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  lstWert4.Items.Add(lstWert2.Items[lstWert2.ItemIndex]);
end;

procedure TForm24.lstWert3DblClick(Sender: TObject);
begin
  { The marked entry is removed. }
  lstWert3.Items.Delete(lstWert3.ItemIndex);
end;

procedure TForm24.btnWert3Click(Sender: TObject);
begin
  { The marked entry is taken over into the list of the selection. }
  lstWert4.Items.Add(lstWert2.Items[lstWert2.ItemIndex]);
end;

procedure TForm24.btnWert5Click(Sender: TObject);
begin
  { The marked entry is removed. }
  lstWert4.Items.Delete(lstWert4.ItemIndex);
end;

procedure TForm24.btnWert7Click(Sender: TObject);
begin
  { The list is cleared. }
  lstWert4.Clear;
end;


end.
