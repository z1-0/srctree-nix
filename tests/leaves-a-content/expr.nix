{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  leaves = lib.alg.leaves tree;
  a = builtins.elemAt leaves 0;
in
a.content
