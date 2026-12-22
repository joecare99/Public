unit AHNSicherung;

{-------------------------------------------------------------------------------
  W2: schmale Sicherungsschnittstelle.

  IAHNSicherung umschliesst den echten Datensicherungsvorgang (echter
  BDE-Leser, echter .hej-Schreiber) so, dass der Ablauf von Tests ohne
  modale Dialoge aufgerufen werden kann.

  TAHNSicherungVCL ist der Produktionsadapter: Er injiziert fuer die Dauer
  des Aufrufs einen strikten Dialog-Mock mit "Ja" und dem vorgegebenen
  Zielpfad und stellt den vorherigen Dialogdienst danach wieder her.
  TStriktSicherungMock dient reinen Ableitungs-/Flow-Tests ohne BDE.

  Der Adapter veroendert weder die Dialogtexte noch den Schreibpfad; er
  ersetzt nur die zwei W1-Pilot-Dialogantworten waehrend des Tests.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Dialogs;

type
  IAHNSicherung = interface
    ['{2C7A9E41-6B38-4F0D-A912-5E4B7C1D8A63}']
    function Datensichern(const AZielDatei: string): Boolean;
  end;

  TStriktSicherungMock = class(TInterfacedObject, IAHNSicherung)
  private
    FZiele: TStringList;
    FErgebnis: Boolean;
  public
    constructor Create(AErgebnis: Boolean);
    destructor Destroy; override;
    function Datensichern(const AZielDatei: string): Boolean;
    property Ziele: TStringList read FZiele;
  end;

function Sicherung: IAHNSicherung;
procedure SetSicherung(const ASicherung: IAHNSicherung);

implementation

uses
  AHNDialogDienst, AHNHauptfenster;

var
  gSicherung: IAHNSicherung = nil;

type
  TAHNSicherungVCL = class(TInterfacedObject, IAHNSicherung)
  public
    function Datensichern(const AZielDatei: string): Boolean;
  end;

function TAHNSicherungVCL.Datensichern(const AZielDatei: string): Boolean;
var
  vorher: IAHNDialogDienst;
  mock: IAHNDialogDienst;
begin
  vorher := DialogDienst;
  mock := TStriktDialogDienstMock.Create([daJa, daJa], [AZielDatei]);
  SetDialogDienst(mock);
  try
    { Echter BDE-Leser und echter .hej-Schreiber in TForm1.datsich. }
    Form1.datsich;
    Result := True;
  finally
    SetDialogDienst(vorher);
  end;
end;

function Sicherung: IAHNSicherung;
begin
  if gSicherung = nil then
    gSicherung := TAHNSicherungVCL.Create;
  Result := gSicherung;
end;

procedure SetSicherung(const ASicherung: IAHNSicherung);
begin
  gSicherung := ASicherung;
end;

constructor TStriktSicherungMock.Create(AErgebnis: Boolean);
begin
  inherited Create;
  FErgebnis := AErgebnis;
  FZiele := TStringList.Create;
end;

destructor TStriktSicherungMock.Destroy;
begin
  FZiele.Free;
  inherited Destroy;
end;

function TStriktSicherungMock.Datensichern(const AZielDatei: string): Boolean;
begin
  FZiele.Add(AZielDatei);
  Result := FErgebnis;
end;

end.
