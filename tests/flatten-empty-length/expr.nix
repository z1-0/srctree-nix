{ lib }:
let
  result = lib.alg.flatten (lib.load { src = ../__fixtures__/empty; }).tree;
in
builtins.length result
