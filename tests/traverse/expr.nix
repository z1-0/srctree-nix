{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
in
lib.alg.traverse (
  node: if node.type == "file" then 1 else builtins.foldl' builtins.add 0 node.children
) tree
