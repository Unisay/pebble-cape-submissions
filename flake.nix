{
  description = "Dev shell for the Pebble UPLC-CAPE submissions";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [ bun nodejs_26 git aiken ];

          shellHook = ''
            echo "Entering Bun + Node dev shell for ${system}"
            bun --version
            node --version
            aiken --version
          '';
        };
      });
}
