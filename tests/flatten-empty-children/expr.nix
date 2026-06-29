{ lib }:
let
  result = lib.alg.flatten (lib.load { src = ../__fixtures__/empty; });
in
(builtins.elemAt result 0).children
