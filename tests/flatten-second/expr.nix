{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  flat = lib.alg.flatten tree;
  one = builtins.elemAt flat 1;
in
one.name == "a" && one.type == "file"
