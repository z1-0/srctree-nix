{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/deep; }).tree;
in
map (n: n.content) (lib.alg.leaves tree)
