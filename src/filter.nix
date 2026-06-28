{ ... }:

let
  traverse = import ./traverse.nix { };
in

p:
traverse (
  node:
  if node.type == "file" then
    if p node then node else null
  else
    let
      kept = builtins.filter (c: c != null) node.children;
    in
    if p node then (node // { children = kept; }) else null
)
