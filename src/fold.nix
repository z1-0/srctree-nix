{ ... }:

let
  traverse = import ./traverse.nix { };
in

op: init: tree:
let
  foldFn = traverse (
    node:
    if node.type == "file" then
      acc: op acc node
    else
      acc: op (builtins.foldl' (acc': f: f acc') acc node.children) node
  );
in
foldFn tree init
