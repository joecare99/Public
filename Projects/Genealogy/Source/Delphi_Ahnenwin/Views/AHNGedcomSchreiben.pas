unit AHNGedcomSchreiben;

{-------------------------------------------------------------------------------
  AHNGedcomSchreiben (formerly Unit26) - TForm26, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit26.pas and the original resource
  Source\Projects_AhnenWin\Form26.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, Buttons, Forms, Controls, Grids, DB, Graphics;

type
  TForm26 = class(TForm)
  published
    grpUmfang: TGroupBox; //2F0
    radVorfahren: TRadioButton; //2F4
    radNachfahren: TRadioButton; //2F8
    radAllePersonen: TRadioButton; //2FC
    sbtNichtsDergleichen: TSpeedButton; //300
    procedure radNachfahrenClick(Sender: TObject); //00550450
    procedure nach_erm; //0054FC40
    procedure FormActivate(Sender: TObject); //00550540
    procedure radVorfahrenClick(Sender: TObject); //0054FA08
    procedure radAllePersonenClick(Sender: TObject); //0054F9C8
    procedure los; //0054F8B4
    procedure sbtNichtsDergleichenClick(Sender: TObject); //0054F9FC
  public
    Mode: Integer; //24C
  end;

var
  Form26: TForm26;

implementation

uses
  AHNGlobals, AHNHelpers, AHNHauptfenster, AHNDatenmodul, AHNGedcomParameter, Dialogs;

{$R ..\Forms\GedcomSchreiben.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm26.radNachfahrenClick(Sender: TObject);
var
  text1: AnsiString;
begin
  //00550450: "Nachfahren-Datenbank (Gedcom)" anstossen.
  gStrTextWert26 := 'nachged';
  text1 := Trim(Form1.BearbeitenFrame.grdKinder.Cells[0, 1]);
  if text1 = '' then
  begin
    ShowMessage('Keine Nachfahren gefunden.');
    Form26.Close;
  end
  else
  begin
    nach_erm;
    if gIntWert262 = 0 then
      los
    else
      Form26.Close;
  end;
end;

procedure TForm26.nach_erm;
var
  nummer, schluessel, generation, zaehler, stufennr, i, anzahl, laufNummer: Integer;
  frontierListe, naechsteListe, erledigteListe, text1, text2: AnsiString;
  eingabeText: string;

  function Code(AValue: Integer): AnsiString;
  var
    text1: AnsiString;
  begin
    //0054F810: Zahl auf 6 Stellen mit fuehrenden Nullen (Code).
    text1 := '000000' + IntToStr(AValue);
    Result := Copy(text1, Length(text1) - 5, 6);
  end;

begin
  //0054FC40: Nachfahren-Ausgabe in Gedcom via Table24 sammeln.
  nummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.IndexName := '';
  eingabeText := '1';
  gIntWert262 := 0;
  if not InputQuery('Nachfahren - Gedcom', 'Wieviele Generationen ? ', eingabeText) then
  begin
    gIntWert262 := 1;
    Exit;
  end;
  if Trim(eingabeText) = '' then
  begin
    gIntWert262 := 1;
    Exit;
  end;
  if gJahresFilter > 1 then
  begin
    text1 := jahrFilterText(gJahresFilter);
    DataModule2.tblPersonen.Filter := text1;
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.tblPersonen6.Filter := text1;
    DataModule2.tblPersonen6.Filtered := True;
    Form1.BearbeitenFrame.dbtNummer.Color := clYellow;
  end;
  DataModule2.tblPersonen.FindKey([nummer]);
  generation := 1;
  zaehler := 1;
  DataModule2.tblVorfahren.Open;
  DataModule2.tblVorfahren.Close;
  DataModule2.tblVorfahren.EmptyTable;
  DataModule2.tblVorfahren.IndexName := 'laufNummer';
  DataModule2.tblVorfahren.Open;
  frontierListe := Code(DataModule2.tblPersonenNummer.AsInteger) + '*';
  naechsteListe := '';
  erledigteListe := '';
  stufennr := StrToInt(eingabeText);
  if stufennr > 0 then
  begin
    while stufennr > 0 do
    begin
      anzahl := Round(Length(frontierListe) / 7);
      if anzahl > 0 then
      begin
        for i := 1 to anzahl do
        begin
          schluessel := StrToInt(Copy(frontierListe, (i - 1) * 7 + 1, 6));
          DataModule2.tblPersonen.FindKey([schluessel]);
          text1 := Code(DataModule2.tblPersonenNummer.AsInteger) + '*';
          if Pos(text1, erledigteListe) = 0 then
          begin
            zaehler := zaehler + 1;
            erledigteListe := erledigteListe + Code(DataModule2.tblPersonenNummer.AsInteger) + '*';
            if DataModule2.tblEhen.RecordCount > 0 then
            begin
              DataModule2.tblEhen.First;
              while not DataModule2.tblEhen.EOF do
              begin
                text1 := Code(DataModule2.tblEhenEpnum.AsInteger) + '*';
                if Pos(text1, erledigteListe) = 0 then
                begin
                  zaehler := zaehler + 1;
                  erledigteListe := erledigteListe +
                    Code(DataModule2.tblEhenEpnum.AsInteger) + '*';
                  text2 := UpperCase(DataModule2.tblPersonenGeschlecht.AsString);
                  if text2 = 'M' then
                  begin
                    DataModule2.tblPersonen6.IndexName := 'vat';
                    schluessel := DataModule2.tblPersonenNummer.AsInteger;
                    if DataModule2.tblPersonen6.FindKey([schluessel]) then
                    begin
                      repeat
                        naechsteListe := naechsteListe +
                          Code(DataModule2.tblPersonen6Nummer.AsInteger) + '*';
                        DataModule2.tblPersonen6.Next;
                      until DataModule2.tblPersonen6.EOF or
                        (DataModule2.tblPersonen6Vater.AsInteger <> schluessel);
                    end;
                  end;
                  text2 := UpperCase(DataModule2.tblPersonenGeschlecht.AsString);
                  if text2 = 'W' then
                  begin
                    DataModule2.tblPersonen6.IndexName := 'mut';
                    schluessel := DataModule2.tblPersonenNummer.AsInteger;
                    if DataModule2.tblPersonen6.FindKey([schluessel]) then
                    begin
                      repeat
                        naechsteListe := naechsteListe +
                          Code(DataModule2.tblPersonen6Nummer.AsInteger) + '*';
                        DataModule2.tblPersonen6.Next;
                      until DataModule2.tblPersonen6.EOF or
                        (DataModule2.tblPersonen6Mutter.AsInteger <> schluessel);
                    end;
                  end;
                end;
                DataModule2.tblEhen.Next;
              end;
            end;
          end;
        end;
      end;
      frontierListe := naechsteListe;
      naechsteListe := '';
      if Trim(frontierListe) = '' then
        Break;
      generation := generation + 1;
      stufennr := stufennr - 1;
    end;
  end;
  laufNummer := 0;
  anzahl := Round(Length(erledigteListe) / 7);
  if anzahl > 0 then
  begin
    for i := 1 to anzahl do
    begin
      laufNummer := laufNummer + 1;
      DataModule2.tblVorfahren.Append;
      DataModule2.tblVorfahrenLfdn.AsInteger := laufNummer;
      DataModule2.tblVorfahrenPp.AsInteger := laufNummer;
      DataModule2.tblVorfahrenNummer.AsInteger :=
        StrToInt(Copy(erledigteListe, (i - 1) * 7 + 1, 6));
      DataModule2.tblVorfahren.Post;
    end;
  end;
  DataModule2.tblPersonen.FindKey([nummer]);
  ShowMessage(IntToStr(generation - 1) + ' Generation(en) / ' +
    IntToStr(zaehler - 1) + ' Person(en) gefunden.');
end;

procedure TForm26.FormActivate(Sender: TObject);
begin
  { (00550540) When the dialog is opened, the radio buttons are not set yet. }
  radVorfahren.Checked := False;
  radNachfahren.Checked := False;
  radAllePersonen.Checked := False;
end;

procedure TForm26.radVorfahrenClick(Sender: TObject);
var
  text1: AnsiString;
  flag: Integer;
begin
  //0054FA08: "Vorfahren-Datenbank (Gedcom)" anstossen.
  text1 := Trim(Form1.BearbeitenFrame.edtName.Text);
  if text1 = '' then
    text1 := Trim(Form1.BearbeitenFrame.edtVorname.Text);
  if text1 = '' then
  begin
    ShowMessage('Keine Vorfahren gefunden.');
    Form26.Close;
  end
  else
  begin
    gIntWert128 := 1;
    gStrTextWert26 := 'vorged';
    flag := 0;
    Form1.vorf_erm2(StrToInt(Form1.BearbeitenFrame.dbtNummer.Field.AsString),
      Form1.BearbeitenFrame.dbeGeschlecht.Field.AsString, flag);
    if gIntWert128 = 0 then
    begin
      Form26.Close;
    end
    else
    begin
      gIntWert26 := 0;
      Form1.dlgWert1.FileName := '';
      Form1.dlgWert1.FilterIndex := 1;
      Form1.dlgWert1.DefaultExt := 'ged';
      if Form1.dlgWert1.Execute then
      begin
        Form1.Refresh;
        Screen.Cursor := crHourGlass;
        try
          Form27.ShowModal;
        finally
          Screen.Cursor := crDefault;
        end;
      end
      else
      begin
        gIntWert26 := 1;
        Mode := 2;
      end;
    end;
  end;
end;

procedure TForm26.radAllePersonenClick(Sender: TObject);
begin
  //0054F9C8: "Alles" - alle Daten in einer Gedcom-Datei ausgeben.
  gStrTextWert26 := 'Alle';
  los;
end;

procedure TForm26.los;
begin
  //0054F8B4: Speicher-Namen erfragen und dann die Gedcom-Ausgabe starten.
  gIntWert26 := 0;
  Form1.dlgWert1.DefaultExt := 'ged';
  Form1.dlgWert1.Filter := 'Gedcom-Dateien (*.ged)|*.ged';
  Form1.dlgWert1.Options := [ofOverwritePrompt];
  Form1.dlgWert1.FilterIndex := 1;
  if Form1.dlgWert1.Execute then
  begin
    Form1.Refresh;
    Screen.Cursor := crHourGlass;
    try
      Form27.ShowModal;
    finally
      Screen.Cursor := crDefault;
    end;
  end
  else
  begin
    gIntWert26 := 1;
    Mode := 2;
  end;
end;

procedure TForm26.sbtNichtsDergleichenClick(Sender: TObject);
begin
  { (0054F9FC) The button "nichts dergleichen" closes the dialog. }
  Close;
end;


end.
