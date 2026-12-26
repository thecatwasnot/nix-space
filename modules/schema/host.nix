{ den, lib, ... }: {
  den.schema.host = {
    options = {
      sshPublicKey = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Host SSH ed25519 public key.";
      };
    };
    imports = [
      {
        options.settings = lib.mkOption {
          type = import ./_settings-type.nix { inherit den lib; };
          default = { };
          description = "Per-aspect typed settings";
        };
      }
    ];
  };
}
