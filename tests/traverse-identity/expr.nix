{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
in
lib.toAttrs (lib.alg.traverse (node: node) tree)
