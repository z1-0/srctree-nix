{ lib }:
let
  tree = (lib.load { src = ../__fixtures/deep; }).tree;
in
lib.toAttrs tree