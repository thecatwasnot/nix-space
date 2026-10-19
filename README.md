# Nix In Space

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
