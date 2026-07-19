{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  filtered = lib.alg.filter (n: n.type != "file" || n.content > 1) tree;
  mapped = lib.alg.map (n: if n.type == "file" then n // { content = n.content * 10; } else n) filtered;
in
lib.toAttrs mapped
