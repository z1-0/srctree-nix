{ lib }:
let
  tree = lib.load { src = ../__fixtures__/deep; };
in
map (n: n.name) (lib.alg.flatten tree)
