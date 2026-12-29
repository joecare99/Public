unit AHNGrafikErmittlungSitzung;

interface

uses Graphics, AHNGrafikLayoutSitzung, AHNNachfahrenGrafikQuelle,
  AHNVorfahrenGrafikQuelle;

type
  TGrafikErmittlungZustand = record
    Layout: TGrafikLayoutZustand;
    WunschGenerationen, Generation, Jahresfilter, Verschiedene: Integer;
    Verschiebung: Extended;
    Gefunden, Erfolgreich: Boolean;
  end;

procedure ErmittleNachfahrenInSitzung(ACanvas: TCanvas;
  AQuelle: TNachfahrenGrafikQuelle; var AZustand: TGrafikErmittlungZustand);
procedure ErmittleVorfahrenInSitzung(AQuelle: TVorfahrenGrafikQuelle;
  AAnzeigeAktualisieren: Boolean; var AZustand: TGrafikErmittlungZustand);

implementation

uses AHNGrafikErmittlungDienst, AHNGrafikVorbereitungModell,
  AHNNachfahrenGrafikModell, AHNVorfahrenGrafikModell;

procedure ErmittleNachfahrenInSitzung(ACanvas: TCanvas;
  AQuelle: TNachfahrenGrafikQuelle; var AZustand: TGrafikErmittlungZustand);
var
  Optionen: TNachfahrenGrafikOptionen;
  Ergebnis: TNachfahrenSitzungErgebnis;
begin
  AZustand.Erfolgreich := False;
  AZustand.Gefunden := False;
  AZustand.Layout.Zeichnen.Skala := 0;
  AZustand.Layout.TextAnzahl := 0;
  AZustand.Layout.Zeichnen.Masse.Textzeilen := 0;
  AZustand.Layout.Zeichnen.Anzahl := 0;
  AZustand.Layout.Zeichnen.MaxX := 0;
  Optionen.Proband := AZustand.Layout.Zeichnen.Proband;
  Optionen.Generationen := AZustand.WunschGenerationen;
  Optionen.Modus := AZustand.Layout.Modus;
  Optionen.MitBild := AZustand.Layout.Zeichnen.MitBild;
  ErmittleNachfahrenSitzung(AZustand.Layout.Zeichnen.RasterA^,
    AZustand.Layout.Zeichnen.RasterB^, AZustand.Layout.Zeichnen.Personen, AZustand.Layout.QuellX^,
    AZustand.Layout.QuellY^, AZustand.Layout.TextSlots, AQuelle,
    ACanvas, Optionen, AZustand.Jahresfilter,
    AZustand.Layout.Zeichnen.GrafikSkala, AZustand.Layout.Zeichnen.Masse.BoxBreite,
    Ergebnis);
  AZustand.Layout.Zeichnen.Masse.BoxBreite := Ergebnis.Kastenbreite;
  AZustand.Layout.Zeichnen.Masse.AbstandX := Ergebnis.AbstandX;
  AZustand.Layout.Zeichnen.Masse.AbstandY := Ergebnis.AbstandY;
  AZustand.Gefunden := Ergebnis.Gefunden;
  AZustand.Erfolgreich := True;
  if not Ergebnis.Gefunden then Exit;
  AZustand.Layout.Zeichnen.Masse.Zeilenhoehe := Ergebnis.Zeilenhoehe;
  AZustand.Layout.Zeichnen.Masse.RandY := Ergebnis.SchrittX;
  AZustand.Layout.Zeichnen.Masse.RandX := Ergebnis.SchrittY;
  AZustand.Generation := Ergebnis.Grafik.Generation;
  AZustand.Layout.Zeichnen.Anzahl := Ergebnis.Grafik.NaechsteZeile;
  AZustand.Layout.Zeichnen.MaxX := Ergebnis.Grafik.MaxSpalte;
  AZustand.Layout.Zeichnen.Generationen := Ergebnis.AnzeigeGenerationen;
end;

procedure ErmittleVorfahrenInSitzung(AQuelle: TVorfahrenGrafikQuelle;
  AAnzeigeAktualisieren: Boolean; var AZustand: TGrafikErmittlungZustand);
var
  Optionen: TVorfahrenGrafikOptionen;
  Ergebnis: TVorfahrenSitzungErgebnis;
begin
  AZustand.Erfolgreich := False;
  AZustand.Gefunden := False;
  AZustand.Layout.Zeichnen.MaxX := 0;
  AZustand.Layout.Zeichnen.MaxY := 0;
  AZustand.Layout.Zeichnen.Masse.BoxBreite := BerechneGrafikStartbreite(
    AZustand.Layout.Zeichnen.Masse.BoxBreite, AZustand.Layout.Zeichnen.MitBild);
  Optionen.Proband := AZustand.Layout.Zeichnen.Proband;
  Optionen.Generationen := AZustand.WunschGenerationen;
  Optionen.Verschiebung := AZustand.Verschiebung;
  Optionen.Modus := AZustand.Layout.Modus;
  Optionen.MitBild := AZustand.Layout.Zeichnen.MitBild;
  ErmittleVorfahrenSitzung(AZustand.Layout.Zeichnen.RasterA^,
    AZustand.Layout.Zeichnen.RasterB^, AZustand.Layout.Zeichnen.Personen, AZustand.Layout.VorfahrenKoordinaten^,
    AQuelle, Optionen, AAnzeigeAktualisieren,
    AZustand.Layout.Zeichnen.Generationen, Ergebnis);
  AZustand.Generation := Ergebnis.Grafik.Generation;
  AZustand.Layout.Zeichnen.Anzahl := Ergebnis.Grafik.Anzahl;
  AZustand.Layout.Zeichnen.Generationen := Ergebnis.AnzeigeGenerationen;
  AZustand.Layout.Zeichnen.MaxY := Ergebnis.MaxY;
  AZustand.Verschiedene := Ergebnis.Grafik.Verschiedene;
  AZustand.Gefunden := Ergebnis.Gefunden;
  AZustand.Erfolgreich := True;
end;

end.
