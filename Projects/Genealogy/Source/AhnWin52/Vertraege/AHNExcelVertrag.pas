unit AHNExcelVertrag;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TExcelPersonenfeld = (expNummer, expVater, expMutter, expName, expVornamen,
    expRufname, expGeschlecht, expReligion, expBeruf, expGebtag, expGebmonat,
    expGebjahr, expGebort, expTauftag, expTaufmonat, expTaufjahr, expTaufort,
    expTaufpat, expLebensort, expSttag, expStmonat, expStjahr, expStort,
    expTodesurs, expBegtag, expBegmonat, expBegjahr, expBegort, expQuelle,
    expQuelleg, expQuellet, expQuelles, expQuelleb, expLebt, expNamex, expIDNR,
    expKistat, expHausname, expAdr1, expAdr2, expPLZ, expOrt, expAdrzus, expAlter);
  TExcelPersonenfeldLesen = function(AFeld: TExcelPersonenfeld): string of object;
  TExcelEhefeld = (exeVerbindung, exePartnerName, exePartnerVornamen,
    exePartnerNummer, exeHtag, exeHmonat, exeHjahr, exeHort, exeTrauz,
    exeSatag, exeSamonat, exeSajahr, exeSaort, exeSatrauz, exeSchtag,
    exeSchmonat, exeSchjahr, exeSchort);
  TExcelEhefeldLesen = function(AFeld: TExcelEhefeld): string of object;
  TExcelPartnerVorhanden = function: Boolean of object;
  TExcelPruefen = function: Boolean of object;
  TExcelBewegen = procedure of object;
  TExcelDatenzugriff = record
    PersonAmEnde: TExcelPruefen;
    PersonHatNummer: TExcelPruefen;
    NaechstePerson: TExcelBewegen;
    PersonenfeldLesen: TExcelPersonenfeldLesen;
    ErsteEhe: TExcelPruefen;
    EheHatNummer: TExcelPruefen;
    NaechsteEhe: TExcelPruefen;
    EhefeldLesen: TExcelEhefeldLesen;
    PartnerVorhanden: TExcelPartnerVorhanden;
  end;

implementation

end.
