{ lib }:

let
  tree = lib.build { src = ../__fixtures__/common; };
  filtered = lib.filter (n: n.type != "file" || n.content > 1) tree;
in
lib.toAttrset filtered
