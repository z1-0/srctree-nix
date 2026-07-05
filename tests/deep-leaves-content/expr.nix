{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/deep; }).tree;
in
map (n: n.content) (lib.alg.leaves tree)
