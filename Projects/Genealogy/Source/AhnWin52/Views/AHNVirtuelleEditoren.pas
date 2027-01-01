unit AHNVirtuelleEditoren;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, Controls, LMessages, LCLType, Graphics, ExtCtrls, DBCtrls,
  AHNTextHint;

type
  { Schreibbarer Titel-Editor fuer das Memo-Feld Kommentar. Die
    Delphi-Referenz bearbeitet im Feld dbeTitel nur die !Titel-Zeilen und
    erhaelt den uebrigen Kommentartext. }
  TPersonenTitelEdit = class(TTextHintDBEdit)
  private
    FDataLink: TFieldDataLink;
    FLoading: Boolean;
    FPreviousDataChange: TNotifyEvent;
    procedure DatenGeaendert(Sender: TObject);
    procedure AktualisiereFeld(Sender: TObject);
  protected
    procedure Change; override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TPersonenNamexEdit = class(TTextHintDBEdit)
  private
    FDataLink: TFieldDataLink;
    FLoading: Boolean;
    FPreviousDataChange: TNotifyEvent;
    FStandardFarbe: TColor;
    FStandardHinweis: string;
    FStandardHinweisAnzeigen: Boolean;
    FWarnungsrahmen: TShape;
    procedure SetWarnungsrahmen(AWert: TShape);
    procedure DatenGeaendert(Sender: TObject);
    procedure AktualisiereFeld(Sender: TObject);
    procedure PruefeKapazitaet;
  protected
    procedure Change; override;
    procedure Loaded; override;
    function LeseWert(const ANamex: string): string; virtual; abstract;
    function SetzeWert(const ANamex, AWert: string): string; virtual; abstract;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Warnungsrahmen: TShape read FWarnungsrahmen
      write SetWarnungsrahmen;
  end;

  TPersonenAKAEdit = class(TPersonenNamexEdit)
  protected
    function LeseWert(const ANamex: string): string; override;
    function SetzeWert(const ANamex, AWert: string): string; override;
  end;

  TPersonenFamiliennameEdit = class(TPersonenNamexEdit)
  protected
    function LeseWert(const ANamex: string): string; override;
    function SetzeWert(const ANamex, AWert: string): string; override;
  end;

implementation

uses
  AHNVirtuelleFelder, AHNFamilienname;

resourcestring
  SNamexUeberlaenge = 'Name und Familienname ueberschreiten das Feldlimit. ' +
    'AKA werden beim Speichern zugunsten des Familiennamens gekuerzt.';

constructor TPersonenTitelEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDataLink := TFieldDataLink(Perform(CM_GETDATALINK, 0, 0));
  if FDataLink <> nil then
  begin
    FPreviousDataChange := FDataLink.OnDataChange;
    FDataLink.OnDataChange := @DatenGeaendert;
    FDataLink.OnUpdateData := @AktualisiereFeld;
  end;
end;

procedure TPersonenTitelEdit.Change;
begin
  if not FLoading then inherited Change;
end;

procedure TPersonenTitelEdit.DatenGeaendert(Sender: TObject);
begin
  FLoading := True;
  try
    if Assigned(FPreviousDataChange) then FPreviousDataChange(Sender);
    if Field = nil then
      Text := ''
    else
      Text := TitelFuerBearbeitung(Field.AsString);
  finally
    FLoading := False;
  end;
end;

procedure TPersonenTitelEdit.AktualisiereFeld(Sender: TObject);
begin
  if Field <> nil then
    Field.AsString := TitelImKommentarSetzen(Field.AsString, Text);
end;

constructor TPersonenNamexEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FStandardFarbe := Color;
  FStandardHinweis := Hint;
  FStandardHinweisAnzeigen := ShowHint;
  FDataLink := TFieldDataLink(Perform(CM_GETDATALINK, 0, 0));
  if FDataLink <> nil then
  begin
    FPreviousDataChange := FDataLink.OnDataChange;
    FDataLink.OnDataChange := @DatenGeaendert;
    FDataLink.OnUpdateData := @AktualisiereFeld;
  end;
end;

procedure TPersonenNamexEdit.Loaded;
begin
  inherited Loaded;
  FStandardFarbe := Color;
  FStandardHinweis := Hint;
  FStandardHinweisAnzeigen := ShowHint;
  if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := False;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.SetWarnungsrahmen(AWert: TShape);
begin
  FWarnungsrahmen := AWert;
  if FWarnungsrahmen <> nil then
  begin
    FWarnungsrahmen.Visible := False;
    FWarnungsrahmen.Pen.Color := clRed;
    FWarnungsrahmen.Brush.Style := bsClear;
  end;
end;

procedure TPersonenNamexEdit.Change;
begin
  if not FLoading then inherited Change;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.DatenGeaendert(Sender: TObject);
var
  WasLoading: Boolean;
begin
  WasLoading := FLoading;
  FLoading := True;
  try
    if Assigned(FPreviousDataChange) then FPreviousDataChange(Sender);
    if Field = nil then
      Text := ''
    else
      Text := LeseWert(Field.AsString);
  finally
    FLoading := WasLoading;
  end;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.AktualisiereFeld(Sender: TObject);
var
  Namex: string;
  MaxLaenge: Integer;
begin
  if Field = nil then Exit;
  MaxLaenge := Field.Size;
  if MaxLaenge <= 0 then MaxLaenge := 60;
  Namex := KuerzeNamex(SetzeWert(Field.AsString, Text), MaxLaenge);
  FLoading := True;
  try
    Field.AsString := Namex;
    Text := LeseWert(Namex);
  finally
    FLoading := False;
  end;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.PruefeKapazitaet;
var
  Ueberlaenge, MaxLaenge: Integer;
begin
  if (Field = nil) or (Field.Size <= 0) then
  begin
    Color := FStandardFarbe;
    Hint := FStandardHinweis;
    ShowHint := FStandardHinweisAnzeigen;
    if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := False;
    Exit;
  end;
  Ueberlaenge := Length(SetzeWert(Field.AsString, Text));
  MaxLaenge := Field.Size;
  if Ueberlaenge > MaxLaenge then
  begin
    Color := $00D6D6FF;
    Hint := SNamexUeberlaenge;
    ShowHint := True;
    if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := True;
  end
  else
  begin
    Color := FStandardFarbe;
    Hint := FStandardHinweis;
    ShowHint := FStandardHinweisAnzeigen;
    if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := False;
  end;
end;

function TPersonenAKAEdit.LeseWert(const ANamex: string): string;
var
  Teile: TNamexTeile;
begin
  ZerlegeNamex(ANamex, Teile);
  Result := Teile.Alias;
end;

function TPersonenAKAEdit.SetzeWert(const ANamex, AWert: string): string;
begin
  Result := SetzeNamexAlias(ANamex, AWert);
end;

function TPersonenFamiliennameEdit.LeseWert(const ANamex: string): string;
var
  Teile: TNamexTeile;
begin
  ZerlegeNamex(ANamex, Teile);
  Result := Teile.Familienname;
end;

function TPersonenFamiliennameEdit.SetzeWert(const ANamex,
  AWert: string): string;
begin
  Result := SetzeNamexFamilienname(ANamex, AWert);
end;

initialization
  RegisterClass(TPersonenTitelEdit);
  RegisterClass(TPersonenAKAEdit);
  RegisterClass(TPersonenFamiliennameEdit);

end.
