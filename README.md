# pkgs-pins

<!-- flake-parts module providing patterned `pkgs` derivation results for each pinned `nixpkgs`. -->
Automatically extends flake-parts's per-system `_module.args` with appropriate package sets for each of your `nixpkgs` pins.

## Example Usage

Add pkgs-pins as an input.

```nix
inputs.flake-parts.url = "github:hercules-ci/flake-parts";
# ...
inputs.pkgs-pins.url = "github:freddyGiant/pkgs-pins";
inputs.pkgs-pins.inputs.flake-parts.follows = "flake-parts"; # or equivalent, recommended
```

Then, in a flake module, import the pkgs-pins module.

```nix
imports = [ inputs.pkgs-pins.flakeModules.modules ];
```

Then, for each pinned nixpkgs input you have...

```nix
inputs.nixpkgs-unstable.url = "nixpkgs/nixpkgs-unstable";
inputs.nixpkgs-0343e341.url = "nixpkgs/0343e3415784b2cd9c68924294794f7dbee12ab3";
```

pkgs-pins will pass a corresponding `pkgs` package set to `perSystem` modules.

```nix
perSystem = {
  pkgs-unstable,
  pkgs-0343e341,
  ...
}:
{
  # your module here!
}
```

pkgs-pins also supplies each `pkgs` as an output on *your* flake. Thus, you can
do something like

```nix
nixosConfigurations.amdLinuxLaptop = nixpkgs.lib.nixosSystem {
  specialArgs = inputs.self.pkgs-pins."x86_64-linux";
};
```

to make the pins available to other kinds of modules.

## Configuration

If you label your `nixpkgs` inputs differently, use
`config.pkgsPins.inputPrefix` (default: `nixpkgs-`). If you want the `pkgs` args
provided with a different prefix, use `config.pkgsPins.outputPrefix` (default:
`pkgs-`).

pkgs-pins provides `pkgs` to `perSystem` as values in [flake-parts's per-system
`_module.args`](https://flake.parts/module-arguments.html) with `mkDefault`;
that is, you can override the pins if you please.

## Possible Contributions

- input/package-set construction could be generalized to `sed`-like regex matching
