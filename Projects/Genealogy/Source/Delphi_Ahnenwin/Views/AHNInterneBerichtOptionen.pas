unit AHNInterneBerichtOptionen;

interface

uses Classes, AHNDruckvorschau;

procedure ZeigeInterneBerichtOptionen(AVorschau: TDruckvorschauForm;
  AZurAuswahl: TNotifyEvent;
  AAusgabeGeaendert: TAusgabeeinstellungenGeaendert = nil);

implementation

uses SysUtils, Controls, ExtCtrls, StdCtrls;

type
  TInterneBerichtOptionen = class(TPanel)
  private
    FVorschau: TDruckvorschauForm;
    FSchrift: TButton;
    FAuswahl: TButton;
    FZurAuswahl: TNotifyEvent;
    procedure SchriftClick(Sender: TObject);
    procedure AuswahlClick(Sender: TObject);
  public
    constructor CreateFuer(AVorschau: TDruckvorschauForm);
    procedure Einrichten(AZurAuswahl: TNotifyEvent);
  end;

constructor TInterneBerichtOptionen.CreateFuer(AVorschau: TDruckvorschauForm);
var
  Titel: TLabel;
begin
  inherited Create(AVorschau);
  FVorschau := AVorschau;
  Name := 'InterneBerichtOptionen';
  Parent := AVorschau.GeneratorOptionenHost;
  BevelOuter := bvNone;
  Caption := '';

  Titel := TLabel.Create(Self);
  Titel.Parent := Self;
  Titel.Left := 8;
  Titel.Top := 11;
  Titel.Caption := 'Dokument:';

  FSchrift := TButton.Create(Self);
  FSchrift.Name := 'GeneratorSchrift';
  FSchrift.Parent := Self;
  FSchrift.SetBounds(75, 4, 76, 26);
  FSchrift.Caption := 'Schriftart...';
  FSchrift.OnClick := SchriftClick;

  FAuswahl := TButton.Create(Self);
  FAuswahl.Name := 'GeneratorAuswahl';
  FAuswahl.Parent := Self;
  FAuswahl.SetBounds(157, 4, 130, 26);
  FAuswahl.Caption := 'Auswahl...';
  FAuswahl.OnClick := AuswahlClick;
end;

procedure TInterneBerichtOptionen.Einrichten(AZurAuswahl: TNotifyEvent);
begin
  FZurAuswahl := AZurAuswahl;
  FSchrift.Enabled := FVorschau.btnA.Enabled;
  FAuswahl.Visible := Assigned(FZurAuswahl);
  if FAuswahl.Visible then
    Constraints.MinWidth := FAuswahl.Left + FAuswahl.Width + 8
  else
    Constraints.MinWidth := FSchrift.Left + FSchrift.Width + 8;
end;

procedure TInterneBerichtOptionen.SchriftClick(Sender: TObject);
begin
  FVorschau.btnAClick(Sender);
end;

procedure TInterneBerichtOptionen.AuswahlClick(Sender: TObject);
begin
  if Assigned(FZurAuswahl) then
    FZurAuswahl(Sender);
end;

procedure ZeigeInterneBerichtOptionen(AVorschau: TDruckvorschauForm;
  AZurAuswahl: TNotifyEvent;
  AAusgabeGeaendert: TAusgabeeinstellungenGeaendert);
var
  Optionen: TInterneBerichtOptionen;
begin
  if AVorschau = nil then
    raise Exception.Create('Die Vorschau fehlt.');
  Optionen := AVorschau.FindComponent('InterneBerichtOptionen')
    as TInterneBerichtOptionen;
  if Optionen = nil then
    Optionen := TInterneBerichtOptionen.CreateFuer(AVorschau);
  Optionen.Einrichten(AZurAuswahl);
  AVorschau.SetzeGeneratorOptionen(Optionen);
  AVorschau.OnAusgabeeinstellungenGeaendert := AAusgabeGeaendert;
end;

end.
