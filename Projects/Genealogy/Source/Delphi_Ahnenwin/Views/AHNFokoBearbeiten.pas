unit AHNFokoBearbeiten;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  SysUtils, Classes, DBGrids, StdCtrls, Menus, Buttons, Dialogs, Forms, Controls,
  Grids, DB, AHNDatenmodul, AHNFokoDaten;

type
  TForm21 = class(TForm)
  private
    FExportdatei: TextFile;
    FQuelle: TDataSource;
    FMitglieder: TDataSet;
    procedure SchreibeExportzeile(const AZeile: TFokoExportzeile);
  public
    procedure BindeDaten(AMitglieder: TDataSet);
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

uses AHNDruckvorschau, AHNGlobals, AHNFokoText;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm21.BindeDaten(AMitglieder: TDataSet);
begin
  FMitglieder := AMitglieder;
  if FQuelle = nil then
    FQuelle := TDataSource.Create(Self);
  FQuelle.DataSet := FMitglieder;
  dbgFoko.DataSource := FQuelle;
end;

procedure TForm21.sbtDruckenClick(Sender: TObject);
var
  AlterModus: string;
begin
  if (DruckvorschauForm = nil) or DruckvorschauForm.Visible then
    raise Exception.Create('Die Druckvorschau ist nicht verfuegbar.');
  if dbgFoko.DataSource = nil then
    raise Exception.Create('Die FOKO-Datenquelle ist nicht verfuegbar.');
  DruckvorschauForm.BereiteFokoVorschauVor(dbgFoko.DataSource.DataSet);
  AlterModus := gModus;
  gModus := 'FOKO';
  try
    DruckvorschauForm.ShowModal;
  finally
    gModus := AlterModus;
  end;
end;

procedure TForm21.SchreibeExportzeile(const AZeile: TFokoExportzeile);
begin
  Writeln(FExportdatei, FokoTextzeile(AZeile));
end;

procedure TForm21.btnTextdateiSpeichernClick(Sender: TObject);
var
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
      AssignFile(FExportdatei, dlgTextdatei.FileName);
      Rewrite(FExportdatei);
      try
        Writeln(FExportdatei, FokoTextKopf);
        DataModule2.ScanneFokoExport(SchreibeExportzeile);
      finally
        CloseFile(FExportdatei);
      end;
    end;
  end;
end;

procedure TForm21.sbtFertigClick(Sender: TObject);
begin
  { Die Sätze ohne PLZ_KZ zählen. }
  if DataModule2.ZaehleFokoOhnePLZ > 0 then
  begin
    if MessageDlg('Es fehlen noch PLZs. Weiter editieren ?', mtConfirmation, [mbYes, mbNo], 0) = mrNo then
      ModalResult := mrCancel;
  end
  else
    ModalResult := mrCancel;
end;

procedure TForm21.dbgFokoTitleClick(Sender: TObject; Column: TColumn);
var
  Sortierung: TFokoSortierung;
begin
  { Index nach dem angeklickten Spaltentitel setzen. }
  Sortierung := fsUnveraendert;
  if Column.Title.Caption = 'NAME' then
    Sortierung := fsName;
  if Column.Title.Caption = 'ORT' then
    Sortierung := fsOrt;
  DataModule2.SortiereFokoListe(Sortierung);
  Refresh;
end;

procedure TForm21.mnuZeileLoeschenClick(Sender: TObject);
begin
  if MessageDlg('Diese Zeile l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    DataModule2.LoescheFokoZeile;
end;


end.
