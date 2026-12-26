{
  den,
  inputs,
  lib,
  ...
}:
let
  hosts = den.hosts.x86_64-linux;
in
{
  den.aspects.core.nix-secrets = {
    nixos = { host, ... }: {
      imports = [ inputs.nix-secrets.nixosModules.default ];
      security.nix-secrets = {
        enable = true;

        storage = "${inputs.my-secrets.outPath}/secrets";
        #Editable version
        storagePath = "/home/cole/nix-secrets/secrets";
        identityPaths = [
          (
            if host.hasAspect den.aspects.core.impermanence then
              "/persist/etc/ssh/ssh_host_ed25519_key"
            else
              "/etc/ssh/ssh_host_ed25519_key"
          )
          "/home/cole/.config/age/age-yubikey-identity-e286cbce.txt"
        ];

        recipientAliases = (lib.mapAttrs (_: h: h.sshPublicKey) hosts) // {
          admin-cole = "age1yubikey1q236ax3m8gf8eyapp06rn94q60wrysl7583hpfve9dzzm59lm6qdxy7vehr";
          all = [
            "admin-cole"
            "nebula"
          ];
        };

        defaultRecipients = [ "admin-cole" ];
      };
    };
  };
}
