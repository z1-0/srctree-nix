{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  filtered = lib.alg.filter (n: false) tree;
in
filtered == null