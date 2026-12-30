unit AHNListenFortschrittVertrag;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TListenwertEmpfaenger = procedure(const AWert: string) of object;
  TIDNummernAktion = (inaLoeschen, inaErsetzen, inaErgaenzen);
  TIDNummernFeld = (idfID, idfNummer);
  TIDNummernLesen = function(AFeld: TIDNummernFeld): string of object;
  TIDNummernRegel = function(Aktion: TIDNummernAktion;
    ALesen: TIDNummernLesen): string;
  TListenFortschritt = procedure(AWert: Integer) of object;

implementation

end.
