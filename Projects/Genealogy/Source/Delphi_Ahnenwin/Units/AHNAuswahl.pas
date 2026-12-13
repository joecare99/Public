unit AHNAuswahl;

{-------------------------------------------------------------------------------
  Bewusste Abweichung vom Original (2026-12-13): View des Auswahl-Tabs.

  Die zwei Editfelder und der suchen-Button des modalen Dialogs Form3
  (00583D74) stehen jetzt dauerhaft in einem 40 px hohen Panel oben im
  Frame; das Ergebnisgrid liegt darunter. Der Frame besitzt sein ViewModel,
  abonniert dessen Aktionslisten und fuehrt die Aktionen selbst aus. Er
  kennt den Host nicht und greift nicht auf globales Form1 oder DataModule2
  zu. Der BDE-Pfad bleibt im Host; die Meldungen laufen ueber AHNAuswahlSignale.

  Der Rueckweg: Suche, Uebernahme (Doppelklick/Enter), Buchstabe und Escape
  werden auf den eigenen Listen des Frames gemeldet und vom ViewModel an
  Aktionslisten weitergegeben, die der Host abonniert.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, Grids, DBGrids, DB,
  AHNAuswahlSignale, AHNAuswahlVM;

type
  TAuswahlFrame = class(TFrame)
  private
    FVM: TAuswahlViewModel;
    FSuchen: TAuswahlSuchListe;
    FUebernahme: TAuswahlNummerListe;
    FBuchstaben: TAuswahlBuchstabenListe;
    FEscape: TAuswahlAktivListe;
    procedure MeldeSuche(AQuelle: TAuswahlSuchQuelle);
  published
    panFilter: TPanel; //40 px, Align alTop, Caption leer
    lblNameOder: TLabel;
    lblDatensatzNr: TLabel;
    lblVornamen: TLabel;
    edtNameOderNummer: TEdit;
    edtVornamen: TEdit;
    btnSuchen: TButton;
    DBGrid1: TDBGrid; //424 (adresskompatibler Alias des Original-Grids)
    procedure btnSuchenClick(Sender: TObject);
    procedure edtNameOderNummerExit(Sender: TObject);
    procedure edtVornamenExit(Sender: TObject);
    procedure edtNameOderNummerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtVornamenKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edtNameOderNummerKeyPress(Sender: TObject; var Key: Char);
    procedure edtVornamenKeyPress(Sender: TObject; var Key: Char);
    procedure GridDblClick(Sender: TObject);
    procedure GridKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure VerbindeViewModel(AVM: TAuswahlViewModel);
    procedure ViewFelderAusfuehren(Sender: TObject;
      const AName, AVorname: AnsiString);
    procedure ViewFokusAusfuehren(Sender: TObject);
    procedure ViewGridAusfuehren(Sender: TObject);
    property VM: TAuswahlViewModel read FVM;
    property SuchEreignisse: TAuswahlSuchListe read FSuchen;
    property UebernahmeEreignisse: TAuswahlNummerListe read FUebernahme;
    property BuchstabenEreignisse: TAuswahlBuchstabenListe read FBuchstaben;
    property EscapeEreignisse: TAuswahlAktivListe read FEscape;
  end;

implementation

{$R ..\Forms\Auswahl.DFM}

constructor TAuswahlFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSuchen := TAuswahlSuchListe.Create;
  FUebernahme := TAuswahlNummerListe.Create;
  FBuchstaben := TAuswahlBuchstabenListe.Create;
  FEscape := TAuswahlAktivListe.Create;
end;

destructor TAuswahlFrame.Destroy;
begin
  { Erst abbestellen, dann deaktivieren - sonst bleiben TMethod-Zeiger
    auf diesen Frame bzw. auf seine Listen haengen. }
  if Assigned(FVM) then
  begin
    FVM.AktionFelder.Abbestellen(ViewFelderAusfuehren);
    FVM.AktionFokus.Abbestellen(ViewFokusAusfuehren);
    FVM.AktionGrid.Abbestellen(ViewGridAusfuehren);
    { Das ViewModel bestellt sich in Destroy von unseren Listen ab. }
    FVM.Free;
    FVM := nil;
  end;
  FEscape.Free;
  FBuchstaben.Free;
  FUebernahme.Free;
  FSuchen.Free;
  inherited Destroy;
end;

procedure TAuswahlFrame.VerbindeViewModel(AVM: TAuswahlViewModel);
begin
  if Assigned(FVM) then
  begin
    FVM.AktionFelder.Abbestellen(ViewFelderAusfuehren);
    FVM.AktionFokus.Abbestellen(ViewFokusAusfuehren);
    FVM.AktionGrid.Abbestellen(ViewGridAusfuehren);
    FVM.Free;
  end;
  FVM := AVM;
  if Assigned(FVM) then
  begin
    FVM.AktionFelder.Abonnieren(ViewFelderAusfuehren);
    FVM.AktionFokus.Abonnieren(ViewFokusAusfuehren);
    FVM.AktionGrid.Abonnieren(ViewGridAusfuehren);
  end;
end;

procedure TAuswahlFrame.ViewFelderAusfuehren(Sender: TObject;
  const AName, AVorname: AnsiString);
begin
  edtNameOderNummer.Text := AName;
  edtVornamen.Text := AVorname;
end;

procedure TAuswahlFrame.ViewFokusAusfuehren(Sender: TObject);
begin
  if edtNameOderNummer.CanFocus then
    edtNameOderNummer.SetFocus;
end;

procedure TAuswahlFrame.ViewGridAusfuehren(Sender: TObject);
begin
  DBGrid1.Refresh;
end;

procedure TAuswahlFrame.MeldeSuche(AQuelle: TAuswahlSuchQuelle);
var
  begriff: TAuswahlSuchbegriff;
begin
  begriff.Quelle := AQuelle;
  begriff.NameOderNummer := edtNameOderNummer.Text;
  begriff.Vorname := edtVornamen.Text;
  FSuchen.Melden(Self, begriff);
  { Die Meldung wird synchron zugestellt; die BDE-Verschiebung ist also
    bereits erfolgt, wenn wir hier weitermachen. }
  DBGrid1.Refresh;
  if DBGrid1.CanFocus then
    DBGrid1.SetFocus;
end;

procedure TAuswahlFrame.btnSuchenClick(Sender: TObject);
begin
  MeldeSuche(asqButton);
end;

procedure TAuswahlFrame.edtNameOderNummerExit(Sender: TObject);
begin
  MeldeSuche(asqNameExit);
end;

procedure TAuswahlFrame.edtVornamenExit(Sender: TObject);
begin
  MeldeSuche(asqVornameExit);
end;

procedure TAuswahlFrame.edtNameOderNummerKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = 27 then
    FEscape.Melden(Self);
end;

procedure TAuswahlFrame.edtVornamenKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = 27 then
    FEscape.Melden(Self);
end;

procedure TAuswahlFrame.edtNameOderNummerKeyPress(Sender: TObject;
  var Key: Char);
begin
  { Original: Enter -> SelectNext. Im Inline-Panel: nachstes Edit. }
  if Key = #13 then
  begin
    edtVornamen.SetFocus;
    Key := #0;
  end;
end;

procedure TAuswahlFrame.edtVornamenKeyPress(Sender: TObject; var Key: Char);
begin
  { Original: Enter -> SelectNext. Im Inline-Panel: suchen-Button. }
  if Key = #13 then
  begin
    btnSuchen.SetFocus;
    Key := #0;
  end;
end;

procedure TAuswahlFrame.GridDblClick(Sender: TObject);
begin
  { Das Original las den Host-Handler DBGrid1DblClick die Nummer aus
    Fields[0] nehmen; der Frame meldet sie jetzt neutral. }
  FUebernahme.Melden(Self, DBGrid1.Fields[0].AsInteger);
end;

procedure TAuswahlFrame.GridKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Pos(Chr(Key), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') > 0 then
    FBuchstaben.Melden(Self, Key);
  if Key = 13 then
    FUebernahme.Melden(Self, DBGrid1.Fields[0].AsInteger);
  if Key = 27 then
    FEscape.Melden(Self);
end;

end.
