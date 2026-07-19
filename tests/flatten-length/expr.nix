{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  flat = lib.alg.flatten tree;
in
builtins.length flat
