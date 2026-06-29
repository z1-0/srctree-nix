{
  inputs.haumea.url = "github:nix-community/haumea";

  outputs = { self, haumea, ... }: {
    lib = import ./default.nix { inherit haumea; };

    checks = haumea.lib.loadEvalTests {
      src = ./tests;
      inputs = {
        inherit (self) lib;
        haumeaLib = haumea.lib;
      };
    };
  };
}
