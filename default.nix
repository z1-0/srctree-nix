{
  lib = {
    buildTree = import ./src/__buildTree.nix;
    load = import ./src/load.nix;
    toAttrs = import ./src/toAttrs.nix;
    alg = import ./src/alg;
  };
}
