{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  p = n: n.type != "file" || n.content > 1;
  q = n: n.type != "file" || n.content < 10;
  filterPFilterQ = lib.alg.filter p (lib.alg.filter q tree);
in
lib.toAttrs filterPFilterQ
