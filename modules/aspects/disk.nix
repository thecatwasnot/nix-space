# Each host chooses one disk.aspects.disk root file system layout.  They should all produce the same filesystem layout / (with the ability to rollback at boot time), /nix, /home, /log, /persist and /cache, so nothing above this disk layer has to care about the actual disk layout.
{ inputs, lib, ... }: {
  den.aspects.disk = {
    btrfs-single.nixos = { };
    btrfs-mirror = {
      settings = {
        devices = lib.mkOption {
          type = lib.types.attrsOf lib.types.path;
          description = "Attrset of disks for btrfs root.";
        };
        luks-key = lib.mkOption {
          type = lib.types.str;
          description = "Key file location.";
        };
      };
      nixos =
        { host, pkgs, ... }:
        let
          cfg = host.settings.disk.btrfs-mirror;
        in
        {
          imports = [ inputs.disko.nixosModules.disko ];
          disko.devices = {
            disk = {
              main-1 = {
                type = "disk";
                device = cfg.devices.disk-1;
                content = {
                  type = "gpt";
                  partitions = {
                    ESP = {
                      label = "boot";
                      name = "ESP";
                      size = "1024M";
                      type = "EF00";
                      priority = 1;
                      content = {
                        type = "filesystem";
                        format = "vfat";
                        mountpoint = "/boot";
                        mountOptions = [ "umask=0077" ];
                      };
                    };
                    crypt_p1 = {
                      size = "100%";
                      content = {
                        type = "luks";
                        name = "p1";
                        extraOpenArgs = [
                          "--allow-discards"
                          "--perf-no_read_workqueue"
                          "--perf-no_write_workqueue"
                        ];
                        # https://0pointer.net/blog/unlocking-luks2-volumes-with-tpm2-fido2-pkcs11-security-hardware-on-systemd-248.html
                        settings = {
                          keyFile = cfg.luks-key;
                          keyFileSize = 4096;
                          crypttabExtraOpts = [
                            "fido2-device=auto"
                            "token-timeout=10"
                          ];
                        };
                      };
                    };
                  };
                };
              };
              main-2 = {
                type = "disk";
                device = cfg.devices.disk-2;
                content = {
                  type = "gpt";
                  partitions = {
                    ESP-backup = {
                      label = "boot-backup";
                      name = "ESP-backup";
                      size = "1024M";
                      type = "EF00";
                      priority = 1;
                      content = {
                        type = "filesystem";
                        format = "vfat";
                        mountpoint = "/boot-backup";
                        mountOptions = [
                          "umask=0077"
                          "nofail"
                        ];
                      };
                    };
                    crypt_p2 = {
                      end = "-32G";
                      content = {
                        type = "luks";
                        name = "p2";
                        extraOpenArgs = [
                          "--allow-discards"
                          "--perf-no_read_workqueue"
                          "--perf-no_write_workqueue"
                        ];
                        # https://0pointer.net/blog/unlocking-luks2-volumes-with-tpm2-fido2-pkcs11-security-hardware-on-systemd-248.html
                        settings = {
                          keyFile = cfg.luks-key;
                          keyFileSize = 4096;
                          crypttabExtraOpts = [
                            "fido2-device=auto"
                            "token-timeout=10"
                          ];
                        };
                        content = {
                          type = "btrfs";
                          extraArgs = [
                            "-L"
                            "nixos"
                            "-f"
                            "-d"
                            "raid1"
                            "-m"
                            "raid1"
                            "/dev/mapper/p1"
                          ];
                          #Create the blank snapshot for impermenence
                          postCreateHook = ''
                            btrfs device scan
                            #mount -t btrfs /dev/mapper/p1 /mnt
                            mount -L nixos /mnt
                            btrfs subvolume snapshot -r /mnt/root /mnt/root-blank
                            umount /mnt
                          '';
                          subvolumes = {
                            "/root" = {
                              mountpoint = "/";
                              mountOptions = [
                                "subvol=root"
                                "compress=zstd"
                                "noatime"
                              ];
                            };
                            "/home" = {
                              mountpoint = "/home";
                              mountOptions = [
                                "subvol=home"
                                "compress=zstd"
                                "noatime"
                              ];
                            };
                            "/nix" = {
                              mountpoint = "/nix";
                              mountOptions = [
                                "subvol=nix"
                                "compress=zstd"
                                "noatime"
                              ];
                            };
                            "/persist" = {
                              mountpoint = "/persist";
                              mountOptions = [
                                "subvol=persist"
                                "compress=zstd"
                                "noatime"
                              ];
                            };
                            "/cache" = {
                              mountpoint = "/cache";
                              mountOptions = [
                                "subvol=cache"
                                "compress=zstd"
                                "noatime"
                              ];
                            };
                            "/log" = {
                              mountpoint = "/var/log";
                              mountOptions = [
                                "subvol=log"
                                "compress=zstd"
                                "noatime"
                              ];
                            };
                          };
                        };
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
              };
            };
          };
          fileSystems."/persist".neededForBoot = true;
          fileSystems."/cache".neededForBoot = true;
          fileSystems."/var/log".neededForBoot = true;
          assertions = [
            {
              assertion = builtins.hasAttr "disk-1" cfg.devices;
              message = "btrfs-mirror needs disk-1 path set";
            }
            {
              assertion = builtins.hasAttr "disk-2" cfg.devices;
              message = "btrfs-mirror needs disk-2 path set";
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
