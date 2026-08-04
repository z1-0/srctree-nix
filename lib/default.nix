{
  lib = {
    load = import ./load.nix;
    toAttrs = import ./toAttrs.nix;
    alg = import ./alg.nix;
  };
}
