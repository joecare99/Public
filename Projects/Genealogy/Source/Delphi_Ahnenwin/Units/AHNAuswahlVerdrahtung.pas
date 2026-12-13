unit AHNAuswahlVerdrahtung;

{-------------------------------------------------------------------------------
  Bewusste Abweichung vom Original (2026-12-13): Verdrahtung des Auswahl-Tabs.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host ruft nur VerdrahteAuswahlSignale und weiss nicht, dass es ein
  ViewModel gibt; das ViewModel erhaelt den View nie zu Gesicht.

    Host -> TAuswahlAktivListe/Escape  -> VM -> Aktionen -> View
    View -> Such-/Nummer-/Tastenliste  -> VM -> Aktionen -> Host (BDE)

  Form3 bleibt unveraendert bestehen; nur der Tab-Pfad nutzt die Kette.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNAuswahl, AHNAuswahlVM;

procedure VerdrahteAuswahlSignale(AHost: TForm1; AFrame: TAuswahlFrame);

implementation

procedure VerdrahteAuswahlSignale(AHost: TForm1; AFrame: TAuswahlFrame);
var
  vm: TAuswahlViewModel;
begin
  vm := TAuswahlViewModel.Create(0);
  { Der View besitzt sein ViewModel. Es kennt den View nicht und meldet
    nur Aktionen ueber seine Abonnentenlisten. }
  AFrame.VerbindeViewModel(vm);
  { Host -> VM: Aktivierung und Escape. }
  vm.AbonniereAktiv(AHost.AuswahlAktivEreignisse);
  vm.AbonniereEscape(AHost.AuswahlEscapeEreignisse);
  { View -> VM: Suche, Uebernahme und Buchstabe. }
  vm.AbonniereSuche(AFrame.SuchEreignisse);
  vm.AbonniereNummer(AFrame.UebernahmeEreignisse);
  vm.AbonniereBuchstaben(AFrame.BuchstabenEreignisse);
  { VM -> Host: die BDE-Schritte des Originals bleiben beim Host. }
  vm.AktionSuchauftraege.Abonnieren(AHost.AuswahlPersonSuchen);
  vm.AktionUebernahmen.Abonnieren(AHost.AuswahlPersonOeffnen);
  vm.AktionBuchstaben.Abonnieren(AHost.AuswahlBuchstabe);
  vm.AktionEscape.Abonnieren(AHost.AuswahlZurueck);
end;

end.
