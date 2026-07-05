{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
in
lib.toAttrs tree
