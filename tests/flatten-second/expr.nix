{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  flat = lib.alg.flatten tree;
  one = builtins.elemAt flat 1;
in
one.name
