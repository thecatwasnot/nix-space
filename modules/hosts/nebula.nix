{ den, ... }: {
  den.hosts.x86_64-linux.nebula = {
    users = {
      cole = { };
    };
    settings = {
      disk = {
        root-btrfs-mirror = {
          devices = {
            root1 = "ata-T-FORCE_1TB_TPBF2311150010509693";
            root2 = "ata-T-FORCE_1TB_TPBF2409020140102598";
          };
          luks-key = "/dev/disk/by-id/usb-Verbatim_STORE_N_GO_7D93B02BDDE998BE-0:0";
        };
        backup-btrfs = {
          devices = {
            nebula-backup1 = "wwn-0x5000c500e447907d";
            nebula-backup2 = "wwn-0x5000c500e447acd5";
          };
          luks-key = "/dev/disk/by-id/usb-Verbatim_STORE_N_GO_7D93B02BDDE998BE-0:0";
        };
      };
      core.impermanence.wipeRootOnBoot = false;
    };
    sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH63k84W8ZgcQPPJN8bJ2shKTk74s9qWP0MCoE+k32z7";
  };

  den.aspects.nebula = {
    includes = with den.aspects; [
      roles.default
      disk.root-btrfs-mirror
      disk.backup-btrfs
      core.impermanence

      roles.dev
    ];
    nixos = { };
  };
}
