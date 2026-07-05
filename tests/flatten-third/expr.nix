{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  flat = lib.alg.flatten tree;
  two = builtins.elemAt flat 2;
in
two.name
