{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  renamed = lib.alg.traverse (node: node // { name = node.name + "_x"; }) tree;
  a = builtins.head renamed.children;
  b = builtins.head (builtins.tail renamed.children);
in
renamed.name == "common_x" && a.name == "a_x" && a.content == 1 && b.name == "b_x" && b.content == 2
