{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  identity = node: node;
  mapped = lib.alg.map identity tree;
in
lib.toAttrs tree == lib.toAttrs mapped