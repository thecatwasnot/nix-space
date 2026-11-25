{
  den.aspects.core.system.boot.systemd = {
    nixos = {
      boot = {
        loader = {
          systemd-boot = {
            enable = true;
            configurationLimit = 5;
          };
          efi.canTouchEfiVariables = true;
        };
      };
    };
  };
}
