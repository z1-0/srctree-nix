{ lib }:

let
  addSuffix = node: node // { name = node.name + "_x"; };
  tree = lib.build { src = ../__fixtures__/common; };
  renamed = lib.traverse {
    onLeaf = addSuffix;
    onBranch = node: children: addSuffix node // { inherit children; };
  } tree;
  a = builtins.head renamed.children;
  b = builtins.head (builtins.tail renamed.children);
in
renamed.name == "common_x"
&& a.name == "a_x" && a.content == 1
&& b.name == "b_x" && b.content == 2
