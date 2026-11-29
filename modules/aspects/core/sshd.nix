{
  den.aspects.core.sshd = {
    nixos = {
      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = false;
      };
    };
    persist.files = [
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
    ];
  };
}
