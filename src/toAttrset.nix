{ ... }:

let
  go = node:
    if node.type == "file"
    then { ${node.name} = node.content; }
    else { ${node.name} = builtins.foldl' (acc: c: acc // go c) {} node.children; };
in
  node:
    if node.type == "file"
    then { ${node.name} = node.content; }
    else builtins.foldl' (acc: c: acc // go c) {} node.children
