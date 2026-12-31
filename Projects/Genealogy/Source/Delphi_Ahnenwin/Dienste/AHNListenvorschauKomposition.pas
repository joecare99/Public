unit AHNListenvorschauKomposition;

interface

procedure ListenberichtVorbereiten(const ATitel, AUntertitel: string);
procedure ListenberichtStandardWiederherstellen;

implementation

uses
  AHNDatenmodul, AHNDruckvorschau;

procedure ListenberichtVorbereiten(const ATitel, AUntertitel: string);
begin
  DataModule2.AusgabeZeilenDataSet.Close;
  DruckvorschauForm.ZeigeListenwerkzeuge;
  DruckvorschauForm.SetzeVorschaustandard;
  DataModule2.OeffneListenberichtDaten;
end;

procedure ListenberichtStandardWiederherstellen;
begin
  DruckvorschauForm.SetzeVorschaustandard;
end;

end.
