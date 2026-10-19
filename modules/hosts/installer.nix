_: {
  den.hosts.x86_64-linux.installer = { };

  den.aspects.installer = {
    nixos = { modulesPath, ... }: {
      imports = [ "${toString modulesPath}/installer/cd-dvd/installation-cd-base.nix" ];
      nix.settings = {
        download-buffer-size = 500000000; # 500MB buffer
      };
    };
  };
}
