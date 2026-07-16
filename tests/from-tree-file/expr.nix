{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  firstFile = builtins.head tree.children;
in
lib.fromTree firstFile
