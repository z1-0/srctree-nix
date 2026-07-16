_:

let
  merge =
    node:
    builtins.listToAttrs (
      map (c: {
        name = c.name;
        value = if c.type == "file" then c.content else merge c;
      }) node.children
    );
in

node:

if node == null then
  throw "fromTree: expected Node, got null"

else if node.type == "file" then
  { ${node.name} = node.content; }

else
  merge node
