{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
in
lib.toAttrset (lib.traverse (node: node) tree)
