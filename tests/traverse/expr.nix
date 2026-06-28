{ lib }:
let
  tree = lib.load { src = ./__fixture; };
in
lib.traverse (
  node: if node.type == "file" then 1 else builtins.foldl' builtins.add 0 node.children
) tree
