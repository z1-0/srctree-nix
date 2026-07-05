{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  leaves = lib.alg.leaves tree;
in
builtins.length leaves
