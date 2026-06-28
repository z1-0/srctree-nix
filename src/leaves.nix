{ ... }:

let
  traverse = import ./traverse.nix { };
in

traverse (node: if node.type == "file" then [ node ] else builtins.concatLists node.children)
