unit AHW52Grafikoptionen;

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

  TAHW52GrafikoptionenForm = class(TForm)
    chkBilder: TCheckBox;
    chkKekule: TCheckBox;
    chkDatensatzNr: TCheckBox;
    chkID: TCheckBox;
    chkBeruf: TCheckBox;
    chkHofname: TCheckBox;
    chkBekenntnis: TCheckBox;
    chkLeereBoxen: TCheckBox;
    lblGenerationen: TLabel;
    lblKekule: TLabel;
    panMarkieren: TPanel;
    radAlle: TRadioButton;
    radKeine: TRadioButton;
    spnGenerationen: TSpinEdit;
    spnKekule: TSpinEdit;
    sbtFertig: TSpeedButton;
    sbtAbbruch: TSpeedButton;
    procedure FormShow(Sender: TObject);
    procedure radAlleClick(Sender: TObject);
    procedure radKeineClick(Sender: TObject);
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

implementation

uses
  SysUtils, Dialogs, AHNFaecherModell;

{$R *.lfm}

procedure TAHW52GrafikoptionenForm.Konfigurieren(AModus: TGrafikmodus);
begin
  FModus := AModus;
  case FModus of
    gmVorfahrenHorizontal: Caption := 'Vorfahren-Grafik horiz.';
    gmVorfahrenVertikal: Caption := 'Vorfahren-Grafik vert.';
    gmNachfahrenHorizontal: Caption := 'Nachfahren-Grafik horiz.';
    gmNachfahrenVertikal: Caption := 'Nachfahren-Grafik vert.';
    gmFaecher: Caption := 'Vorfahren-Fächerdiagramm';
  end;
  if FModus = gmFaecher then spnGenerationen.Value := 6;
end;

procedure TAHW52GrafikoptionenForm.FormShow(Sender: TObject);
var
  Faecher, Nachfahren: Boolean;
begin
  Faecher := FModus = gmFaecher;
  Nachfahren := FModus in [gmNachfahrenHorizontal, gmNachfahrenVertikal];
  chkBilder.Visible := not Faecher;
  chkKekule.Visible := not (Faecher or Nachfahren);
  lblKekule.Visible := not (Faecher or Nachfahren);
  spnKekule.Visible := not (Faecher or Nachfahren);
  chkDatensatzNr.Visible := not Faecher;
  chkID.Visible := not Faecher;
  chkBeruf.Visible := not Faecher;
  chkHofname.Visible := not Faecher;
  chkBekenntnis.Visible := not Faecher;
  chkLeereBoxen.Visible := False;
  panMarkieren.Visible := not Faecher;
  ActiveControl := spnGenerationen;
end;

procedure TAHW52GrafikoptionenForm.SetzeMarkierungen(AWert: Boolean);
begin
  chkBilder.Checked := AWert;
  chkKekule.Checked := AWert;
  chkDatensatzNr.Checked := AWert;
  chkID.Checked := AWert;
  chkBeruf.Checked := AWert;
  chkHofname.Checked := AWert;
  chkBekenntnis.Checked := AWert;
  chkLeereBoxen.Checked := AWert;
end;

procedure TAHW52GrafikoptionenForm.radAlleClick(Sender: TObject);
begin
  SetzeMarkierungen(True);
end;

procedure TAHW52GrafikoptionenForm.radKeineClick(Sender: TObject);
begin
  SetzeMarkierungen(False);
end;

function TAHW52GrafikoptionenForm.Uebernehmen(out AFehler: string): Boolean;
var
  Optionen: TGrafikoptionen;
begin
  AFehler := '';
  if (FModus = gmFaecher) and
    ((spnGenerationen.Value < 1) or
     (spnGenerationen.Value > FaecherMaxGenerationen)) then
    AFehler := Format('Das Fächerdiagramm erlaubt 1 bis %d Generationen.',
      [FaecherMaxGenerationen])
  else if (FModus in [gmVorfahrenHorizontal, gmVorfahrenVertikal]) and
    (spnGenerationen.Value >= 15) then
    AFehler := 'Maximal 14 Generationen möglich';
  Result := AFehler = '';
  if not Result then Exit;

  Optionen.Modus := FModus;
  Optionen.Generationen := spnGenerationen.Value;
  Optionen.KekuleStart := spnKekule.Value;
  Optionen.Bilder := (FModus <> gmFaecher) and chkBilder.Checked;
  Optionen.Kekule := (FModus <> gmFaecher) and chkKekule.Checked;
  Optionen.DatensatzNr := (FModus <> gmFaecher) and chkDatensatzNr.Checked;
  Optionen.ID := (FModus <> gmFaecher) and chkID.Checked;
  Optionen.Beruf := (FModus <> gmFaecher) and chkBeruf.Checked;
  Optionen.Hofname := (FModus <> gmFaecher) and chkHofname.Checked;
  Optionen.Bekenntnis := (FModus <> gmFaecher) and chkBekenntnis.Checked;
  Optionen.LeereBoxen := (FModus <> gmFaecher) and chkLeereBoxen.Checked;
  FErgebnis := Optionen;
end;

procedure TAHW52GrafikoptionenForm.sbtFertigClick(Sender: TObject);
var
  Fehler: string;
begin
  if Uebernehmen(Fehler) then
    ModalResult := mrOK
  else
    ShowMessage(Fehler);
end;

procedure TAHW52GrafikoptionenForm.sbtAbbruchClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
