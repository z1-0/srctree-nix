{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = (import ../lib).lib;
        failures =
          import ./unit.nix { inherit lib; } ++ import ./integration.nix { inherit lib; };
      in
      {
        checks.tests = pkgs.runCommand "srctree-nix-tests" {
          requiredTestResults = pkgs.lib.debug.throwTestFailures { inherit failures; };
        } "echo all tests passed > $out";
      }
    );
}
