{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  firstFile = builtins.head tree.children;
in
lib.toAttrs firstFile
