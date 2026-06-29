{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  identity = node: node;
  mapped = lib.map identity tree;
in
lib.toAttrset tree == lib.toAttrset mapped