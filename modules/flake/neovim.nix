_: {
  perSystem = { self', ... }: {
    devshells.default = {
      commands = [
        {
          category = "development";
          name = "neovim";
          help = "Flake defined version of neovim.";
          command = "nvim";
        }
      ];
      packages = [ self'.packages.neovim ];
    };
  };
}
