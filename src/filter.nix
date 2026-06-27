{ ... }:

p:
  let
    go = node:
      if node.type == "file" then
        if p node then node else null
      else
        let
          filtered = builtins.map go node.children;
        in
          if p node then
            node // { children = builtins.filter (c: c != null) filtered; }
          else null;
  in
    go
