{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  paths = lib.traverse (
    node:
    if node.type == "file" then
      [ (builtins.baseNameOf node.path) ]
    else
      builtins.concatLists node.children
  ) tree;
in
builtins.sort builtins.lessThan paths
