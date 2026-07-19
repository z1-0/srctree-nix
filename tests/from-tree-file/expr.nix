{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  firstFile = builtins.head tree.children;
in
lib.toAttrs firstFile
