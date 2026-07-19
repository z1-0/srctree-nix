{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/deep; }).tree;
in
lib.toAttrs tree