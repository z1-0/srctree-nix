{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  renamed = lib.alg.traverse (node: node // { name = node.name + "_x"; }) tree;
in
renamed.name == "common_x"
