{ self }:

pred: node:

if node.type == "file" then
  if pred node then node else null

else if pred node then
  node // { children = builtins.filter (c: c != null) (map (self pred) node.children); }

else
  null
