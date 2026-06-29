{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  filtered = lib.filter (n: false) tree;
in
filtered == null