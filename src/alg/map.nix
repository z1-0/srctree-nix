{ self }:

f:

node:

if node.type == "file" then
  f node

else
  f (node // { children = map (self f) node.children; })
