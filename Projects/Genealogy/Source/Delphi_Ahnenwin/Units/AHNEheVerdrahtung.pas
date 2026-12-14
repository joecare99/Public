unit AHNEheVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur: Verdrahtung des Ehe-Tabs.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.

    Host   --> Titel-Rohdaten / Verbindungszeilen --> VM --> View
  View   --> senderloser IEheAktionen-Vertrag --> Host (BDE)

  Der Host kennt kein VM, das VM kennt keinen View. Die Datenbindung
  und die direkte Partnerauswahl werden separat vom Host angeschlossen.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNEhe, AHNEheVM;

procedure VerdrahteEheSignale(AHost: TForm1; AFrame: TEheFrame);

implementation

procedure VerdrahteEheSignale(AHost: TForm1; AFrame: TEheFrame);
var
  vm: TEheViewModel;
begin
  vm := TEheViewModel.Create(0);
  { Der View besitzt sein ViewModel; es kennt den View nicht. }
  AFrame.VerbindeViewModel(vm);
  { Host -> VM: nur Rohdaten. Das VM trägt sich beim Abonnieren ein und in
    Destroy wieder aus. }
  vm.AbonniereTitel(AHost.EheTitelEreignisse);
  vm.AbonniereZeilen(AHost.EheZeilenEreignisse);
  { VM -> View: der fertige Titel und die Reparatur-Zeilen des Gitters. }
  vm.AktionTexte.Abonnieren(AFrame.ViewTitelAusfuehren);
  vm.AktionZeilen.Abonnieren(AFrame.ViewZeilenAusfuehren);
  { Die sechs Feld-Exits gehen direkt senderlos an den Host-Vertrag. }
  AFrame.SetzeEheAktionen(AHost);
end;

end.
