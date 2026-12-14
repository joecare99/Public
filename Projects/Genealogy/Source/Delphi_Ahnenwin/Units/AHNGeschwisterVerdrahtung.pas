unit AHNGeschwisterVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 6: Verdrahtung des Geschwister-Tabs.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host ruft nur diese Prozedur und weiss nicht, dass es ein ViewModel
  gibt; das ViewModel erhaelt den View nie zu Gesicht.

    Host -> Titel-/Zeilen-/Leer-Meldungen -> VM -> Aktionen -> View
    Host -> Geometrie-Meldungen         -> VM -> Aktionen -> View
     View -> senderloser IGeschwisterAktionen-Vertrag -> Host

  Der Host kennt nur seine eigenen Listen; die Auswahl wird direkt ueber
  IGeschwisterAktionen angeschlossen. Verheiratet wird in TForm1.FormCreate,
  nachdem alle Listen entstanden sind.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNGeschwister, AHNGeschwisterVM;

procedure VerdrahteGeschwisterSignale(AHost: TForm1; AFrame: TGeschwisterFrame);

implementation

procedure VerdrahteGeschwisterSignale(AHost: TForm1; AFrame: TGeschwisterFrame);
var
  vm: TGeschwisterViewModel;
begin
  vm := TGeschwisterViewModel.Create(0);
  { Der View besitzt sein ViewModel. Es kennt den View nicht und meldet
    Titel, Zeilen und Geometrie nur ueber seine Aktionslisten. }
  AFrame.VerbindeViewModel(vm);
  { Der Host meldet alles nur ueber seine eigenen Listen; das VM traegt
    sich beim Abonnieren ein und in Destroy wieder aus. }
  vm.AbonniereTitel(AHost.GeschwisterTitelEreignisse);
  vm.AbonniereLeeren(AHost.GeschwisterLeerenEreignisse);
  vm.AbonniereZeilen(AHost.GeschwisterZeilenEreignisse);
  vm.AbonniereSkalieren(AHost.GeschwisterSkalierenEreignisse);
  vm.AbonniereZeilenhoehe(AHost.GeschwisterZeilenhoeheEreignisse);
  vm.AbonniereSpaltenbreiten(AHost.GeschwisterSpaltenbreitenEreignisse);
  { Die Auswahlaktion geht direkt an den Host, ohne Sender oder VM-Kette. }
  AFrame.SetzeGeschwisterAktionen(AHost);
end;

end.
