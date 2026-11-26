{
  den,
  lib,
  inputs,
  ...
}:
let
  userEnrichBranches =
    { host, user }:
    let
      inherit (user) userName;

      uid = user.system.uid or null;
      gid = if (user.system.gid or null) != null then user.system.gid else uid;
      subUidStart = if uid != null then 100000 + ((uid - 1000) * 65536) else null;

      sopsFile = "${inputs.secrets}/users/${userName}/main.yaml";
      hasPasswordSecret = builtins.pathExists sopsFile;
    in
    {
      nixos = { config, ... }: {
        users.groups.${userName} = lib.optionalAttrs (gid != null) { inherit gid; };

        users.users.${userName} = {
          isNormalUser = true;
          group = userName;
          openssh.authorizedKeys.keys = map (k: k.key) (user.identity.sshKeys or [ ]);
          extraGroups = user.system.extraGroups or [ ];
          linger = user.system.linger;
          description = lib.mkDefault (user.identity.displayName or "");
        }
        // lib.optionalAttrs (uid != null) {
          inherit uid;
          subUidRanges = [
            {
              startUid = subUidStart;
              count = 65536;
            }
          ];
          subGidRanges = [
            {
              startGid = subUidStart;
              count = 65536;
            }
          ];
        }
        // lib.optionalAttrs hasPasswordSecret {
          hashedPasswordFile = config.sops.secrets."user-${userName}-password".path;
        };

        sops.secrets = lib.optionalAttrs hasPasswordSecret {
          "user-${userName}-password" = {
            inherit sopsFile;
            key = "password";
            neededForUsers = true;
          };
        };
      };
    };
in
{
  # Delivered to the host explicitly (den 0.20 `receiver`), so a user's
  # host-class content stays with the user.
  den.policies.user-enrich =
    { host, user, ... }:
    lib.optional (host ? class && host.class == "nixos") (
      den.lib.policy.provide {
        class = "nixos";
        receiver = host;
        module = (userEnrichBranches { inherit host user; }).nixos;
      }
    );

  den.schema.user.includes = [ den.policies.user-enrich ];

  den.aspects.core.users.nixos = {
    users.mutableUsers = false;
  };
}
