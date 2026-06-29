{ lib }:

let
  tree = lib.load { src = ../__fixtures__/common; };
  leaves = lib.alg.leaves tree;
  a = builtins.elemAt leaves 0;
  b = builtins.elemAt leaves 1;
in
builtins.length leaves == 2
&& a.name == "a" && a.type == "file" && a.content == 1
&& b.name == "b" && b.type == "file" && b.content == 2
