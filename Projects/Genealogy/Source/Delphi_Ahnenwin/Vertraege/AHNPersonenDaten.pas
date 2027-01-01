unit AHNPersonenDaten;

interface

uses AHNDatumsDaten;

type
  TAHNPersonenDatum = (apdGeburt, apdTaufe, apdTod, apdBeerdigung);
  TPersonenDatumLesen = procedure(ADatum: TAHNPersonenDatum;
    out ATeile: TAHNDatumsTeile) of object;
  TPersonenAltersdaten = record
    Geburt, Taufe, Tod: TAHNDatumsTeile;
  end;
  TPersonenalterBerechnen = function(const ADaten: TPersonenAltersdaten): string of object;
  TPersonenalterSpeichern = procedure(ABerechnen: TPersonenalterBerechnen) of object;
  TTaufortLesen = function: string of object;
  TTaufortKorrektur = function(ALesen: TTaufortLesen;
    out ANeuerOrt: string): Boolean;
  TPersonennummerVergabe = (pnvKeine, pnvReserve, pnvNeu);
  TPersonennummerVergaberegel = function(AHatReserve: Boolean;
    AReservierteNummer: Integer): TPersonennummerVergabe;
  TPersonennummerAktualisieren = procedure(AHatVornamen: Boolean;
    ARegel: TPersonennummerVergaberegel) of object;
  TPersonenEntwurfDaten = record
    Vater, Mutter: Integer;
    Name, Vornamen, Geschlecht, Religion, Beruf: string;
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufpat, Lebensort: string;
    Sttag, Stmonat, Stjahr, Stort, Todesurs: string;
    Begtag, Begmonat, Begjahr, Begort: string;
    Quelleg, Quellet, Quelles, Quelleb, Quelle: string;
    Lebt, Namex, IDNR, Kistat, Hausname, Rufname, Kommentar: string;
  end;

  TPersonenSuchfeld = (psfName, psfBeruf, psfHausname);
  TVerwandtenPerson = record
    Nummer: Integer;
    Name, Vornamen, Namex, Beruf, Lebensort, Gebort, Stort: string;
    Gebjahr, Taufjahr, Sterbejahr, Begjahr: string;
  end;
  TVerwandtenEmpfaenger = procedure(const APerson: TVerwandtenPerson) of object;
  TVerwandtenFilter = (vfAlle, vfNeffen, vfNichten);
  TPersonenSuchtreffer = record
    Nummer: Integer;
    Name, Vornamen, Gebjahr, Taufjahr, Stjahr: string;
  end;
  TPersonenfeldPruefen = function(const AWert: string): Boolean of object;
  TPersonennameUmwandeln = function(const AText: string): string;
  TPersonenSuchtrefferEmpfaenger =
    procedure(const ATreffer: TPersonenSuchtreffer) of object;
  TBeziehungsPersonEmpfaenger = procedure(ANummer: Integer;
    const AName, AVornamen: string) of object;
  TGeschwisterRohzeileEmpfaenger = procedure(AZeile, ANummer: Integer;
    const AName, AVorname, ANamex, ABeruf, ALebensort, AGebort, AStort,
    AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
    const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
    const AAktuell: AnsiString) of object;
  TVerwandtschaftsKetteEmpfaenger = procedure(ANummer: Integer;
    ADuplikatePruefen: Boolean) of object;
  TElterngeschwisterEmpfaenger = procedure(ANummer, AAusgeschlossen: Integer;
    const AGeschlecht: string; ADuplikatePruefen: Boolean) of object;

  TPartnersucheDaten = record
    Nummer: Integer;
    Name, Vornamen, Namex, Beruf, Lebensort, Gebort, Stort: string;
    Gebjahr, Taufjahr, Stjahr, Begjahr, SaJahr, Verbindung, HJahr: string;
  end;
  TPartnersucheEmpfaenger = procedure(const ADaten: TPartnersucheDaten) of object;
  TPartnersucheMannPruefen = function(const ASuche, AName,
    AGeschlecht: string): Boolean;
  TPartnersucheVornamePruefen = function(const ASuche, AVorname: string): Boolean;

  TElternPersonDaten = record
    Gefunden: Boolean;
    Nummer: Integer;
    Name, Vornamen, Namex, Geschlecht, Beruf, Lebensort, Gebort, Stort: string;
    Gebjahr, Taufjahr, Stjahr, Begjahr: string;
  end;
  TPersonenElternDaten = record
    Vater, Mutter, Adoptivvater, Adoptivmutter: TElternPersonDaten;
    AdoptivvaterNummer, AdoptivmutterNummer: Integer;
  end;
  TPersonenKindDaten = record
    Nummer, Vater, Mutter: Integer;
    Name, Vornamen, Namex, Beruf, Lebensort, Gebort, Stort: string;
    Gebjahr, Taufjahr, Stjahr, Begjahr: string;
  end;
  TPersonenKinder = array of TPersonenKindDaten;
  TPersonenPartnerNummern = array of Integer;
  TPersonenVerbindung = record
    Nummer: Integer;
    Gespeichert: Boolean;
    Name, Vornamen, Namex, Beruf, Lebensort, Gebort, Stort: string;
    Gebjahr, Taufjahr: string;
    Sttag, Stmonat, Stjahr, Begtag, Begmonat, Begjahr: string;
    Verbindungsart, Trennungsjahr, Heiratsjahr: string;
  end;
  TPersonenVerbindungen = array of TPersonenVerbindung;

  TPersonenBezug = record
    Nummer: Integer;
    Geschlecht: string;
    VaterNummer: Integer;
    MutterNummer: Integer;
  end;
  TPersonenAenderungArt = (paaElternverweis, paaPartnerverbindung);
  TPersonenElternfeld = (pefVater, pefMutter);
  TPersonenAenderung = record
    Art: TPersonenAenderungArt;
    PersonNummer: Integer;
    Elternfeld: TPersonenElternfeld;
    Wert: Integer;
    PartnerNummer: Integer;
    Verbindungsart: string;
  end;
  TPersonenAenderungen = array of TPersonenAenderung;
  TPersonenPlanErzeugen = function(ANeuePersonNummer: Integer):
    TPersonenAenderungen of object;
  TPersonenWiederhergestellt = procedure of object;
  TKindElternZuordnung = record
    Setzen: Boolean;
    Vater, Mutter: Integer;
  end;
  TSuchtrefferKindEltern = function(const AGeschlecht: string;
    APerson, APartner: Integer): TKindElternZuordnung;
  TSuchtrefferElternfeld = function(const AGeschlecht: string): string;

implementation

end.
