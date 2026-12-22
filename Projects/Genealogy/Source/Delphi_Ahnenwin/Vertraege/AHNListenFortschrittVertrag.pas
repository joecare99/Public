unit AHNListenFortschrittVertrag;

interface

type
  TListenwertEmpfaenger = procedure(const AWert: string) of object;
  TIDNummernAktion = (inaLoeschen, inaErsetzen, inaErgaenzen);
  TListenFortschritt = procedure(AWert: Integer) of object;

implementation

end.
