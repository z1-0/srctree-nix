{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  flat = lib.alg.flatten tree;
  two = builtins.elemAt flat 2;
in
two.name == "b" && two.type == "file"
