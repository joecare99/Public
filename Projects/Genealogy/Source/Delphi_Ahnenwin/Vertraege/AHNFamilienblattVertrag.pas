unit AHNFamilienblattVertrag;

interface

type
  TFamilienblattEheDaten = record
    Verbindung, HTag, HMonat, HJahr, HOrt, HTrauzeugen, HQuelle: string;
    SaTag, SaMonat, SaJahr, SaOrt, SaTrauzeugen, SaQuelle: string;
    SchTag, SchMonat, SchJahr, SchOrt, SchQuelle: string;
  end;
  TFamilienblattAdoptivPerson = record
    Vorhanden: Boolean;
    Name, Vornamen, Beruf: string;
  end;
  TFamilienblattAdoptivEltern = record
    Vater, Mutter: TFamilienblattAdoptivPerson;
  end;
  TFamilienblattAdoptivPersonen = array of TFamilienblattAdoptivPerson;
  TFamilienblattPersonKopf = record
    Name, Vornamen, ID, Religion, Beruf, Hausname, Geburtsjahr, Sterbejahr: string;
  end;
  TFamilienblattKopfOptionen = record
    ID, Religion, Beruf, Hausname, Datensatznummer: Boolean;
  end;
  TFamilienblattLebensdaten = record
    Gebtag, Gebmonat, Gebjahr, Gebort, Gebquelle: string;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufquelle, Taufpaten: string;
    Sttag, Stmonat, Stjahr, Stort, Stquelle, Todesursache, Alter: string;
    Begtag, Begmonat, Begjahr, Begort, Begquelle, Lebensort: string;
  end;
  TFamilienblattLebensOptionen = record
    Quellen, Taufpaten, Todesursachen, SterbeAlter: Boolean;
  end;
  TFamilienblattPersonZusatz = record
    Quelle, Schreibweisen: string;
  end;
  TFamilienblattVerwandtenKopf = record
    Nummer: Integer;
    Name, Vornamen, Religion, ID, Quelle, Schreibweisen, Beruf, Hausname: string;
  end;
  TFamilienblattVerwandtenOptionen = record
    Religion, ID, Datensatznummer, Quellen, Schreibweisen, Beruf, Hausname: Boolean;
  end;
  TFamilienblattOrtAktion = (foaGeburt, foaTaufe, foaTod, foaBestattung);
  TFamilienblattOrtVorbereiten = procedure(AArt: TFamilienblattOrtAktion;
    const AOrt: string) of object;
  TFamilienblattEhepartner = record
    Gefunden: Boolean;
    Partner, Vater, Mutter: TFamilienblattAdoptivPerson;
    Leben: TFamilienblattLebensdaten;
  end;
  TFamilienblattEhenBeginnen = function: Boolean of object;
  TFamilienblattEheLesen = function(out AEhe: TFamilienblattEheDaten;
    out APartner: TFamilienblattEhepartner): Boolean of object;
  TFamilienblattEheWeiter = procedure of object;

implementation

end.
