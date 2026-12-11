unit AHNGeschwister;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the "Geschwister" tab (TabSheet5).

  The frame owns Label26 and StringGrid4 and all local view behaviour:
  title centring, grid clearing/row output and the double-click that asks
  the host to open a person.  It has no hidden access to global Form1 and
  does not read DataModule2; the host passes the context explicitly.  The
  formatting rules live in AHNGeschwisterVM.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, Grids, Controls, Forms, AHNGeschwisterVM;

type
  TGeschwisterPersonEvent = procedure(Sender: TObject; ANummer: Integer) of object;

  TGeschwisterFrame = class(TFrame)
  private
    FOnPersonOeffnen: TGeschwisterPersonEvent;
  published
    Label26: TLabel;      //474 (original component address)
    StringGrid4: TStringGrid;  //478 (original component address)
    procedure GeschwisterDoppelklick(Sender: TObject);
  public
    procedure SetzeSpaltenbreiten;
    procedure SetzeZeilenhoehe(AHoehe: Integer);
    procedure SkaliereSpalten(AFaktor: Double);
    procedure SetzeTitel(const ATitel: AnsiString; AKontextBreite: Integer);
    procedure Leere;
    procedure SetzeZeilenAnzahl(AN: Integer);
    procedure SetzeZeile(AZeile: Integer;
      const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
    function ZeilenAnzahl: Integer;
    property OnPersonOeffnen: TGeschwisterPersonEvent read FOnPersonOeffnen
      write FOnPersonOeffnen;
  end;

implementation

{$R ..\Forms\Geschwister.dfm}

procedure TGeschwisterFrame.SetzeSpaltenbreiten;
begin
  { Original FormCreate: the five widths are derived from the grid width. }
  StringGrid4.ColWidths[0] := Round(StringGrid4.Width * 1.3 / 10);
  StringGrid4.ColWidths[1] := Round(StringGrid4.Width * 4.5 / 10);
  StringGrid4.ColWidths[2] := Round(StringGrid4.Width * 1.2 / 10);
  StringGrid4.ColWidths[3] := Round(StringGrid4.Width * 1.2 / 10);
  StringGrid4.ColWidths[4] := Round(StringGrid4.Width * 1.5 / 10);
end;

procedure TGeschwisterFrame.SetzeZeilenhoehe(AHoehe: Integer);
begin
  StringGrid4.DefaultRowHeight := AHoehe;
end;

procedure TGeschwisterFrame.SkaliereSpalten(AFaktor: Double);
var
  i: Integer;
begin
  for i := 0 to 4 do
    StringGrid4.ColWidths[i] := Round(StringGrid4.ColWidths[i] * AFaktor);
end;

procedure TGeschwisterFrame.SetzeTitel(const ATitel: AnsiString;
  AKontextBreite: Integer);
begin
  Label26.Caption := ATitel;
  Label26.Left := Round((AKontextBreite - Label26.Width) / 2.0);
end;

procedure TGeschwisterFrame.Leere;
var
  i, zeile: Integer;
begin
  { Original TabSheet5Enter: clear the existing cells, then RowCount := 0. }
  i := StringGrid4.RowCount - 1;
  if i >= 0 then
  begin
    Inc(i);
    zeile := 0;
    repeat
      StringGrid4.Cells[0, zeile] := '';
      StringGrid4.Cells[1, zeile] := '';
      StringGrid4.Cells[2, zeile] := '';
      StringGrid4.Cells[3, zeile] := '';
      StringGrid4.Cells[4, zeile] := '';
      Inc(zeile);
      Dec(i);
    until i = 0;
  end;
  StringGrid4.RowCount := 0;
end;

procedure TGeschwisterFrame.SetzeZeilenAnzahl(AN: Integer);
begin
  StringGrid4.RowCount := AN;
end;

procedure TGeschwisterFrame.SetzeZeile(AZeile: Integer;
  const AZeilenDaten: TGeschwisterZeile; const AKennung: AnsiString);
begin
  { AZeile is the original 1-based 'zeile' counter; the grid is 0-based. }
  StringGrid4.Cells[0, AZeile - 1] := AZeilenDaten.Nummer;
  StringGrid4.Cells[1, AZeile - 1] := AZeilenDaten.Name;
  StringGrid4.Cells[2, AZeile - 1] := AZeilenDaten.Geburt;
  StringGrid4.Cells[3, AZeile - 1] := AZeilenDaten.Sterben;
  StringGrid4.Cells[4, AZeile - 1] := AKennung;
end;

function TGeschwisterFrame.ZeilenAnzahl: Integer;
begin
  Result := StringGrid4.RowCount;
end;

procedure TGeschwisterFrame.GeschwisterDoppelklick(Sender: TObject);
var
  zelle: AnsiString;
begin
  zelle := StringGrid4.Cells[0, StringGrid4.Row];
  if TGeschwisterViewModel.IstNummerZelle(zelle) and
     Assigned(FOnPersonOeffnen) then
    FOnPersonOeffnen(Self, StrToInt(zelle));
end;

end.
