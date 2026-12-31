unit AHNSicherungStream;

{-------------------------------------------------------------------------------
  AHNSicherungStream - gepufferter Ausgabestrom fuer die .hej-Sicherung.

  Die Sicherung wird in einem grossen Puffer gesammelt und in Bloecken an den
  Zieldatei-Stream geschrieben. Dadurch entfallen die vielen einzelnen
  TextFile-Write-Aufrufe und die damit verbundenen Konvertierungen.
-------------------------------------------------------------------------------}

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes;

type
  TSicherungsSchreiber = class
  private
    FStream: TStream;
    FOwnsStream: Boolean;
    FBuffer: AnsiString;
    FBufLen: Integer;
    FBufSize: Integer;
    procedure Flush;
    procedure Init(AKapazitaet: Integer);
  public
    constructor Create(AStream: TStream; AKapazitaet: Integer = 65536);
    constructor CreateDatei(const ADateiname: string;
      AKapazitaet: Integer = 65536);
    destructor Destroy; override;
    procedure Schliesse;
    procedure Schreibe(const AText: AnsiString);
    procedure SchreibeZeichen(AZeichen: AnsiChar);
    procedure SchreibeFeld(const AText: AnsiString);
    procedure SchreibeFeldZeile(const AText: AnsiString);
    procedure SchreibeZeile(const AText: AnsiString);
  end;

implementation

constructor TSicherungsSchreiber.Create(AStream: TStream;
  AKapazitaet: Integer = 65536);
begin
  inherited Create;
  FStream := AStream;
  FOwnsStream := False;
  Init(AKapazitaet);
end;

constructor TSicherungsSchreiber.CreateDatei(const ADateiname: string;
  AKapazitaet: Integer = 65536);
begin
  inherited Create;
  FStream := TFileStream.Create(ADateiname, fmCreate);
  FOwnsStream := True;
  Init(AKapazitaet);
end;

procedure TSicherungsSchreiber.Init(AKapazitaet: Integer);
begin
  if AKapazitaet < 4096 then
    AKapazitaet := 4096;
  FBufSize := AKapazitaet;
  SetLength(FBuffer, FBufSize);
  FBufLen := 0;
end;

destructor TSicherungsSchreiber.Destroy;
begin
  Schliesse;
  inherited Destroy;
end;

procedure TSicherungsSchreiber.Flush;
begin
  if FBufLen = 0 then Exit;
  if FStream = nil then
    raise Exception.Create('Sicherungsstrom ist nicht geoeffnet.');
  FStream.WriteBuffer(FBuffer[1], FBufLen);
  FBufLen := 0;
end;

procedure TSicherungsSchreiber.Schliesse;
begin
  Flush;
  if FOwnsStream and (FStream <> nil) then
  begin
    FStream.Free;
    FStream := nil;
    FOwnsStream := False;
  end;
end;

procedure TSicherungsSchreiber.Schreibe(const AText: AnsiString);
var
  Len: Integer;
begin
  Len := Length(AText);
  if Len = 0 then Exit;
  if Len >= FBufSize then
  begin
    Flush;
    FStream.WriteBuffer(AText[1], Len);
    Exit;
  end;
  if FBufLen + Len > FBufSize then
    Flush;
  Move(AText[1], FBuffer[FBufLen + 1], Len);
  Inc(FBufLen, Len);
end;

procedure TSicherungsSchreiber.SchreibeZeichen(AZeichen: AnsiChar);
begin
  if FBufLen >= FBufSize then
    Flush;
  FBuffer[FBufLen + 1] := AZeichen;
  Inc(FBufLen);
end;

procedure TSicherungsSchreiber.SchreibeFeld(const AText: AnsiString);
var
  Len: Integer;
begin
  Len := Length(AText);
  if Len + 1 > FBufSize then
  begin
    SchreibeZeichen(#$0F);
    Schreibe(AText);
    Exit;
  end;
  if FBufLen + Len + 1 > FBufSize then
    Flush;
  FBuffer[FBufLen + 1] := #$0F;
  if Len > 0 then
    Move(AText[1], FBuffer[FBufLen + 2], Len);
  Inc(FBufLen, Len + 1);
end;

procedure TSicherungsSchreiber.SchreibeZeile(const AText: AnsiString);
begin
  Schreibe(AText);
  SchreibeZeichen(#$0D);
  SchreibeZeichen(#$0A);
end;

procedure TSicherungsSchreiber.SchreibeFeldZeile(const AText: AnsiString);
begin
  SchreibeFeld(AText);
  SchreibeZeichen(#$0D);
  SchreibeZeichen(#$0A);
end;

end.
