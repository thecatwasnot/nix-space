{ inputs, ... }: {
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.core.secrets.sops.nixos = { host, ... }: {
    imports = [ inputs.sops-nix.nixosModules.sops ];
  };
}
