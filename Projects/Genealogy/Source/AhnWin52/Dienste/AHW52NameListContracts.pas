unit AHW52NameListContracts;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes;

type
  TAHW52Names = array of string;

  IAHW52NameListRepository = interface
    ['{D7D6EC40-BD25-4B18-946C-DFA2144A1991}']
    function ReadNames: TAHW52Names;
    function CanRename: Boolean;
    procedure RenameName(const AOldName, ANewName: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

implementation

end.
