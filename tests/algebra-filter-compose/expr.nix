{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  p = n: n.type != "file" || n.content > 1;
  q = n: n.type != "file" || n.content < 10;
  filterPQ = lib.filter (n: p n && q n) tree;
  filterPFilterQ = lib.filter p (lib.filter q tree);
in
lib.toAttrset filterPQ == lib.toAttrset filterPFilterQ