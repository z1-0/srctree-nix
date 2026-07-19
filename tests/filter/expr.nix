{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  filtered = lib.alg.filter (n: n.type != "file" || n.content > 1) tree;
in
lib.toAttrs filtered
