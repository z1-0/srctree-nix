{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
in
lib.fromTree (lib.alg.filter (n: true) tree)
