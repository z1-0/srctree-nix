{ ... }:

let
  go = node:
    if node.type == "file" then [node]
    else [node] ++ builtins.concatMap go node.children;
in
  go
