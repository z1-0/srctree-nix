{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  filtered = lib.alg.filter (n: false) tree;
in
filtered
