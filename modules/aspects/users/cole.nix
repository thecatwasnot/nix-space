{ den, ... }: {
  den.aspects.cole = {
    includes = [
      (den.batteries.user-shell "zsh")
      den.batteries.primary-user
    ];
  };
}
