{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  identity = node: node;
  mapped = lib.alg.map identity tree;
in
lib.toAttrs mapped
