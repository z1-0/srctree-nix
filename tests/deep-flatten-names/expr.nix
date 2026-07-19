{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/deep; }).tree;
in
map (n: n.name) (lib.alg.flatten tree)
