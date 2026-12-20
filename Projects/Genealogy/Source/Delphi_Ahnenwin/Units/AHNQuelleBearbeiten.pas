unit AHNQuelleBearbeiten;

{-------------------------------------------------------------------------------
  AHNQuelleBearbeiten (formerly Unit30) - TForm30, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit30.pas and the original resource
  Source\Projects_AhnenWin\Form30.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Buttons, DBCtrls, Forms, Controls, Grids, DB, DBTables, Windows, Messages,
  AHNGlobals, AHNDatenmodul;

type
  TForm30 = class(TForm)
  published
    lblNeueQuelle: TLabel; //2F0
    shpWert1: TShape; //2F4
    shpWert2: TShape; //2F8
    lblAllegleichlautendenQuellenwe: TLabel; //2FC
    lblWert3: TLabel; //300
    bbtAbbruch: TBitBtn; //304
    bbtFertig: TBitBtn; //308
    shpWert3: TShape; //30C
    dbeTitel: TDBEdit; //310
    lblAbk: TLabel; //314
    dbeAbk: TDBEdit; //318
    lblEreignis: TLabel; //31C
    dbeEreig: TDBEdit; //320
    lblVon: TLabel; //324
    lblBis: TLabel; //328
    dbeVon: TDBEdit; //32C
    dbeBis: TDBEdit; //330
    lblStandort: TLabel; //334
    dbeStandort: TDBComboBox; //338
    lblWert9: TLabel; //33C
    dbmPubl: TDBMemo; //340
    lblRep: TLabel; //344
    dbeRep: TDBEdit; //348
    lblBemerkung: TLabel; //34C
    dbmBem: TDBMemo; //350
    lblBestand: TLabel; //354
    dbeBestand: TDBEdit; //358
    lblMedium: TLabel; //35C
    dbeMed: TDBEdit; //360
    shpWert4: TShape; //364
    lblWert15: TLabel; //368
    lblWert16: TLabel; //36C
    lblWert17: TLabel; //370
    lblWert18: TLabel; //374
    lblWert19: TLabel; //378
    lblWert20: TLabel; //37C
    lblWert21: TLabel; //380
    lblWert23: TLabel; //384
    lblWert24: TLabel; //388
    lblWert25: TLabel; //38C
    lblWert26: TLabel; //390
    lblBeispiele: TLabel; //394
    procedure FormKeyPress(Sender: TObject; var Key: Char); //00560EA8
    procedure FormShow(Sender: TObject); //00560EC8
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure bbtAbbruchClick(Sender: TObject); //005601E8
    procedure bbtFertigClick(Sender: TObject); //005601F4
  end;

var
  Form30: TForm30;

implementation

uses
  AHNVirtuelleFelder, AHNHauptfenster;

{$R ..\Forms\QuelleBearbeiten.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm30.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key is passed on to the form. }
  if Key = #13 then
  begin
    Key := #0;
    PostMessage(Handle, WM_KEYDOWN, VK_RETURN, 0);
  end;
end;

procedure TForm30.FormShow(Sender: TObject);
begin
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  if not DataModule2.tblGedcomQuellenTitel.FindKey([gListBoxAuswahl]) then
    raise Exception.Create('Die ausgewählte Quelle wurde nicht gefunden.');
  lblWert15.Caption := 'Matrikel Tegernsee';
  lblWert16.Caption := 'Matr.Tegernsee';
  lblWert17.Caption := 'Taufen - Trauungen - Sterbef' + #228 + 'lle';
  lblWert18.Caption := '1756';
  lblWert19.Caption := '1798';
  lblWert20.Caption := 'AEM M' + #252 + 'nchen';
  lblWert21.Caption := 'Erzbistum M' + #252 + 'nchen-Freising';
  lblWert23.Caption := '[Adresse des Archivs]';
  lblWert24.Caption := 'kann im Lesesaal eingesehen werden;' + #13 + #10 +
    'fotografieren nicht erlaubt; Mi...';
  lblWert25.Caption := 'Pfr. Tegernsee Bd. 12';
  lblWert26.Caption := 'Buch - Microfiche - Microfilm';
end;

procedure TForm30.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if DataModule2.tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    DataModule2.tblGedcomQuellenTitel.Cancel;
end;

procedure TForm30.bbtAbbruchClick(Sender: TObject);
begin
  Close;
end;

function Arbeitskopie(AOriginal: TTable; const AIndex: string): TTable;
begin
  Result := TTable.Create(nil);
  try
    Result.SessionName := AOriginal.SessionName;
    Result.DatabaseName := AOriginal.DatabaseName;
    Result.TableName := AOriginal.TableName;
    Result.IndexName := AIndex;
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure QuellenverweiseUmbenennen(ATabelle: TTable;
  const AFelder: array of string; const AAlt, ANeu: string;
  APersonen: Boolean);
var
  I: Integer;
  Geaendert: Boolean;
  Feld: TField;
begin
  ATabelle.First;
  while not ATabelle.Eof do
  begin
    Geaendert := False;
    for I := Low(AFelder) to High(AFelder) do
    begin
      Feld := ATabelle.FieldByName(AFelder[I]);
      if SameText(Trim(Feld.AsString), Trim(AAlt)) then
      begin
        if not Geaendert then ATabelle.Edit;
        Feld.AsString := ANeu;
        Geaendert := True;
      end;
    end;
    if Geaendert then
    begin
      if APersonen then
      begin
        Feld := ATabelle.FieldByName('Kommentar');
        Feld.AsString := PersonenCHANSetzen(Feld.AsString, Now);
      end;
      ATabelle.Post;
    end;
    ATabelle.Next;
  end;
end;

procedure QuellenauswahlUmbenennen(ACombo: TComboBox; const AAlt, ANeu: string);
var
  I: Integer;
  Text: string;
begin
  Text := ACombo.Text;
  for I := ACombo.Items.Count - 1 downto 0 do
    if SameText(Trim(ACombo.Items[I]), Trim(AAlt)) then
      ACombo.Items.Delete(I);
  if ACombo.Items.IndexOf(ANeu) < 0 then ACombo.Items.Add(ANeu);
  if SameText(Trim(Text), Trim(AAlt)) then Text := ANeu;
  ACombo.Text := Text;
end;

procedure TForm30.bbtFertigClick(Sender: TObject);
var
  Alt, Neu: string;
  Quellen, Personen, Ehen: TTable;
  Datenbank: TDatabase;
  Isolation: TTransIsolation;
  Tabellen: array[0..10] of TTable;
  I: Integer;
begin
  if DataModule2.tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    DataModule2.tblGedcomQuellenTitel.UpdateRecord;
  Alt := gListBoxAuswahl;
  Neu := Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString);
  if Neu = '' then
    raise Exception.Create('Bitte geben Sie einen Quellentitel ein.');

  if Neu <> Alt then
  begin
    Tabellen[0] := DataModule2.tblPersonen;
    Tabellen[1] := DataModule2.tblPersonen2;
    Tabellen[2] := DataModule2.tblPersonen3;
    Tabellen[3] := DataModule2.tblPersonen4;
    Tabellen[4] := DataModule2.tblPersonen5;
    Tabellen[5] := DataModule2.tblPersonen6;
    Tabellen[6] := DataModule2.tblPersonen7;
    Tabellen[7] := DataModule2.tblEhen;
    Tabellen[8] := DataModule2.tblEhen2;
    Tabellen[9] := DataModule2.tblEhen3;
    Tabellen[10] := DataModule2.tblEhen4;
    for I := Low(Tabellen) to High(Tabellen) do
      if Tabellen[I].Active and (Tabellen[I].State in [dsEdit, dsInsert]) then
      begin
        Tabellen[I].UpdateRecord;
        if (Tabellen[I].State = dsInsert) or Tabellen[I].Modified then
          raise Exception.Create('Bitte speichern oder verwerfen Sie zuerst die Änderungen an Personen und Familien.');
      end;
    for I := Low(Tabellen) to High(Tabellen) do
      if Tabellen[I].Active and (Tabellen[I].State = dsEdit) then
        Tabellen[I].Cancel;

    Quellen := nil;
    Personen := nil;
    Ehen := nil;
    Datenbank := nil;
    try
      Quellen := Arbeitskopie(DataModule2.tblGedcomQuellenTitel, 'tit');
      if Quellen.FindKey([Neu]) then
        while not Quellen.Eof and SameText(Trim(Quellen.FieldByName('Titel').AsString), Neu) do
        begin
          if Quellen.FieldByName('N').AsInteger <>
            DataModule2.tblGedcomQuellenTitelN.AsInteger then
            raise Exception.Create('Ein Eintrag mit diesem Quellentitel besteht bereits.');
          Quellen.Next;
        end;
      Personen := Arbeitskopie(DataModule2.tblPersonen, '');
      Ehen := Arbeitskopie(DataModule2.tblEhen, '');
      Datenbank := DataModule2.tblGedcomQuellenTitel.OpenDatabase;
      if Datenbank.InTransaction then
        raise Exception.Create('Die Quelle kann während einer anderen Transaktion nicht umbenannt werden.');
      Isolation := Datenbank.TransIsolation;
      Datenbank.TransIsolation := tiDirtyRead;
      try
        Datenbank.StartTransaction;
        try
          DataModule2.tblGedcomQuellenTitelTitel.AsString := Neu;
          DataModule2.tblGedcomQuellenTitel.Post;
          QuellenverweiseUmbenennen(Personen,
            ['Quelle', 'Quelleg', 'Quellet', 'Quelles', 'Quelleb'], Alt, Neu, True);
          QuellenverweiseUmbenennen(Ehen, ['Hqu', 'Saqu', 'Schqu'], Alt, Neu, False);
          Datenbank.Commit;
        except
          if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
          if Ehen.State in [dsEdit, dsInsert] then Ehen.Cancel;
          if DataModule2.tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
            DataModule2.tblGedcomQuellenTitel.Cancel;
          if Datenbank.InTransaction then Datenbank.Rollback;
          DataModule2.tblGedcomQuellenTitel.Refresh;
          raise;
        end;
      finally
        Datenbank.TransIsolation := Isolation;
      end;
    finally
      if Datenbank <> nil then DataModule2.tblGedcomQuellenTitel.CloseDatabase(Datenbank);
      Ehen.Free;
      Personen.Free;
      Quellen.Free;
    end;
    for I := Low(Tabellen) to High(Tabellen) do
      if Tabellen[I].Active then Tabellen[I].Refresh;
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert11, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert12, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert13, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert14, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.DetailsFrame.cmbWert15, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.EheFrame.cmbWert23, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.EheFrame.cmbWert24, Alt, Neu);
    QuellenauswahlUmbenennen(Form1.EheFrame.cmbWert25, Alt, Neu);
    gListBoxAuswahl := Neu;
  end
  else if DataModule2.tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
    DataModule2.tblGedcomQuellenTitel.Post;

  DataModule2.MerkeOrtsvorschlag(DataModule2.tblGedcomQuellenTitelStandort.AsString);
  Close;
end;


end.
