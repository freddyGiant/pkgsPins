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
    # optionalAttrs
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
    genAttrs' pinNames (name: {
      name = cfg.outputPrefix + name;
      value = mkDefault (mkPkgs inputs.${cfg.inputPrefix + name} system);
    });
in
{
  config.flake.pkgsPins.pins = genAttrs cfg.systems mkPins;
  config.perSystem = { system, ... }: {
    _module.args = mkIf (builtins.elem system cfg.systems) (mkPins system);
  };
}
