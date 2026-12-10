unit AHNEreignisListe;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 2: multicast-capable event subscription.

  Delphi method-pointer events are 1:1. This unit provides a small reusable
  subscriber list so that any number of subscribers can register and, more
  importantly, unregister before they are deactivated. Notification works on
  a copy of the list, so a handler may safely unsubscribe itself while an
  event is being delivered.

  No Forms, Controls, BDE or application units are referenced here.
-------------------------------------------------------------------------------}

interface

type
  TMethodListe = array of TMethod;

  TMulticastEreignis = class
  private
    FHandlers: TMethodListe;
  protected
    function HandlerKopie: TMethodListe;
  public
    destructor Destroy; override;
    procedure Abonnieren(const ACode, AData: Pointer); overload;
    procedure Abbestellen(const ACode, AData: Pointer); overload;
    function Enthaelt(const ACode, AData: Pointer): Boolean; overload;
    procedure Leeren;
    function Anzahl: Integer;
  end;

implementation

destructor TMulticastEreignis.Destroy;
begin
  Leeren;
  inherited Destroy;
end;

function TMulticastEreignis.HandlerKopie: TMethodListe;
var
  i: Integer;
begin
  SetLength(Result, Length(FHandlers));
  for i := 0 to High(FHandlers) do
    Result[i] := FHandlers[i];
end;

procedure TMulticastEreignis.Abonnieren(const ACode, AData: Pointer);
var
  n: Integer;
begin
  n := Length(FHandlers);
  SetLength(FHandlers, n + 1);
  FHandlers[n].Code := ACode;
  FHandlers[n].Data := AData;
end;

procedure TMulticastEreignis.Abbestellen(const ACode, AData: Pointer);
var
  i, j, n: Integer;
begin
  for i := 0 to High(FHandlers) do
    if (FHandlers[i].Code = ACode) and (FHandlers[i].Data = AData) then
    begin
      n := High(FHandlers);
      for j := i to n - 1 do
        FHandlers[j] := FHandlers[j + 1];
      SetLength(FHandlers, n);
      Exit;
    end;
end;

function TMulticastEreignis.Enthaelt(const ACode, AData: Pointer): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(FHandlers) do
    if (FHandlers[i].Code = ACode) and (FHandlers[i].Data = AData) then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TMulticastEreignis.Leeren;
begin
  SetLength(FHandlers, 0);
end;

function TMulticastEreignis.Anzahl: Integer;
begin
  Result := Length(FHandlers);
end;

end.
