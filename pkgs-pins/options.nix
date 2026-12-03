{
  config,
  lib,
  options,
  ...
}:
{
  options.pkgsPins = {
    inputPrefix = lib.mkOption {
      type = lib.types.str;
      default = "nixpkgs-";
      description = "pkgs-pins identifies flake inputs beginning with this prefix and removes this prefix. Then, pkgs-pins uses the remainder of each input name as the *suffix* for a corresponding system-specific instance of nixpkgs passed to `config.perSystem`. Flake-parts already does this without the suffix as an identifier, turning `inputs.nixpkgs` into `pkgs`, and this will still be available. pkgs-pins also provides each pin in `outputs.pkgsPins.pins`. `See also: `config.pkgsPins.outputPrefix`";
    };

    outputPrefix = lib.mkOption {
      type = lib.types.str;
      default = "pkgs-";
      description = "After nixpkgs inputs are discovered and processed, pkgs-pins passes evaluated instances named by their corresponding suffix and prefixed with this string. For instance, by default, pkgs-pins transforms `inputs.nixpkgs-ae0b4dhq` → `pkgs-ae0b4dhq`. See also: `config.pkgsPins.inputPrefix`";
    };

    systems = lib.mkOption {
      type = options.systems.type;
      default = config.systems;
      description = "Systems for which to create pins. Defaults to matching flake-parts's top level `systems` configuration option.";
    };

    nixpkgsConfig = lib.mkOption {
      type = lib.types.deferredModule;
      default = { };
      description = "Extra arguments (e.g., allowUnfree, overlays, but probably not system) to pass to `import nixpkgs`";
    };
  };
}
