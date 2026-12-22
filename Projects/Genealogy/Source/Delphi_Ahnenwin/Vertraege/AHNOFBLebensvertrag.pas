unit AHNOFBLebensvertrag;

interface

type
  TOFBLebensPerson = record
    Nummer: Integer;
    Name, Vornamen, Religion, Beruf, Hausname: AnsiString;
    Gebtag, Gebmonat, Gebjahr, Gebort: AnsiString;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufpat: AnsiString;
    Sttag, Stmonat, Stjahr, Stort: AnsiString;
  end;
  TOFBLebensOptionen = record
    MitVorname, MitGeburtsjahr, MitReligion, MitBeruf: Boolean;
    MitOrten, MitTaufpaten: Boolean;
  end;
  TOFBLebensVorbereiten = procedure of object;
  TOFBLebensLesen = procedure(ANummer: Integer;
    out APerson: TOFBLebensPerson) of object;
  TOFBVerweisLesen = function(ANummer: Integer; var AAlterIndex: AnsiString;
    out AVerweis: Integer): Boolean of object;

implementation

end.
