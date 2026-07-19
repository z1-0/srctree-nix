{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
in
lib.toAttrs tree
