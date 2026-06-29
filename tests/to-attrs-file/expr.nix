{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
  firstFile = builtins.head tree.children;
in
lib.toAttrs firstFile
