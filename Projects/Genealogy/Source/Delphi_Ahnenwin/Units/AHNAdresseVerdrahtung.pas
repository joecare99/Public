unit AHNAdresseVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 4: Verdrahtung der Adresse.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host ruft nur diese Prozedur und weiss nicht, dass es ein ViewModel
  gibt; das ViewModel erhaelt den View nie zu Gesicht.

    Host -> Titelrohdaten -> VM -> Aktionstext -> View
    View -> Ort-Exit-Liste -> VM -> Aktionsliste -> Host

  Der Host kennt nur seine eigene Titel-Liste und seinen eigenen
  BDE-Exit-Handler. Die Datenbindung (DataSource1/DataFields) bleibt wie
  zuvor eine ausdrueckliche Injektion des Hosts.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNAdresse, AHNAdresseVM;

procedure VerdrahteAdresseSignale(AHost: TForm1; AFrame: TAdresseFrame);

implementation

procedure VerdrahteAdresseSignale(AHost: TForm1; AFrame: TAdresseFrame);
var
  vm: TAdresseViewModel;
begin
  vm := TAdresseViewModel.Create(0);
  { Der View besitzt sein ViewModel. Es kennt den View nicht und meldet
    den Titel nur ueber seine Aktionsliste. }
  AFrame.VerbindeViewModel(vm);
  { Der Host meldet die Titel-Rohdaten nur ueber seine eigene Liste; das VM
    trägt sich beim Abonnieren ein und in Destroy wieder aus. }
  vm.AbonniereTitel(AHost.AdresseTitelEreignisse);
  { Gegenrichtung: der View meldet den Ort-Exit, das VM gibt ihn an seine
    Aktionsliste weiter, auf der der Host ComboBox4Exit registriert. }
  vm.AbonniereOrtExit(AFrame.OrtExitEreignisse);
  vm.AktionOrtExits.Abonnieren(AHost.ComboBox4Exit);
end;

end.
