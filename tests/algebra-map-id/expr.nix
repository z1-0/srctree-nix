{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  identity = node: node;
  mapped = lib.alg.map identity tree;
in
lib.toAttrs mapped
