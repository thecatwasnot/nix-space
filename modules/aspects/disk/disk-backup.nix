{ lib, ... }:
let
  mkBackupDisk =
    {
      name,
      diskId,
      luksKey,
    }:
    {
      type = "disk";
      device = "/dev/disk/by-id/${diskId}";
      content = {
        type = "gpt";
        partitions.luks = {
          size = "100%";
          content = {
            type = "luks";
            name = "backup-crypt-${name}";
            settings = {
              keyFile = luksKey;
              keyFileSize = 4096;
              allowDiscards = false; # keep off for HDDs unless you want TRIM semantics
            };
            content = {
              type = "btrfs";
              extraArgs = [
                "-L"
                name
                "-f"
              ];
              subvolumes = {
                "/@data" = {
                  mountpoint = "/srv/backup/${name}/data";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                  ];
                };
                "/@snapshots" = {
                  mountpoint = "/srv/backup/${name}/snapshots";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                  ];
                };
              };
            };
          };
        };
      };
    };
in
{
  den.aspects.disk.backup-btrfs = {
    settings = {
      devices = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Backup disks, mapping a short name to a /dev/disk/by-id name.";
      };
      luks-key = lib.mkOption {
        type = lib.types.str;
        description = "Key file location.";
      };
    };
    nixos =
      { host, pkgs, ... }:
      let
        cfg = host.settings.disk.backup-btrfs;
      in
      {
        disko.devices.disk = lib.mapAttrs (
          name: diskId:
          mkBackupDisk {
            inherit name diskId;
            luksKey = cfg.luks-key;
          }
        ) cfg.devices;
      };

  };
}
