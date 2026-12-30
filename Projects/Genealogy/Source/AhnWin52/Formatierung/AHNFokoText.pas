unit AHNFokoText;

{$mode objfpc}{$H+}

interface

uses AHNFokoDaten;

const
  FokoTextKopf = 'Name'#9'Bekenntnis'#9'Staat'#9'PLZ_KZ'#9'Ort'#9 +
    'Territorium'#9'Beginn'#9'Ende';

function FokoTextzeile(const AZeile: TFokoExportzeile): string;

implementation

function FokoTextzeile(const AZeile: TFokoExportzeile): string;
begin
  Result := AZeile.Name + #9 + AZeile.Bekenntnis + #9 + AZeile.Staat + #9 +
    AZeile.PLZ + #9 + AZeile.Ort + #9 + AZeile.Territorium + #9 +
    AZeile.MK + #9 + AZeile.Von + AZeile.Bis;
end;

end.
