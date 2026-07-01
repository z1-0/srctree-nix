_:

let
  go =
    node:
    if node.type == "file" then
      { ${node.name} = node.content; }
    else
      { ${node.name} = builtins.foldl' (acc: c: acc // go c) { } (node.children or [ ]); };
in

node:

if node == null then
  throw "toAttrs: expected Node, got null"
else if node.type == "file" then
  go node
else
  builtins.foldl' (acc: c: acc // go c) { } (node.children or [ ])
