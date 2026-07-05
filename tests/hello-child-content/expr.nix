{ lib }:
let
  tree = (lib.load { src = ../__fixture; }).tree;
  child = builtins.head tree.children;
in
child.content
