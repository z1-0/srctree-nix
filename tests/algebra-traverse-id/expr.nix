{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
in
lib.toAttrs (lib.alg.traverse (n: n) tree) == lib.toAttrs tree
