{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  leaves = lib.alg.leaves tree;
  b = builtins.elemAt leaves 1;
in
b.content
