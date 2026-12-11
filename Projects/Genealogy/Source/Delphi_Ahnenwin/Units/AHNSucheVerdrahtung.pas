unit AHNSucheVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur: Verdrahtung der Suche.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host ruft nur diese Prozedur und weiss nicht, dass es ein ViewModel
  gibt; das ViewModel erhaelt den View nie zu Gesicht.

  Schritt 1: Grid-Fokus per Ereigniskette.
  Schritt 2: Abonnentenlisten statt 1:1-Events, Abbestellung vor Deaktivierung.
  Schritt 3: Titel, Datenquelle und Doppelklick ebenfalls ueber die Listen:

    Host -> Titel-/Quellenliste  -> VM -> Aktionslisten -> View
    View -> Doppelklickliste     -> VM -> Aktionsliste  -> Host

  Der Host kennt nur seine eigenen Listen und seinen eigenen BDE-Handler.
-------------------------------------------------------------------------------}

interface

uses
  AHNHauptfenster, AHNSuche, AHNSucheVM;

procedure VerdrahteSucheSignale(AHost: TForm1; AFrame: TSucheFrame);

implementation

procedure VerdrahteSucheSignale(AHost: TForm1; AFrame: TSucheFrame);
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  { Der View besitzt sein ViewModel. Er kennt es; das ViewModel kennt den
    View nicht und meldet nur Aktionen ueber seine Abonnentenlisten. }
  AFrame.VerbindeViewModel(vm);
  { Der Host meldet Zustandsaenderungen, Titel-Rohdaten und die Datenquelle
    nur ueber seine eigenen Listen. Das ViewModel trägt sich beim
    Abonnieren ein und in Destroy wieder aus. }
  vm.AbonniereZustand(AHost.SucheZustandEreignisse);
  vm.AbonniereTitel(AHost.SucheTitelEreignisse);
  vm.AbonniereQuelle(AHost.SucheQuellenEreignisse);
  { Gegenrichtung: der View meldet den Doppelklick, das VM gibt ihn an
    seine Aktionsliste weiter, auf der der Host seinen Handler registriert. }
  vm.AbonniereDoppelklick(AFrame.DoppelklickEreignisse);
  vm.AktionDoppelklicks.Abonnieren(AHost.DBGrid2DblClick);
end;

end.
