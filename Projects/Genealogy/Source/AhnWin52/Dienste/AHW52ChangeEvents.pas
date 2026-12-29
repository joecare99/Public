unit AHW52ChangeEvents;

{$mode objfpc}{$H+}

interface

uses Classes;

type
  TAHW52ChangeEvents = class
  private
    FHandlers: array of TNotifyEvent;
    function IndexOf(AHandler: TNotifyEvent): Integer;
  public
    procedure Subscribe(AHandler: TNotifyEvent);
    procedure Unsubscribe(AHandler: TNotifyEvent);
    procedure Notify(Sender: TObject);
  end;

implementation

function TAHW52ChangeEvents.IndexOf(AHandler: TNotifyEvent): Integer;
var I: Integer;
begin
  for I := 0 to High(FHandlers) do
    if (TMethod(FHandlers[I]).Code = TMethod(AHandler).Code) and
       (TMethod(FHandlers[I]).Data = TMethod(AHandler).Data) then Exit(I);
  Result := -1;
end;

procedure TAHW52ChangeEvents.Subscribe(AHandler: TNotifyEvent);
var I: Integer;
begin
  if not Assigned(AHandler) or (IndexOf(AHandler) >= 0) then Exit;
  I := Length(FHandlers);
  SetLength(FHandlers, I + 1);
  FHandlers[I] := AHandler;
end;

procedure TAHW52ChangeEvents.Unsubscribe(AHandler: TNotifyEvent);
var I, J: Integer;
begin
  I := IndexOf(AHandler);
  if I < 0 then Exit;
  for J := I to High(FHandlers) - 1 do FHandlers[J] := FHandlers[J + 1];
  SetLength(FHandlers, Length(FHandlers) - 1);
end;

procedure TAHW52ChangeEvents.Notify(Sender: TObject);
var
  Snapshot: array of TNotifyEvent;
  I: Integer;
begin
  Snapshot := Copy(FHandlers, 0, Length(FHandlers));
  for I := 0 to High(Snapshot) do
    if IndexOf(Snapshot[I]) >= 0 then Snapshot[I](Sender);
end;

end.
