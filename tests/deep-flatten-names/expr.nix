{ lib }:
let
  tree = (lib.load { src = ../__fixtures/deep; }).tree;
in
map (n: n.name) (lib.alg.flatten tree)
