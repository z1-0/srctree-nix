{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/deep; }).tree;
  filtered = lib.alg.filter (n: n.type != "file" || n.content != "level2-file") tree;
in
lib.toAttrs filtered