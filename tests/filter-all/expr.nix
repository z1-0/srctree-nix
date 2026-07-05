{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
in
lib.toAttrs (lib.alg.filter (n: true) tree)
