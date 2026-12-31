unit AHNVerwandtschaftsTextDienst;

interface

uses Classes, AHNDatenmodul, AHNGrafikTextQuelle;

type
  TBDEGrafikTextQuelle = class(TGrafikTextQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure Standardindex; override;
    procedure Positioniere(ANummer: Integer); override;
    procedure ErstelleTexte(APartner: Integer; const AModus: AnsiString;
      AReligion, ABeruf, AHausname: Boolean; AZeilen: TStrings); override;
  end;

procedure ErstelleGrafiktexte(ADaten: TDataModule2; APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);

implementation

uses AHNVerwandtschaftsTextDaten, AHNVerwandtschaftsTextModell;

constructor TBDEGrafikTextQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDEGrafikTextQuelle.Positioniere(ANummer: Integer);
begin
  FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
end;

procedure TBDEGrafikTextQuelle.Standardindex;
begin
  FDaten.Sortiere(FDaten.Personen7DataSet, soStandard);
end;

procedure TBDEGrafikTextQuelle.ErstelleTexte(APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);
begin
  ErstelleGrafiktexte(FDaten, APartner, AModus, AReligion, ABeruf,
    AHausname, AZeilen);
end;

procedure ErstelleGrafiktexte(ADaten: TDataModule2; APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);
var
  Person: TGrafikPerson;
  Verbindungen: TGrafikVerbindungen;
  Optionen: TGrafikTextOptionen;
begin
  Optionen.Religion := AReligion;
  Optionen.Beruf := ABeruf;
  Optionen.Hausname := AHausname;
  Optionen.Vorfahren := Pos('Vorgr', AModus) > 0;
  Optionen.Nachfahren := Pos('Nachgr', AModus) > 0;
  Optionen.MitVerbindungen := APartner > 0;
  LeseGrafiktextDaten(ADaten, Optionen.MitVerbindungen and
    (Optionen.Vorfahren or Optionen.Nachfahren), Person, Verbindungen);
  ErzeugeGrafiktexte(Person, Verbindungen, Optionen, AZeilen);
end;

end.
