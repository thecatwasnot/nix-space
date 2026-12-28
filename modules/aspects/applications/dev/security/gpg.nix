{ lib, ... }: {
  den.aspects.applications.dev.security.gpg = {
    settings = {
      enableSshAgent = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Weather to use gpg-agent as the SSH agent.";
      };
    };

    nixos = {
      services.pcscd.enable = true;
      hardware.gpgSmartcards.enable = true;
    };

    homeManager =
      { pkgs, user, ... }:
      let
        enableSshAgent = user.settings.gpg.enableSshAgent or true;
        reload-yubikey = pkgs.writeShellScriptBin "reload-yubikey" ''
          ${pkgs.gnupg}/bin/gpg-connect-agent "scd serialno" "learn --force" /bye
        '';
      in
      {
        programs.gpg = {
          enable = true;
          scdaemonSettings = {
            disable-ccid = true;
          };
          settings = {
            personal-cipher-preferences = "AES256 AES192 AES";
            personal-digest-preferences = "SHA512 SHA384 SHA256";
            personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
            default-preference-list = "SHA512 SHA384 SHA256 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
            cert-digest-algo = "SHA512";
            s2k-digest-algo = "SHA512";
            s2k-cipher-algo = "AES256";
            charset = "utf-8";
            fixed-list-mode = true;
            no-comments = true;
            no-emit-version = true;
            keyid-format = "0xlong";
            list-options = "show-uid-validity";
            verify-options = "show-uid-validity";
            with-fingerprint = true;
            require-cross-certification = true;
            no-symkey-cache = true;
            use-agent = true;
            throw-keyids = true;
            #if we're not using local keys, this should be true TODO later
            #no-autostart = true;
          };
        };

        home.packages = [
          pkgs.pinentry-curses
          reload-yubikey
        ];

        services.gpg-agent = {
          enable = true;

          defaultCacheTtl = 60;
          maxCacheTtl = 120;
          pinentry.package = pkgs.pinentry-curses;
          enableSshSupport = enableSshAgent;
          sshKeys = user.identity.gpgKeys or [ ];
          enableZshIntegration = true;
          enableExtraSocket = true;
          extraConfig = ''
            ttyname $GPG_TTY
          '';
        };
        programs.gpg.settings.no-autostart = lib.mkForce false;
        # Make sure ssh agent is off if we're using gpg agent
        services.ssh-agent.enable = !enableSshAgent;
      };
  };
}
