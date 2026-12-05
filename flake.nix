{
  description = "Advent of Code solutions";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            just
            hyperfine
            curl
            python3
            rustc
            cargo
          ];
          shellHook = ''
            export PYTHONPATH="$PWD/shared/python''${PYTHONPATH:+:$PYTHONPATH}"
          '';
        };
      });
    };
}
