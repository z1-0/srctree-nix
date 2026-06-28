{ ... }:

alg:
let
  go =
    node:
    if node ? type then
      if node.type == "file" then alg node else alg (node // { children = map go node.children; })
    else
      throw "traverse: expected Node with 'type' field, got: ${builtins.toJSON (builtins.attrNames node)}";
in
go
