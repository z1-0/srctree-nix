{ ... }:

let
  traverse = import ./traverse.nix { };
in

traverse (
  node: if node.type == "file" then [ node ] else [ node ] ++ builtins.concatLists node.children
)
