unit AHW52LegacySharedState;

{$mode objfpc}{$H+}

interface

var
  GlobalVar_0061E0A0: string;
  GlobalVar_0061E0A4: string;
  GlobalVar_02535B58: string;
  GlobalVar_02535BA8: LongInt;
  GlobalVar_02535BAC: LongInt;
  gSuchKriterien: string;
  gStrWert18: string;

procedure ResetPersonEditSearchState;

implementation

procedure ResetPersonEditSearchState;
begin
  GlobalVar_0061E0A0 := '';
  GlobalVar_0061E0A4 := '';
  GlobalVar_02535B58 := '';
end;

end.
