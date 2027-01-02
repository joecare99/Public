unit AHNGrafikoptionen;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNGrafikoptionen (formerly Unit12) - TForm12, the options dialog of the ancestor / descendant chart.

  Reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit12.pas and the original resource
  Source\Projects_AhnenWin\Form12.dfm.

  The dialog collects the options of the chart that Unit13 draws:

    CheckBox1  Bilder                  -> gSuchZaehler
    CheckBox2  Kekul                   -> gIntWert12
    CheckBox3  Datensatz-Nr.           -> gIntWert122
    CheckBox4  ID                      -> gIntWert123
    CheckBox5  Beruf                   -> gIntWert124
    CheckBox6  Hofname                 -> gIntWert125
    CheckBox7  Bekenntnis              -> gIntWert126
    CheckBox8  leere Boxen zeichnen    -> gIntWert127

  The kind of chart is taken from the global string gModus, which
  the caller sets to one of "Vorgr1", "Vorgr2", "Nachgr1", "Nachgr2".

  Method addresses (original binary):
    005625DC  FormShow
    005626E8  RadioButton1Click  (alle markieren)
    00562770  RadioButton2Click  (Markierungen loeschen)
    005627F8  SpeedButton2Click  (Abbruch)
    00562814  SpeedButton1Click  (Fertig)
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Buttons, Spin, Dialogs, Forms, Controls;

type
  TForm12 = class(TForm)
  published
    chkBilder: TCheckBox; //2F0
    chkKekul233Nr: TCheckBox; //2F4
    chkDatensatzNr: TCheckBox; //2F8
    chkID: TCheckBox; //2FC
    chkBeruf: TCheckBox; //300
    chkHofname: TCheckBox; //304
    chkBekenntnis: TCheckBox; //308
    chkLeereBoxenzeichnen: TCheckBox; //30C
    lblAnzahlGenerationen: TLabel; //310
    lblBeginnmitKekNr: TLabel; //314
    panAllemarkieren: TPanel; //318
    radAllemarkieren: TRadioButton; //31C
    radMarkierungenl246schen: TRadioButton; //320
    SpinEdit1: TSpinEdit; //324
    SpinEdit2: TSpinEdit; //328
    sbtFertig: TSpeedButton; //32C
    sbtAbbruch: TSpeedButton; //330
    chkZentriert: TCheckBox;
    lblHalbspalten: TLabel;
    cmbHalbspalten: TComboBox;
    procedure sbtAbbruchClick(Sender: TObject); //005627F8
    procedure sbtFertigClick(Sender: TObject); //00562814
    procedure radMarkierungenl246schenClick(Sender: TObject); //00562770
    procedure FormShow(Sender: TObject); //005625DC
    procedure radAllemarkierenClick(Sender: TObject); //005626E8
    procedure chkZentriertClick(Sender: TObject);
  end;

var
  Form12: TForm12;

implementation

uses
  AHNGlobals, AHNVerwandtschaftsgrafik, AHNFaecherModell;

{$R ..\Forms\Grafikoptionen.DFM}

// 005625DC
procedure TForm12.FormShow(Sender: TObject);
begin
  { All eight option flags are cleared when the dialog is shown. }
  if gModus <> 'VorgrFaecher' then
  begin
    gSuchZaehler := 0;
    gIntWert12 := 0;
    gIntWert122 := 0;
    gIntWert123 := 0;
    gIntWert124 := 0;
    gIntWert125 := 0;
    gIntWert126 := 0;
    gIntWert127 := 0;
  end;

  { The "leere Boxen zeichnen" option and the "Kekul" option with its two
    labels are shown by default. }
  chkBilder.Visible := True;
  chkLeereBoxenzeichnen.Visible := False;
  chkKekul233Nr.Visible := True;
  lblBeginnmitKekNr.Visible := True;
  SpinEdit2.Visible := True;
  chkDatensatzNr.Visible := True;
  chkID.Visible := True;
  chkBeruf.Visible := True;
  chkHofname.Visible := True;
  chkBekenntnis.Visible := True;
  panAllemarkieren.Visible := True;

  if gModus = 'VorgrFaecher' then
  begin
    chkBilder.Visible := False;
    chkKekul233Nr.Visible := False;
    lblBeginnmitKekNr.Visible := False;
    SpinEdit2.Visible := False;
    chkDatensatzNr.Visible := False;
    chkID.Visible := False;
    chkBeruf.Visible := False;
    chkHofname.Visible := False;
    chkBekenntnis.Visible := False;
    panAllemarkieren.Visible := False;
  end;

  { For a descendant chart the Kekul option does not apply and is hidden. }
  if Pos('Nachgr', gModus) > 0 then
  begin
    chkKekul233Nr.Visible := False;
    lblBeginnmitKekNr.Visible := False;
    SpinEdit2.Visible := False;
  end;

  { Layout-Optionen fuer beide Vorfahren- und Nachfahrengrafiken. }
  chkZentriert.Visible := (gModus = 'Vorgr2') or (Pos('Nachgr', gModus) > 0);
  lblHalbspalten.Visible := chkZentriert.Visible;
  cmbHalbspalten.Visible := chkZentriert.Visible;
  if chkZentriert.Visible then
  begin
    if Pos('Nachgr', gModus) > 0 then
    begin
      chkZentriert.Checked := gGrafikNachfahrenZentriert;
      if (gGrafikNachfahrenLueckenHalbspalten >= 0) and
         (gGrafikNachfahrenLueckenHalbspalten <= 2) then
        cmbHalbspalten.ItemIndex := gGrafikNachfahrenLueckenHalbspalten
      else
        cmbHalbspalten.ItemIndex := 0;
    end
    else
    begin
      chkZentriert.Checked := gGrafikVorfahrenZentriert;
      if (gGrafikVorfahrenLueckenHalbspalten >= 0) and
         (gGrafikVorfahrenLueckenHalbspalten <= 2) then
        cmbHalbspalten.ItemIndex := gGrafikVorfahrenLueckenHalbspalten
      else
        cmbHalbspalten.ItemIndex := 0;
    end;
    cmbHalbspalten.Enabled := not chkZentriert.Checked;
  end;

  { The listing evaluates Pos('Vorgr', ...) and then activates the spin
    edit for the number of generations. The result of the Pos call is not
    used for a branch - the flags it sets are never tested - so the
    activation is unconditional in the original as well. }
  ActiveControl := SpinEdit1;
end;

procedure TForm12.chkZentriertClick(Sender: TObject);
begin
  cmbHalbspalten.Enabled := not chkZentriert.Checked;
end;

// 005626E8
procedure TForm12.radAllemarkierenClick(Sender: TObject);
begin
  { "alle markieren" - all eight option check boxes are marked. }
  chkBilder.Checked := True;
  chkKekul233Nr.Checked := True;
  chkDatensatzNr.Checked := True;
  chkID.Checked := True;
  chkBeruf.Checked := True;
  chkHofname.Checked := True;
  chkBekenntnis.Checked := True;
  chkLeereBoxenzeichnen.Checked := True;
end;

// 00562770
procedure TForm12.radMarkierungenl246schenClick(Sender: TObject);
begin
  { "Markierungen loeschen" - all eight option check boxes are cleared. }
  chkBilder.Checked := False;
  chkKekul233Nr.Checked := False;
  chkDatensatzNr.Checked := False;
  chkID.Checked := False;
  chkBeruf.Checked := False;
  chkHofname.Checked := False;
  chkBekenntnis.Checked := False;
  chkLeereBoxenzeichnen.Checked := False;
end;

// 005627F8
procedure TForm12.sbtAbbruchClick(Sender: TObject);
begin
  { "Abbruch" - the global flag gIntWert121 is set, which tells the
    caller that the chart was not to be drawn. }
  gIntWert121 := 1;
  ModalResult := 2;
end;

// 00562814
procedure TForm12.sbtFertigClick(Sender: TObject);
begin
  { The eight option flags are taken over from the check boxes. }
  if gModus <> 'VorgrFaecher' then
  begin
    if chkBilder.Checked then gSuchZaehler := 1;
    if chkKekul233Nr.Checked then gIntWert12 := 1;
    if chkDatensatzNr.Checked then gIntWert122 := 1;
    if chkID.Checked then gIntWert123 := 1;
    if chkBeruf.Checked then gIntWert124 := 1;
    if chkHofname.Checked then gIntWert125 := 1;
    if chkBekenntnis.Checked then gIntWert126 := 1;
    if chkLeereBoxenzeichnen.Checked then gIntWert127 := 1;
  end;
  if (gModus = 'Vorgr2') or (Pos('Nachgr', gModus) > 0) then
  begin
    if Pos('Nachgr', gModus) > 0 then
    begin
      gGrafikNachfahrenZentriert := chkZentriert.Checked;
      if cmbHalbspalten.ItemIndex < 0 then
        gGrafikNachfahrenLueckenHalbspalten := 0
      else if cmbHalbspalten.ItemIndex > 2 then
        gGrafikNachfahrenLueckenHalbspalten := 2
      else
        gGrafikNachfahrenLueckenHalbspalten := cmbHalbspalten.ItemIndex;
    end
    else
    begin
      gGrafikVorfahrenZentriert := chkZentriert.Checked;
      if cmbHalbspalten.ItemIndex < 0 then
        gGrafikVorfahrenLueckenHalbspalten := 0
      else if cmbHalbspalten.ItemIndex > 2 then
        gGrafikVorfahrenLueckenHalbspalten := 2
      else
        gGrafikVorfahrenLueckenHalbspalten := cmbHalbspalten.ItemIndex;
    end;
  end;
  if gIntWert121 <> 0 then
  begin
    ModalResult := 2;
    Exit;
  end;

  { The kind of chart decides what is drawn. }
  if gModus = 'VorgrFaecher' then
  begin
    if (SpinEdit1.Value >= 1) and (SpinEdit1.Value <= FaecherMaxGenerationen) then
    begin
      Form13.Caption := 'Vorfahren-F' + #228 + 'cherdiagramm';
      if Form13.Visible then Form13.Hide;
      Form13.Show;
      ModalResult := mrOk;
    end
    else
      ShowMessage('Das F' + #228 + 'cherdiagramm erlaubt 1 bis ' +
        IntToStr(FaecherMaxGenerationen) + ' Generationen.');
  end
  else if gModus = 'Vorgr1' then
  begin
    if SpinEdit1.Value < 15 then
    begin
      Form13.Caption := 'Vorfahren-Grafik horiz.';
      Form13.Show;
      ModalResult := 2;
    end
    else
      ShowMessage('Maximal 14 Generationen m' + #246 + 'glich');
  end
  else if gModus = 'Vorgr2' then
  begin
    if SpinEdit1.Value < 15 then
    begin
      Form13.Caption := 'Vorfahren-Grafik vert.';
      Form13.Show;
      ModalResult := 2;
    end
    else
      ShowMessage('Maximal 14 Generationen m' + #246 + 'glich');
  end
  else if gModus = 'Nachgr1' then
  begin
    Form13.Caption := 'Nachfahren-Grafik horiz.';
    Form13.Show;
    { The listing calls a dynamic method of Form13.btnNachRechts with the
      selector -21. The dynamic method table of a class depends on the
      exact VCL version, and the decompilation does not preserve that
      table, so the selector cannot be resolved to a unique name from the
      disassembly. TControl.Click is the only dynamic method of a button
      that application code invokes; it raises the published OnClick
      handler of the button. This is the one instruction of the whole
      reconstruction that could not be derived unambiguously. }
    Form13.btnNachRechts.Click;
    ModalResult := 2;
  end
  else if gModus = 'Nachgr2' then
  begin
    Form13.Caption := 'Nachfahren-Grafik vert.';
    Form13.Show;
    ModalResult := 2;
  end;
end;

end.
