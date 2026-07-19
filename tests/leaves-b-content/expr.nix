{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  leaves = lib.alg.leaves tree;
  b = builtins.elemAt leaves 1;
in
b.content
