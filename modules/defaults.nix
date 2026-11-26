{ lib, den, ... }: {
  den.default.nixos.system.stateVersion = "25.11";
  den.default.homeManager.home.stateVersion = "25.11";

  #Have den create os level accounts w/ home directories
  den.default.includes = [
    den.batteries.define-user
    den.batteries.hostname
  ];
  # enable hm by default
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  # Reserve 'settings' so aspects can declare typed settings without pipeline dispatch
  den.reservedKeys = [ "settings" ];
}
