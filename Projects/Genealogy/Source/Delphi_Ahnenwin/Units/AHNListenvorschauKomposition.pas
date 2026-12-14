unit AHNListenvorschauKomposition;

interface

procedure ListenberichtVorbereiten(const ATitel, AUntertitel: string);
procedure ListenberichtStandardWiederherstellen;

implementation

uses
  AHNDatenmodul, AHNZentralerBericht, AHNDruckvorschau,
  AHNListenvorschauVM;

procedure ListenberichtVorbereiten(const ATitel, AUntertitel: string);
begin
  AHNListenvorschauVM.ListenberichtVorbereiten(ATitel, AUntertitel,
    DataModule2.ListenberichtDatenZurBindung, Form16.ZeigeListenwerkzeuge,
    Form15.SetzeBerichtstandard, Form16.SetzeVorschaustandard,
    Form15.RichteListenberichtEin, DataModule2.OeffneListenberichtDaten);
end;

procedure ListenberichtStandardWiederherstellen;
begin
  AHNListenvorschauVM.ListenberichtStandardWiederherstellen(
    Form15.SetzeBerichtstandard, Form16.SetzeVorschaustandard);
end;

end.
