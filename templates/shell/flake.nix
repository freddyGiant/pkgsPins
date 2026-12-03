{
  inputs = {
    nixpkgs-unstable.url = "nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    pkgs-pins.url = "github:freddyGiant/pkgs-pins";

    pkgs-pins.inputs.flake-parts.follows = "flake-parts";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      {
        inputs,
        lib,
        ...
      }:
      {
        imports = [ inputs.pkgs-pins.flakeModules.default ];

        systems = lib.systems.flakeExposed;
        perSystem = { pkgs-unstable, ... }: {
          devShells.default = pkgs-unstable.mkShell {
            packages = with pkgs-unstable; [

            ];

            shellHook = /* bash */ ''
              #
            '';
          };

          formatter = pkgs-unstable.nixfmt-tree;
        };
      }
    );
}
