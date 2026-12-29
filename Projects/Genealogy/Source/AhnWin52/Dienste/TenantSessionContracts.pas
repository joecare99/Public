unit TenantSessionContracts;

{$mode objfpc}{$H+}

interface

type
  TTenantSessionCapabilities = record
    CanRead: Boolean;
    CanEdit: Boolean;
    CanSwitch: Boolean;
    CanCreate: Boolean;
  end;

  ITenantSessionIdentity = interface(IInterface)
    ['{C450D792-E6DD-4802-9624-35588567F2AE}']
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
  end;

implementation

end.
