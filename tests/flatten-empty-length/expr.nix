{ lib }:
let
  result = lib.alg.flatten (lib.load { src = ../__fixtures/empty; }).tree;
in
builtins.length result
