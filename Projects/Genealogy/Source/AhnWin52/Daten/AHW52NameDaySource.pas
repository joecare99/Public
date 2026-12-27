unit AHW52NameDaySource;

{$mode objfpc}{$H+}

interface

uses AHW52NameDayContracts;

function CreateAHW52NameDaySource: IAHW52NameDaySource;

implementation

uses GenealogyDataModule;

type
  TAHW52NameDaySource = class(TInterfacedObject, IAHW52NameDaySource)
  public
    function ReadNameDays: TAHW52NameDays;
  end;

function TAHW52NameDaySource.ReadNameDays: TAHW52NameDays;
var
  Module: TGenealogyDataModule;
  Entry: TNameDay;
  I, Count: Integer;
begin
  Result := nil;
  Module := TGenealogyDataModule.Create(nil);
  try
    Count := Module.PrepareNameDays;
    SetLength(Result, Count);
    for I := 1 to Count do
    begin
      Entry := Module.ReadNameDay(I);
      Result[I - 1].Name := Entry.Name;
      Result[I - 1].Day := Entry.Day;
      Result[I - 1].Month := Entry.Month;
    end;
  finally
    Module.Free;
  end;
end;

function CreateAHW52NameDaySource: IAHW52NameDaySource;
begin
  Result := TAHW52NameDaySource.Create;
end;

end.
