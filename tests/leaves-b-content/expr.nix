{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  leaves = lib.alg.leaves tree;
  b = builtins.elemAt leaves 1;
in
b.content
