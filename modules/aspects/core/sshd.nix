{
  den.aspects.core.sshd = {
    nixos = {
      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = false;
      };
    };
  };
}
