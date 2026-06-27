{ ... }:

let
  traverse = import ./traverse.nix { };
in

f:
traverse {
  onLeaf = f;
  onBranch = node: children: (f node) // { inherit children; };
}
