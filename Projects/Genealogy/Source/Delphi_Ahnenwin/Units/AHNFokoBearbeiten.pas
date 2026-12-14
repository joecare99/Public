unit AHNFokoBearbeiten;

{-------------------------------------------------------------------------------
  AHNFokoBearbeiten (formerly Unit21) - TForm21, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit21.pas and the original resource
  Source\Projects_AhnenWin\Form21.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, DBGrids, StdCtrls, Menus, Buttons, Dialogs, Forms, Controls, Grids, DB, AHNDatenmodul, AHNFokoBericht;

type
  TForm21 = class(TForm)
  published
    dbgFoko: TDBGrid; //2F0
    lblSortierhinweis: TLabel; //2F4
    mnuZeile: TPopupMenu; //2F8
    mnuZeileLoeschen: TMenuItem; //2FC
    sbtFertig: TSpeedButton; //300
    btnTextdateiSpeichern: TButton; //304
    sbtDrucken: TSpeedButton; //308
    dlgTextdatei: TSaveDialog; //30C
    procedure sbtDruckenClick(Sender: TObject); //005CBD94
    procedure btnTextdateiSpeichernClick(Sender: TObject); //005CBF14
    procedure sbtFertigClick(Sender: TObject); //005CBC64
    procedure dbgFokoTitleClick(Sender: TObject; Column: TColumn); //005CBB1C
    procedure mnuZeileLoeschenClick(Sender: TObject); //005CBC10
  end;

var
  Form21: TForm21;

implementation

{$R ..\Forms\FokoBearbeiten.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm21.sbtDruckenClick(Sender: TObject);
begin
  { Die QuickReport-Labels beschriften }
  Form23.qrlWert1.Caption := 'FOKO-Datei:';
  Form23.qrlWert2.Caption := 'Name';
  Form23.qrlWert4.Caption := 'Bek.';
  Form23.qrlWert5.Caption := 'Staat';
  Form23.qrlWert6.Caption := 'PLZ';
  Form23.qrlWert7.Caption := 'Ort';
  Form23.qrlWert8.Caption := 'Terr.';
  Form23.qrlWert9.Caption := 'MK';
  Form23.qrlWert10.Caption := 'von';
  Form23.qrlWert11.Caption := 'bis';
  Form23.qrlWert3.Caption := 'FOKO-Datei';
  { Die Vorschau wird von der QuickReport-Kompatibilitaetsschicht nicht unterstützt. }
  { Form23.QuickRep1.Preview; }
end;

procedure TForm21.btnTextdateiSpeichernClick(Sender: TObject);
var
  f: TextFile;
  s: string;
begin
  { SaveDialog vorbereiten und Dateiwaehlung anzeigen }
  dlgTextdatei.DefaultExt := 'txt';
  dlgTextdatei.Filter := 'Text-Dateien (*.txt)|*.txt';

  if dlgTextdatei.Execute then
  begin
    s := Trim(dlgTextdatei.FileName);
    if s <> '' then
    begin
      AssignFile(f, dlgTextdatei.FileName);
      Rewrite(f);

      { Tabelle 20 exportieren }
      DataModule2.tblFokoMitglieder.DisableControls;
      DataModule2.tblFokoMitglieder.Open;
      DataModule2.tblFokoMitglieder.First;

      { Kopfzeile }
      Write(f, 'Name' + #9 + 'Bekenntnis' + #9 + 'Staat' + #9 + 'PLZ_KZ' + #9 +
        'Ort' + #9 + 'Territorium' + #9 + 'Beginn' + #9 + 'Ende');
      Writeln(f);

      { Datensaetze }
      while not DataModule2.tblFokoMitglieder.Eof do
      begin
        Write(f, DataModule2.tblFokoMitgliederNAME.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederBEKENN.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederSTAAT.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederPLZ_KZ.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederORT.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederTER.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederMK.AsString + #9);
        Write(f, DataModule2.tblFokoMitgliederVON.AsString);
        Write(f, DataModule2.tblFokoMitgliederBIS.AsString);
        Writeln(f);
        DataModule2.tblFokoMitglieder.Next;
      end;

      CloseFile(f);

      DataModule2.tblFokoMitglieder.First;
      DataModule2.tblFokoMitglieder.EnableControls;
    end;
  end;
end;

procedure TForm21.sbtFertigClick(Sender: TObject);
var
  i: Integer;
begin
  { Die Sätze ohne PLZ_KZ zählen. }
  DataModule2.tblFokoMitglieder.DisableControls;
  DataModule2.tblFokoMitglieder.First;
  i := 0;
  while not DataModule2.tblFokoMitglieder.Eof do
  begin
    if Trim(DataModule2.tblFokoMitgliederPLZ_KZ.AsString) = '' then
      Inc(i);
    DataModule2.tblFokoMitglieder.Next;
  end;
  DataModule2.tblFokoMitglieder.First;
  DataModule2.tblFokoMitglieder.EnableControls;
  if i > 0 then
  begin
    if MessageDlg('Es fehlen noch PLZs. Weiter editieren ?', mtConfirmation, [mbYes, mbNo], 0) = mrNo then
      ModalResult := mrCancel;
  end
  else
    ModalResult := mrCancel;
end;

procedure TForm21.dbgFokoTitleClick(Sender: TObject; Column: TColumn);
begin
  { Index nach dem angeklickten Spaltentitel setzen. }
  if Column.Title.Caption = 'NAME' then
    DataModule2.tblFokoMitglieder.IndexName := 'nam';
  if Column.Title.Caption = 'ORT' then
    DataModule2.tblFokoMitglieder.IndexName := 'ort';
  DataModule2.tblFokoMitglieder.First;
  Refresh;
end;

procedure TForm21.mnuZeileLoeschenClick(Sender: TObject);
begin
  if MessageDlg('Diese Zeile l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    DataModule2.tblFokoMitglieder.Delete;
end;


end.
