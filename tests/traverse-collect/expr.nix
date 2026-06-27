{ lib }:

let
  tree = lib.build { src = ../__fixtures__/common; };
  paths = lib.traverse {
    onLeaf = node: [ (builtins.baseNameOf node.path) ];
    onBranch = node: childPaths: builtins.concatLists childPaths;
  } tree;
in
builtins.sort builtins.lessThan paths
