unit AHNErgebnislisteVM;

{$mode objfpc}{$H+}

interface

uses AHNWinModel;

type
  TErgebnisRasterzeile = record
    Index, Nummer: Integer;
    Spalte0, Spalte1: string;
  end;

  TErgebnislisteViewModel = class
  private
    FModel: TErgebnislistenModel;
    function BereiteZeileVor(AIndex: Integer): TErgebnisRasterzeile;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Leeren;
    function FuegeBeziehungHinzu(ANummer: Integer;
      const AName, AVornamen: string): TErgebnisRasterzeile;
    function FuegePlausibilitaetHinzu(ANummer: Integer;
      const AMeldung: string): TErgebnisRasterzeile;
  end;

implementation

uses SysUtils;

constructor TErgebnislisteViewModel.Create;
begin
  inherited Create;
  FModel := TErgebnislistenModel.Create;
end;

destructor TErgebnislisteViewModel.Destroy;
begin
  FModel.Free;
  inherited Destroy;
end;

procedure TErgebnislisteViewModel.Leeren;
begin
  FModel.Leeren;
end;

function TErgebnislisteViewModel.BereiteZeileVor(
  AIndex: Integer): TErgebnisRasterzeile;
var
  Zeile: TErgebniszeile;
begin
  Zeile := FModel.Zeile(AIndex);
  Result.Index := AIndex + 1;
  Result.Nummer := Zeile.Nummer;
  case Zeile.Art of
    ezaBeziehung:
      begin
        Result.Spalte0 := Zeile.Name + ' ' + Zeile.Vornamen;
        Result.Spalte1 := IntToStr(Zeile.Nummer);
      end;
    ezaPlausibilitaet:
      begin
        Result.Spalte0 := IntToStr(Zeile.Nummer);
        Result.Spalte1 := Zeile.Meldung;
      end;
  end;
end;

function TErgebnislisteViewModel.FuegeBeziehungHinzu(ANummer: Integer;
  const AName, AVornamen: string): TErgebnisRasterzeile;
begin
  Result := BereiteZeileVor(
    FModel.FuegeBeziehungHinzu(ANummer, AName, AVornamen));
end;

function TErgebnislisteViewModel.FuegePlausibilitaetHinzu(ANummer: Integer;
  const AMeldung: string): TErgebnisRasterzeile;
begin
  Result := BereiteZeileVor(
    FModel.FuegePlausibilitaetHinzu(ANummer, AMeldung));
end;

end.
