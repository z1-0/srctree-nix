{ ... }:

let
  traverse = import ./traverse.nix { };
in

op: init: acc:
(traverse {
  onLeaf = node: acc: op acc node;
  onBranch =
    node: childFns: acc:
    op (builtins.foldl' (acc': fn: fn acc') acc childFns) node;
} acc)
  init
