{
  description = "Filesystem-based tree traversal for Nix, built on haumea";

  inputs = {
    nixpkgs.url = "github:nix-community/nixpkgs.lib";
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, haumea }: let
    lib = import ./default.nix {
      inherit haumea;
      inherit (nixpkgs) lib;
    };
  in {
    inherit lib;

    checks = haumea.lib.loadEvalTests {
      src = ./tests;
      inputs = {
        inherit lib;
        haumea = haumea.lib;
      };
    };
  };
}
