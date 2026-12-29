unit AHNGrafikoptionen;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, Forms, Controls, StdCtrls, ExtCtrls, Buttons, Spin;

type
  TGrafikmodus = (gmVorfahrenHorizontal, gmVorfahrenVertikal,
    gmNachfahrenHorizontal, gmNachfahrenVertikal, gmFaecher);

  TGrafikoptionen = record
    Modus: TGrafikmodus;
    Generationen, KekuleStart: Integer;
    Bilder, Kekule, DatensatzNr, ID, Beruf, Hofname, Bekenntnis,
      LeereBoxen: Boolean;
  end;

  TForm12 = class(TForm)
    chkBilder: TCheckBox;
    chkKekul233Nr: TCheckBox;
    chkDatensatzNr: TCheckBox;
    chkID: TCheckBox;
    chkBeruf: TCheckBox;
    chkHofname: TCheckBox;
    chkBekenntnis: TCheckBox;
    chkLeereBoxenzeichnen: TCheckBox;
    lblAnzahlGenerationen: TLabel;
    lblBeginnmitKekNr: TLabel;
    panAllemarkieren: TPanel;
    radAllemarkieren: TRadioButton;
    radMarkierungenl246schen: TRadioButton;
    SpinEdit1: TSpinEdit;
    SpinEdit2: TSpinEdit;
    sbtFertig: TSpeedButton;
    sbtAbbruch: TSpeedButton;
    procedure FormShow(Sender: TObject);
    procedure radAllemarkierenClick(Sender: TObject);
    procedure radMarkierungenl246schenClick(Sender: TObject);
    procedure sbtFertigClick(Sender: TObject);
    procedure sbtAbbruchClick(Sender: TObject);
  private
    FModus: TGrafikmodus;
    FErgebnis: TGrafikoptionen;
    procedure SetzeMarkierungen(AWert: Boolean);
  public
    procedure Konfigurieren(AModus: TGrafikmodus);
    function Uebernehmen(out AFehler: string): Boolean;
    property Ergebnis: TGrafikoptionen read FErgebnis;
  end;

var
  gModus: string;

implementation

uses
  SysUtils, Dialogs, AHNFaecherModell;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm12.Konfigurieren(AModus: TGrafikmodus);
begin
  FModus := AModus;
  case FModus of
    gmVorfahrenHorizontal: Caption := 'Vorfahren-Grafik horiz.';
    gmVorfahrenVertikal: Caption := 'Vorfahren-Grafik vert.';
    gmNachfahrenHorizontal: Caption := 'Nachfahren-Grafik horiz.';
    gmNachfahrenVertikal: Caption := 'Nachfahren-Grafik vert.';
    gmFaecher: Caption := 'Vorfahren-Fächerdiagramm';
  end;
  if FModus = gmFaecher then SpinEdit1.Value := 6;
end;

procedure TForm12.FormShow(Sender: TObject);
var
  Faecher, Nachfahren: Boolean;
begin
  Faecher := FModus = gmFaecher;
  Nachfahren := FModus in [gmNachfahrenHorizontal, gmNachfahrenVertikal];
  chkBilder.Visible := not Faecher;
  chkKekul233Nr.Visible := not (Faecher or Nachfahren);
  lblBeginnmitKekNr.Visible := not (Faecher or Nachfahren);
  SpinEdit2.Visible := not (Faecher or Nachfahren);
  chkDatensatzNr.Visible := not Faecher;
  chkID.Visible := not Faecher;
  chkBeruf.Visible := not Faecher;
  chkHofname.Visible := not Faecher;
  chkBekenntnis.Visible := not Faecher;
  chkLeereBoxenzeichnen.Visible := False;
  panAllemarkieren.Visible := not Faecher;
  ActiveControl := SpinEdit1;
end;

procedure TForm12.SetzeMarkierungen(AWert: Boolean);
begin
  chkBilder.Checked := AWert;
  chkKekul233Nr.Checked := AWert;
  chkDatensatzNr.Checked := AWert;
  chkID.Checked := AWert;
  chkBeruf.Checked := AWert;
  chkHofname.Checked := AWert;
  chkBekenntnis.Checked := AWert;
  chkLeereBoxenzeichnen.Checked := AWert;
end;

procedure TForm12.radAllemarkierenClick(Sender: TObject);
begin
  SetzeMarkierungen(True);
end;

procedure TForm12.radMarkierungenl246schenClick(Sender: TObject);
begin
  SetzeMarkierungen(False);
end;

function TForm12.Uebernehmen(out AFehler: string): Boolean;
var
  Optionen: TGrafikoptionen;
begin
  AFehler := '';
  if (FModus = gmFaecher) and
    ((SpinEdit1.Value < 1) or
     (SpinEdit1.Value > FaecherMaxGenerationen)) then
    AFehler := Format('Das Fächerdiagramm erlaubt 1 bis %d Generationen.',
      [FaecherMaxGenerationen])
  else if (FModus in [gmVorfahrenHorizontal, gmVorfahrenVertikal]) and
    (SpinEdit1.Value >= 15) then
    AFehler := 'Maximal 14 Generationen möglich';
  Result := AFehler = '';
  if not Result then Exit;

  Optionen.Modus := FModus;
  Optionen.Generationen := SpinEdit1.Value;
  Optionen.KekuleStart := SpinEdit2.Value;
  Optionen.Bilder := (FModus <> gmFaecher) and chkBilder.Checked;
  Optionen.Kekule := (FModus <> gmFaecher) and chkKekul233Nr.Checked;
  Optionen.DatensatzNr := (FModus <> gmFaecher) and chkDatensatzNr.Checked;
  Optionen.ID := (FModus <> gmFaecher) and chkID.Checked;
  Optionen.Beruf := (FModus <> gmFaecher) and chkBeruf.Checked;
  Optionen.Hofname := (FModus <> gmFaecher) and chkHofname.Checked;
  Optionen.Bekenntnis := (FModus <> gmFaecher) and chkBekenntnis.Checked;
  Optionen.LeereBoxen := (FModus <> gmFaecher) and chkLeereBoxenzeichnen.Checked;
  FErgebnis := Optionen;
end;

procedure TForm12.sbtFertigClick(Sender: TObject);
var
  Fehler: string;
begin
  if Uebernehmen(Fehler) then
    ModalResult := mrOK
  else
    ShowMessage(Fehler);
end;

procedure TForm12.sbtAbbruchClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
