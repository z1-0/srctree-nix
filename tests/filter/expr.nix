{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  filtered = lib.alg.filter (n: n.type != "file" || n.content > 1) tree;
in
lib.fromTree filtered
