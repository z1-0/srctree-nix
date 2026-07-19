{ lib }:
let
  result = lib.alg.flatten (lib.loadHaumea { src = ../__fixtures/empty; }).tree;
in
(builtins.elemAt result 0).children
