{ den, ... }: {
  den.hosts.x86_64-linux.nebula = {
    users = {
      cole = {
        identity = {
          displayName = "Cole Teeter";
          sshKeys = [
            {
              key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC4Esc+vHlli7XJoQ/sOxY0LQZNkd1nXBmh5Ak/mRhOfHpLQhDZBalb9bh7JtykQkLyuAgv502czSn4S/39kcztbkTQxs7VYbaQmRpK1TWQC0gw+HZvzp5g4Ns8lZGktcQ3EQwl3EWUM1GtLvJHtlyGxFg/wQaPwgrIwAIwaN9NOFHFvNfX9oxJgtcEDWpdkDmc9eYZLJq8yJM7STTzd1nUQm312EpF/Lbk8vu+rRTICUJup3hDeJ6Rujcl0oJ8TpReZwOYpn2MInrZIJ5I8tWkRCtdD+wWdQwebv7v+CYseIVq2/0+DFqFvhCdVdmSr/rrLgMUmbZNllKV630FbIeqa3qipYjInwn+L8niug+RIzrBdFXDEAFhP74+ofLMS8v2jp3P2c1iuqctr4HDTXqZ+ibxKAjHm1b5JU4JTvlKemNIPwGZGgL5wRx3jrB9bGuxKsUGKwrdJ/q/idbsxQy/rsedKUejOxJFnatlKWZwVhE69nywDN95dSR8Ad0ZpmMe3oa8Pd0wSEpGI2p/T+cOFAKBgXd6OkyMIW9LO+Pu9pEhGU/5n2hAcFS340j1X2i4Ij8SJL4cJmpmEzbYmnKqa9WqrsYMGDpI3u3LFxa/sXMRaGktdbEa3gnVapdBxczcnT3lWMdlWRVDS7V6mhHtIXOgvQ1JlBtnLKd27j1JUQ== cardno:24_473_911";
              tag = "yubikey5";
            }
          ];
        };
        system = {
          uid = 1000;
          extraGroups = [ ];
        };
      };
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
    ];
    nixos = { };
  };
}
