{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  flat = lib.alg.flatten tree;
in
(builtins.elemAt flat 0).type
