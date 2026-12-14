unit AHNListenvorschauVM;

interface

uses AHNListenvorschauDienst;

procedure ListenberichtVorbereiten(const ATitel, AUntertitel: string;
  ADatenZurBindung: TListendatenQuelle;
  AVorschauWerkzeuge, ABerichtStandard, AVorschaustandard: TListenvorschauSchritt;
  ABerichtEinrichten: TListenberichtEinrichten;
  ADatenOeffnen: TListenvorschauSchritt);
procedure ListenberichtStandardWiederherstellen(ABerichtStandard,
  AVorschaustandard: TListenvorschauSchritt);

implementation

procedure ListenberichtVorbereiten(const ATitel, AUntertitel: string;
  ADatenZurBindung: TListendatenQuelle;
  AVorschauWerkzeuge, ABerichtStandard, AVorschaustandard: TListenvorschauSchritt;
  ABerichtEinrichten: TListenberichtEinrichten;
  ADatenOeffnen: TListenvorschauSchritt);
begin
  ListenvorschauVorbereiten(ATitel, AUntertitel, ADatenZurBindung,
    AVorschauWerkzeuge, ABerichtStandard, AVorschaustandard,
    ABerichtEinrichten, ADatenOeffnen);
end;

procedure ListenberichtStandardWiederherstellen(ABerichtStandard,
  AVorschaustandard: TListenvorschauSchritt);
begin
  ABerichtStandard;
  AVorschaustandard;
end;

end.
