{ lib }:
let
  result = lib.alg.flatten (lib.loadHaumea { src = ../__fixtures/empty; }).tree;
in
builtins.length result
