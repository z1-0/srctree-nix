{ ... }:

(import ./traverse.nix { }) {
  onLeaf = node: [node];
  onBranch = node: childLists: [node] ++ builtins.concatLists childLists;
}
