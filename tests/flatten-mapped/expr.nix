{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  mapped = lib.alg.map (n: if n.type == "file" then n // { content = n.content * 3; } else n) tree;
  fileNodes = builtins.filter (n: n.type == "file") (lib.alg.flatten mapped);
in
map (n: n.content) fileNodes
