{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  flat = lib.alg.flatten tree;
  one = builtins.elemAt flat 1;
in
one.name
