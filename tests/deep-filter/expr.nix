{ lib }:
let
  tree = lib.load { src = ../__fixtures__/deep; };
  filtered = lib.filter (n: n.type != "file" || n.content != "level2-file") tree;
in
lib.toAttrset filtered