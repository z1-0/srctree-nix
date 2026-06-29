{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  leaves = lib.alg.leaves tree;
  b = builtins.elemAt leaves 1;
in
b.name == "b" && b.type == "file" && b.content == 2
