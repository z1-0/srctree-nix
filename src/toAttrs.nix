_:

let
  merge = node: builtins.foldl' (acc: c: acc // go c) { } (node.children or [ ]);

  go =
    node:
    if node.type == "file" then { ${node.name} = node.content; } else { ${node.name} = merge node; };
in

node:

if node == null then
  throw "toAttrs: expected Node, got null"

else if node.type == "file" then
  go node

else
  merge node
