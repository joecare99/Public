unit AHW52NameDayContracts;

{$mode objfpc}{$H+}

interface

type
  TAHW52NameDay = record
    Name, Day, Month: string;
  end;
  TAHW52NameDays = array of TAHW52NameDay;

  IAHW52NameDaySource = interface
    ['{5FB0E93C-93A9-4544-B5C7-BA8C1C1D7080}']
    function ReadNameDays: TAHW52NameDays;
  end;

implementation

end.
