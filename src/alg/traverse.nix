{ self }:

f:

node:

if node ? type then
  if node.type == "file" then f node else f (node // { children = map (self f) node.children; })
else
  throw (
    "traverse: expected Node with 'type' field, got ${builtins.typeOf node}"
    + (if builtins.isAttrs node then " ${builtins.toJSON (builtins.attrNames node)}" else "")
  )
