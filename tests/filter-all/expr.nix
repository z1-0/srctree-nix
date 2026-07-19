{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
in
lib.toAttrs (lib.alg.filter (n: true) tree)
