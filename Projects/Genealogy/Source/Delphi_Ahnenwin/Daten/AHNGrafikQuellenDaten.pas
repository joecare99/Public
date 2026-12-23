unit AHNGrafikQuellenDaten;

interface

uses AHNDatenmodul, AHNGrafikTextQuelle, AHNGrafikPersonenQuelle,
  AHNVorfahrenGrafikQuelle, AHNNachfahrenGrafikQuelle,
  AHNVorfahrenSpiegelQuelle, AHNNachfahrenSpiegelQuelle;

function NeueGrafikTextQuelle(ADaten: TDataModule2): TGrafikTextQuelle;
function NeueGrafikPersonenQuelle(ADaten: TDataModule2): TGrafikPersonenQuelle;
function NeueVorfahrenGrafikQuelle(ADaten: TDataModule2;
  const ADatenpfad: AnsiString): TVorfahrenGrafikQuelle;
function NeueNachfahrenGrafikQuelle(ADaten: TDataModule2;
  const ADatenpfad: AnsiString): TNachfahrenGrafikQuelle;
function NeueVorfahrenSpiegelQuelle(ADaten: TDataModule2): TVorfahrenSpiegelQuelle;
function NeueNachfahrenSpiegelQuelle(ADaten: TDataModule2): TNachfahrenSpiegelQuelle;

implementation

uses AHNVerwandtschaftsTextDienst, AHNGrafikPersonenDaten,
  AHNVorfahrenGrafikDaten, AHNNachfahrenGrafikDaten,
  AHNVorfahrenSpiegelDaten, AHNNachfahrenSpiegelDaten;

function NeueGrafikTextQuelle(ADaten: TDataModule2): TGrafikTextQuelle;
begin
  Result := TBDEGrafikTextQuelle.Create(ADaten);
end;

function NeueGrafikPersonenQuelle(ADaten: TDataModule2): TGrafikPersonenQuelle;
begin
  Result := TBDEGrafikPersonenQuelle.Create(ADaten);
end;

function NeueVorfahrenGrafikQuelle(ADaten: TDataModule2;
  const ADatenpfad: AnsiString): TVorfahrenGrafikQuelle;
begin
  Result := TBDEVorfahrenGrafikQuelle.Create(ADaten, ADatenpfad);
end;

function NeueNachfahrenGrafikQuelle(ADaten: TDataModule2;
  const ADatenpfad: AnsiString): TNachfahrenGrafikQuelle;
begin
  Result := TBDENachfahrenGrafikQuelle.Create(ADaten, ADatenpfad);
end;

function NeueVorfahrenSpiegelQuelle(ADaten: TDataModule2): TVorfahrenSpiegelQuelle;
begin
  Result := TBDEVorfahrenSpiegelQuelle.Create(ADaten);
end;

function NeueNachfahrenSpiegelQuelle(ADaten: TDataModule2): TNachfahrenSpiegelQuelle;
begin
  Result := TBDENachfahrenSpiegelQuelle.Create(ADaten);
end;

end.
