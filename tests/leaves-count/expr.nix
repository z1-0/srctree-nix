{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  leaves = lib.alg.leaves tree;
in
builtins.length leaves
