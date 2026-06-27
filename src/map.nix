{ ... }:

f:
  (import ./traverse.nix { }) {
    onLeaf = f;
    onBranch = node: children: (f node) // { inherit children; };
  }
