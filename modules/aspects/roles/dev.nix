{ den, ... }: {
  den.aspects.roles.dev = {
    includes = with den.aspects; [
      applications.dev.security.gpg

      #applications.dev.git

      #applications.dev.editor.nvf
      #applications.dev.shell.nix-index
      #applications.dev.shell.direnv

      #applications.shell.bat
      #applications.shell.bottom
    ];
  };
}
