unit AHNGrafikSpiegelSitzung;

interface

uses AHNVorfahrenSpiegelQuelle, AHNNachfahrenSpiegelQuelle;

type
  PPersonRecs = ^TPersonRecs;
  PNachfNodes = ^TNachfNodes;
  TSpiegelGenerationstexte = array[0..50] of AnsiString;
  PSpiegelGenerationstexte = ^TSpiegelGenerationstexte;
  TGrafikSpiegelZustand = record
    Personen: PPersonRecs;
    Knoten: PNachfNodes;
    Generationstexte: PSpiegelGenerationstexte;
    WunschGenerationen, Zeilenhoehe: Integer;
  end;

function ErmittleVorfahrenSpiegelInSitzung(AQuelle: TVorfahrenSpiegelQuelle;
  const AZustand: TGrafikSpiegelZustand; AStart, AGenerationen,
  AVerschiebung: Integer): Boolean;
procedure ErmittleNachfahrenSpiegelInSitzung(AQuelle: TNachfahrenSpiegelQuelle;
  var AZustand: TGrafikSpiegelZustand; AStart, AGenerationen: Integer;
  out AAngezeigteGenerationen, APersonen: Integer);

implementation

uses AHNVorfahrenSpiegelModell, AHNNachfahrenSpiegelModell;

function ErmittleVorfahrenSpiegelInSitzung(AQuelle: TVorfahrenSpiegelQuelle;
  const AZustand: TGrafikSpiegelZustand; AStart, AGenerationen,
  AVerschiebung: Integer): Boolean;
begin
  Result := ErmittleVorfahrenspiegel(AQuelle, AZustand.Personen^, AStart,
    AGenerationen, AVerschiebung);
end;

procedure ErmittleNachfahrenSpiegelInSitzung(AQuelle: TNachfahrenSpiegelQuelle;
  var AZustand: TGrafikSpiegelZustand; AStart, AGenerationen: Integer;
  out AAngezeigteGenerationen, APersonen: Integer);
begin
  AZustand.WunschGenerationen := AGenerationen;
  AZustand.Zeilenhoehe := 80;
  ErmittleNachfahrenspiegel(AQuelle, AZustand.Knoten^,
    AZustand.Generationstexte^, AStart, AGenerationen,
    AAngezeigteGenerationen, APersonen);
end;

end.
