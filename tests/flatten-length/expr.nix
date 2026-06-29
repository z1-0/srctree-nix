{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  flat = lib.alg.flatten tree;
in
builtins.length flat == 3
