{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
in
lib.toAttrs (lib.alg.filter (n: true) tree) == lib.toAttrs tree
