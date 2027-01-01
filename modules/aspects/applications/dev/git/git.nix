{ lib, ... }:
let
  signingFormat = method: if method == "ssh" then "ssh" else "openpgp";
in
{
  den.aspects.applications.dev.git = {
    settings = {
      identity = lib.mkOption {
        default = { };
        description = "The default Git identity for this user.";
        type = lib.types.submodule {
          options = {
            userName = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Git author name. Falls back to the user's name.";
            };
            userEmail = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Git author email. Falls back to user.identity.email.";
            };
            githubUser = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "GitHub login used in remote URLs. Falls back to the user's name.";
            };
            signingMethod = lib.mkOption {
              type = lib.types.enum [
                "none"
                "ssh"
                "gpg"
              ];
              default = "none";
              description = "Commit signing method for this identity.";
            };
            signingKey = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Signing key for this identity. Required when signingMethod is not none.";
            };
          };
        };
      };

      extraIdentities = lib.mkOption {
        default = [ ];
        description = "Additional Git identities. The first four fields are required.";
        type = lib.types.listOf (
          lib.types.submodule {
            options = {
              userName = lib.mkOption {
                type = lib.types.str;
                description = "Git author name.";
              };
              userEmail = lib.mkOption {
                type = lib.types.str;
                description = "Git author email.";
              };
              signingMethod = lib.mkOption {
                type = lib.types.enum [
                  "none"
                  "ssh"
                  "gpg"
                ];
                description = "Commit signing method for this identity.";
              };
              signingKey = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                description = "Signing key, or null if signingMethod is none.";
              };
              githubUser = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "GitHub login written to the [github] section. Omitted when null.";
              };
              conditions = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf lib.types.str);
                default = null;
                description = "Git includeIf conditions. Defaults to the GitHub remote pattern when null.";
              };
            };
          }
        );
      };
    };

    homeManager =
      {
        lib,
        pkgs,
        user,
        ...
      }:
      let
        cfg = user.settings.applications.dev.git;

        valueOr = value: fallback: if value != null then value else fallback;

        defaultGithubUser = valueOr cfg.identity.githubUser user.name;

        defaultIdentity = {
          userName = valueOr cfg.identity.userName user.identity.displayName;
          userEmail = valueOr cfg.identity.userEmail user.identity.email;
          githubUser = defaultGithubUser;
          signingMethod = cfg.identity.signingMethod;
          signingKey = cfg.identity.signingKey;
          conditions = [ "hasconfig:remote.*.url:git@github.com:${defaultGithubUser}/**" ];
        };

        defaultCondition = [ "hasconfig:remote.*.url:git@github.com:${defaultGithubUser}/**" ];

        extraIdentities = map (
          identity: identity // { conditions = valueOr identity.conditions defaultCondition; }
        ) cfg.extraIdentities;

        identities = [ defaultIdentity ] ++ extraIdentities;

        makeIdentityConfig =
          {
            userName,
            userEmail,
            githubUser,
            signingMethod,
            signingKey,
            ...
          }:
          pkgs.writeText "gitconfig-identity" (
            ''
              [user]
                name = "${userName}"
                email = "${userEmail}"
            ''
            + lib.optionalString (signingKey != null) ''
              signingKey = "${signingKey}"
            ''
            + lib.optionalString (signingMethod != "none") ''
              [gpg]
                format = ${signingFormat signingMethod}
              [commit]
                gpgSign = true
            ''
            + lib.optionalString (githubUser != null) ''
              [github]
                user = "${githubUser}"
            ''
          );
      in
      {
        assertions = map (identity: {
          assertion = identity.signingMethod == "none" || identity.signingKey != null;
          message = "Git identity '${identity.userEmail}' has signingMethod '${identity.signingMethod}' but no signingKey.";
        }) identities;

        programs.git = {
          enable = true;
          lfs.enable = true;

          settings = {
            user.name = defaultIdentity.userName;
            user.email = defaultIdentity.userEmail;
            pull.rebase = true;
            init.defaultBranch = "main";
            push.autoSetupRemote = true;
            merge.conflictstyle = "diff3";
            "url \"git@github.com:\"".pushInsteadOf = "https://github.com/";
            core.autocrlf = "input";
            http.postBuffer = "524288000";
          }
          // lib.optionalAttrs (defaultIdentity.signingMethod != "none") {
            gpg.format = signingFormat defaultIdentity.signingMethod;
            commit.gpgSign = true;
            user.signingKey = defaultIdentity.signingKey;
          };

          ignores = [
            ".direnv"
            "result"
            "result-*"
            "#*"
            ".git-bak*"
            "*~"
            "*.swp"
          ];

          includes = lib.concatMap (
            identity:
            map (condition: {
              path = makeIdentityConfig identity;
              inherit condition;
            }) identity.conditions
          ) identities;
        };
      };
  };
}
