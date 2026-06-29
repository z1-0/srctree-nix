{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  mapped = lib.alg.map (n: if n.type == "file" then n // { content = n.content * 3; } else n) tree;
in
map (n: n.content) (lib.alg.flatten mapped)
