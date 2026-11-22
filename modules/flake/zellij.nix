{
  perSystem = { pkgs, ... }: {
    devshells.default = {
      commands = [
        {
          category = "development";
          name = "z";
          help = "Launch muxer";
          command = "zellij --config ./config.kdl";
        }
      ];
      packages = with pkgs; [
        zellij
      ];
    };
  };
}
