{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  p = n: n.type != "file" || n.content > 1;
  q = n: n.type != "file" || n.content < 10;
  filterPQ = lib.alg.filter (n: p n && q n) tree;
in
lib.toAttrs filterPQ
