# ptouch-print for NixOS

This repository contains a flake to use ptouch-print on NixOS.

## Usage

### Temporarily

Just use `nix run github:mayjs/ptouch-print-nix`.
You may need root access to be able to access the printer.

### Permament

In your `flake.nix`, add an input for this flake:

```nix
inputs.ptouch-print.url = "github:mayjs/ptouch-print-nix"
```

You may want to override the nixpkgs input to use your system nixpkgs:

```nix
inputs.ptouch-print = {
  url = "github:mayjs/ptouch-print-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

You can then add the package to your system configuration:

```nix
environment.systemPackages = [ptouch-print.packages."x86_64-linux".default];
services.udev.packages = [ptouch-print.packages."x86_64-linux".default]; # To be able to access the printer as non-root
```

Use `ptouch-print` to access the printer.
