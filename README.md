# Nix In Space

### Hosts

| Host      | Notes                 |
| --------- | --------------------- |
| installer | Installer/Rescue      |
| nebula    | storage/backup server |
| eclipse   | laptop                |

Build the `installer` host, and write to a USB (Be sure to update sdX with the correct drive):

```console
nh os build-image --image-variant iso-installer -H installer .
dd if=result/iso/*.iso of=/dev/sdX status=progress
sync
```

Enter the development shell

```console
nix develop
```

Run the custom neovim configuration from anywere

```console
nix run #neovim
```

- Build

```console
# default action is build
nix run .#igloo

# pass any other nh action
nix run .#igloo -- switch
```

- Run the VM

We recommend to use a VM develop cycle so you can play with the system before applying to your hardware.

See [modules/vm.nix](modules/vm.nix)

```console
nix run .#vm
```
