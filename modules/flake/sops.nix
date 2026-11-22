{
  perSystem = { pkgs, ... }: {
    devshells.default = {
      packages = [ pkgs.sops ];
    };
  };
}
