{ lib }:

let
  tree = lib.build { src = ./__fixture; };
in
lib.traverse {
  onLeaf = node: 1;
  onBranch = node: children:
    builtins.foldl' builtins.add 0 children;
} tree
