{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  flat = lib.alg.flatten tree;
in
(builtins.elemAt flat 0).type == "dir"
