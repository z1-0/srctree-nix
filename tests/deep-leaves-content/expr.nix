{ lib }:
let
  tree = (lib.load { src = ../__fixtures/deep; }).tree;
in
map (n: n.content) (lib.alg.leaves tree)
