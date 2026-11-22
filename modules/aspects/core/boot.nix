{
  den.aspects.core.system.boot.systemd = {
    nixos = {
      boot = {
        initrd = {
          systemd.enable = true;
        };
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
