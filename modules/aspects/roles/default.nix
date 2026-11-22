{ den, ... }: {
  den.aspects.roles.default = {
    includes = with den.aspects; [
      core.system.boot.systemd
      core.system.facter
    ];
  };
}
