{
  description = "flake-parts module that deals with extra nixpkgs pins";

  # inputs.nixpkgs.url = "nixpkgs/nixpkgs-unstable";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      {
        self,
        lib,
        options,
        ...
      }:
      {
        imports = [
          inputs.flake-parts.flakeModules.modules
          ./pkgs-pins
        ];

        config.flake = {
          flakeModules.default = ./pkgs-pins;
          flakeModule = self.flakeModules.default;

          templates.default.path = ./templates/default;
          templates.default.description = ''
            Barebones flake-parts boilerplate, with the pkgs-pins module
          '';

          templates.shell.path = ./templates/shell;
          templates.shell.description = ''
            Hop straight into a basic devShell.
          '';
        };

        # NOTE: better to just `nix shell` manually, avoiding nixpkgs as an input!
        #
        # config.systems = inputs.nixpkgs.lib.systems.flakeExposed;
        # config.perSystem = { pkgs, ... }: {
        #   devShells.default = pkgs.mkShell {
        #     # run with `treefmt`
        #     packages = [ pkgs.nixfmt-tree ];
        #   };
        # };
        # config.perSystem = { pkgs, ... }: { formatter = pkgs.nixfmt-tree; };
      }
    );
}
