{
  lib = let
    load = import ./src/load.nix;
    toAttrs = import ./src/toAttrs.nix;
    alg = import ./src/alg;
  in {
    inherit load toAttrs alg;
  };
}
