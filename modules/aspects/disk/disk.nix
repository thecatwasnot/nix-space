# Each host chooses one disk.aspects.disk root file system layout.  They should all produce the same filesystem layout / (with the ability to rollback at boot time), /nix, /home, /log, /persist and /cache, so nothing above this disk layer has to care about the actual disk layout         fileSystems."/persist".neededForBoot = true;
{ inputs, lib, ... }: {
  den.aspects.disk = {
    root-btrfs-single.nixos = { };
    root-btrfs-mirror = {
      settings = {
        devices = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          description = "Root disks, mapping a short name to a /dev/disk/by-id name.";
        };
        luks-key = lib.mkOption {
          type = lib.types.str;
          description = "Key file location.";
        };
      };
      nixos =
        { host, pkgs, ... }:
        let
          cfg = host.settings.disk.root-btrfs-mirror;

          # Linked from the LUKS2 / systemd-cryptenroll article in the original comments
          luksOpenArgs = [
            "--allow-discards"
            "--perf-no_read_workqueue"
            "--perf-no_write_workqueue"
          ];

          mountOpts = subvol: [
            "subvol=${subvol}"
            "compress=zstd"
            "noatime"
          ];

          # Subvolume name -> mountpoint
          subvolumes =
            lib.mapAttrs'
              (
                subvol: mountpoint:
                lib.nameValuePair "/${subvol}" {
                  inherit mountpoint;
                  mountOptions = mountOpts subvol;
                }
              )
              {
                root = "/";
                home = "/home";
                nix = "/nix";
                persist = "/persist";
                cache = "/cache";
                log = "/var/log";
              };

          mkDisk = diskId: partitions: {
            type = "disk";
            device = "/dev/disk/by-id/${diskId}";
            content = {
              type = "gpt";
              inherit partitions;
            };
          };

          mkEsp =
            {
              name,
              label,
              mountpoint,
              extraMountOptions ? [ ],
            }:
            {
              inherit name label;
              size = "1024M";
              type = "EF00";
              priority = 1;
              content = {
                type = "filesystem";
                format = "vfat";
                inherit mountpoint;
                mountOptions = [ "umask=0077" ] ++ extraMountOptions;
              };
            };

          mkLuks =
            mapperName: extra:
            {
              type = "luks";
              name = mapperName;
              extraOpenArgs = luksOpenArgs;
              settings = {
                keyFile = cfg.luks-key;
                keyFileSize = 4096;
                crypttabExtraOpts = [
                  "fido2-device=auto"
                  "token-timeout=10"
                ];
              };
            }
            // extra;

          btrfsRoot =
            {
              mirroredMapperName ? null,
            }:
            {
              type = "btrfs";
              extraArgs = [
                "-L"
                "nixos"
                "-f"
              ]
              ++ lib.optionals (mirroredMapperName != null) [
                "-d"
                "raid1"
                "-m"
                "raid1"
                "/dev/mapper/${mirroredMapperName}"
              ];
              # Create the blank snapshot for impermanence
              postCreateHook = ''
                btrfs device scan
                mount -L nixos /mnt
                btrfs subvolume snapshot -r /mnt/root /mnt/root-blank
                umount /mnt
              '';
              inherit subvolumes;
            };
        in
        {
          imports = [ inputs.disko.nixosModules.disko ];

          disko.devices.disk = {
            root1 = mkDisk cfg.devices.root1 {
              ESP = mkEsp {
                name = "ESP";
                label = "boot";
                mountpoint = "/boot";
              };
              crypt_part1 = {
                size = "100%";
                content = mkLuks "root-crypt-part1" { };
              };
            };

            root2 = mkDisk cfg.devices.root2 {
              ESP-backup = mkEsp {
                name = "ESP-backup";
                label = "boot-backup";
                mountpoint = "/boot-backup";
                extraMountOptions = [ "nofail" ];
              };
              crypt_p2 = {
                end = "-32G";
                content = mkLuks "root-crypt-part2" {
                  content = btrfsRoot { mirroredMapperName = "root-crypt-part1"; };
                };
              };
              encrypted_swap = {
                size = "100%";
                content = {
                  type = "swap";
                  randomEncryption = true;
                  priority = 100; # prefer encrypted swap
                };
              };
            };
          };
          fileSystems."/cache".neededForBoot = true;
          fileSystems."/persist".neededForBoot = true;
          fileSystems."/var/log".neededForBoot = true;
          assertions = [
            {
              assertion = builtins.hasAttr "root1" cfg.devices;
              message = "btrfs-mirror needs root1 disk id set";
            }
            {
              assertion = builtins.hasAttr "root2" cfg.devices;
              message = "btrfs-mirror needs root2 disk id set";
            }

          ];
          systemd.services.sync-esp = {
            description = "Synchronize Primary ESP to Backup ESP";
            unitConfig.RequiresMountsFor = [
              "/boot"
              "/boot-backup"
            ];
            serviceConfig = {
              Type = "oneshot";
            };
            script = ''
                set -euo pipefail
                mountpoint -q /boot || exit 1
                [ -n "$(ls -A /boot)" ] || exit 1
              # Note the trailing slashes on both paths
                ${pkgs.rsync}/bin/rsync -rtv --delete --no-perms --no-owner --no-group \
                  --modify-window=1 --exclude='random-seed' /boot/ /boot-backup/
            '';
          };
          systemd.paths.sync-esp = {
            description = "Monitor /boot for changes";
            # This tells systemd which service to start when the path changes
            wantedBy = [ "multi-user.target" ];
            pathConfig.PathChanged = "/boot";
          };
        };
    };
  };
}
