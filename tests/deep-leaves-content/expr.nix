{ lib }:
let
  tree = lib.load { src = ../__fixtures__/deep; };
in
map (n: n.content) (lib.alg.leaves tree)
