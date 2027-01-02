{ den, ... }: {
  den.aspects.roles.default = {
    includes = with den.aspects; [
      core.system.boot.systemd
      core.system.facter
      core.locale
      core.nix

      core.sshd
      core.users.root-user # Gets ssh keys from wheel uers
      core.nix-secrets
    ];
  };
}
