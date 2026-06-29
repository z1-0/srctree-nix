{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  flat = lib.alg.flatten tree;
  one = builtins.elemAt flat 1;
  two = builtins.elemAt flat 2;
in
builtins.length flat == 3
&& (builtins.elemAt flat 0).type == "dir"
&& one.name == "a"
&& one.type == "file"
&& two.name == "b"
&& two.type == "file"
