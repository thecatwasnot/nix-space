{ den, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  den.schema.user.imports = [
    {
      options.settings = lib.mkOption {
        type = import ./_settings-type.nix { inherit den lib; };
        default = { };
      };
    }
    {
      options = {
        identity = {
          displayName = mkOption {
            type = types.str;
            default = "";
          };
          sshKeys = mkOption {
            type = types.listOf (
              types.submodule {
                options = {
                  tag = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                  };
                  key = mkOption { type = types.str; };
                };
              }
            );
            default = [ ];
          };
          gpgKeys = mkOption {
            type = types.listOf types.str;
            default = [ ];
          };
        };
        system = {
          uid = mkOption {
            type = types.nullOr types.int;
            default = null;
          };
          gid = mkOption {
            type = types.nullOr types.int;
            default = null;
          };
          linger = mkOption {
            type = types.bool;
            default = false;
          };
          extraGroups = mkOption {
            type = types.listOf types.str;
            default = [ ];
          };
        };
      };
    }
  ];
}
