{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  flat = lib.alg.flatten tree;
  two = builtins.elemAt flat 2;
in
two.name
