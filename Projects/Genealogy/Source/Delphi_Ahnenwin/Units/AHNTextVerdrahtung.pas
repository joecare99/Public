unit AHNTextVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 5: Verdrahtung des Text-Tabs.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host ruft nur diese Prozedur und weiss nicht, dass es ein ViewModel
  gibt; das ViewModel erhaelt den View nie zu Gesicht.

    Host -> Titelrohdaten  -> VM -> Aktionstext -> View
    View -> Memo-Exit-Liste -> VM -> Aktionsliste -> Host

  Der Host kennt nur seine eigene Titel-Liste und seinen eigenen
  BDE-Speicher-Handler. Die Datenbindung (DataSource1/DataField) bleibt wie
  zuvor eine ausdrueckliche Injektion des Hosts.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNText, AHNTextVM;

procedure VerdrahteTextSignale(AHost: TForm1; AFrame: TTextFrame);

implementation

procedure VerdrahteTextSignale(AHost: TForm1; AFrame: TTextFrame);
var
  vm: TTextViewModel;
begin
  vm := TTextViewModel.Create(0);
  { Der View besitzt sein ViewModel. Es kennt den View nicht und meldet
    den Titel nur ueber seine Aktionsliste. }
  AFrame.VerbindeViewModel(vm);
  { Der Host meldet die Titel-Rohdaten nur ueber seine eigene Liste; das VM
    traegt sich beim Abonnieren ein und in Destroy wieder aus. }
  vm.AbonniereTitel(AHost.TextTitelEreignisse);
  { Gegenrichtung: der View meldet den Memo-Exit, das VM gibt ihn an seine
    Aktionsliste weiter, auf der der Host TextMemoVerlassen registriert. }
  vm.AbonniereMemoExit(AFrame.MemoExitEreignisse);
  vm.AktionMemoExits.Abonnieren(AHost.TextMemoVerlassen);
end;

end.
