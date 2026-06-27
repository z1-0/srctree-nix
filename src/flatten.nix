{ ... }:

let
  traverse = import ./traverse.nix { };
in

traverse {
  onLeaf = node: [ node ];
  onBranch = node: childLists: [ node ] ++ builtins.concatLists childLists;
}
