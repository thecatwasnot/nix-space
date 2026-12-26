{ inputs, ... }: {
  flake-file.inputs = {
    nix-secrets = {
      url = "github:unnamed-systems/nix-secrets";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    my-secrets = {
      url = "git+ssh://git@github.com/thecatwasnot/nix-secrets.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  perSystem = { pkgs, system, ... }: {
    devshells.default = {
      commands = [
        {
          category = "secrets";
          name = "nix-secrets";
          help = "Manage secrets.";
          package = inputs.nix-secrets.packages.${system}.default;
        }
      ];
      packages = with pkgs; [
        age
        age-plugin-yubikey
      ];
    };
  };
}
