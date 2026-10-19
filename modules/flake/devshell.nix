{ inputs, lib, ... }: {
  flake-file.inputs = {
    devshell.url = lib.mkDefault "github:numtide/devshell";
    devshell.inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
  };
  imports = [ inputs.devshell.flakeModule ];
  perSystem = { pkgs, ... }: {
    devshells.default = {
      devshell.name = "Nix in Space";
      commands = [
        {
          category = "development";
          name = "browse";
          help = "Browse flake";
          command = "nix-inspect --path .";
        }
      ];
      packages = [ pkgs.nix-inspect ];
    };
  };
}
