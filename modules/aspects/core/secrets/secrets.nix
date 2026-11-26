{ den, ... }: {
  flake-file.inputs.secrets = {
    url = "github:thecatwasnot/nix-secrets";
  };

  den.aspects.core.secrets = {
    includes = [ den.aspects.core.secrets.sops ];
  };

}
