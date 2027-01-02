unit AHNGlobaleSuche;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNGlobaleSuche (formerly Unit18) - TForm18, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit18.pas and the original resource
  Source\Projects_AhnenWin\Form18.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, Buttons, ExtCtrls, Dialogs, Forms, Controls, Grids, DB,
  AHNTextHint;

type
  TForm18 = class(TForm)
  published
    lblOrtSucheinallenOrtsfeldern: TLabel; //2F0
    sbtSuchen: TSpeedButton; //2F4
    memKommentar: TMemo; //2F8
    panUndoder: TPanel; //2FC
    lblUndoder: TLabel; //300
    lblWert: TLabel; //304
    lblBedingung: TLabel; //308
    lblFeld: TLabel; //30C
    shpWert1: TShape; //310
    sbtWert2: TSpeedButton; //314
    sbtWert3: TSpeedButton; //318
    sbtWert4: TSpeedButton; //31C
    sbtWert5: TSpeedButton; //320
    sbtWert6: TSpeedButton; //324
    sbtWert7: TSpeedButton; //328
    sbtWert8: TSpeedButton; //32C
    sbtWert9: TSpeedButton; //330
    sbtWert10: TSpeedButton; //334
    cmbWert1: TComboBox; //338
    cmbWert2: TComboBox; //33C
    edtName: TTextHintEdit; //340
    cmbWert3: TComboBox; //344
    cmbWert4: TComboBox; //348
    edtVorname: TTextHintEdit; //34C
    cmbWert5: TComboBox; //350
    cmbWert6: TComboBox; //354
    edtWert3: TTextHintEdit; //358
    cmbWert7: TComboBox; //35C
    cmbWert8: TComboBox; //360
    edtWert4: TTextHintEdit; //364
    cmbWert9: TComboBox; //368
    cmbWert10: TComboBox; //36C
    edtWert5: TTextHintEdit; //370
    cmbWert11: TComboBox; //374
    cmbWert12: TComboBox; //378
    edtWert6: TTextHintEdit; //37C
    cmbWert13: TComboBox; //380
    cmbWert14: TComboBox; //384
    edtWert7: TTextHintEdit; //388
    cmbWert15: TComboBox; //38C
    cmbWert16: TComboBox; //390
    cmbWert17: TComboBox; //394
    cmbWert18: TComboBox; //398
    cmbWert19: TComboBox; //39C
    cmbWert20: TComboBox; //3A0
    edtWert8: TTextHintEdit; //3A4
    cmbWert21: TComboBox; //3A8
    cmbWert22: TComboBox; //3AC
    cmbWert23: TComboBox; //3B0
    cmbWert24: TComboBox; //3B4
    cmbWert25: TComboBox; //3B8
    cmbWert26: TComboBox; //3BC
    edtWert9: TTextHintEdit; //3C0
    btnAllel246schen: TButton; //3C4
    btnSpeichern: TButton; //3C8
    edtWert23: TTextHintEdit; //3CC
    bbtEnde: TBitBtn; //3D0
    btnGedcomschr: TButton; //3D4
    dlgWert1: TSaveDialog; //3DC
  private
    FFelderGefuellt: Boolean;
    FWeiterePersonen: TDataSet;
    FPersonen6: TDataSet;
    FEhen2: TDataSet;
    FEhen3: TDataSet;
    FVorfahren: TDataSet;
    procedure FuelleKriterienfelder;
    procedure SicherstellenDaten;
  public
    Mode: Integer; //24C  vom Original ueber Offset 24C adressiert
    procedure BindeDaten(AWeiterePersonen, APersonen6, AEhen2, AEhen3,
      AVorfahren: TDataSet);
  published
    procedure cmbWert1Exit(Sender: TObject); //0054D2A0
    procedure cmbWert3Exit(Sender: TObject); //0054D33C
    procedure cmbWert5Exit(Sender: TObject); //0054D3D8
    procedure sbtWert10Click(Sender: TObject); //0054D264
    procedure sbtWert7Click(Sender: TObject); //0054D1B0
    procedure sbtWert8Click(Sender: TObject); //0054D1EC
    procedure sbtWert9Click(Sender: TObject); //0054D228
    procedure cmbWert22Exit(Sender: TObject); //0054D6E4
    procedure cmbWert25Exit(Sender: TObject); //0054D780
    procedure FormClose(sender:tobject;var action:tcloseaction); //0054D81C
    procedure cmbWert13Exit(Sender: TObject); //0054D648
    procedure cmbWert7Exit(Sender: TObject); //0054D474
    procedure cmbWert9Exit(Sender: TObject); //0054D510
    procedure cmbWert11Exit(Sender: TObject); //0054D5AC
    procedure sbtSuchenClick(Sender: TObject); //0054C2BC
    procedure suchen; //00546490
    procedure FormShow(Sender: TObject); //0054C998
    procedure speichern; //00545F08
    procedure bbtEndeClick(Sender: TObject); //00545CF8
    procedure btnAllel246schenClick(Sender: TObject); //00545D20
    procedure btnSpeichernClick(Sender: TObject); //00546448
    procedure sbtWert4Click(Sender: TObject); //0054D0FC
    procedure sbtWert5Click(Sender: TObject); //0054D138
    procedure sbtWert6Click(Sender: TObject); //0054D174
    procedure sbtWert3Click(Sender: TObject); //0054D0C0
    procedure btnGedcomschrClick(Sender: TObject); //0054C9C4
    procedure FormActivate(Sender: TObject); //0054CB08
    procedure sbtWert2Click(Sender: TObject); //0054D094
  end;

var
  Form18: TForm18;

implementation

uses
  AHNGlobals, AHNHelpers, AHNDruckvorschau, AHNDatenmodul, AHNGedcomSchreiben, AHNHauptfenster, AHNTabellenLeerlauf,
  AHNFilterDaten, StrUtils, Windows;

procedure sub_00545A0C(AIn: AnsiString; var AOut: AnsiString);
var
  s: AnsiString;
  i: Integer;
begin
  //00545A0C: Befehlsziffern-Datumsangaben der Perfektionstabelle
  //ausdrucken und messen.
  s := AIn;
  AOut := s;
  if Trim(s) = '..' then
  begin
    AOut := '';
    Exit;
  end;
  if Copy(s, 1, 2) = 'HK' then
  begin
    AOut := 'HK ' + Copy(s, 4, 7);
    Exit;
  end;
  if Pos('vo.r', s) > 0 then
  begin
    AOut := Copy(s, 1, 2) + Copy(s, 4, 1) + ' ' + RightStr(s, 4);
    Exit;
  end;
  if Pos('na.ch', s) > 0 then
  begin
    AOut := Copy(s, 1, 2) + Copy(s, 4, 2) + ' ' + RightStr(s, 4);
    Exit;
  end;
  if Trim(s) = '' then
  begin
    AOut := '';
    Exit;
  end;
  while (Length(s) > 0) and ((s[1] = '.') or (s[1] = ' ')) do
    s := Copy(s, 2, 9);
  AOut := s;
  if (Length(s) > 0) and (s[1] > '9') then
  begin
    AOut := '';
    for i := 1 to Length(s) do
      if s[i] <> '.' then
        AOut := AOut + s[i];
    for i := 1 to Length(AOut) do
      if AOut[i] < ':' then
      begin
        Insert(' ', AOut, i);
        Break;
      end;
  end;
end;

{$R ..\Forms\GlobaleSuche.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm18.sbtWert3Click(Sender: TObject);
begin
  //0054D0C0: Suchgruppe 2 (Vorname/Ehepartner) leeren.
  cmbWert15.Text := '';
  cmbWert3.Text := '';
  cmbWert4.Text := '';
  edtVorname.Text := '';
end;

procedure TForm18.sbtWert4Click(Sender: TObject);
begin
  //0054D0FC: Suchgruppe 3 (Geburtsort) leeren.
  cmbWert16.Text := '';
  cmbWert5.Text := '';
  cmbWert6.Text := '';
  edtWert3.Text := '';
end;

procedure TForm18.sbtWert5Click(Sender: TObject);
begin
  //0054D138: Suchgruppe 4 (Gestorbensort) leeren.
  cmbWert17.Text := '';
  cmbWert7.Text := '';
  cmbWert8.Text := '';
  edtWert4.Text := '';
end;

procedure TForm18.sbtWert6Click(Sender: TObject);
begin
  //0054D174: Suchgruppe 5 (Taufpaten) leeren.
  cmbWert18.Text := '';
  cmbWert9.Text := '';
  cmbWert10.Text := '';
  edtWert5.Text := '';
end;

procedure TForm18.sbtWert7Click(Sender: TObject);
begin
  //0054D1B0: Suchgruppe 6 (Heiratsort) leeren.
  cmbWert19.Text := '';
  cmbWert11.Text := '';
  cmbWert12.Text := '';
  edtWert6.Text := '';
end;

procedure TForm18.sbtWert8Click(Sender: TObject);
begin
  //0054D1EC: Suchgruppe 7 (Beruf/Quelle) leeren.
  cmbWert20.Text := '';
  cmbWert13.Text := '';
  cmbWert14.Text := '';
  edtWert7.Text := '';
end;

procedure TForm18.sbtWert9Click(Sender: TObject);
begin
  //0054D228: Suchgruppe 8 (Sterberichtung) leeren.
  cmbWert23.Text := '';
  cmbWert22.Text := '';
  cmbWert21.Text := '';
  edtWert8.Text := '';
end;

procedure TForm18.sbtWert10Click(Sender: TObject);
begin
  //0054D264: Suchgruppe 9 (weitere Felder) leeren.
  cmbWert24.Text := '';
  cmbWert25.Text := '';
  cmbWert26.Text := '';
  edtWert9.Text := '';
end;

procedure TForm18.cmbWert1Exit(Sender: TObject);
begin
  //0054D2A0: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert1.Text = 'lebt' then
  begin
    cmbWert2.Text := '=';
    edtName.Text := 'j';
  end;
end;

procedure TForm18.cmbWert3Exit(Sender: TObject);
begin
  //0054D33C: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert3.Text = 'lebt' then
  begin
    cmbWert4.Text := '=';
    edtVorname.Text := 'j';
  end;
end;

procedure TForm18.cmbWert5Exit(Sender: TObject);
begin
  //0054D3D8: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert5.Text = 'lebt' then
  begin
    cmbWert6.Text := '=';
    edtWert3.Text := 'j';
  end;
end;

procedure TForm18.cmbWert7Exit(Sender: TObject);
begin
  //0054D474: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert7.Text = 'lebt' then
  begin
    cmbWert8.Text := '=';
    edtWert4.Text := 'j';
  end;
end;

procedure TForm18.cmbWert9Exit(Sender: TObject);
begin
  //0054D510: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert9.Text = 'lebt' then
  begin
    cmbWert10.Text := '=';
    edtWert5.Text := 'j';
  end;
end;

procedure TForm18.cmbWert11Exit(Sender: TObject);
begin
  //0054D5AC: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert11.Text = 'lebt' then
  begin
    cmbWert12.Text := '=';
    edtWert6.Text := 'j';
  end;
end;

procedure TForm18.cmbWert13Exit(Sender: TObject);
begin
  //0054D648: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert13.Text = 'lebt' then
  begin
    cmbWert14.Text := '=';
    edtWert7.Text := 'j';
  end;
end;

procedure TForm18.cmbWert22Exit(Sender: TObject);
begin
  //0054D6E4: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert22.Text = 'lebt' then
  begin
    cmbWert21.Text := '=';
    edtWert8.Text := 'j';
  end;
end;

procedure TForm18.cmbWert25Exit(Sender: TObject);
begin
  //0054D780: 'lebt' erzeugt die Bedingung '=' / 'j'.
  if cmbWert25.Text = 'lebt' then
  begin
    cmbWert26.Text := '=';
    edtWert9.Text := 'j';
  end;
end;

procedure TForm18.FormClose(sender: tobject; var action: tcloseaction);
begin
  //0054D81C: Suchbegriff Edit23 in die globale Suche merken.
  gStrWert18 := edtWert23.Text;
end;

procedure TForm18.BindeDaten(AWeiterePersonen, APersonen6, AEhen2, AEhen3,
  AVorfahren: TDataSet);
begin
  FWeiterePersonen := AWeiterePersonen;
  FPersonen6 := APersonen6;
  FEhen2 := AEhen2;
  FEhen3 := AEhen3;
  FVorfahren := AVorfahren;
end;

procedure TForm18.SicherstellenDaten;
begin
  if FWeiterePersonen = nil then
    BindeDaten(DataModule2.WeiterePersonenDataSet, DataModule2.Personen6DataSet,
      DataModule2.Ehen2DataSet, DataModule2.Ehen3DataSet,
      DataModule2.VorfahrenDataSet);
end;

procedure TForm18.speichern;
var
  F: TextFile;
  line, s, fn, dat: AnsiString;
begin
  SicherstellenDaten;
  //0055F08: Tabelle16 in eine TAB-getrennte Datei zur Perfektion ausgeben.
  dlgWert1.FilterIndex := 1;
  if not dlgWert1.Execute then
    Exit;
  dlgWert1.DefaultExt := 'txt';
  fn := dlgWert1.FileName;
  if Pos('.txt', fn) = 0 then
    fn := fn + '.txt';
  AssignFile(F, fn);
  Rewrite(F);
  FWeiterePersonen.First;
  Writeln(F, 'Nr.'#9'Name'#9'geb.am'#9'in'#9'gest.am'#9'in'#9'geh.am'#9'in'#9'den/...');
  Writeln(F, ' ');
  // while not Table16.EOF
  while true do
  begin
    if FWeiterePersonen.EOF then break;
    line := '';
    if FWeiterePersonen.FieldByName('Nummer').Value = 0 then
      line := line + Format('%5s', [''])
    else
      line := line + Format('%5s', [IntToStr(FWeiterePersonen.FieldByName('Nummer').Value)]);
    line := line + #9 + FWeiterePersonen.FieldByName('Name').AsString;
    line := line + #9 + FWeiterePersonen.FieldByName('Gebtag').AsString + '.' +
      FWeiterePersonen.FieldByName('Gebmonat').AsString + '.' + FWeiterePersonen.FieldByName('Gebjahr').AsString;
    line := line + #9 + FWeiterePersonen.FieldByName('Gebort').AsString;
    dat := FWeiterePersonen.FieldByName('Sttag').AsString + '.' +
      FWeiterePersonen.FieldByName('Stmonat').AsString + '.' + FWeiterePersonen.FieldByName('Stjahr').AsString;
    sub_00545A0C(dat, s);
    line := line + #9 + s;
    line := line + #9 + FWeiterePersonen.FieldByName('Stort').AsString;
    line := line + #9 + FWeiterePersonen.FieldByName('Htag').AsString + '.' +
      FWeiterePersonen.FieldByName('Hmonat').AsString + '.' + FWeiterePersonen.FieldByName('Hjahr').AsString;
    line := line + #9 + FWeiterePersonen.FieldByName('Hort').AsString;
    line := line + #9 + FWeiterePersonen.FieldByName('Hname').AsString;
    Writeln(F, line);
    FWeiterePersonen.Next;
  end;
  CloseFile(F);
end;

procedure TForm18.bbtEndeClick(Sender: TObject);
begin
  //00545CF8: Form18.Mode := 2, Form16 schliessen, dann Form18 schliessen.
  { gForm18Zeiger ist hier Form18; gForm16Zeiger^ ist Form16. }
  Form18.Mode := 2;
  DruckvorschauForm.Close;
  Close;
end;

procedure TForm18.btnAllel246schenClick(Sender: TObject);
begin
  //00545D20: alle Suchfelder leeren, Fokus auf ComboBox1 setzen.
  cmbWert1.Text := '';
  cmbWert2.Text := '';
  cmbWert3.Text := '';
  cmbWert4.Text := '';
  cmbWert5.Text := '';
  cmbWert6.Text := '';
  cmbWert7.Text := '';
  cmbWert8.Text := '';
  cmbWert9.Text := '';
  cmbWert10.Text := '';
  cmbWert11.Text := '';
  cmbWert12.Text := '';
  cmbWert13.Text := '';
  cmbWert14.Text := '';
  cmbWert15.Text := '';
  cmbWert16.Text := '';
  cmbWert17.Text := '';
  cmbWert18.Text := '';
  cmbWert19.Text := '';
  cmbWert20.Text := '';
  cmbWert21.Text := '';
  cmbWert22.Text := '';
  cmbWert23.Text := '';
  cmbWert24.Text := '';
  cmbWert25.Text := '';
  cmbWert26.Text := '';
  edtName.Text := '';
  edtVorname.Text := '';
  edtWert3.Text := '';
  edtWert4.Text := '';
  edtWert5.Text := '';
  edtWert6.Text := '';
  edtWert7.Text := '';
  edtWert8.Text := '';
  edtWert9.Text := '';
  edtWert23.Text := '';
  ActiveControl := cmbWert1;
end;

procedure TForm18.btnSpeichernClick(Sender: TObject);
begin
  //00546448: Export-Datei speichern und Hinweis ausgeben.
  speichern;
  ShowMessage('Zum Drucken diese Datei in MS-Excel einlesen.');
end;

procedure TForm18.sbtSuchenClick(Sender: TObject);
var
  s: AnsiString;
begin
  SicherstellenDaten;
  //0054C2BC: Suchkriterien der 9 Gruppen in gSuchKriterien zusammenfassen.
  //Trennzeichen: #167 (Paragraph-Zeichen) zwischen den Gruppen, '%'
  //innerhalb der Gruppen. Die erste Gruppe fuehrt Edit23 mit.
  gSuchKriterien := '';
  s := Trim(cmbWert1.Text);
  if s <> '' then
    gSuchKriterien := Trim(edtWert23.Text) + #$A7 + cmbWert1.Text + '%' +
      cmbWert2.Text + '%' + edtName.Text;
  s := Trim(cmbWert3.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert15.Text + '%' +
      cmbWert3.Text + '%' + cmbWert4.Text + '%' + edtVorname.Text;
  s := Trim(cmbWert5.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert16.Text + '%' +
      cmbWert5.Text + '%' + cmbWert6.Text + '%' + edtWert3.Text;
  s := Trim(cmbWert7.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert17.Text + '%' +
      cmbWert7.Text + '%' + cmbWert8.Text + '%' + edtWert4.Text;
  s := Trim(cmbWert9.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert18.Text + '%' +
      cmbWert9.Text + '%' + cmbWert10.Text + '%' + edtWert5.Text;
  s := Trim(cmbWert11.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert19.Text + '%' +
      cmbWert11.Text + '%' + cmbWert12.Text + '%' + edtWert6.Text;
  s := Trim(cmbWert13.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert20.Text + '%' +
      cmbWert13.Text + '%' + cmbWert14.Text + '%' + edtWert7.Text;
  s := Trim(cmbWert22.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert23.Text + '%' +
      cmbWert22.Text + '%' + cmbWert21.Text + '%' + edtWert8.Text;
  s := Trim(cmbWert25.Text);
  if s <> '' then
    gSuchKriterien := gSuchKriterien + #$A7 + cmbWert24.Text + '%' +
      cmbWert25.Text + '%' + cmbWert26.Text + '%' + edtWert9.Text;
  Form1.mnuDatei.Items[3].Items[5].Visible := True;
  FWeiterePersonen.Open;
  FWeiterePersonen.Close;
  DataModule2.LeereTabelle(FWeiterePersonen);
  FWeiterePersonen.Open;
  suchen;
end;

procedure TForm18.suchen;
{@
  00546490: Globale Suche ueber Form1.StringGrid5 / DataModule2.Table16.
  Zweistufige Exception-Konstrukte des Originals:
  aeusserer Frame gepusht @005464A7 (Handler 0054BC10: jmp @HandleFinally),
  innerer Frame @00546F32 (Handler 0054AE56: jmp @HandleFinally),
  Resume-Knoten des inneren Finally @0054AE5D -> setzt nach 0054AE42 fort.

  Original-Lokale als [ebp-xx] adressiert:
  crit       [ebp-0C]   gesammelter WHERE-SQL-Text
  pname      [ebp-14]   Edit-Text des Zeilenpaars (Partner-Name-Uebernahme)
  pcond      [ebp-1C]   Combo-Text des Zeilenpaars
  frag       [ebp-1204] Fragment-Cache (Copy aus KriteriumMap)
  teil       [ebp-12C0]/[ebp-12D0] je-Zeile-Baustein
  Textzone: esi-Flag gesetzt, wenn ein ItemIndex der Kriterien-ComboBoxen in
  30..44 liegt (Test: cmp 1D/jle, cmp 2D/jge, mov esi,1).
@}
var
  i: Integer;
  j: Integer;        //Zaehler der inneren Count-Loop in C1
  cb: TComboBox;
  suche: TDataSet;     //Ergebnis-DataSet der Suchabfrage
  builder: TFilterBaumBuilder;
  hatFilter: Boolean;
  pname: AnsiString;   //[ebp-14] Partner-Name-Text des Zeilenpaars
  k: string[3];        //[ebp-18] Ehe-Kennung 'o-o'/'oo' (+'K'/'S') in D3
  pcond: AnsiString;   //[ebp-1C] Combo-Text des Zeilenpaars
  letzteNummer: Integer; //[ebx] nummer des zuletzt uebernommenen Datensatzes
  treffer: Integer;      //[esi] Partner-Treffer-Flag (0/1) im Fuell-Block
  spalte: Integer;       //[esi] Spalten-Basis der Ergebniszeile (Chunk E, bleibt 0)
  zeile: Integer;        //[ebx] Ergebnis-Zeilenindex (Chunk E, ab 2)

  procedure VerknuepfungNormalisieren(ACombo: TComboBox;
    ANichtAlsEinzelNot: Boolean);
  begin
    if ACombo.Text = '' then
      ACombo.Text := 'and'
    else if AnsiCompareText(ACombo.Text, 'und') = 0 then
      ACombo.Text := 'and'
    else if AnsiCompareText(ACombo.Text, 'nicht') = 0 then
    begin
      if ANichtAlsEinzelNot and not hatFilter then
        ACombo.Text := 'not'
      else
        ACombo.Text := 'and not';
    end
    else if AnsiCompareText(ACombo.Text, 'oder') = 0 then
      ACombo.Text := 'or';
  end;

  procedure KriteriumZeile(AKriterium, ABedingung: TComboBox;
    AVerknuepfungCombo: TComboBox; const AWert: string;
    ANichtAlsEinzelNot: Boolean);
  var
    Verkn: string;
  begin
    if (AnsiCompareText(AKriterium.Text, 'Partner-Name') = 0) or
       (AKriterium.Text = '') or (ABedingung.Text = '') then
      Exit;
    if AVerknuepfungCombo <> nil then
    begin
      VerknuepfungNormalisieren(AVerknuepfungCombo, ANichtAlsEinzelNot);
      Verkn := AVerknuepfungCombo.Text;
    end
    else
      Verkn := 'and';
    if (AKriterium.ItemIndex < Ord(Low(TFilterFeld))) or
       (AKriterium.ItemIndex > Ord(ffNummer)) then
      Exit;
    builder.Hinzufuegen(
      TFilterKnoten.Blatt(TFilterFeld(AKriterium.ItemIndex),
        FilterOperatorAusText(ABedingung.Text), AWert),
      Verkn);
    hatFilter := True;
  end;

begin
  SicherstellenDaten;
  builder := TFilterBaumBuilder.Create;
  //@005464A7: aeusserer Exception-Frame (Handler 54BC10 -> jmp @HandleFinally)
  try
    //=== C1: ItemIndex-Fixups @0054649D-00546C27 ==================================
    //Pro Kriterien-ComboBox: wenn der Text (eventuell getippt) einem Item exakt
    //entspricht, wird der ItemIndex neu gesetzt (Original loest das je ComboBox
    //mit Count-Loop + Trim-@LStrCmp manuell nach; Ergebnis identisch):
    //ComboBox1, 3, 5, 7, 9, 11, 13, 22, 25.
    for i := 0 to 8 do
    begin
      case i of
        0: cb := cmbWert1;
        1: cb := cmbWert3;
        2: cb := cmbWert5;
        3: cb := cmbWert7;
        4: cb := cmbWert9;
        5: cb := cmbWert11;
        6: cb := cmbWert13;
        7: cb := cmbWert22;
        else
          cb := cmbWert25;
      end;
      if Trim(cb.Text) <> '' then
      begin
        for j := 0 to cb.Items.Count - 1 do
          if Trim(cb.Items[j]) = Trim(cb.Text) then
          begin
            cb.ItemIndex := j;
            Break;
          end;
      end;
    end;
    //=== C2/C3: Filterbaum aus den Kriterien bauen =============================
    Screen.Cursor := crHourGlass;                  //@00546F22
    BeginneProgrammarbeit;
    //@00546F32: innerer Exception-Frame (Handler 54AE56 -> jmp @HandleFinally)
    //Quirk: im Original liegt der SetCursor @00546F22 VOR dem Frame-Hook
    //@00546F32 - der try beginnt daher erst nach der Cursor-Zuweisung.
    try
      btnGedcomschr.Enabled := True;                     //@00546F40
      btnSpeichern.Enabled := True;                     //@00546F50
      hatFilter := False;
      //=== ORT-Kriterium @00546FA8-00547285 =======================================
      if Trim(edtWert23.Text) <> '' then              //@00546FCD
      begin
        builder.StarteMit(
          TFilterKnoten.Oder(
            TFilterKnoten.Oder(
              TFilterKnoten.Oder(
                TFilterKnoten.Oder(
                  TFilterKnoten.Oder(
                    TFilterKnoten.Oder(
                      TFilterKnoten.Oder(
                        TFilterKnoten.Oder(
                          TFilterKnoten.Blatt(ffLebensort, foEnthaelt,
                            edtWert23.Text),
                          TFilterKnoten.Blatt(ffGebort, foBeginntMit,
                            edtWert23.Text)),
                        TFilterKnoten.Blatt(ffTaufort, foBeginntMit,
                          edtWert23.Text)),
                      TFilterKnoten.Blatt(ffStort, foBeginntMit,
                        edtWert23.Text)),
                    TFilterKnoten.Blatt(ffBegort, foBeginntMit,
                      edtWert23.Text)),
                  TFilterKnoten.Blatt(ffBeruf, foBeginntMit,
                    edtWert23.Text)),
                TFilterKnoten.Blatt(ffHort, foBeginntMit,
                  edtWert23.Text)),
              TFilterKnoten.Blatt(ffSaort, foBeginntMit,
                edtWert23.Text)),
            TFilterKnoten.Blatt(ffSchort, foBeginntMit, edtWert23.Text)));
        hatFilter := True;
      end;
      FWeiterePersonen.Open;                    //@00547242
      FWeiterePersonen.Close;                   //@00547254
      DataModule2.LeereTabelle(FWeiterePersonen);              //@00547266
      FWeiterePersonen.Open;                    //@00547278

      //=== BLOCK B: die neun Kriterien-Zeilen @0054728A-005498EB =================
      //Die Suche baut nur den Filterbaum; das Datenmodul erzeugt daraus
      //den WHERE-Text und die Query. Die Feldliste kommt vom Datenmodul.
      KriteriumZeile(cmbWert1, cmbWert2, nil, edtName.Text, False);
      KriteriumZeile(cmbWert3, cmbWert4, cmbWert15, edtVorname.Text, True);
      KriteriumZeile(cmbWert5, cmbWert6, cmbWert16, edtWert3.Text, False);
      KriteriumZeile(cmbWert7, cmbWert8, cmbWert17, edtWert4.Text, False);
      KriteriumZeile(cmbWert9, cmbWert10, cmbWert18, edtWert5.Text, False);
      KriteriumZeile(cmbWert11, cmbWert12, cmbWert19, edtWert6.Text, False);
      KriteriumZeile(cmbWert13, cmbWert14, cmbWert20, edtWert7.Text, False);
      KriteriumZeile(cmbWert22, cmbWert21, cmbWert23, edtWert8.Text, False);
      KriteriumZeile(cmbWert25, cmbWert26, cmbWert24, edtWert9.Text, False);

      //=== CHUNK C: Tabellen oeffnen / Partner-Name-Scan / Zeitfilter ==========
      //@00549A53-549A56: Tabellen und Query oeffnen, Indizes zuruecksetzen.
      FEhen2.Open;                    //@00549A53-549A60 (T10, +0A4)
      DataModule2.Sortiere(FEhen2, soStandard);         //@00549A65-549A74 (xor edx)
      suche := DataModule2.OeffneGlobaleSuche(builder.Baum); //@00549A79-549A82
      FPersonen6.Open;                     //@00549A87-549A94 (T9, +9C)
      DataModule2.Sortiere(FPersonen6, soStandard);          //@00549A99-549AA8 (xor edx)
      FEhen3.Open;                    //@00549AAD-549ABA (T15, +E8)
      DataModule2.Sortiere(FEhen3, soNummer);      //@00549ABF-549AD1 (rodata 54C1D0)
      letzteNummer := 0;                           //@00549AD6 (xor ebx,ebx)
      pname := '';                                 //@00549AD8-549ADB (@LStrClr)
      pcond := '';                                 //@00549AE0-549AE3 (@LStrClr)

      //@00549AE8-00549E04: Partner-Name-Scan ueber alle neun Zeilenpaare.
      //Je Paar: Trim(Kriterien-Combo)='Partner-Name' (@LStrCmp ->
      //AnsiCompareText) -> pname := Edit.Text, pcond := Konditions-Combo.Text.
      //Ueberschreibt ohne else – bei mehreren Treffern gewinnt die letzte Zeile.
      if AnsiCompareText(Trim(cmbWert1.Text), 'Partner-Name') = 0 then //@00549AE8-549B1D
      begin
        pname := edtName.Text;                       //@00549B1F-549B2B (+340)
        pcond := cmbWert2.Text;                   //@00549B30-549B3C (+33C)
      end;
      if AnsiCompareText(Trim(cmbWert3.Text), 'Partner-Name') = 0 then //@00549B41-549B76
      begin
        pname := edtVorname.Text;                       //@00549B78-549B84 (+34C)
        pcond := cmbWert4.Text;                   //@00549B89-549B95 (+348)
      end;
      if AnsiCompareText(Trim(cmbWert5.Text), 'Partner-Name') = 0 then //@00549B9A-549BCF
      begin
        pname := edtWert3.Text;                       //@00549BD1-549BDD (+358)
        pcond := cmbWert6.Text;                   //@00549BE2-549BEE (+354)
      end;
      if AnsiCompareText(Trim(cmbWert7.Text), 'Partner-Name') = 0 then //@00549BF3-549C28
      begin
        pname := edtWert4.Text;                       //@00549C2A-549C36 (+364)
        pcond := cmbWert8.Text;                   //@00549C3B-549C47 (+360)
      end;
      if AnsiCompareText(Trim(cmbWert9.Text), 'Partner-Name') = 0 then //@00549C4C-549C81
      begin
        pname := edtWert5.Text;                       //@00549C83-549C8F (+370)
        pcond := cmbWert10.Text;                  //@00549C94-549CA0 (+36C)
      end;
      if AnsiCompareText(Trim(cmbWert11.Text), 'Partner-Name') = 0 then //@00549CA5-549CDA
      begin
        pname := edtWert6.Text;                       //@00549CDC-549CE8 (+37C)
        pcond := cmbWert12.Text;                  //@00549CED-549CF9 (+378)
      end;
      if AnsiCompareText(Trim(cmbWert13.Text), 'Partner-Name') = 0 then //@00549CFE-549D33
      begin
        pname := edtWert7.Text;                       //@00549D35-549D41 (+388)
        pcond := cmbWert14.Text;                  //@00549D46-549D52 (+384)
      end;
      if AnsiCompareText(Trim(cmbWert22.Text), 'Partner-Name') = 0 then //@00549D57-549D8C
      begin
        pname := edtWert8.Text;                       //@00549D8E-549D9A (+3A4)
        pcond := cmbWert21.Text;                  //@00549D9F-549DAB (+3A8)
      end;
      if AnsiCompareText(Trim(cmbWert25.Text), 'Partner-Name') = 0 then //@00549DB0-549DE5
      begin
        pname := edtWert9.Text;                       //@00549DE7-549DF3 (+3C0)
        pcond := cmbWert26.Text;                  //@00549DF8-549E04 (+3BC)
      end;

      //@00549E09-549E29: Quirk – Query1.First nur, wenn eine Partner-Kondition
      //uebernommen wurde (Trim(pcond)<>'' ; jbe -> 549E2E), sonst bleibt der
      //Zeiger auf dem zuletzt geoeffneten Stand.
      if Trim(pcond) <> '' then                    //@00549E09-549E1E
        suche.First;                                 //@00549E20-549E29

      //@00549E2E-549ECF: optionaler Zeitfilter auf der Personentabelle (T9).
      if gJahresFilter > 1 then                    //@00549E2E-549E36 (jle -> 54AE24)
      begin
        FPersonen6.Filter := jahrFilterText(gJahresFilter); //@00549E3C-549E81
        FPersonen6.Filtered := True;        //@00549E86-549EB2 (vtbl+198/+190)
        Form1.BearbeitenFrame.dbtNummer.Color := $FFFF;               //@00549EB8-549ECA (clYellow)
      end;
      //@00549ECF: jmp 54AE24 -> Schleifenkopf der Fuell-Schleife (Chunk D1).

      //=== CHUNK D1: Fuell-Schleife – Kopf, FindKey, Partner-Filter ============
      //@0054AE24-54AE34: Schleifenkopf (edi := Query1, FEOF-Test).
      //@00549ED4: Einstieg in den Koerper; 0054AE04 ist das Continue-Ziel
      //(Query1.Next am Ende des Koerpers).
      while not suche.EOF do                                     //@0054AE24-54AE34
      begin
        treffer := 0;                                          //@00549ED4 (xor esi,esi)
        //@00549ED6-549F09: Personentabelle auf den Query-Datensatz stellen
        //(Rueckgabewert wird verworfen – Quirk).
        DataModule2.Suche(FPersonen6, [suche.FieldByName('nummer').AsInteger]);

        //@00549F0E-54A068: Partner-Filter. Nur wenn pname gesetzt, wird der
        //Ehepartner ueber T15.Nummer -> T15.Epnum -> T9 gesucht; pcond '='
        //vergleicht uppercaset, pcond 'in' testet mit Pos (case-sensitiv).
        if Trim(pname) <> '' then                              //@00549F0E-549F23 (jbe)
        begin
          if DataModule2.Suche(FEhen3,                       //@00549F29-549F6A (je)
            [suche.FieldByName('nummer').AsInteger]) then
            if DataModule2.Suche(FPersonen6,                      //@00549F70-549FB5 (je)
              [FEhen3.FieldByName('Epnum').AsInteger]) then
            begin
              if AnsiCompareText(pcond, '=') = 0 then          //@00549FBB-549FC8 (@LStrCmp)
                if UpperCase(FPersonen6.FieldByName('Name').AsString) =
                  UpperCase(pname) then                        //@00549FCA-54A01E (@LStrCmp)
                  treffer := 1;                                //@0054A020
              if AnsiCompareText(pcond, 'in') = 0 then         //@0054A025-54A032 (@LStrCmp)
                if Pos(pname, FPersonen6.FieldByName('Name').AsString) > 0 then //@0054A034-54A066 (@LStrPos)
                  treffer := 1;                                //@0054A068
            end;
        end;

        //@0054A06D-54A0A7: T9 erneut auf die Person zuruecksetzen (Rueckgabe
        //wird wieder verworfen - Quirk); ab hier folgt die Anhaeng-Entscheidung.
        DataModule2.Suche(FPersonen6, [suche.FieldByName('nummer').AsInteger]);

        //@0054A0AC-54A0E4: Anhaengen nur, wenn kein Partner-Name gesetzt wurde
        //oder der Partner-Test treffer=1 gesetzt hat. Quirk: Trim(pname) wird
        //doppelt ausgewertet (der zweite Test @0054A0C3 ist unerreichbar, wenn
        //der erste durchlaeuft); das Original prueft hier mit dec esi/jne und
        //veraendert treffer dabei (irrelevant, es wird neu initialisiert).
        if (Trim(pname) = '') or ((Trim(pname) <> '') and (treffer = 1)) then
        begin
          FWeiterePersonen.Append;                         //@0054A0E5-54A0F2
          //@0054A0F7-54A111: Quirk - der Dedup-Test steht erst NACH dem Append,
          //eine doppelte nummer erzeugt damit eine leere Ergebniszeile.
          if suche.FieldByName('nummer').AsInteger <> letzteNummer then
          begin
            FWeiterePersonen.FieldByName('Nummer').AsInteger :=
              FPersonen6.FieldByName('Nummer').AsInteger;             //@0054A117-54A13A
            FWeiterePersonen.FieldByName('Geschlecht').AsString :=
              FPersonen6.FieldByName('Geschlecht').AsString;          //@0054A140-54A16D
            FWeiterePersonen.FieldByName('Name').AsString :=
              FPersonen6.FieldByName('Name').AsString + ' ' +
              FPersonen6.FieldByName('Vornamen').AsString;            //@0054A173-54A1D9 (@LStrCatN 3)
            letzteNummer := suche.FieldByName('nummer').AsInteger; //@0054A1DF-54A1F7 (ebx)

            //@0054A1F9-54A725: Datumsfelder mit Marker-Zeichen nach Table16
            //uebernehmen. Geburt ('*'), sonst Taufe ('~') in die Geb-Felder;
            //Tod ('+'), sonst Beerdigung ('#') in die St-Felder. jeweils nur,
            //wenn Jahr oder Ort des jeweiligen Abschnitts gefuellt ist.
            if (Trim(FPersonen6.FieldByName('Gebjahr').AsString) <> '') or
              (Trim(FPersonen6.FieldByName('Gebort').AsString) <> '') then
            begin
              FWeiterePersonen.FieldByName('Gebtag').AsString :=
                '*' + FPersonen6.FieldByName('Gebtag').AsString;      //@0054A261-54A2A4 (@LStrCat3)
              FWeiterePersonen.FieldByName('Gebmonat').AsString :=
                FPersonen6.FieldByName('Gebmonat').AsString;          //@0054A2AA-54A2D7
              FWeiterePersonen.FieldByName('Gebjahr').AsString :=
                FPersonen6.FieldByName('Gebjahr').AsString;           //@0054A2DD-54A30A
              FWeiterePersonen.FieldByName('Gebort').AsString :=
                FPersonen6.FieldByName('Gebort').AsString;            //@0054A310-54A33D
            end
            else if (Trim(FPersonen6.FieldByName('Taufjahr').AsString) <> '') or
              (Trim(FPersonen6.FieldByName('Taufort').AsString) <> '') then
            begin
              FWeiterePersonen.FieldByName('Gebtag').AsString :=
                '~' + FPersonen6.FieldByName('Tauftag').AsString;     //@0054A3B0-54A3F3 (@LStrCat3)
              FWeiterePersonen.FieldByName('Gebmonat').AsString :=
                FPersonen6.FieldByName('Taufmonat').AsString;         //@0054A3F9-54A426
              FWeiterePersonen.FieldByName('Gebjahr').AsString :=
                FPersonen6.FieldByName('Taufjahr').AsString;          //@0054A42C-54A459
              FWeiterePersonen.FieldByName('Gebort').AsString :=
                FPersonen6.FieldByName('Taufort').AsString;           //@0054A45F-54A48C
            end;

            if (Trim(FPersonen6.FieldByName('Stjahr').AsString) <> '') or
              (Trim(FPersonen6.FieldByName('Stort').AsString) <> '') then
            begin
              FWeiterePersonen.FieldByName('Sttag').AsString :=
                '+' + FPersonen6.FieldByName('Sttag').AsString;       //@0054A4FA-54A53D (@LStrCat3)
              FWeiterePersonen.FieldByName('Stmonat').AsString :=
                FPersonen6.FieldByName('Stmonat').AsString;           //@0054A543-54A570
              FWeiterePersonen.FieldByName('Stjahr').AsString :=
                FPersonen6.FieldByName('Stjahr').AsString;            //@0054A576-54A5A3
              FWeiterePersonen.FieldByName('Stort').AsString :=
                FPersonen6.FieldByName('Stort').AsString;             //@0054A5A9-54A5D6
            end
            else if (Trim(FPersonen6.FieldByName('Begjahr').AsString) <> '') or
              (Trim(FPersonen6.FieldByName('Begort').AsString) <> '') then
            begin
              FWeiterePersonen.FieldByName('Sttag').AsString :=
                '#' + FPersonen6.FieldByName('Begtag').AsString;      //@0054A649-54A68C (@LStrCat3)
              FWeiterePersonen.FieldByName('Stmonat').AsString :=
                FPersonen6.FieldByName('Begmonat').AsString;          //@0054A692-54A6BF
              FWeiterePersonen.FieldByName('Stjahr').AsString :=
                FPersonen6.FieldByName('Begjahr').AsString;           //@0054A6C5-54A6F2
              FWeiterePersonen.FieldByName('Stort').AsString :=
                FPersonen6.FieldByName('Begort').AsString;            //@0054A6F8-54A725
            end;
            //@0054A72B-54AE04: CHUNK D3 - Ehepartner-Fuell-Block (T15 -> T16).
            //Der Block liegt vollstaendig im Dedup-Zweig: ein gleiches nummer
            //(je 54A111) ueberspringt auch ihn, ein FindKey-Fehler ebenfalls
            //(je 54AE04 -> Query1.Next).
            treffer := 0;                                   //@0054A72B (xor esi,esi)
            if DataModule2.Suche(FEhen3,                  //@0054A72D-54A76E (je 54AE04)
              [suche.FieldByName('nummer').AsInteger]) then
              //@0054A774 -> 54ADD0: die Schleifenbedingung wird zuerst geprueft
              while suche.FieldByName('nummer').AsInteger =
                FEhen3.FieldByName('Nummer').AsInteger do      //@0054ADD0-54ADFE (je 54A779)
              begin
                //@0054A779-54A78D: leere Epnum -> sofort zum Join (jle 54AD81)
                if FEhen3.FieldByName('Epnum').AsInteger > 0 then
                begin
                  //@0054A793-54A7B0: die erste T15-Zeile fuellt die von D2
                  //angehaengte Ergebniszeile, jede weitere haengt eine neue an.
                  if treffer > 0 then
                    FWeiterePersonen.Append              //@0054A797-54A7A4
                  else
                    treffer := 1;                           //@0054A7AB (mov esi,1)
                  k := 'o-o';                               //@0054A7B0 (6F2D6F03)
                  if Pos('Ehes', FEhen3.FieldByName('Verbind').AsString) > 0 then
                    k := 'oo';                              //@0054A7B7-54A7EF (@LStrPos)
                  //@0054A7F0-54A852: Trau-Daten (Hort oder Hjahr gefuellt)
                  if (Trim(FEhen3.FieldByName('Hort').AsString) <> '') or
                    (Trim(FEhen3.FieldByName('Hjahr').AsString) <> '') then
                  begin
                    k := k + 'K';                           //@0054A858-54A862 (@PStrNCat cl=3)
                    FWeiterePersonen.FieldByName('Htag').AsString :=
                      k + ' ' + FEhen3.FieldByName('Htag').AsString; //@0054A867-54A8D8
                    FWeiterePersonen.FieldByName('Hmonat').AsString :=
                      FEhen3.FieldByName('Hmonat').AsString;   //@0054A8DE-54A90B
                    FWeiterePersonen.FieldByName('Hjahr').AsString :=
                      FEhen3.FieldByName('Hjahr').AsString;    //@0054A911-54A93E
                    FWeiterePersonen.FieldByName('Hort').AsString :=
                      FEhen3.FieldByName('Hort').AsString;     //@0054A944-54A971
                    //@0054A977-54A9AB: Quirk - das FindKey-Ergebnis wird hier
                    //verworfen (im Else-Zweig dagegen wird es getestet).
                    DataModule2.Suche(FPersonen6, 
                      [FEhen3.FieldByName('Epnum').AsInteger]);
                    FWeiterePersonen.FieldByName('Hname').AsString :=
                      FPersonen6.FieldByName('Name').AsString + ' ' +
                      FPersonen6.FieldByName('Vornamen').AsString;  //@0054A9B0-54AA16 (@LStrCatN 3)
                  end
                  //@0054AA21-54AA83: Sauf-/Tauf-Daten (Saort oder Sajahr gefuellt)
                  else if (Trim(FEhen3.FieldByName('Saort').AsString) <> '') or
                    (Trim(FEhen3.FieldByName('Sajahr').AsString) <> '') then
                  begin
                    k := k + 'S';                           //@0054AA89-54AA93 (@PStrNCat cl=3)
                    //@0054AA98-54AB09: Quirk - Satag wandert in das Htag-Feld
                    FWeiterePersonen.FieldByName('Htag').AsString :=
                      k + ' ' + FEhen3.FieldByName('Satag').AsString;
                    FWeiterePersonen.FieldByName('Hmonat').AsString :=
                      FEhen3.FieldByName('Samonat').AsString;  //@0054AB0F-54AB3C
                    FWeiterePersonen.FieldByName('Hjahr').AsString :=
                      FEhen3.FieldByName('Sajahr').AsString;   //@0054AB42-54AB6F
                    FWeiterePersonen.FieldByName('Hort').AsString :=
                      FEhen3.FieldByName('Saort').AsString;    //@0054AB75-54ABA2
                    //@0054ABA8-54ABDC: Quirk - Ergebnis wird verworfen
                    DataModule2.Suche(FPersonen6, 
                      [FEhen3.FieldByName('Epnum').AsInteger]);
                    FWeiterePersonen.FieldByName('Hname').AsString :=
                      FPersonen6.FieldByName('Name').AsString + ' ' +
                      FPersonen6.FieldByName('Vornamen').AsString;  //@0054ABE1-54AC47 (@LStrCatN 3)
                  end
                  else
                  begin
                    //@0054AC52-54AC8D: ohne Treffer wird nichts gefuellt
                    if DataModule2.Suche(FPersonen6, 
                      [FEhen3.FieldByName('Epnum').AsInteger]) then
                      //@0054AC93-54ACF5: Vornamen oder Name muessen gefuellt sein
                      if (Trim(FPersonen6.FieldByName('Vornamen').AsString) <> '') or
                        (Trim(FPersonen6.FieldByName('Name').AsString) <> '') then
                      begin
                        FWeiterePersonen.FieldByName('Htag').AsString := 'oo'; //@0054ACFB-54AD0F (54C288)
                        FWeiterePersonen.FieldByName('Hname').AsString :=
                          FPersonen6.FieldByName('Name').AsString + ' ' +
                          FPersonen6.FieldByName('Vornamen').AsString;    //@0054AD15-54AD7B (@LStrCatN 3)
                      end;
                  end;
                end;
                //@0054AD81-54ADB5: Join - Zeile schliessen, T15 weiterzaehlen.
                FWeiterePersonen.Post;                   //@0054AD81-54AD90 (vtbl+248)
                FWeiterePersonen.Edit;                   //@0054AD96-54ADA3
                FEhen3.Next;                   //@0054ADA8-54ADB5
                if FEhen3.EOF then             //@0054ADBA-54ADCE (jne 54AE04)
                  Break;
              end;
          end;                                              //@0054A111: Dedup-Zweig
        end;                                                //@0054A0AC: Anhaeng-Zweig
        suche.Next;                                           //@0054AE04
      end;                                                  //@0054AE24: Fuell-Schleife
    finally                                                 //@0054AE3A: Frame2 abbauen
      //@0054AE3A-54AE3F: Frame-Abbau (xor eax,eax / pop edx / pop ecx / pop
      //ecx / mov fs:[eax],edx). @0054AE42-54AE55: Finally-Koerper mit
      //push 54AE5D als Resume-Adresse; ab @0054AE5D laeuft der Ablauf nach
      //dem finally weiter.
      DataModule2.SchliesseGlobaleSuche;
      Screen.Cursor := crDefault;                           //@0054AE47-54AE50 (xor edx,edx)
      BeendeProgrammarbeit;
    end;                                                    //@0054AE55 (ret) -> 54AE5D

    //=== CHUNK E: Trefferliste nach Form1.StringGrid5 uebernehmen ============
    //@0054AE5D-54B4F1: Auswertung von DataModule2.Table16 (Suchergebnis).
    //@0054AE5D-54AE80: Post nur im dsEdit/dsInsert - die Folge add dl,FE /
    //sub dl,2 / jae testet modular (State-2) < 2, also genau Zustand 2..3.
    if FWeiterePersonen.State in [dsEdit, dsInsert] then  //@0054AE5D-54AE76
      FWeiterePersonen.Post;                             //@0054AE78-54AE80 (vtbl+248)
    FWeiterePersonen.First;                              //@0054AE86-54AE93
    if FWeiterePersonen.RecordCount > 0 then             //@0054AE98-54AEAF (vtbl+14C, jle 54B4AD)
    begin
      Form1.BearbeitenFrame.VerwerfeListenSprungdaten;
      //@0054AEB5-54AF59: alte Inhalte leeren. Quirk: die Schleife laeuft
      //einschliesslich RowCount - der Bound wird einmalig aus [grid+24C]
      //(FRowCount) gelesen, der Zaehler esi laeuft von 0 aufwaerts, waehrend
      //ebx mit Bound+1 runterzaehlt; es wird also eine Zeile mehr geleert,
      //als RowCount angibt.
      for i := 0 to Form1.BearbeitenFrame.grdListe.RowCount do
      begin
        Form1.BearbeitenFrame.grdListe.Cells[0, i] := '';                 //@0054AED3-54AEE6
        Form1.BearbeitenFrame.grdListe.Cells[1, i] := '';                 //@0054AEEB-54AF01
        Form1.BearbeitenFrame.grdListe.Cells[2, i] := '';                 //@0054AF06-54AF1C
        Form1.BearbeitenFrame.grdListe.Cells[3, i] := '';                 //@0054AF21-54AF37
        Form1.BearbeitenFrame.grdListe.Cells[4, i] := '';                 //@0054AF3C-54AF52
      end;                                                   //@0054AF57-54AF59 (inc esi / dec ebx)
      //@0054AF5F-54AF94: Kopfzeile anlegen - Spaltenbasis 0, ab Zeile 2.
      spalte := 0;                                           //@0054AF5F (xor esi,esi)
      zeile := 2;                                            //@0054AF61 (mov ebx,2)
      Form1.BearbeitenFrame.grdListe.RowCount := zeile + 1;               //@0054AF66-54AF76 (lea edx,[ebx+1])
      Form1.BearbeitenFrame.grdListe.Cells[1, 0] := 'Globale Suche';      //@0054AF7B-54AF94
      //@0054AF99-54B057: Ortsangabe ueberschreibt die Titelzelle.
      //Getrimmt wird nur fuer die Bedingung, geschrieben wird der ungetrimmte
      //Edit-Text (fuer jede der beiden Zuweisungen frisch konkatiniert).
      if Trim(edtWert23.Text) <> '' then                        //@0054AF99-54AFC5 (jbe 54B43D)
      begin
        Form1.BearbeitenFrame.grdListe.Cells[1, 0] := 'Ort = ' + edtWert23.Text; //@0054AFCB-54B010 (@LStrCat3)
      end;
      //@0054B43D-54B451: Schleifenkopf (FEOF-Test, springt je 54B05C in den
      //Koerper; der Rueckweg testet unter 54B427 ein zweites Mal).
      while not FWeiterePersonen.EOF do
      begin
        //@0054B05C-54B070: Datensaetze ohne Nummer werden uebersprungen
        //(AsInteger <= 0 -> jle 54B415 = Next, ohne Zeilenzuschlag).
        if FWeiterePersonen.FieldByName('Nummer').AsInteger > 0 then      //@0054B05C-54B070 (vtbl+58)
        begin
          Form1.BearbeitenFrame.grdListe.Cells[spalte, zeile] :=
            IntToStr(FWeiterePersonen.FieldByName('Nummer').AsInteger);   //@0054B076-54B0AB
          Form1.BearbeitenFrame.SetzeListenSprungnummer(zeile,
            FWeiterePersonen.FieldByName('Nummer').AsInteger);
          Form1.BearbeitenFrame.grdListe.Cells[spalte + 1, zeile] :=
            FWeiterePersonen.FieldByName('Name').AsString;                //@0054B0B0-54B0E1 (vtbl+60)
          //@0054B0E6-54B209: Geburtsjahr mit Kennbuchstabe aus Gebtag.
          if Trim(FWeiterePersonen.FieldByName('Gebjahr').AsString) <> '' then //@0054B0E6-54B116
          begin
            if Pos('*', FWeiterePersonen.FieldByName('Gebtag').AsString) > 0 then //@0054B11C-54B146
              Form1.BearbeitenFrame.grdListe.Cells[spalte + 2, zeile] :=
                '* ' + FWeiterePersonen.FieldByName('Gebjahr').AsString   //@0054B148-54B18F
            else if Pos('~', FWeiterePersonen.FieldByName('Gebtag').AsString) > 0 then //@0054B196-54B1C0
              Form1.BearbeitenFrame.grdListe.Cells[spalte + 2, zeile] :=
                '~ ' + FWeiterePersonen.FieldByName('Gebjahr').AsString;  //@0054B1C2-54B209
          end;
          //@0054B20E-54B3FA: Heirats- bzw. Sterbejahr in Spalte 3.
          if Trim(FWeiterePersonen.FieldByName('Hjahr').AsString) <> '' then //@0054B20E-54B23E
            Form1.BearbeitenFrame.grdListe.Cells[spalte + 3, zeile] :=
              Trim(Copy(FWeiterePersonen.FieldByName('Htag').AsString, 1, 3)) +
              FWeiterePersonen.FieldByName('Hjahr').AsString              //@0054B244-54B2CD (@LStrCopy / @LStrCat)
          else if Trim(FWeiterePersonen.FieldByName('Stjahr').AsString) <> '' then //@0054B2D7-54B307
          begin
            if Pos('+', FWeiterePersonen.FieldByName('Sttag').AsString) > 0 then //@0054B30D-54B337
              Form1.BearbeitenFrame.grdListe.Cells[spalte + 3, zeile] :=
                '+ ' + FWeiterePersonen.FieldByName('Stjahr').AsString    //@0054B339-54B380
            else if Pos('#', FWeiterePersonen.FieldByName('Sttag').AsString) > 0 then //@0054B387-54B3B1
              Form1.BearbeitenFrame.grdListe.Cells[spalte + 3, zeile] :=
                '# ' + FWeiterePersonen.FieldByName('Stjahr').AsString;   //@0054B3B3-54B3FA
          end;
          //@0054B3FF-54B410: Zeilenzuschlag nur fuer uebernommene Datensaetze,
          //RowCount der Ergebnisliste mitfuehren.
          Inc(zeile);                                        //@0054B3FF (inc ebx)
          Form1.BearbeitenFrame.grdListe.RowCount := zeile + 1;           //@0054B400-54B410 (lea edx,[ebx+1])
        end;
        FWeiterePersonen.Next;                            //@0054B415-54B422
      end;                                                   //@0054B427/54B43D (FEOF-Tests)
      //@0054B457-54B4A8: Ergebnisliste sichtbar schalten, Menuepunkt
      //einblenden, HelpContext 22 setzen (Disasm fuehrt das als $16).
      Form1.BearbeitenFrame.grdListe.Visible := True;                     //@0054B457-54B466 (vtbl+34 SetVisible)
      Form1.mnuDatei.Items[3].Items[5].Visible := True;     //@0054B46B-54B491 (GetItem 3 / GetItem 5)
      Form1.BearbeitenFrame.grdListe.HelpContext := 22;                   //@0054B496-54B4A8 (mov edx,$16)
    end;                                                     //@0054B4AD: Join (jle von 54AEAF)
    //@0054B4AD-54B4F1: Aufraeumen - Filter/Indizes zuruecksetzen, Flag loeschen.
    FPersonen6.Filtered := False;                    //@0054B4AD-54B4BE (vtbl+190)
    DataModule2.Sortiere(FPersonen6, soStandard);                      //@0054B4C4-54B4D3 (SetIndexName)
    DataModule2.Sortiere(FEhen3, soStandard);                     //@0054B4D8-54B4E7
    gStrTextWert18 := '';                                     //@0054B4EC-54B4F1 (@LStrClr)
  finally
    //@0054B4F6-54B4FB: aeusserer Frame abbauen (xor eax,eax / pop edx / pop
    //ecx / pop ecx / mov fs:[eax],edx), Resume-Adresse push 54BC1A.
    //Der Finally-Koerper des Originals enthaelt ausschliesslich die
    //compilergenerierte Raeumung der verwalteten Lokalen
    //@0054B503-54BC0F (@LStrArrayClr / @LStrClr); der Exception-Pfad laeuft
    //@0054BC10 -> @HandleFinally -> jmp 0054B503 ueber denselben Block.
    //@0054BC1A: Epilog (pop edi / pop esi / pop ebx / mov esp,ebp / pop ebp).
    builder.Free;
  end;
end;

procedure TForm18.FuelleKriterienfelder;
var
  I, J: Integer;
  Combo: TComboBox;
begin
  if FFelderGefuellt then
    Exit;
  for I := 0 to 8 do
  begin
    case I of
      0: Combo := cmbWert1;
      1: Combo := cmbWert3;
      2: Combo := cmbWert5;
      3: Combo := cmbWert7;
      4: Combo := cmbWert9;
      5: Combo := cmbWert11;
      6: Combo := cmbWert13;
      7: Combo := cmbWert22;
    else
      Combo := cmbWert25;
    end;
    Combo.Items.BeginUpdate;
    try
      Combo.Items.Clear;
      for J := Ord(Low(TFilterFeld)) to Ord(High(TFilterFeld)) do
        Combo.Items.Add(DataModule2.FilterFeldInfo(TFilterFeld(J)).Anzeige);
    finally
      Combo.Items.EndUpdate;
    end;
  end;
  FFelderGefuellt := True;
end;

procedure TForm18.FormShow(Sender: TObject);
begin
  //0054C998: Startknopf deaktivieren, Export-Knopf deaktivieren, Fokus auf ComboBox1.
  FuelleKriterienfelder;
  btnGedcomschr.Enabled := False;
  btnSpeichern.Enabled := False;
  ActiveControl := cmbWert1;
end;

procedure TForm18.btnGedcomschrClick(Sender: TObject);
var
  i: Integer;
begin
  SicherstellenDaten;
  //0054C9C4: Treffer der Suche nach DataModule2.Table24 uebernehmen und
  //das Ergebnisfenster Form26 oeffnen.
  gStrTextWert18 := 'over';
  i := FWeiterePersonen.RecordCount;
  if i > 0 then
  begin
    FVorfahren.Open;
    FVorfahren.Close;
    DataModule2.LeereTabelle(FVorfahren);
    FVorfahren.Open;
    FWeiterePersonen.First;
    while not FWeiterePersonen.EOF do
    begin
      if FWeiterePersonen.FieldByName('Nummer').AsInteger > 0 then
      begin
        FVorfahren.Append;
        FVorfahren.FieldByName('Pp').AsInteger := i;
        FVorfahren.FieldByName('Nummer').AsInteger := FWeiterePersonen.FieldByName('Nummer').AsInteger;
        FVorfahren.FieldByName('Lfdn').AsInteger := i;
        FVorfahren.Post;
        Inc(i);
      end;
      FWeiterePersonen.Next;
    end;
    Form26.los;
  end;
end;

procedure TForm18.FormActivate(Sender: TObject);
var
  s: AnsiString;

  function BisSep(ASep: AnsiChar): AnsiString;
  var
    p: Integer;
  begin
    p := Pos(ASep, s);
    if p = 0 then
    begin
      Result := Trim(s);
    end
    else
    begin
      Result := Trim(Copy(s, 1, p - 1));
      s := Copy(s, p + 1, Length(s));
    end;
  end;

begin
  //0054CB08: Suchkriterien aus gSuchKriterien auf die Felder verteilen
  //(Gruppen 1-3; Trennung wie in SpeedButton1Click).
  edtWert23.Text := gStrWert18;
  if gSuchKriterien <> '' then
  begin
    s := gSuchKriterien;
    edtWert23.Text := BisSep(#$A7);
    cmbWert1.Text := BisSep('%');
    cmbWert2.Text := BisSep('%');
    edtName.Text := BisSep(#$A7);
    cmbWert15.Text := BisSep('%');
    cmbWert3.Text := BisSep('%');
    cmbWert4.Text := BisSep('%');
    edtVorname.Text := BisSep(#$A7);
    cmbWert16.Text := BisSep('%');
    cmbWert5.Text := BisSep('%');
    cmbWert6.Text := BisSep('%');
    edtWert3.Text := BisSep(#$A7);
  end;
end;

procedure TForm18.sbtWert2Click(Sender: TObject);
begin
  //0054D094: Gruppe 1 (Name/Vornamen) loeschen.
  cmbWert1.Text := '';
  cmbWert2.Text := '';
  edtName.Text := '';
end;

end.

