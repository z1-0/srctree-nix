{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  leaves = lib.alg.leaves tree;
  a = builtins.elemAt leaves 0;
in
a.name == "a" && a.type == "file" && a.content == 1
