unit AHNGrafikLayoutSitzung;

interface

uses Graphics, AHNGrafikTextQuelle, AHNGrafikZeichnenSitzung;

type
  TGrafikQuellKoordinaten = array[0..10499] of Integer;
  PGrafikQuellKoordinaten = ^TGrafikQuellKoordinaten;
  TGrafikVorfahrenKoordinaten = array[0..1020001] of Integer;
  PGrafikVorfahrenKoordinaten = ^TGrafikVorfahrenKoordinaten;
  TGrafikTextSlots = array[0..19] of AnsiString;

  TGrafikLayoutZustand = record
    Zeichnen: TGrafikZeichnenZustand;
    QuellX, QuellY: PGrafikQuellKoordinaten;
    VorfahrenKoordinaten: PGrafikVorfahrenKoordinaten;
    TextSlots: TGrafikTextSlots;
    Modus, Schrift: AnsiString;
    Religion, Beruf, Hausname: Boolean;
    Zusatzbreite, TextAnzahl: Integer;
    Zentriert: Boolean;
    LueckenHalbspalten: Integer;
  end;

procedure BereiteGrafikSitzungVor(AAusgabe, AVorschau, ADrucker: TCanvas;
  AQuelle: TGrafikTextQuelle; AVorfahren, AVertikal, IstVorschau: Boolean;
  AScrollX, AScrollY: Integer; var AZustand: TGrafikLayoutZustand);

implementation

uses AHNGrafikVorbereitungModell, AHNGrafikVorbereitungDienst,
  AHNGrafikLayoutVorbereitung;

procedure BereiteGrafikSitzungVor(AAusgabe, AVorschau, ADrucker: TCanvas;
  AQuelle: TGrafikTextQuelle; AVorfahren, AVertikal, IstVorschau: Boolean;
  AScrollX, AScrollY: Integer; var AZustand: TGrafikLayoutZustand);
var
  CanvasOptionen: TGrafikVorbereitungOptionen;
  Masse: TGrafikVorbereitungMasse;
  Optionen: TGrafikLayoutOptionen;
begin
  CanvasOptionen.Skala := AZustand.Zeichnen.GrafikSkala;
  CanvasOptionen.Zusatzbreite := AZustand.Zusatzbreite;
  CanvasOptionen.Vorfahren := AVorfahren;
  CanvasOptionen.Vertikal := AVertikal;
  CanvasOptionen.Vorschau := IstVorschau;
  CanvasOptionen.MitBild := AZustand.Zeichnen.MitBild;
  AZustand.Zeichnen.Masse.ScrollX := 0;
  AZustand.Zeichnen.Masse.ScrollY := 0;
  if IstVorschau then
  begin
    AZustand.Zeichnen.Masse.ScrollX := AScrollX;
    AZustand.Zeichnen.Masse.ScrollY := AScrollY;
  end;
  AZustand.Zeichnen.Masse.Einzug := 0;
  AZustand.Zeichnen.Masse.Textzeilen := 0;
  BereiteGrafikCanvas(AAusgabe, AVorschau, ADrucker, CanvasOptionen,
    Masse, AZustand.Zeichnen.Masse.Zeilenhoehe);
  AZustand.Zeichnen.Masse.RandY := Masse.SchrittX;
  AZustand.Zeichnen.Masse.RandX := Masse.SchrittY;
  AZustand.Zeichnen.Masse.AbstandX := Masse.AbstandX;
  AZustand.Zeichnen.Masse.AbstandY := Masse.AbstandY;
  AZustand.Zeichnen.Masse.BoxBreite := Masse.Kastenbreite;
  AZustand.Zeichnen.Skala := Masse.Faktor;
  Optionen.Text.Modus := AZustand.Modus;
  Optionen.Text.Schrift := AZustand.Schrift;
  Optionen.Text.Religion := AZustand.Religion;
  Optionen.Text.Beruf := AZustand.Beruf;
  Optionen.Text.Hausname := AZustand.Hausname;
  Optionen.Text.Breite := Masse.Kastenbreite;
  Optionen.Text.Skala := Masse.Faktor;
  Optionen.Text.Folgezeilen := 0;
  Optionen.Vertikal := AVertikal;
  Optionen.MitBild := AZustand.Zeichnen.MitBild;
  Optionen.Generationen := AZustand.Zeichnen.Generationen;
  Optionen.Anzahl := AZustand.Zeichnen.Anzahl;
  Optionen.Zeilenhoehe := AZustand.Zeichnen.Masse.Zeilenhoehe;
  Optionen.Zentriert := AZustand.Zentriert;
  Optionen.LueckenHalbspalten := AZustand.LueckenHalbspalten;
  if AVorfahren then
  begin
    if AVertikal then Optionen.Text.Folgezeilen := 13
    else Optionen.Text.Folgezeilen := 19;
    BereiteVorfahrenLayoutVor(AZustand.Zeichnen.RasterA^, AZustand.Zeichnen.Texte,
      AZustand.VorfahrenKoordinaten^, AQuelle, AAusgabe, Optionen,
      AZustand.TextSlots, AZustand.TextAnzahl,
      AZustand.Zeichnen.Masse.Textzeilen, AZustand.Zeichnen.Masse.Einzug,
      AZustand.Zeichnen.RasterMaximum);
  end
  else
    BereiteNachfahrenLayoutVor(AZustand.Zeichnen.RasterA^, AZustand.Zeichnen.Texte, AZustand.Zeichnen.Personen, AZustand.QuellX^,
      AZustand.QuellY^, AQuelle, AAusgabe, Optionen, AZustand.TextSlots,
      AZustand.TextAnzahl, AZustand.Zeichnen.Masse.Textzeilen,
      AZustand.Zeichnen.Masse.Einzug, AZustand.Zeichnen.RasterMaximum,
      AZustand.Zeichnen.MaxY);
end;

end.
