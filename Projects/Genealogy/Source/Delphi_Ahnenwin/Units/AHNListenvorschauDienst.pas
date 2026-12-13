unit AHNListenvorschauDienst;

interface

uses DB;

type
  TListenvorschauSchritt = procedure of object;
  TListendatenQuelle = function: TDataSet of object;
  TListenberichtEinrichten = procedure(ADataSet: TDataSet;
    const ATitel, AUntertitel: string) of object;

procedure ListenvorschauVorbereiten(const ATitel, AUntertitel: string;
  ADatenZurBindung: TListendatenQuelle;
  AVorschauWerkzeuge, ABerichtStandard, AVorschauStandard: TListenvorschauSchritt;
  ABerichtEinrichten: TListenberichtEinrichten;
  ADatenOeffnen: TListenvorschauSchritt);

implementation

procedure ListenvorschauVorbereiten(const ATitel, AUntertitel: string;
  ADatenZurBindung: TListendatenQuelle;
  AVorschauWerkzeuge, ABerichtStandard, AVorschauStandard: TListenvorschauSchritt;
  ABerichtEinrichten: TListenberichtEinrichten;
  ADatenOeffnen: TListenvorschauSchritt);
var
  daten: TDataSet;
begin
  { Erst die bisherige Datenquelle schliessen, dann die Views konfigurieren
    und binden. Bei einem Fehler wird die Liste nicht vorzeitig geoeffnet. }
  daten := ADatenZurBindung;
  AVorschauWerkzeuge;
  ABerichtStandard;
  AVorschauStandard;
  ABerichtEinrichten(daten, ATitel, AUntertitel);
  ADatenOeffnen;
end;

end.
