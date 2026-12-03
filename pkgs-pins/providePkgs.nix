{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.pkgsPins;

  inherit (builtins)
    filter
    substring
    stringLength
    attrNames
    ;

  inherit (lib)
    hasPrefix
    genAttrs
    genAttrs'
    mkIf
    mkDefault
    optionalAttrs
    ;

  mkPkgs = pkgsInput: system: import pkgsInput ({ inherit system; } // cfg.nixpkgsConfig);

  pinNames =
    let
      prefixLength = stringLength cfg.inputPrefix;
      withoutPrefix = s: substring prefixLength (stringLength s - prefixLength) s;
    in
    inputs
    |> attrNames
    |> filter (hasPrefix cfg.inputPrefix)
    |> map withoutPrefix;

  mkPins =
    system:
    let
      pkgsPins = genAttrs' pinNames (name: {
        name = cfg.outputPrefix + name;
        value = mkDefault (mkPkgs inputs.${cfg.inputPrefix + name} system);
      });

      # flake-utils handles nixpkgs → pkgs, but if no plain nixpkgs input is present, we need to provide one of the pins
      arbitraryPkgs = optionalAttrs (!(inputs ? nixpkgs) && pinNames != [ ]) {
        pkgs = mkDefault (mkPkgs inputs.${cfg.inputPrefix + builtins.head pinNames} system);
      };
    in
    pkgsPins // arbitraryPkgs;
in
{
  config.flake.pkgsPins.pins = genAttrs cfg.systems mkPins;
  config.perSystem = { system, ... }: {
    _module.args = mkIf (builtins.elem system cfg.systems) (mkPins system);
  };
}
