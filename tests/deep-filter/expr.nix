{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/deep; }).tree;
  filtered = lib.alg.filter (n: n.type != "file" || n.content != "level2-file") tree;
in
lib.toAttrs filtered