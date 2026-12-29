unit AHW52SourceListContracts;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TAHW52SourceTitles = array of string;

  IAHW52SourceListRepository = interface
    ['{B897F3A3-2511-4228-B4A1-8965AA66E0AF}']
    function ReadSourceTitles: TAHW52SourceTitles;
  end;

implementation

end.
