{
  inputs = {
    nixpkgs.url = "github:nix-community/nixpkgs.lib";
    haumea = {
      url = "github:nix-community/haumea";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      haumea,
      ...
    }:
    {
      lib = import ./default.nix {
        inherit haumea;
        inherit (nixpkgs) lib;
      };

      checks = haumea.lib.loadEvalTests {
        src = ./tests;
        inputs = {
          inherit (self) lib;
        };
      };
    };
}
