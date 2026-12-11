unit AHNSucheVerdrahtung;

{-------------------------------------------------------------------------------
  W3-Zielarchitektur, Schritt 1: Verdrahtung der Suche.

  Diese Unit ist die einzige Stelle, die Host, ViewModel und View kennt.
  Der Host ruft nur diese Prozedur und weiss nicht, dass es ein ViewModel
  gibt; das ViewModel erhaelt den View nie zu Gesicht.

  Schritt 1 uebertraegt nur die Grid-Fokus-Aktion auf die Ereigniskette.
  Titel, Datenbindung und Doppelklick laufen zunaechst weiter ueber die
  bisherigen Host-Wrapper und sind als Ablaufschuld dokumentiert.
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
    View nicht und meldet nur Aktionen ueber OnAktion. }
  AFrame.VerbindeViewModel(vm);
  { Der Host meldet Zustandsaenderungen nur ueber sein eigenes Ereignis. }
  AHost.OnSucheZustand := vm.ZustandGeaendert;
end;

end.
