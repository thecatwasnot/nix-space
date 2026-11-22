{ den, ... }: {
  den.hosts.x86_64-linux.nebula = {
    settings = {
      disk.btrfs-mirror = {
        devices.disk-1 = "/dev/disk/by-id/ata-T-FORCE_1TB_TPBF2311150010509693";
        devices.disk-2 = "/dev/disk/by-id/ata-T-FORCE_1TB_TPBF2409020140102598";
        luks-key = "/dev/disk/by-id/usb-Verbatim_STORE_N_GO_7D93B02BDDE998BE-0:0";
      };
    };
  };

  den.aspects.nebula = {
    includes = with den.aspects; [
      roles.default
      disk.btrfs-mirror
    ];
    nixos = { };
  };
}
