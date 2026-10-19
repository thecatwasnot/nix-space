# Exposes flake apps under the name of each host / home for building with nh.
{ den, lib, ... }: {
  perSystem = { pkgs, ... }: {
    packages = den.lib.nh.denPackages { fromFlake = true; } pkgs;
    devshells = {
      default = {
        commands = [
          {
            category = "development";
            name = "nh";
            help = "NixOS helper";
            package = pkgs.nh;
          }
        ];
      };
    };
  };
}
