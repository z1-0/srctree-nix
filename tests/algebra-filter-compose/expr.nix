{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  p = n: n.type != "file" || n.content > 1;
  q = n: n.type != "file" || n.content < 10;
  filterPQ = lib.alg.filter (n: p n && q n) tree;
  filterPFilterQ = lib.alg.filter p (lib.alg.filter q tree);
in
lib.toAttrs filterPQ == lib.toAttrs filterPFilterQ