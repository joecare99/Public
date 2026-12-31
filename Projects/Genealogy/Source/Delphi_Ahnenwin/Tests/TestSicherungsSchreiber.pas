unit TestSicherungsSchreiber;

{ W2 DUnit-Gates fuer den gepufferten .hej-Ausgabestrom
  (TSicherungsSchreiber). Reine Unit-Tests ohne BDE und ohne Formular:
  Feldtrenner, Zeilenende, Puffergrenzen, Direktschreiben grosser Felder
  und das Schliessen werden bytegenau geprueft. Der echte BDE-/Golden-
  Fall samt Wiederherstellungs-Roundtrip liegt in AHNGoldenTests.dpr und
  wird ebenfalls ueber tests.cmd ausgefuehrt. }

interface

uses
  SysUtils, Classes, Windows, TestFramework, AHNSicherungStream;

type
  TSicherungsSchreiberTests = class(TTestCase)
  private
    function StreamText(AStream: TMemoryStream): AnsiString;
  published
    procedure TestFeldPraefixUndZeilenende;
    procedure TestFeldZeile;
    procedure TestLeereEingaben;
    procedure TestPufferGrenzeGefuellt;
    procedure TestGrossesFeldWirdDirektGeschrieben;
    procedure TestGrosserTextWirdDirektGeschrieben;
    procedure TestKleineKapazitaetBleibtKonsistent;
    procedure TestSchliesseIstIdempotent;
    procedure TestDateischreiberSchliesstDatei;
  end;

implementation

function TSicherungsSchreiberTests.StreamText(AStream: TMemoryStream): AnsiString;
begin
  SetString(Result, PChar(AStream.Memory), AStream.Size);
end;

procedure TSicherungsSchreiberTests.TestFeldPraefixUndZeilenende;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.Schreibe('AB');
      Schreiber.SchreibeFeld('CD');
      Schreiber.SchreibeZeile('EF');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(string('AB' + #$0F + 'CD' + 'EF' + #$0D + #$0A),
      string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestFeldZeile;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.SchreibeFeldZeile('X');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(string(#$0F + 'X' + #$0D + #$0A), string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestLeereEingaben;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.Schreibe('');
      Schreiber.SchreibeFeld('');
      Schreiber.SchreibeZeile('');
      Schreiber.SchreibeFeldZeile('');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    { Leerer Text ist ein No-Op; SchreibeFeld schreibt nur den Trenner,
      SchreibeZeile nur das Zeilenende. }
    CheckEquals(string(#$0F + #$0D + #$0A + #$0F + #$0D + #$0A),
      string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestPufferGrenzeGefuellt;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  I: Integer;
begin
  { Der Puffer fasst hier 4096 Bytes (das Minimum). Zeichen werden
    gepuffert; der 4097. loest den Flush aus, ohne Bytes zu verlieren. }
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream, 4096);
    try
      for I := 1 to 4096 do
        Schreiber.SchreibeZeichen('x');
      CheckEquals(0, Stream.Size, 'voller Puffer wird noch nicht geschrieben');
      Schreiber.SchreibeZeichen('y');
      CheckEquals(4096, Stream.Size, 'Flush beim ersten Zeichen nach Vollstand');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(4097, Stream.Size);
    CheckEquals(string(StringOfChar('x', 4096) + 'y'),
      string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestGrossesFeldWirdDirektGeschrieben;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
  I: Integer;
begin
  { Ein Feld laenger als der Puffer umgeht den Puffer: erst der Trenner,
    dann der Text als Direktschreibvorgang. }
  Stream := TMemoryStream.Create;
  try
    SetLength(Text, 5000);
    for I := 1 to Length(Text) do
      Text[I] := 'k';
    Schreiber := TSicherungsSchreiber.Create(Stream, 4096);
    try
      Schreiber.SchreibeFeld(Text);
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(5001, Stream.Size);
    CheckEquals(string(#$0F + Text), string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestGrosserTextWirdDirektGeschrieben;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
  I: Integer;
begin
  { Ein Text von mindestens Pufferlaenge wird direkt in den Stream
    geschrieben und geht dem Puffer nicht verloren. }
  Stream := TMemoryStream.Create;
  try
    SetLength(Text, 4096);
    for I := 1 to Length(Text) do
      Text[I] := 'g';
    Schreiber := TSicherungsSchreiber.Create(Stream, 4096);
    try
      Schreiber.Schreibe(Text);
      Schreiber.SchreibeZeile('');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(string(Text + #$0D + #$0A), string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestKleineKapazitaetBleibtKonsistent;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
  I: Integer;
begin
  { Kapazitaeten unter dem Minimum werden auf 4096 angehoben; auch mit
    uebergebenem Wert 1 bleiben Feldgrenzen und Pufferung konsistent. }
  Stream := TMemoryStream.Create;
  try
    SetLength(Text, 8192);
    for I := 1 to Length(Text) do
      Text[I] := AnsiChar(48 + (I mod 10));
    Schreiber := TSicherungsSchreiber.Create(Stream, 1);
    try
      Schreiber.SchreibeFeldZeile(Text);
      Schreiber.SchreibeFeld('ende');
      Schreiber.Schliesse;
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(string(#$0F + Text + #$0D + #$0A + #$0F + 'ende'),
      string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestSchliesseIstIdempotent;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.SchreibeZeile('zeile');
      Schreiber.Schliesse;
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    CheckEquals(string('zeile' + #$0D + #$0A), string(StreamText(Stream)));
  finally
    Stream.Free;
  end;
end;

procedure TSicherungsSchreiberTests.TestDateischreiberSchliesstDatei;
var
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Gelesen: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
begin
  Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
    'ahn', 0, Dateiname) <> 0);
  try
    Schreiber := TSicherungsSchreiber.CreateDatei(Dateiname);
    try
      Schreiber.SchreibeFeldZeile('datei');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    Gelesen := TMemoryStream.Create;
    try
      Gelesen.LoadFromFile(Dateiname);
      SetString(Text, PChar(Gelesen.Memory), Gelesen.Size);
    finally
      Gelesen.Free;
    end;
    CheckEquals(string(#$0F + 'datei' + #$0D + #$0A), string(Text));
  finally
    SysUtils.DeleteFile(Dateiname);
  end;
end;

initialization
  RegisterTest(TSicherungsSchreiberTests.Suite);
end.
