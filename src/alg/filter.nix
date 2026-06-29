{ super }:

pred:

super.traverse (
  node:
  if node.type == "file" then
    if pred node then node else null
  else
    let
      kept = builtins.filter (c: c != null) node.children;
    in
    if pred node then (node // { children = kept; }) else null
)
