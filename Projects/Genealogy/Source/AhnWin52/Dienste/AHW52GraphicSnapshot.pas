unit AHW52GraphicSnapshot;

{$mode objfpc}{$H+}

interface

type
  TAHW52GraphicEvent = record
    Day, Month, Year, Place: string;
  end;

  TAHW52GraphicPerson = record
    Number, Father, Mother: LongInt;
    Surname, GivenNames, Gender, ID, Religion, Profession, HouseName: string;
    Birth, Baptism, Death, Burial: TAHW52GraphicEvent;
  end;
  TAHW52GraphicPeople = array of TAHW52GraphicPerson;
  TAHW52GraphicNumbers = array of LongInt;

  TAHW52GraphicMarriage = record
    OwnerNumber, PartnerNumber: LongInt;
    Kind: string;
    Civil, Church: TAHW52GraphicEvent;
  end;
  TAHW52GraphicMarriages = array of TAHW52GraphicMarriage;

  IAHW52GraphicSnapshot = interface
    ['{73EA2D01-C70E-43BB-A7FD-7B7680E78359}']
    function PersonByNumber(ANumber: LongInt;
      out APerson: TAHW52GraphicPerson): Boolean;
    function PersonCount: Integer;
    function PersonAt(AIndex: Integer): TAHW52GraphicPerson;
    function MarriagesFor(ANumber: LongInt): TAHW52GraphicMarriages;
    function ChildrenFor(ANumber: LongInt;
      AAsFather: Boolean): TAHW52GraphicNumbers;
  end;

implementation

end.
