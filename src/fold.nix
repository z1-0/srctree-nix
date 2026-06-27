{ ... }:

f: init:
  let
    go = acc: node:
      if node.type == "file" then f acc node
      else f (builtins.foldl' go acc node.children) node;
  in
    go init
