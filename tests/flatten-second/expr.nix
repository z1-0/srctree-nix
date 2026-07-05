{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  flat = lib.alg.flatten tree;
  one = builtins.elemAt flat 1;
in
one.name
