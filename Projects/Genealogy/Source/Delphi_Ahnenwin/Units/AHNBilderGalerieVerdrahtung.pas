unit AHNBilderGalerieVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 7: Verdrahtung der Bildergalerie.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host meldet Kontext und Verlassen nur ueber seine eigenen Listen und
  weiss nicht, dass es ein ViewModel gibt; das ViewModel erhaelt den View
  nie zu Gesicht. Verheiratet wird in TForm1.FormCreate, nachdem alle
  Listen entstanden sind.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNBilderGalerie, AHNBilderGalerieVM;

procedure VerdrahteBilderGalerieSignale(AHost: TForm1;
  AFrame: TBilderGalerieFrame);

implementation

procedure VerdrahteBilderGalerieSignale(AHost: TForm1;
  AFrame: TBilderGalerieFrame);
var
  vm: TBilderGalerieViewModel;
begin
  vm := TBilderGalerieViewModel.Create(0);
  { Der View besitzt sein ViewModel; es kennt den View nicht. }
  AFrame.VerbindeViewModel(vm);
  { Der Host meldet nur ueber seine eigenen Listen. }
  vm.AbonniereKontext(AHost.GalerieKontextEreignisse);
  vm.AbonniereVerlassen(AHost.GalerieVerlassenEreignisse);
  { Der Klick kommt vom View. }
  vm.AbonniereKlick(AFrame.KlickEreignisse);
  { Gegenrichtung: Frage und Image1-Refresh gehen an den Host. }
  vm.AktionFrage.Abonnieren(AHost.GalerieTauschBestaetigen);
  vm.AktionAnzeige.Abonnieren(AHost.GalerieTauschAbgeschlossen);
end;

end.
