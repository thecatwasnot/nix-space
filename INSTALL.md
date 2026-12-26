# Installing NixOS on a New Host

This guide covers installing a host from the nix-space flake using nixos-anywhere. The host's SSH key is pre-generated and injected during install so that its age-derived key can decrypt secrets at activation.

## Prerequisites

- The target machine is booted into a NixOS installer and reachable over SSH as `root`.
- You have the installer's IP address (`<installerIP>`).
- Your YubiKey is available for editing secrets.

## Step 1: Create the host in the NixOS config

Add a new entry under `den.hosts.x86_64-linux` in the flake for the host. Include a root disk aspect. Use the same name you will pass as `<host>` in Step 4.

## Step 2: Generate and copy the hardware facter file

Run nixos-facter on the installer to produce a hardware report:

```bash
nix run github:nix-community/nixos-facter -- -o facter.json
```

Copy the file from the target to your flake, into the host's directory. The exact location depends on how your config is laid out, for example `hosts/<host>/facter.json`:

```bash
scp root@<installerIP>:facter.json ./hosts/<host>/facter.json
```

Make sure the file is tracked by git before you run `nix flake check` or the install, since Nix only sees tracked files in the flake.

## Step 3: Pre-generate the host's SSH ed25519 keys

Generate the key into the directory layout that nixos-anywhere will copy to the target. Because this host uses impermanence, the key belongs under `persist/etc/ssh/`, not `etc/ssh/`:

```bash
mkdir -p tmp/persist/etc/ssh
ssh-keygen -t ed25519 -N "" -C "" -f tmp/persist/etc/ssh/ssh_host_ed25519_key
chmod 600 tmp/persist/etc/ssh/ssh_host_ed25519_key
chmod 644 tmp/persist/etc/ssh/ssh_host_ed25519_key.pub
```

Do not commit the `tmp/` directory. It contains a private key.

## Step 4: Add the public key to the host's `sshPublicKey` attribute

Print the public key:

```bash
cat tmp/persist/etc/ssh/ssh_host_ed25519_key.pub
```

Add it to the host's `sshPublicKey` attribute in your config.

Then update nix-secrets configuration to include the new host in the recipients.

Re-encrypt the affected secrets with your `nix-secrets` workflow, then commit and push the secrets repo. In the main repo, run `nix flake update <secrets-input-name>` so the lock points at the new commit.

## Step 5: Run nixos-anywhere

From the root of the flake, run:

```bash
nix run github:nix-community/nixos-anywhere -- --extra-files ./tmp --flake '.#<host>' root@<installerIP>
```

Replace `<host>` with the name from Step 1 and `<installerIP>` with the installer's address.
