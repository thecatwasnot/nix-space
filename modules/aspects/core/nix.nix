{
  den.aspects.core.nix = {
    nixos = {
      nix = {
        settings = {
          trusted-users = [
            "root"
            "@wheel"
          ];
          experimental-features = [
            "flakes"
            "nix-command"
            "pipe-operators"
          ];
          auto-optimise-store = true;
          warn-dirty = false;
          keep-outputs = true;
          keep-derivations = true;
        };
        gc = {
          automatic = true;
          options = "--delete-older-than 8d";
          dates = "weekly";
        };
      };
    };
  };
}
