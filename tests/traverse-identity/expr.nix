{ lib }:

let
  tree = lib.build { src = ../__fixtures__/common; };
in
lib.toAttrset (lib.traverse {
  onLeaf = node: node;
  onBranch = node: children: node // { inherit children; };
} tree)
