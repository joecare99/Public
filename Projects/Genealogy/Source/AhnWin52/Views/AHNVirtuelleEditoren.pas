unit AHNVirtuelleEditoren;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, Controls, LMessages, LCLType, DBCtrls, AHNTextHint;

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

implementation

uses
  AHNVirtuelleFelder;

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

initialization
  RegisterClass(TPersonenTitelEdit);

end.
