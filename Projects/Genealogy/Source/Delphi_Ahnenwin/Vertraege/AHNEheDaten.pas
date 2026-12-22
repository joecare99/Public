unit AHNEheDaten;

interface

type
  TAHNEheDatum = (aedKirchlich, aedStandesamt, aedTrennung);
  TEheQuellen = record
    Kirche, Standesamt, Scheidung: string;
  end;
  TEheSpiegelwerte = record
    Verbindung, HTag, HMonat, HJahr, HTrauzeugen, HQuelle, HOrt: string;
    SaTag, SaMonat, SaJahr, SaTrauzeugen, SaQuelle, SaOrt: string;
    SchTag, SchMonat, SchJahr, SchOrt, SchQuelle: string;
  end;
  TEheSpiegelwerteLesen = procedure(out AWerte: TEheSpiegelwerte) of object;

implementation

end.
