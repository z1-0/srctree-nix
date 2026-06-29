{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  renamed = lib.alg.traverse (node: node // { name = node.name + "_x"; }) tree;
  a = builtins.head renamed.children;
in
a.name == "a_x" && a.content == 1
