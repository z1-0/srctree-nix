{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  renamed = lib.alg.traverse (node: node // { name = node.name + "_x"; }) tree;
  b = builtins.head (builtins.tail renamed.children);
in
b.name == "b_x" && b.content == 2
