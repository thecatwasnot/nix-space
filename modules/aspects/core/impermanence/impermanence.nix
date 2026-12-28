{
  den,
  lib,
  inputs,
  ...
}:
{
  flake-file.inputs = {
    impermanence.url = "github:nix-community/impermanence";
  };
  den.aspects.core.impermanence = {
    includes = [
      den.aspects.core.impermanence.collect
      den.aspects.core.impermanence.rollback-btrfs
    ];

    settings.wipeRootOnBoot = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Roll the root filesystem back to its empty snapshot on boot";
    };

    nixos = {
      imports = [ inputs.impermanence.nixosModules.impermanence ];
      environment.persistence."/persist" = {
        hideMounts = true;
        files = [
          "/etc/machine-id"
          "/etc/adjtime"
          "/var/lib/systemd/credential.secret"
        ];
        directories = [ "/var/lib/nixos" ];
      };
    };
    collect.nixos =
      {
        cache,
        persist,
        lib,
        ...
      }:
      let
        merge = entries: {
          directories = lib.unique (lib.concatMap (e: e.directories or [ ]) entries);
          files = lib.unique (lib.concatMap (e: e.files or [ ]) entries);
        };
      in
      {
        environment.persistence."/persist" = merge persist;
        environment.persistence."/cache" = merge cache;
      };
    rollback-btrfs.nixos =
      {
        host,
        config,
        lib,
        pkgs,
        ...
      }:
      {
        config =
          lib.mkIf
            (
              host.hasAspect den.aspects.disk.root-btrfs-mirror && host.settings.core.impermanence.wipeRootOnBoot
            )
            {
              boot.initrd.systemd = {
                services.rollback = {
                  description = "Rollback BTRFS root subvolume to a pristine state";
                  wantedBy = [ "initrd.target" ];
                  after = [
                    "local-fs-pre.target"
                  ]
                  ++ map (name: "systemd-cryptsetup@${name}.service") (
                    builtins.attrNames config.boot.initrd.luks.devices
                  );
                  before = [ "sysroot.mount" ];
                  unitConfig.DefaultDependencies = "no";
                  serviceConfig.Type = "oneshot";
                  script = ''
                    set -euo pipefail
                    mkdir -p /mnt
                    mount -o subvol=/ /dev/disk/by-label/nixos /mnt
                    trap 'umount /mnt' EXIT

                    mkdir -p /mnt/old_roots

                    # Only archive if a root exists (it won't on a fresh install)
                    if [ -e /mnt/root ]; then
                      timestamp=$(date --date="@$(stat -c %Y /mnt/root)" "+%Y-%m-%d_%H-%M-%S")
                      mv /mnt/root "/mnt/old_roots/$timestamp"
                    fi

                    # Keep the 5 newest archives
                    ls -1 /mnt/old_roots | sort -r | tail -n +6 | while read -r old; do
                      btrfs subvolume delete --recursive "/mnt/old_roots/$old"
                    done

                    btrfs subvolume snapshot /mnt/root-blank /mnt/root
                  '';
                };
                initrdBin = [
                  pkgs.coreutils
                  pkgs.btrfs-progs
                  pkgs.util-linux
                ];
              };
            };
      };
  };
}
