{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  leaves = lib.alg.leaves tree;
in
builtins.length leaves == 2
