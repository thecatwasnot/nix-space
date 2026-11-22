_: {
  den.aspects.core.system.facter = {
    nixos = { host, ... }: {
      hardware.facter = {
        reportPath = ../../../../hosts/${host.hostName}/facter.json;
        detected = {
          dhcp.enable = false;
          graphics.enable = false;
        };
      };
    };
  };
}
