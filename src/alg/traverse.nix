{ self }:

f:

node:

if node == null then throw "traverse: expected Node, got null"
else if node ? type then
  if node.type == "file" then f node else f (node // { children = map (self f) node.children; })
else
  throw "traverse: expected Node with 'type' field, got: ${builtins.toJSON (builtins.attrNames node)}"
