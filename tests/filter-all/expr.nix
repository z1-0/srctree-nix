{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
in
lib.toAttrs (lib.alg.filter (n: true) tree)
